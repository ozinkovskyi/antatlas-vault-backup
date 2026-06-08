---
name: feedback-type-safety-boundaries
description: "TypeScript types are not enough at process boundaries. Zod validates job payloads, webhook bodies, API requests, and config. Prisma types never leak into public API responses. Schema is the truth — derived types are the contract."
metadata:
  node_type: memory
  type: feedback
  last_validated: 2026-06-08
---

TypeScript types disappear at runtime. Anywhere AntAtlas crosses a process or trust boundary — webhook bodies from GitHub/Confluence, job payloads from API to worker, env vars, external API responses, request bodies from the dashboard — types are only as good as runtime validation. Skip Zod at these boundaries and you ship undefined behavior the moment a webhook field disappears or a job payload drifts between deploys.

**Why:** AntAtlas 2026-06-07. `grep "z\.object"` across `packages/shared/src/` finds exactly one schema (`persistMatchDecision.ts:42`). Job payloads are typed at compile-time via shared `Payload` types but never validated at runtime entry to the worker. A producer-consumer schema drift between API and worker — exactly the kind of bug shipping a column rename causes — will silently corrupt data instead of failing loudly with a Zod error. Same risk for webhook bodies: GitHub adds a new optional field, you destructure assuming the old shape, get `undefined`, write `null` to DB.

**How to apply:**

- **Zod schemas live in `packages/shared/src/schemas/`** (create if missing), one file per logical boundary (`webhooks/githubPush.schema.ts`, `jobs/computeFreshnessPayload.schema.ts`, etc.). Schema is the source of truth; derive TS types via `z.infer<typeof S>`.
- **Every job handler validates its payload on entry:**
  ```ts
  const payload = ComputeFreshnessPayloadSchema.parse(job.data);
  // payload is now both compile-time AND runtime safe
  ```
  Throw on parse failure. Log the raw payload + jobId. Increment a `payload-rejected` counter (see [[feedback_observability_baseline]]).
- **Every webhook route validates the body** before dispatching. GitHub/Confluence/Clerk payloads are external — never trust the type signature.
- **Every external API response is parsed.** GitHub API returns 200 with an unexpected shape? Better to error in the parse than to silently `undefined`-down.
- **Env vars are parsed once at boot via Zod.** No `process.env.X` scattered through the code — single `env.ts` that exports a parsed `env` object. Missing/invalid env → crash on boot, not on first request.
- **API responses never return raw Prisma types.** The Prisma model is the DB schema; the API response is the public contract. Coupling them means every internal column rename is a breaking API change. Use response schemas (`z.object`) per route and map explicitly. Yes this is more boilerplate. The boilerplate is the point.
- **Request bodies on API routes use Fastify's Zod integration** (`fastify-type-provider-zod` or equivalent). Schema-driven validation + OpenAPI generation for free.
- **Never use `as any`, `as unknown as X`, or `// @ts-expect-error`.** These are admissions of an unresolved boundary. If you genuinely need them, leave a comment with the issue link and a deadline.

**The standard to hold:** if a field crosses a process/trust boundary, it has a Zod schema. No exceptions for "internal" boundaries — API↔worker IS a process boundary even though both are AntAtlas code.

Linked: [[feedback_async_job_correctness]] (validated payloads), [[feedback_security_boundaries]] (validated webhook bodies), [[feedback_solid]] (DIP — depend on the schema, not the producer).
