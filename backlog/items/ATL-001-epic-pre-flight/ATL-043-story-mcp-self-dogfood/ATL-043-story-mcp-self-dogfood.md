---
id: ATL-043
type: story
status: todo
priority: p3
area: product
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
estimate: S
---

# ATL-043 — AntAtlas self-MCP integration (dogfood)

## Why

Once `packages/mcp` ships (via [[ATL-017-story-mcp-package-scaffold]] / [[ATL-018-story-mcp-pat-auth]] / [[ATL-019-story-mcp-core-tools]]), wire YOUR Claude Code to YOUR AntAtlas MCP. Highest-leverage product-bug detection — one week of dogfood will surface bugs that three months of pilot interviews wouldn't.

## Definition of Done

- [ ] `~/.claude/mcp_settings.json` (or equivalent) registers `https://<your-slug>.mcp.antatlas.dev` with your PAT
- [ ] Claude can call `search_docs` against your own docs in a fresh session
- [ ] One-week dogfood log captured (bugs found, latency observations, "I wished it did X" notes) → fed back into MCP backlog

## Depends on

- [[ATL-017-story-mcp-package-scaffold]]
- [[ATL-018-story-mcp-pat-auth]]
- [[ATL-019-story-mcp-core-tools]]

## Notes

Migrated from `claude-automation-setup.md#B-10` ("other auto-work" Tier 1).

## Linked

- ADR-005 (`antatlas-api/tasks/adr-005-mcp-package-location.md`) — package location decision (dogfood targets the hosted MCP at `<orgSlug>.mcp.antatlas.dev`, not a separate self-hosted repo)
- [[project_mcp_server_system_design]]
