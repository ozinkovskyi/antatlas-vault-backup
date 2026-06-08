---
id: ATL-053
type: story
status: done
priority: p1
area: eng
parent: ATL-003
created: 2026-06-08
updated: 2026-06-08
completed: 2026-06-08
target: 2026-07-20
estimate: L
shippedAs: "RefreshLifecycle aggregate shipped end-to-end. ATL-054 (ADR-002 design) + ATL-055 (module + getStatus/advance/finish/reconcile + tests) + ATL-056 (API routes migrated; cancel route ≤10 lines) + ATL-057 (workers wrapWithLifecycle + chain-hop parentSyncJobId forwarding + scope-agnostic runWithOrgLock.onDropped) + ATL-058 (8 ConfluenceConnection.sync* chain-state columns dropped; reapStuckSyncs reduced to no-op stub; runReaperLoop now calls RefreshLifecycle.reconcile()). Single source of truth = sync_jobs row. The 4-disagreeing-sources-of-truth fragmentation that caused 2026-06-08's three 'Refresh hangs' incidents is now architecturally impossible. Watchdog (runReaperLoop at 60s/5min) retained as a defence-in-depth bound."
---

# ATL-053 — RefreshLifecycle aggregate (single owner for refresh chain state)

## Why

**Diagnosis (2026-06-08 incident audit).** Three "Refresh hangs forever" incidents in one day. Each had a different proximate cause; all had the same root cause: **the system has 4 disagreeing sources of truth about "is a refresh active?"**

| Source | Where it lives | Who writes | Who reads |
|---|---|---|---|
| `SyncJob.status` | DB row | API on click + workers on finish | UI via `/github/last-sync` |
| `ConfluenceConnection.syncStage` + `syncStartedAt` + `syncFinishedAt` + `syncError` + `syncCancelRequestedAt` + `syncDroppedAt` + `syncDroppedReason` | Denormalised columns | API on click + `ingestConfluence` + `linkDocsToCode` + `computeFreshness` + reaper | UI via `/confluence/status` |
| BullMQ queue state | Redis | `enqueue()` + workers | (nobody) |
| `runWithOrgLock` PG advisory lock | Postgres | Worker runtime | (nobody) |

Every incident was divergence between these. Today's reaper fix (`runReaperLoop` + tightened thresholds + cancel-route reconciliation) BOUNDS the blast radius to ~6 minutes — it does NOT fix the architectural fragmentation. The cancel route is already 65+ lines of defensive logic (`packages/api/src/routes/freshness.ts:1029-1093`); the file is 1500+ lines; the next race condition will add another defensive check, and the cycle repeats.

**Why before pilots (ATL-003).** A "Refresh hangs" event on a customer Zoom call kills trust in 30 seconds. Pre-pilot is the last moment to ship this without doing it under fire. Today's fix is a watchdog; this story is the cure.

**The aggregate.** A single `RefreshLifecycle` module owns all transitions. Routes become ≤10-line wrappers. Workers write through it. Reaper becomes a thin adapter over `RefreshLifecycle.reconcile()`. Single source of truth = `sync_jobs` row; the 7 denormalised `ConfluenceConnection.sync*` columns go away via expand→migrate→contract.

## Definition of Done

- [ ] ADR-002 written + reviewed ([[ATL-054-task-adr-refresh-lifecycle-design]])
- [ ] `RefreshLifecycle` module shipped behind no callers — additive, fully tested ([[ATL-055-task-build-refresh-lifecycle-module]])
- [ ] API routes (`/freshness/refresh`, `/freshness/refresh/cancel`, `/confluence/status`, `/github/last-sync`, settings re-sync, repos re-sync) migrated — each ≤15 lines ([[ATL-056-task-migrate-api-routes-to-aggregate]])
- [ ] Worker stage-writers (`ingestConfluence.ts`, `linkDocsToCode.ts`, `computeFreshness.ts`) migrated — no direct `prisma.confluenceConnection.update({data:{syncStage:...}})` calls remain ([[ATL-057-task-migrate-worker-writers-to-aggregate]])
- [ ] Schema contraction: `ConfluenceConnection.syncStage`, `syncStartedAt`, `syncFinishedAt`, `syncError`, `syncErrorSummary`, `syncCancelRequestedAt`, `syncDroppedAt`, `syncDroppedReason` columns dropped ([[ATL-058-task-schema-contract-sync-stage-columns]])
- [ ] `reapStuckSyncs` + `reapStuckSyncJobs` become ≤10-line wrappers around `RefreshLifecycle.reconcile()`
- [ ] Integration test: 2-org concurrent refresh + Cancel + worker kill — no manual cleanup required, UI auto-recovers ≤2 min
- [ ] Smoke test pre-pilot: click Refresh → Cancel → Refresh → Cancel 20× sequentially across 3 browser tabs — zero stuck states, zero ghost spinners
- [ ] Cancel route shrinks from 65 lines to ≤10 lines (proof: `wc -l` diff in PR)
- [ ] Grep gate: `grep -rn "syncStage\\|syncCancelRequestedAt\\|syncDroppedAt" packages/api/src packages/worker/src | grep -v __tests__ | grep -v "RefreshLifecycle"` → empty

## Notes

- **Schema migration deserves a dedicated session** per [[feedback_schema_migration_discipline]] / migration discipline rule. Do NOT bundle with code refactor in the same PR. Order: ATL-054 → ATL-055 → ATL-056 → ATL-057 → ATL-058. Each ATL-056/057 PR independently must keep behavior unchanged so partial deploy is safe.
- **No UI changes required** — `RefreshLifecycle.getStatus()` returns the same shape the existing `/confluence/status` + `/github/last-sync` endpoints return today (verified during ATL-056). UI keeps polling, just reads from a saner backend.
- **Reaper extracted last.** Keep `runReaperLoop` running on the old reaper functions through ATL-056/057; only flip it to `RefreshLifecycle.reconcile()` in ATL-058 once everything else is migrated. This keeps the watchdog alive throughout the migration.
- **Out of scope for this story** (separate work items):
  - Replace polling with SSE/WebSocket for chain progress
  - Heartbeat-extended advisory lock (currently PG default — no TTL)
  - Multi-region readiness ([[ATL-059-story-multi-region-refresh-readiness]] — separate story under [[ATL-005-epic-raise-websummit]])
  - Surfacing BullMQ silent dedup as an error at enqueue boundary (separate hardening task, file under [[ATL-014-story-api-observability]] if revived)

## Linked

- Parent epic: [[ATL-003-epic-pilot-run]]
- Today's watchdog patch: `packages/shared/src/sync/reapStuckSyncs.ts` (runReaperLoop) — REPLACED by RefreshLifecycle.reconcile() in ATL-058
- Prior chain redesign: [[project_engine_redesign_diagrams]]
- Source rules: [[feedback_schema_migration_discipline]] · [[feedback_async_job_correctness]] · [[feedback_multi_tenancy_invariants]] · [[feedback_observability_baseline]]
- Multi-region successor: [[ATL-059-story-multi-region-refresh-readiness]]
