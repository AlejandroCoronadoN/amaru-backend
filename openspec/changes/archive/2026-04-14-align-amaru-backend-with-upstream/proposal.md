## Why

`amaru-backend/` is an early fork of `mindlogger-backend-refactor` that has
diverged from upstream: it still uses Pipenv, Pydantic v1, FastAPI 0.116, and
targets Python 3.10, while upstream moved to `uv`, Pydantic v2, FastAPI 0.124,
and Python 3.13. Running the current `amaru-backend` locally is brittle and
everything we build on top of it (web app, admin panel, Amaru-specific
features) will inherit that drift. Before anything else in the Amaru refactor
can happen, we need a reliable, reproducible backend that matches the upstream
reference.

## What Changes

Component: **backend alignment**.

- Replace the Pipenv toolchain with `uv` (copy upstream `pyproject.toml`,
  `uv.lock`, `.python-version`).
- **BREAKING** Upgrade the app from Pydantic v1 to Pydantic v2 by adopting the
  upstream `src/` tree wholesale.
- Upgrade FastAPI (0.116 → 0.124), SQLAlchemy async patterns, and all
  transitively-upgraded dependencies in line with upstream.
- Replace `docker-compose.yaml`, `Makefile`, `compose/`, `conftest.py`,
  `alembic.ini`, `alembic_arbitrary.ini`, and `uvicorn_disable_logging.json`
  with the upstream versions (incl. the `postgres-arb` service and Docker
  Compose watch).
- Preserve Amaru-specific pieces: `src/apps/girderformindlogger/` (pending
  verification it still has consumers) and any Amaru-only overrides in
  `src/config/` or `.env.default`.
- Reconstruct `.env` from the upstream template plus Amaru secrets.
- Produce a smoke-test script that boots the stack, runs migrations, seeds
  dummy data via `src/apps/test_data/`, and hits `/healthcheck`, `/docs`,
  auth token issuance, and applet creation.

## Capabilities

### New Capabilities

- `local-backend-stack`: Bringing `amaru-backend` to parity with upstream so
  the FastAPI + Postgres + Redis + RabbitMQ + worker + scheduler + MinIO +
  Mailhog stack boots reliably via `docker compose up` and responds on
  `http://localhost:8000`.
- `backend-smoke-verification`: A repeatable smoke check (auth round-trip,
  applet creation, seeded fixtures) that proves the stack is healthy end-to-end.

### Modified Capabilities

None — no prior specs exist yet.

## Impact

- **Code**: full replacement of `amaru-backend/src/` contents with upstream,
  followed by targeted re-introduction of Amaru-only modules.
- **Dependencies**: Pipenv is removed; `uv` becomes the sole dependency tool.
- **Environments**: developers need `uv`, Docker, and Python 3.13 locally.
- **Non-goals** (explicitly out of scope for this change):
  - Frontend work of any kind (landing, web, admin).
  - AWS/Copilot deployment changes.
  - The mobile app or report server.
  - Introducing new Amaru-specific business logic on top of the aligned
    baseline — that comes in later changes.
