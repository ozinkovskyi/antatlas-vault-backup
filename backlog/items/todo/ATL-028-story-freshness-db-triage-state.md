---
id: ATL-028
type: story
status: todo
priority: p2
area: eng
parent: none
created: 2026-06-07
updated: 2026-06-07
estimate: M
---

# ATL-028 — DB-backed triage state for every doc (matched or not)

## Why

Triage state currently lives in `localStorage`. Lost on browser clear, invisible to teammates. For unmatched docs that's the only path today — meaning two reviewers can re-triage the same row endlessly without realizing.

## Definition of Done

- [ ] A triage decision (`reviewed` / `dismissed` / `needs_review`) on a row without a `DocCodeMatch` persists in DB
- [ ] Decision survives a hard refresh AND a different browser
- [ ] Touches: `antatlas-app/src/pages/FreshnessPage.tsx` (~L164 and L348-357), `antatlas-api/packages/shared/prisma/schema.prisma`

## Notes

Migrated from `freshness-table.md#B-7` (review-trio Principal #2, Skeptic #7).

Schema change — follow expand→migrate→contract per [[feedback_schema_migration_discipline]]. Multi-tenant — orgId on every read per [[feedback_multi_tenancy_invariants]].

## Linked

- [[ref_freshness_workflow]]
- [[feedback_schema_migration_discipline]]
- [[feedback_multi_tenancy_invariants]]
