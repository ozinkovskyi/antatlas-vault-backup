---
id: ATL-077
type: story
status: todo
priority: p1
area: eng/product
parent: ATL-003
created: 2026-06-19
updated: 2026-06-19
target: 2026-07-19
---

# ATL-077 — "Drift caught before agent hit" correlation + event surfacing

## Why

This is the **qualitative moat** that survives the "20-30% reduction is just marketing math" objection. When customer sees: *"On 2026-08-03 at 14:22, engineer X's Cursor query attempted to ground on Confluence page Y. AntAtlas detected drift in that doc 6 hours earlier and served corrected schema — agent grounded on fresh context instead of stale runbook."* — this becomes the **near-miss story** in renewal memos and the **anecdote** in YC F26 application и WebSummit pitch.

Quantitative AI-spend reduction (ATL-076 Section 2) is the headline. This story is the **drama** that closes the deal.

Targets Jul 19 (Week 1 of Pilot Run cohort 1) rather than Jul 12 — first week of pilots can run без this, but value compounds Week 2 onwards when drift events accumulate.

## Mechanics

For every AntAtlas-served MCP call that returned **freshly-updated** content (where drift was detected and proposal merged within last N hours):

1. Persist event: `{org_id, mcp_call_id, doc_id, doc_title, service_grounded, drift_detected_at, drift_fix_merged_at, mcp_served_at, agent_id, engineer_attribution}`
2. Compute correlation strength: how close в timeline was the drift detection vs MCP serving? `mcp_served_at - drift_fix_merged_at < 24h` = "near-miss" (strong correlation); `< 7 days` = "preempted"; `> 7 days` = "drift was old, lower drama"
3. Surface в dashboard Section 4 (ATL-076) с priority sort: most-recent + strongest-correlation first
4. Per-event "View detail" → existing freshness event UI (ATL-024-034 area)

## Definition of Done

- [ ] Schema: `DriftCaughtEvent` table в shared package (Zod schema per [[feedback_type_safety_boundaries]])
- [ ] Correlation job: scheduled (every 1h, BullMQ) — for each MCP call serving updated content, persist DriftCaughtEvent если match conditions hit. Use deterministic job ID per [[feedback_async_job_correctness]] / ATL-015 pattern
- [ ] Event surface API: `/api/v1/pilot/drift-caught` per-org filtered by RLS
- [ ] Dashboard Section 4 (ATL-076) reads from this API
- [ ] Correlation strength algorithm — tunable thresholds per `near-miss` vs `preempted` vs `incidental`
- [ ] Edge case: if MCP call grounded on doc with NO recent drift fix → NOT a drift-caught event, exclude
- [ ] Edge case: if engineer queried multiple services in one Cursor session → attribute to most-recent grounding
- [ ] Two-org test: events for org A not visible to org B

## Out of scope (defer)

- "What WOULD have happened if drift not caught" simulation (would require running same query against stale doc — out of scope for cohort 1)
- Engineer-by-engineer attribution beyond opt-in (privacy — defer post-pilot retro)
- Customer-facing "AI agent confidence delta" metric (research-grade, defer 2027)

## Linked

- [[ATL-076-story-before-after-ai-spend-dashboard]] — Section 4 consumer of this data
- [[ATL-075-story-ai-spend-baseline-capture]] — MCP telemetry data source
- [[ATL-053-story-refresh-lifecycle-aggregate]] — drift detection lifecycle
- [[feedback_async_job_correctness]] — BullMQ correlation job discipline
- [[feedback_type_safety_boundaries]] — Zod schema for new event type
- [[ATL-073-story-wedge-reframing-ai-bill]] — qualitative moat for the wedge
