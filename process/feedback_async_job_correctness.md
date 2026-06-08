---
name: feedback-async-job-correctness
description: "BullMQ job rules: idempotency, bounded fan-out, dedup keys, dead-letter visibility, never silently retry forever. AntAtlas's 5-stage worker chain is the most correctness-sensitive surface."
metadata:
  node_type: memory
  type: feedback
  last_validated: 2026-06-08
---

The worker chain (extractDependencies → buildArchitecture → linkDocsToCode → computeFreshness → generateDocUpdateDraft) is the most correctness-sensitive surface in AntAtlas. Webhook bursts, retries, network blips, and operator restarts all hit it. Build every job as if it will be invoked 3 times for every "logical" trigger — because under retries, network errors, and dedup-key collisions, it will.

**Why:** AntAtlas 2026-06-07. `packages/worker/src/queues.ts:11` configures `attempts: 3` and exponential backoff. Good baseline. But there are no `jobId` dedup keys visible across job enqueues (audited via `grep "jobId"`). This means a re-delivered GitHub webhook produces N duplicate job chains; a user double-click on "Sync now" enqueues two ingest jobs that race for the same Redis lock. The orphan-worker incident (Win #33-34, captured in [[feedback_orphan_process_hygiene]]) is the *milder* version of this class of bug; the worse version is silent data corruption that a "successful" job overwrites cleanly.

**How to apply:**

- **Idempotency is mandatory for every job.** Re-running a job with the same payload must produce the same outcome (or a no-op). Patterns that enforce this:
  - For "process event N" jobs: derive `jobId` deterministically from the event id (`jobId: \`processPushEvent:${pushEventId}\``). BullMQ refuses duplicate `jobId`s within the retention window.
  - For "sync repo X" jobs: use a single-flight lock (`runWithOrgLock` exists in worker tests — verify it's used in every ingest entrypoint).
  - For writes: `upsert` keyed on a natural composite, not `create`. If you can't upsert, check-then-write inside a transaction with a uniqueness constraint backing it.
- **Bounded fan-out.** A repo with 10,000 commits or a 500-page Confluence space cannot be allowed to enqueue 10K+ jobs in a single tick. Rules:
  - Fan-out jobs (anything that enqueues N children) MUST batch (`addBulk` with explicit chunk size ≤ 100) AND log the total.
  - Cross-org fan-out runs through a rate-limiter (per-org quota, not per-job).
  - Webhook → first-stage job must be bounded too: if a single GitHub push touches 800 files, the resulting job chain should process them in batches, not enqueue 800 children.
- **Dead-letter visibility.** `attempts: 3` is fine; what's NOT fine is failed jobs disappearing into a Redis "failed" set with no surface. Every job class must:
  - Log failure with `level: "error"`, `jobId`, `orgId`, `attempt`, `error.message`, `error.stack` (truncated).
  - Surface failed-job counts in a health/admin endpoint (per-class, per-org).
  - Have a documented manual-replay path for postmortems.
- **Schema-versioned job payloads.** Job payload shapes are an API between producer (API process) and consumer (worker process). When you change a payload field:
  - Add the new field as optional first → deploy worker → deploy API that writes it → make required in next deploy.
  - Never rename or repurpose a payload field — add a new one, remove the old in a second pass.
  - Validate payloads with Zod on job entry (see [[feedback_type_safety_boundaries]]) and fail loudly on unknown shape.
- **No silent infinite retries.** Default `attempts: 3` is correct. If you bump it >5 for a class, document why in code AND add an alert on attempt-3 failures.
- **Job ownership clear in code.** One file per job class, one queue per logical workflow stage, one queue handler per file. No "kitchen-sink" worker file that handles 6 job types. (Already the case for most; preserve it.)

**The pattern to copy:** the existing `runWithOrgLock` + `workerSingletonGuard` discipline. Extend that level of explicitness to dedup keys and fan-out batching.

Linked: [[feedback_multi_tenancy_invariants]] (orgId in every payload), [[feedback_type_safety_boundaries]] (Zod for payloads), [[feedback_observability_baseline]], [[feedback_orphan_process_hygiene]].
