---
name: AntAtlas backend project context
description: Location, structure, and build details for the AntAtlas backend monorepo
type: project
---

The AntAtlas backend lives at `/Users/vozinkovskyi/dev/antatlas/backend/` as a pnpm monorepo (do NOT touch `antatlas-app/` or `antatlas-navigator/` — existing React frontends).

**Run pnpm via:** `/Users/vozinkovskyi/dev/antatlas/backend/node_modules/.ignored/pnpm/bin/pnpm.cjs`
(pnpm is installed locally, not globally; it moves itself to `.ignored/` on first workspace install)

**Packages:** `@antatlas/shared`, `@antatlas/api`, `@antatlas/worker`

**Build all:** `pnpm -r build`
**Prisma generate:** `pnpm --filter @antatlas/shared exec prisma generate` (requires DATABASE_URL env)
**Schema:** `packages/shared/prisma/schema.prisma`

**Why:** Full backend spec at `/Users/vozinkovskyi/Downloads/ANTATLAS_BACKEND_SPEC.md` — all 9 phases implemented and building clean as of 2026-03-30.
**How to apply:** When working in this repo, use the local pnpm binary path above and remember the backend is isolated in the `backend/` subfolder.
