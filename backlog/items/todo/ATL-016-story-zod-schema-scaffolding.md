---
id: ATL-016
type: story
status: todo
priority: p2
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
target: 2026-06-21
estimate: L
---

# ATL-016 — Zod Schema Scaffolding at Process/Trust Boundaries

## Why

Audited 2026-06-07: exactly **one** Zod schema exists in `packages/shared/src/` (`persistMatchDecision.ts:42`). Job payloads pass between API and worker typed at compile-time only — a producer/consumer drift during a payload-shape change will silently corrupt data instead of failing loudly. Same risk for webhook bodies (GitHub adds an optional field, destructure assumes old shape, `undefined` → `null` in DB) and env vars (missing → first-request crash instead of boot crash).

Source: [[feedback_type_safety_boundaries]] (newly established Principal-tier rule).

## Definition of Done

- [ ] Create `packages/shared/src/schemas/` directory with subfolders: `webhooks/`, `jobs/`, `env/`, `external/`
- [ ] **Top-5 boundaries covered** (the highest-risk ones first):
  - [ ] `env/env.schema.ts` — every `process.env.X` AntAtlas reads. Parsed once at boot in API + worker; crash on boot if invalid.
  - [ ] `webhooks/githubWebhook.schema.ts` — push, pull_request, installation events
  - [ ] `webhooks/confluenceWebhook.schema.ts` — page_created/updated/removed
  - [ ] `webhooks/clerkWebhook.schema.ts` — user, organization, membership events
  - [ ] `jobs/<n>.schema.ts` — one schema per job class in `packages/worker/src/jobs/` (≥20 schemas). Start with the 5 in the main chain (extractDependencies → buildArchitecture → linkDocsToCode → computeFreshness → generateDocUpdateDraft).
- [ ] Every job handler validates payload on entry: `const payload = MyPayloadSchema.parse(job.data)`; throw on parse failure with structured log line including raw payload + jobId
- [ ] Every webhook route validates body before dispatching
- [ ] Derive TS types via `z.infer<typeof S>` — no hand-written types parallel to schemas
- [ ] Fastify routes adopt `fastify-type-provider-zod` (or equivalent) — schema-driven request validation + OpenAPI generation for free
- [ ] CI lint fails on `as any`, `as unknown as X`, `// @ts-expect-error` in non-test code (or each one carries a comment with issue link + deadline)
- [ ] Contract tests per job: construct payload → validate via schema → run handler. Drift = test failure.

## Notes

- Scope: top-5 boundaries this story; remaining boundaries (Anthropic responses, Stripe webhooks, etc.) follow in later stories.
- API responses → schema (don't return raw Prisma types) is a related rule but deferred to a follow-up story — too big to bundle here.
- The `env/env.schema.ts` change is the highest-value single hour: prevents "I forgot to set CLERK_SECRET" from being a runtime mystery.

## Linked

- [[project_zod_schema_scaffolding]] (system design)
- [[feedback_type_safety_boundaries]] (source rule)
- [[feedback_async_job_correctness]] (validated payloads)
- [[feedback_security_boundaries]] (validated webhook bodies)
- [[feedback_solid]] (DIP — depend on schema, not producer)
- [[feedback_test_strategy]] (contract tests)
- Epic: [[ATL-001-epic-pre-flight]]
