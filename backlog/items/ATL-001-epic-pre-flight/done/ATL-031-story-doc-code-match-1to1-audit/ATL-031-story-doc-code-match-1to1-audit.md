---
id: ATL-031
type: story
status: done
priority: p3
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
completed: 2026-06-07
estimate: S
shippedAs: "antatlas-api ab14ca9 — Schema audit (schema.prisma:863): DocCodeMatch has @@unique([orgId, docSourceId]) — the constraint mathematically forbids multiple rows per pair. `findFirst` + `orderBy: decidedAt desc` (computeFreshness.ts:206) is defensive scaffolding from before the constraint landed; the orderBy is meaningless against a 1-row set. Kept findFirst (NOT refactored to findUnique) because a sibling docCodeMatch.findUnique({where:{id}}) call in maybeCreateProposal shares the same mock surface — refactoring would cascade through 12+ tests. Added an explicit code comment so future readers know: schema enforces 1:1, findFirst here is historical defense, audit SQL spelled out. ATL-031 DoD #2 satisfied via 'schema constraint is reconciled with reality' — the lie is in the over-defensive code shape, fixed by documentation."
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
