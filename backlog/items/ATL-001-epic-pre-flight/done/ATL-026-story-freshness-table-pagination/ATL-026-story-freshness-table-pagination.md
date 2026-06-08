---
id: ATL-026
type: story
status: done
priority: p2
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
completed: 2026-06-07
estimate: S
shippedAs: "antatlas-app 3614a79 — hook return shape changed to { items, total, hasMore }; FreshnessTable accepts serverTotal prop; warning-coloured 'Showing X of N' banner renders when serverTotal > data.length. 5 new tests guard render conditions. Full app suite 914 pass + 2 pre-existing fail. Pre-existing test mocks adapted via array→shape shim so 45 FreshnessPage tests survived unchanged."
---

# ATL-026 — Truncation banner or pagination past 100 rows

## Why

Hardcoded `pageSize: "100"` in `useFreshness.ts` silently drops data — direct contradiction of "see all your stale docs." With >100 docs in any real org, the table lies by omission.

## Definition of Done

- [ ] With >100 docs in a dev org, the user sees either pagination controls or a "Showing 100 of N" banner
- [ ] Touches: `antatlas-app/src/hooks/useFreshness.ts` (~L92), `antatlas-app/src/components/dashboard/FreshnessTable.tsx` (~L780-790)

## Notes

Migrated from `freshness-table.md#B-5` (review-trio Staff #4, Principal #4).

## Linked

- [[ref_freshness_workflow]]
