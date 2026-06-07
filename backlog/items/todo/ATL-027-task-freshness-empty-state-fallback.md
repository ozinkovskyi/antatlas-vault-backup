---
id: ATL-027
type: task
status: todo
priority: p2
area: product
parent: none
created: 2026-06-07
updated: 2026-06-07
estimate: S
---

# ATL-027 — Default-filter empty-state safety net

## Why

First paint shows an empty table for users with zero `needs_review` items. No banner explains why. New-customer "is this thing working?" moment.

## Definition of Done

- [ ] When `needs_review` count is 0, the default filter falls back to "All" with a small banner: "No items need review. Showing all rows."
- [ ] Touches: `antatlas-app/src/components/dashboard/FreshnessTable.tsx` (~L306)

## Notes

Migrated from `freshness-table.md#B-6` (review-trio Staff #4).

## Linked

- [[ref_freshness_workflow]]
