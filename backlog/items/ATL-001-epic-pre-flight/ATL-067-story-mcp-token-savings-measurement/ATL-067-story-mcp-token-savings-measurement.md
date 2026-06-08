---
id: ATL-067
type: story
status: todo
priority: p1
area: gtm
parent: ATL-001
created: 2026-06-08
updated: 2026-06-08
target: 2026-06-21
estimate: S
---

# ATL-067 — Empirical MCP token-savings measurement on real codebase (pilot pitch anchor)

## Why

`project_mcp_server_system_design.md:256` claims "per-call infrastructure cost <$0.0001 at any scale, Anthropic-tokens-saved >$0.01 per call." **Unmeasured.** A CTO evaluating AntAtlas as a pilot vendor will not accept vendor token-savings claims without empirical data on a recognizable codebase.

`project_pricing_investigation_2026_06.md §6` ties the $390 → $990 Team pricing trajectory to MCP's value. That trajectory depends on customers being able to JUSTIFY the spend internally. "We saved $X in Anthropic costs this month" is the internal justification. Without measurement, the pricing trajectory has no anchor.

Source: Principal review on MCP architecture, 2026-06-08 (Staff Engineer + Design Partner both flagged token-savings as the missing empirical proof).

## Definition of Done

### Measurement setup

- [ ] Dogfood `antatlas-api` (200+ files, ~50 docs in Confluence-equivalent) for 7 days using:
  - **Control:** Claude Code WITHOUT antatlas-mcp registered; full Confluence-page-dump on doc references
  - **Treatment:** Claude Code WITH antatlas-mcp registered + the [[ATL-066-story-mcp-customer-rule-artifacts|ATL-066 rule artifacts]] in place
- [ ] Repeat on `cc_app` (smaller, React app) and `todo-api` (tiny, single-file Express) for variety
- [ ] Instrument both runs to log: input tokens per session, doc-page tokens specifically, total session count

### Outputs

- [ ] **The chart** — one image: tokens-per-AI-session before vs after, with % reduction labeled. Goes on the landing page + sales deck + onboarding docs.
- [ ] **The line** — one sentence with dollar value: "On `antatlas-api`, MCP cut Anthropic input costs by X% (avg $Y/dev/day saved)." Memorizable; usable in cold pitch.
- [ ] Methodology write-up: `docs/mcp/methodology/token-savings-2026-06.md`. Reproducible. Includes raw session logs (redacted).
- [ ] Add to dashboard widget from [[ATL-021-story-mcp-customer-onboarding]]: "Your MCP usage this month: X queries, ~$Y saved (based on antatlas methodology)"

### Honest reporting

- [ ] If the savings are <20%, REPORT THAT. Don't hide bad results — the architecture is correct; if savings are modest at MVP snippet quality, that's pgvector + reranker territory (Phase 2). Use the data to inform Phase 2 priority.
- [ ] If the savings are >50%, validate against a SECOND codebase before publishing — token measurements can be artifacts of one codebase's doc shape.

## Notes

- 7 days because shorter runs miss the natural prompt diversity of a real dev week. Day 1-2 are setup noise.
- Don't optimize for the demo. Run the dev work you would have run anyway; measure passively.
- Use `mcp.usage.events` table ([[ATL-019-story-mcp-core-tools]]) as the data source on the treatment side — already instrumented for `tokensReturned`.

## Linked

- [[project_mcp_server_system_design]] §Capacity planning (the claim this story validates)
- [[project_pricing_investigation_2026_06]] §6 (the pricing trajectory this story unlocks)
- [[ATL-066-story-mcp-customer-rule-artifacts]] (paired — both are required for the pilot pitch)
- [[ATL-043-story-mcp-self-dogfood]] (the dogfood harness)
- [[ref_sales_partner_kit]] (where the chart + line land)
- Epic: [[ATL-001-epic-pre-flight]]
