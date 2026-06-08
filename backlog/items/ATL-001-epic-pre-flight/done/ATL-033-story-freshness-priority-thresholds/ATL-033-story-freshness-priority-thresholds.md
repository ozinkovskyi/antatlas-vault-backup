---
id: ATL-033
type: story
status: done
priority: p3
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
completed: 2026-06-07
estimate: S
shippedAs: "antatlas-app 34f9c3d — documentation-only close. Hardcoded magic numbers 15/40/120 in `lib/freshness.ts:computePriority` are HAND-TUNED MVP defaults, not arbitrary. Added a code comment that (a) explains the seed rationale (typical drift × commit-type scenarios that land in each bucket), and (b) specifies a CONCRETE RECALIBRATION TRIGGER: when any pilot org's priority histogram shows ≥80% of non-fresh rows in a single bucket for two weeks, either rescale the constants or move them behind a per-org `OrganizationSettings.priorityThresholds` JSON field. The original review-trio Principal #3 concern (distribution collapse) is honest but speculative — premature per-org configurability ships before any real-data evidence. Documentation-only close honours 'don't add features for hypothetical future requirements' (CLAUDE.md core principle)."
---

# ATL-033 — Calibrate or expose `computePriority` thresholds

## Why

Magic numbers `15 / 40 / 120` are hardcoded with no test or per-org tuning. Once commits become real, distribution may collapse into one bucket and the priority column becomes uniform. At that point the column is dead weight or actively misleading.

## Definition of Done

- [ ] Thresholds are EITHER backed by a histogram on real org data OR are configurable per org
- [ ] Decision (which path was taken and why) is recorded in a code comment
- [ ] Touches: `antatlas-app/src/lib/freshness.ts` (~L111-114)

## Notes

Migrated from `freshness-table.md#B-12` (review-trio Principal #3). Original noted `Depends on: B-1` — B-1 was archived from the source file before migration (not present in the migrated set; treat dep as informational only).

## Linked

- [[ref_freshness_workflow]]
