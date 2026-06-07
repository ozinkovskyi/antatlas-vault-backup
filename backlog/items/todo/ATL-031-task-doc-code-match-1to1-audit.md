---
id: ATL-031
type: task
status: todo
priority: p3
area: eng
parent: none
created: 2026-06-07
updated: 2026-06-07
estimate: S
---

# ATL-031 — Audit `DocCodeMatch` 1:1 invariant for `(orgId, docSourceId)`

## Why

`computeFreshness.ts` reads with `findFirst` + `orderBy: decidedAt desc` as if multiple rows can exist; the schema's compound unique should make it impossible. Either the code or the schema is lying — find out which and fix the divergence so future-you doesn't trust the wrong one.

## Definition of Done

- [ ] Audit script run confirms 1:1 across all orgs
- [ ] Either the `findFirst` becomes `findUnique` OR the schema constraint is reconciled with reality
- [ ] Touches: `antatlas-api/packages/worker/src/jobs/computeFreshness.ts` (~L76-80), `antatlas-api/packages/shared/prisma/schema.prisma`

## Notes

Migrated from `freshness-table.md#B-10` (review-trio Staff #5).

## Linked

- [[ref_freshness_workflow]]
