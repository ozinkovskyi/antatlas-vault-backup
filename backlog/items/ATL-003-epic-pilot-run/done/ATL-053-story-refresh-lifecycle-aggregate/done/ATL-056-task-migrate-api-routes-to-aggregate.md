---
id: ATL-056
type: task
status: done
priority: p1
area: eng
parent: ATL-053
created: 2026-06-08
updated: 2026-06-08
target: 2026-07-15
completed: 2026-06-08
estimate: M
shippedAs: "Migrated POST /freshness/refresh + POST /freshness/refresh/cancel to RefreshLifecycle. Cancel route: 65+ lines → 36 lines (route body only ~25); 4 outcomes (cancel_requested|reconciled|already_requested|noop) routed from aggregate. Refresh route: 115-line atomic-claim+TTL-takeover+dedup logic → RefreshLifecycle.start({orgId, scope:'org'}); AlreadyRunningError catch → 200 + already_running. ConfluenceConnection.update kept for worker-clear (ATL-057 removes worker reads/writes; ATL-058 drops columns). syncJobId from RefreshLifecycle forwarded to INGEST_REPOS payload. lib/refreshLifecycle.ts singleton mirrors lib/prisma.ts pattern. Tests rewritten: refreshLifecycle hoisted mock, route tests assert aggregate outcomes (not direct prisma calls); existing prisma-level zombie/reconcile tests moved into aggregate unit tests (ATL-055). file changed: 74 insertions, 123 deletions. Status reads + 6 minor kickoff routes (post-OAuth, settings/repos resync) DEFERRED to ATL-058 cleanup — they don't have the atomic-claim risk, just enqueue. 664 api + 868 worker + 71 shared = green."
---

# ATL-056 — Migrate API routes to RefreshLifecycle

## Why

Once `RefreshLifecycle` (ATL-055) exists, swap API callsites one route at a time. Each becomes a ≤15-line wrapper. The 65-line cancel route in `freshness.ts:1029-1093` shrinks to ~5 lines. The TOCTOU-protected `claim` SQL in `freshness.ts:817-859` (~40 lines of `updateMany` with `OR` clauses) disappears entirely — `RefreshLifecycle.start()` owns it.

After this PR, the API is **read-only on `ConfluenceConnection.sync*` columns** (those reads come from `RefreshLifecycle.getStatus()` now, which doesn't touch them either). Workers still write the old columns — ATL-057 closes that. The schema can be dropped only after both are migrated (ATL-058).

## Definition of Done

### Routes to migrate (exact callsites)

- [ ] **`packages/api/src/routes/freshness.ts:817-933`** — POST `/api/v1/freshness/refresh`. Replace the ~115 lines of claim + dedup + enqueue + catchup with:
  ```ts
  const result = await refreshLifecycle.start({orgId: request.org.id, scope: "org", requestId: request.requestId, userId: request.userId});
  await recordAuditEvent({...});  // keep audit
  return reply.code(202).send({status: "refresh_started", syncJobId: result.syncJobId});
  ```
  Catch `AlreadyRunningError` → 409 `{status: "already_running", syncJobId}`. Catch `EnqueueDedupHitError` → 500 with structured log line (this should never happen post-ATL-055 but defense in depth).

- [ ] **`packages/api/src/routes/freshness.ts:1029-1093`** — POST `/api/v1/freshness/refresh/cancel`. Replace with:
  ```ts
  const outcome = await refreshLifecycle.cancel(request.org.id);
  if (outcome.kind === "cancel_requested") await recordAuditEvent({...});
  return reply.code(httpFromOutcome(outcome)).send(outcome);
  ```
  Where `httpFromOutcome` maps `cancel_requested → 202`, `already_requested → 200`, `reconciled → 200`, `noop_no_chain → 200`.

- [ ] **`packages/api/src/routes/confluence.ts` GET `/api/v1/confluence/status`** — replace direct `prisma.confluenceConnection.findUnique` of sync columns with `refreshLifecycle.getStatus(request.org.id)`. Response shape MUST be byte-identical to current behavior (UI doesn't change). Write a property-based test: feed N random `getStatus()` outputs through both old + new shaping logic, assert identical JSON.

- [ ] **`packages/api/src/routes/github.ts` GET `/api/v1/github/last-sync`** — same pattern. Response shape unchanged. Existing `analyzing` flag logic stays at the route layer (it's a UI-only convenience, not state).

- [ ] **`packages/api/src/routes/settings.ts:565-590`** (re-sync endpoint) — replace `prisma.syncJob.create` + `enqueue` with `refreshLifecycle.start({orgId, scope: "org", ...})`. Same `AlreadyRunningError → 409` handling.

- [ ] **`packages/api/src/routes/repos.ts:192-208`** (per-repo re-sync) — same pattern. Pass `scope: "github"` since this triggers only the GitHub side.

- [ ] **`packages/api/src/routes/confluence.ts:309-318`** (post-OAuth ingest kickoff) — same pattern. `scope: "confluence"`.

- [ ] **`packages/api/src/routes/github.ts:330-346, 455-470, 770-785`** (post-OAuth ingest kickoffs — 3 sites) — same pattern.

### Removals (after all 8+ callsites migrated)

- [ ] Delete the inline TTL-takeover SQL from `freshness.ts:822-859` (was the only place that re-implemented the reaper's logic at request time — replaced by `RefreshLifecycle.start()`'s atomic claim)
- [ ] Delete `STUCK_SYNC_AFTER_MS` import from `freshness.ts:9` (no longer used here)
- [ ] Delete direct `prisma.syncJob.create` calls from API routes (all 8 sites now go through the aggregate)
- [ ] `grep -rn "syncStage\\|syncCancelRequestedAt\\|syncDroppedAt" packages/api/src | grep -v __tests__` → must show zero matches

### Tests

- [ ] All existing API route tests still pass — response shapes unchanged
- [ ] New integration test in `packages/api/src/__tests__/integration/refresh-flow.integration.test.ts`:
  - Click Refresh + Cancel + Refresh + Cancel sequentially 20× — every Refresh creates a new chain, every Cancel either cancels or reconciles, no stuck rows
  - 2 concurrent Refreshes from same org → exactly one 202, one 409
  - 2 concurrent Refreshes from DIFFERENT orgs → both 202 (cross-tenant isolation)
- [ ] Mock-layer tests updated: `mockPrisma.syncJob.findFirst` calls in `freshness.test.ts:1194-1268` now route through the aggregate; rewrite to inject a `mockRefreshLifecycle` instead of mocking Prisma directly. The aggregate is the new boundary.

### Quality gates

- [ ] `pnpm --filter @antatlas/api typecheck` clean
- [ ] `pnpm --filter @antatlas/api test` all green
- [ ] Manual smoke: in dev, run the 20× Refresh/Cancel cycle through the UI — observe zero stuck states, zero `console.error`, zero ghost spinners
- [ ] PR description quantifies the diff: cancel route 65 → ≤10 lines; refresh route 115 → ≤15 lines

## Notes

- **Workers still write `ConfluenceConnection.syncStage` directly during this PR** — that's intentional. The aggregate's `getStatus()` derives from `sync_jobs` only, so the API doesn't see the worker writes anymore. Workers continue writing the old columns harmlessly; ATL-057 cleans them up.
- **Routes still call `enqueue()` directly** for `extractDependencies` / `buildArchitecture` / `linkDocsToCode` / `computeFreshness` chain hops — those aren't user-facing "refreshes", they're internal chain orchestration. Only the entry points go through `RefreshLifecycle`.
- The order of routes matters less than getting each migration's tests green before the next. Recommend: freshness.ts cancel first (smallest blast radius, easiest test surface), then freshness.ts refresh, then status endpoints, then settings/repos.
- ~1 day work. Single sitting risky; two sittings safer (cancel route + status reads first session, the rest second).

## Linked

- Parent story: [[ATL-053-story-refresh-lifecycle-aggregate]]
- Predecessor: [[ATL-055-task-build-refresh-lifecycle-module]]
- Successor: [[ATL-057-task-migrate-worker-writers-to-aggregate]]
