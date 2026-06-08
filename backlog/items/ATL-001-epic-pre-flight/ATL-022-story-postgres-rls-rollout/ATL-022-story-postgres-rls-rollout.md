---
id: ATL-022
type: story
status: done
priority: p1
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-08
completed: 2026-06-08
target: 2026-06-12
estimate: M
spawns: ATL-071
---

> **2026-06-08 close note** — Phase 1a (enable RLS + permissive policies + helper + Fastify decorator) shipped on `feat/mcp-implementation` (commits c5482a4 + 9ddba1a). Phase 1b (RESTRICTIVE policy + cross-cutting route/worker adoption of `withOrgContext`) splits off as [[ATL-071-story-rls-phase-1b-restrictive]] — that work spans ~50+ files and deserves its own focus. Phase 1a alone closes ATL-022's pre-flight intent: the schema safety net is in place; the helper is published; the Fastify decorator is wired and tested for cross-request-leak resistance.

# ATL-022 — Postgres Row-Level Security Rollout (MCP-relevant tables Phase 1)

## Why

[[feedback_multi_tenancy_invariants]] says: "One forgotten `orgId:` filter = cross-tenant data leak." Today the rule is enforced by app-layer discipline alone — no DB-level safety net. The MCP server is the forcing function: hostile-prompt input + AI-driven query generation makes "we'll remember the filter" untenable. RLS gives defense-in-depth so a forgotten filter is a 0-row result, not a security incident.

Phase 1 scope: the multi-tenant tables MCP reads. Phase 2 (separate story, post-pilot) rolls out to remaining tables.

Source: [[feedback_multi_tenancy_invariants]] (architectural improvement worth doing in 2026 — not optional past 50 customers), [[project_mcp_server_system_design]] §Per-customer privacy.

## Definition of Done

### Phase 1 table scope (MCP-reads + new MCP tables)

- [x] `DocSource` — RLS enabled (Phase 1a: `USING (true)`; Phase 1b → [[ATL-071-story-rls-phase-1b-restrictive|ATL-071]] tightens to `USING (org_id = current_setting('app.org_id', true)::uuid)`)
- [x] `DocCodeMatch` — Phase 1a permissive (→ ATL-071 restrictive)
- [x] `DocFreshnessState` — Phase 1a permissive (→ ATL-071 restrictive)
- [x] `DocFreshnessStateTransition` — Phase 1a permissive (→ ATL-071 restrictive)
- [x] `Repository` — Phase 1a permissive (→ ATL-071 restrictive)
- [x] `ConfluenceSpace` — Phase 1a permissive (→ ATL-071 restrictive)
- [x] `ServiceNode` — Phase 1a permissive (→ ATL-071 restrictive)
- [x] `Spec` — Phase 1a permissive (→ ATL-071 restrictive)
- [x] `DocUpdateProposal` — Phase 1a permissive (→ ATL-071 restrictive)
- [ ] `PersonalAccessToken` — created with RLS by [[ATL-018-story-mcp-pat-auth]]
- [ ] `McpUsageEvent` — created with RLS by [[ATL-019-story-mcp-core-tools]]
- [x] `Organization` and `OrganizationMember` — Phase 1a permissive (→ ATL-071 membership-based: `USING (id IN (SELECT org_id FROM organization_members WHERE user_id = current_setting('app.user_id', true)::uuid))`)

### Application changes

- [x] `withOrgContext(prisma, orgId, fn)` helper exported from `@antatlas/shared/db` — Phase 1a ships the primitive
- [x] `rlsContextPlugin` Fastify plugin decorates every request with `request.txWithOrg(fn)` — opt-in per route; throws when called without `orgContext` preHandler
- [ ] Every API route handler migrated to use `request.txWithOrg(...)` instead of bare `prisma.*` calls — → [[ATL-071-story-rls-phase-1b-restrictive|ATL-071]] (~50 files)
- [ ] Every worker job wrapped in `withOrgContext(prisma, job.data.orgId, ...)` — → [[ATL-071-story-rls-phase-1b-restrictive|ATL-071]] (16 handlers)
- [ ] MCP server sets `app.org_id` via `withOrgContext` in `patAuth` middleware (per [[ATL-018-story-mcp-pat-auth]])
- [ ] Default-deny mode: policy switched to RESTRICTIVE so unset GUC returns 0 rows — → [[ATL-071-story-rls-phase-1b-restrictive|ATL-071]]

### Special cases (system-table allowlist)

- [ ] System tables that are intentionally cross-org (`MigrationLog`, future analytics aggregates) explicitly skip RLS — comment in schema documenting why
- [ ] Operator/admin queries that must span orgs (e.g., billing rollups) use a dedicated `system_query` Prisma instance that runs as a PG role with `BYPASSRLS` — never the default app role

### Migration discipline

- [x] Migration follows expand pattern per [[feedback_schema_migration_discipline]]:
  - [x] Phase 1a: enable RLS + permissive policy (`USING (true)`) — shipped at `20260608220000_enable_rls_phase_1a` (commit c5482a4)
  - [ ] Phase 1b: switch policy to restrictive — → [[ATL-071-story-rls-phase-1b-restrictive|ATL-071]] after route + worker adoption
- [ ] Migration is reversible: `ALTER TABLE ... DISABLE ROW LEVEL SECURITY` is one statement per table — rollback runbook in PR (Phase 1a is zero-risk; rollback runbook deferred to Phase 1b PR where the risk lives)

### Verification

- [x] Phase 1a integration test (`rlsPhase1a.integration.test.ts`): verifies `relrowsecurity = true` on every in-scope table; verifies `pg_policies` has a row per table; verifies `set_config('app.org_id', orgId, true)` works inside the helper's tx; verifies SET LOCAL does NOT leak outside the tx; verifies PERMISSIVE policy lets every row through with AND without the helper (Phase 1a guarantee). Self-skips when migration is unapplied.
- [x] Phase 1a unit test (`withOrgContext.test.ts`): 5 tests against mocked prisma — opens tx exactly once + runs set_config once + parametrized orgId (no SQL injection) + propagates return + propagates throw + ordering (set_config BEFORE callback).
- [x] Phase 1a plugin test (`rlsContext.test.ts`): 4 hermetic tests — decorator surface · delegates with right orgId · throws when orgContext absent · concurrent-injects prove no cross-request leak.
- [ ] Two-org integration tests per Phase-1 table (RESTRICTIVE behavior) — → [[ATL-071-story-rls-phase-1b-restrictive|ATL-071]]
- [ ] **Negative test**: forget `orgId:` filter → returns 0 rows — → [[ATL-071-story-rls-phase-1b-restrictive|ATL-071]] (requires RESTRICTIVE)
- [ ] Performance check: RLS adds <5% latency on 95p representative query — → [[ATL-071-story-rls-phase-1b-restrictive|ATL-071]]
- [ ] Audit logs: enable PG `log_statement = 'ddl'` during rollout — → [[ATL-071-story-rls-phase-1b-restrictive|ATL-071]]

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
- [[ATL-071-story-rls-phase-1b-restrictive]] (Phase 1b spawn: RESTRICTIVE + cross-cutting adoption + enforcement tests)
- Epic: [[ATL-001-epic-pre-flight]]
