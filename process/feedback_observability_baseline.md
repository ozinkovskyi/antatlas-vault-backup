---
name: feedback-observability-baseline
description: "API has 0 logger calls today vs 187 in worker — the API surface is unobservable. Baseline: structured logs with orgId + requestId + jobId on every meaningful action. Strict redaction. Errors include reproducible context."
metadata:
  node_type: memory
  type: feedback
  last_validated: 2026-06-08
---

You cannot debug what you cannot see. AntAtlas worker has 187 logger calls; the API has 0 (audited 2026-06-07). At pilot scale (5 customers) this is annoying. At paid scale (50 customers) every incident becomes a guessing game, every "it's broken" support ticket starts with "can you describe what you did". Structured observability is a prerequisite for selling to engineering teams — they will run `grep` against your logs in their first 30 days, and an empty log set is a credibility kill.

**Why:** AntAtlas 2026-06-07. The API silence is a real gap, not a stylistic preference. The worker shows the right pattern: `pino` logger per file, structured fields. Extending the same discipline to the API takes one boot-time hook + a per-handler log line, and pays back the first time a customer asks "why did onboarding fail at 3 AM?".

**How to apply:**

- **Every request logs at least once.** Fastify request lifecycle hook logs: `requestId`, `method`, `path`, `statusCode`, `durationMs`, `orgId` (if available), `userId` (if available). Out-of-band: every handler that performs a non-trivial operation logs an explicit `logger.info({ action, orgId, ... }, "user-action description")`.
- **Every job logs start + end.** Worker already does this for some — make it universal. Fields: `jobId`, `jobName`, `orgId`, `attempt`, `durationMs`, plus job-specific context.
- **Every error logs with reproducible context.** "Failed to fetch" is useless. Include: `error.message`, `error.stack` (truncated to 2KB), the input that failed (sanitized — see below), `orgId`, `requestId`/`jobId`. Log at `level: "error"`.
- **`requestId` propagates from API into enqueued jobs** as `parentRequestId` in payload. This lets you trace a webhook → 5-stage chain → eventual proposal as one logical operation.
- **Strict redaction rules** (PII and secrets — non-negotiable):
  - **NEVER log**: doc bodies (Confluence page HTML, generated drafts), code diffs (PR contents), OAuth tokens, API keys, Anthropic prompts containing customer data, user email addresses (except hashed for correlation), webhook secrets.
  - **Always-safe to log**: ids (orgId, userId, repoId, jobId, requestId, pageId), counts, durations, status codes, error types, model names, token counts (numbers only — not the text).
  - When in doubt: log the id, not the content. The content is in the DB; the log is for traceability.
  - Configure `pino` with `redact: ["*.token", "*.apiKey", "*.body", "headers.authorization", "headers.cookie"]` — defense in depth.
- **Logs are not a debugger.** `console.log("here")` in checked-in code is a smell; either it's worth a structured `logger.debug(...)` or it shouldn't exist. CI should fail on `console.log` in non-test code.
- **Log levels are a contract.** `error` = paging-worthy (or about to be). `warn` = anomalous but handled. `info` = significant business events. `debug` = developer diagnostics, disabled in prod by default. Don't downgrade an error to warn to silence an alert.
- **Sampling for high-volume paths.** Health checks, polling endpoints, per-event "received" logs: sample to 1% or move to metrics. Full-fidelity logs on hot paths burn disk and obscure real events.
- **Metrics complement logs.** Counters for: requests by route/status, jobs by class/outcome, LLM calls by role/model, payload-rejected, dedup-skipped. Open these via `/metrics` endpoint for the eventual Prom/Grafana setup; for now, in-memory + admin endpoint is fine. Don't expose `/metrics` unauthenticated in prod.

**The standard to hold:** an on-call engineer (you, today; someone else, soon) should be able to reconstruct any user-visible incident from logs alone within 10 minutes, without re-running anything.

Linked: [[feedback_multi_tenancy_invariants]] (orgId in every log), [[feedback_async_job_correctness]] (jobId in every job log), [[feedback_security_boundaries]] (redaction is a security control).
