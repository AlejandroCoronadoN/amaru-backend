## ADDED Requirements

### Requirement: Full-loop E2E checklist passes

A manual verification checklist SHALL confirm the complete flow across
all three frontend apps and the backend.

#### Scenario: Register → Admin login → Create applet → Web login → Take activity

- **WHEN** the following steps are performed in order:
  1. Register a user via web app signup (:3001/signup)
  2. Log in to admin app (:3002) with the same credentials
  3. Create an applet with one activity in the admin builder
  4. Log in to web app (:3001) with the same credentials
  5. Open the assigned applet and complete the activity
  6. Return to admin app and view the participant's data
- **THEN** each step succeeds, data flows through the backend, and the
  response is visible in the admin data view

### Requirement: Checklist script documents all verifiable features

The E2E checklist SHALL enumerate the core feature categories that work
end-to-end, grouped by app.

#### Scenario: Admin features verified

- **WHEN** the checklist is executed for the admin app
- **THEN** the following categories are confirmed working:
  authentication (login, MFA), applet CRUD (create, edit, duplicate,
  delete), activity builder (items, flows), scheduling, user management
  (invite, roles), and workspace management

#### Scenario: Web features verified

- **WHEN** the checklist is executed for the web app
- **THEN** the following categories are confirmed working:
  authentication (login, signup, password reset), applet listing,
  activity completion, flow completion, and invitation acceptance
