## ADDED Requirements

### Requirement: Landing page runs on port 3000

The landing page at `apps/landing` SHALL be a Vite + React 18 + TS +
MUI v5 application that starts on port 3000.

#### Scenario: Landing dev server starts

- **WHEN** `yarn dev` is run in `apps/landing` (or `yarn dev:landing`
  from root)
- **THEN** the Vite dev server starts on port 3000 and serves the
  landing page

### Requirement: Landing page provides navigation

The landing page SHALL include visible links/buttons to the admin app
(port 3002) and the web app (port 3001).

#### Scenario: Navigate to admin

- **WHEN** a user clicks the "Admin" link on the landing page
- **THEN** the browser navigates to `http://localhost:3002`

#### Scenario: Navigate to web app

- **WHEN** a user clicks the "Web App" link on the landing page
- **THEN** the browser navigates to `http://localhost:3001`

### Requirement: Landing page has hero section

The landing page SHALL display a hero section with a title, description,
and call-to-action.

#### Scenario: Hero renders

- **WHEN** a user loads `http://localhost:3000`
- **THEN** the page displays a hero section with a heading and at least
  one CTA button
