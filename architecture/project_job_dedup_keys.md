---
name: project_job_dedup_keys
description: Deterministic BullMQ jobId derivation rule per call site. Closes the duplicate-chain class (GitHub retries, user double-click, restart mid-chain). Convention table + retention sizing + chain hand-off rules + orgId-scoped keys for multi-tenant safety.
metadata:
  type: project
---

## Why

Audited 2026-06-07: ~25 API-side and ~20 worker-side `.add()` callsites, ZERO `jobId` usage anywhere. BullMQ default behavior: every `.add()` enqueues a new job. Concrete failure classes already possible:

- **GitHub webhook retry**: GitHub re-delivers on non-2xx within ~1 hour. Each retry adds another `processPushEvent` job. With the 5-stage chain (extractDependencies → buildArchitecture → linkDocsToCode → computeFreshness → generateDocUpdateDraft) fan-out from each, a single hiccup creates 5N duplicate jobs.
- **User double-click on "Sync now"** in dashboard → two `ingestRepos` enqueues, both grab the `runWithOrgLock` (`packages/worker/src/runWithOrgLock.ts:100-103`), the second re-enqueues with backoff, eventually runs, and races for the same Redis resources.
- **Operator `pnpm dev:restart` mid-chain** re-enqueues from upstream stage; downstream may already have run. No dedup → both runs land, second overwrites the first with stale signals.

All idempotency today is database-layer (unique constraints, upsert semantics). That's necessary but not sufficient: it protects writes, not work. A duplicated `generateDocUpdateDraft` still costs a full LLM call and burns the budget.

Source rule: [[feedback_async_job_correctness]]. Companion story: [[ATL-015-story-job-dedup-keys]].

## Data model

### jobId derivation table (the convention, one row per job class)

| Job class | jobId formula | Source of identity | Notes |
|---|---|---|---|
| `PROCESS_PUSH_EVENT` | `push:${X-GitHub-Delivery}` | GitHub delivery header (UUID) | Perfect entrypoint dedup; retries share the UUID |
| `PROCESS_PR_WEBHOOK` | `pr:${X-GitHub-Delivery}` | GitHub delivery header | Same |
| `PROCESS_CONFLUENCE_PAGE_EVENT` | `confluencePage:${orgId}:${confluencePageId}:${eventType}:${occurredAt}` | Composite (Atlassian gives no delivery UUID) | If timestamps drift in retries, dedup window may miss; acceptable for pilot |
| `INGEST_REPOS` | `ingestRepos:${orgId}` | Single-flight per org | One ingest at a time per org; if requested mid-flight, dedup drops the second |
| `INGEST_CONFLUENCE` | `ingestConfluence:${orgId}` | Single-flight per org | Same |
| `EXTRACT_DEPENDENCIES` | `extractDeps:${orgId}:${triggerJobId}` | Origin chain hop | `triggerJobId` is the upstream job that scheduled this — passed in payload |
| `BUILD_ARCHITECTURE` | `buildArch:${orgId}:${triggerJobId}` | Origin chain hop | Same |
| `LINK_DOCS_TO_CODE` | `linkDocs:${orgId}:${triggerJobId}` | Origin chain hop | Same |
| `COMPUTE_FRESHNESS` | `computeFreshness:${orgId}:${triggerJobId}` OR `computeFreshness:${orgId}:${docId}` | Chain hop OR targeted recompute | Targeted recompute (single-doc) keys on docId; chain hop keys on trigger |
| `GENERATE_DOC_UPDATE_DRAFT` | `genDraft:${orgId}:${proposalId}` | Proposal-scoped | One draft per proposal at a time |
| `WRITE_PROPOSAL_DRAFT_TO_CONFLUENCE` | `writeProposal:${orgId}:${proposalId}` | Same | Same |
| `SEND_SLACK_ALERT` | `slack:${orgId}:${alertHash}` | Alert content hash | Prevents spamming the channel on bug |
| `CLASSIFY_CHANGE` | `classifyChange:${orgId}:${changeEventId}` | DB row id | Each change-event row gets ≤1 classify job |
| `EXTRACT_SPEC_DIFF` | `extractSpec:${orgId}:${changeEventId}` | Same | Same |
| `EXTRACT_DOC_IN_REPO_DIFF` | `extractDocDiff:${orgId}:${changeEventId}` | Same | Same |

### Retention sizing (the dedup window)

Current (`packages/worker/src/scheduler.ts:93` scheduler queue): `removeOnComplete: 100, removeOnFail: 50`.

Current (`packages/worker/src/queues.ts:10-13` default for all named queues): NONE configured → BullMQ default behavior (keep all completed jobs). This is actually fine for dedup (jobs stay in Redis), but Redis fills.

Proposed:

```ts
// packages/worker/src/queues.ts
const defaultJobOptions = {
  attempts: 3,
  backoff: { type: "exponential" as const, delay: 5000 },
  removeOnComplete: { age: 24 * 3600, count: 10000 },  // age 24h, cap 10k
  removeOnFail:     { age: 7 * 24 * 3600, count: 500 }, // age 7d, cap 500
};
```

24h covers GitHub's retry window (~1h) plus enough to debug yesterday's incidents. 10k-count cap prevents Redis bloat (at ~5 jobs/min sustained, 24h is ~7200 jobs; 10k leaves headroom). For the scheduler queue (`scheduler.ts:41`), keep current 100/50 — those jobs are operator-driven and don't need long dedup.

### Helper: shared enqueue wrapper

The enqueue wrapper introduced for [[project_api_observability]] (`packages/api/src/services/queue.service.ts`'s `enqueue()`) also takes a `jobId` parameter. Each call site explicitly computes its key:

```ts
await enqueue(
  webhookQueue,
  JOBS.PROCESS_PUSH_EVENT,
  jobPayload,
  { jobId: `push:${deliveryId}` },
  request,
);
```

For worker-side chain hand-off, the existing `packages/worker/src/runWithOrgLock.ts:100-103` interaction with jobId needs to be made explicit (Open Q1).

## Flow diagrams

### Enqueue with deterministic jobId

```
┌───────────────────────────────────────────────────────────────────────┐
│ Caller (API route OR worker chain hand-off)                            │
│                                                                        │
│   Compute jobId from convention table:                                 │
│     • Webhook entrypoint:  push:${X-GitHub-Delivery}                   │
│     • Chain hop:           computeFreshness:${orgId}:${triggerJobId}   │
│     • Targeted recompute:  computeFreshness:${orgId}:${docId}          │
└────────────────────────────────┬──────────────────────────────────────┘
                                 │
                                 │ enqueue(queue, name, payload,
                                 │         { jobId: "<derived>" }, request)
                                 ▼
┌───────────────────────────────────────────────────────────────────────┐
│ BullMQ Queue.add()                                                     │
│                                                                        │
│   Check Redis: does a job with this jobId exist in retention window?   │
│                                                                        │
│    YES (active OR waiting OR completed-within-age)                     │
│      → return existing job; nothing enqueued; log dedup_hit            │
│                                                                        │
│    NO                                                                  │
│      → enqueue new job with jobId; proceed normally                    │
└────────────────────────────────┬──────────────────────────────────────┘
                                 │
                                 ▼
                       (one execution OR drop)
```

### GitHub webhook retry — what changes

```
Time T:    GitHub POST /webhooks/github with X-GitHub-Delivery = del-AAA
           jobId = "push:del-AAA"
           Redis: empty → enqueue, execute, 5-stage chain runs

Time T+30s: GitHub retries (T was 502 due to brief Redis blip)
           SAME X-GitHub-Delivery = del-AAA
           jobId = "push:del-AAA"  (same)
           Redis: job present (completed, age 30s < 24h retention)
           → DEDUP HIT → log "dedup_hit jobId=push:del-AAA"; no new job
           Chain does NOT re-run. PR processed exactly once.

Time T+1h: GitHub retries again, jobId still in retention
           → DEDUP HIT, second-attempt also a no-op

Time T+25h: Retention expires from Redis.
           If GitHub retried at T+25h (it wouldn't — retry window is ~1h)
           → would re-execute. Acceptable.
```

### Chain hand-off with deterministic jobIds

```
Trigger: ingestRepos finishes for org_xxx, jobId="ingestRepos:org_xxx" (single-flight)
         │
         │ triggerJobId passed forward in payload
         ▼
extractDependencies enqueued
  jobId = "extractDeps:org_xxx:ingestRepos:org_xxx"
  → unique per (org, originating ingest); restart safe
         │
         ▼
buildArchitecture enqueued
  jobId = "buildArch:org_xxx:extractDeps:org_xxx:ingestRepos:org_xxx"
  → chain-cumulative key; if extractDeps re-runs from a restart,
    buildArch's jobId is the same → BullMQ dedup blocks duplicate buildArch.
         │
         ▼
linkDocsToCode  → "linkDocs:org_xxx:buildArch:..."
         │
         ▼
computeFreshness → "computeFreshness:org_xxx:linkDocs:..."
         │
         ▼
generateDocUpdateDraft → "genDraft:org_xxx:proposalId" (proposal-scoped, not chain-scoped)
```

The cumulative key on chain stages is the elegant part: it encodes the entire causal chain in the jobId, so any re-fire upstream that produces the same proximate trigger will dedup downstream automatically. The string can get long; that's fine — Redis keys to 16KB.

## Trust boundaries / multi-tenancy

Per [[feedback_multi_tenancy_invariants]]:

- **Every per-org job's jobId MUST encode `orgId`.** This prevents cross-tenant dedup collisions: org A's `computeFreshness:docId-X` and org B's `computeFreshness:docId-X` would collide otherwise (docIds are UUIDs so the practical collision odds are tiny, but the type signature of the rule should be "orgId in the key", not "trust UUID randomness").
- Webhook entrypoints (`push:${deliveryId}`) are pre-auth — they don't have orgId yet. That's fine; the deliveryId is GitHub-scoped and unique across orgs. The first thing the handler does is resolve orgId from the GitHub installation; subsequent enqueues are org-scoped.
- The `runWithOrgLock` helper (`packages/worker/src/runWithOrgLock.ts:12,29`) defines two scopes (DOC_PIPELINE_SCOPE, PROPOSAL_PIPELINE_SCOPE). The jobId convention is orthogonal: lock = serialize per scope; jobId = dedupe enqueue. Both apply.

## Failure modes & idempotency

Per [[feedback_async_job_correctness]] and [[feedback_test_strategy]]:

1. **Dedup window too short.** If retention drops below GitHub's retry window (~1h), retries become re-executions. Mitigation: `removeOnComplete.age = 24h` (4× margin). Watch in prod logs for `dedup_hit` rate spikes — that's the canary.
2. **Dedup window too long.** A legitimate user wants to recompute a doc that the system computed yesterday. With `computeFreshness:${orgId}:${docId}` and 24h retention, the second compute is dropped silently. Mitigation: targeted recomputes from the dashboard append a salt: `computeFreshness:${orgId}:${docId}:user:${userId}:${timestampHour}` — collapses retries within the same hour, but a manual "recompute again" 5 minutes later still keys differently.
3. **Schema drift in payload.** If a payload field is added/removed, jobId stays the same but consumer breaks. This is [[project_zod_schema_scaffolding]]'s problem; the jobId convention assumes payload validity is enforced elsewhere.
4. **`runWithOrgLock` + `jobId` interaction.** Both attempt to serialize. If `runWithOrgLock` re-enqueues with a new `_lockBusyRetries++` and the same jobId, BullMQ may dedup the retry. Need to verify: either the re-enqueue mutates the jobId to include `_lockBusyRetries` count, or the lock-busy path skips dedup. Open Q1.
5. **Test coverage gap.** No BullMQ-level dedup tests exist today. DoD requires an integration test per job class: enqueue identical payload twice → exactly one execution. Per [[feedback_test_strategy]], these run against real Redis (no mocks).

## Open questions

- **Q1**: `runWithOrgLock` re-enqueue path (`packages/worker/src/runWithOrgLock.ts:134-138`) — when it re-fires the same job after lock contention, what's the jobId? Need to either (a) carry forward the original jobId (then dedup might block legitimate retry) or (b) append `_lockBusyRetries` to the key (clean, but verbose). Decide before implementation. Leaning (b).
- **Q2**: Should the entrypoint jobId for Atlassian webhooks include something more retry-stable than `occurredAt`? Atlassian's payload doesn't include a delivery UUID. Could hash the whole body for a content-based jobId; needs spec read.
- **Q3**: Retention bump for `removeOnComplete` to `age: 24h, count: 10000` — verify Redis sizing in staging before prod cutover.

## Linked

- [[ATL-015-story-job-dedup-keys]] (parent backlog item)
- [[feedback_async_job_correctness]] (source rule)
- [[feedback_orphan_process_hygiene]] (related incident class)
- [[feedback_test_strategy]] (integration test pattern, no mocks)
- [[feedback_multi_tenancy_invariants]] (orgId in every per-org key)
- [[project_api_observability]] (Gap 1 — jobId + parentRequestId together = end-to-end trace)
- [[project_zod_schema_scaffolding]] (Gap 3 — payload validity is its concern, jobId trusts it)
