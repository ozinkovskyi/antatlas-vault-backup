---
id: ATL-076
type: story
status: todo
priority: p0
area: eng/product
parent: ATL-003
created: 2026-06-19
updated: 2026-06-19
target: 2026-07-12
---

# ATL-076 — Before/after AI-spend dashboard (the renewal-memo artifact)

## Why

This dashboard IS the pilot success artifact. Without it, "AI-bill economics" pitch reads as founder claim, not evidence. With it, VPE can show CFO a screenshot during Q3 budget review and protect the AntAtlas line item. This is **the** screenshot that ships в WebSummit deck and in YC F26 application.

Must ship by Jul 12 so Pilot Run cohort 1 has functional dashboard by Day 14 (first weekly delta) and full report at Day 28 (pilot wrap).

## Dashboard sections (top to bottom)

### Section 1: Coverage scope (always visible)
- List of 5-10 services AntAtlas covers for this customer
- Per-service: # docs tracked · last freshness scan · % covered
- Why visible: customer sees scope without scrolling, knows what claims about

### Section 2: AI-spend trend (the headline chart)
- X axis: weeks (Baseline → W2 → W3 → W4)
- Y axis: dollars (USD) of AI tooling spend на covered services only
- Line chart: actual spend
- Dotted line: baseline week extrapolated forward (what spend WOULD have been)
- Highlight: % reduction vs baseline at end of each week
- Subtitle: "Reduction on services AntAtlas covers — does NOT include uncovered services"

### Section 3: Per-service breakdown
- Table: service name | baseline weekly spend | current weekly spend | % reduction | trend sparkline
- Sortable by reduction %
- Customer sees which services AntAtlas helped most → expansion opportunity for next phase

### Section 4: Drift caught events (the qualitative moat)
- Timeline: every "drift detected" event from `Drift` table
- Per event: service name · doc title · commit that caused drift · timestamp
- Highlight (if implementable per ATL-077): "AI agent X was about to ground on this stale doc — caught before hit"
- This is what customer screenshots and forwards to CTO

### Section 5: Methodology footer (defends the numbers)
- "Baseline period: [Day 1-7]"
- "Measurement period: [Day 8-28]"
- "Source: Option A customer-uploaded billing + Option C MCP telemetry per [[ATL-075]]"
- "Caveats: covered-services-only; does not include trivial queries; query volume varies week-to-week"
- Honesty defends number when investor / VPE / CFO probes

## Definition of Done

- [ ] Dashboard route `/dashboard/pilot/ai-spend` reachable per-org (multi-tenant safe via existing RLS pattern from ATL-022)
- [ ] All 5 sections render with baseline + current data from ATL-075 ingestion
- [ ] Time-range filter (last 7d / 14d / 28d / all pilot)
- [ ] Service-scope filter (multi-select to focus on subset of covered services)
- [ ] PDF export — generates investor-grade screenshot bundle ("Pilot report Week 4") for renewal conversation
- [ ] Empty-state UX when baseline not yet captured — clear CTA "Connect AI-spend telemetry to see numbers" linking back to ATL-075 onboarding
- [ ] Two-org test: org A sees only org A data; no cross-leak
- [ ] Per-row event link in Section 4 — clicking opens the actual drift event detail (existing freshness UI from ATL-024-034)

## Out of scope (defer)

- Real-time live updates (weekly batch refresh sufficient)
- Drill-down to per-engineer per-query view (defer Q1 2027)
- Slack notification integration (nice-to-have, defer)
- Customer-customizable dashboard layout (single fixed layout for cohort 1)

## Linked

- [[ATL-075-story-ai-spend-baseline-capture]] — data source
- [[ATL-077-story-drift-caught-correlation]] — Section 4 content depends on this
- [[ATL-073-story-wedge-reframing-ai-bill]] — wedge framing this dashboard validates
- [[ATL-022-story-postgres-rls-rollout]] — multi-tenant isolation pattern
- [[project_roadmap_v2_websummit_sf_2026_06]] — Phase 2 Pilot Run + Phase 3 Convert + Phase 4 raise dependency
