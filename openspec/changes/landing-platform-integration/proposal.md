## Why

The three Amaru frontend services (landing, web, admin) are not interconnected.
The landing page is a static marketing site with no backend integration. Users
cannot discover psychologists, view profiles, or be guided into the correct
service to register. The legacy `amaru-landingpage` had a psychologist directory,
profile pages, and consultation forms — none of which were ported to the new
MUI v5 landing page.

## What Changes

- **Expand `seed.sh`** to create a complete ecosystem: 2 psychologists with
  applets, 1 patient invited as respondent. All credentials exported.
- **Add `GET /public/psychologists` backend API** — unauthenticated endpoints
  that return psychologist profiles (name, bio, specialization, slug) for the
  landing page to consume.
- **Add psychologist directory to landing** — `/psicologas` route showing a
  grid of psychologist cards, and `/psicologas/:slug` for individual profiles.
  Built with MUI v5, fetching data from the public API.
- **Connect CTAs across services** — "Agenda tu asesoría" redirects patients
  to the web app signup. "Registrarse como psicóloga" redirects to admin signup.
  Landing page never handles auth; it delegates to the appropriate service.
- **Rewrite `E2E_CHECKLIST.md`** to document the full cross-service user
  journey with verification steps.

### Non-goals

- Login/signup/auth on the landing page — patients and psychologists register
  on web and admin respectively.
- Asesoría multi-step form — deferred until backend endpoints are designed.
- Payment/Stripe integration — deferred to a later change.
- Mobile responsive polish — basic MUI responsiveness only.

## Capabilities

### New Capabilities

- `public-psychologist-api`: Unauthenticated backend endpoints serving
  psychologist profiles for public consumption.
- `landing-psychologist-directory`: Landing page routes `/psicologas` and
  `/psicologas/:slug` with card grid and full profile views.
- `seed-ecosystem`: Expanded seed script creating 2 psychologists, applets,
  and 1 invited patient for E2E testing.
- `cross-service-cta`: All landing page CTAs redirect to the correct service
  (web for patients, admin for psychologists).

### Modified Capabilities

- `landing-page-scaffold`: Updated with React Router, API client, and
  environment configuration.

## Impact

- **Backend**: New `src/apps/public/` module with router and service.
  Register in `main.py`. No database migrations needed.
- **Landing app**: New dependencies (axios), new pages and components,
  routing added, environment variables added.
- **Seed script**: Significantly expanded. Old seed output format changes
  (more variables exported).
- **E2E checklist**: Completely rewritten.
