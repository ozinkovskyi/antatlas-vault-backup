---
name: antatlas-mcp-server-system-design
description: "Hosted HTTP/SSE MCP server that exposes AntAtlas to customer AI tools (Cursor, Claude Code, Windsurf). Lives as packages/mcp, sibling to api+worker. Read-only initially. Token savings + freshness gating are the value prop."
metadata: 
  node_type: memory
  type: project
  originSessionId: 413e17be-856c-4825-a2b1-c9f55c77c390
---

# AntAtlas MCP Server — System Design

The Model Context Protocol (MCP) server exposes AntAtlas to customer-side AI coding tools (Cursor, Claude Code, Windsurf, Continue, etc.) as a remote tool provider. The strategic value is two-fold: (1) **token cost reduction** — AI agents stop dumping entire Confluence pages into prompts and instead request scoped, ranked snippets; (2) **freshness gating** — AI agents check whether a doc is fresh before following its instructions, preventing the "AI confidently followed stale docs" failure that kills trust in both AI-tooling and docs platforms.

This is the wedge that converts AntAtlas from "doc-freshness tool" to "the trusted engineering context layer for AI". Per [[project_pricing_investigation_2026_06]] §6, MCP is also the unlock for the $390→$990 pricing trajectory.

## Where it lives

> **Decision captured in ADR-005** (`antatlas-api/tasks/adr-005-mcp-package-location.md`, written 2026-06-07). This memory is prose context; the ADR is the canonical decision record.

**New package: `packages/mcp` (sibling to `api/` and `worker/` in the antatlas-api monorepo).** Separate deployable process. Shares `packages/shared` (Prisma client, schemas, business logic). Same database, same Redis (for caching), separate Fastify or Hono instance to keep transport concerns isolated from the REST API.

**Why not bake into existing `api`:**
- Different transport (MCP SSE / HTTP streaming, not REST/JSON)
- Different auth model (per-org PAT with explicit MCP scope, not Clerk session)
- Different scaling profile (read-heavy, horizontally scalable independent of write-heavy webhook surface)
- Different threat model (untrusted AI prompts as input → need isolation)
- Different telemetry shape (token-savings metrics, query patterns, per-tool usage)

**Why same monorepo:**
- Shares 95% of business logic with `api` (doc retrieval, freshness state, multi-tenancy plumbing)
- One deploy unit, one schema, one source of truth — avoids the "two repos drifting" antipattern
- Shared `pnpm` workspace lets the same types flow through (per [[feedback_type_safety_boundaries]])

## Per-customer privacy + isolation strategy

**Customer requirement (confirmed 2026-06-07):** every customer must get a *private* MCP from day one of pilot — not just logical multi-tenancy on a shared URL. The architecture below delivers this without spawning per-customer processes (which would be operationally untenable for a solo founder at any scale below 100s of customers).

### Per-customer subdomain (wildcard DNS + wildcard cert)

Each customer connects at `<orgSlug>.mcp.antatlas.dev`:

- Wildcard DNS record `*.mcp.antatlas.dev` → single load balancer
- Wildcard TLS cert via Let's Encrypt **DNS-01 challenge** (HTTP-01 cannot issue wildcards) — auto-renewed
- Subdomain → `orgId` resolution cached in Redis on cluster boot; refresh on org/PAT mutations
- Reserved subdomain list blocks: `admin`, `www`, `api`, `mcp`, `app`, `dashboard`, `status`, `docs`, `root`, `postmaster`, `support`, `help`, `mail`, `staging`, `dev`

Customer experience: `acme.mcp.antatlas.dev` — feels like their server. Operationally: one stateless cluster behind one load balancer.

### Five isolation primitives (all customers, every tier)

| Primitive | Mechanism | Defends against |
|---|---|---|
| **Subdomain identity** | `<orgSlug>.mcp.antatlas.dev` resolves to orgId | Wrong-tenant routing |
| **PAT auth** | Bearer token, hashed in DB, scoped + revocable | Unauth access |
| **Postgres Row-Level Security (RLS)** | Per-table policy `USING (org_id = current_setting('app.org_id')::uuid)`; MCP sets the GUC per request | App-layer orgId leak — DB rejects the query even if app forgets the filter (defense-in-depth above [[feedback_multi_tenancy_invariants]]) |
| **Per-org Redis cache namespace** | All cache keys prefixed `mcp:org:<orgId>:*` | Cross-tenant cache pollution + cache-key collisions |
| **Per-org rate limits + per-org metrics + per-org logs** | Token bucket per org in Redis; structured log tag; McpUsageEvent per row | One customer's burst degrading others; cross-tenant log noise |

These primitives apply to **every customer at every tier**. Pilot customer gets the same isolation guarantees as the eventual Enterprise customer.

### Tier-based deployment isolation (upgrade path)

| Tier | Deployment topology | Marginal AntAtlas cost | When triggered |
|---|---|---|---|
| **Team ($390)** | Shared stateless cluster (2-3 pods autoscaled) + per-org subdomain + 5 isolation primitives | ~$0 marginal per customer | Default for all pilot + paid Team |
| **Business ($1,490)** | Above + priority lane: dedicated rate-limit budget, cache eviction priority, optional larger cache slot, dedicated PG connection pool slice | ~$5-10/mo per customer | On request, or auto at tier purchase |
| **Enterprise ($4,500+)** | Dedicated MCP pod for this customer (own process, own PG connection pool, optional dedicated subdomain cert + regional pinning) | ~$30-80/mo per customer | On request; most don't need it |
| **Enterprise + self-host** | Customer runs the MCP container in their own VPC; points at AntAtlas API via PAT (read-only by design — no DB access required from customer side) | $0 to AntAtlas (customer pays infra) | Restricted-network Enterprises |

**The code is one codebase.** Tier just changes deployment topology. Single MCP image, configured to run in any of the four modes.

### What we deliberately do NOT do at pilot scale

- **Per-customer process / container.** 5 dedicated containers idle = 5 idle costs paid 24/7, 5× PG connection pool pressure, cold-start latency on Fly Machines or scale-to-zero. The shared cluster model is operationally trivial and provides the same customer experience.
- **Per-customer database / schema.** PG RLS is sufficient isolation at <500 customers. Schema-per-tenant becomes attractive only when migrations are too slow on the shared schema (years away).
- **Per-customer encryption keys.** Customer data is already encrypted-at-rest via `ENCRYPTION_KEY` (single org-wide key per [[feedback_security_boundaries]] / CLAUDE.md). Per-customer KMS is an Enterprise upsell, not a pilot baseline.

## Architecture diagram (data flow)

```
┌─────────────────────────────────────────────────────────────────────────┐
│ Customer's developer machine                                             │
│                                                                          │
│  ┌─────────────┐     ┌────────────────┐     ┌──────────────────────┐   │
│  │ Claude Code │     │ Cursor         │     │ Other MCP client     │   │
│  │ (stdio MCP) │     │ (HTTP/SSE MCP) │     │ (Windsurf, Continue) │   │
│  └──────┬──────┘     └────────┬───────┘     └──────────┬───────────┘   │
└─────────┼─────────────────────┼─────────────────────────┼───────────────┘
          │ JSON-RPC over       │ HTTP/SSE                │
          │ stdio or HTTP       │                         │
          ▼                     ▼                         ▼
┌─────────────────────────────────────────────────────────────────────────┐
│ AntAtlas MCP Server  (packages/mcp,  process: antatlas-mcp)              │
│                                                                          │
│  ┌────────────────┐  ┌──────────────────┐  ┌─────────────────────────┐ │
│  │ Transport      │  │ Auth (PAT) +     │  │ Rate limit / quotas     │ │
│  │ stdio + HTTP/  │→ │ orgContext       │→ │ per-org per-tool        │ │
│  │ SSE adapters   │  │ middleware       │  │ Redis-backed            │ │
│  └────────────────┘  └──────────────────┘  └────────────┬────────────┘ │
│                                                          │              │
│                       ┌──────────────────────────────────┴────────────┐ │
│                       │ MCP tool router (per-tool handler)            │ │
│                       │                                                │ │
│                       │  search_docs   get_doc        check_doc_      │ │
│                       │                                freshness      │ │
│                       │  find_docs_   find_code_    get_proposals    │ │
│                       │  for_code     for_docs                       │ │
│                       │                                                │ │
│                       │  get_spec     get_architecture                 │ │
│                       └──────────┬───────────────────────┬─────────────┘ │
│                                  │                       │               │
│       ┌──────────────────────────┘                       │               │
│       │                                                  │               │
│       ▼                                                  ▼               │
│  ┌──────────────────────────┐               ┌─────────────────────────┐ │
│  │ Search engine            │               │ Telemetry recorder      │ │
│  │ - Postgres FTS (MVP)     │               │ - tokens-returned       │ │
│  │ - pgvector (Phase 2)     │               │ - tool latency          │ │
│  │ - reranker (Phase 3)     │               │ - per-org usage         │ │
│  └────────────┬─────────────┘               └────────────┬────────────┘ │
└───────────────┼──────────────────────────────────────────┼──────────────┘
                │                                          │
                ▼                                          ▼
        ┌────────────────────┐                  ┌──────────────────────┐
        │ Postgres (shared)  │                  │ McpUsageEvent table  │
        │ - DocSource        │                  │ - orgId              │
        │ - DocCodeMatch     │                  │ - tool name          │
        │ - DocFreshnessState│                  │ - tokens returned    │
        │ - ServiceNode      │                  │ - latency_ms         │
        │ - Spec             │                  │ - resultCount        │
        │ - Repository       │                  │ - error              │
        └────────────────────┘                  └──────────────────────┘
```

## Tools exposed (MVP → full set)

### MVP (must ship in Pre-flight)

| Tool | What it does | Why |
|---|---|---|
| `search_docs(query, repoContext?)` | Returns top N doc snippets ranked by FTS relevance × freshness. Each result includes title, snippet, freshness state, source URL. | Headline token-saver. Replaces "dump entire doc into prompt". |
| `get_doc(docId, sections?)` | Fetch full doc or specific sections. Includes freshness state + last-updated. | When AI needs the full content after a search. Sections-only return reduces tokens further. |
| `check_doc_freshness(docId)` | Returns: `fresh` / `drifting` / `stale` / `breaking` + pending proposals. | The freshness gate. AI consults this before following doc instructions. |

### Phase 2 (post-pilot)

| Tool | What it does |
|---|---|
| `find_docs_for_code(filePath, function?)` | Given a code location, what docs describe it? Uses existing `DocCodeMatch` data. |
| `find_code_for_docs(docId)` | Inverse: what code does this doc describe? |
| `get_spec(name)` | Fetch spec (OpenAPI, protobuf) by name. |
| `get_architecture(scope)` | Architecture map for a service or area. |
| `get_pending_proposals(filter)` | List pending doc-update proposals so AI knows what's about to change. |

### Tools NOT in scope (deliberately)

- **No write tools.** No `create_doc`, no `update_doc`, no `approve_proposal`. Write through the dashboard, never through the MCP. Reasoning: hostile-prompt isolation ([[feedback_security_boundaries]]) — an AI agent acting on a malicious user prompt must NEVER be able to mutate AntAtlas state.
- **No LLM-on-MCP-side.** No `summarize`, no `answer_question`. The MCP returns facts; the customer's AI does the reasoning. Avoids cost surprises + simplifies trust model.

## Auth model

**Per-org Personal Access Tokens (PATs), accessed via per-customer subdomain.**

- Customer connects to `<orgSlug>.mcp.antatlas.dev`. Subdomain resolves to `orgId` via cached lookup (see Per-customer privacy section).
- Owner creates a PAT in the dashboard: scope = `mcp:read`, optional expiry, optional repo-allowlist.
- Token format: `aamcp_<8-char prefix>_<32-char secret>` (prefix lets the dashboard show "the token starting with aamcp_a1b2c3d4 was used 2 min ago" without exposing the secret).
- Customer's developer pastes the token into their MCP client config (Cursor `mcp.json`, Claude Code `~/.claude/config.json`, etc.).
- Server validates: subdomain orgId matches token orgId (mismatch = 401 with audit log entry — cross-tenant attempt), token alive, not revoked, scope sufficient, rate limit not exceeded.
- Decorates request with `orgId` via the same `orgContext` pattern as the REST API.
- **Sets Postgres GUC for the request**: `SET LOCAL app.org_id = '<uuid>'` — this is what activates RLS. Every Prisma query in the request lifetime is now DB-enforced to the org.
- Token revocation: instant via dashboard. Hashed-stored in DB (never plain text); compare via constant-time hash.
- Subdomain/token mismatch is logged as a security event — a common probe pattern by attackers.

OAuth 2.1 (MCP-spec-compliant) is the right Phase 2 evolution but PATs ship in days, not weeks, and match what every dev tool already supports.

## Multi-tenancy

Every query carries `orgId`. Same invariants as REST API per [[feedback_multi_tenancy_invariants]], **plus PG-level enforcement via RLS** (the MCP server is the forcing function for rolling RLS out, tracked separately in [[ATL-022-story-postgres-rls-rollout]]):

- Every Prisma call filters on `orgId` (app-level)
- PG RLS policy enforces the same filter at DB level (defense in depth — even if app forgets the filter, DB rejects)
- Every log line includes `orgId`
- Two-org tests in the test suite (per [[feedback_test_strategy]]) verify BOTH layers (app-level AND RLS)
- No "global" MCP tool — even if a tool returns "all docs", it means "all docs in the requesting org"
- Subdomain → orgId resolution is the FIRST step on every request — fail-closed if the subdomain isn't known

## Search strategy (the most expensive decision)

**MVP: Postgres full-text search.**
- Add `GIN(to_tsvector('english', body))` index on doc bodies
- `search_docs` runs `SELECT ... ORDER BY ts_rank_cd(...) * freshness_weight DESC LIMIT 10`
- Cheap, no new infra, good enough for "find the auth flow doc" queries

**Phase 2: pgvector + embeddings.**
- Compute embeddings during ingest (one Anthropic embeddings call per doc on create/update — accounted for in [[feedback_llm_cost_discipline]])
- Add `vector(1024)` column, IVFFlat or HNSW index
- Hybrid query: FTS for keyword matches, vector for semantic, reranker combines
- Migration risk: backfilling embeddings for existing docs = a [[feedback_async_job_correctness|bounded fan-out job]], not a migration

**Phase 3: external reranker (e.g., Cohere Rerank).**
- Only if pgvector + FTS underperforms on actual customer queries (measured, not assumed)

## Rate limits + quotas

- **Per-org per-tool**: default 1000 req/hour, configurable per tier (Team / Business / Enterprise from [[project_pilot_pricing_2026_05]]) — _Projected — run [[ATL-069-story-mcp-load-test-harness|ATL-069]] (`pnpm load-test`) to verify enforcement. Last measured: —_
- **Per-token**: same as per-org, plus token-level kill switch
- **Per-tool cost weight**: `search_docs` and `get_doc` are cheap (DB hits); future LLM-touching tools (none in MVP) would carry higher cost weight
- **Backpressure**: 429 with `Retry-After` header. MCP clients are expected to honor this.

## Observability + telemetry

Every MCP request logs (per [[feedback_observability_baseline]]):
- `requestId`, `orgId`, `tokenPrefix`, `tool`, `latencyMs`, `resultCount`, `tokensReturned`, `error?`

New table: `McpUsageEvent` — append-only, aggregates per-day per-org per-tool for the dashboard ("you saved $X tokens this month").

Per-tool error rate gauge — a broken tool kills AI trust instantly; alert on >1% error rate.

## Caching

Redis cache on the result of `search_docs` keyed by `mcp:org:<orgId>:search:<queryHash>:<corpusVersion>`. Doc corpus version bumps on any doc update. TTL: 5 minutes.

**Per-org cache namespace** is non-negotiable: `mcp:org:<orgId>:*` prefix on every key. This prevents:
- Accidental cross-tenant cache hits (impossible by construction)
- One customer's bulk query evicting another's hot cache (per-org eviction policy possible if Redis configured for it)
- Operational debugging (`KEYS mcp:org:<orgId>:*` shows just that customer's cache footprint)

AI agents repeat queries during a coding session — cache hit ratio drives both cost (DB load) and latency (sub-100ms feels native, sub-1s feels acceptable). Expected hit rate: 60-80% for active coding sessions. _Projected — run [[ATL-069-story-mcp-load-test-harness|ATL-069]] (`pnpm load-test`, cache-hit script) to verify against Zipf-distributed traffic. Last measured: —_

## Hostile prompt handling

Inputs to MCP tools come from AI agents that are themselves processing untrusted user input. Therefore:
- Treat all string inputs as untrusted (no SQL injection via search query — use parameterized queries always)
- No path-traversal in `get_doc(docId)` — `docId` is a UUID, validate as such
- No SSRF in any tool — server never fetches arbitrary URLs based on input
- Snippet output is escaped if it ever flows back into HTML rendering (it doesn't today; future dashboard preview would need this)
- Rate-limit aggressively on auth failures (slow down credential stuffing)

## Deployment

- New service `antatlas-mcp` on the same infra as `antatlas-api` (Railway / Render / Fly)
- Wildcard DNS `*.mcp.antatlas.dev` → load balancer → MCP cluster (2-3 pods at pilot, autoscaled)
- Stateless pods: any pod can serve any subdomain
- Same Postgres + Redis as `api` and `worker`
- Separate process boundary for security and scaling
- Health check `/healthz` reports: DB connectivity, Redis connectivity, subdomain-resolution cache size, last-successful-search timestamp

## Capacity planning (honest math)

| Scale | Daily MCP calls | Peak concurrent | Cluster | Postgres | Redis | Monthly cost (compute) |
|---|---|---|---|---|---|---|
| **5 customers, ~20 devs each (pilot)** | ~5,000 | ~100-200 | 1× small pod (256MB, 1vCPU) | existing + ~50MB working set | existing + ~10MB | ~$5-10 |
| **50 customers, ~20 devs each** | ~50,000 | ~1,000-2,000 | 2-3× pods autoscaled | read replica recommended | same instance, sharded by org-hash if needed | ~$50-100 |
| **200 customers** | ~200,000 | ~5,000-10,000 | 5-10× pods autoscaled | multi-replica + per-org connection pool slice | dedicated cluster | ~$300-500 |

_Numbers above are **Projected** — derived from system-design math, not measurement. Run [[ATL-069-story-mcp-load-test-harness|ATL-069]] (`cd packages/mcp && pnpm load-test`) to verify the SSE concurrent-connection ceiling per pod. Last measured: —_

**Per-call infrastructure cost: <$0.0001 at any scale.** Anthropic-tokens-saved-per-call value: >$0.01 even at MVP snippet quality. Unit economics positive from call #1. _Projected — run [[ATL-067-story-mcp-token-savings-measurement|ATL-067]] (`pnpm --filter @antatlas/api savings-report`) to verify against real 7-day dogfood data. Last measured: —_

## What deliberately scales sublinearly with customer count

- **Search infrastructure cost**: shared across all orgs (one Postgres, one Redis)
- **Embedding cost**: per-doc one-time during ingest, not per-query
- **Per-org operational cost**: zero marginal — adding an org doesn't add a process; only adds a subdomain DNS record (or zero if wildcard) and an `orgSlug` cache entry

What scales linearly: storage (per-doc embeddings), DB query load, SSE connection count (one per active dev). All addressable with standard PG scaling (read replicas, per-org connection pool slices) at the right scale, not before.

## SSE connection management (the load shape most people miss)

MCP over HTTP/SSE means **long-lived connections**. At 200 customers with 1,000 active devs, you have 1,000+ open connections per pod, not 1,000 requests/sec. This changes the failure mode:

- Tune `keepalive` aggressively (idle close after 5 min — clients reconnect transparently)
- Set per-pod max-connection limit (e.g., 500) — exceeding triggers autoscale, not 503. _Projected — run [[ATL-069-story-mcp-load-test-harness|ATL-069]] (`pnpm load-test`, sse-connections script) to verify Fastify-level capacity. Last measured: —_
- Plan for periodic reconnects (rolling deploys, pod restarts) — clients must handle reconnect gracefully (MCP SDK does this; verify)
- Per-org connection limit (e.g., 100 — prevents one customer from monopolizing a pod)

## Non-goals for v1

- No GraphQL transport (MCP standard is JSON-RPC over stdio or HTTP/SSE — match it)
- No "AI chat" UI in the dashboard (MCP is for customer-side AI; AntAtlas-side AI is a separate product)
- No real-time bidirectional events (the MCP spec allows server-initiated notifications; not needed for the read-only tool set)
- No file-system mirror (some MCP servers expose virtual files; we expose tools instead — better for token efficiency)

## Pricing implications

Per [[project_pricing_investigation_2026_06]] §6, MCP is one of three platform-earning features that justify the trajectory $390 → $990 Team. Specifically: MCP usage is metered (`McpUsageEvent` table), and tier limits on monthly MCP calls become a natural upsell lever. Don't expose hard limits in the MVP — measure first, price later, per the "platform-earned-not-declared" rule in that memory.

## Open architectural questions (decide before shipping)

1. **Search-engine choice (MVP)**: Postgres FTS confirmed for MVP. Backfill plan if we add pgvector later: bulk-embed all existing docs as a single bounded-fan-out job. Capture as ADR when implementation starts.
2. **PAT vs OAuth**: PAT confirmed for MVP. OAuth 2.1 as Phase 2 once we have an MCP-spec-OAuth-supporting client base. Capture as ADR.
3. **Snippet length**: how many tokens per `search_docs` result? Default 300, capped at 800. Make per-call configurable. Tunable lever for cost-vs-quality.
4. **Doc-corpus visibility scope**: can a customer scope a PAT to specific repos/spaces? MVP: org-wide. Phase 2: repo/space allowlist on PAT.

## Linked

- [[project_mcp_connections_diagram]] — how MCP fits with existing apps (separate memory)
- [[feedback_multi_tenancy_invariants]] — orgId discipline applies fully
- [[feedback_security_boundaries]] — hostile-prompt handling, PAT storage, no write tools
- [[feedback_type_safety_boundaries]] — Zod schemas for every MCP tool input/output
- [[feedback_observability_baseline]] — McpUsageEvent telemetry
- [[feedback_async_job_correctness]] — embedding backfill jobs follow the rules
- [[feedback_llm_cost_discipline]] — no LLM in MCP server side; embeddings during ingest only
- [[project_pricing_investigation_2026_06]] — MCP as $390→$990 pricing unlock
- [[project_impact_feature_system_design]] — trust-gate precedent (docBodyToLLM consent applies here too)
