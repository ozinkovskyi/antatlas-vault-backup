---
name: antatlas-mcp-app-connections-boundaries
description: "How the MCP server connects to api/worker/app/shared/customer-AI-clients. Shared resources, ownership boundaries, data flow per request. Paired with project_mcp_server_system_design."
metadata: 
  node_type: memory
  type: project
  originSessionId: 413e17be-856c-4825-a2b1-c9f55c77c390
---

# AntAtlas MCP — App Connections & Boundaries

Companion to [[project_mcp_server_system_design]]. That memory covers the internal design of the MCP server itself; this one covers how it integrates with the rest of AntAtlas and the customer's AI tooling.

## The four AntAtlas runtime processes (post-MCP)

```
┌──────────────────────────────────────────────────────────────────────────┐
│ AntAtlas-API monorepo (antatlas-api/)                                     │
│                                                                           │
│  ┌─────────────────────┐  ┌─────────────────────┐  ┌──────────────────┐ │
│  │ packages/api        │  │ packages/worker     │  │ packages/mcp     │ │
│  │ (Fastify, REST)     │  │ (BullMQ consumer)   │  │ (HTTP/SSE +stdio)│ │
│  │ Port: 3001          │  │ No port (worker)    │  │ Port: 3002       │ │
│  └──────────┬──────────┘  └──────────┬──────────┘  └─────────┬────────┘ │
│             │                        │                        │          │
│             └──────────────┬─────────┴────────────────────────┘          │
│                            │                                              │
│                ┌───────────▼───────────┐                                  │
│                │ packages/shared       │                                  │
│                │ - Prisma client       │                                  │
│                │ - Zod schemas         │                                  │
│                │ - Business logic      │                                  │
│                │   (matching,          │                                  │
│                │    freshness,         │                                  │
│                │    drafter utils)     │                                  │
│                │ - Constants           │                                  │
│                └───────────────────────┘                                  │
└──────────────────────────────────────────────────────────────────────────┘
                            │
                            ▼
                ┌───────────────────────┐
                │ Shared data plane     │
                │ - Postgres (Prisma)   │
                │ - Redis (BullMQ +     │
                │   MCP query cache)    │
                └───────────────────────┘
                            ▲
                            │
┌───────────────────────────┴──────────────────────────────────────────────┐
│ antatlas-app (React dashboard, port 8080)                                 │
│ Talks to: packages/api only (REST + Clerk session)                        │
│ Does NOT talk to: worker (jobs are server-initiated)                      │
│ Does NOT talk to: mcp (mcp is for customer AI tools, not the dashboard)  │
└──────────────────────────────────────────────────────────────────────────┘
```

## Per-request data flow comparison

### Dashboard user opens a doc

```
Browser ──REST GET──> api (Clerk session + orgContext) ──> Postgres
                                                  ↑
                                       (no worker, no mcp involvement)
```

### Customer's AI tool searches docs via MCP

```
Cursor/Claude Code
      │  https://acme.mcp.antatlas.dev   ← per-customer subdomain
      ▼
[Wildcard DNS *.mcp.antatlas.dev]
      │
      ▼
[Load Balancer]
      │
      ▼
[MCP Pod N — stateless, autoscaled]
      │
      ├──> Resolve subdomain → orgId (Redis cache, refresh on org mutation)
      │      unknown subdomain → 404 (fail-closed)
      │
      ├──> PAT auth (Bearer header)
      │      validate prefix, hash, scope, expiry, revocation
      │      verify token.orgId == subdomain.orgId  ← cross-tenant probe detection
      │      mismatch → 401 + audit log
      │
      ├──> Per-org rate limit check (Redis token bucket, key mcp:rl:<orgId>)
      │      exceeded → 429 with Retry-After
      │
      ├──> Postgres SET LOCAL app.org_id = '<uuid>'  ← activates RLS
      │
      ├──> Redis cache lookup: mcp:org:<orgId>:search:<queryHash>:<corpusVersion>
      │      cache hit → return
      │      cache miss → continue
      │
      └──> Postgres FTS query
              │  (RLS enforces orgId at DB level even if app forgets)
              ▼
        results + freshness join
              │
              ▼
        McpUsageEvent insert (per-org)
              │
              ▼
        SSE response chunks back to AI tool
```

### Webhook → docs update → MCP cache invalidation

```
GitHub webhook ──> api (sig verify) ──> jobs queue ──> worker chain
                                                          │
                                            (5-stage chain runs)
                                                          │
                                                          ▼
                                              Postgres update (DocFreshnessState)
                                                          │
                                                          ▼
                                          publish "corpus-version-bump" to Redis pub/sub
                                                          │
                                                          ▼
                                          mcp listens, bumps docCorpusVersion
                                                          │
                                                          ▼
                                          next MCP search → cache miss → fresh results
```

## Shared resources & ownership

| Resource | Owner | Read | Write | Notes |
|---|---|---|---|---|
| Postgres `Organization`, `User` | api | api, worker, mcp | api | Identity surface |
| Postgres `DocSource`, `DocCodeMatch`, `DocFreshnessState` | worker | api, worker, mcp | worker | Worker chain is the only writer |
| Postgres `Repository`, `ConfluenceSpace` | api | api, worker, mcp | api | Customer onboarding writes |
| Postgres `DocUpdateProposal` | worker | api, worker, mcp | worker (create), api (state transitions on approve/reject) | Dual writer — guarded by status field |
| Postgres `McpUsageEvent` (NEW) | mcp | api (dashboard reads), mcp | mcp | Append-only |
| Postgres `PersonalAccessToken` (NEW) | api | api, mcp | api | api owns CRUD; mcp validates |
| Redis BullMQ queues | worker | worker | api (enqueue), worker (consume) | Job chain |
| Redis MCP query cache | mcp | mcp | mcp | TTL 5min; isolated keyspace `mcp:*` |
| Redis pub/sub channel `corpus-version` | worker (publisher), mcp (subscriber) | mcp | worker | Cache invalidation |

## What the MCP server can do that the API cannot

- Long-lived SSE connections (REST API is request/response)
- PAT-scoped tool access (REST API uses Clerk session)
- Per-tool quotas distinct from per-route limits
- Server-initiated events (MCP supports streaming + notifications — used in Phase 2)

## What the API can do that the MCP server cannot

- Mutations (create proposals, approve, settings, webhooks) — deliberately not on MCP
- Clerk session-based user context (MCP is machine-to-machine)
- Dashboard-specific endpoints (page-load shaped responses, not tool-shaped)
- Webhook receivers (signature verification model is API's domain)

## Auth flow per surface

| Surface | Mechanism | Audience |
|---|---|---|
| antatlas-app → api | Clerk JWT session cookie | Browser user |
| GitHub/Confluence webhook → api | HMAC signature verification | Server-to-server, untrusted source |
| antatlas-mcp → Customer AI tool | PAT (Bearer header) | Customer's dev machine / hosted AI |
| api → Anthropic / GitHub / Confluence (outbound) | Encrypted OAuth tokens from DB | AntAtlas as the client |
| worker → Anthropic | Same encrypted token approach | Same |
| mcp → Anthropic | NONE in MVP (no LLM in MCP) | n/a |

## What MUST be the same across api + worker + mcp

- **Prisma client version** (shared package; mismatched clients = runtime errors)
- **orgContext-style middleware** (different transports, same orgId-extraction discipline)
- **Multi-tenancy invariants** ([[feedback_multi_tenancy_invariants]] — every Prisma call is orgId-scoped)
- **Postgres RLS** ([[ATL-022-story-postgres-rls-rollout]]) — every process sets `app.org_id` GUC per request; same policies enforce on every connection regardless of which process opened it
- **Error taxonomy** (`AppError` subclasses in `packages/shared/src/errors.ts`)
- **Structured logging** (pino, same field names, see [[feedback_observability_baseline]])
- **Zod schemas at boundaries** (job payloads, MCP tool inputs, API request bodies — all in `packages/shared/src/schemas/`)
- **Audit logging** (`OrgAuditEvent` — PAT create/revoke, cross-subdomain PAT use, RLS denial events all logged)

## What can deliberately diverge

- **HTTP framework**: api uses Fastify; mcp may use Hono or native http if MCP SDK fits better. Don't force one because of consistency theater — pick what makes MCP shipping fastest.
- **Per-process metrics**: api has request-by-route counters; mcp has tool-call counters. Same telemetry backbone, different fields.
- **Caching strategy**: api caches little (writes-mostly); mcp caches heavily (read-mostly).

## Where the customer's AI tool config lives (their side)

Each customer gets their own subdomain — the dashboard generates ready-to-paste snippets per AI tool:

```jsonc
// Claude Code: ~/.claude/config.json   (customer "acme")
{
  "mcpServers": {
    "antatlas": {
      "url": "https://acme.mcp.antatlas.dev",
      "headers": { "Authorization": "Bearer aamcp_a1b2c3d4_..." }
    }
  }
}

// Cursor: .cursor/mcp.json (per-project) or global   (customer "globex")
{
  "mcpServers": {
    "antatlas": {
      "transport": "http",
      "url": "https://globex.mcp.antatlas.dev",
      "auth": { "type": "bearer", "token": "aamcp_..." }
    }
  }
}
```

Subdomain identifies the org; PAT identifies the user within that org; the two MUST agree (cross-subdomain PAT use is a 401 + audit event). Customer pastes once, never thinks about it again. Bad UX here = nobody uses the MCP = the wedge fails.

## Process boundary rationale (in one paragraph)

Three processes share one monorepo and one database. `api` is the write-path and dashboard backend (Clerk-auth, REST). `worker` is the async compute (BullMQ-driven, no inbound network). `mcp` is the read-path for AI tools (PAT-auth, HTTP/SSE). They share `packages/shared` so business logic, schemas, and types stay singular. They share Postgres so there's one source of truth for doc state. They share Redis so BullMQ and MCP cache can coexist (separate keyspaces). The split exists not because microservices are fashionable but because the three workloads have genuinely different concerns: write-vs-async-vs-read, REST-vs-jobs-vs-MCP, session-vs-none-vs-PAT, dashboard-latency-vs-throughput-vs-AI-latency. Collapse them and one workload's spike degrades the others; preserve the split and they scale independently.

> **Package-location decision captured in ADR-005** (`antatlas-api/tasks/adr-005-mcp-package-location.md`, written 2026-06-07).

## Linked

- [[project_mcp_server_system_design]] (internal MCP design)
- [[project_engine_redesign_diagrams]] (existing architecture: webhook-first / event-log / spec-first — MCP is the read companion)
- [[ref_backend]] (current api + worker reference)
- [[ref_frontend]] (current app reference)
- [[feedback_solid]] (process separation = SRP at the deployment level; DRY via `packages/shared`)
