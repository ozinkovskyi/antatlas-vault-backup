---
id: ATL-047
type: task
status: done
priority: p1
area: eng
parent: ATL-014
created: 2026-06-08
updated: 2026-06-08
target: 2026-06-15
completed: 2026-06-08
estimate: M
scopeChange: "2026-06-08 — ATL-046 absorbed the producer/forwarding side via the shared enqueue() wrapper. This task narrowed to CONSUMER-side: read parentRequestId from job.data and bind to the logger for the lifetime of each job."
shippedAs: "antatlas-api WIP — packages/worker/src/lib/logger.ts (baseLogger + sharedLogger with per-name memoisation) + 6-case test. Migrated all 24 worker files (14 job processors get function-scope sharedLogger shadow; 10 non-job + helper files get baseLogger swap). Bonus: every worker logger now inherits REDACT_PATHS from @antatlas/shared via createLogger, closing the previously-quiet redaction-miss surface where 24 bare pino instances ignored the shared config. 868/868 worker tests + typecheck clean."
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
