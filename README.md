# Artifact Builder

Python/FastAPI web UI to browse VaultSpeed projects/generations, build an integrated artifact (with DDL/FMC/ETL routing and prefix stripping), optionally add custom SQL, and push to GitHub.

## Functional description
- Authenticate to VaultSpeed (UI login or env token), list projects, and load generations for a selected project.
- Show generations with details and allow multi-select; browse/download generation ZIPs, merge their file trees into a single artifact.
- Route generation outputs into `<artifact>/`, with DDL in `<artifact>/DDL/`, FMC in `<artifact>/FMC/`, and ETL in `<artifact>/ETL/` (ETL paths containing `DDL` go to `<artifact>/DDL/`). Strip `<generationId>_` prefixes for DDL/FMC files.
- Allow bulk selection via directory checkboxes in the file tree.
- Let users add custom SQL uploads into `<artifact>/run_before/` and `<artifact>/run_after/`.
- Optionally generate a `manifest.yml` containing artifact name, target environments, and file list (paths relative to the artifact root).
- Build the integrated artifact locally and push it to GitHub (using env or UI-supplied credentials), preserving the artifact folder structure.

## Setup
1) Create and activate a virtual environment (windows):
```
python -m venv .venv
.\.venv\Scripts\Activate.ps1
```
1) Create and activate a virtual environment (mac):
   ```bash
   python3 -m venv venv
   source venv/bin/activate 
   ```


2) Install deps in your venv:
```
pip install -r requirements.txt
```
3) VaultSpeed auth:
   - Option A: set `VAULTSPEED_BASE_URL` and `VAULTSPEED_TOKEN` to skip UI login.
   - Option B: leave unset and login in the UI with base URL, username, password (token is stored in-app).
4) GitHub:
   - `GITHUB_REPO`: default target `owner/name` or full `https://github.com/owner/name.git` (can be overridden in UI).
   - Choose auth mode with `GITHUB_AUTH_MODE` (`token` or `app`, default `token`).
   - For `token` mode:
     - `GITHUB_TOKEN`: token with repo push rights.
   - For `app` mode:
     - `GITHUB_APP_ID`: GitHub App ID.
     - `GITHUB_APP_INSTALLATION_ID`: target installation ID.
     - `GITHUB_APP_PRIVATE_KEY`: PEM private key content (supports escaped `\n`) or path to PEM file.
     - The app installation token is generated automatically and refreshed for short-lived token flows.
5) Optional:
   - `WORK_ROOT`: workspace for downloads/integration/repo clones (default `./tmp`).
   - `DEFAULT_BRANCH`: branch to push (default `main`).
   - `config/environments.json`: list of deploy environments for manifest generation.

## Run
```
uvicorn app.main:app --reload
```
Open `http://localhost:8000` and follow the steps:
1) Login to VaultSpeed (or rely on env token).
2) Select a project and load generations.
3) Select one or more generations and pick files (tree with folder multi-select).
4) Build integrated artifact: enter an artifact name and build. Files go under `<artifact>/`, DDL under `<artifact>/DDL/`, FMC under `<artifact>/FMC/`, ETL under `<artifact>/ETL/` (ETL paths containing `DDL` are routed to `<artifact>/DDL/`). DDL/FMC filenames drop the `<generationId>_` prefix (e.g., `1731_x.sql` -> `x.sql`).
5) (Optional) Upload custom SQL: add files to `<artifact>/run_before/` or `<artifact>/run_after/` via the upload inputs.
6) (Optional) Create `manifest.yml`: select environments and generate the manifest file under `<artifact>/manifest.yml`.
7) Push to GitHub: choose auth mode in the UI (`GitHub User Token` or `GitHub App`) and provide overrides if desired, set commit message, and push. If the artifact already exists locally, it is reused (including uploaded SQL and manifest).


## Ideas
- Add status property in the manifest file for enviroments and files and have it set to 'Not deployed' as default. This allows the end user to use the manifest as basis for a deployment pipeline. 
- Add specific sort in the manifest file for the files: run_before, DDL, Migration, ETL, FMC, run_after. Within the folder, first the files in the main directory and then the files in the sub directories. Within a folder, the files need to be sorted alphabetically. 
