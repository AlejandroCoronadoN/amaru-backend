## Context

`amaru-backend` was forked from `mindlogger-backend-refactor` many months ago
and has not tracked upstream since. The divergences are summarised in the
proposal: Pipenv vs `uv`, Pydantic v1 vs v2, FastAPI 0.116 vs 0.124, Python
3.10 vs 3.13, and an extra `src/apps/girderformindlogger/` module. Upstream
has also evolved its `docker-compose.yaml` (live reload via Compose watch,
arbitrary DB).

No Amaru-specific API layer currently sits on top — the fork is mostly a
stale copy plus the `girderformindlogger` module. That means we can treat the
realignment as "replace the floor" rather than "merge two trees of changes",
which is a much safer operation.

## Goals / Non-Goals

**Goals**
- One consistent backend whose `src/` is byte-compatible with the current
  upstream `mindlogger-backend-refactor` tag.
- `docker compose up` brings the stack up cold on a developer laptop.
- Automated smoke path: migrations run, `/healthcheck` returns 200, a seeded
  user can log in, and a dummy applet can be created.
- Upstream updates in the future can be pulled in mechanically (no hand-merge
  of Pydantic v1 vs v2 ever again).

**Non-Goals**
- Introducing Amaru-specific endpoints or models in this change.
- Frontend work, Copilot/AWS deployment, CI changes.
- Porting the mobile app or report server.
- Preserving the old `girderformindlogger` module if it has no consumers — we
  will investigate and decide during the change, not commit to it now.

## Decisions

**D1. Wholesale copy, not incremental upgrade.**
We replace `amaru-backend/src/` with upstream `src/` rather than migrating
Pydantic v1 → v2 in place. Rationale: the incremental path is a multi-week
slog with high risk of silent regressions; a clean replace is a single diff.
Alternatives considered: (a) in-place Pydantic codemod — rejected, slow and
error-prone; (b) keep two backends side by side — rejected, doubles cost.

**D2. `uv` becomes the only dependency tool.**
Delete `Pipfile` + `Pipfile.lock`. Commit `pyproject.toml`, `uv.lock`, and
`.python-version` from upstream. Rationale: upstream already uses it; split
toolchains are a source of drift.

**D3. Preserve Amaru-specific artifacts explicitly, not by default.**
Before deleting, we enumerate what's Amaru-only:
- `src/apps/girderformindlogger/` (audit callers first).
- Any diffs in `src/config/` or `src/apps/shared/` vs upstream.
- `.env` contents (not template).
Everything else is considered stale and replaced.

**D4. Keep `amaru-backend` as the path; do not rename.**
Rationale: existing Copilot configs, IDE bookmarks, and Docker service names
all reference this path.

**D5. Docker Compose becomes the only supported local path.**
Rationale: upstream's Compose file is the canonical development contract,
including live reload and MinIO. Running outside Docker is fine but
unsupported — we do not maintain a virtualenv workflow.

**D6. Smoke verification lives in `amaru-backend/scripts/smoke.sh`.**
A single script that calls `curl` against the running stack and exits non-zero
on failure. Rationale: easier to eyeball and re-run than a pytest suite for
a bring-up scenario.

## Risks / Trade-offs

- [Risk] `girderformindlogger` is still being called from something we miss →
  Mitigation: grep for imports under `src/apps/` + `src/infrastructure/`
  before deleting; if any consumers exist, keep the module.
- [Risk] Amaru-specific `.env` keys are lost when reconstructing from upstream
  `.env.default` → Mitigation: diff current `.env` against upstream
  `.env.default` and carry over everything that's Amaru-only.
- [Risk] Existing Alembic migration history diverges from upstream → Mitigation:
  upstream ships complete migrations; start from upstream's migration graph,
  drop any Amaru-only migrations only after confirming no schema reliance.
- [Risk] Developers on Python 3.10 break → Mitigation: pin `.python-version`
  to 3.13 and document via `README.md`.
- [Trade-off] Wholesale replace loses our local git history for files that
  existed before → Acceptable; we keep the history in git.

## Migration Plan

1. Freeze: commit any uncommitted work in `amaru-backend/`.
2. Audit: grep for `girderformindlogger` imports; diff `src/config/` and
   `.env` against upstream; list Amaru-only files.
3. Replace: `rsync` upstream `src/`, compose/, Docker/tooling files into
   `amaru-backend/`, overwriting.
4. Re-apply: add back the Amaru-only files enumerated in step 2.
5. Reconstruct env: merge upstream `.env.default` with current `.env`.
6. Build: `docker compose build && docker compose up -d`.
7. Migrate: `make migrate` (or upstream's equivalent).
8. Smoke: run `scripts/smoke.sh`.
9. Commit + move on to the next change.

**Rollback:** every step above is in its own commit; `git revert` back to the
pre-alignment commit restores the previous fork.

## Open Questions

- Does any current Amaru code actually use `girderformindlogger`? If no,
  drop it during step 4.
- Do we want to squash the upstream Alembic migrations into a single
  "baseline" migration for Amaru, or keep the full history? Default: keep
  full history; revisit if it causes pain.
- Will the existing `.env` secrets survive the upgrade, or do any need
  regeneration (e.g. JWT signing keys)? Assumed fine until proven otherwise.
