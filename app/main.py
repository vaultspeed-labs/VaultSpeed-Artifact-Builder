import json
import os
import shutil
import threading
import zipfile
from pathlib import Path
from typing import Dict, List, Optional

import git
import httpx
from fastapi import File, FastAPI, Form, HTTPException, Query, Request, UploadFile
from fastapi.responses import HTMLResponse, JSONResponse
from fastapi.templating import Jinja2Templates
from pydantic import BaseModel
from fastapi.staticfiles import StaticFiles

VAULTSPEED_BASE_URL = os.getenv("VAULTSPEED_BASE_URL", "").rstrip("/")
VAULTSPEED_TOKEN = os.getenv("VAULTSPEED_TOKEN", "")
GITHUB_TOKEN = os.getenv("GITHUB_TOKEN", "")
GITHUB_REPO = os.getenv("GITHUB_REPO", "")
WORK_ROOT = Path(os.getenv("WORK_ROOT", "./tmp")).resolve()
DEFAULT_BRANCH = os.getenv("DEFAULT_BRANCH", "main")

GENERATION_ROOT = WORK_ROOT / "generations"
REPO_ROOT = WORK_ROOT / "repo"
GENERATION_ROOT.mkdir(parents=True, exist_ok=True)
Path("static").mkdir(exist_ok=True)

app = FastAPI(title="VaultSpeed Artifact Builder")
templates = Jinja2Templates(directory="templates")
app.mount("/static", StaticFiles(directory="static"), name="static")


class PushRequest(BaseModel):
    generation_ids: List[str]
    files: List[str]
    message: Optional[str] = "VaultSpeed generation import"
    github_repo: Optional[str] = None
    github_token: Optional[str] = None
    artifact_name: Optional[str] = None


class LoginRequest(BaseModel):
    base_url: str
    username: str
    password: str


class FilesRequest(BaseModel):
    generation_ids: List[str]


class IntegrateRequest(BaseModel):
    generation_ids: List[str]
    files: List[str]
    artifact_name: str


class ManifestRequest(BaseModel):
    artifact_name: str
    environments: List[str]


def _artifact_dir(artifact_name: str) -> Path:
    return WORK_ROOT / "integrated" / artifact_name


def _load_environments() -> List[Dict]:
    config_path = Path("config") / "environments.json"
    if not config_path.exists():
        return []
    data = json.loads(config_path.read_text(encoding="utf-8"))
    envs = data.get("environments", [])
    if envs and isinstance(envs[0], str):
        return [{"order": i + 1, "name": name} for i, name in enumerate(envs)]
    return envs


_vaultspeed_lock = threading.Lock()


def _set_vaultspeed_auth(base_url: str, token: str):
    global VAULTSPEED_BASE_URL, VAULTSPEED_TOKEN
    with _vaultspeed_lock:
        VAULTSPEED_BASE_URL = base_url.rstrip("/")
        VAULTSPEED_TOKEN = token


def _on_rm_error(func, path, exc_info):
    try:
        os.chmod(path, 0o700)
        func(path)
    except Exception:
        pass


def _safe_rmtree(path: Path):
    if path.exists():
        shutil.rmtree(path, onerror=_on_rm_error)


def _auth_headers() -> Dict[str, str]:
    if not VAULTSPEED_TOKEN:
        raise HTTPException(401, "VaultSpeed token not configured. Login first.")
    if not VAULTSPEED_BASE_URL:
        raise HTTPException(401, "VAULTSPEED_BASE_URL not configured. Login first.")
    return {"Authorization": f"Bearer {VAULTSPEED_TOKEN}"}


async def _fetch_projects() -> List[Dict]:
    url = f"{VAULTSPEED_BASE_URL}/api/projects"
    async with httpx.AsyncClient() as client:
        resp = await client.get(url, headers=_auth_headers(), timeout=30)
    if resp.status_code != 200:
        raise HTTPException(resp.status_code, f"VaultSpeed error: {resp.text}")
    data = resp.json()
    if not isinstance(data, list):
        raise HTTPException(500, "Unexpected VaultSpeed projects response")
    return data


async def _fetch_generations(project_id: Optional[str] = None) -> List[Dict]:
    if not project_id:
        raise HTTPException(400, "project_id is required")
    url = f"{VAULTSPEED_BASE_URL}/api/generations"
    async with httpx.AsyncClient() as client:
        resp = await client.get(
            url,
            headers=_auth_headers(),
            params={"filter[where][project_id]": project_id},
            timeout=30,
        )
    if resp.status_code != 200:
        raise HTTPException(resp.status_code, f"VaultSpeed error: {resp.text}")
    data = resp.json()
    if not isinstance(data, list):
        if isinstance(data, dict):
            return data.get("generations") or data.get("data") or []
        raise HTTPException(500, "Unexpected VaultSpeed generations response")
    return data


async def _get_generation_info(gen_id: str) -> Dict:
    url = f"{VAULTSPEED_BASE_URL}/api/generations"
    async with httpx.AsyncClient() as client:
        resp = await client.get(
            url,
            headers=_auth_headers(),
            params={"filter[where][generation_id]": gen_id},
            timeout=30,
        )
    if resp.status_code != 200:
        raise HTTPException(resp.status_code, f"VaultSpeed error: {resp.text}")
    payload = resp.json()
    candidates: List[Dict] = []
    if isinstance(payload, list):
        candidates = payload
    elif isinstance(payload, dict):
        candidates = payload.get("generations") or payload.get("data") or []
    if not candidates:
        raise HTTPException(404, f"Generation {gen_id} not found")
    return candidates[0]


async def _login_to_vaultspeed(base_url: str, username: str, password: str) -> str:
    url = f"{base_url.rstrip('/')}/api/login"
    payload = {"username": username, "password": password}
    headers = {"Content-Type": "application/json"}
    async with httpx.AsyncClient() as client:
        resp = await client.post(url, json=payload, headers=headers, timeout=30)
    if resp.status_code != 200:
        raise HTTPException(resp.status_code, f"Login failed: {resp.text}")
    token = resp.json().get("access_token")
    if not token:
        raise HTTPException(500, "No access_token in VaultSpeed login response")
    _set_vaultspeed_auth(base_url, token)
    return token


async def _download_generation(gen_id: str, dest: Path) -> Path:
    info = await _get_generation_info(gen_id)
    bv_id = info.get("bv_vs_id") or info.get("bvId") or info.get("bv_vsID")
    file_id = info.get("generation_id") or info.get("id") or gen_id
    if not bv_id:
        raise HTTPException(500, f"bv_vs_id missing for generation {gen_id}")
    url = f"{VAULTSPEED_BASE_URL}/api/generations/business-vault/release/{bv_id}/download/file/{file_id}"
    dest.mkdir(parents=True, exist_ok=True)
    archive = dest / f"{gen_id}.zip"
    async with httpx.AsyncClient() as client:
        async with client.stream(
            "GET",
            url,
            headers={**_auth_headers(), "Accept": "application/zip"},
            timeout=None,
        ) as resp:
            if resp.status_code != 200:
                text = await resp.aread()
                raise HTTPException(resp.status_code, f"Download failed: {text}")
            with archive.open("wb") as f:
                async for chunk in resp.aiter_bytes():
                    f.write(chunk)
    with zipfile.ZipFile(archive) as zf:
        zf.extractall(dest)
    if archive.exists():
        archive.unlink()
    return dest


def _resolve_generation_root(dest: Path) -> Path:
    dirs = [p for p in dest.iterdir() if p.is_dir()]
    return dirs[0] if len(dirs) == 1 else dest


def _build_tree(root: Path, prefix: str = "") -> Dict:
    def walk(path: Path) -> List[Dict]:
        children = []
        for child in sorted(path.iterdir(), key=lambda p: (p.is_file(), p.name.lower())):
            node = {
                "name": child.name,
                "path": str(child.relative_to(root)),
                "type": "file" if child.is_file() else "dir",
            }
            if child.is_dir():
                node["children"] = walk(child)
            children.append(node)
        return children

    tree = {"name": root.name, "path": "", "type": "dir", "children": walk(root)}

    if prefix:
        def add_prefix(node: Dict, base: str):
            node["path"] = f"{base}/{node['path']}" if node["path"] else base
            for child in node.get("children", []):
                add_prefix(child, base)

        add_prefix(tree, prefix)
    return tree


def _normalize_repo(repo: Optional[str]) -> str:
    if not repo:
        return GITHUB_REPO
    repo = repo.strip()
    if repo.startswith("http://") or repo.startswith("https://"):
        return repo
    return f"https://github.com/{repo}"


def _clone_repo(repo: Optional[str] = None, token: Optional[str] = None) -> Path:
    repo_to_use = _normalize_repo(repo)
    token_to_use = token or GITHUB_TOKEN
    if not token_to_use or not repo_to_use:
        raise HTTPException(500, "GITHUB_TOKEN or GITHUB_REPO missing")
    _safe_rmtree(REPO_ROOT)
    if repo_to_use.startswith("http://") or repo_to_use.startswith("https://"):
        repo_url = repo_to_use
    else:
        repo_url = f"https://github.com/{repo_to_use}.git"
    if repo_url.startswith("https://"):
        repo_url = repo_url.replace("https://", f"https://{token_to_use}:x-oauth-basic@")
    repo = git.Repo.clone_from(repo_url, REPO_ROOT, branch=DEFAULT_BRANCH)
    return Path(repo.working_tree_dir)


def _copy_selected(gen_roots: Dict[str, Path], repo_path: Path, files: List[str]):
    repo_dir = Path(repo_path)
    single_key = list(gen_roots.keys())[0] if len(gen_roots) == 1 else None
    for rel in files:
        parts = Path(rel).parts
        if len(parts) > 1 and parts[0] in gen_roots:
            gen_id = parts[0]
            rel_path = Path(*parts[1:])
        elif single_key:
            gen_id = single_key
            rel_path = Path(rel)
        else:
            raise HTTPException(400, f"Cannot resolve generation for selected file: {rel}")

        src = gen_roots[gen_id] / rel_path
        if not src.exists():
            raise HTTPException(400, f"Selected file not found: {rel}")
        if src.is_dir():
            raise HTTPException(400, f"Directories cannot be selected directly: {rel}")
        dest = repo_dir / rel
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dest)


def _integrate_files(gen_roots: Dict[str, Path], folder_map: Dict[str, str], files: List[str], artifact_name: str) -> Path:
    if not artifact_name:
        raise HTTPException(400, "artifact_name is required for integration")
    artifact_dir = _artifact_dir(artifact_name)
    _safe_rmtree(artifact_dir)
    artifact_dir.mkdir(parents=True, exist_ok=True)
    single_key = list(gen_roots.keys())[0] if len(gen_roots) == 1 else None

    for rel in files:
        parts = Path(rel).parts
        if len(parts) < 2:
            if single_key:
                gen_id = single_key
                rel_path = Path(rel)
            else:
                raise HTTPException(400, f"Cannot resolve generation for selected file: {rel}")
        else:
            gen_id = parts[0]
            rel_path = Path(*parts[1:])
        if gen_id not in gen_roots:
            raise HTTPException(400, f"Unknown generation for file: {rel}")
        src = gen_roots[gen_id] / rel_path
        if not src.exists():
            raise HTTPException(400, f"Selected file not found: {rel}")
        if src.is_dir():
            raise HTTPException(400, f"Directories cannot be selected directly: {rel}")
        folder = folder_map.get(gen_id) or ""
        if folder == "ETL" and "DDL" in rel_path.parts:
            base = artifact_dir / "DDL"
        else:
            base = artifact_dir / folder if folder else artifact_dir
        # Strip generation prefix from DDL/FMC filenames (e.g., 1731_x.sql -> x.sql)
        if folder in {"DDL", "FMC"} and rel_path.name.startswith(f"{gen_id}_"):
            new_name = rel_path.name[len(f"{gen_id}_") :]
            dest = base / rel_path.parent / new_name
        else:
            dest = base / rel_path
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dest)

    return artifact_dir


def _collect_files(root: Path) -> List[Path]:
    return [p for p in root.rglob("*") if p.is_file()]


def _write_manifest_yaml(artifact_dir: Path, artifact_name: str, environments: List[str]) -> Path:
    files = sorted([str(p.relative_to(artifact_dir)).replace("\\", "/") for p in _collect_files(artifact_dir)])
    env_map = {env.get("name"): env.get("order") for env in _load_environments() if isinstance(env, dict)}
    env_items = [
        {"name": env, "order": env_map.get(env)}
        for env in environments
    ]
    env_items.sort(key=lambda item: item["order"] if item["order"] is not None else 9999)
    lines = [
        f"artifact: {artifact_name}",
        "environments:",
    ]
    for item in env_items:
        if item["order"] is None:
            lines.append(f"  - name: {item['name']}")
        else:
            lines.append(f"  - name: {item['name']}")
            lines.append(f"    order: {item['order']}")
    lines.append("files:")
    for path in files:
        lines.append(f"  - {path}")
    manifest_path = artifact_dir / "manifest.yml"
    manifest_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return manifest_path


def _commit_and_push(repo_path: Path, files: List[str], message: str):
    repo = git.Repo(repo_path)
    repo.git.checkout(DEFAULT_BRANCH)
    repo.git.pull()
    for rel in files:
        repo.git.add(rel)
    if repo.is_dirty(index=True, working_tree=True, untracked_files=True):
        repo.index.commit(message)
        repo.remote(name="origin").push()
    else:
        raise HTTPException(400, "No changes to commit")


@app.get("/", response_class=HTMLResponse)
async def index(request: Request):
    return templates.TemplateResponse("index.html", {"request": request})


@app.post("/api/login")
async def login(payload: LoginRequest):
    base_url = payload.base_url.strip()
    if not base_url or not payload.username or not payload.password:
        raise HTTPException(400, "base_url, username, and password are required")
    token = await _login_to_vaultspeed(base_url, payload.username, payload.password)
    return {"access_token": token, "base_url": VAULTSPEED_BASE_URL}


@app.get("/api/projects")
async def list_projects():
    return JSONResponse(await _fetch_projects())


@app.get("/api/environments")
async def list_environments():
    return {"environments": _load_environments()}


@app.get("/api/generations")
async def list_generations(project_id: str = Query(..., description="VaultSpeed project_id to scope generations")):
    return JSONResponse(await _fetch_generations(project_id))


@app.get("/api/generations/{gen_id}/files")
async def generation_files(gen_id: str):
    dest = GENERATION_ROOT / gen_id
    _safe_rmtree(dest)
    await _download_generation(gen_id, dest)
    root = _resolve_generation_root(dest)
    return JSONResponse(_build_tree(root))


@app.post("/api/generations/files")
async def generation_files_multi(payload: FilesRequest):
    gen_ids = payload.generation_ids
    if not gen_ids:
        raise HTTPException(400, "generation_ids are required")

    combined_root = {"name": "generations", "path": "", "type": "dir", "children": []}
    for gen_id in gen_ids:
        dest = GENERATION_ROOT / str(gen_id)
        _safe_rmtree(dest)
        await _download_generation(str(gen_id), dest)
        root = _resolve_generation_root(dest)
        combined_root["children"].append(_build_tree(root, prefix=str(gen_id)))

    return JSONResponse(combined_root)


@app.post("/api/integrate")
async def integrate(payload: IntegrateRequest):
    if not payload.generation_ids:
        raise HTTPException(400, "generation_ids are required")
    if not payload.files:
        raise HTTPException(400, "files are required")

    gen_roots: Dict[str, Path] = {}
    folder_map: Dict[str, str] = {}
    for gid in payload.generation_ids:
        gen_dir = GENERATION_ROOT / str(gid)
        if not gen_dir.exists():
            await _download_generation(str(gid), gen_dir)
        gen_roots[str(gid)] = _resolve_generation_root(gen_dir)
        info = await _get_generation_info(str(gid))
        gen_type = str(info.get("deploy_type") or info.get("target_type") or "").upper()
        if gen_type == "DDL":
            folder_map[str(gid)] = "DDL"
        elif gen_type == "FMC":
            folder_map[str(gid)] = "FMC"
        elif gen_type == "ETL":
            folder_map[str(gid)] = "ETL"

    integrated_root = _integrate_files(gen_roots, folder_map, payload.files, payload.artifact_name)
    return JSONResponse(_build_tree(integrated_root))


@app.post("/api/manifest")
async def generate_manifest(payload: ManifestRequest):
    if not payload.artifact_name:
        raise HTTPException(400, "artifact_name is required")
    artifact_dir = _artifact_dir(payload.artifact_name)
    if not artifact_dir.exists():
        raise HTTPException(400, "artifact must be built before manifest generation")
    if not payload.environments:
        raise HTTPException(400, "environments are required")
    _write_manifest_yaml(artifact_dir, payload.artifact_name, payload.environments)
    return {"status": "manifest_created"}


@app.post("/api/upload-sql")
async def upload_sql(
    artifact_name: str = Form(...),
    category: str = Form(...),
    files: List[UploadFile] = File(...),
):
    if category not in {"run_before", "run_after"}:
        raise HTTPException(400, "category must be run_before or run_after")
    artifact_dir = _artifact_dir(artifact_name)
    if not artifact_dir.exists():
        artifact_dir.mkdir(parents=True, exist_ok=True)
    target_dir = artifact_dir / ("run_before" if category == "run_before" else "run_after")
    target_dir.mkdir(parents=True, exist_ok=True)
    saved = []
    for upload in files:
        if not upload.filename.lower().endswith(".sql"):
            continue
        dest = target_dir / upload.filename
        with dest.open("wb") as f:
            content = await upload.read()
            f.write(content)
        saved.append(dest.name)
    return {"saved": saved}


@app.post("/api/push")
async def push_generation(payload: PushRequest):
    if not payload.generation_ids:
        raise HTTPException(400, "generation_ids are required")
    if not payload.artifact_name:
        raise HTTPException(400, "artifact_name is required")
    artifact_dir = _artifact_dir(payload.artifact_name)

    integrated_root: Path
    if artifact_dir.exists():
        integrated_root = artifact_dir
    else:
        gen_roots: Dict[str, Path] = {}
        folder_map: Dict[str, str] = {}
        for gid in payload.generation_ids:
            gen_dir = GENERATION_ROOT / str(gid)
            if not gen_dir.exists():
                await _download_generation(str(gid), gen_dir)
            gen_roots[str(gid)] = _resolve_generation_root(gen_dir)
            info = await _get_generation_info(str(gid))
            gen_type = str(info.get("deploy_type") or info.get("target_type") or "").upper()
        if gen_type == "DDL":
            folder_map[str(gid)] = "DDL"
        elif gen_type == "FMC":
            folder_map[str(gid)] = "FMC"
        elif gen_type == "ETL":
            folder_map[str(gid)] = "ETL"

        integrated_root = _integrate_files(gen_roots, folder_map, payload.files, payload.artifact_name)
    repo_path = _clone_repo(repo=payload.github_repo, token=payload.github_token)
    for file_path in _collect_files(integrated_root):
        rel = file_path.relative_to(integrated_root.parent)  # include artifact folder
        dest = repo_path / rel
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(file_path, dest)
    _commit_and_push(repo_path, [str(p.relative_to(repo_path)) for p in _collect_files(repo_path)], payload.message or "VaultSpeed generation import")
    return {"status": "pushed"}
