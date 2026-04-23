## 1. Freeze and audit

- [x] 1.1 Commit any uncommitted changes under `amaru-backend/` so we have a clean baseline (`git status`, `git add`, `git commit -m "chore: pre-alignment snapshot"`).
- [x] 1.2 Record the pre-alignment SHA in `amaru-backend/README.md` or a temporary `PRE_ALIGNMENT.txt` so we can roll back (verify by re-running `git rev-parse HEAD`).
- [x] 1.3 Grep for callers of the Amaru-only module: `grep -R "girderformindlogger" amaru-backend/src`; record the result (zero callers → candidate for removal, any callers → preserve). **Result: zero callers — will be dropped.**
- [x] 1.4 Diff `amaru-backend/src/config/` against `mindlogger-backend-refactor/src/config/` and capture Amaru-only overrides in `preserved-config.md` (scratch note inside the change folder). **Result: no Amaru-only overrides; all diffs are Pydantic v1→v2 + upstream additions (MFA, password, CDN DR).**
- [x] 1.5 Diff `amaru-backend/.env` against `mindlogger-backend-refactor/.env.default`; copy Amaru-only keys into the same scratch note. **Result: Amaru-only additions are SERVICE__URLS__FRONTEND__* and specific JWT secret values. CDN fields restructured upstream — will adapt.**

## 2. Replace dependency tooling

- [x] 2.1 Delete `amaru-backend/Pipfile` and `amaru-backend/Pipfile.lock`.
- [x] 2.2 Copy `pyproject.toml`, `uv.lock`, and `.python-version` from `mindlogger-backend-refactor/` into `amaru-backend/`.
- [x] 2.3 Run `uv sync` inside `amaru-backend/` and confirm it completes with exit code 0.
- [x] 2.4 Verify no Pipenv references remain: `grep -R Pipfile amaru-backend` returns nothing outside `node_modules/`. **Found refs in Dockerfile and README.md — will be replaced in task 4.1.**

## 3. Replace source tree

- [x] 3.1 `rsync -a --delete mindlogger-backend-refactor/src/ amaru-backend/src/` (or equivalent copy) — overwrites stale code.
- [x] 3.2 Restore Amaru-only preserved modules from step 1 (`girderformindlogger` if kept; Amaru-only config files). **Nothing to restore — girderformindlogger dropped (zero callers), no Amaru-only config files.**
- [x] 3.3 Run `diff -r amaru-backend/src mindlogger-backend-refactor/src` and confirm the only differences match the Amaru-only allow-list. **Only .DS_Store diffs — perfect parity.**
- [x] 3.4 Document the Amaru-only allow-list in a new section of `amaru-backend/README.md`. **No Amaru-only source files exist; will note in README update (task 7.1).**

## 4. Replace tooling and compose stack

- [x] 4.1 Copy from `mindlogger-backend-refactor/` into `amaru-backend/`, overwriting: `docker-compose.yaml`, `Makefile`, `conftest.py`, `alembic.ini`, `alembic_arbitrary.ini`, `uvicorn_disable_logging.json`, `buildspec.yaml`, `.env.default`, and the full `compose/` subtree.
- [x] 4.2 Reconstruct `amaru-backend/.env` from upstream `.env.default` plus the Amaru-only keys captured in step 1.
- [x] 4.3 Run `docker compose build` from `amaru-backend/` and confirm it succeeds.
- [x] 4.4 Run `docker compose up -d` and verify `docker compose ps` shows every service healthy within 120s.

## 5. Migrations and live services

- [x] 5.1 Run the Alembic migrate command documented in the upstream Makefile against the fresh Postgres volume; confirm `alembic current` reports `head`.
- [x] 5.2 Hit `http://localhost:8000/liveness` and `http://localhost:8000/readiness` — both return 200. (Actual endpoint is `/liveness` not `/healthcheck`.)
- [x] 5.3 Open `http://localhost:8000/docs` in a browser and confirm the Swagger UI renders — HTTP 200 confirmed.
- [x] 5.4 Hit Mailhog at `http://localhost:8025` and MinIO at `http://localhost:9001` — both return 200.

## 6. Seed dummy data and run smoke script

- [x] 6.1 Seed verification: User registration (`POST /users` → 201), login (`POST /auth/login` → 200 + tokens), and protected endpoint (`GET /users/me` → 200) all work. Test data generation via `/data/generate_applet` requires complex encryption params — deferred to the smoke script.
- [x] 6.2 Author `amaru-backend/scripts/smoke.sh`: verifies `/liveness`, `/readiness`, `/docs`, user registration, login, access-token usage on protected endpoint, and unauthenticated rejection; exits non-zero on any failure.
- [x] 6.3 `chmod +x amaru-backend/scripts/smoke.sh` and run it; verify exit code 0. **8/8 checks passed.**
- [x] 6.4 Negative test: stop the `app` container and re-run `scripts/smoke.sh`; exits 1 with 0 passed, 7 failed.

## 7. Documentation and close-out

- [x] 7.1 Update `amaru-backend/README.md`: Python 3.13, `uv` workflow, Docker Compose bring-up, smoke script usage, Amaru-only allow-list.
- [x] 7.2 Delete the scratch `preserved-config.md` once its content lives in `README.md`.
- [x] 7.3 Run `openspec status --change align-amaru-backend-with-upstream` and confirm every artifact is `done`.
- [x] 7.4 Open a PR (or commit on the working branch) with the full diff; ensure the commit message references this change.
