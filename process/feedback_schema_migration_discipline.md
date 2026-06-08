---
name: feedback-schema-migration-discipline
description: "Schema is the most expensive thing to change wrong. Rules: expand/contract, never drop a column in the same deploy that stops writing it, backfills as jobs not migrations, every migration is forward-only and reviewed for prod-safe locks."
metadata:
  node_type: memory
  type: feedback
  last_validated: 2026-06-08
---

A bad migration is the one bug class that can produce silent data loss with zero alerts. AntAtlas has 42 Prisma models and growing; every customer pilot adds production data that must survive every schema change. The cost of a botched migration scales with customer count and is asymmetric: a good migration is invisible, a bad one is unrecoverable.

**Why:** AntAtlas 2026-06-07. CLAUDE.md already encodes hard-won lessons (drift workflow, `pnpm db:generate` after every schema change, never edit migration SQL manually, `pnpm db:push` is dev-only). What's missing is the production-deploy discipline: how to safely add columns, drop columns, change types, rename, and backfill once there are real customers whose data must not be lost or downtime'd.

**How to apply:**

- **Expand → migrate → contract is mandatory for any destructive change.** Three deploys minimum for any column drop, rename, or type change:
  1. **Expand**: add the new shape alongside the old. App reads either, writes both.
  2. **Migrate**: backfill data from old to new shape (as a job, not as inline SQL in a migration — see below). App reads new, writes both.
  3. **Contract**: stop writing the old shape, then in a later migration drop it.
  Never collapse these. The "let's just drop it, it's not used" PR is how production data dies.
- **Backfills run as BullMQ jobs, not inside migrations.** A migration that backfills 10M rows takes the table lock for the entire duration and times out the deploy. A job: batches updates (1K rows / batch), respects backpressure, is resumable, observable, and cancellable. Backfill jobs are first-class code — they get reviewed, tested, and logged.
- **Migrations are forward-only in prod.** Prisma supports `migrate reset` only in dev (CLAUDE.md correctly forbids `db:push` in non-dev). Every prod migration must be applyable to all environments without a "rollback migration" — if you need to undo, that's a NEW migration.
- **Every new migration is reviewed for lock behavior** before merge. Postgres rules:
  - `ALTER TABLE ... ADD COLUMN` with no default: instant, safe.
  - `ALTER TABLE ... ADD COLUMN ... DEFAULT <value>` on PG ≥11: instant for the metadata, but check for `NOT NULL` semantics.
  - `ALTER TABLE ... ADD COLUMN ... NOT NULL DEFAULT <value>` on PG ≥11: instant. On <11: rewrites the table, takes ACCESS EXCLUSIVE lock for the duration. AntAtlas is on modern PG; verify in `docker compose` config.
  - Adding a unique index: use `CREATE INDEX CONCURRENTLY` (Prisma migration may need raw SQL escape) on tables >1M rows.
  - Adding a foreign key: validates existing rows by default — lock. Add as `NOT VALID`, then `VALIDATE CONSTRAINT` separately.
- **`prisma migrate dev` reports drift → follow the recovery workflow in CLAUDE.md.** Never reach for `db:push` as a shortcut. The drift recovery (`migrate diff` → write SQL → `migrate resolve --applied`) is the only safe path.
- **Schema is the source of truth for shared types** — TS types are derived, never written by hand from looking at the schema. Always `pnpm db:generate` after schema edits before running anything else.
- **Every schema change updates `packages/shared`** consumers. Don't leave the worker on an old Prisma client; mismatched clients between API and worker = runtime errors.
- **Reversibility check** for every migration in PR description: "if this ships and we discover a bug 1 hour later, what's the recovery path?" If the answer is "we lose data", redesign.
- **Sensitive migrations get a soak period.** Big table changes, type narrowing, anything affecting `OrgAuditEvent` or token storage: run in staging with prod-like data volume for at least one cycle before prod deploy.

**The standard to hold:** every migration is boring. If a PR's migration plan is more than three sentences or requires a maintenance window, it should be three PRs instead.

Linked: [[feedback_async_job_correctness]] (backfill jobs follow job rules), CLAUDE.md (drift recovery workflow), [[feedback_multi_tenancy_invariants]] (every new model decides orgId at design time).
