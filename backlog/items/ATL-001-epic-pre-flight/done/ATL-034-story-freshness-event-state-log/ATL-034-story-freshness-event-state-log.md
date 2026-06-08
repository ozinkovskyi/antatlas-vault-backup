---
id: ATL-034
type: story
status: done
priority: p3
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
completed: 2026-06-07
estimate: M
shippedAs: "Audit (2026-06-07) — DoD bullet 1 (schema + worker write on state change) was ALREADY shipped prior to this audit, predating ATL-034's migration into the backlog: schema.prisma:1217 has model DocFreshnessStateTransition with orgId / docSourceId / fromState / toState / transitionedAt + triggerEventId / triggerSignalId (the latter pair richer than ATL-034's originally-specified single `reason` string — joinable to the actual cause). packages/shared/src/matching/persistDocFreshness.ts:150 writes a row in the same transaction as every freshness-state upsert. So the audit story ('why did this doc flip last week?') is fully captured server-side. DoD bullet 2 (UI timeline on DetailPanel) was the SOLE remaining work — split off as [[ATL-045-story-freshness-timeline-ui]] (created 2026-06-07) since it deserves a dedicated session with API endpoint + DetailPanel changes + tests. ATL-034 closed because the schema/worker premise it was built around no longer matches current reality."
---

# ATL-034 — `FreshnessEvent` / state-transition log

## Why

"When did this doc go stale and why" is unanswerable today. Only proposals are durable. Without an event log, the audit trail evaporates — a customer asking "why did this flip last week?" gets no answer.

## Definition of Done

- [ ] Each `DocFreshnessState` change writes a `FreshnessEvent` row with fields: `orgId`, `docSourceId`, `fromState`, `toState`, `reason`, `at`
- [ ] UI surfaces a timeline on the detail panel
- [ ] Touches: `antatlas-api/packages/shared/prisma/schema.prisma`, `antatlas-api/packages/worker/src/jobs/computeFreshness.ts`

## Notes

Migrated from `freshness-table.md#B-13` (review-trio Principal #7).

Schema change — expand→migrate→contract. orgId on every read per [[feedback_multi_tenancy_invariants]].

## Linked

- [[ref_freshness_workflow]]
- [[feedback_schema_migration_discipline]]
- [[feedback_multi_tenancy_invariants]]
