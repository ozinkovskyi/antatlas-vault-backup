---
id: ATL-032
type: story
status: todo
priority: p3
area: eng
parent: none
created: 2026-06-07
updated: 2026-06-07
estimate: S
---

# ATL-032 — Persist filter/sort state in URL

## Why

Reload loses triage position. Triage is the primary loop on this page. Power users will hit this on day one.

## Definition of Done

- [ ] Sort, all filter selections, and search term round-trip through the URL
- [ ] Touches: `antatlas-app/src/components/dashboard/FreshnessTable.tsx` (state at top of component)

## Notes

Migrated from `freshness-table.md#B-11` (review-trio Staff #4).

## Linked

- [[ref_freshness_workflow]]
