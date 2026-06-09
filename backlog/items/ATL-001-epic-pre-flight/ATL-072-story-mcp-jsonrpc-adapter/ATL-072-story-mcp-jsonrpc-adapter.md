---
id: ATL-072
type: story
status: done
priority: p1
area: eng
parent: ATL-001
created: 2026-06-09
updated: 2026-06-09
completed: 2026-06-09
target: 2026-06-09
estimate: S
---

# ATL-072 — MCP JSON-RPC over Streamable HTTP adapter

## Why

Surfaced during [[ATL-043-story-mcp-self-dogfood]] verification: configuring Claude Code at `http://acme-inc.mcp.localtest.me:3002` returned `Failed to reconnect to antatlas: HTTP 404`. Root cause: `POST /mcp` was a **503 stub** (`{"error":"no tools registered yet","detail":"MCP scaffold is live (ATL-017); tools land in ATL-019"}`) and Claude Code POSTs to the root URL — neither path served the MCP JSON-RPC protocol.

The customer-facing impact: **no AI client (Claude Code / Cursor / Cline / Windsurf) could ever use the MCP** because none of them speak the custom REST routes `POST /mcp/tools/<name>.v1`. The 4 customer rule artifacts shipped in [[ATL-066-story-mcp-customer-rule-artifacts]] all promised `type: "http"` config that wouldn't have worked.

This was the deferred piece flagged in [[ATL-019-story-mcp-core-tools]]'s Session 4 close note: *"MCP-SDK SSE/JSON-RPC adapter NOT shipped (tools are plain HTTP POST routes — forward-compat with future SDK wrap)."* That "future" had to be now — dogfood literally cannot start without it, and every pilot would have hit the same 404 in week one.

## Definition of Done

- [x] Replace the 503 stub at `POST /mcp` with `@modelcontextprotocol/sdk` `StreamableHTTPServerTransport` in stateless mode.
- [x] New `packages/mcp/src/lib/mcpServerFactory.ts` registers the 3 v1 tools (`search_docs.v1`, `get_doc.v1`, `check_doc_freshness.v1`) as MCP `Tool` callbacks closing over per-request `orgId` + `patId`.
- [x] Each tool callback preserves the full pipeline from REST routes: rate-limit (`bumpPerToolBucket`) → tool call → cache hit/miss metrics (`recordCacheHit/Miss`) → usage event (`recordMcpUsage`) → envelope (`wrapResponse`).
- [x] `CallToolResult` carries `structuredContent` (modern clients) + `content[0].text` (legacy) + `_meta: { meta, health }` (ATL-064 envelope preserved).
- [x] PAT auth still gates `POST /mcp` via the existing `patAuthPlugin` preHandler hook (no change to auth wiring; route inherits).
- [x] 8 integration tests via `fastify.inject` covering: 401 without org, `initialize`, `tools/list`, `tools/call` happy paths for all 3 tools, DOC_NOT_FOUND surfaces as `isError`, unknown tool returns JSON-RPC error, rate limit fires.
- [x] Real-wire curl verify against running local MCP: `initialize` → 200 with serverInfo, `tools/list` → 3 tools with full JSON Schema, `tools/call(search_docs.v1)` + `tools/call(check_doc_freshness.v1)` both return envelope-wrapped data.

## Bonus catch #2 — customer-facing mcpUrl missing /mcp path

After the JSON-RPC adapter shipped, dogfood STILL failed: `Failed to reconnect to antatlas: HTTP 404 at http://acme-inc.mcp.localtest.me:3002`. Claude Code POSTs to the URL exactly as configured — no automatic path appending. The PAT-create dialog (`packages/api/src/routes/tokens.ts:154` + `:330`) was returning `mcpUrl: https://<slug>.mcp.<host>` (bare subdomain, no path), so:

- Claude Code POST → `http://acme-inc.mcp.localtest.me:3002/` → 404 (no handler at root)
- The 4 client setup guides (`docs/mcp/clients/*.md`) substitute `{MCP_URL}` directly — every customer pilot would hit the same 404.

Architectural decision: append `/mcp` to the returned URL rather than mount the dispatcher at root. Cleaner because (1) it matches MCP convention (URL = specific endpoint), (2) keeps `patAuthPlugin`'s `/mcp/*` path gate intact (mounting at root would need either widening the gate or two routes), (3) the redundancy of `<slug>.mcp.<host>/mcp` is fine — `mcp` in the hostname identifies the subdomain category, `/mcp` in the path identifies the endpoint within that service.

Fixed inline alongside the JSON-RPC adapter:
- `packages/api/src/routes/tokens.ts:154` + `:330` — append `/mcp` to both `mcpUrl` construction sites.
- `packages/api/src/__tests__/routes/tokens.test.ts` — 3 assertions updated to expect the new shape (`/mcp` suffix).
- api rebuilt + service restarted; 19/19 tokens tests green.

## Bonus catch #1 — pre-existing SQL column-naming bug in searchDocs.ts

Real-wire `tools/call(search_docs.v1)` initially failed with `column dfs.org_id does not exist`. Root cause: `packages/mcp/src/tools/searchDocs.ts:88-112` `$queryRaw` used snake_case column names (`org_id`, `doc_source_id`, `space_name`), but Prisma's `@@map` maps only TABLE names to snake_case — FIELD names stay as declared (camelCase, requiring double quotes in raw SQL).

The bug was latent because **every existing tool test mocks `$queryRaw`** (`__tests__/routes/tools.test.ts:60` `prismaMock.$queryRaw = vi.fn().mockResolvedValue([...])`), so real SQL never executed in tests. Dogfood verify was the first time the query ran against the actual schema.

Fixed inline as part of this story (the alternative — file ATL-073 and ship ATL-072 with a known SQL bug — would have left dogfood blocked). Fix: quote `"orgId"`, `"docSourceId"`, `"spaceName"` in the SQL. Added a code comment explaining the Prisma `@@map` quirk so future $queryRaw authors avoid the same trap.

**Follow-up worth filing if it recurs:** the broader pattern (mocked-$queryRaw tests don't catch schema-name drift) suggests a CI-time integration test that runs each $queryRaw against the real DB schema. Not filing today — only 1 $queryRaw in `packages/mcp` and it's now fixed.

## Architectural choices

**Stateless mode** (`sessionIdGenerator: undefined`). Read-only tools have no per-session state; stateless removes the in-memory session map + the need to track session IDs across requests. POST-only — no SSE GET wiring. The existing 503 stub at `GET /mcp/sse` stays as a deliberate no-op (preserves ATL-069 load-test connection-count instrumentation).

**Per-request McpServer instance** (factory pattern, not singleton). Tool callbacks close over `orgId` + `patId` so a singleton would need AsyncLocalStorage plumbing through every handler. Construction is cheap — `new McpServer()` + 3 `registerTool` calls is ~microseconds compared to the tool's actual DB work.

**Both `structuredContent` AND `content[0].text`**. Modern clients (Claude Code 2026+) prefer `structuredContent` (typed JSON); older clients only read `content[0].text`. Populating both means every client surfaces the data regardless of which field they consume.

**`_meta` for envelope `meta` + `health`**. MCP spec allows arbitrary tool-specific metadata in `_meta`. The ATL-064 response envelope (`{data, meta, health}`) maps cleanly: `data` → `structuredContent`, `meta` + `health` → `_meta`. Clients can surface freshness state or ignore it without breaking.

**SDK-managed tool dispatch + auto JSON-Schema generation**. The SDK accepts `ZodRawShape` (`.shape` of `z.object`) and auto-converts to JSON Schema in `tools/list` responses. Zero hand-written schema duplication — the same Zod schema validates input both at the existing REST route and at the new JSON-RPC route.

## What this unblocks

1. **[[ATL-043-story-mcp-self-dogfood]]** — the 7-day dogfood window can now actually start. User restarts Claude Code → `/mcp` shows `antatlas: connected (3 tools)` → verify prompt fires `search_docs.v1` + `check_doc_freshness.v1` correctly.
2. **Every customer pilot** — without this, the 4 client rule artifacts ([[ATL-066-story-mcp-customer-rule-artifacts]]) were promises against a 404-returning server.
3. **[[ATL-067-story-mcp-token-savings-measurement]]** — the savings-report script reads `mcp_usage_events`; the JSON-RPC path now writes them via the same `recordMcpUsage` call.

## Tests + verification

- `packages/mcp/src/__tests__/routes/mcpJsonRpc.test.ts` — 8 new tests, all green.
- Full mcp suite: 135/135 (baseline 127 + 8 new).
- All 5 lint guards pass (no new structural violations).
- Real-wire curl verify against running local MCP confirms `initialize` + `tools/list` + `tools/call(search_docs.v1)` + `tools/call(check_doc_freshness.v1)` all return correct responses.

## Linked

- Unblocks: [[ATL-043-story-mcp-self-dogfood]]
- Unblocks: [[ATL-066-story-mcp-customer-rule-artifacts]] (the rule artifacts now point at a working endpoint)
- Was deferred from: [[ATL-019-story-mcp-core-tools]] Session 4 close note
- Design doc: `architecture/project_mcp_server_system_design.md` (no doc update needed — the design specified MCP-protocol from the start, this just fulfills it)
