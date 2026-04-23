## Context

The frontend monorepo has three apps running on different ports, all
sharing the same FastAPI backend on port 8000. The landing page (4000)
is the public entry point but currently has zero backend integration.
The legacy landing page had a full psychologist directory backed by
Firebase — we are rebuilding this against the MindLogger backend API.

## Goals / Non-Goals

**Goals:**
- Landing page displays real psychologist data from the backend.
- Users can browse psychologists and view detailed profiles.
- CTAs guide patients to web app and psychologists to admin app.
- Seed script creates a testable ecosystem in one command.
- Full E2E journey is documented and verifiable.

**Non-Goals:**
- Authentication on the landing page.
- Multi-step forms (asesoría, profile) — separate change.
- Production deployment or HTTPS configuration.
- Shared component library across apps.

## Decisions

### D1 — Public API endpoints (not reusing authenticated workspace API)

The backend's workspace/user APIs require authentication. Rather than
exposing internal APIs publicly, we add a dedicated `GET /public/psychologists`
endpoint that returns only public-safe fields. This keeps the security model
intact and gives the landing page exactly what it needs.

*Alternative*: Proxy through a BFF (backend-for-frontend) — overkill
for local dev with 3 ports on localhost.

### D2 — Landing page has NO auth state

The landing page is a pure marketing/directory site. All auth flows
happen on the web app (patients) or admin app (psychologists). The
landing page uses `window.location.href` to redirect users. This avoids
duplicating Redux/token management infrastructure.

*Alternative*: Implement login on landing with cross-origin token
handoff — complex, fragile, and unnecessary when web/admin already
have complete auth flows.

### D3 — Psychologist data model maps to workspace owners

In the MindLogger model, a "psychologist" is a user who owns a workspace
with published applets. The public API queries `UserWorkspaceSchema` joined
with `UserSchema` to find these users. Psychologist-specific metadata
(bio, specialization, certifications) is stored in `UserAppletAccessSchema.meta`
or a new `psychologist_profiles` table if needed.

For MVP, the seed script sets up users with known metadata, and the public
API returns this data. Schema evolution can happen later.

### D4 — React Router for landing page

The landing page adds `react-router-dom` (already in package.json) with
three routes: `/` (marketing), `/psicologas` (directory), `/psicologas/:slug`
(profile). The existing marketing sections are extracted into a `LandingPage`
component.

### D5 — Seed creates roles via existing invitation API

The seed script uses `POST /invitations/{applet_id}/respondent` to assign
the patient as a respondent to a psychologist's applet. This exercises the
real invitation flow rather than directly inserting database records.

## Risks / Trade-offs

- **Public API exposes user data** → mitigated by returning only
  public-safe fields (no email, no internal UUIDs beyond slug).
- **Seed script is bash** → fragile for complex multi-user flows.
  Acceptable for local dev; a Python seed script would be better long-term.
- **Psychologist metadata model** → MVP uses hardcoded seed data.
  A proper profile model should be designed for production.
