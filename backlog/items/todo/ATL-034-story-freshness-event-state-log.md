---
id: ATL-034
type: story
status: todo
priority: p3
area: eng
parent: none
created: 2026-06-07
updated: 2026-06-07
estimate: M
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
