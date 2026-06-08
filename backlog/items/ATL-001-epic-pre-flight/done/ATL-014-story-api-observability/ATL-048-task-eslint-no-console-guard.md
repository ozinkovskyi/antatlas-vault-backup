---
id: ATL-048
type: task
status: done
priority: p1
area: eng
parent: ATL-014
created: 2026-06-08
updated: 2026-06-08
target: 2026-06-15
completed: 2026-06-08
estimate: M
scopeExtension: "2026-06-08 — extends DoD with 2 structural grep guards deferred to here from ATL-046 + ATL-047 (no queue.add(JOBS bypassing enqueue; no bare pino({ outside lib/logger)."
shippedAs: "antatlas-api WIP — root eslint.config.js (flat config, ESLint 9 + typescript-eslint 8, `no-console: error` scoped to packages/*/src/**, overrides for tests/scripts/eval); per-package `lint: eslint src` in shared/api/worker; scripts/lint-guards.sh with 2 grep checks (wrapper-bypass + bare-pino); root `lint` chains `pnpm -r lint && bash scripts/lint-guards.sh`. Fixed 3 lib-code console call sites (audit.ts, opsAlerts.ts, scheduler.ts) — all now route through createLogger/baseLogger so REDACT_PATHS applies. Three negative-case verifications: console.log violation → ESLint error; queue.add bypass → guard fail; bare pino({}) → guard fail; clean tree → lint OK; 667/667 api + 868/868 worker tests stay green."
---

# ATL-048 — ESLint guard: `console.log` blocked in non-test code

## Why

Without a CI guard, every `console.log(...)` slipped past code review becomes a redaction hole — orgIds, tokens, doc bodies leak to stdout uncaught by pino's redact rules. Per [[feedback_observability_baseline]], every log must go through the structured logger so redaction applies.

## Definition of Done

- [ ] `no-console` ESLint rule enabled at error level across `packages/api/src/**` and `packages/worker/src/**`
- [ ] Override allows `console.log` in `__tests__/**` and `scripts/**` (legitimate places)
- [ ] CI lint step fails on violation (verify by sneaking a `console.log` into a PR branch and watching the check go red, then revert)
- [ ] Existing accidental `console.log` calls (if any) replaced with `request.log.info(...)` or `logger.info(...)`

## Linked

- [[ATL-014-story-api-observability]] (parent story)
- [[feedback_observability_baseline]] (source rule)
- [[feedback_security_boundaries]] (redaction = security control)
