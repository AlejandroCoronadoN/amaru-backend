## ADDED Requirements

### Requirement: Web app runs from monorepo

The web app at `apps/web` SHALL be a copy of `mindlogger-web-refactor/`
that starts successfully via `yarn dev` on port 4001.

#### Scenario: Web dev server starts

- **WHEN** `yarn dev` is run in `apps/web` (or `yarn dev:web` from root)
- **THEN** the Vite dev server starts on port 4001 and serves the web UI

### Requirement: Web app connects to Amaru backend

The web app SHALL be configured to make API calls to
`http://localhost:8000`.

#### Scenario: Web login reaches backend

- **WHEN** a user navigates to `http://localhost:4001/login` and submits
  the login form with valid credentials
- **THEN** the app calls `POST http://localhost:8000/auth/login` and
  the user is authenticated

### Requirement: Activity completion works

The web app SHALL allow authenticated users to view assigned applets,
launch activities, and submit responses.

#### Scenario: Complete an activity

- **WHEN** a logged-in respondent opens an assigned applet, launches an
  activity, answers all items, and submits
- **THEN** the response is stored in the backend and visible in the
  admin data view

### Requirement: User registration works

The web app SHALL support new user registration through the signup page.

#### Scenario: Register new user

- **WHEN** a user navigates to `http://localhost:4001/signup` and fills
  in email, password, first name, last name
- **THEN** the user account is created in the backend and the user can
  log in
