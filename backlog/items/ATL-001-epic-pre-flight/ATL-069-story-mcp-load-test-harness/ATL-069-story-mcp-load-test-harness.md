---
id: ATL-069
type: story
status: todo
priority: p2
area: eng
parent: ATL-001
created: 2026-06-08
updated: 2026-06-08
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

- [ ] `packages/mcp/load-test/` dir contains `k6` scripts (or `artillery` — pick what already runs in CI):
  - `sse-connections.k6.js` — ramp from 0 → 1000 → 5000 concurrent SSE connections, measure pod memory + event-loop lag + connection establishment latency
  - `cache-hit.k6.js` — replay 1000 search_docs queries with realistic Zipf distribution; report cache hit ratio after 5 min steady state
  - `rate-limit.k6.js` — single org burst 2000 req/min; verify exactly 1000 succeed + 1000 return 429 with `Retry-After`
- [ ] Each script seeds the test DB via Prisma (5 orgs, 100 docs/org, realistic content) — repeatable across runs

### Empirical numbers locked in design docs

- [ ] After running each test, update `project_mcp_server_system_design.md` §Capacity planning with the MEASURED numbers (replace hand-waves). Mark each row "Measured 2026-06-NN" or leave as "Projected" if untested.
- [ ] If measured SSE-per-pod ceiling is <300 (60% of the 500 spec'd), file follow-up story to either (a) tune Node.js, (b) raise per-pod memory, (c) lower per-pod cap and rely on autoscale. Don't bury the gap.
- [ ] If measured cache hit ratio is <40%, file follow-up to investigate query-pattern assumptions. The 60-80% claim drives the cost model.

### Integration into CI

- [ ] Load tests are NOT in the per-commit CI lane (too slow). They run nightly + on-demand via `pnpm load-test`.
- [ ] Nightly run posts a one-line summary to a dedicated Slack channel (or appends to `~/.cache/antatlas/load-test-report.log` for local dogfood) — same `sunday_hygiene.sh` pattern from [[ATL-039-story-sunday-hygiene-cron-schedule]].
- [ ] Failure threshold: load tests are NOT a CI blocker, but a regression (>20% drop in throughput or >50% jump in p95 latency vs baseline) generates a Slack alert.

### Documentation

- [ ] `docs/mcp/load-test.md` — how to run, what each script tests, how to interpret results, what numbers are TRUE under MVP topology vs Growth tier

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
