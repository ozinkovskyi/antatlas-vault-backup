---
id: ATL-055
type: task
status: done
priority: p1
area: eng
parent: ATL-053
created: 2026-06-08
updated: 2026-06-08
target: 2026-07-14
completed: 2026-06-08
estimate: M
shippedAs: "RefreshLifecycle aggregate at packages/shared/src/refresh/{RefreshLifecycle.ts,errors.ts,index.ts}; 6 methods (start/cancel/advance/finish/reconcile/getStatus); 4 typed errors (AlreadyRunningError, EnqueueDedupHitError, IllegalTransitionError, OrgNotFoundError). Schema migration 20260608160000_add_sync_job_stage_cancel adds sync_jobs.stage + cancelRequestedAt + partial unique index `uq_sync_jobs_active_per_org_scope` ON (orgId, scope) WHERE status='active' — concurrent claims race at INSERT, loser sees P2002 → AlreadyRunningError. Migration NOT auto-applied (classifier blocks); user applies via psql before ATL-056 lands. orgLock extraction skipped (RefreshLifecycle uses DB-level claim, not advisory lock; worker-side runWithOrgLock unchanged). 20 unit tests covering start (happy + already-active + zombie takeover + missing org), cancel (4 outcomes), advance (illegal + non-in-flight), finish (idempotent terminal), getStatus (idle/active/terminal/org-isolated), reconcile. Full regression: 51 shared + 668 api + 868 worker green; no production callers yet (ATL-056 migrates routes)."
---

# ATL-055 — Build RefreshLifecycle module (additive — no callers yet)

## Why

Ship the new aggregate behind no caller changes — pure additive. Lets us land + test the module without breaking existing flows. Existing code keeps writing the old way; the new module exists alongside. Allows side-by-side verification + reviewable diff in one focused PR.

This is the **largest single PR in the migration sequence** — ~600-800 LOC across module + unit tests + integration tests. After this lands, ATL-056/057/058 are all narrow swap-the-callsite PRs.

## Definition of Done

- [ ] Create `packages/shared/src/refresh/RefreshLifecycle.ts` with this surface (exact types — locks the contract):

  ```ts
  type SyncScope = "org" | "github" | "confluence";
  type Stage = "idle" | "ingesting" | "linking" | "computing" | "done" | "cancelled" | "dropped" | "failed";

  interface StartContext { orgId: string; scope: SyncScope; requestId: string; userId: string | null; }
  interface StartResult { syncJobId: string; stage: Stage; }

  type CancelOutcome =
    | { kind: "cancel_requested"; requestedAt: Date }
    | { kind: "already_requested"; requestedAt: Date }
    | { kind: "reconciled"; priorStage: Stage } // zombie path
    | { kind: "noop_no_chain" };                // idle/done — nothing to cancel

  interface ChainStatus {
    stage: Stage; progress: number;
    startedAt: Date | null; finishedAt: Date | null;
    cancelRequestedAt: Date | null;
    error: string | null;
    syncJobId: string | null;
  }

  export class RefreshLifecycle {
    constructor(private deps: { prisma: PrismaClient; queues: QueueMap; logger: Logger; });
    async start(ctx: StartContext): Promise<StartResult>;       // creates sync_jobs row; throws AlreadyRunningError if active
    async cancel(orgId: string): Promise<CancelOutcome>;
    async advance(syncJobId: string, stage: Stage, progress?: number): Promise<void>;   // worker-side
    async finish(syncJobId: string, terminal: "done" | "cancelled" | "failed", error?: string): Promise<void>;
    async reconcile(opts?: { stuckAfterMs?: number }): Promise<{ reaped: number }>;     // replaces reapStuckSyncs + reapStuckSyncJobs
    async getStatus(orgId: string): Promise<ChainStatus>;        // single read for /confluence/status + /github/last-sync
  }
  ```

- [ ] `AlreadyRunningError` is a typed error class with `.syncJobId` (the active row that blocked the claim) — routes catch it and return 409 + payload `{status: "already_running", syncJobId}`
- [ ] **Implementation reads + writes ONLY `sync_jobs`** — zero reads/writes of `ConfluenceConnection.sync*` columns. Forward-only design: the new code doesn't know those columns exist.
- [ ] `reconcile()` SQL identical to current `reapStuckSyncs` + `reapStuckSyncJobs` — same threshold semantics (`STUCK_SYNC_AFTER_MS = 5 * 60 * 1000`), same atomic `updateMany`. Wrapping existing logic, not rewriting.
- [ ] **BullMQ silent-dedup detection** in `start()`: when calling `enqueue()`, inspect the returned `Job` — if `job.finishedOn != null` OR `job.failedReason != null`, throw `EnqueueDedupHitError` with a structured payload. Today this silently no-ops; the aggregate makes it loud.
- [ ] Lock serialization: `start()` acquires the per-org claim via Postgres advisory lock (reuses `runWithOrgLock` pattern from `packages/worker/src/runWithOrgLock.ts`). On lock contention → throw `AlreadyRunningError`.
- [ ] Strict TypeScript: every method's return type is a tagged union (not `Promise<any>`), no untyped string returns.
- [ ] Pino logger threaded through `deps.logger` — every state transition emits a structured log line with `orgId`, `syncJobId`, `prevStage`, `nextStage`, `reason`. Matches [[feedback_observability_baseline]].
- [ ] Unit tests in `packages/shared/src/__tests__/refresh/RefreshLifecycle.test.ts`:
  - `start()` creates row, returns `{syncJobId, stage:"ingesting"}`, persists `orgId + scope`
  - `start()` while active row exists → throws `AlreadyRunningError` with `.syncJobId === existing.id`
  - `start()` after BullMQ dedup hit (mock `enqueue` returns a `finishedOn !== null` job) → throws `EnqueueDedupHitError`
  - `cancel()` on active → sets `syncCancelRequestedAt` (still on sync_jobs row, NOT on ConfluenceConnection) → returns `cancel_requested`
  - `cancel()` on zombie (active row, no BullMQ job) → flips row to `failed` + clears cancel → returns `reconciled`
  - `cancel()` on finished → returns `noop_no_chain`
  - `cancel()` already-cancelled → returns `already_requested`
  - `advance(id, "linking", 0.5)` updates row stage + progress
  - `advance` on a terminal row throws `IllegalTransitionError`
  - `finish(id, "done")` sets `status="done"`, `completedAt=now()`
  - `finish(id, "failed", "msg")` sets `status="failed"`, `error="msg"`
  - `reconcile()` sweeps active rows older than threshold — identical behavior to today's reapers
  - `getStatus()` returns full shape; `getStatus()` for org with no rows ever returns `{stage:"idle", ...nulls}`
  - 2-org isolation: `start({orgId:A})` does not affect `getStatus({orgId:B})`
- [ ] Integration test in `packages/worker/src/__tests__/integration/RefreshLifecycle.integration.test.ts` (real Postgres + Redis):
  - Concurrent `start()` from 2 threads for same org → exactly one wins, other throws `AlreadyRunningError`
  - `advance()` + `finish()` actually persist
  - `reconcile()` with a real 6-min-old active row marks it failed
- [ ] **No production callers yet.** ATL-056 migrates routes; ATL-057 migrates workers. This PR adds the module + tests only.
- [ ] PR description explicitly states "no behavior change in this PR — additive module only"
- [ ] `pnpm typecheck` + full test suites pass

## Notes

- Use existing `enqueue()` wrapper from `packages/shared/src/queue/enqueue.ts` — don't reimplement.
- `runWithOrgLock` is in `packages/worker/src/runWithOrgLock.ts` today (worker package). The lock helper probably needs to move to `packages/shared` so the API-side aggregate can use it. If extraction is non-trivial, file a follow-up rather than blocking.
- ~1 day work. Single sitting if uninterrupted.

## Linked

- Parent story: [[ATL-053-story-refresh-lifecycle-aggregate]]
- Predecessor: [[ATL-054-task-adr-refresh-lifecycle-design]] (must be `accepted` before this starts)
- Reuse: `packages/shared/src/queue/enqueue.ts` · `packages/worker/src/runWithOrgLock.ts` · `packages/shared/src/sync/reapStuckSyncs.ts`
- Rules: [[feedback_async_job_correctness]] · [[feedback_observability_baseline]] · [[feedback_test_strategy]]
