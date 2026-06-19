---
id: ATL-075
type: story
status: todo
priority: p0
area: eng/product
parent: ATL-003
created: 2026-06-19
updated: 2026-06-19
target: 2026-07-12
---

# ATL-075 — Customer AI-spend baseline capture flow

## Why

New pilot success metric per [[ATL-073-story-wedge-reframing-ai-bill]] is "before/after AI-spend log shows measurable reduction on covered services by Day 28." This is the renewal-memo-shaped artifact that replaces "≥5 stale pages found." **Without baseline capture in Week 1 of every pilot, the success metric cannot be evaluated and the wedge collapses on first renewal conversation.**

Must ship by Jul 12 so Pilot Run cohort 1 (starts Jul 13) hits Day 7 baseline milestone for every pilot.

## Approach — Option A + Option C combined (per pilot architecture review 2026-06-19)

**Option A — manual export ingestion (default, всегда works):**
- Customer exports Cursor / Copilot / Claude Code billing dashboards weekly
- AntAtlas dashboard accepts CSV / JSON / screenshot OCR for ingestion
- Per-service spend attribution via regex match on engineer's AI tool query history (services in covered list)

**Option C — MCP telemetry headers (bonus, partial coverage):**
- AntAtlas MCP server already instruments per-call latency + served-from-cache + doc freshness state (ATL-067)
- Extend to capture: which AI agent made the call, query cost estimate (token count × model rate), which service the call grounded against
- This measures AntAtlas-routed queries only; combined с Option A to triangulate

**Option B — LLM gateway integration (Helicone/Portkey/LiteLLM) — DEFER:**
- Builds AntAtlas-as-gateway-integration, distracts from schema authority moat
- Only if cohort 1 customer already uses gateway AND requests this integration
- Out of scope for ATL-075; revisit Q1 2027 если pilot data говорит

## Definition of Done

- [ ] Dashboard UI — "Connect AI-spend telemetry" flow в onboarding (Day 1-2 of pilot). Customer chooses Option A (manual upload weekly) or Option C (MCP telemetry — auto)
- [ ] Option A ingestion — CSV/JSON upload endpoint + parser for Cursor billing export format + Copilot billing export format + Claude Code billing export format
- [ ] Option C telemetry extension — MCP call wrapper captures `{agent_id, estimated_token_cost, service_grounded_against, query_id}` per call; persisted в `MCPCallTelemetry` table
- [ ] Service-spend attribution — given a list of AntAtlas-covered services + customer's per-engineer AI query history, attribute % of total spend to each service (regex/keyword match initially; refine post-pilot)
- [ ] Baseline freeze — at end of Day 7, mark current 7-day window as "baseline" — all future comparisons reference this; UI label "Baseline week: Jul 13-19" с numbers
- [ ] Documentation for customer engineer-onboarder — "Here's what we need from you Day 1-7 (3 options, 15 min each)"
- [ ] Two-org integration test: baseline-A для org A, baseline-B для org B, no leak

## Out of scope (defer)

- LLM gateway native integration (Option B)
- Real-time per-query cost tracking (weekly aggregation sufficient for pilot)
- Multi-IDE beyond Cursor + Claude Code + Copilot (cohort 1 covers >85% of customers per ICP)
- Engineer-by-engineer leaderboard UI (nice-to-have, defer)

## Linked

- [[ATL-073-story-wedge-reframing-ai-bill]] — pilot success metric depends on this
- [[ATL-076-story-before-after-ai-spend-dashboard]] — consumer of baseline data
- [[ATL-077-story-drift-caught-correlation]] — joins with MCP telemetry from this story
- [[ATL-067-story-mcp-token-savings-measurement]] — already-shipped MCP instrumentation that this extends
- [[project_roadmap_v2_websummit_sf_2026_06]] — Phase 2 Pilot Run dependency
- [[ATL-066-story-mcp-customer-rule-artifacts]] — customer rule paste artifacts already shipped
