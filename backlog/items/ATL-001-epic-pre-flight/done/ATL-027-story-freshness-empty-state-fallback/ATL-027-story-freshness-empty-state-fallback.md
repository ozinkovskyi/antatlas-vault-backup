---
id: ATL-027
type: story
status: done
priority: p2
area: product
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
completed: 2026-06-07
estimate: S
shippedAs: "antatlas-app 2199152 — empty-state split: `data.length===0 && activeFilters.length===0` shows positive 'No freshness pages yet' + onboarding hint (no Clear button); filtered-empty keeps existing 'No pages match your filters' + Clear escape hatch. Note: original DoD ('default needs_review filter falls back to All') was already addressed by ffe2993 (Triage default removed); current fix targets the active failure mode — misleading 'Clear filters' copy when no filters exist. 3 new tests guard both variants + clear-from-filtered-empty round-trip. Full app suite 917 pass / 2 pre-existing fail; typecheck clean."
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
