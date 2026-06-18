---
id: ATL-074
type: story
status: todo
priority: p1
area: eng/product
parent: ATL-001
created: 2026-06-18
updated: 2026-06-18
target: 2026-07-15
---

# ATL-074 — Doc schema authority (ADR + MVP fields spec)

## Why

The AI-bill-economics wedge ([[ATL-073-story-wedge-reframing-ai-bill]]) is bounded by **doc quality, not just freshness**. Fresh-but-wrong / fresh-but-shallow doc → agent generates wrong code → 3× retry cost → wedge collapses on first pilot demo.

Strategic decision per Q1 2026-06-18: **AntAtlas becomes the schema authority for engineering docs.** Schema = our moat. Storage stays in customer's Confluence/Notion (not own storage — that path killed Backstage TechDocs adoption). Three-layer architecture:

| Layer | Where | Who controls |
|---|---|---|
| Schema (template authority) | AntAtlas DB, per-org versioned | AntAtlas — moat |
| Doc instance (human-readable) | Customer's Confluence/Notion/Markdown | Customer (write via AntAtlas) |
| Doc instance (machine-readable) | AntAtlas MCP server, structured fields | AntAtlas — delivery |

This story is the **architectural decision + MVP spec only.** Implementation defers to Phase 2 (Pilot Run) once cohort 1 design partners surface real schema requirements.

## Definition of Done

- [ ] **ADR written** — `tasks/adr-NNN-doc-schema-authority.md` per [[feedback_adr_decisions]] convention. Sections: Status / Context (Mintlify+Swimm prose-only landscape) / Decision (schema authority + customer-storage) / Consequences (delivery-via-MCP determinism, drafter validation enforceable, customer non-migration) / Alternatives considered (own storage / Markdown-in-repo / loose template).
- [ ] **MVP schema spec** — `docs/features/doc-schema-mvp.md`. Define 8-12 typed fields + 3-4 free-prose sections. Initial fields candidate list (refine with design partners):
  - `service_id` (string, required)
  - `owners[]` (array of user/team refs, required)
  - `dependencies[]` (typed graph edges, required)
  - `runbook_steps[]` (ordered array, optional)
  - `api_endpoints[]` (typed list with method/path/auth)
  - `data_contracts[]` (typed list with version)
  - `failure_modes[]` (array with detection+remediation)
  - `change_history[]` (auto-populated from git+confluence)
  - Free-prose: Overview / Architecture rationale / Examples
- [ ] **MCP tool mapping** — Document how each schema field maps to an MCP tool call (e.g. `get_service_dependencies(service_id)` returns typed array, not prose chunk). This is what makes MCP delivery deterministic vs prose-RAG.
- [ ] **Drafter abstain criteria** — Per [[ATL-016-story-zod-schema-scaffolding]] pattern, drafter must abstain when required schema fields cannot be populated with high-confidence code-derived data. Better empty doc than wrong doc.

## Out of scope (defer to Phase 2 Pilot Run)

- Schema implementation in `packages/shared/src/schemas/` (Zod definitions)
- Drafter rewrite to schema-validation flow
- MCP server schema-typed tool registrations
- Customer-facing schema versioning UI
- Per-org schema override slots

These are real but defer until cohort 1 pilots produce concrete schema requirements (avoid premature design).

## Linked

- [[ATL-073-story-wedge-reframing-ai-bill]] — sibling work; wedge collapses without schema quality
- [[project_roadmap_v2_websummit_sf_2026_06]] — Phase 2 Pilot Run product work
- [[ATL-016-story-zod-schema-scaffolding]] — Zod pattern foundation already shipped
- [[ATL-072-story-mcp-jsonrpc-adapter]] — MCP delivery layer already shipped
- [[feedback_adr_decisions]] — ADR convention
- Competitive landscape — Mintlify prose / Swimm code-aware prose / Glean retrieval — schema-typed delivery is the differentiation slice
