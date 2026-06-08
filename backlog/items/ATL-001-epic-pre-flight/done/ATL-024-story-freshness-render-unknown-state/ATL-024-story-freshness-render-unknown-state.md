---
id: ATL-024
type: story
status: done
priority: p1
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
completed: 2026-06-07
estimate: S
shippedAs: "antatlas-app 1743f19"
---

# ATL-024 — Render `unknown` freshness state in the UI

## Why

`DocFreshnessState.state = "unknown"` already exists in the model and is the most differentiating answer for a trust product (per [[ref_freshness_workflow]] Staff-Eng audit — rendering Track B as the primary badge moves rating from 6/10 to 8/10). The UI hides it today; rows whose match is `needs_review` / `unmapped` silently fall back to legacy `FreshnessScore` calendar buckets, masking the divergence between the two tracks.

## Definition of Done

- [ ] A doc whose match is `needs_review` / `unmapped` renders an `Unknown` row with reason text
- [ ] `Unknown` rows are filterable via the existing filter bar
- [ ] Touches: `antatlas-app/src/data/types.ts`, `antatlas-app/src/hooks/useFreshness.ts` (~L51-55), `antatlas-app/src/components/dashboard/FreshnessTable.tsx` (~L20-26 and L408-453), `antatlas-api/packages/api/src/routes/freshness.ts` (~L90)

## Notes

Migrated from `~/.claude/projects/-Users-vozinkovskyi-dev-antatlas/backlog/freshness-table.md#B-2` (generated 2026-04-30 from `/review-trio` synthesis on Freshness doc table → plan `~/.claude/plans/hashed-juggling-petal.md`). Source: review-trio Principal #1, synthesis E #3.

File:line references are 17+ days old — re-grep before editing.

## Linked

- [[ref_freshness_workflow]] (dual-track context: Track A legacy vs Track B new)
- [[project_freshness_decision_logic]] (canonical algorithm)
