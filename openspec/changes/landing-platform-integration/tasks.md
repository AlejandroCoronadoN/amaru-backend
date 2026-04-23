## 1. E2E Checklist & Documentation

- [x] 1.1 Rewrite `amaru-frontend/E2E_CHECKLIST.md` with full cross-service user journey covering landing, web, admin, and backend verification. Include seed ecosystem description and port map.

## 2. Seed Ecosystem

- [ ] 2.1 Expand `amaru-backend/scripts/seed.sh` to create Psychologist 1: register user, login, create workspace, generate 2 applets (intake questionnaire + therapy sessions). Export `PSYCH1_EMAIL`, `PSYCH1_PASSWORD`, `PSYCH1_TOKEN`, `PSYCH1_OWNER_ID`.
- [ ] 2.2 Add Psychologist 2 to seed: register user, login, generate 1 applet. Export `PSYCH2_EMAIL`, `PSYCH2_PASSWORD`, `PSYCH2_TOKEN`, `PSYCH2_OWNER_ID`.
- [ ] 2.3 Add Patient to seed: register user, login. Invite patient as respondent to Psychologist 1's first applet via `POST /invitations/{applet_id}/respondent`. Export `PATIENT_EMAIL`, `PATIENT_PASSWORD`.
- [ ] 2.4 Verify: run `seed.sh` against a fresh backend, confirm all users exist and patient can see invited applet.

## 3. Backend — Public Psychologist API

- [ ] 3.1 Create `amaru-backend/src/apps/public/__init__.py` and `router.py` with `GET /public/psychologists` (list) and `GET /public/psychologists/{slug}` (detail). No authentication required.
- [ ] 3.2 Create `amaru-backend/src/apps/public/service.py` that queries workspace owners and returns public-safe profile data (name, bio, specialization, slug, applet count).
- [ ] 3.3 Register the public router in `amaru-backend/src/main.py`.
- [ ] 3.4 Verify: `curl http://localhost:8000/public/psychologists` returns JSON array with seeded psychologist data.

## 4. Landing Page — API Layer & Routing

- [ ] 4.1 Create `apps/landing/.env` with `VITE_API_HOST`, `VITE_WEB_APP_URL`, `VITE_ADMIN_APP_URL`. Update `src/vite-env.d.ts` with `ImportMetaEnv` type declarations.
- [ ] 4.2 Install `axios` in the landing app: add to `package.json` dependencies, run `yarn install`.
- [ ] 4.3 Create `src/api/axios.ts` (minimal axios instance with `baseURL` from env, no auth interceptors) and `src/api/types.ts` (psychologist data types).
- [ ] 4.4 Wrap `main.tsx` with `BrowserRouter`. Refactor `App.tsx` to use `<Routes>` with three routes: `/` → LandingPage, `/psicologas` → PsychologistsPage, `/psicologas/:slug` → PsychologistProfilePage.
- [ ] 4.5 Extract existing marketing sections from `App.tsx` into `src/pages/LandingPage.tsx`.
- [ ] 4.6 Verify: `yarn dev:landing` starts, `http://localhost:4000/` renders marketing page, `/psicologas` renders (empty state or loading).

## 5. Landing Page — Psychologist Directory & Profiles

- [ ] 5.1 Create `src/sections/PsychologistCard.tsx`: MUI Card with avatar, name, specialization, rating, bio excerpt, "Ver perfil" link.
- [ ] 5.2 Create `src/pages/PsychologistsPage.tsx`: fetches `GET /public/psychologists`, renders grid of PsychologistCard components with loading/error states.
- [ ] 5.3 Create `src/sections/PsychologistProfile.tsx`: full profile layout with hero, specialization chips, bio, education, certifications, experience, availability, CTA.
- [ ] 5.4 Create `src/pages/PsychologistProfilePage.tsx`: fetches `GET /public/psychologists/{slug}`, renders PsychologistProfile with loading/error/not-found states.
- [ ] 5.5 Add psychologist-related content strings to `src/content.ts` (section titles, labels, CTA text).
- [ ] 5.6 Verify: with backend running and seeded, `/psicologas` shows psychologist cards, clicking opens profile page.

## 6. Cross-Service CTAs

- [ ] 6.1 Update `src/sections/Navbar.tsx`: add "Psicólogas" nav link to `/psicologas`, replace auth buttons with "Soy paciente" → web signup and "Soy psicóloga" → admin signup.
- [ ] 6.2 Update `src/sections/Hero.tsx`: primary CTA → `VITE_WEB_APP_URL/signup`, secondary CTA → `/psicologas`.
- [ ] 6.3 Update `src/sections/Pricing.tsx`: "Comenzar" buttons → `VITE_WEB_APP_URL/signup`.
- [ ] 6.4 Update `src/sections/Footer.tsx`: add Psicólogas link, update platform links to web/admin URLs.
- [ ] 6.5 Update `src/content.ts` with new CTA labels and URLs.
- [ ] 6.6 Verify: all CTAs redirect to correct service URLs.

## 7. E2E Verification

- [ ] 7.1 Run full seed script, start all services, walk through landing → psychologist profile → CTA → web signup.
- [ ] 7.2 Log into admin as Psychologist 1, verify workspace and applets.
- [ ] 7.3 Log into web as Patient, verify invited applet appears.
- [ ] 7.4 Update `E2E_CHECKLIST.md` with pass/fail results.
- [ ] 7.5 Clear Vite cache and verify landing cold start < 500ms.
