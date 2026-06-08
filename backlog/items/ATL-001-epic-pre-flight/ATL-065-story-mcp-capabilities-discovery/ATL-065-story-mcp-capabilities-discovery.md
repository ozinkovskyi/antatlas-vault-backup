---
id: ATL-065
type: story
status: done
priority: p1
area: eng
parent: ATL-001
created: 2026-06-08
updated: 2026-06-08
completed: 2026-06-08
target: 2026-06-16
estimate: S
---

> **2026-06-08 close note** — Shipped on `feat/mcp-implementation` in commit `a652a44`. `packages/mcp/src/tools/list_capabilities.ts` registers the catalog (1 tool today — `list_capabilities` itself — sans `.vN` BY DESIGN as the meta-tool). `packages/mcp/src/routes/capabilities.ts` serves `GET /mcp/list_capabilities` (auth-gated, envelope-wrapped) + `GET /schemas/<name>.json` (public, Cache-Control 1h). Guard 5 in `scripts/lint-guards.sh` enforces `.vN` suffix on every non-meta tool — verified by a negative-case child-process test against a planted-offender temp tree. ATL-019 appends `search_docs.v1`, `get_doc.v1`, `check_doc_freshness.v1` (and the catalog pin test will update to reflect the growth — surfaces the customer-visible change in the diff). 11 hermetic tests.

# ATL-065 — `list_capabilities()` discovery tool + tool name versioning convention

## Why

When `search_docs` v2 ships (with reranker, vector hybrid, whatever), AI clients on v1 must keep working until they choose to upgrade. The convention: every tool name is suffixed `_vN`. `list_capabilities()` returns the catalog of currently-supported tool versions + feature flags. Without this:

- v2 ships → all customers' Cursor / Claude Code sessions break with `unknown tool` errors → emergency rollback
- AntAtlas retrofits versioning under fire (Atlassian + Anthropic both did this; both regretted not baking it in earlier)

Bake in at MVP, free. Bake in after first breaking change, every customer feels it.

Source: Principal review on MCP architecture, 2026-06-08.

## Definition of Done

- [ ] New tool `list_capabilities` (no auth scope beyond `mcp:read`):
  ```typescript
  // Input: { }  (no args)
  // Output:
  {
    mcpProtocolVersion: "0.1.0",         // matches Anthropic MCP spec version
    serverVersion: "antatlas-mcp@1.0.0",
    tools: [
      { name: "search_docs.v1", schemaRef: "/schemas/search_docs.v1.json", deprecated: false },
      { name: "get_doc.v1",     schemaRef: "/schemas/get_doc.v1.json",     deprecated: false },
      { name: "check_doc_freshness.v1", schemaRef: "/schemas/check_doc_freshness.v1.json", deprecated: false },
      { name: "list_capabilities", schemaRef: "/schemas/list_capabilities.json", deprecated: false },
    ],
    features: {
      pgvector: false,             // Phase 2
      writeTools: false,           // by design — see system_design:155
      multiRegion: false,          // Phase 3 (ATL-059)
      oauthAuth: false,            // PATs for MVP; OAuth Phase 2
    },
    docsUrl: "https://docs.antatlas.dev/mcp",
  }
  ```
- [ ] **Tool naming convention enforced at registration**: any tool registered in `packages/mcp/src/tools/` MUST end in `.v\d+` (lint rule in CI; existing pattern from [[feedback_observability_baseline]] lint guards)
- [ ] Per-tool Zod schema files served at `/schemas/<tool>.<version>.json` — public, no auth needed, cached aggressively (1h)
- [ ] When `search_docs.v2` ships in Phase 2:
  - v1 stays registered with `deprecated: true`, `deprecatedSince: "2027-MM-DD"`, `removeAfter: "2027-MM-DD+90d"`
  - v2 ships as separate handler — code reuse via shared library functions, NOT via versioning hacks in v1's handler
- [ ] **AI client behavior** — tool descriptions tell the AI to prefer the highest available version: "use `search_docs.v2` when available; fall back to `search_docs.v1` if `list_capabilities()` shows v2 is not registered"
- [ ] Integration test: MVP exposes exactly `search_docs.v1`, `get_doc.v1`, `check_doc_freshness.v1`, `list_capabilities`. Pin against accidental version-bump or tool-name change.
- [ ] Documentation: `docs/mcp/versioning.md` explains the convention so customer AI tools can be configured to respect it

## Notes

- Tool-name versioning is INDEPENDENT of [[ATL-064-story-mcp-response-envelope-contract]]'s envelope. Envelope is the OUTER cap (locked once); tool-name is the INNER payload signature (can evolve via `.vN`).
- `mcpProtocolVersion` reflects the Anthropic MCP spec version, NOT AntAtlas's server. They evolve independently; track both.
- Do NOT use semver in tool names (`search_docs.v1.2.3` is over-engineering). Major version (`.v1`, `.v2`) is enough — minor changes are additive, not breaking.

## Linked

- [[project_mcp_server_system_design]] §Open architectural questions
- [[ATL-064-story-mcp-response-envelope-contract]] (paired forward-compat story)
- [[ATL-019-story-mcp-core-tools]] (the v1 tools that this convention applies to)
- [[ATL-059-story-multi-region-refresh-readiness]] (multi-region feature flag here)
- Epic: [[ATL-001-epic-pre-flight]]
