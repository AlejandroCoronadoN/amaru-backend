## Context

The backend is aligned and running on port 8000 with full API coverage.
Two upstream frontend apps exist as read-only references:

- `mindlogger-admin/` — React 18, Vite 6, MUI v5, TS, Yarn 1.
  Uses `REACT_APP_*` env vars. Features: applet builder, activity
  editor, scheduling, data viz, user/workspace management, MFA.
- `mindlogger-web-refactor/` — React 18, Vite 7, MUI v5, TS, Yarn 1.
  Uses `VITE_*` env vars. Features: survey taking, activity flows,
  invitations, multi-informant, EHR/Prolific integrations.

The old `amaru-landingpage/` is React 16 / CRA / Firebase / Stripe —
completely different stack. We will not reuse its code; we build a
minimal landing page from scratch using the modern stack.

## Goals / Non-Goals

**Goals:**
- All three apps installable and runnable with a single `yarn install`
  at the monorepo root.
- Admin and web apps connect to `http://localhost:8000` out of the box.
- End-to-end flow verified: create user, create applet, take activity.
- Landing page provides navigation to admin and web apps.

**Non-Goals:**
- Hoisting shared dependencies across apps (polish task for later).
- Shared component library between apps.
- Rebranding or theming changes.
- CI/CD pipeline setup.

## Decisions

### D1 — Yarn 1 classic workspaces (not Yarn 3 or npm)

Both upstream apps already use Yarn 1. Staying on Yarn 1 avoids
PnP/nodeLinker issues and keeps lockfile compatibility. The monorepo
root `package.json` declares `workspaces: ["apps/*"]`.

*Alternative*: Yarn 3 with `nodeLinker: node-modules` — works but
introduces `.yarnrc.yml` complexity with no benefit for 3 apps.

### D2 — Copy apps, don't symlink or submodule

We copy `mindlogger-admin/` and `mindlogger-web-refactor/` into
`apps/admin` and `apps/web` respectively. This makes the monorepo
self-contained and avoids git submodule friction.

*Alternative*: Git submodules — cleaner upstream tracking but painful
daily workflow and breaks Yarn workspaces resolution.

### D3 — Env-var based API URL configuration

- `apps/admin`: `VITE_API_URL=http://localhost:8000` (admin uses Vite
  now after their migration; check for `REACT_APP_` fallback).
- `apps/web`: `VITE_BASE_URL=http://localhost:8000` (standard Vite env).
- `apps/landing`: `VITE_API_URL=http://localhost:8000` (if needed).

Each app gets its own `.env` file sourced from its `.env.default` plus
Amaru overrides.

### D4 — Ports: landing 3000, web 3001, admin 3002

Matches the port allocation in `DOCUMENTATION.md`. Each app's Vite
config sets `server.port` explicitly.

### D5 — Landing page is minimal (scaffold only)

The landing page is a single-page Vite + React 18 + TS + MUI v5 app
with: hero section, feature cards, and CTA buttons linking to the admin
(`/admin` → `:3002`) and web (`/web` → `:3001`) apps. No Firebase, no
Stripe, no blog system. Those can be added in a later change if needed.

### D6 — CORS already permissive for local dev

The backend `.env` has `CORS__ALLOW_ORIGINS=*` and
`CORS__ALLOW_ORIGIN_REGEX=https?://localhost:\d+`. No backend changes
needed for local dev.

## Risks / Trade-offs

- **Large copy** → `apps/admin` and `apps/web` will each be ~100MB
  including `node_modules` after install. Acceptable for a monorepo.
- **Upstream drift** → copied apps will diverge from upstream over time.
  Mitigated by keeping upstream dirs as read-only references and
  re-syncing periodically.
- **Env var naming** → admin may use `REACT_APP_*` in some places and
  `VITE_*` in others (migration in progress). Need to verify which
  vars the running app actually reads.
