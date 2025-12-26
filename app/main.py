import os
import shutil
import threading
import zipfile
from pathlib import Path
from typing import Dict, List, Optional

import git
import httpx
from fastapi import FastAPI, HTTPException, Request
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
    generation_id: str
    files: List[str]
    message: Optional[str] = "VaultSpeed generation import"


class LoginRequest(BaseModel):
    base_url: str
    username: str
    password: str


_vaultspeed_lock = threading.Lock()


def _set_vaultspeed_auth(base_url: str, token: str):
    global VAULTSPEED_BASE_URL, VAULTSPEED_TOKEN
    with _vaultspeed_lock:
        VAULTSPEED_BASE_URL = base_url.rstrip("/")
        VAULTSPEED_TOKEN = token


def _auth_headers() -> Dict[str, str]:
    if not VAULTSPEED_TOKEN:
        raise HTTPException(401, "VaultSpeed token not configured. Login first.")
    if not VAULTSPEED_BASE_URL:
        raise HTTPException(401, "VAULTSPEED_BASE_URL not configured. Login first.")
    return {"Authorization": f"Bearer {VAULTSPEED_TOKEN}"}


async def _fetch_projects() -> List[Dict]:
    url = f"{VAULTSPEED_BASE_URL}/api/data-vaults"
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
    url = f"{VAULTSPEED_BASE_URL}/api/generations/{gen_id}/download"
    async with httpx.AsyncClient() as client:
        resp = await client.get(url, headers=_auth_headers(), timeout=None)
    if resp.status_code != 200:
        raise HTTPException(resp.status_code, f"Download failed: {resp.text}")
    dest.mkdir(parents=True, exist_ok=True)
    archive = dest / f"{gen_id}.zip"
    archive.write_bytes(resp.content)
    with zipfile.ZipFile(archive) as zf:
        zf.extractall(dest)
    if archive.exists():
        archive.unlink()
    return dest


def _resolve_generation_root(dest: Path) -> Path:
    dirs = [p for p in dest.iterdir() if p.is_dir()]
    return dirs[0] if len(dirs) == 1 else dest


def _build_tree(root: Path) -> Dict:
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

    return {"name": root.name, "path": "", "type": "dir", "children": walk(root)}


def _clone_repo() -> Path:
    if not GITHUB_TOKEN or not GITHUB_REPO:
        raise HTTPException(500, "GITHUB_TOKEN or GITHUB_REPO missing")
    if REPO_ROOT.exists():
        shutil.rmtree(REPO_ROOT)
    repo_url = f"https://{GITHUB_TOKEN}:x-oauth-basic@github.com/{GITHUB_REPO}.git"
    repo = git.Repo.clone_from(repo_url, REPO_ROOT, branch=DEFAULT_BRANCH)
    return Path(repo.working_tree_dir)


def _copy_selected(gen_root: Path, repo_path: Path, files: List[str]):
    repo_dir = Path(repo_path)
    for rel in files:
        src = gen_root / rel
        if not src.exists():
            raise HTTPException(400, f"Selected file not found: {rel}")
        if src.is_dir():
            raise HTTPException(400, f"Directories cannot be selected directly: {rel}")
        dest = repo_dir / rel
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dest)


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


@app.get("/api/generations")
async def list_generations(project_id: Optional[str] = None):
    return JSONResponse(await _fetch_generations(project_id))


@app.get("/api/generations/{gen_id}/files")
async def generation_files(gen_id: str):
    dest = GENERATION_ROOT / gen_id
    if dest.exists():
        shutil.rmtree(dest)
    await _download_generation(gen_id, dest)
    root = _resolve_generation_root(dest)
    return JSONResponse(_build_tree(root))


@app.post("/api/push")
async def push_generation(payload: PushRequest):
    gen_dir = GENERATION_ROOT / payload.generation_id
    if not gen_dir.exists():
        await _download_generation(payload.generation_id, gen_dir)
    gen_root = _resolve_generation_root(gen_dir)
    repo_path = _clone_repo()
    _copy_selected(gen_root, repo_path, payload.files)
    _commit_and_push(repo_path, payload.files, payload.message or "VaultSpeed generation import")
    return {"status": "pushed"}
