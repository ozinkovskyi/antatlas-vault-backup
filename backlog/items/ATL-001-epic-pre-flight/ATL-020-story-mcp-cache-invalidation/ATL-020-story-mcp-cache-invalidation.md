---
id: ATL-020
type: story
status: todo
priority: p2
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
target: 2026-06-20
estimate: S
---

# ATL-020 — MCP Cache Invalidation (Redis pub/sub on corpus-version bump)

## Why

`search_docs` caches results for 5min — fine for hot queries, but stale results after a doc update destroy trust. Worker must publish corpus-version bumps; MCP must invalidate accordingly.

Source: [[project_mcp_server_system_design]] §Caching, [[project_mcp_connections_diagram]] (cache invalidation flow).

## Definition of Done

- [ ] `DocCorpusVersion` Prisma model (`orgId`, `version` int, `bumpedAt`) — one row per org, incremented on any DocSource/DocFreshnessState write
- [ ] Worker chain bumps version after every DocFreshnessState transition (in `computeFreshness` job) and after every doc-update proposal application
- [ ] Worker publishes `mcp:corpus-version` Redis channel after bump: `{ orgId, version }`
- [ ] MCP subscribes to channel, updates in-memory `Map<orgId, version>` (refresh from DB on miss)
- [ ] `search_docs` cache key includes `corpusVersion` — bump = automatic miss
- [ ] Failure mode: if pub/sub message is lost, cache TTL (5min) is the safety net — never serve stale results indefinitely

## Notes

- Avoid the "invalidate everything" anti-pattern — version-keyed cache is naturally self-cleaning as new keys replace old.
- For Phase 2 (multi-region), Redis pub/sub may need replacement with NATS or similar; flag in implementation but don't pre-build.

## Linked

- ADR-005 (`antatlas-api/tasks/adr-005-mcp-package-location.md`) — package location decision (subscriber lives in `packages/mcp`, publisher in `packages/worker`)
- [[project_mcp_server_system_design]]
- [[project_mcp_connections_diagram]]
- [[feedback_async_job_correctness]]
- Epic: [[ATL-001-epic-pre-flight]]
