---
id: ATL-043
type: story
status: todo
priority: p3
area: product
parent: ATL-001
created: 2026-06-07
updated: 2026-06-09
estimate: S
---

# ATL-043 — AntAtlas self-MCP integration (dogfood)

## Why

Once `packages/mcp` ships (via [[ATL-017-story-mcp-package-scaffold]] / [[ATL-018-story-mcp-pat-auth]] / [[ATL-019-story-mcp-core-tools]]), wire YOUR Claude Code to YOUR AntAtlas MCP. Highest-leverage product-bug detection — one week of dogfood will surface bugs that three months of pilot interviews wouldn't.

## Definition of Done

- [ ] **(User-action)** `~/.claude/config.json` registers `https://<your-slug>.mcp.antatlas.dev` with your PAT. Step-by-step in `docs/mcp/dogfood-setup.md`.
- [ ] **(User-action)** Claude calls `search_docs.v1` against your own docs in a fresh session + calls `check_doc_freshness.v1` before quoting. Verify prompt: "Find our internal docs about the user-signup flow."
- [ ] **(User-action, calendar-bound — 7 days)** Fill `docs/mcp/dogfood-observation-log.md` daily. After day 7: file top-3 bugs to BACKLOG.md + top-3 wishlist items to INBOX.md + paste savings-report output into methodology doc §4.

## Close note (2026-06-09 — partial, awaiting dogfood)

**Setup guide + observation log template shipped in Session 10.** Story stays `status: todo` until the user runs the 7-day window.

| Commit | What |
|---|---|
| `df2fb6f` (api) | `docs/mcp/dogfood-setup.md` — step-by-step wiring guide (PAT create → Claude Code config → restart → verify). `docs/mcp/dogfood-observation-log.md` — 7-day template + summary section with top-3 bugs slot + behavioral-contract grade rubric. |

**Already shipped in earlier sessions:**
- 4 client setup guides under `docs/mcp/clients/` (Session 8, ATL-066) — `dogfood-setup.md` links to `clients/claude-code.md` rather than duplicating.
- `mcp_usage_events` table (Session 4, ATL-019) — observation log day rows reference this for "queries today" count.

**Outstanding (user-action, calendar-bound — 7 days):**
- Paired with [[ATL-067-story-mcp-token-savings-measurement|ATL-067]] (same dogfood window).
- Wire Claude Code → run dev work for 7 days → fill the observation log → file bugs + wishlist back into the backlog.

**Re-open after dogfood**: flip status → `done`, append DONE.md entry.

## Depends on

- [[ATL-017-story-mcp-package-scaffold]]
- [[ATL-018-story-mcp-pat-auth]]
- [[ATL-019-story-mcp-core-tools]]

## Notes

Migrated from `claude-automation-setup.md#B-10` ("other auto-work" Tier 1).

## Linked

- ADR-005 (`antatlas-api/tasks/adr-005-mcp-package-location.md`) — package location decision (dogfood targets the hosted MCP at `<orgSlug>.mcp.antatlas.dev`, not a separate self-hosted repo)
- [[project_mcp_server_system_design]]
