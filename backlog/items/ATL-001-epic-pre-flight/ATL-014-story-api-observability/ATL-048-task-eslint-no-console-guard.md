---
id: ATL-048
type: task
status: todo
priority: p1
area: eng
parent: ATL-014
created: 2026-06-08
updated: 2026-06-08
target: 2026-06-15
estimate: S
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
