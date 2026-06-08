---
id: ATL-058
type: task
status: todo
priority: p1
area: eng
parent: ATL-053
created: 2026-06-08
updated: 2026-06-08
target: 2026-07-20
estimate: M
sessionNote: "2026-06-08 — execution stopped at pre-flight grep gate: 91 non-test references to sync_* columns remain (route reads + worker chain-hop writes + onDropped callback + UI couples to /confluence/status response shape). Realistic scope is ~3-4h, not the half-day originally estimated — deserves dedicated session per CLAUDE.md migration discipline rule. Specific work breakdown for next session: (1) migrate /api/v1/confluence/status route to compose response from RefreshLifecycle.getStatus() + ConfluenceConnection (non-sync fields) — shape MUST be byte-identical; (2) migrate /api/v1/github/last-sync similarly; (3) migrate linkDocsToCode.ts (lines 47, 83, 345) + computeFreshness.ts (lines 99, 135, 794) terminal writes to refreshLifecycle.advance/finish — parentSyncJobId added to schemas (extractDependencies, buildArchitecture, linkDocsToCode, computeFreshness); (4) migrate runWithOrgLock.ts onDropped callback + worker/index.ts:84-88 from ConfluenceConnection.update to refreshLifecycle.finish; (5) audit ingestConfluence.ts internal sync_* writes — page progress (syncPageTotal/Processed) + syncErrorSummary may need new home in sync_jobs as JSON metadata column, OR drop along with columns if unused by UI; (6) verify UI doesn't break with manual smoke; (7) apply 3 migrations (CREATE VIEW + backfill + DROP COLUMNS); (8) collapse reapStuckSyncs + reapStuckSyncJobs into RefreshLifecycle.reconcile call. Today's watchdog (runReaperLoop + tightened thresholds) bounds blast radius during the wait."
---

# ATL-058 — Schema contraction: drop ConfluenceConnection.sync* columns

## Why

Final step in the migration. After ATL-056 (API stopped reading) and ATL-057 (workers stopped writing), the 7 `ConfluenceConnection.sync*` columns are dead data. This task removes them. Schema migration is destructive — deserves a dedicated session per [[feedback_schema_migration_discipline]] and the CLAUDE.md migration rule. Once dropped, the architectural decision in ADR-002 is permanent: `sync_jobs` is the only refresh-state row, no debate possible.

## Definition of Done

### Pre-migration verification (block on these)

- [ ] **Code audit:** `grep -rn "syncStage\\|syncStartedAt\\|syncFinishedAt\\|syncError\\|syncErrorSummary\\|syncCancelRequestedAt\\|syncDroppedAt\\|syncDroppedReason" packages/api/src packages/worker/src packages/shared/src | grep -v __tests__ | grep -v RefreshLifecycle | grep -v "schema.prisma"` → returns ZERO matches. If any non-test code still references these columns, FIX FIRST.
- [ ] **Test audit:** `grep -rn "syncStage\\|syncCancelRequestedAt" packages/api/src/__tests__ packages/worker/src/__tests__ packages/shared/src/__tests__` → review every match; rewrite tests to use `RefreshLifecycle.getStatus()` shape OR delete if no longer relevant.
- [ ] **Webhook audit:** specifically grep `packages/api/src/routes/{github,confluence}.ts` webhook handlers — confirm no webhook path reads or writes the dropped columns.
- [ ] **DB snapshot:** `pg_dump -t confluence_connections --data-only > /tmp/confluence_connections_pre-ATL-058.sql` — backup before migration.

### Expand → Migrate → Contract sequence

- [ ] **Migration 1 (expand) — `migrations/<timestamp>_refresh_lifecycle_view`**: CREATE VIEW `confluence_sync_state_v` derived from `sync_jobs` for any external consumer (analytics, BI, debugging psql queries). Schema:
  ```sql
  CREATE VIEW confluence_sync_state_v AS
  SELECT
    sj.org_id,
    sj.id AS sync_job_id,
    sj.status AS stage,           -- maps sync_jobs.status → legacy syncStage
    sj.started_at AS started_at,
    sj.completed_at AS finished_at,
    sj.error AS error,
    NULL::timestamp AS cancel_requested_at  -- moved to sync_jobs.cancel_requested_at
  FROM sync_jobs sj
  WHERE sj.scope = 'org';
  ```
  Rollback path: `DROP VIEW confluence_sync_state_v;`

- [ ] **Migration 2 (migrate / backfill if needed)**: confirm `sync_jobs.cancel_requested_at` column exists (added in ATL-055 — if not, ADD COLUMN here with backfill from `confluence_connections.sync_cancel_requested_at`). Backfill is one-line `UPDATE`:
  ```sql
  UPDATE sync_jobs sj
  SET cancel_requested_at = cc.sync_cancel_requested_at
  FROM confluence_connections cc
  WHERE sj.org_id = cc.org_id
    AND sj.status = 'active'
    AND cc.sync_cancel_requested_at IS NOT NULL;
  ```

- [ ] **Migration 3 (contract) — `migrations/<timestamp>_drop_confluence_sync_columns`**:
  ```sql
  ALTER TABLE confluence_connections
    DROP COLUMN sync_stage,
    DROP COLUMN sync_started_at,
    DROP COLUMN sync_finished_at,
    DROP COLUMN sync_error,
    DROP COLUMN sync_error_summary,
    DROP COLUMN sync_cancel_requested_at,
    DROP COLUMN sync_dropped_at,
    DROP COLUMN sync_dropped_reason;
  ```
  Rollback path documented in migration file: re-add columns + backfill from `confluence_sync_state_v` (note: data older than retention will be lost — acceptable per ADR-002).

### Prisma + code follow-up

- [ ] Update `packages/shared/prisma/schema.prisma` — remove the 8 fields from `model ConfluenceConnection`
- [ ] `pnpm db:generate` — regenerate client
- [ ] Strip now-dead `IN_FLIGHT_STAGES` constant from `packages/shared/src/sync/reapStuckSyncs.ts` (no longer used after ATL-057)
- [ ] Replace `reapStuckSyncs` body with a ≤5-line wrapper around `RefreshLifecycle.reconcile()` — or DELETE it entirely if `runReaperLoop` is rewritten to call the aggregate directly
- [ ] Replace `reapStuckSyncJobs` body with a ≤5-line wrapper around `RefreshLifecycle.reconcile()` (or merge — there is no longer a need for two reapers, they're the same logical sweep now)
- [ ] `packages/worker/src/index.ts` — `runReaperLoop` now takes `RefreshLifecycle` instance instead of `PrismaClient`. Signature change confined to one callsite.

### Quality gates

- [ ] `pnpm db:generate && pnpm build` clean across all packages
- [ ] Full test suite: 667 api + 868 worker + 51 shared = green (counts may shift slightly — that's fine, no negative deltas allowed)
- [ ] **Manual end-to-end test in dev:**
  1. Stop api + worker
  2. Apply migrations 1, 2, 3 to dev DB
  3. Restart api + worker
  4. Click Refresh — chain completes, UI updates, no errors
  5. Click Refresh + Cancel + Refresh — zero stuck state
  6. `psql -c "SELECT column_name FROM information_schema.columns WHERE table_name='confluence_connections' AND column_name LIKE 'sync_%'"` → returns ZERO rows
- [ ] **Rollback dry-run:** apply migration 3's down-migration in dev, verify columns return, app still works (the rollback is a real safety net, not just words in a comment)

### Production deployment plan (documented in PR)

- [ ] Deploy ATL-058 to staging first; run full sync chain; observe ≥24h
- [ ] Schedule prod deploy during low-traffic window
- [ ] DBA / Vlad confirms `pg_dump` snapshot taken before migration runs
- [ ] Post-deploy verification: `confluence_sync_state_v` queries return expected shape; UI status endpoints work; one chain run end-to-end
- [ ] Keep migration 1 (view) for ≥1 release; if no external consumer surfaces in 30 days, drop the view in a follow-up

## Notes

- **This is the destructive step.** Do not bundle with any other change. PR title should be exactly "ATL-058 — schema contract: drop ConfluenceConnection.sync* columns".
- **Order of migrations matters.** Migrations 1 + 2 are safe to deploy independently of the code change. Migration 3 must deploy AFTER all code referencing the columns is gone — otherwise prod will error on the next request. Use feature-flagged sequencing: deploy code first (no references), wait one release cycle, then deploy migration 3.
- ~half-day work assuming ATL-057 left a clean slate. If grep audit finds stragglers, fix those in this PR rather than ship and patch.

## Linked

- Parent story: [[ATL-053-story-refresh-lifecycle-aggregate]]
- Predecessor: [[ATL-057-task-migrate-worker-writers-to-aggregate]]
- Rules: [[feedback_schema_migration_discipline]] · `CLAUDE.md` migration-drift workflow
