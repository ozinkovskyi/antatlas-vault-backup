---
id: ATL-066
type: story
status: todo
priority: p1
area: product
parent: ATL-001
created: 2026-06-08
updated: 2026-06-08
target: 2026-06-21
estimate: M
---

# ATL-066 — Customer-side AI client rule artifacts (Cursor / Claude Code / Cline / Windsurf)

## Why

**The MCP is technically ready when [[ATL-017-story-mcp-package-scaffold|ATL-017]] / [[ATL-018-story-mcp-pat-auth|ATL-018]] / [[ATL-019-story-mcp-core-tools|ATL-019]] ship. The MCP is product-ready only after this story.**

`check_doc_freshness` is useless unless customer AI tools actually call it before following any AntAtlas-returned doc. Today they don't. Cursor / Claude Code / Cline / Windsurf all need a small per-tool config (rule template or system prompt) that says:

> "Before following any antatlas-returned doc snippet, call `check_doc_freshness(docId)`; if state is `stale` or `breaking`, surface a warning to the user and ASK before following."

Without this artifact, the customer pilots the MCP, observes no behavior change, churns by day 5. With this artifact, the freshness signal actually moves the AI tool's behavior — the pitch becomes provable.

Source: Principal review on MCP architecture, 2026-06-08 (Skeptical Design Partner identified this as the single missing piece between "MCP technically works" and "customer pilot succeeds").

## Definition of Done

### The artifact bundle

- [ ] `docs/mcp/clients/cursor.md` — Cursor `.cursor/rules/antatlas.md` rule file (per Cursor's rules-system spec, ~30-50 lines), copy-pasteable
- [ ] `docs/mcp/clients/claude-code.md` — Claude Code config snippet for `~/.claude/config.json` MCP server entry + the system prompt / project-CLAUDE.md addendum that nudges the model to consult `check_doc_freshness`
- [ ] `docs/mcp/clients/cline.md` — Cline (VS Code AI extension) config + rule
- [ ] `docs/mcp/clients/windsurf.md` — Windsurf config + rule
- [ ] Each rule file follows the SAME behavioral contract: "consult freshness before following; surface warning on stale; ask before applying breaking-state docs"

### Dashboard onboarding integration

- [ ] After PAT creation (from [[ATL-021-story-mcp-customer-onboarding|ATL-021]]), the dashboard shows tabs: Claude Code / Cursor / Cline / Windsurf — each tab has the full paste-ready bundle (config snippet + rule file)
- [ ] One-click copy per snippet (no manual stitching)
- [ ] Link to "what these rules do" docs page that explains the freshness loop

### Empirical demo

- [ ] **Before/after demo screen-capture** (Loom or equivalent): same Cursor session, same prompt about a stale internal doc. Without rules: Cursor follows it, suggests deprecated code. With rules: Cursor flags doc as stale, asks for confirmation. ~90 seconds.
- [ ] Demo lives at `https://docs.antatlas.dev/mcp/demo` — linked from the landing page and the dashboard onboarding
- [ ] Demo uses `cc_app` or `todo-api` repos (already linked, easy to reproduce)

### Validation

- [ ] Run the artifact bundle on `antatlas-api`'s own dev workflow for 7 days (combined with [[ATL-043-story-mcp-self-dogfood]]). Log every time the freshness loop fires + whether the AI's behavior actually changed. Outcome target: ≥3 "AI would have followed stale doc but didn't" observations.

## Notes

- **This story is the bridge** between MCP-as-protocol and MCP-as-customer-value. Skipping it ships a technically-correct system that customers won't adopt.
- Rule files will need updating as Cursor / Cline / etc evolve their rule formats. Track in `RECURRING.md` as a quarterly check.
- The Loom demo is more important than its production polish — a rough screen capture proving behavior change beats a polished marketing video showing UI.
- This is a `product` area story (NOT `eng`) because the deliverable is customer-facing behavior change, not code. UX + copy quality matters here more than implementation cleverness.

## Linked

- [[project_mcp_server_system_design]] §Tools exposed (the tools whose value this story unlocks)
- [[ATL-021-story-mcp-customer-onboarding]] (the dashboard surface this story populates)
- [[ATL-043-story-mcp-self-dogfood]] (the validation harness)
- [[ATL-067-story-mcp-token-savings-measurement]] (the OTHER half of the pilot pitch — empirical numbers)
- [[ref_sales_partner_kit]] (positioning: "AI tools that consult freshness BEFORE following docs")
- Epic: [[ATL-001-epic-pre-flight]]
