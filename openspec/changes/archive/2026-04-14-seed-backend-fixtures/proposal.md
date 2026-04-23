## Why

The backend stack is running and passes the auth smoke test, but there is no
seeded content — no applets, activities, schedules, or answers exist.
Without test data we cannot exercise the read paths that the frontend will
call, nor verify that the upstream data model works end-to-end under the
Amaru configuration.

## What Changes

- Add a **`scripts/seed.sh`** wrapper that registers a seed user, logs in,
  and calls `POST /data/generate_applet` with hardcoded test encryption keys
  (sourced from upstream `constants.py`).
- Add a **`scripts/integration.sh`** script that runs after seeding and
  exercises read endpoints: list applets, get applet detail, list activities,
  list schedules — all authenticated.
- Document the encryption-param setup and seed workflow in
  `amaru-backend/README.md` (new "Seed data" section).

### Non-goals

- No upstream source changes — we use the existing `/data/generate_applet`
  endpoint and test constants as-is.
- No CLI-based seeding (`python -m cli applet seed`) — the YAML config
  format requires more setup; the REST endpoint is simpler for a first pass.
- No answer submission — that requires client-side encryption which is out
  of scope.

## Capabilities

### New Capabilities

- `backend-seed-data`: Reproducible script that populates a running stack
  with a workspace, applet, activities, flows, and schedules.
- `backend-integration-checks`: Script that verifies read paths against
  seeded data, extending coverage beyond the auth-only smoke test.

### Modified Capabilities

_(none)_

## Impact

- **New files**: `scripts/seed.sh`, `scripts/integration.sh`
- **Modified files**: `README.md` (new section)
- **Dependencies**: requires a running Docker Compose stack with migrations
  applied (same prerequisite as `smoke.sh`)
