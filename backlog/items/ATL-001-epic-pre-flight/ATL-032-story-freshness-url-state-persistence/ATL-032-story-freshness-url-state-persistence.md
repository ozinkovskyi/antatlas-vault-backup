---
id: ATL-032
type: story
status: done
priority: p3
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
completed: 2026-06-07
estimate: S
shippedAs: "antatlas-app 3602263 — FreshnessTable now reads + writes URL params for sorting, search (`q`), space/repo/team-owner Sets, drift threshold, status Set. Foreign params (e.g. FreshnessPage's `matchId` deeplink) survive via merge-with-prev pattern; `replace: true` keeps history clean. State seeds lazily from URL on mount (URLSearchParams.get with parse helpers); useEffect syncs on every relevant change. Tests wrapped in MemoryRouter — 5 new ATL-032 tests cover initial-from-q, status-set from URL, search→URL writeback, foreign-param preservation, sort round-trip. All 96 FreshnessTable tests + 935 full app suite green; typecheck clean."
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
