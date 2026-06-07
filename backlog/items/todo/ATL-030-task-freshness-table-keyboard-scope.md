---
id: ATL-030
type: task
status: todo
priority: p3
area: eng
parent: none
created: 2026-06-07
updated: 2026-06-07
estimate: S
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
