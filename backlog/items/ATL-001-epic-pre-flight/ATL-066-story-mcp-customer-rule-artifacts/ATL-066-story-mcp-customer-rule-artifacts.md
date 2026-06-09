---
id: ATL-066
type: story
status: done
priority: p1
area: product
parent: ATL-001
created: 2026-06-08
updated: 2026-06-09
completed: 2026-06-09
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

- [x] `docs/mcp/clients/cursor.md` — Cursor `.cursor/rules/antatlas.mdc` rule file, copy-pasteable
- [x] `docs/mcp/clients/claude-code.md` — Claude Code config snippet for `~/.claude/config.json` MCP server entry + the project-CLAUDE.md addendum that nudges the model to consult `check_doc_freshness`
- [x] `docs/mcp/clients/cline.md` — Cline (VS Code AI extension) config + rule
- [x] `docs/mcp/clients/windsurf.md` — Windsurf config + rule
- [x] Each rule file follows the SAME behavioral contract (documented canonically in `docs/mcp/BEHAVIORAL_CONTRACT.md`): "consult freshness before following; surface warning on drifting/stale; STOP on breaking; ask before applying"

### Dashboard onboarding integration

- [x] After PAT creation (from [[ATL-021-story-mcp-customer-onboarding|ATL-021]]), the dashboard shows tabs: Cursor / Claude Code / Cline / Windsurf — each tab has the full paste-ready bundle (config snippet + rule file). Implemented as a 4-tab Radix Tabs carousel inside `TokenCreatedDialog`.
- [x] One-click copy per snippet — per-tab Copy button writes only the active tab's filled content + fires a tab-specific success toast
- [x] `/dashboard/docs/mcp` page — the "what these rules do" docs page (placeholders rendered verbatim since the reader doesn't have a token in hand)

### Empirical demo

- [ ] **Before/after demo screen-capture** (Loom or equivalent) — DEFERRED (user-action). Cannot be automated by Claude. Tracked as a user TODO; Session 8 commits provide the substrate.
- [ ] Demo lives at `https://docs.antatlas.dev/mcp/demo` — DEFERRED. Separate ops session (DNS / build / CDN decision for docs.antatlas.dev).
- [ ] Demo uses `cc_app` or `todo-api` repos — covered by Loom user-TODO above.

### Validation

- [ ] 7-day dogfood on `antatlas-api`'s own dev workflow — DEFERRED to Session 10 (calendar-bound). Tracked by [[ATL-043-story-mcp-self-dogfood]].

## Close note (2026-06-09)

Shipped in Session 8 (4 commits across antatlas-api + antatlas-app, branch `feat/mcp-implementation`):

| Commit | Repo | What |
|---|---|---|
| `4fb96f1` | antatlas-api | `docs/mcp/{README,BEHAVIORAL_CONTRACT}.md` + 4 client guides under `docs/mcp/clients/` |
| `f468bfb` | antatlas-app | `src/data/mcpClientSnippets.ts` — single source of truth, `fillSnippet` helper |
| `f8cd4b1` | antatlas-app | `TokenCreatedDialog` 4-tab carousel (replaces single plaintext snippet) |
| `1657d02` | antatlas-app | `/dashboard/docs/mcp` page wired into App.tsx after `/dashboard/limitations` |

Tests added: 9 (mcpClientSnippets data shape) + 4 (TokenCreatedDialog tab carousel) + 5 (DocsMcpPage) = 18 new green tests. App baseline 985 → 1003 passing.

Deferred (NOT in this story's done bar — tracked separately):
- Loom screen-capture demo — user-action, can't be automated. User TODO.
- 7-day dogfood validation — [[ATL-043-story-mcp-self-dogfood]] (Session 10, calendar-bound).
- `antatlas-navigator` landing-page section — separate repo, docs-only PR.
- `docs.antatlas.dev/mcp/demo` hosting — separate ops session (DNS/CDN decision).

Rule formats drift quarterly — RECURRING.md catches this. Manual sync between `antatlas-api/docs/mcp/clients/*.md` (canonical) and `antatlas-app/src/data/mcpClientSnippets.ts` (runtime) acceptable for MVP since the surface is small (4 files, ~50 lines each).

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
