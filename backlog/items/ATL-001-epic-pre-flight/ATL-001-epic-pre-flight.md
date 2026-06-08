---
id: ATL-001
type: epic
status: in-progress
priority: p1
area: ops
phase: pre-flight
window: 2026-06-01 to 2026-06-21
created: 2026-06-07
updated: 2026-06-07
---

# ATL-001 — Pre-flight Phase

Phase 1 of 5 in [[project_roadmap_to_paid_2026_06|roadmap to paid]]. Goal: be operationally ready to start outreach on Jun 22.

## Exit gate (must all be true before promoting [[ATL-002-epic-first-contact|ATL-002]] to active)

- [ ] Delaware C-corp formed + EIN received + Mercury opened + Stripe live ([[ATL-006-story-phase-c-ein-bank-stripe]])
- [ ] OAuth callbacks wired for GitHub App + Confluence (no more mocks) ([[ATL-007-story-oauth-callbacks]])
- [ ] API observability live — every request logs with orgId + requestId ([[ATL-014-story-api-observability]])
- [ ] Job dedup keys applied on every `.add()` ([[ATL-015-story-job-dedup-keys]])
- [ ] Zod schemas at top-5 process/trust boundaries ([[ATL-016-story-zod-schema-scaffolding]])
- [ ] Postgres RLS rolled out on MCP-relevant tables ([[ATL-022-story-postgres-rls-rollout]]) — defense-in-depth above app-layer orgId filtering
- [ ] MCP server live — per-customer subdomain + scaffold + PAT auth + 3 core tools + cache invalidation + customer onboarding ([[ATL-017-story-mcp-package-scaffold]], [[ATL-018-story-mcp-pat-auth]], [[ATL-019-story-mcp-core-tools]], [[ATL-020-story-mcp-cache-invalidation]], [[ATL-021-story-mcp-customer-onboarding]])
- [ ] Engine redesign closeout — B.1/B.2 + C.1/C.2/C.3 shipped ([[ATL-008-story-engine-redesign-b1-b2]], [[ATL-009-story-engine-redesign-c1-c2-c3]])
- [ ] Prospect list of 30 ICP-fit teams staged ([[ATL-010-story-icp-prospect-list]])
- [ ] Sales partner pipeline activated ([[ATL-011-story-sales-partner-pipeline]])

## Stories under this epic

- [[ATL-006-story-phase-c-ein-bank-stripe]] — Legal Phase C completion
- [[ATL-007-story-oauth-callbacks]]
- [[ATL-014-story-api-observability]] — eng-hardening (Principal-tier rule [[feedback_observability_baseline]])
- [[ATL-015-story-job-dedup-keys]] — eng-hardening ([[feedback_async_job_correctness]])
- [[ATL-016-story-zod-schema-scaffolding]] — eng-hardening ([[feedback_type_safety_boundaries]])
- [[ATL-022-story-postgres-rls-rollout]] — MCP prereq + multi-tenancy defense-in-depth ([[feedback_multi_tenancy_invariants]])
- [[ATL-017-story-mcp-package-scaffold]] — MCP wedge ([[project_mcp_server_system_design]])
- [[ATL-018-story-mcp-pat-auth]] — MCP wedge
- [[ATL-019-story-mcp-core-tools]] — MCP wedge
- [[ATL-020-story-mcp-cache-invalidation]] — MCP wedge
- [[ATL-021-story-mcp-customer-onboarding]] — MCP wedge
- [[ATL-008-story-engine-redesign-b1-b2]]
- [[ATL-009-story-engine-redesign-c1-c2-c3]]
- [[ATL-010-story-icp-prospect-list]]
- [[ATL-011-story-sales-partner-pipeline]]

## Retro (fill at phase exit)

_To be written 2026-06-21 or upon promotion of [[ATL-002-epic-first-contact|ATL-002]]._
