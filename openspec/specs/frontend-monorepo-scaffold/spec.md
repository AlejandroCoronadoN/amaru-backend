## ADDED Requirements

### Requirement: Yarn workspaces monorepo at amaru-frontend/

The `amaru-frontend/` directory SHALL be a Yarn 1 classic workspaces
monorepo with `apps/landing`, `apps/web`, and `apps/admin` declared
in the root `package.json` workspaces array.

#### Scenario: yarn install from root

- **WHEN** `yarn install` is run from `amaru-frontend/`
- **THEN** all three apps' dependencies are installed and each app's
  `node_modules` is populated

### Requirement: Root dev scripts

The root `package.json` SHALL include scripts to start each app
individually and all apps concurrently.

#### Scenario: Start all apps

- **WHEN** `yarn dev` is run from the monorepo root
- **THEN** all three dev servers start on ports 3000, 3001, and 3002

#### Scenario: Start individual app

- **WHEN** `yarn dev:admin` is run from the monorepo root
- **THEN** only the admin app starts on port 3002
