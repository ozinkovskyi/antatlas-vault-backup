---
id: ATL-046
type: task
status: done
priority: p1
area: eng
parent: ATL-014
created: 2026-06-08
updated: 2026-06-08
target: 2026-06-15
completed: 2026-06-08
estimate: L
scopeChange: "2026-06-08 — Principal review absorbed the worker-side producer gap (18 sites — survey missed 5) and the 3 already-wrapped API sites. New scope: ship enqueue() boundary wrapper, migrate all 37 producers (19 API + 18 worker), delete withParentRequestId. ATL-047 narrows to consumer-side only."
shippedAs: "antatlas-api WIP — packages/shared/src/queue/{enqueue.ts,index.ts} + 10-case wrapper tests; 19 API + 18 worker producer migrations to enqueue(); withParentRequestId helper + 3 old tests deleted; observability plugin docstring rewritten to point at the wrapper. End-to-end inbound trace verified live (X-Request-Id → request.completed log carries requestId); outbound payload contract proven via 10/10 wrapper + 667/667 api + 853/853 worker tests."
---

# ATL-046 — Ship `enqueue()` boundary wrapper for BullMQ (replaces callsite helper)

## Why

ATL-014 foundation shipped `withParentRequestId(payload, request)` as a per-callsite helper (3/19 API sites wrapped in `dd4f6af`). Principal review surfaced three structural problems with extending it:

1. **Opt-in convention.** Same file (`proposals.ts:527` wrapped, `:686` unwrapped) proves the helper depends on reviewer attention. New `.add()` sites can — and do — drop `parentRequestId` silently.
2. **Worker re-enqueue gap.** 13 producer sites in `packages/worker/src/jobs/**` (e.g. `processPushEvent.ts:101,166`, `computeFreshness.ts:639,690,716`) re-enqueue without forwarding `parentRequestId`. The causal chain breaks at the first API→worker hop. ATL-047 covers the consumer side (logger reads); the producer side was unowned until now.
3. **ATL-015 (job dedup keys) would repeat the same pattern** — two wrappings per `.add()` site. The system-design memory ([[project_api_observability]] §queue.service.ts) already specified a single boundary wrapper; the foundation took a different path. Adopting it now closes both concerns structurally.

## Definition of Done

- [ ] Build `enqueue()` wrapper in `packages/shared/src/queue/enqueue.ts` resolving `parentRequestId` from `request` (API) | `parentJob` (worker re-enqueue) | explicit (cron `null`) inputs
- [ ] Tests in `packages/shared/src/__tests__/queue/enqueue.test.ts` covering all three modes + precedence + opts pass-through
- [ ] Migrate 19 API `.add()` sites to `enqueue(queue, JOBS.X, payload, { request })`
- [ ] Migrate 13 worker re-enqueue sites to `enqueue(queue, JOBS.X, payload, { parentJob: job })`
- [ ] Cron site `jobs/pollAllReposForChanges.ts:42` passes `{ parentRequestId: null }` explicitly
- [ ] Delete `withParentRequestId` function + `WithParentRequestId` interface from `packages/api/src/plugins/observability.ts`; delete corresponding test block
- [ ] `grep -rEn '\.add\(JOBS\.' packages/api/src packages/worker/src | grep -v enqueue.ts | grep -v __tests__` → empty
- [ ] `grep -rn 'withParentRequestId' packages/` → empty
- [ ] `pnpm typecheck` clean across shared / api / worker
- [ ] Full test suites green
- [ ] Manual trace: synthetic GitHub webhook with known `X-Request-Id` shows same `parentRequestId` on `processPushEvent` → `classifyChange` → `computeFreshness` log lines

## Out of scope

- Worker-side log binding ([[ATL-047-task-worker-payload-reader]] — consumer side, scope clarified to remove producer-side work)
- ESLint guard for `console.log` ([[ATL-048-task-eslint-no-console-guard]] — also adds wrapper-only-producer CI grep in same task)
- `jobId` dedup derivation ([[ATL-015-story-job-dedup-keys]] — wrapper leaves `jobIdSeed` slot; future-additive)
- Zod payload schemas ([[ATL-016-story-zod-schema-scaffolding]] — wrapper continues to inject; ATL-016 type-narrows the consumer)

## Linked

- [[ATL-014-story-api-observability]] (parent story)
- [[project_api_observability]] (system design — queue.service.ts wrapper section)
- Plan: `~/.claude/plans/iridescent-wobbling-petal.md`
