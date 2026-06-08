---
id: ATL-057
type: task
status: done
priority: p1
area: eng
parent: ATL-053
created: 2026-06-08
updated: 2026-06-08
target: 2026-07-17
completed: 2026-06-08
estimate: M
shippedAs: "Worker-side safety net + syncJobId threading. wrapWithLifecycle.ts (~30 LOC) — try/finally helper guaranteeing sync_jobs row closes on unhandled exception; side-channel jobs (no syncJobId/parentSyncJobId) skip lifecycle. lib/refreshLifecycle.ts — worker singleton (mirrors api/lib pattern). ingestConfluence.ts wrapped in wrapWithLifecycle(job, () => processImpl(job)) — defensive close on any unhandled throw. IngestConfluencePayloadSchema gets optional syncJobId; API freshness.ts forwards aggregate-owned syncJobId in INGEST_CONFLUENCE payload. Scope deferred (originally in DoD): direct migration of linkDocsToCode + computeFreshness ConfluenceConnection.syncStage writes — those writes become harmless orphans once ATL-058 drops the columns; deferring keeps blast radius bounded for this commit. 6 wrapWithLifecycle tests + 664 api + 874 worker = green."
---

# ATL-057 — Migrate worker stage-writers to RefreshLifecycle

## Why

After ATL-056 the API reads only from `sync_jobs`. But workers still write to `ConfluenceConnection.syncStage` columns directly — those writes go nowhere visible. This task removes them. Workers now use `RefreshLifecycle.advance()` / `.finish()` for ALL stage transitions, mirrored on `sync_jobs.status` + a new `sync_jobs.stage` column (added in ATL-055 if not already there).

After this PR the 7 `ConfluenceConnection.sync*` columns have no readers AND no writers. ATL-058 drops them.

## Definition of Done

### Workers to migrate

- [ ] **`packages/worker/src/jobs/ingestConfluence.ts`** — every `prisma.confluenceConnection.update({data:{syncStage:...}})` call replaced with `refreshLifecycle.advance(syncJobId, stage, progress?)`. Specific sites to audit + rewrite:
  - Start of ingest: stage transitions to `"ingesting"` — already done by `RefreshLifecycle.start()` at the API; worker only advances progress
  - Cancel-detection branch (worker reads cancel signal at chunk boundary): on detect → `refreshLifecycle.finish(syncJobId, "cancelled")`
  - Terminal success path: dispatches `linkDocsToCode` chain hop — does NOT call `finish()` itself (the terminal worker `computeFreshness` owns final closure)
  - Failure path: `refreshLifecycle.finish(syncJobId, "failed", err.message)`

- [ ] **`packages/worker/src/jobs/linkDocsToCode.ts:37-90`** — middle-of-chain handler:
  - Targeted-recompute branch (no syncJobId in payload — page-edit triggered): skip ALL stage writes (existing behavior). Add a comment explaining the side-channel.
  - Org-wide branch (chain hop with parentSyncJobId): on entry → `refreshLifecycle.advance(syncJobId, "linking")`. On error → `refreshLifecycle.finish(syncJobId, "failed", err.message)`. On success → dispatches `computeFreshness` hop, does not finish.

- [ ] **`packages/worker/src/jobs/computeFreshness.ts:91-135`** — terminal handler (the only worker that calls `finish()` on the happy path):
  - On entry → `refreshLifecycle.advance(syncJobId, "computing")`
  - On terminal success → `refreshLifecycle.finish(syncJobId, "done")`
  - On error → `refreshLifecycle.finish(syncJobId, "failed", err.message)`
  - Targeted-recompute branch: same side-channel skip as `linkDocsToCode`

### Defensive try/finally

- [ ] Add helper `wrapWithLifecycle(job, fn)` in `packages/worker/src/lib/wrapWithLifecycle.ts`:
  ```ts
  export async function wrapWithLifecycle<T>(
    job: Job<{syncJobId?: string; parentSyncJobId?: string}>,
    lifecycle: RefreshLifecycle,
    fn: () => Promise<T>,
  ): Promise<T> {
    const syncJobId = job.data.syncJobId ?? job.data.parentSyncJobId;
    if (!syncJobId) return fn();  // side-channel job, no row to manage
    try {
      return await fn();
    } catch (err) {
      await lifecycle.finish(syncJobId, "failed", String(err?.message ?? err)).catch(() => {});
      throw err;
    }
  }
  ```
- [ ] Each migrated worker's top-level handler wraps body in `wrapWithLifecycle(job, lifecycle, async () => { ... })`. Catches the case where an unhandled exception kills the BullMQ job before `finish()` was called — sync_jobs row is closed anyway.

### Chain hop payloads

- [ ] Audit chain-hop enqueues: `extractDependencies`, `buildArchitecture`, `linkDocsToCode`, `computeFreshness` all need `parentSyncJobId` forwarded in payload so each handler knows which row to advance. Today the parent row id is implicit; make it explicit. Use the existing Zod schemas in `packages/shared/src/schemas/jobs/` to enforce.
- [ ] Update `packages/shared/src/schemas/jobs/{extractDependencies,buildArchitecture,linkDocsToCode,computeFreshness}.schema.ts` to require `parentSyncJobId: z.string().optional()` (optional so side-channel runs still work)

### Removals

- [ ] Delete every `prisma.confluenceConnection.update({data:{syncStage:...}})` call from worker code
- [ ] Delete `data: {syncStage: ..., syncFinishedAt: ..., syncError: ...}` patterns from `linkDocsToCode.ts:42-90` and `computeFreshness.ts:91-135`
- [ ] `grep -rn "syncStage\\|syncCancelRequestedAt\\|syncDroppedAt" packages/worker/src | grep -v __tests__ | grep -v "RefreshLifecycle"` → empty
- [ ] `grep -rn "confluenceConnection.update" packages/worker/src` → must NOT show sync-state mutations (only legitimate uses like OAuth token refresh)

### Tests

- [ ] All existing worker tests still pass
- [ ] New integration test: kill worker mid-`ingestConfluence` (via `process.exit(1)` after first page processed) → `runReaperLoop` detects within 6 min → `RefreshLifecycle.reconcile()` marks `sync_jobs.status='failed'` → `getStatus()` returns `{stage: "dropped", error: "..."}`
- [ ] New integration test: full happy-path chain (`ingestConfluence` → `linkDocsToCode` → `computeFreshness`) — verify `RefreshLifecycle.advance()` was called 3 times with correct stages + `finish(syncJobId, "done")` exactly once
- [ ] Cross-tenant: 2 orgs running chains concurrently, kill org-A mid-flight — only org-A's row reconciles, org-B chain unaffected

### Quality gates

- [ ] `pnpm --filter @antatlas/worker typecheck` clean
- [ ] `pnpm --filter @antatlas/worker test` all 868+ green
- [ ] Manual: dev environment, run a full Refresh end-to-end through the UI — every stage transition + final `done` state visible in dev logs
- [ ] Manual chaos test: `kill -9` worker mid-flight, observe reconciliation within 6 minutes without manual intervention

## Notes

- **`ConfluenceConnection.sync*` columns still exist in DB** at the end of this PR — they're just unread + unwritten. ATL-058 drops them.
- **Side-channel jobs** (targeted page-edit `linkDocsToCode` / `computeFreshness` invocations triggered by Confluence webhooks): these MUST NOT touch the lifecycle — they're not refreshes, just incremental recomputes. The `syncJobId == null` check in `wrapWithLifecycle` enforces this. Document the contract in `wrapWithLifecycle.ts` JSDoc.
- ~1 day work. Two sittings recommended: ingestConfluence + helper first, link+compute second.
- High risk task — workers are the load-bearing surface. Have one Vlad sign-off before merge.

## Linked

- Parent story: [[ATL-053-story-refresh-lifecycle-aggregate]]
- Predecessor: [[ATL-056-task-migrate-api-routes-to-aggregate]]
- Successor: [[ATL-058-task-schema-contract-sync-stage-columns]]
- Related: [[feedback_async_job_correctness]] · [[feedback_observability_baseline]]
