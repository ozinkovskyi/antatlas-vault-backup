---
id: ATL-047
type: task
status: todo
priority: p1
area: eng
parent: ATL-014
created: 2026-06-08
updated: 2026-06-08
target: 2026-06-15
estimate: S
---

# ATL-047 — Worker reads `parentRequestId` from job payload + binds to logger

## Why

[[ATL-046-task-add-parent-request-id-callsites]] puts `parentRequestId` on the wire, but it's only useful if the worker side actually reads it and tags every log line of that job with it. Without this task, you can `grep parentRequestId=abc123` in API logs but not in worker logs — chain is broken at the queue boundary.

## Definition of Done

- [ ] Job processor wrapper extracts `parentRequestId` from `job.data` and binds it via `logger.child({ parentRequestId })` for the lifetime of the job
- [ ] Pattern matches what `computeFreshness.ts:32` does today for orgId — copy that shape
- [ ] If a job re-enqueues a child job, child inherits parent's `parentRequestId` (chain stays unbroken)
- [ ] Verification: trigger a job from API with known parentRequestId; `grep` worker logs for that ID and see ≥3 log lines (start, mid, end of job)

## Linked

- [[ATL-014-story-api-observability]] (parent story)
- [[ATL-046-task-add-parent-request-id-callsites]] (writer side)
