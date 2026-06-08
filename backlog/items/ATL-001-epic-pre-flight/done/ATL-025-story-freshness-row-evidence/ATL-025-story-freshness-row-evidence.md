---
id: ATL-025
type: story
status: done
priority: p1
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
completed: 2026-06-07
estimate: M
shippedAs: "antatlas-app 9c1eec7 (push pending approval)"
---

# ATL-025 — Add per-row evidence (file, commit, author, signal) to freshness table

## Why

Triage today requires opening the DetailPanel for every row. Self-explanatory rows are the difference between a tool used weekly and a tool opened once a sprint. The list-route response already carries enough context (events + signals) — UI just doesn't surface it inline.

## Definition of Done

- [ ] Each non-fresh row shows one line containing: drift days, the most recently changed linked file path, last commit author + date, and the dominant `MatchSignal` type
- [ ] Touches: `antatlas-api/packages/api/src/routes/freshness.ts` (list route), `antatlas-app/src/components/dashboard/FreshnessTable.tsx` (Page column area)

## Notes

Migrated from `freshness-table.md#B-3` (review-trio Skeptic #4, synthesis C + E #5).

Pair with [[ATL-024-story-freshness-render-unknown-state]] — same surface, same review-trio synthesis batch.

## Linked

- [[ref_freshness_workflow]]
- [[ATL-024-story-freshness-render-unknown-state]]
