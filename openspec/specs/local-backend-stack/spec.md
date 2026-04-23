## ADDED Requirements

### Requirement: Aligned source tree

`amaru-backend/src/` SHALL be byte-compatible with the current
`mindlogger-backend-refactor/src/` reference, modulo an explicit allow-list of
Amaru-only modules (e.g. `src/apps/girderformindlogger/` if kept).

#### Scenario: Source parity check

- **WHEN** a developer runs `diff -r amaru-backend/src mindlogger-backend-refactor/src`
- **THEN** the only differences reported are files in the Amaru-only allow-list
  documented in `amaru-backend/README.md`

### Requirement: Unified dependency tooling

The backend SHALL use `uv` as its sole Python dependency manager. `Pipfile`
and `Pipfile.lock` MUST NOT exist in `amaru-backend/`.

#### Scenario: uv lockfile is authoritative

- **WHEN** a developer runs `uv sync` in `amaru-backend/`
- **THEN** the command completes successfully using `pyproject.toml` and `uv.lock`

#### Scenario: No Pipenv artifacts remain

- **WHEN** a developer lists `amaru-backend/`
- **THEN** neither `Pipfile` nor `Pipfile.lock` is present

### Requirement: Modern runtime baseline

The backend SHALL target Python 3.13, FastAPI ≥ 0.124, and Pydantic v2.

#### Scenario: Python version pinned

- **WHEN** a developer reads `amaru-backend/.python-version`
- **THEN** the file contents are `3.13`

#### Scenario: Pydantic v2 is imported

- **WHEN** a developer grep's for `from pydantic import BaseModel` under `src/`
- **THEN** all matches resolve to Pydantic v2 semantics (no `pydantic.v1` shim)

### Requirement: Docker Compose brings the full stack up

Running `docker compose up` in `amaru-backend/` SHALL start the full local
service set: FastAPI app (`:8000`), Postgres, Redis, RabbitMQ, worker,
scheduler, Mailhog, MinIO.

#### Scenario: All services healthy

- **WHEN** a developer runs `docker compose up -d` from a clean checkout
- **THEN** `docker compose ps` reports every declared service as
  `running` / `healthy` within 120 seconds

#### Scenario: API reachable on 8000

- **WHEN** a developer hits `http://localhost:8000/healthcheck`
- **THEN** the response status code is 200

#### Scenario: Swagger UI renders

- **WHEN** a developer opens `http://localhost:8000/docs` in a browser
- **THEN** the FastAPI Swagger UI loads without console errors

### Requirement: Alembic migrations run cleanly from scratch

Applying Alembic migrations against an empty Postgres SHALL succeed to head
with no manual intervention.

#### Scenario: Fresh migrate

- **WHEN** a developer runs the documented migrate command against a fresh
  Postgres volume
- **THEN** the command exits 0 and `alembic current` reports `head`

### Requirement: Amaru-specific configuration is preserved

All Amaru-only entries from the previous `.env` and `src/config/` SHALL be
carried over into the realigned backend. The repo SHALL document which keys
are Amaru-only vs upstream defaults.

#### Scenario: Amaru keys preserved

- **WHEN** a developer compares the pre-alignment `.env` against the new
  `.env`
- **THEN** every Amaru-specific key is still present (with matching value)

#### Scenario: Documentation of Amaru-only keys

- **WHEN** a developer reads `amaru-backend/README.md`
- **THEN** a dedicated section enumerates Amaru-only env keys and config files
