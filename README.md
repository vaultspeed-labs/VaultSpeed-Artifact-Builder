# Artifact Builder

Python/FastAPI web UI to browse VaultSpeed projects/generations, build an integrated artifact (with DDL/FMC routing and prefix stripping), optionally add custom SQL, and push to GitHub.

## Functional description
- Authenticate to VaultSpeed (UI login or env token), list projects, and load generations for a selected project.
- Show generations with details and allow multi-select; browse/download generation ZIPs, merge their file trees into a single artifact.
- Route generation outputs into `<artifact>/`, with DDL in `<artifact>/DDL/` and FMC in `<artifact>/FMC/`, stripping `<generationId>_` prefixes for DDL/FMC files.
- Allow bulk selection via directory checkboxes in the file tree.
- Let users add custom SQL uploads into `<artifact>/run_before/` and `<artifact>/run_after/`.
- Optionally generate a `bundle.yml` containing artifact name, target environments, and file list (paths relative to the artifact root).
- Build the integrated artifact locally and push it to GitHub (using env or UI-supplied repo/token), preserving the artifact folder structure.

## Setup
1) Install deps in your venv:
```
pip install -r requirements.txt
```
2) VaultSpeed auth:
   - Option A: set `VAULTSPEED_BASE_URL` and `VAULTSPEED_TOKEN` to skip UI login.
   - Option B: leave unset and login in the UI with base URL, username, password (token is stored in-app).
3) GitHub:
   - `GITHUB_TOKEN`: token with repo push rights.
   - `GITHUB_REPO`: default target `owner/name` (can be overridden in UI).
4) Optional:
   - `WORK_ROOT`: workspace for downloads/integration/repo clones (default `./tmp`).
   - `DEFAULT_BRANCH`: branch to push (default `main`).
   - `config/environments.json`: list of deploy environments for bundle generation.

## Run
```
uvicorn app.main:app --reload
```
Open `http://localhost:8000` and follow the steps:
1) Login to VaultSpeed (or rely on env token).
2) Select a project and load generations.
3) Select one or more generations and pick files (tree with folder multi-select).
4) Build integrated artifact: enter an artifact name and build. Files go under `<artifact>/`, DDL generations under `<artifact>/DDL/`, FMC under `<artifact>/FMC/`; DDL/FMC filenames drop the `<generationId>_` prefix (e.g., `1731_x.sql` → `x.sql`).
5) (Optional) Upload custom SQL: add files to `<artifact>/run_before/` or `<artifact>/run_after/` via the upload inputs.
6) (Optional) Create `bundle.yml`: select environments and generate the bundle file under `<artifact>/bundle.yml`.
7) Push to GitHub: provide repo/token overrides if desired, set commit message, and push. If the artifact already exists locally, it is reused (including uploaded SQL and bundle).
