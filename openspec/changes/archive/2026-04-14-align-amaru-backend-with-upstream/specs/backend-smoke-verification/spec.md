## ADDED Requirements

### Requirement: Smoke script exists and is self-contained

`amaru-backend/scripts/smoke.sh` SHALL exist and exercise the local stack
end-to-end. It MUST require nothing beyond `curl`, `jq`, and a running
`docker compose up` stack.

#### Scenario: Script is present and executable

- **WHEN** a developer runs `test -x amaru-backend/scripts/smoke.sh`
- **THEN** the command exits 0

### Requirement: Healthcheck and docs endpoints respond

The smoke script SHALL verify `/healthcheck` returns 200 and `/docs`
returns 200.

#### Scenario: Health and docs are up

- **WHEN** the smoke script runs against a healthy stack
- **THEN** both endpoints respond with HTTP 200 and the script logs success

### Requirement: Auth round-trip succeeds

The smoke script SHALL register (or locate a seeded) user, obtain access and
refresh tokens, and use the access token to call an authenticated endpoint.

#### Scenario: Login yields a usable access token

- **WHEN** the smoke script posts valid credentials to the auth endpoint
- **THEN** it receives access and refresh tokens in the response body

#### Scenario: Access token works on a protected route

- **WHEN** the smoke script calls a protected `/workspaces` (or equivalent)
  endpoint with the obtained bearer token
- **THEN** the response status is 200

### Requirement: Dummy data can be seeded

`src/apps/test_data/` fixtures SHALL be runnable from a Make or CLI target
that populates the database with a minimal applet and participant set.

#### Scenario: Seed command succeeds

- **WHEN** a developer runs the documented seed command
- **THEN** the command exits 0 and the smoke script can successfully
  authenticate with a seeded user

### Requirement: Smoke script fails loudly on regression

The smoke script SHALL exit with a non-zero status and a clear error message
whenever any of its assertions fails.

#### Scenario: Backend down

- **WHEN** the smoke script runs while the FastAPI container is stopped
- **THEN** the script exits non-zero and prints a message identifying the
  failing endpoint
