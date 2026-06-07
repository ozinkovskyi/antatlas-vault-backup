---
id: ATL-033
type: task
status: todo
priority: p3
area: eng
parent: none
created: 2026-06-07
updated: 2026-06-07
estimate: S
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
