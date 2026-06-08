---
id: ATL-059
type: story
status: todo
priority: p3
area: eng
parent: ATL-005
created: 2026-06-08
updated: 2026-06-08
target: 2026-11-30
estimate: M
---

# ATL-059 — Multi-region refresh chain readiness

## Why

**Identified during ATL-053 Principal review (2026-06-08).** Today's `runReaperLoop` and `RefreshLifecycle.reconcile()` assume all workers serving a given org live in the same region. The instant AntAtlas adds a second region (likely Y3 — EU customers asking for data-residency or latency), a zombie in region-A for an org-routed-to-region-B will be **repeatedly swept by region-A's reaper** because region-A's BullMQ instance can't see region-B's queue activity. The org's `sync_jobs` row will get false `"failed"` writes in a loop — every 60s a different reaper marks it dead, until both regions disagree about who owns it.

**Why p3 (eventually).** Not blocking pre-WebSummit. Today there is exactly one region (us-east). The bug cannot fire until a second region is deployed. But by the time enterprise contracts (Y3 raise) ask for EU residency, deploying region-2 without this story shipped = predictable 24h outage for cross-region orgs while we patch under fire. Pre-empt now by recording the design + landing the cheap "regionId on Organization" piece; expensive sharding work can wait for the customer ask.

**What scope is.** Not "implement multi-region today". Three concrete deliverables:
1. Add `Organization.regionId` so every org has an explicit owner-region.
2. Reaper + lifecycle become region-aware — only sweep rows whose `regionId` matches the worker's `WORKER_REGION` env.
3. ADR-003 documents the sharding strategy (static at signup vs. explicit contract clause) so a future contributor doesn't reinvent.

**What's NOT in scope.** Latency-based routing, per-region failover, geo-replicated Postgres, data residency compliance (GDPR Article 44+) — separate engineering bets, each story-sized, none are urgent until first EU enterprise deal.

## Definition of Done

- [ ] `Organization.regionId String @default("us-east")` exists; all rows backfilled ([[ATL-060-task-org-region-routing]])
- [ ] `RefreshLifecycle.start()` validates `org.regionId === currentRegion` — refuses claim across regions ([[ATL-060-task-org-region-routing]])
- [ ] `runReaperLoop` accepts `region` parameter; sweeps only rows where `org.regionId === region` ([[ATL-061-task-region-aware-reaper]])
- [ ] Cross-region zombie detection: row active >24h with no BullMQ activity in ANY region → alert path (logs `cross_region_zombie_detected` with `orgId`/`regionId`) ([[ATL-061-task-region-aware-reaper]])
- [ ] ADR-003 documents the chosen sharding strategy + how to add a new region ([[ATL-062-task-sharding-adr-and-impl]])
- [ ] All tests pass; single-region deployment (current prod state) is unchanged in behavior
- [ ] 2-region integration test in CI (mock): zombie in region-A's data, region-B's reaper running → region-B does NOT sweep region-A's row

## Notes

- **Sequence.** ATL-060 (column + claim guard) is cheap + lands first. ATL-061 (reaper changes) is medium + waits for ATL-060. ATL-062 (ADR + onboarding doc) finalizes the design — can land in parallel with ATL-061.
- **Hard prerequisite.** This story REQUIRES [[ATL-053-story-refresh-lifecycle-aggregate]] to be shipped first. Without `RefreshLifecycle`, region-awareness has to be wired into 5 separate writers — non-starter.
- **Cost guard.** Before starting any task here, confirm with Vlad that the EU/data-residency conversation is real (≥1 enterprise prospect explicitly asking). If not, defer the whole story to post-WebSummit.
- Don't ship `regionId` as `String` long-term. Add it as a string for the immediate fix, file a follow-up to migrate to a small enum once we have 2+ regions actually deployed.

## Linked

- Parent epic: [[ATL-005-epic-raise-websummit]]
- Hard predecessor: [[ATL-053-story-refresh-lifecycle-aggregate]] (must ship first)
- Rules: [[feedback_multi_tenancy_invariants]] · [[feedback_security_boundaries]] (data residency is a security boundary at enterprise scale)
- Related design: [[project_mcp_server_system_design]] (also has per-region/per-org isolation primitives — alignment opportunity)
