---
id: ATL-054
type: task
status: done
priority: p1
area: eng
parent: ATL-053
created: 2026-06-08
updated: 2026-06-08
target: 2026-07-13
completed: 2026-06-08
estimate: S
shippedAs: "ADR-006 (renumbered from theoretical ADR-002 — that slot was taken by role-model). Lives at `antatlas-api/tasks/adr-006-refresh-lifecycle.md`. Decision sentence locked: 'sync_jobs row is the single canonical source of truth for refresh chain state. Every other state representation (ConfluenceConnection.sync* columns, BullMQ queue state, advisory lock) is derived or out-of-band.' Status: accepted (no separate review round — design embedded in execution session)."
---

# ATL-054 — ADR-006: RefreshLifecycle aggregate design

## Why

Before any code change, lock the model in writing. The previous chain redesign ([[project_engine_redesign_diagrams]]) shipped without a single-source-of-truth invariant, which is exactly how we ended up with 5 writers to `ConfluenceConnection.syncStage`. If we refactor without an explicit "sync_jobs is canonical, derive everything else" contract, the next contributor will add a 6th writer. The ADR is what makes that impossible to do unconsciously.

## Definition of Done

- [ ] Create `packages/api/docs/adr/ADR-002-refresh-lifecycle.md` (mirror format of any existing ADR in the codebase; if none, follow the [[feedback_adr_decisions]] template: Status / Context / Decision / Consequences / Alternatives)
- [ ] **Status:** Proposed → Accepted after Vlad sign-off; capture the date in frontmatter
- [ ] **Context** section enumerates today's 4 sources of truth with file:line citations:
  - `packages/api/src/routes/freshness.ts:817-859` (API claims `ConfluenceConnection.syncStage` at click)
  - `packages/api/src/routes/freshness.ts:917-933` (API creates `sync_jobs` row at click)
  - `packages/worker/src/jobs/ingestConfluence.ts` (worker advances `syncStage` mid-flight)
  - `packages/worker/src/jobs/linkDocsToCode.ts:37-90` (worker writes terminal state)
  - `packages/worker/src/jobs/computeFreshness.ts:91-135` (worker writes terminal state)
  - `packages/shared/src/sync/reapStuckSyncs.ts` (reaper sweeps stale rows)
  - `packages/worker/src/runWithOrgLock.ts` (PG advisory lock — invisible to readers)
  - BullMQ queue state (Redis — invisible to readers)
- [ ] **Decision** section, verbatim:
  > `sync_jobs` row is the single canonical source of truth for refresh chain state. Every other state representation (`ConfluenceConnection.sync*` columns, BullMQ queue state, advisory lock) is derived or out-of-band. All transitions go through `RefreshLifecycle` aggregate methods (`start`, `cancel`, `advance`, `finish`, `reconcile`, `getStatus`). No direct `prisma.confluenceConnection.update({data:{syncStage:...}})` calls anywhere in the codebase after migration.
- [ ] **Consequences** section covers:
  - Schema migration required (expand→migrate→contract): 7 columns dropped from `confluence_connections`
  - Cancel semantics change: synchronous reconciliation when no live chain (today's watchdog patch becomes the official behavior)
  - Reaper becomes a thin caller of `RefreshLifecycle.reconcile()` — no separate sweeper logic
  - Worker handlers must wrap their work in `wrapWithLifecycle(job, fn)` for try/finally cleanup
  - Old test fixtures that assert on `syncStage` column values need rewriting against `RefreshLifecycle.getStatus()` shape
- [ ] **Alternatives considered** section explicitly rejects:
  - **(A) Keep 4 sources, sync them on every write.** Rejected: still 4 sources, just more sync code; doesn't eliminate the divergence class.
  - **(B) Move ALL writes to the worker.** Rejected: API needs to return 202 with a `syncJobId` synchronously so the UI can poll; worker-only ownership breaks that contract.
  - **(C) Event sourcing.** Rejected: overkill for current scale; right answer at 10x but adds complexity we don't need now.
  - **(D) Status broker / state machine library.** Rejected: not enough states to justify a new dependency; hand-rolled aggregate is clearer.
- [ ] **Cross-references** in the ADR:
  - Link to [[project_engine_redesign_diagrams]] (the prior chain design this supersedes)
  - Link to [[feedback_schema_migration_discipline]] (expand→migrate→contract is mandatory here)
  - Link to [[feedback_async_job_correctness]] (BullMQ correctness contract)
- [ ] Add the ADR file path to [[MEMORY]] under Architecture
- [ ] Vlad reviews + the frontmatter `status` flips from `proposed` to `accepted` (or `rejected` with reasoning)
- [ ] **Verification gate:** ATL-055 does not start until the ADR is `accepted`

## Notes

- One sitting (~90 min): pull citations, write the prose, get sign-off. No code.
- Keep the ADR ≤2 pages — if it's longer, it's hiding indecision behind verbosity.
- The "Decision" sentence is the single source of truth for the next contributor; write it like a legal clause.

## Linked

- Parent story: [[ATL-053-story-refresh-lifecycle-aggregate]]
- Source rule: [[feedback_adr_decisions]]
- Schema discipline: [[feedback_schema_migration_discipline]]
