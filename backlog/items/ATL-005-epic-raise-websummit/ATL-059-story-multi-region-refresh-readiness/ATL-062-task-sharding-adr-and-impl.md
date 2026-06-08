---
id: ATL-062
type: task
status: todo
priority: p3
area: eng
parent: ATL-059
created: 2026-06-08
updated: 2026-06-08
target: 2026-11-30
estimate: S
---

# ATL-062 — ADR-003 sharding strategy + onboarding-flow region assignment

## Why

ATL-060 added `Organization.regionId`. ATL-061 made the reaper respect it. Open question: **when and how is an org's `regionId` actually set?** Without a decision, the default `"us-east"` is the only value forever, and the multi-region infrastructure is dead code.

Three viable strategies (each has trade-offs):
- **Static at signup** — Clerk webhook handler sets `regionId` based on signup IP geolocation. Simple. Wrong for traveling users / VPNs / enterprise IT in different city than dev team.
- **Latency-based at runtime** — measure RTT to each region from user's browser, route accordingly. Best UX. High implementation cost. Wrong for data-residency contracts.
- **Explicit contract clause** — enterprise contract specifies region; default `"us-east"` for self-serve. Aligns with how Vanta / Slack / Linear assign regions for enterprise. Simple. Right for the GTM motion.

ADR-003 records the choice + the reasoning + how to add a new region operationally.

## Definition of Done

### ADR-003 document

- [ ] Create `packages/api/docs/adr/ADR-003-region-sharding.md` (or matching path used by ADR-001/002)
- [ ] **Status:** Proposed → Accepted once Vlad signs off
- [ ] **Context** section: cite [[ATL-059-story-multi-region-refresh-readiness]] background + [[project_mcp_server_system_design]] alignment opportunity (MCP also has per-customer subdomain — could share the region-routing infra)
- [ ] **Decision** section names the chosen strategy as a literal sentence. **Recommended choice (defend or reject in the ADR): "Explicit contract clause for enterprise; `us-east` default for self-serve and design partners. No latency-based routing in the first multi-region deployment."**
- [ ] **Consequences** section enumerates:
  - Self-serve signup unchanged — Clerk webhook just inserts the org with default `regionId="us-east"`
  - Enterprise onboarding (Stripe checkout for $4500+ tier OR sales-led contract) — admin sets `regionId` at org-creation time or via an admin endpoint
  - Operations: adding a new region = (1) deploy a new worker pool with `WORKER_REGION=<new>`, (2) deploy a new Postgres replica (or single DB with row filters — see open question), (3) deploy a new Redis instance for that region's BullMQ queues, (4) DNS routing for users (e.g., `app-eu.antatlas.dev` → eu-region's API), (5) update this ADR's "currently deployed regions" list
  - Data residency: a region is a hard boundary. An org in `eu-west` NEVER has its data leave the EU's Postgres/Redis/object store. This is a customer-facing promise; enforce via code review checklist + integration tests.
- [ ] **Alternatives considered**:
  - **(A) Latency-based routing** — rejected for V1: implementation cost > benefit while we have 1 region. Re-evaluate when 3+ regions deployed.
  - **(B) User-selectable at signup** — rejected: confusing for design-partner UX, undermines the "right thing by default" stance.
  - **(C) Geo-IP at signup** — rejected: wrong for distributed teams (Vlad's account on a NYC VPN ≠ his team).
- [ ] **Open questions** parked at end:
  - Single-DB row-filtered vs. per-region Postgres replicas? Lean toward per-region for data residency, but operational complexity is real.
  - Cross-region org migration: what's the path for an org that wants to move? Needs separate story when first request lands.
- [ ] Add ADR to [[MEMORY]] under Architecture

### Onboarding code change

- [ ] Find the Clerk webhook handler for `organization.created` event — likely in `packages/api/src/routes/clerk-webhook.ts` or similar. Verify it inserts new orgs with `regionId: "us-east"` (default — should be automatic via Prisma `@default`, but assert with a test).
- [ ] Add an admin-only endpoint `PATCH /api/v1/admin/orgs/:orgId/region` for setting `regionId` post-creation (used by enterprise onboarding). Requires admin role; emits audit event.
- [ ] Add this endpoint to [[ref_backend]] memory (under API endpoints) — keep that index current.

### Operations runbook

- [ ] Create `docs/runbook/add-new-region.md` with the 5-step deployment checklist from the ADR's Consequences section — copy/pasteable for the first eu-west deploy
- [ ] Include rollback plan: how to drain an empty region without losing data

### Tests

- [ ] Test that Clerk webhook handler creates new org with default `regionId="us-east"`
- [ ] Test that admin endpoint updates `regionId` + emits audit event
- [ ] Test that admin endpoint rejects non-admin callers (403)

### Quality gates

- [ ] ADR-003 status: `accepted` (frontmatter)
- [ ] Runbook reviewed by Vlad
- [ ] All tests green
- [ ] No code changes outside the admin endpoint + Clerk webhook handler — this task is documentation-heavy by design

## Notes

- **~1 day work, documentation-heavy.** The expensive piece (actually deploying region-2) is excluded — that's a separate story when a customer asks. This task is the prep work so the deployment is mechanical when the time comes.
- **Cross-link with MCP.** [[project_mcp_server_system_design]] already has per-customer subdomain machinery (`<orgSlug>.mcp.antatlas.dev`). When region-2 deploys, the MCP subdomain routing + the main app region routing can probably share infrastructure. Note this in the ADR's "alignment with other systems" section.

## Linked

- Parent story: [[ATL-059-story-multi-region-refresh-readiness]]
- Predecessor: [[ATL-061-task-region-aware-reaper]] (technically can land in parallel — but the reaper PR is the cleaner test surface for the design)
- Related: [[project_mcp_server_system_design]] (alignment opportunity for region routing)
- Rules: [[feedback_security_boundaries]] · [[feedback_multi_tenancy_invariants]]
