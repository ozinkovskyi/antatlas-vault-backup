---
id: ATL-022
type: story
status: todo
priority: p1
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
target: 2026-06-12
estimate: M
---

# ATL-022 — Postgres Row-Level Security Rollout (MCP-relevant tables Phase 1)

## Why

[[feedback_multi_tenancy_invariants]] says: "One forgotten `orgId:` filter = cross-tenant data leak." Today the rule is enforced by app-layer discipline alone — no DB-level safety net. The MCP server is the forcing function: hostile-prompt input + AI-driven query generation makes "we'll remember the filter" untenable. RLS gives defense-in-depth so a forgotten filter is a 0-row result, not a security incident.

Phase 1 scope: the multi-tenant tables MCP reads. Phase 2 (separate story, post-pilot) rolls out to remaining tables.

Source: [[feedback_multi_tenancy_invariants]] (architectural improvement worth doing in 2026 — not optional past 50 customers), [[project_mcp_server_system_design]] §Per-customer privacy.

## Definition of Done

### Phase 1 table scope (MCP-reads + new MCP tables)

- [ ] `DocSource` — RLS enabled, policy `USING (org_id = current_setting('app.org_id', true)::uuid)`
- [ ] `DocCodeMatch` — same
- [ ] `DocFreshnessState` — same
- [ ] `DocFreshnessStateTransition` — same
- [ ] `Repository` — same
- [ ] `ConfluenceSpace` — same
- [ ] `ServiceNode` — same
- [ ] `Spec` — same
- [ ] `DocUpdateProposal` — same
- [ ] `PersonalAccessToken` (new from [[ATL-018-story-mcp-pat-auth]]) — same
- [ ] `McpUsageEvent` (new from [[ATL-019-story-mcp-core-tools]]) — same
- [ ] `Organization` and `OrganizationMember` — different policy: user must be a member (`USING (id IN (SELECT org_id FROM organization_member WHERE user_id = current_setting('app.user_id', true)::uuid))`)

### Application changes

- [ ] Every API route handler sets `app.org_id` GUC after `orgContext` middleware decorates `request.org` (Prisma transaction wrapper or middleware that runs `SET LOCAL app.org_id = '<uuid>'`)
- [ ] Every worker job sets `app.org_id` at the start of the handler (orgId is in every payload per [[feedback_multi_tenancy_invariants]])
- [ ] MCP server sets `app.org_id` in `patAuth` middleware (per [[ATL-018-story-mcp-pat-auth]])
- [ ] Default-deny mode: if `app.org_id` is unset, policy returns empty (no `current_setting('app.org_id', true)` defaults to NULL → comparison fails → 0 rows). This is the safety net.

### Special cases (system-table allowlist)

- [ ] System tables that are intentionally cross-org (`MigrationLog`, future analytics aggregates) explicitly skip RLS — comment in schema documenting why
- [ ] Operator/admin queries that must span orgs (e.g., billing rollups) use a dedicated `system_query` Prisma instance that runs as a PG role with `BYPASSRLS` — never the default app role

### Migration discipline

- [ ] Migration follows expand pattern per [[feedback_schema_migration_discipline]]:
  - [ ] Phase 1a: enable RLS in `FORCE` mode but with permissive policy (logs only); deploy app code that sets the GUC
  - [ ] Phase 1b: switch policy to restrictive (`USING (...)`); verify no app regressions
- [ ] Migration is reversible: `ALTER TABLE ... DISABLE ROW LEVEL SECURITY` is one statement per table — rollback runbook included in PR

### Verification

- [ ] Two-org integration tests per Phase-1 table: query under org-A returns A's rows, never B's; query with GUC unset returns 0 rows (default-deny)
- [ ] **Negative test**: deliberately remove the `orgId:` filter from a Prisma call in a test; verify it returns 0 rows (RLS catches what app forgot) — proves the defense-in-depth works
- [ ] Performance check: RLS adds <5% latency on a 95p representative query (PG planner usually pushes the policy into the index scan)
- [ ] Audit logs: enable PG `log_statement = 'ddl'` during rollout to catch any missed table

## Notes

- RLS only kicks in if the connection's role is NOT `BYPASSRLS`. The default Prisma user is normal — verify in `docker compose` config. The migration-running user can keep `BYPASSRLS` (migrations need to read system tables across orgs).
- The `current_setting('app.org_id', true)` second arg `true` means "return NULL if unset" (don't error). This is what makes default-deny work without crashing tests that forget to set it (they just get 0 rows, which is the correct failure mode).
- Phase 2 (remaining 22 tables) is a separate story to be created post-pilot. Don't bundle — Phase 1 is the MCP unlock; Phase 2 is the cleanup.

## Linked

- ADR-005 (`antatlas-api/tasks/adr-005-mcp-package-location.md`) — package location decision (RLS is what makes single shared Postgres safe across api/worker/mcp processes)
- [[feedback_multi_tenancy_invariants]] (source rule — RLS is the architectural improvement called out)
- [[feedback_schema_migration_discipline]] (expand/contract pattern for the rollout)
- [[feedback_test_strategy]] (two-org test + negative test patterns)
- [[project_mcp_server_system_design]] (MCP is the forcing function)
- [[ATL-017-story-mcp-package-scaffold]], [[ATL-018-story-mcp-pat-auth]], [[ATL-019-story-mcp-core-tools]] (MCP stories depend on this for defense-in-depth)
- Epic: [[ATL-001-epic-pre-flight]]
