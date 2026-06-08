---
id: ATL-047
type: task
status: in-progress
priority: p1
area: eng
parent: ATL-014
created: 2026-06-08
updated: 2026-06-08
target: 2026-06-15
estimate: M
scopeChange: "2026-06-08 — ATL-046 absorbed the producer/forwarding side via the shared enqueue() wrapper. This task is now CONSUMER-side only — read parentRequestId from job.data and bind to the logger for the lifetime of each job. Plan: ~/.claude/plans/iridescent-wobbling-petal.md."
---

# ATL-047 — Worker reads `parentRequestId` from job payload + binds to logger

## Why

[[ATL-046-task-add-parent-request-id-callsites]] puts `parentRequestId` on every payload (via the shared `enqueue()` boundary wrapper) AND auto-forwards it on worker re-enqueues. The remaining gap is consumer-side: each job processor must read `parentRequestId` from `job.data` and bind it to its logger so worker log lines carry the trace key.

## Definition of Done

- [ ] New `packages/worker/src/lib/logger.ts` exports `sharedLogger(jobName, job)` that returns a pino child with `{ jobName, jobId, orgId, parentRequestId }` bound (orgId + parentRequestId read from `job.data`)
- [ ] Every job processor replaces its per-file `pino({ name })` with `sharedLogger(...)` — pattern matches what's already done in API for `request.log.child({ requestId })`
- [ ] Verification: trigger any chain from API with known parentRequestId; `grep` worker logs for that ID and see log lines from every worker stage that touched the chain

## Out of scope

- Forwarding `parentRequestId` from a worker re-enqueue (already done by [[ATL-046-task-add-parent-request-id-callsites]]'s `enqueue()` wrapper via `{ parentJob: job }`)
- Producer-side changes (also covered by ATL-046)

## Linked

- [[ATL-014-story-api-observability]] (parent story)
- [[ATL-046-task-add-parent-request-id-callsites]] (producer + forwarding side)
