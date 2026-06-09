---
id: ATL-067
type: story
status: todo
priority: p1
area: gtm
parent: ATL-001
created: 2026-06-08
updated: 2026-06-09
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

- [ ] **(User-action, calendar-bound)** Dogfood `antatlas-api` for 7 days. Control = no MCP, full Confluence-page-dump. Treatment = MCP + ATL-066 rules. Setup guide: `docs/mcp/dogfood-setup.md`. Observation log template: `docs/mcp/dogfood-observation-log.md`.
- [ ] **(User-action, calendar-bound)** Repeat on `cc_app` + `todo-api` for variety.
- [x] **Instrumentation on the treatment side**: `mcp_usage_events` table (from [[ATL-019-story-mcp-core-tools]]) records every MCP call with inputTokens + outputTokens + cached flag. `pnpm --filter @antatlas/api savings-report` CLI (Session 10 commit `943a6eb`) aggregates per-day with the shared savings formula.

### Outputs

- [ ] **The chart** — one image: tokens-per-AI-session before vs after. Generate via `pnpm savings-report --format csv` + spreadsheet plot after the dogfood run; save to `docs/mcp/methodology/charts/`. **Awaiting dogfood data.**
- [ ] **The line** — one sentence with $value. Template lives at `docs/mcp/methodology/token-savings-2026-06.md` §4.5 (placeholder). **Awaiting dogfood data.**
- [x] **Methodology write-up** — `docs/mcp/methodology/token-savings-2026-06.md` (Session 10 commit `df2fb6f`). Reproducibility section has the exact commands. Results section has placeholder rows the user fills in after the dogfood.
- [x] **Dashboard widget shows ~$ saved** — already shipped in Session 7 (`827e617` antatlas-app `McpUsagePanel.tsx` `data-testid="mcp-usage-saved"`). Reads from `/api/v1/usage/mcp` which now uses the shared `computeSavedTokens` + `computeSavedUsdMicros` (Session 10 refactor).

### Honest reporting

- [x] The methodology doc §5 explicitly documents the <20% / >50% reporting triggers from this DoD so the post-dogfood handoff doesn't lose the rule.
- [ ] **(User-action, post-dogfood)** Apply the triggers when the numbers come in.

## Close note (2026-06-09 — partial, awaiting dogfood)

**Harness + methodology + script shipped in Session 10.** Story stays `status: todo` until the 7-day dogfood window completes and the headline number + chart land.

| Commit | What |
|---|---|
| `943a6eb` (api) | `packages/shared/src/mcp/savingsConstants.ts` — DRY constants (`AVG_FULL_DOC_TOKENS=5000`, `SONNET_INPUT_MICROS_PER_TOKEN=3`) + `computeSavedTokens` + `computeSavedUsdMicros`. `usageMcp.ts` refactored to import (5/5 regression tests still pass). New `packages/api/src/scripts/mcpSavingsReport.ts` CLI: `pnpm --filter @antatlas/api savings-report -- --org-slug <slug> --since YYYY-MM-DD --format markdown\|csv`. 9 new unit tests on aggregation + formula + format. |
| `df2fb6f` (api) | `docs/mcp/methodology/token-savings-2026-06.md` reproducibility write-up with §4 Results placeholder rows waiting for the dogfood run. |

**Already shipped in earlier sessions:**
- Dashboard widget `~$ saved` — Session 7 (`827e617`).
- Treatment-side instrumentation `mcp_usage_events` — Session 4 (ATL-019).
- 4 client setup guides under `docs/mcp/clients/` — Session 8 (ATL-066).

**Outstanding (user-action, calendar-bound — 7 days):**
- Wire your own Claude Code per `docs/mcp/dogfood-setup.md` (paired with ATL-043).
- Run normal dev work for 7 days. Fill `docs/mcp/dogfood-observation-log.md` daily.
- After day 7: run `pnpm savings-report` for each org slug. Paste output into methodology doc §4. Write the headline sentence in §4.5. Generate the chart from the CSV output and save to `docs/mcp/methodology/charts/`. Repeat on cc_app + todo-api if antatlas-api results > 50%.
- Apply the <20% / >50% honest-reporting triggers documented in methodology §5.

**Re-open after dogfood**: flip status → `done`, append DONE.md entry, file follow-up landing-page integration story.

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
