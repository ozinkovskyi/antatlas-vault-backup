---
id: ATL-020
type: story
status: done
priority: p2
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-08
completed: 2026-06-08
target: 2026-06-20
estimate: S
---

> **2026-06-08 close note** — Shipped on `feat/mcp-implementation` in 3 commits (`a63af34` + `a0676c0` + `baf5f5c`).
>
> **Commit 1** — DocCorpusVersion table (monotonic per-org Int4 version + bumped_at + RLS Phase 1a) + `bumpCorpusVersion` helper (atomic INSERT...ON CONFLICT DO UPDATE RETURNING) + `getCorpusVersion` reader.
>
> **Commit 2** — Worker publisher: `publishCorpusBump` (best-effort to `mcp:corpus-version` channel) + `persistDocFreshnessFromDecision.onTransitionCommitted` hook fires the bump+publish from `computeFreshness.ts` AFTER the transaction commits. **Semantic choice**: bump ONLY on actual state transition (mirrors the transition-row write at persistDocFreshness.ts:149), NOT on every upsert — bumping every refresh tick would invalidate the entire org's MCP cache every ~5min even when no content changed. Doc-update proposal apply path (`writeProposalDraftToConfluence:300`) is transitively covered since it already enqueues a `computeFreshness` recompute after `status: "applied"` — added a one-line comment documenting the transitive coverage so future readers don't add a redundant publish call.
>
> **Commit 3** — MCP subscriber + in-memory `Map<orgId, number>` (monotonic — out-of-order pub/sub deliveries can't regress) + dedicated ioredis subscriber client (ioredis can't issue normal commands while in subscriber mode). Replaced `CORPUS_VERSION_PLACEHOLDER = "v0"` with `await getCachedCorpusVersion(prisma, orgId)` at all 7 callsites across `routes/tools.ts` + `routes/capabilities.ts`. Subscriber boot wired in `index.ts` (NOT `buildServer`) so `buildServer()` tests stay hermetic.
>
> Tests: 30 new (3 unit + integration self-skip + 7 shared callback hook tests + 4 publisher + 5 worker-side bump+publish wiring + 7 cache + 6 subscriber + 1 route corpusVersion-in-key pin). Full worker 876/876 · mcp 122/122. Migration NOT auto-applied — user runs `npx prisma migrate deploy`.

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
