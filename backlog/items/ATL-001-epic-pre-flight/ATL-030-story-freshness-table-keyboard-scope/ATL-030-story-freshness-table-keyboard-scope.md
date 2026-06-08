---
id: ATL-030
type: story
status: done
priority: p3
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
completed: 2026-06-07
estimate: S
shippedAs: "antatlas-app 7f29cd2 — j/k keyboard listener scoped from document to FreshnessTable's outer surface element (tabIndex=-1 + auto-focus on mount when nothing else has focus). Sibling pages mounted in the same SPA can no longer have their keydowns stolen because element-scoped listeners only receive events from descendants. 5 new tests guard: tabIndex render, defensive auto-focus (skip when input already focused), sibling-keydown does NOT move row, surface-scoped keydown DOES move row."
---

# ATL-030 — Scope `FreshnessTable` keyboard handler to active page

## Why

Global `document.addEventListener("keydown")` mounted unconditionally — j/k conflict with any other page mounted in the same SPA. Latent bug; ships as soon as a second j/k-listening page lands.

## Definition of Done

- [ ] Pressing j/k on a different active page no longer moves the focused row in the (background) Freshness table
- [ ] Touches: `antatlas-app/src/components/dashboard/FreshnessTable.tsx` (~L669)

## Notes

Migrated from `freshness-table.md#B-9` (review-trio Staff #4).

## Linked

- [[ref_freshness_workflow]]
