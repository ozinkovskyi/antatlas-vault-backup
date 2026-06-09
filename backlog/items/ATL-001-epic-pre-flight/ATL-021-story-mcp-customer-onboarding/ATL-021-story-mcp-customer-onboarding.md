---
id: ATL-021
type: story
status: done
priority: p1
area: product
parent: ATL-001
created: 2026-06-07
updated: 2026-06-09
completed: 2026-06-09
target: 2026-06-21
estimate: M
---

> **2026-06-09 Session 7 close note — UI HALF SHIPPED; story closes end-to-end.** antatlas-app branch `feat/mcp-implementation` ships 5 commits (`295b3e1` + `5a049d1` + `7778d1c` + `701ef8d` + `827e617`) plus 1 antatlas-api hop (`0f426b6` exposing `rotatedAt` + `rotatedFromTokenId` on GET).
>
> UI deliverables: TokensPanel in `/settings` (Owner-gated, list + inline create form + status badges Active / Rotated, expires in Xd / Expired + Revoke + Rotate inline confirm-state actions, rotated rows hide both buttons since reaper auto-revokes) · TokenCreatedDialog (Radix Dialog show-once token + mcpUrl + plaintext shell snippet + grace-window callout in rotate mode) · McpUsagePanel ("MCP usage this month" widget — queryCount + savedUsd estimate + by-tool bar chart) · `useCopyToClipboard` hook · shared `lib/timeFormat.ts` extracted from UsagePanel.
>
> Deferred to Session 8 alongside ATL-066:
> - 4-tab snippets carousel (Claude Code / Cursor / Windsurf / Continue) — MVP ships ONE plaintext shell snippet
> - Docs page `/docs/mcp`
> - Landing-page section in `antatlas-navigator`
> - Dashboard home widget placement (McpUsagePanel ships as settings-page card; home layout is a separate decision)
>
> Tests: 46 new (11 timeFormat + 4 usePats + 2 useMcpUsage + 8 TokenCreatedDialog + 17 TokensPanel + 6 McpUsagePanel) + 1 api regression pin. app 985/987 (baseline 939 + 46; 2 pre-existing AppSidebar failures unchanged); api 692/692. Also added TokensPanel + McpUsagePanel stubs in 5 SettingsPage tests following the existing panel-stub convention.

> **2026-06-09 Session 6 close note — API HALF SHIPPED, UI HALF DEFERRED TO SESSION 7.** Shipped on `feat/mcp-implementation` in 2 commits:
> - `0fc67fc` — Owner-role gate on POST/GET/DELETE `/api/v1/tokens` (security gap closure; mirrors `settings.ts:183` pattern). Non-Owner Members get 403 INSUFFICIENT_ROLE. +3 tests pin the gate for each verb.
> - `ca04258` — `GET /api/v1/usage/mcp` MCP usage stats endpoint. Aggregates `mcp_usage_events` via Prisma groupBy by toolName for the current UTC calendar month. Returns `{ periodStart, queryCount, totalInputTokens, totalOutputTokens, byTool: [...], savedTokensEstimate, savedUsdMicrosEstimate }`. AVG_FULL_DOC_TOKENS = 5000 (conservative); Sonnet rate $3/1M. NOT Owner-gated — mirrors `routes/usage.ts` so all members see usage. +5 hermetic tests.
>
> Deferred to Session 7:
> - Dashboard `/settings/tokens` page (list/create/revoke UI + one-time secret modal)
> - 4-tab config snippets (Claude Code · Cursor · Windsurf · Continue) on the post-create modal
> - Docs page `/docs/mcp`
> - Landing-page section (`antatlas-navigator`)
> - Dashboard MCP usage widget rendering against the new endpoint
> - Rotate button + status badges (paired with ATL-070's UI half)

# ATL-021 — MCP Customer Onboarding (dashboard PAT UI + config snippets + docs page)

## Why

A working MCP server with no UX = nobody uses it. Customer's developer needs: (1) generate a PAT in the dashboard, (2) copy a paste-ready config snippet for their AI tool (Claude Code / Cursor / Windsurf), (3) read 1-page docs explaining what it does and what tools exist. Without this, the wedge fails not for technical reasons but for friction reasons.

Source: [[project_mcp_server_system_design]], [[project_mcp_connections_diagram]] §AI tool config.

## Definition of Done

- [ ] Dashboard route `/settings/tokens` — list, create, revoke PATs (owner-only via `requireRole("Owner")`)
- [ ] PAT creation shows secret ONCE in a copy-to-clipboard UI; explicit warning "you won't see this again"
- [ ] After PAT creation, show ready-to-paste config snippets for: Claude Code (`~/.claude/config.json`), Cursor (`.cursor/mcp.json`), Windsurf, Continue (one tab each)
- [ ] Docs page `/docs/mcp` (or in `docs/`): what is MCP, what tools exist + descriptions, example AI prompts that benefit, troubleshooting (token revoked, rate limit, server down)
- [ ] Landing page section: "Plug AntAtlas into your AI coding tools — fewer tokens, fresher answers" with 2-3 bullets and a "see docs" link (per [[ref_sales_partner_kit]] positioning — this IS a partner-kit talking point)
- [ ] Dashboard widget on home: "MCP usage this month: X queries, ~$Y in tokens saved" (rough estimate based on result counts — refine in Phase 2)

## Notes

- The "tokens saved" estimate matters more than its precision — customers want a number that justifies the spend. Compute: (avg full-doc-tokens - avg snippet-tokens) × queries × $0.000003/token (Sonnet input rate).
- Snippet quality on the dashboard widget is more important than feature completeness — better to ship 2 great snippets than 5 mediocre.

## Linked

- ADR-005 (`antatlas-api/tasks/adr-005-mcp-package-location.md`) — package location decision (subdomain identity + PAT UX exist because MCP is a separate process with its own auth model)
- [[project_mcp_server_system_design]]
- [[project_mcp_connections_diagram]]
- [[project_pilot_pricing_2026_05]], [[project_pricing_investigation_2026_06]] (MCP is the $390→$990 unlock)
- [[ref_sales_partner_kit]] (positioning lever for partner pitch)
- Epic: [[ATL-001-epic-pre-flight]]
