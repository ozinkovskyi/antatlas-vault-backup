---
name: project_zod_schema_scaffolding
description: Zod schemas at every process/trust boundary — webhooks, BullMQ job payloads, Anthropic responses, Fastify routes. Env is already Zod'd via config.ts; this design fills the remaining boundaries. Replaces JSON.parse-as-cast and naked TS interfaces.
metadata:
  type: project
---

## Why

Audited 2026-06-07: exactly **one** Zod schema exists in the codebase — `packages/shared/src/matching/persistMatchDecision.ts:42-53` (`SignalsSnapshotSchema`). It guards a single JSONB persistence boundary. Every other process boundary is unguarded:

- **Webhook bodies** (`packages/api/src/routes/github.ts:512`, `packages/api/src/routes/confluence.ts:394`): `JSON.parse(rawBody) as SomeType` — no runtime check. GitHub adds an optional `repository.archived_at` field; destructure assumes old shape; `undefined` flows into DB as `null`.
- **BullMQ job payloads** (`packages/shared/src/types/jobs.ts`): 5 main-chain payloads are pure TS interfaces (e.g., `interface ExtractDependenciesPayload { orgId: string }`). Compile-time typed only. A producer/consumer drift during a payload-shape change silently corrupts data instead of failing loudly.
- **Anthropic SDK responses** (`packages/worker/src/integrations/claude.client.ts:175-184`): `(await resp.json()) as { id?, content, usage? }` — same naked cast. If Anthropic adds a `tool_use` block before the `text` block, `data.content[0]?.text` returns `undefined`, drafter silently writes "" to DB.

Note: **env vars are already Zod-validated** via `packages/api/src/config.ts:3-66` and `packages/worker/src/config.ts:1-113`. The story DoD ([[ATL-016-story-zod-schema-scaffolding]]) lists env as an item, but the audit shows it's already done. Drop env from scope; focus on webhooks + jobs + external SDKs.

Source rule: [[feedback_type_safety_boundaries]]. This design also discharges parts of [[feedback_security_boundaries]] (validated bodies = stricter trust boundary) and [[feedback_async_job_correctness]] (validated payloads = idempotent against drift).

## Data model

### Directory structure

```
packages/shared/src/schemas/
├── webhooks/
│   ├── githubWebhook.schema.ts        # push, pull_request, installation
│   ├── confluenceWebhook.schema.ts    # page_created/updated/removed
│   └── clerkWebhook.schema.ts         # user, organization, membership
├── jobs/
│   ├── extractDependencies.schema.ts
│   ├── buildArchitecture.schema.ts
│   ├── linkDocsToCode.schema.ts
│   ├── computeFreshness.schema.ts
│   ├── generateDocUpdateDraft.schema.ts
│   ├── processPushEvent.schema.ts
│   ├── processConfluencePageEvent.schema.ts
│   ├── classifyChange.schema.ts
│   ├── ingestRepos.schema.ts
│   ├── ingestConfluence.schema.ts
│   └── ... (one per job class, ≥20 files)
└── external/
    ├── anthropic.schema.ts             # /v1/messages response
    └── github.schema.ts                # narrow REST responses we depend on
```

Pattern (file template):

```ts
// packages/shared/src/schemas/jobs/computeFreshness.schema.ts
import { z } from "zod";

export const ComputeFreshnessPayloadSchema = z.object({
  orgId: z.string().uuid(),
  pageIds: z.array(z.string()).optional(),
  advanceSyncStage: z.boolean().optional(),
  parentRequestId: z.string().nullable().optional(),  // from [[project_api_observability]]
});

export type ComputeFreshnessPayload = z.infer<typeof ComputeFreshnessPayloadSchema>;
```

`packages/shared/src/types/jobs.ts` interfaces are **deleted**, not parallel-maintained. Consumers import the type via `z.infer`.

### Replacement at the boundary

Job handler entry:

```ts
// packages/worker/src/jobs/computeFreshness.ts (pattern)
import { ComputeFreshnessPayloadSchema } from "@antatlas/shared/schemas/jobs/computeFreshness.schema";

async function handler(job: Job) {
  const payload = ComputeFreshnessPayloadSchema.parse(job.data); // throws ZodError on drift
  // ... rest of handler uses typed payload
}
```

Webhook handler entry:

```ts
// packages/api/src/routes/github.ts (pattern)
import { GitHubPushEventSchema } from "@antatlas/shared/schemas/webhooks/githubWebhook.schema";

app.post<{ Body: string }>("/api/v1/webhooks/github", async (request, reply) => {
  const parsed = JSON.parse(request.body);
  const event = githubEventType(request.headers["x-github-event"]);
  if (event === "push") {
    const payload = GitHubPushEventSchema.parse(parsed); // throws on shape mismatch
    // ... rest of handler
  }
});
```

External SDK:

```ts
// packages/worker/src/integrations/claude.client.ts (pattern)
import { AnthropicMessageResponseSchema } from "@antatlas/shared/schemas/external/anthropic.schema";

const raw = await resp.json();
const data = AnthropicMessageResponseSchema.parse(raw); // throws if Anthropic adds breaking shape
```

### Fastify type-provider (deferred)

`@fastify/type-provider-zod` is **not yet installed** (`packages/api/package.json:17-28`). Installing it gives free OpenAPI generation + automatic request validation at the route level. This belongs in a follow-up story — too coupled with route refactor to bundle here. The current design parses Zod manually inside handlers; type-provider migration is mechanical later.

## Flow diagrams

### Boundary map — what enters where

```
┌──────────────────────────────────────────────────────────────────────────┐
│ EXTERNAL TRUST BOUNDARY — everything entering is hostile until validated │
╔══════════════════════════════════════════════════════════════════════════╗
║                                                                          ║
║   ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌─────────────┐ ║
║   │ GitHub       │  │ Confluence/  │  │ Clerk        │  │ User HTTP   │ ║
║   │ webhook      │  │ Atlassian wh │  │ webhook      │  │ requests    │ ║
║   └──────┬───────┘  └──────┬───────┘  └──────┬───────┘  └──────┬──────┘ ║
║          │                 │                 │                 │        ║
║          ▼                 ▼                 ▼                 ▼        ║
║   ┌──────────────────────────────────────────────────────────────────┐  ║
║   │ schemas/webhooks/*.schema.ts  +  schemas/api/*.schema.ts          │  ║
║   │   GitHubPushEventSchema.parse(body)                               │  ║
║   │   ConfluencePageEventSchema.parse(body)                           │  ║
║   │   ... throw ZodError on mismatch → 400 reply, structured log      │  ║
║   └──────────────────────────────────┬───────────────────────────────┘  ║
╚════════════════════════════════════════╪══════════════════════════════════╝
                                         │
                                         ▼ (now typed and validated)
┌──────────────────────────────────────────────────────────────────────────┐
│ INTERNAL TRUST ZONE — API process                                         │
│                                                                           │
│   Route handlers                                                          │
│         │                                                                 │
│         │ enqueue(...) with payload                                       │
│         ▼                                                                 │
│   queue.service.ts.enqueue()                                              │
└──────────────────────────────────┬───────────────────────────────────────┘
                                   │
                                   │ BullMQ — Redis is a process boundary too
                                   │
╔══════════════════════════════════╪═══════════════════════════════════════╗
║ PROCESS BOUNDARY — payloads travel through Redis, may outlive deploys    ║
╚══════════════════════════════════╪═══════════════════════════════════════╝
                                   ▼
┌──────────────────────────────────────────────────────────────────────────┐
│ Worker process                                                            │
│                                                                           │
│   Job handler entry:                                                      │
│     const payload = ComputeFreshnessPayloadSchema.parse(job.data)         │
│                                                                           │
│   ... downstream chain hand-offs each re-parse before re-enqueue.        │
│                                                                           │
│   External SDK calls:                                                     │
│     const claudeResp = AnthropicMessageResponseSchema.parse(raw)          │
└──────────────────────────────────────────────────────────────────────────┘
```

### Producer/consumer drift caught at parse

```
Day 0 — Producer (API route) and Consumer (worker job) both depend on:
        ComputeFreshnessPayloadSchema { orgId, pageIds?, parentRequestId? }

Day 7 — Engineer adds `advanceSyncStage: boolean` to the API enqueue site,
        ships only to API. Worker doesn't get the schema update.

Time T: API enqueues with { orgId, pageIds, advanceSyncStage: true,
                            parentRequestId: "req_..." }
        Worker receives.
        ComputeFreshnessPayloadSchema.parse(job.data)
          → if `advanceSyncStage` is in schema but worker's parse is strict
            on unknown fields, throws.
          → if schema is permissive (default z.object is non-strict),
            the field is silently dropped — consumer doesn't notice,
            advanceSyncStage logic doesn't run.

Resolution: use z.object({}).strict() at every boundary. Drift = ZodError.
            Log includes the raw payload + jobId + parentRequestId for debug.
            CI fails on test for schema parity (golden payload in shared package).
```

### Anthropic response drift

```
Today: data.content[0].text → may be undefined if Anthropic adds
       tool_use as content[0].

With AnthropicMessageResponseSchema.parse(raw):
  Schema enumerates content blocks:
    content: z.array(z.discriminatedUnion("type", [
      z.object({ type: z.literal("text"),     text: z.string() }),
      z.object({ type: z.literal("tool_use"), id: z.string(), name: z.string(), input: z.record(z.any()) }),
      z.object({ type: z.literal("thinking"), thinking: z.string() }),
    ])).min(1)

  If Anthropic ships a new block type tomorrow → parse throws.
  Drafter catches ZodError → falls back to "abstain" path (per
  [[project_impact_feature_system_design]]); does NOT silently write "".
```

## Trust boundaries / multi-tenancy

Per [[feedback_security_boundaries]]:

- **Webhook validation IS a security control.** Without it, malicious or malformed payloads (prototype pollution attempts via `__proto__`, oversized strings, unexpected nested objects) flow into job payloads and DB writes. Zod strict-object mode is the simplest mitigation.
- **No body content reaches logs.** ZodError messages include the path of the failing field, never the value. The full body is logged separately to a debug sink (not stdout) if the env var `DEBUG_WEBHOOK_BODIES` is set — off in prod by default. Aligns with [[feedback_observability_baseline]] redaction.
- **orgId in payload schemas is REQUIRED, not optional.** Every job schema asserts `z.string().uuid()` on orgId. Prevents an accidentally-blank orgId from being treated as "global" and crossing tenants. Per [[feedback_multi_tenancy_invariants]].

## Failure modes & idempotency

Per [[feedback_type_safety_boundaries]] and [[feedback_async_job_correctness]]:

1. **Permissive default catches drift but silently.** `z.object({})` allows unknown fields. Must use `.strict()` for boundary schemas where drift is the failure mode we care about. Internal-only DTO schemas can stay permissive.
2. **Schema in shared package, types derived.** Consumers import `z.infer<typeof S>` from the schema file. NEVER hand-write a parallel TS interface — drift accumulates. CI lint: any `interface XxxPayload` declared in `packages/shared/src/types/jobs.ts` for a job that has a schema is a lint error.
3. **External-SDK schemas can lag.** Anthropic ships a new content block type → parse throws → we abstain. That's correct behavior, but we need a watchdog: log `external_parse_failed` with the raw payload (debug sink) so we know to update the schema. Add to the weekly hygiene ritual ([[ATL-023-story-knowledge-graph-weekly-hygiene]]).
4. **`as any` / `as unknown as` casts in non-test code.** 13 today. Most are `as unknown as Prisma.InputJsonValue` — those won't go away (Prisma's JSON type is too loose for Zod-to-Prisma direct flow). The CI lint rule needs an exception for `Prisma.InputJsonValue`-targeted casts, OR each cast needs a comment with an issue link.
5. **Validation is not free.** Zod parse cost at ~20 jobs/sec is negligible. At 2000 jobs/sec it matters. Pilot is well under threshold; revisit at scale.
6. **Test coverage requirement.** Per the DoD: contract tests per job class. Construct golden payload → schema.parse → run handler → assert outcome. Per [[feedback_test_strategy]] integration tests against real Redis + Postgres.

## Open questions

- **Q1**: Strictness default — `.strict()` on all boundary schemas, or `.passthrough()` with allowlist? Lean strict (forces explicit additions; loud).
- **Q2**: `packages/shared/src/types/jobs.ts` deletion timing — same PR as schemas land, or follow-up cleanup? Cleaner to delete same-PR (consumer can't import both); risks PR size. Recommend: delete same-PR.
- **Q3**: Fastify type-provider-zod adoption — bundle with this story or separate? Separate (route surface refactor is its own scope; this story has 20+ files already).
- **Q4**: Anthropic schema maintenance — pin to a specific SDK shape? Anthropic versions their API; could pin to `2023-06-01` version header (already in `claude.client.ts`). Schema is then frozen to that version. Bump deliberately.

## Linked

- [[ATL-016-story-zod-schema-scaffolding]] (parent backlog item)
- [[feedback_type_safety_boundaries]] (source rule)
- [[feedback_async_job_correctness]] (validated payloads)
- [[feedback_security_boundaries]] (validated webhook bodies)
- [[feedback_solid]] (DIP — depend on schema, not producer)
- [[feedback_test_strategy]] (contract tests against real infra)
- [[project_api_observability]] (Gap 1 — `parentRequestId` field is added to job schemas here)
- [[project_job_dedup_keys]] (Gap 2 — schemas describe payloads, jobId derives from them)
- [[project_impact_feature_system_design]] (downstream — drafter abstains on ZodError)
