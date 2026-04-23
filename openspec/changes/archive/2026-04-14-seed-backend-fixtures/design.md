## Context

The backend stack is aligned with upstream and passes the auth smoke test
(`smoke.sh`, 8 checks).  However no content exists beyond the single
throwaway user created during the smoke run.  The upstream codebase provides
two seeding paths:

1. **REST endpoint** `POST /data/generate_applet` — generates a randomised
   applet with 5 activities, 5 flows, and 15 schedule events.  Requires an
   `encryption` payload containing `public_key`, `prime`, `base`, and
   `account_id`.
2. **CLI command** `python -m cli applet seed <config.yaml>` — deterministic
   seeding from a YAML file.  More powerful but requires a larger config
   surface.

Both paths need test encryption keys.  Upstream already ships usable
constants in `src/apps/applets/tests/constants.py` (`TEST_PUBLIC_KEY`,
`TEST_PRIME`, `TEST_BASE`).

## Goals / Non-Goals

**Goals:**
- One-command seeding of a realistic applet dataset against a running stack.
- Automated verification that read endpoints return the seeded data.
- Document the encryption setup so future developers aren't blocked.

**Non-Goals:**
- Submitting encrypted answers (requires client-side crypto).
- Deterministic YAML-based seeding (can be added later).
- Modifying any upstream source code.

## Decisions

### D1 — Use the REST endpoint, not the CLI seed command

The `/data/generate_applet` endpoint is self-contained: register a user,
log in, POST with encryption keys, done.  The CLI `applet seed` needs a
multi-page YAML config with explicit UUIDs, activity items, and event
definitions.

*Alternative considered*: YAML seed via CLI — more deterministic but
higher authoring cost for a first pass.  We can add it later if
reproducibility matters.

### D2 — Hardcode upstream test encryption keys in the script

The keys in `constants.py` are public test fixtures, not secrets.
Embedding them directly in `seed.sh` avoids an import dependency on
Python and keeps the script pure-bash (matching `smoke.sh`).

*Alternative considered*: Tiny Python wrapper that imports from
`constants.py` — cleaner but adds a runtime dependency on the venv.

### D3 — Separate seed.sh from integration.sh

`seed.sh` is idempotent-ish (creates a new user + applet each run) and
mutates state.  `integration.sh` is read-only and asserts.  Keeping them
separate lets you re-run integration checks without re-seeding.

### D4 — integration.sh exercises list + detail for core entities

Target endpoints:
- `GET /users/me/workspaces` — lists workspaces (should include ≥1)
- `GET /workspaces/{owner_id}/applets` — lists applets
- `GET /applets/{applet_id}` — applet detail
- `GET /applets/{applet_id}/activities` — activity list
- `GET /applets/{applet_id}/flows` — flow list

These are the read paths the frontend will call first.

## Risks / Trade-offs

- **Non-deterministic data** → each `seed.sh` run creates a different
  applet.  Acceptable for smoke-level checks; if we need pinned data later,
  add the YAML seed path.
- **Encryption keys are test-only** → `seed.sh` will print a warning that
  they must never be used in production.
- **Endpoint paths may shift** → `integration.sh` will fail visibly,
  which is the desired behaviour (canary).
