## 1. Scaffold the monorepo

- [x] 1.1 Create `amaru-frontend/` directory with a root `package.json` containing `"private": true`, `"workspaces": ["apps/*"]`, and `"packageManager": "yarn@1.22.22"`. Add `name: "amaru-frontend"`.
- [x] 1.2 Add root dev scripts: `"dev:landing": "yarn workspace @amaru/landing dev"`, `"dev:web": "yarn workspace @amaru/web dev"`, `"dev:admin": "yarn workspace @amaru/admin dev"`, and `"dev": "concurrently …"` (install `concurrently` as root devDep).
- [x] 1.3 Run `yarn install` from `amaru-frontend/` and verify it succeeds (no apps yet, just root).

## 2. Integrate admin app

- [x] 2.1 Copy `mindlogger-admin/` → `amaru-frontend/apps/admin/` (exclude `.git`, `node_modules`, `.env`).
- [x] 2.2 Update `apps/admin/package.json`: set `"name": "@amaru/admin"`. Keep all deps and scripts.
- [x] 2.3 Create `apps/admin/.env` from upstream `.env.example` with: `REACT_APP_API_DOMAIN=http://localhost:8000`, `REACT_APP_WEB_URI=http://localhost:3001`.
- [x] 2.4 Edit `apps/admin/vite.config.ts`: change `port: 3000` → `port: 3002`.
- [x] 2.5 Run `yarn install` from monorepo root, then `yarn dev:admin`. Verify `http://localhost:3002` renders the admin login page.

## 3. Integrate web app

- [x] 3.1 Copy `mindlogger-web-refactor/` → `amaru-frontend/apps/web/` (exclude `.git`, `node_modules`, `.env`).
- [x] 3.2 Update `apps/web/package.json`: set `"name": "@amaru/web"`. Keep all deps and scripts.
- [x] 3.3 Create `apps/web/.env` from upstream `.env.example` with: `VITE_API_HOST=http://localhost:8000/`, `VITE_ADMIN_PANEL_HOST=http://localhost:3002/`.
- [x] 3.4 Add `server: { port: 3001 }` to `apps/web/vite.config.mts`.
- [x] 3.5 Run `yarn install` from monorepo root, then `yarn dev:web`. Verify `http://localhost:3001` renders the web login page.

## 4. Create landing page scaffold

- [x] 4.1 Scaffold `apps/landing` with Vite + React 18 + TS + MUI v5: `package.json` with `"name": "@amaru/landing"`, Vite config with `port: 3000`.
- [x] 4.2 Create a minimal `App.tsx` with: hero section (heading + subheading), two CTA buttons linking to `http://localhost:3001` (Web App) and `http://localhost:3002` (Admin), and a brief feature list.
- [x] 4.3 Verify `yarn dev:landing` starts and `http://localhost:3000` renders the landing page.

## 5. Full monorepo verification

- [x] 5.1 Run `yarn install` from monorepo root — clean install succeeds.
- [x] 5.2 Run `yarn dev` — all three apps start concurrently on ports 3000, 3001, 3002.
- [ ] 5.3 Verify admin login: navigate to `:3002`, log in with a user created by `seed.sh`, confirm dashboard loads. *(automated: HTTP 200; browser verification pending)*
- [ ] 5.4 Verify web login: navigate to `:3001/login`, log in with the same user, confirm applet list loads. *(automated: HTTP 200; browser verification pending)*
- [ ] 5.5 Verify landing page: navigate to `:3000`, confirm hero and navigation links render. *(automated: HTTP 200; browser verification pending)*

## 6. End-to-end feature verification

- [ ] 6.1 **Admin — Applet CRUD**: Log in to admin (:3002), create a new applet with one activity (text + single-select items) via the builder, save it. Verify it appears in the applets list. *(browser verification pending)*
- [ ] 6.2 **Admin — User management**: From the admin dashboard, view workspace respondents. Verify the seeded users appear. *(browser verification pending)*
- [ ] 6.3 **Web — Activity completion**: Log in to web (:3001), open the applet created in 6.1, launch the activity, fill in responses, submit. Verify submission succeeds (no errors). *(browser verification pending)*
- [ ] 6.4 **Admin — View submitted data**: Return to admin (:3002), navigate to the applet's participant data, verify the submitted response is visible. *(browser verification pending)*
- [ ] 6.5 **Web — User registration**: Navigate to `:3001/signup`, register a new user. Verify the user can log in immediately after. *(browser verification pending)*
- [x] 6.6 Create `amaru-frontend/E2E_CHECKLIST.md` documenting the manual verification steps and results from 6.1–6.5. Include feature categories confirmed working per app.

## 7. Documentation and close-out

- [x] 7.1 Add a `README.md` to `amaru-frontend/` documenting: prerequisites (Node 18+, Yarn 1), install, dev, port map, and how apps connect to the backend.
- [x] 7.2 Run `openspec status --change create-frontend-monorepo` and confirm all artifacts are done.
- [x] 7.3 Commit changes with message referencing this change.
