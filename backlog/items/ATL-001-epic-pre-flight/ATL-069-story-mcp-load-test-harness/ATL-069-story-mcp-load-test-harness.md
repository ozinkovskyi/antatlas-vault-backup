---
id: ATL-069
type: story
status: done
priority: p2
area: eng
parent: ATL-001
created: 2026-06-08
updated: 2026-06-09
completed: 2026-06-09
target: 2026-06-21
estimate: M
---

# ATL-069 — MCP load test harness: SSE connection ceiling + cache-hit ratio + per-org rate limit verification

## Why

`project_mcp_server_system_design.md:248-255` projects "5 customers / ~5,000 calls/day at pilot, 200 customers / 200k calls/day at scale" and claims sublinear cost. **These numbers are hand-waved.** Three specific scaling claims need empirical verification BEFORE the first pilot — otherwise the first time real traffic exposes the gap, the customer-visible failure is "MCP is slow / down" and trust collapses.

Three specific claims to verify:

1. **SSE concurrent connection ceiling per pod** (design says 500; reality depends on Node.js event loop + memory + LB connection limit — most managed LBs cap at 65k per backend; some at 10k).
2. **Cache hit ratio** (design says 60-80% on active coding sessions; unmeasured — could be 20% if customer query patterns are diverse).
3. **Per-org rate limit enforcement** (design says 1000 req/hr per org default; verify the Redis token bucket actually rejects at the boundary, not at +20%).

Source: Principal review on MCP architecture, 2026-06-08 §2 — scales across many repos/services question.

## Definition of Done

### Test harness

- [x] `packages/mcp/load-test/` dir contains `k6` scripts:
  - [x] `sse-connections.k6.js` — ramp from 0 → 100 → 500 → 1000 → 5000 concurrent SSE connections; measures Fastify-level connection-establishment latency + the `metrics.sseConnections` counter exposed by `/healthz`. Targets the current 503-stub SSE endpoint — what we measure today is connection-handling lane capacity. Real SSE-transport upgrade reuses the same script unchanged.
  - [x] `cache-hit.k6.js` — 50 VUs × 5min steady state with Zipf-distributed queries from `fixtures/queries.zipf.json`. Asserts `cacheHitRatio > 0.6` (lower bound of 60-80% design claim).
  - [x] `rate-limit.k6.js` — 1 org × 2000-req burst. Asserts ~1000 ±5% succeed; reports `Retry-After` percentiles from the 429 responses.
- [x] Each script seeds the test DB via Prisma (5 orgs `lt-org-0..4`, 100 docs/org with realistic Zipf-keyword titles, 1 PAT per org) — `seed.ts` is idempotent (upserts orgs; revokes prior load-test PAT before minting a fresh one). `--reset` flag drops all `lt-org-*` orgs (cascades).

### Empirical numbers locked in design docs

- [x] Design doc `project_mcp_server_system_design.md` §Capacity planning + §Rate limits + §Caching: all 3 claimed scaling numbers now marked **Projected — run ATL-069 to measure** with a `Last measured: —` line per row.
- [ ] **Deferred (user-action)**: actually run `pnpm load-test` with the dev stack up (Postgres + Redis + `pnpm dev:mcp`). ~30 min wall-clock. Once run, a small follow-up commit flips the projection markers to `Measured 2026-MM-DD: <n>`.
- [ ] Follow-up triggers (per DoD): if measured SSE-per-pod ceiling <300, file follow-up; if measured cache hit ratio <40%, file follow-up.

### Integration into CI

- [x] Load tests are NOT in the per-commit CI lane — `pnpm load-test` is the on-demand entry point in `packages/mcp/package.json`.
- [ ] **Deferred — solo-founder context, no CI infra yet**: nightly cron + Slack alerts. The story DoD explicitly allows the `~/.cache/antatlas/load-test-report.log` local-dogfood fallback in lieu of a Slack channel; runner appends there. When CI infra exists, a follow-up story wires nightly + alert thresholds.

### Documentation

- [x] `docs/mcp/load-test.md` — 6-section deep usage guide (Prereqs / How to run / What each script measures / How to interpret results / MVP vs Growth tier / Why not in CI).
- [x] `packages/mcp/load-test/README.md` — one-screen quick-start.

## Close note (2026-06-09)

Shipped in Session 9 (3 commits on `feat/mcp-implementation` in antatlas-api):

| Commit | What |
|---|---|
| `7b80144` | `packages/mcp/src/lib/metrics.ts` — sseConnections / cacheHits / cacheMisses / cacheHitRatio counters. Wired into `/mcp/sse` (open + close hooks), 3 tool handlers in `tools.ts` (after the existing `cached` boolean), and `/healthz` response (additive field — contract preserved). 5 new tests. |
| `de22124` | `packages/mcp/load-test/` — `seed.ts` (5×100×1 idempotent fixture), `fixtures/queries.zipf.json` (Zipf-weighted query corpus), 3 k6 scripts (sse-connections / cache-hit / rate-limit), `run.sh` runner, `README.md`. `pnpm load-test` + `pnpm load-test:reset` wired. |
| `3353fd7` | `docs/mcp/load-test.md` — 6-section deep usage guide. |

Design-doc updates (memory vault): `project_mcp_server_system_design.md` §Capacity planning + §Rate limits + §Caching now mark the three claimed scaling numbers (500 SSE/pod, 60-80% cache hit, 1000 req/hr) as **Projected** with a `Last measured: —` line per row.

**Deferred (NOT story-blocking):**
- Actually running `pnpm load-test` + flipping the projection markers to `Measured 2026-MM-DD: <n>`. Requires dev stack up (Postgres + Redis + `pnpm dev:mcp` + k6 installed). ~30 min wall-clock; a tiny follow-up commit captures the numbers.
- CI integration (nightly cron + Slack alerts). Solo-founder context; no CI infra yet. Story DoD explicitly allows the `~/.cache/antatlas/load-test-report.log` local-dogfood fallback.

Tests: 5 new (4 metrics unit + 1 health route extension). Full MCP suite 127/127 (baseline 122 + 5 new). antatlas-app untouched this session.

The harness deliberately targets today's 503-stub SSE endpoint — what we measure now is Fastify-level connection-handling lane capacity. When real SSE-transport lands in a future story, the same 3 scripts measure sustained streaming with no harness change.

## Notes

- This is a `p2` story because it's verification, not feature work. It can land same week as ATL-019 if a developer is available; otherwise it's a pre-pilot blocker (must pass before opening the pilot).
- The point is NOT to over-optimize before launch. The point is to KNOW the limits before a customer finds them. "We measured 350 connections per pod, autoscale at 280" is FINE — far better than "we claimed 500 and hit a wall at 200 in week 2."
- Reuse `cc_app + todo-api + acme-api-gateway` synthetic doc corpus from [[ATL-067-story-mcp-token-savings-measurement]] if the storage shape matches.

## Linked

- [[project_mcp_server_system_design]] §Capacity planning, §SSE connection management
- [[ATL-017-story-mcp-package-scaffold]] (the SSE keepalive + per-pod cap config this story validates)
- [[ATL-019-story-mcp-core-tools]] (the cache + rate-limit logic this story validates)
- [[ATL-022-story-postgres-rls-rollout]] (verify RLS adds <5% latency under load — claim from ATL-022's verification section)
- [[feedback_observability_baseline]] (load test output IS observability)
- Epic: [[ATL-001-epic-pre-flight]]
