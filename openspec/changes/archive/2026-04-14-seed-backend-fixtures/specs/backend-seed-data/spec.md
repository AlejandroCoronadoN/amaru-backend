## ADDED Requirements

### Requirement: Seed script creates a user and generates an applet

`scripts/seed.sh` SHALL register a new user, authenticate, and call
`POST /data/generate_applet` with valid test encryption keys to populate
the running stack with at least one workspace, one applet, five activities,
five flows, and schedule events.

#### Scenario: Fresh stack seeding

- **WHEN** the Docker Compose stack is running with migrations applied and
  `scripts/seed.sh` is executed
- **THEN** the script exits 0, prints the created user email, applet ID,
  and owner workspace ID

#### Scenario: Stack not running

- **WHEN** `scripts/seed.sh` is executed and the backend is not reachable
- **THEN** the script exits non-zero and prints an error within 5 seconds

### Requirement: Seed script uses upstream test encryption keys

The script SHALL embed the `TEST_PUBLIC_KEY`, `TEST_PRIME`, and `TEST_BASE`
values from `src/apps/applets/tests/constants.py` directly, requiring no
Python runtime or venv activation.

#### Scenario: No Python dependency

- **WHEN** `scripts/seed.sh` is executed in an environment without a Python
  venv active
- **THEN** the script still succeeds (only `curl` and `jq` are required)

### Requirement: Seed script is re-runnable

Each invocation SHALL create a new timestamped user and applet so the script
can be run multiple times without conflicts.

#### Scenario: Second invocation

- **WHEN** `scripts/seed.sh` is run twice in succession
- **THEN** both runs exit 0 and each creates a distinct user and applet

### Requirement: Seed output is machine-parseable

The script SHALL export `SEED_EMAIL`, `SEED_TOKEN`, `SEED_OWNER_ID`, and
`SEED_APPLET_ID` so downstream scripts (e.g., `integration.sh`) can source
the output.

#### Scenario: Sourcing seed output

- **WHEN** the output of `seed.sh` is evaluated by a downstream script
- **THEN** `SEED_EMAIL`, `SEED_TOKEN`, `SEED_OWNER_ID`, and `SEED_APPLET_ID`
  are set to non-empty values
