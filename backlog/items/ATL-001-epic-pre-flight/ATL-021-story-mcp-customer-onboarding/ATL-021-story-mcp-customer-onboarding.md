---
id: ATL-021
type: story
status: todo
priority: p1
area: product
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
target: 2026-06-21
estimate: M
---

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
