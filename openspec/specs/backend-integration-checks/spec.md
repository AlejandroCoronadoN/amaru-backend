## ADDED Requirements

### Requirement: Integration script verifies workspace listing

`scripts/integration.sh` SHALL call `GET /users/me/workspaces` with the
seed user's token and assert that the response contains at least one
workspace.

#### Scenario: Workspace exists after seeding

- **WHEN** `integration.sh` runs after a successful `seed.sh`
- **THEN** the workspaces endpoint returns HTTP 200 and the response
  contains at least one workspace entry

### Requirement: Integration script verifies applet listing

The script SHALL call the applets-list endpoint for the seed user's
workspace and assert at least one applet is returned.

#### Scenario: Applet exists after seeding

- **WHEN** `integration.sh` runs after a successful `seed.sh`
- **THEN** the applets-list endpoint returns HTTP 200 with at least one
  applet whose ID matches `SEED_APPLET_ID`

### Requirement: Integration script verifies applet detail

The script SHALL fetch the seeded applet by ID and assert the response
includes activities and flows.

#### Scenario: Applet detail contains activities and flows

- **WHEN** `integration.sh` fetches `GET /applets/{SEED_APPLET_ID}`
- **THEN** the response returns HTTP 200 and the body contains non-empty
  `activities` and `activityFlows` arrays

### Requirement: Integration script verifies activity listing

The script SHALL call the activities endpoint for the seeded applet and
assert at least one activity is returned.

#### Scenario: Activities exist

- **WHEN** `integration.sh` calls `GET /applets/{SEED_APPLET_ID}/activities`
- **THEN** the response returns HTTP 200 with at least one activity

### Requirement: Integration script reports pass/fail summary

The script SHALL print a summary line with the count of passed and failed
checks and exit non-zero if any check failed, matching the format used by
`smoke.sh`.

#### Scenario: All checks pass

- **WHEN** all integration checks succeed
- **THEN** the script prints `=== Results: N passed, 0 failed ===` and
  exits 0

#### Scenario: Partial failure

- **WHEN** one or more checks fail (e.g., applet not found)
- **THEN** the script prints `=== Results: X passed, Y failed ===` and
  exits 1
