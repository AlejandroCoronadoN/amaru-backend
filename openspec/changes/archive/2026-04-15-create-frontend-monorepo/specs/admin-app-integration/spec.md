## ADDED Requirements

### Requirement: Admin app runs from monorepo

The admin app at `apps/admin` SHALL be a copy of `mindlogger-admin/`
that starts successfully via `yarn dev` on port 3002.

#### Scenario: Admin dev server starts

- **WHEN** `yarn dev` is run in `apps/admin` (or `yarn dev:admin` from root)
- **THEN** the Vite dev server starts on port 3002 and serves the admin UI

### Requirement: Admin app connects to Amaru backend

The admin app SHALL be configured to make API calls to
`http://localhost:8000` (the Amaru backend).

#### Scenario: Admin login reaches backend

- **WHEN** a user navigates to `http://localhost:3002` and submits the
  login form with valid credentials
- **THEN** the app calls `POST http://localhost:8000/auth/login` and
  the user is authenticated

### Requirement: Applet CRUD works through admin

The admin app SHALL support creating, editing, and deleting applets
against the running backend.

#### Scenario: Create applet via builder

- **WHEN** a logged-in admin user navigates to the builder, creates
  an applet with one activity, and saves
- **THEN** the applet appears in the dashboard applet list and exists
  in the backend database

### Requirement: User and workspace management works

The admin app SHALL support inviting users, managing roles, and
viewing workspace respondents.

#### Scenario: View workspace respondents

- **WHEN** a logged-in admin navigates to the respondents page
- **THEN** the app displays all respondents for the current workspace
