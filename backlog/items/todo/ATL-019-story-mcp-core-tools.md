---
id: ATL-019
type: story
status: todo
priority: p1
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
target: 2026-06-19
estimate: L
---

# ATL-019 — MCP Core Tools: `search_docs`, `get_doc`, `check_doc_freshness`

## Why

The three tools that deliver the headline value: token cost reduction (search returns snippets, not whole docs) + freshness gating (AI doesn't follow stale docs). Without these, the scaffold is just plumbing.

Source: [[project_mcp_server_system_design]] §Tools exposed — MVP.

## Definition of Done

- [ ] Postgres FTS: add `GIN(to_tsvector('english', body))` index on doc-body column (migration follows [[feedback_schema_migration_discipline]] — index added `CONCURRENTLY` since the table is sizeable)
- [ ] Tool: `search_docs`
  - Input (Zod): `{ query: string, repoContext?: string, limit?: number (default 5, max 20) }`
  - Behavior: FTS query, ranked by `ts_rank_cd(...) * freshness_weight`, returns `{ docId, title, snippet (≤300 tokens), freshnessState, sourceUrl }[]`
  - orgId-scoped via PAT + enforced by RLS at DB level (depends on [[ATL-022-story-postgres-rls-rollout]])
  - **Per-org cache namespace**: Redis key `mcp:org:<orgId>:search:<queryHash>:<corpusVersion>`, TTL 5min
  - **Per-org per-tool rate limit**: bucket key `mcp:rl:<orgId>:search_docs` (default 1000/hr, separate from global per-org bucket)
- [ ] Tool: `get_doc`
  - Input (Zod): `{ docId: string (uuid), sections?: string[] }`
  - Behavior: returns full doc or named sections; includes `freshnessState`, `lastUpdated`, `sourceUrl`
  - orgId-scoped; validates docId is UUID + belongs to org
- [ ] Tool: `check_doc_freshness`
  - Input (Zod): `{ docId: string }`
  - Behavior: returns `{ state: "fresh"|"drifting"|"stale"|"breaking", lastComputedAt, pendingProposalIds: string[] }`
  - Cheap query — no LLM, no fan-out
- [ ] Each tool: Zod schemas in `packages/shared/src/schemas/mcp/` ([[feedback_type_safety_boundaries]])
- [ ] Each tool: per-tool descriptions that the AI client sees (these descriptions ARE the UX — the AI uses them to decide when to invoke each tool)
- [ ] Each tool: `McpUsageEvent` row written on invocation (tool name, latency, result count, tokens returned, error)
- [ ] Per-org per-tool rate limit (default 1000/hr) enforced via Redis
- [ ] Tests: two-org isolation per tool; cache-hit behavior; rate-limit enforcement; FTS results match expected fixtures
- [ ] No write side-effects in any tool (`search_docs` doesn't even update `lastUsedAt` on docs — that would be a write)

## Notes

- pgvector / embeddings deferred to a Phase-2 story (capture as ATL when scoped). FTS is sufficient for first pilots.
- Snippet length 300 tokens default — make per-call configurable so customers can dial cost-vs-quality.

## Linked

- ADR-005 (`antatlas-api/tasks/adr-005-mcp-package-location.md`) — package location decision (tools and Zod schemas live in `packages/mcp` + `packages/shared/src/schemas/mcp/`)
- [[project_mcp_server_system_design]]
- [[feedback_async_job_correctness]] (cache invalidation via corpus version)
- [[feedback_observability_baseline]] (McpUsageEvent)
- [[feedback_security_boundaries]] (parameterized queries, UUID validation, no SSRF)
- Epic: [[ATL-001-epic-pre-flight]]
