---
sprint: mcp-implementation
epic: ATL-001
window: 2026-06-08 to 2026-06-29
status: active
created: 2026-06-08
updated: 2026-06-08
branch: feat/mcp-implementation
---

# Sprint: MCP Implementation (Jun 8 – Jun 29, 2026)

Focused engineering push within the [[pre-flight-2026-06-01_2026-06-21|Pre-flight sprint]] to ship the AntAtlas MCP server end-to-end. **Multi-session work; not completable in a single Claude session.**

Branch: `feat/mcp-implementation`.

## Goal

Ship `packages/mcp` as a working, tested, deployment-ready service:
- Customer connects at `<orgSlug>.mcp.antatlas.dev` with a PAT
- Three tools available: `search_docs`, `get_doc`, `check_doc_freshness`
- Response envelope locked-at-MVP (forward-compat)
- PG read-replica routing wired (deploy-deferred)
- Customer rule artifacts shipped for Cursor / Claude Code / Cline / Windsurf
- Empirical token-savings measurement on a real codebase
- All flows covered by tests + load tests verify capacity claims

## Definition of "ready to ship"

- [ ] All 14 stories below moved to `done`
- [ ] Full test suite green (shared + api + worker + mcp + load tests)
- [ ] Manual end-to-end smoke: PAT created in dashboard → pasted into Claude Code → `search_docs` returns ranked snippets with freshness state → AI rule fires on stale doc → behavior change observed
- [ ] Token-savings measurement chart in `docs/mcp/methodology/`
- [ ] PR ready to merge into `main` after review

## Stories in scope

### Phase 1 — Foundation (must ship first)

| ID | Title | Priority | Estimate |
|---|---|---|---|
| [[ATL-022-story-postgres-rls-rollout\|ATL-022]] | Postgres RLS rollout (MCP-relevant tables) | p1 | M |
| [[ATL-017-story-mcp-package-scaffold\|ATL-017]] | Scaffold `packages/mcp` (+ ATL-068 read-replica routing integrated) | p1 | M |
| [[ATL-068-story-mcp-pg-read-replica-prep\|ATL-068]] | PG read-replica routing prep (integrated with ATL-017) | p2 | S |

### Phase 2 — Auth + Forward-compat contracts

| ID | Title | Priority | Estimate |
|---|---|---|---|
| [[ATL-018-story-mcp-pat-auth\|ATL-018]] | PAT auth + subdomain routing | p1 | M |
| [[ATL-064-story-mcp-response-envelope-contract\|ATL-064]] | Response envelope contract (lock-at-MVP, chain-health surface) | p1 | S |
| [[ATL-065-story-mcp-capabilities-discovery\|ATL-065]] | `list_capabilities()` + tool name versioning convention | p1 | S |

### Phase 3 — Core tools

| ID | Title | Priority | Estimate |
|---|---|---|---|
| [[ATL-019-story-mcp-core-tools\|ATL-019]] | MCP core tools: `search_docs` / `get_doc` / `check_doc_freshness` (consumes envelope from ATL-064) | p1 | L |
| [[ATL-020-story-mcp-cache-invalidation\|ATL-020]] | Cache invalidation via Redis pub/sub | p2 | S |

### Phase 4 — Customer surface

| ID | Title | Priority | Estimate |
|---|---|---|---|
| [[ATL-021-story-mcp-customer-onboarding\|ATL-021]] | Dashboard PAT UI + config snippets + docs page | p1 | M |
| [[ATL-070-story-mcp-pat-rotation-ux\|ATL-070]] | PAT rotation UX (rotate + 7-day grace) | p2 | S |
| [[ATL-066-story-mcp-customer-rule-artifacts\|ATL-066]] | Customer AI client rule artifacts | p1 | M |

### Phase 5 — Validation

| ID | Title | Priority | Estimate |
|---|---|---|---|
| [[ATL-069-story-mcp-load-test-harness\|ATL-069]] | Load test harness (SSE + cache + rate limit) | p2 | M |
| [[ATL-067-story-mcp-token-savings-measurement\|ATL-067]] | Empirical token-savings measurement (7-day dogfood) | p1 | S |
| [[ATL-043-story-mcp-self-dogfood\|ATL-043]] | Self-MCP dogfood integration | p3 | S |

## Execution rules (per user direction)

- **One task = one commit.** Each story closes with a focused commit on `feat/mcp-implementation`.
- **Tests cover each flow thoroughly RIGHT AFTER the task.** Not deferred. Not "TODO".
- **Stop only when everything is workable, tested, and ready to ship.**
- **Plan mode** for each task before execution.

## Realistic phasing across Claude sessions

This sprint will span **5–7 focused sessions** (not one). Per-session targets:

| Session | Target | Status |
|---|---|---|
| 1 (2026-06-08 ✅) | ATL-017 scaffold + ATL-068 read-replica routing | shipped — commits `3c0707c` + `fc53ae4` |
| 2 (2026-06-08 ✅) | ATL-022 Phase 1a — RLS + permissive policies + withOrgContext helper + Fastify decorator. Phase 1b (RESTRICTIVE + ~50-file adoption) spawned to [[ATL-071-story-rls-phase-1b-restrictive\|ATL-071]] | shipped — commits `c5482a4` + `9ddba1a` |
| 3 (2026-06-08 ✅) | ATL-018 PAT auth (schema + helpers + API routes + MCP middleware) + ATL-064 response envelope + ATL-065 list_capabilities + Guard 5 lint rule | shipped — commits `7525d9e` + `c08ab43` + `f8b5975` + `b022162` + `a652a44` |
| 4 (2026-06-08 ✅) | ATL-019 — 3 core MCP tools (search_docs.v1 + get_doc.v1 + check_doc_freshness.v1) + McpUsageEvent telemetry + title FTS index + 4-tool catalog. Adapted DoD to schema reality (no body column → FTS on title; body=null in get_doc until MCP→OAuth wiring lands) | shipped — commits `a94ec25` + `d75f621` + `a2ac698` + `f5e954a` + `948b46b` |
| 5 (2026-06-08 ✅) | ATL-020 — DocCorpusVersion table + bump helper + worker publisher (transitions-only) + MCP subscriber + in-memory monotonic cache + replaced `v0` placeholder at all 7 callsites | shipped — commits `a63af34` + `a0676c0` + `baf5f5c` |
| 6 (2026-06-09 ✅ — API halves only) | ATL-021 (Owner-gate on token routes + `GET /api/v1/usage/mcp`) + ATL-070 (manual rotate endpoint + 7-day grace reaper + `mcp.pat.rotated` audit). UI halves of both stories + ATL-070's auto-rotation pipeline deferred. | shipped — commits `0fc67fc` + `1fef5b6` + `f3810ff` + `ca04258` |
| 7 (2026-06-09 ✅) | Phase 4b: ATL-021 UI half (TokensPanel + TokenCreatedDialog + McpUsagePanel) + ATL-070 UI half (Rotate button + status badges + grace-window callout). 4-tab snippets carousel + docs page + landing-page section + dashboard home widget placement deferred to Session 8. | shipped — antatlas-app `295b3e1` + `5a049d1` + `7778d1c` + `701ef8d` + `827e617` · antatlas-api hop `0f426b6` |
| 8 (2026-06-09 ✅) | Phase 4c: ATL-066 (rule artifacts) — 4 client guides (`docs/mcp/clients/{cursor,claude-code,cline,windsurf}.md`) + `BEHAVIORAL_CONTRACT.md` + `mcpClientSnippets` shared data + TokenCreatedDialog 4-tab carousel + `/dashboard/docs/mcp` page. Loom demo + 7-day dogfood + navigator landing-section + docs.antatlas.dev hosting deferred (tracked in close note). | shipped — antatlas-api `4fb96f1` · antatlas-app `f468bfb` + `f8cd4b1` + `1657d02` |
| 9 (2026-06-09 ✅) | Phase 5a: ATL-069 (load tests) — `/healthz` metrics counters (sseConnections / cacheHits / cacheMisses / cacheHitRatio) + `packages/mcp/load-test/` harness (3 k6 scripts + idempotent seed + Zipf query fixture + runner + 2 READMEs) + `docs/mcp/load-test.md` + design-doc projection markers on 3 claimed numbers. Actual harness execution + flipping projection markers to `Measured` deferred (user-action, ~30min). CI/Slack alerts deferred (no CI infra). | shipped — antatlas-api `7b80144` + `de22124` + `3353fd7` |
| 10 (2026-06-09 🟡 partial) | Phase 5b: ATL-067 measurement + ATL-043 dogfood — harness shipped (savings constants extracted to `@antatlas/shared`, `pnpm savings-report` CLI, methodology doc, dogfood-setup guide, 7-day observation log template). Calendar-bound half (actual 7-day dogfood + chart + headline pitch sentence) deferred to user-action; stories stay `status: todo` until window completes. | partial — antatlas-api `943a6eb` + `df2fb6f` |

## Exit gate

- All 14 stories `done`
- PR merged to `main`
- Token-savings chart published to docs
- One operating customer (could be self via [[ATL-043-story-mcp-self-dogfood|dogfood]]) demonstrably using all 3 tools with a paid PAT
