# Artifact Builder

Python/FastAPI web UI to browse VaultSpeed generations, select files, and push them to GitHub.

## Setup
1) Create a virtualenv and install dependencies:
```
pip install -r requirements.txt
```
2) Configure VaultSpeed auth:
- Option A: set `VAULTSPEED_BASE_URL` and `VAULTSPEED_TOKEN` to skip logging in via the UI.
- Option B: leave those unset and use the UI login form with base URL, username, and password; the app will request and store a token for the session.
3) Configure GitHub:
- `GITHUB_TOKEN`: Token with repo push rights.
- `GITHUB_REPO`: Target repo in `owner/name` form.
4) Optional:
- `WORK_ROOT`: Workspace for downloads and repo clones (default `./tmp`).
- `DEFAULT_BRANCH`: Branch to push to (default `main`).

## Run
```
uvicorn app.main:app --reload
```
Open `http://localhost:8000` and follow the steps: login (if needed), select a project, select a generation, pick files, push to GitHub.
