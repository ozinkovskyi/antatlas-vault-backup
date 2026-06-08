---
id: ATL-014
type: story
status: done
priority: p1
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-08
target: 2026-06-15
completed: 2026-06-08
estimate: S
shippedAs: "Cascade-closed 2026-06-08 — all 4 child tasks done: ATL-046 (enqueue() boundary wrapper, 37 producers migrated) + ATL-047 (worker sharedLogger, 24 files migrated, redaction normalised) + ATL-048 (ESLint no-console + structural grep guards locking in 046+047 posture) + ATL-049 (5 high-value handler action logs). API observability is structurally complete on both producer + consumer sides and structurally enforced at lint time. Pre-flight exit gate item ✅."
partialShippedAs: "antatlas-api dd4f6af — foundation: shared logger + Fastify plugin + withParentRequestId on 3/19 .add() sites. Remainder: 16 sites + worker-side reader + ESLint guard + 5 high-value handler logs"
---

# ATL-014 — Wire API Observability (structured logging on every route)

## Why

Audited 2026-06-07: API has **0 logger calls** vs worker's 187. The API surface is unobservable in prod. The first pilot incident at 3am on a customer call ("onboarding doesn't work") will have nothing to grep — debugging will be by guess. Day-one prerequisite for pilots in [[ATL-002-epic-first-contact|First Contact]].

Source: [[feedback_observability_baseline]] (newly established Principal-tier rule).

## Definition of Done

- [ ] Fastify `onResponse` hook logs every request with: `requestId`, `method`, `path`, `statusCode`, `durationMs`, `orgId` (if available), `userId` (if available)
- [ ] `pino` instance available via Fastify decorator (`request.log` or `app.log`) — handlers can add structured context with `request.log.info({ action, ... }, "msg")`
- [ ] Strict redaction configured: `redact: ["*.token", "*.apiKey", "*.body", "headers.authorization", "headers.cookie"]`
- [ ] `requestId` propagates into enqueued jobs as `parentRequestId` in payload (lets webhook → chain → proposal trace as one operation)
- [ ] CI lint fails on `console.log` in non-test code
- [ ] At least 5 high-value handlers (orgs, repos, freshness, proposals, github webhook) have explicit `logger.info` action lines beyond the automatic request log
- [ ] Manual verification: hit each of the 5 handlers, see structured log line with orgId

## Notes

- Worker already uses `pino` — copy the pattern from `packages/worker/src/jobs/computeFreshness.ts:32`.
- No `/metrics` endpoint required for this story; metrics are a follow-up.
- Do NOT log doc bodies, code diffs, OAuth tokens, or Anthropic prompts containing customer data — see redaction rules in source memory.

## Linked

- [[project_api_observability]] (system design)
- [[feedback_observability_baseline]] (source rule)
- [[feedback_multi_tenancy_invariants]] (orgId in every log)
- [[feedback_security_boundaries]] (redaction is a security control)
- Epic: [[ATL-001-epic-pre-flight]]
