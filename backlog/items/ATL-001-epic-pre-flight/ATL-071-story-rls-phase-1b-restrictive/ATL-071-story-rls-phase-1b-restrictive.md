---
id: ATL-071
type: story
status: todo
priority: p2
area: eng
parent: ATL-001
created: 2026-06-08
updated: 2026-06-08
target: 2026-07-15
estimate: L
spawned-from: ATL-022
---

# ATL-071 — RLS Phase 1b: RESTRICTIVE policies + cross-cutting adoption

## Why

[[ATL-022-story-postgres-rls-rollout|ATL-022]] Phase 1a shipped the schema safety net (RLS enabled + PERMISSIVE policies) + the `withOrgContext` helper + the Fastify decorator. That was zero-enforcement-risk by design — RLS is "on" but every policy lets every row through.

Phase 1b is the enforcement step: switch policies to
  `USING (org_id = current_setting('app.org_id', true)::uuid)`
so a forgotten `where: { orgId }` filter returns 0 rows instead of leaking cross-tenant. To do that safely, EVERY caller (~50 API route handlers + 16 worker job handlers + 3 MCP tool handlers) must first migrate to `withOrgContext` / `request.txWithOrg`. Otherwise the switch breaks production.

This is the cross-cutting code migration that justified splitting from ATL-022.

## Definition of Done

### Phase 1b table scope

- [ ] Same 11 tables as ATL-022 Phase 1a — switch policy from `USING (true)` to `USING (org_id = current_setting('app.org_id', true)::uuid)`
- [ ] `organizations` + `organization_members` — switch to membership-based policy: `USING (id IN (SELECT org_id FROM organization_members WHERE user_id = current_setting('app.user_id', true)::uuid))`

### App-layer adoption (prerequisite for the policy switch)

- [ ] All API route handlers that touch in-scope tables migrated from `prisma.X.findMany({ where: { orgId } })` to `request.txWithOrg(tx => tx.X.findMany({ where: { orgId } }))`
- [ ] All worker job handlers wrapped in `withOrgContext(prisma, job.data.orgId, ...)`
- [ ] MCP tool handlers (when ATL-019 ships) wrap their reads in `withOrgContext`
- [ ] Lint guard added: in-scope table accesses outside `withOrgContext` fail CI

### Verification

- [ ] Two-org integration tests per in-scope table: query under org-A returns A's rows, NEVER B's; query with unset GUC returns 0 rows (default-deny)
- [ ] Negative test: remove the `orgId:` filter from a Prisma call in a test → query returns 0 rows (RLS catches what app forgot)
- [ ] Performance check: RLS adds <5% latency on a 95p representative query
- [ ] Migration runbook: `ALTER POLICY ... USING (...)` per table + verified rollback path

### Migration ordering (expand → migrate → contract)

- [ ] Phase 1b.0 (pre-deploy): all app code migrated to use `withOrgContext` / `request.txWithOrg` — deployed to prod; verified zero regression (PERMISSIVE policy makes this safe — calls pass with or without the helper)
- [ ] Phase 1b.1 (policy switch): single migration drops + recreates each policy with the restrictive USING clause — rollback is one-liner per table
- [ ] Phase 1b.2 (regression test): negative-test in CI proves enforcement

## Notes

- The `withOrgContext` helper ALREADY EXISTS — exported from `@antatlas/shared` since commit c5482a4. New work here is adoption, not infrastructure.
- The Fastify `request.txWithOrg` decorator ALREADY EXISTS — wired since commit 9ddba1a. New work is calling it from each handler.
- 16 worker job handlers don't have the Fastify decorator (they're not in an HTTP context). They call `withOrgContext(prisma, job.data.orgId, ...)` directly.
- This story is intentionally `target: 2026-07-15` (~5 weeks) — not pre-flight gating. Phase 1a closes the pre-flight ask; Phase 1b is a post-pilot hardening.
- `personal_access_tokens` (created by ATL-018) and `mcp_usage_events` (created by ATL-019) — they should be created with RESTRICTIVE policies from day 0, not PERMISSIVE. Document this in their respective stories.

## Linked

- [[ATL-022-story-postgres-rls-rollout]] (Phase 1a — parent)
- [[feedback_multi_tenancy_invariants]] (source rule)
- [[feedback_schema_migration_discipline]] (expand→migrate→contract — this story IS the migrate step)
- [[feedback_test_strategy]] (two-org test + negative test patterns)
- Epic: [[ATL-001-epic-pre-flight]]
