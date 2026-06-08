---
id: ATL-064
type: story
status: done
priority: p1
area: eng
parent: ATL-001
created: 2026-06-08
updated: 2026-06-08
completed: 2026-06-08
target: 2026-06-15
estimate: S
---

> **2026-06-08 close note** — Shipped on `feat/mcp-implementation` in commit `b022162`. Zod schema at `packages/shared/src/schemas/mcp/responseEnvelope.ts` locks the OUTER `{ data, meta: { cached, corpusVersion, latencyMs, tokenCount?, toolVersion }, health: { upstreamChainFreshness, lastSyncedAt? } }` shape. `packages/mcp/src/lib/wrapResponse.ts` provides the `wrapResponse(data, ctx)` helper that ATL-019 tool handlers will call. `computeUpstreamChainFreshness` queries `sync_jobs` for the org's most recent done row and classifies as fresh (≤6h) / degraded (6-48h) / unknown (>48h or none); result cached per-org in Redis 60s. Backward-compat pin test makes any field removal explicit in the diff. 19 hermetic tests. Tools wire ATL-019.

# ATL-064 — Lock MCP response envelope contract at MVP (forward-compat + chain-health surface)

## Why

Every MCP tool response returns `{ data, meta, health }`. **The OUTER shape is the lock-in-at-MVP decision.** Once customers' AI tools start parsing it, changing the envelope = breaking change for every Cursor / Claude Code / Cline session in the field. Add it free now; add it in Phase 2 = customer rage + version-skew support burden.

Two non-negotiable fields:

- **`health.upstreamChainFreshness: "fresh"|"degraded"|"unknown"`** — the read-side patch for the 2026-06-08 cc_app silent-chain-death class. Until [[ATL-063-story-chain-coordination-protocol-v2]] lands the structural fix, MCP can serve `DocFreshnessState` rows that are 3 days stale and report `state: "fresh"` with full confidence. Without this envelope field, MCP amplifies upstream silent failures into customer-visible failures.
- **`meta.cached: boolean` + `meta.corpusVersion: string`** — lets AI clients (and operators) tell when a result came from cache vs DB, and which corpus version was queried. Critical for debugging "why did Cursor suggest the old API."

Source: Principal review on MCP architecture, 2026-06-08 (synthesis of Staff Engineer + Principal + Design Partner three-pass review).

## Definition of Done

- [ ] Zod schema in `packages/shared/src/schemas/mcp/responseEnvelope.ts`:
  ```typescript
  const ResponseEnvelopeSchema = z.object({
    data: z.unknown(),                  // tool-specific payload
    meta: z.object({
      cached: z.boolean(),
      corpusVersion: z.string(),
      latencyMs: z.number(),
      tokenCount: z.number().optional(),
      toolVersion: z.string(),          // e.g. "search_docs.v1"
    }),
    health: z.object({
      upstreamChainFreshness: z.enum(["fresh", "degraded", "unknown"]),
      lastSyncedAt: z.string().optional(),     // ISO-8601 of org's last successful chain run
    }),
  });
  ```
- [ ] Every tool handler in `packages/mcp/src/tools/*` returns through a single `wrapResponse(data, ctx)` helper that fills the envelope. No tool reaches into `data:` directly — only through the wrapper.
- [ ] **`health.upstreamChainFreshness` computation:**
  - `"fresh"` if org has a `sync_jobs` row with `status='done' AND completedAt > NOW() - INTERVAL '6 hours'`
  - `"degraded"` if last completed run > 6h AND ≤ 48h
  - `"unknown"` if last completed > 48h OR no rows at all
  - Result cached per-org for 60s (Redis key `mcp:health:<orgId>`) — avoid hammering on every tool call
- [ ] **All 3 MVP tools** (`search_docs`, `get_doc`, `check_doc_freshness` from [[ATL-019-story-mcp-core-tools]]) wrap their responses
- [ ] Documentation page (`docs/mcp/response-envelope.md`): the envelope IS the API; customers reading the docs see the shape FIRST, the tools second
- [ ] Backward compatibility test: a serialized envelope from MVP must be parseable by a stub client written today; the test pins the shape against accidental rename / field reorder
- [ ] Tool descriptions (the strings the AI client sees) explain the envelope: "all responses include freshness health + cache metadata; check `health.upstreamChainFreshness` before trusting `data`."

## Notes

- Lock the OUTER shape only. The `data:` payload per tool is allowed to evolve via per-tool versioning ([[ATL-065-story-mcp-capabilities-discovery]]). Envelope is the cap; per-tool data is the contents.
- `meta.toolVersion` is the bridge to ATL-065's tool-name versioning convention (`search_docs.v1`, `search_docs.v2`).
- This story does NOT cover writing telemetry on envelope fields — that's already in [[ATL-019-story-mcp-core-tools]] via `McpUsageEvent`.

## Linked

- [[project_mcp_server_system_design]] §Tools exposed (existing tool list)
- [[ATL-063-story-chain-coordination-protocol-v2]] (structural fix this envelope defends against in transit)
- [[ATL-065-story-mcp-capabilities-discovery]] (paired forward-compat story)
- [[ATL-019-story-mcp-core-tools]] (tools that consume this envelope)
- [[feedback_type_safety_boundaries]] (Zod at boundaries)
- Epic: [[ATL-001-epic-pre-flight]]
