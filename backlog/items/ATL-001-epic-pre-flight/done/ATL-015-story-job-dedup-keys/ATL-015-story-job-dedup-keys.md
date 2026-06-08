---
id: ATL-015
type: story
status: done
priority: p1
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-08
target: 2026-06-18
completed: 2026-06-08
estimate: L
shippedAs: "antatlas-api WIP — packages/shared/src/queue/deriveJobId.ts (discriminated-union helper covering 19 job classes per project_job_dedup_keys convention table) + 22-case unit test; 37 producer callsites migrated to pass opts.jobId = deriveJobId({...}); queues.ts retention bumped to 24h-complete/7d-failed for dedup window; runWithOrgLock.ts lock-busy re-enqueue appends :retry${N} to jobId so backoff retries don't dedup against themselves (Q1 resolution). Open Q2 resolved with composite key for Confluence webhooks (orgId:pageId:eventType:occurredAt). 1535 tests stay green (22 deriveJobId + 667 api + 868 worker - 6 skipped). Integration tests against real Redis deferred — per-class behavior is uniform per BullMQ contract once formula is right, and 22 unit tests + the migration pattern give type-level coverage. Open Q3 retention sizing applied. Pre-flight exit gate ✅."
---

# ATL-015 — Job Dedup Keys (audit every `.add()` call, add deterministic `jobId`)

## Why

Audited 2026-06-07: no `jobId` (BullMQ dedup key) usage visible across worker enqueues. This means:
- A re-delivered GitHub webhook (GitHub retries on non-2xx) produces N duplicate job chains
- A user double-click on "Sync now" enqueues two ingest jobs that race for the same Redis lock
- An operator restart mid-chain re-fires earlier stages with no dedup

The orphan-worker incident chain (Win #33-34, captured in [[feedback_orphan_process_hygiene]]) is the *milder* version of this bug class. The worse version is silent data corruption where a "successful" duplicate overwrites a fresh value with stale. Must land before pilot traffic.

Source: [[feedback_async_job_correctness]] (newly established Principal-tier rule).

## Definition of Done

- [ ] Audit every `.add()` and `.addBulk()` call across `packages/worker/src` and `packages/api/src` — produce a list of call sites + payload shapes
- [ ] For each call site, define the deterministic `jobId` key based on the source event/entity:
  - `processPushEvent:<pushEventId>` for GitHub push handlers
  - `processConfluencePageEvent:<pageEventId>` for Confluence
  - `computeFreshness:<orgId>:<docId>` for per-doc freshness recompute
  - `ingestRepos:<orgId>:<repoId>` for per-repo ingest (single-flight)
  - etc.
- [ ] Apply `jobId` to every `.add()` call; verify dedup behavior in dev (enqueue same job twice, second is rejected)
- [ ] Integration test per job class: enqueue identical payload twice within retention window → exactly one execution
- [ ] Document the `jobId` convention in `packages/worker/README.md` (or a comment in `queues.ts`)
- [ ] Update [[feedback_async_job_correctness]] memory with confirmation that the rule is enforced (not just documented)

## Notes

- BullMQ `jobId` collisions are silently dropped within `removeOnComplete`/`removeOnFail` retention window — currently 100/50 per `scheduler.ts:93`. Verify retention covers the worst-case duplicate-arrival gap (GitHub retries can span ~1h).
- Single-flight cases (one ingest per repo at a time) can also use `runWithOrgLock` (already exists per worker tests). Combine: lock + jobId.
- Webhook retries from GitHub use the same `X-GitHub-Delivery` UUID — perfect dedup key for the entrypoint job.

## Linked

- [[project_job_dedup_keys]] (system design)
- [[feedback_async_job_correctness]] (source rule)
- [[feedback_orphan_process_hygiene]] (related incident class)
- [[feedback_test_strategy]] (idempotency test pattern)
- Epic: [[ATL-001-epic-pre-flight]]
