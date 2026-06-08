---
name: feedback-multi-tenancy-invariants
description: "orgId is the single most load-bearing invariant in AntAtlas. Discipline rules at every layer: schema, query, index, log, test. One forgotten clause = cross-tenant data leak."
metadata:
  node_type: memory
  type: feedback
  last_validated: 2026-06-08
---

`orgId` is the foundational tenancy boundary. AntAtlas is multi-tenant by default (34 of 42 Prisma models carry `orgId`). A single missing `orgId:` filter in a query is a cross-tenant data leak — worse than a 500, worse than a downtime, worse than a billing bug. Treat the rule below as non-negotiable.

**Why:** AntAtlas 2026-06-07. Per-route audit: 18 route files touch `orgId`, all read it from `request.org.id` (decorated by `packages/api/src/middleware/orgContext.ts:191`). The pattern works as long as every handler remembers to include `orgId:` in every `where`/`create`/`update`. There is no data-layer enforcement today. At 50 customers, "remember to include orgId" is one PR-review miss away from catastrophic disclosure. A B2B sales cycle dies on a single such incident.

**How to apply:**

- **Schema layer**: every customer-owned model has `orgId String` + `@@index([orgId, ...])` as the FIRST column of every composite index. Models that don't carry `orgId` (system tables: `Organization`, `User`, `MigrationLog`, etc.) are explicitly allowlisted in code comments. Adding a new model? Default to including `orgId` unless you can justify global scope in writing.
- **Query layer**: every `prisma.<model>.{findFirst,findMany,findUnique,update,delete,count}` MUST include `orgId: request.org.id` in `where`. No exceptions for "admin" queries — admin still has an orgId. The only legitimate exception is system-table queries, and those should be wrapped in a clearly-named helper (`systemQuery.*`) that signals intent.
- **Cross-org lookup is a code smell**. If you need to check "does this user belong to org X", lookup by `(userId, orgId)` composite, not by id then compare. The compare-after-lookup pattern is where the bugs live (see `proposals.ts:201` — guard exists but it's reactive, not preventive).
- **Worker layer**: every job payload MUST include `orgId`. Every job's first action: extract `orgId` from payload, log it, pass it to every Prisma call. No global Prisma cache by org — that's how you leak. Jobs that aggregate across orgs (analytics, billing rollups) must be explicitly named (`*CrossOrg*`) and reviewed line-by-line.
- **Logs**: include `orgId` in every structured log line. Without it, prod debugging requires guessing which customer triggered the bug.
- **Tests**: every data-path integration test creates two orgs and verifies operations from org-A cannot see/mutate org-B's data. This is the single most valuable test pattern AntAtlas can adopt — make it standard.

**Architectural improvement worth doing in 2026 (not optional past 50 customers)**: introduce a Prisma extension (or repository wrapper) that injects `orgId` into every query for a request's lifetime and throws if a query against a multi-tenant model is missing it. Until then, this rule is enforced by discipline alone.

Linked: [[feedback_solid]] (DIP — repository pattern), [[feedback_security_boundaries]], [[feedback_observability_baseline]] (orgId in every log).
