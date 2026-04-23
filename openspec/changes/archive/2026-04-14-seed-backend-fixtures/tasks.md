## 1. Discover endpoint shapes

- [x] 1.1 Hit `POST /data/generate_applet` manually with `curl` using test encryption keys from `constants.py`; capture the full response JSON to understand the returned applet structure (fields, IDs).
- [x] 1.2 Hit `GET /users/me/workspaces`, `GET /workspaces/{owner_id}/applets`, `GET /applets/{id}`, and `GET /applets/{id}/activities` with the token from the seeded user; record the exact paths and response shapes.

## 2. Author seed.sh

- [x] 2.1 Create `amaru-backend/scripts/seed.sh`: register a timestamped user, log in, extract token + owner ID, call `POST /data/generate_applet` with hardcoded `TEST_PUBLIC_KEY`, `TEST_PRIME`, `TEST_BASE`. Print `SEED_EMAIL`, `SEED_TOKEN`, `SEED_OWNER_ID`, `SEED_APPLET_ID` as `export` lines.
- [x] 2.2 `chmod +x scripts/seed.sh` and run against the live stack; verify exit 0, applet ID printed.
- [x] 2.3 Run `seed.sh` a second time; confirm a new user + applet are created (no conflict).
- [x] 2.4 Stop the app container and run `seed.sh`; confirm it exits non-zero within 5 seconds.

## 3. Author integration.sh

- [x] 3.1 Create `amaru-backend/scripts/integration.sh`: source/invoke `seed.sh`, then run checks against `GET /users/me/workspaces`, applet list, applet detail (assert activities + flows), and activity list. Use the same `check()` / `PASS` / `FAIL` pattern from `smoke.sh`.
- [x] 3.2 `chmod +x scripts/integration.sh` and run against the live stack; verify all checks pass (exit 0).
- [x] 3.3 Negative test: stop the app container and run `integration.sh`; confirm it exits non-zero.

## 4. Documentation and close-out

- [x] 4.1 Add a "Seed data" section to `amaru-backend/README.md` documenting `seed.sh` usage, encryption key provenance, and `integration.sh`.
- [x] 4.2 Run `openspec status --change seed-backend-fixtures` and confirm all artifacts are done.
- [x] 4.3 Commit changes with message referencing this change.
