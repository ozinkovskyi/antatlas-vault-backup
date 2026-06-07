---
name: project_api_observability
description: Structured pino logging on every Fastify route — requestId per request, orgId/userId attached, requestId propagated into BullMQ job payloads as parentRequestId, strict redaction. Day-one prerequisite for First Contact.
metadata:
  type: project
---

## Why

Audited 2026-06-07: API has **2** `console.warn` calls (`packages/api/src/lib/audit.ts:48`, `packages/api/src/services/opsAlerts.ts:82`) — zero structured logger calls. Worker has 187 pino instances. The asymmetry is the bug: the first pilot incident at 3am ("onboarding doesn't work") leaves nothing to grep on the API side, and the existing pattern of one-pino-per-file in the worker is *also* wrong — it makes cross-file correlation impossible without a shared `requestId`. Day-one prerequisite for [[ATL-002-epic-first-contact]]. Source rule: [[feedback_observability_baseline]].

Three correlated changes ship together:
1. API gets a shared pino logger via Fastify's built-in `logger` option (already partially wired at `packages/api/src/server.ts:29–37`, but routes don't use it).
2. A `requestId` (Fastify auto-generates one — surface it explicitly) is attached to every request log AND threaded into every enqueued job as `parentRequestId` in the payload.
3. Worker jobs replace per-file `pino({ name: "..." })` with a shared `packages/worker/src/lib/logger.ts` that takes `parentRequestId` (if any) + `jobId` + `orgId` as default fields.

## Data model

Log line shape (JSON Lines, stdout):

```json
{
  "ts": "2026-06-15T03:14:22.118Z",
  "level": "info",
  "requestId": "req_01HRX9...",
  "parentRequestId": null,
  "jobId": null,
  "orgId": "org_xxx",
  "userId": "user_yyy",
  "method": "POST",
  "path": "/api/v1/freshness/recompute",
  "statusCode": 202,
  "durationMs": 87,
  "action": "freshness.recompute.enqueued",
  "msg": "..."
}
```

`parentRequestId` is present in job logs that originated from an API request. `jobId` is present in worker logs. `orgId` is ALWAYS set for authenticated routes; explicitly `null` for `/health`, webhook routes before auth resolves.

Redaction config (Pino `redact` option, applied at logger init):

```ts
redact: {
  paths: [
    "*.token", "*.apiKey", "*.secret", "*.password",
    "*.body", "*.html", "*.markdown",
    "headers.authorization", "headers.cookie", "headers['x-github-delivery'].*",
    "req.body.installation.access_tokens_url",
  ],
  censor: "[REDACTED]",
}
```

Fastify route enqueue adds `parentRequestId` to payload — implemented as a `queue.service.ts` wrapper, not at each call site:

```ts
// packages/api/src/services/queue.service.ts (new shape)
export function enqueue(queue: Queue, name: JobName, payload: any, opts?: JobsOptions, request?: FastifyRequest) {
  const enriched = { ...payload, parentRequestId: request?.id ?? null };
  return queue.add(name, enriched, opts);
}
```

Every existing `await llmQueue.add(JOBS.X, payload)` becomes `await enqueue(llmQueue, JOBS.X, payload, opts, request)`. ~25 API-side enqueue sites need migration.

## Flow diagrams

### Topology

```
┌───────────────────────────────────────────────────────────────────────────┐
│ Fastify API process (packages/api, port 3001)                              │
│                                                                            │
│   ┌──────────────────┐    ┌──────────────────┐    ┌──────────────────┐   │
│   │ Fastify          │ →  │ authPlugin       │ →  │ orgContext mw    │   │
│   │ (logger: pino,   │    │ (sets userId)    │    │ (sets request.   │   │
│   │  genReqId auto)  │    │ packages/api/src/│    │  org.id)         │   │
│   │ server.ts:29     │    │ plugins/auth.ts  │    │ middleware/      │   │
│   └────────┬─────────┘    └──────────────────┘    └────────┬─────────┘   │
│            │                                                │              │
│            │ request.log (pino child)                       │              │
│            ▼                                                ▼              │
│   ┌──────────────────────────────────────────────────────────────────┐   │
│   │ Route handlers — request.log.info({ action, ... }, "msg")         │   │
│   │  • orgs.ts        • repos.ts      • freshness.ts                  │   │
│   │  • proposals.ts   • github.ts     • confluence.ts (24 routes)     │   │
│   └────────────────────────────┬─────────────────────────────────────┘   │
│                                │                                          │
│                                │ enqueue(queue, name, payload, opts, req) │
│                                │ — adds parentRequestId = request.id      │
│                                ▼                                          │
│   ┌──────────────────────────────────────────────────────────────────┐   │
│   │ queue.service.ts (shared enqueue wrapper)                         │   │
│   └────────────────────────────┬─────────────────────────────────────┘   │
└────────────────────────────────┼──────────────────────────────────────────┘
                                 │
                                 │ BullMQ payload now carries
                                 │ { ...originalPayload, parentRequestId }
                                 ▼
                ┌────────────────────────────────────┐
                │ Redis (BullMQ queue storage)       │
                │  githubQueue / confluenceQueue /   │
                │  freshnessQueue / webhookQueue /   │
                │  archQueue / slackQueue / llmQueue │
                └────────────────┬───────────────────┘
                                 │
                                 ▼
┌───────────────────────────────────────────────────────────────────────────┐
│ Worker process (packages/worker)                                           │
│                                                                            │
│   ┌──────────────────────────────────────────────────────────────────┐   │
│   │ lib/logger.ts (NEW) — sharedLogger(jobName, { jobId, orgId,      │   │
│   │   parentRequestId }) → pino child                                 │   │
│   └────────────────────────────┬─────────────────────────────────────┘   │
│                                │                                          │
│                                ▼                                          │
│   ┌──────────────────────────────────────────────────────────────────┐   │
│   │ All 20+ jobs — replace pino({ name }) with sharedLogger(...)      │   │
│   │  • extractDependencies  • buildArchitecture                       │   │
│   │  • linkDocsToCode       • computeFreshness                        │   │
│   │  • generateDocUpdateDraft  • processPushEvent  ...                │   │
│   └──────────────────────────────────────────────────────────────────┘   │
└───────────────────────────────────────────────────────────────────────────┘
                                 │
                                 │ stdout JSON lines
                                 ▼
                ┌────────────────────────────────────┐
                │ Logging sink (TBD per environment) │
                │  dev: pino-pretty (already set)    │
                │  prod: Vector → Loki/CloudWatch    │
                └────────────────────────────────────┘
```

### requestId propagation across a real call

```
Customer click → POST /api/v1/freshness/recompute
        │
        │ Fastify auto-assigns requestId = req_01HRX9ABC...
        │ orgContext attaches request.org.id = org_xxx
        ▼
request.log.info({ action: "freshness.recompute.requested", orgId, userId }, "...")
        │
        │ route handler calls enqueue(...)
        │ payload becomes { orgId, parentRequestId: "req_01HRX9ABC..." }
        ▼
BullMQ enqueues COMPUTE_FRESHNESS, jobId set by Gap 2 convention
        │
        ▼
Worker computeFreshness picks up job
        │ sharedLogger("computeFreshness", { jobId: job.id, orgId,
        │                                    parentRequestId: payload.parentRequestId })
        ▼
logger.info({ action: "freshness.compute.started", ... })  // parentRequestId present
        │
        │ enqueues child: GENERATE_DOC_UPDATE_DRAFT
        │ child payload carries forward parentRequestId
        ▼
Worker generateDocUpdateDraft picks up child job
        │ sharedLogger("generateDocUpdateDraft", { ..., parentRequestId })
        ▼
Single grep over all logs by parentRequestId reconstructs the chain end-to-end.
```

## Trust boundaries / multi-tenancy

Per [[feedback_multi_tenancy_invariants]]:

- `orgId` is a REQUIRED field in every authenticated-route log. CI lint: any `request.log.info(...)` call inside a route file (`packages/api/src/routes/*.ts`) that is post-orgContext must include `orgId` in the structured fields. Webhook routes (pre-auth, like `/api/v1/webhooks/github`) are exempt — they log with `orgId: null` and a later log line resolves orgId once the payload is parsed.
- `parentRequestId` is NEVER cross-tenant. It encodes a single API request; even if a single request fans out to N jobs across M orgs (it shouldn't, but defensively), the parentRequestId is the request identity, not an org one. orgId is the tenant boundary; parentRequestId is the causal boundary.
- Redaction is part of the trust boundary, per [[feedback_security_boundaries]]: no doc bodies, no Anthropic prompts, no tokens, no OAuth headers ever appear in logs. The redaction config is the single source of truth — paths added there propagate to every logger child.

## Failure modes & idempotency

Per [[feedback_observability_baseline]] and [[feedback_security_boundaries]]:

1. **Redaction miss.** A new env var or webhook field shape adds a token-bearing path that doesn't match an existing redact glob. Mitigation: redaction config has unit tests that feed known-sensitive payloads and assert `[REDACTED]` appears. New routes adding fields must extend the test corpus.
2. **Log spam during burst.** A misbehaving customer + retry storm produces 10k logs/sec; pino is fast but downstream Vector/Loki rate-limits. Mitigation: sampling on `level: "info"` for hot paths is OUT of MVP — we accept full firehose at pilot scale (< 100 RPS). Revisit when median RPS > 500.
3. **Missing orgId before auth.** `/api/v1/health` and webhook routes pre-resolve orgId. Don't fail the request because of a logging shape rule — log with `orgId: null` explicitly so the structured field is always present.
4. **Logger imported in non-route code.** Shared helpers (e.g., `packages/api/src/lib/audit.ts`) need a logger but have no `request.log`. Pattern: take logger as a constructor argument or use the top-level `app.log`. Do NOT instantiate a new pino — that loses the redaction config.
5. **parentRequestId race.** If a request returns 202 and the job runs 30s later, the original request is already long-gone from the logs (depending on retention). parentRequestId is for *grep correlation*, not session lookup. This is fine.

## Open questions

- **Q1**: Pino transport in prod — direct JSON to stdout + Vector sidecar, or `pino-transport` to push directly? Recommend stdout + Vector (separates log shipping from app concerns). Decide at first deployment.
- **Q2**: Per-route `serializers` for known objects (e.g., `repo`, `proposal`)? Useful for grep but couples logger to domain. Punt to a follow-up story; not blocking.
- **Q3**: Log retention SLA? Pilot ops doesn't have one yet. Default 30 days at the sink layer.

## Linked

- [[ATL-014-story-api-observability]] (parent backlog item)
- [[feedback_observability_baseline]] (source rule)
- [[feedback_multi_tenancy_invariants]] (orgId in every log)
- [[feedback_security_boundaries]] (redaction is a security control)
- [[project_job_dedup_keys]] (Gap 2 — `jobId` is the partner field to `parentRequestId` for end-to-end tracing)
- [[project_zod_schema_scaffolding]] (Gap 3 — Zod-validated payloads will include `parentRequestId` as a typed field)
