---
id: ATL-029
type: task
status: todo
priority: p3
area: eng
parent: none
created: 2026-06-07
updated: 2026-06-07
estimate: S
---

# ATL-029 — Drop client-clock dependency in `formatRelative`

## Why

Client `new Date()` produces wrong "Today / Yesterday" labels with skewed laptops. Cosmetic but visible — and freshness is a trust product, "Today" being wrong undermines exactly the thing the page sells.

## Definition of Done

- [ ] Relative timestamps reference a server-provided "now" OR are rendered as absolute dates past 24h
- [ ] Touches: `antatlas-app/src/components/dashboard/FreshnessTable.tsx` (~L1009-1018)

## Notes

Migrated from `freshness-table.md#B-8` (review-trio Staff #4).

## Linked

- [[ref_freshness_workflow]]
