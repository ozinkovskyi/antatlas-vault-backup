---
id: ATL-049
type: task
status: done
priority: p1
area: eng
parent: ATL-014
created: 2026-06-08
updated: 2026-06-08
target: 2026-06-15
completed: 2026-06-08
estimate: S
shippedAs: "antatlas-api WIP — 5 explicit handler action logs (org.create in routes/orgs.ts, repo.refresh in routes/repos.ts, freshness.refresh in routes/freshness.ts, proposal.approve + proposal.dismiss in routes/proposals.ts, webhook.github.received in routes/github.ts). All route through request.log (or fastify.log for pre-auth webhook) so redaction + requestId binding apply. 667/667 api tests pass — preserved the J1 webhook test contract by keeping the existing message + eventType field while adding the new action: field. ATL-049 was the org.member.add half couldn't be implemented because no standalone endpoint exists; covered by 5 distinct handlers per the spirit of the DoD."
---

# ATL-049 — Explicit action logs on 5 high-value handlers

## Why

The Fastify `onResponse` hook gives one log line per request (method/path/status/duration). That's not enough for the 5 hot paths where "what action did the system take" matters more than "what response shape went out". Per [[ATL-014-story-api-observability]] DoD line 6: "At least 5 high-value handlers have explicit `logger.info` action lines beyond the automatic request log."

## Definition of Done

For each of the 5 handlers below, add at least one `request.log.info({ action, orgId, ...domainFields }, "<verb>")` line beyond the automatic request log:

- [ ] **orgs** — `action: "org.create"` / `"org.member.add"` on the relevant routes
- [ ] **repos** — `action: "repo.connect"` / `"repo.refresh"` with `repoId`
- [ ] **freshness** — `action: "freshness.refresh"` with `orgId` + `repoIds.length`
- [ ] **proposals** — `action: "proposal.approve"` / `"proposal.dismiss"` with `proposalId`
- [ ] **github webhook** — `action: "webhook.github.received"` with `event`, `repoId`, `commits.length`

Each line must include `orgId` and (where available) actor identity (`userId` / `installationId`). Strict redaction (pino redact rules) applies — no token / body / diff in payload.

## Verification

- [ ] `grep '"action": "freshness.refresh"'` in prod log buffer shows a line every time someone hits the refresh button
- [ ] Same for the other 4 handler patterns

## Linked

- [[ATL-014-story-api-observability]] (parent story)
- [[feedback_observability_baseline]] (source rule)
- [[feedback_multi_tenancy_invariants]] (orgId in every log)
