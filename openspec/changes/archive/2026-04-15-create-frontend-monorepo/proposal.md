## Why

The Amaru project needs a unified frontend that provides the full
MindLogger feature set — applet building (135+ admin features), survey
taking (50+ web features), and a new Amaru-branded landing page. The
existing `amaru-landingpage` is a React 16 / CRA / Firebase app that
cannot serve as the admin or web respondent interface. The upstream
`mindlogger-admin` and `mindlogger-web-refactor` already implement
everything we need. Integrating them as-is into a Yarn workspaces
monorepo gives us full functionality immediately.

## What Changes

- **Create `amaru-frontend/`** as a Yarn 1 (classic) workspaces monorepo
  with `apps/landing`, `apps/web`, and `apps/admin`.
- **Copy `mindlogger-web-refactor/` → `apps/web`** (React 18, Vite 7,
  MUI v5, TS). Configure to run on port 3001, pointing at
  `http://localhost:8000` for API.
- **Copy `mindlogger-admin/` → `apps/admin`** (React 18, Vite 6, MUI v5,
  TS). Configure to run on port 3002, pointing at `http://localhost:8000`.
- **Scaffold `apps/landing`** as a new Vite + React 18 + TS + MUI v5 app
  on port 3000 with a minimal landing page (hero, features, CTA linking
  to `/admin` and `/web`).
- **Add root `docker-compose.override.yaml`** or scripts so all three
  frontends can be started alongside the backend.
- **Verify end-to-end**: admin login → create applet → web login →
  complete activity → see data in admin.

### Non-goals

- Rebranding (logos, colours, copy) — deferred to a later change.
- Replacing Firebase/Stripe integrations from the old landing page — the
  new landing is a simple static page for now.
- Modifying any upstream source code in `mindlogger-admin` or
  `mindlogger-web-refactor`.
- Running the full upstream test suites (unit tests stay as-is; we
  verify with manual E2E checks).

## Capabilities

### New Capabilities

- `frontend-monorepo-scaffold`: Yarn workspaces monorepo with three apps,
  shared root config, and dev scripts to start/stop all frontends.
- `admin-app-integration`: mindlogger-admin running at :3002, connected
  to the Amaru backend, with full applet CRUD and user management.
- `web-app-integration`: mindlogger-web-refactor running at :3001,
  connected to the Amaru backend, with survey taking and activity flows.
- `landing-page-scaffold`: Minimal Vite + React 18 landing page at :3000
  with navigation to admin and web apps.
- `frontend-backend-e2e-verification`: Manual checklist verifying the
  full loop: register → login (admin) → create applet → login (web) →
  take activity → view data (admin).

### Modified Capabilities

_(none)_

## Impact

- **New directory**: `amaru-frontend/` (monorepo root)
- **Replaced directory**: `amaru-landingpage/` will be superseded (can
  be deleted or archived after this change)
- **Backend config**: may need CORS updates in `.env` for ports 3000-3002
- **Dependencies**: Yarn 1, Node 18+, Vite
