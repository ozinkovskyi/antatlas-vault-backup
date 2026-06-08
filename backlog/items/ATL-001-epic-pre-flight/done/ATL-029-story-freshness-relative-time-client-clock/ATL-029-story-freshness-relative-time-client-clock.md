---
id: ATL-029
type: story
status: done
priority: p3
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
completed: 2026-06-07
estimate: S
shippedAs: "antatlas-app 65ae778 — formatRelative dropped 'Today/Yesterday/Xd ago/Xw ago' (day-based, client-clock-skew-sensitive). New shape: <1min='just now', <1h='Xm ago', <24h='Xh ago', ≥24h=absolute date (with year when prior calendar year). Exported with optional `now` arg for deterministic testing. 8 new tests inject deterministic `now` and assert: minute/hour boundaries, no Today/Yesterday labels ever, year-shown rule, future-date guard, skew-stability guard. Full app suite 925 pass / 2 pre-existing fail; typecheck clean. NOTE: two other formatRelative copies exist (UsagePanel already takes `now`, RetentionPanel does not) — out of scope for this task."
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
