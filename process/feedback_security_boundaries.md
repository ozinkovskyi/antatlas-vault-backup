---
name: feedback-security-boundaries
description: "Security invariants for B2B SaaS handling customer source code + docs: webhook signature verification, OAuth scope minimization, secret encryption-at-rest, no untrusted HTML rendering, least privilege, no surprise data egress."
metadata:
  node_type: memory
  type: feedback
  last_validated: 2026-06-08
---

AntAtlas reads customer source code, OAuth tokens, and Confluence pages. The blast radius of a security failure is "every customer's private code on the internet" — exactly the scenario that ends pilots before they convert. The rules below are not "best practice" suggestions; they are the baseline that a security-aware buyer (every engineering team you want as a customer) will check before signing.

**Why:** AntAtlas 2026-06-07. Existing posture is decent: webhook signature verification IS in place (`x-hub-signature-256` validation in `github.routes.test.ts`), OAuth tokens are encrypted-at-rest (per CLAUDE.md warning about `ENCRYPTION_KEY`), the LLM client lives in worker only. But the boundaries haven't been codified into rules — every new integration (Notion, Slack, Slab, GitLab) is a chance to forget one. A single regression = a security incident; a security incident in a 5-customer pilot = product death.

**How to apply:**

- **Every webhook endpoint verifies the signature before doing anything else.** No DB read, no log of body, no enqueue — verify first. If verification fails: return 401, log `{ source, ip, signaturePresent }`, do nothing else (do not log body or headers — those could be probe data).
- **OAuth scope minimization.** Request the least-privileged scope that delivers the feature. Document the scope rationale in code (`// SCOPE: repo:read — required to list private repos; no write needed`). Adding a scope = visible PR + ADR.
- **Secret storage**: every secret (OAuth tokens, webhook secrets, API keys for outbound) is encrypted-at-rest via the `ENCRYPTION_KEY` mechanism (see CLAUDE.md — rotating this breaks all stored tokens; treat as a permanent decision until a re-encryption migration is built).
- **No secrets in env vars for prod** beyond the master key. Customer-specific secrets live encrypted in DB. Bootstrap secrets (Stripe key, Clerk secret) in a secret manager (1Password Connect, AWS Secrets Manager, Doppler — pick one before customer #10).
- **HTML from customer docs is treated as hostile.** Confluence/Notion page content is untrusted markup. Never render it in the dashboard without sanitization (`DOMPurify` or equivalent). Never proxy it raw to a third party. Never paste it into an LLM prompt without consent (per [[project_impact_feature_system_design]] — `docBodyToLLM` trust gate).
- **Outbound network calls are allowlisted.** AntAtlas talks to: Anthropic, GitHub, Atlassian (Confluence), Clerk, Stripe, Resend, Mixpanel. A new outbound destination requires an ADR. This prevents supply-chain exfiltration via a dependency phoning home.
- **Multi-tenant isolation is a security control, not just a correctness one.** See [[feedback_multi_tenancy_invariants]] — every cross-tenant leak is a security incident.
- **CSRF / SameSite / CORS**: API allows only the dashboard origin in prod; Clerk handles auth tokens (verify settings). Webhook endpoints are POST-only, signature-verified, and exempt from CSRF since they're not browser-initiated.
- **Rate limiting at the API edge.** Per-org + per-IP. Especially on auth-adjacent endpoints (login, OAuth callback) and webhook endpoints (a flood of fake webhooks should not DoS the worker chain — also see [[feedback_async_job_correctness]] bounded fan-out).
- **Dependency hygiene.** `pnpm audit` in CI; treat HIGH/CRITICAL as blockers. Pin direct dependencies; lockfile committed (it already is).
- **Audit log for sensitive actions.** Already exists (`OrgAuditEvent` model). Use it for: org membership changes, integration connect/disconnect, settings changes, data export. Customers' security teams will ask "can we see what happened in our org" — having an audit log is table-stakes.
- **No `eval`, no `Function` constructor, no dynamic `require`.** These are direct injection vectors. CI should fail on any of these in non-test code.

**When in doubt, default to: deny the action, log the attempt with full context, surface to ops.** A false-positive denial costs you a support ticket; a false-positive allow costs you the company.

Linked: [[feedback_multi_tenancy_invariants]], [[feedback_observability_baseline]], [[feedback_type_safety_boundaries]] (validated webhook bodies), [[project_impact_feature_system_design]] (docBodyToLLM consent), [[legal_payments_implementation_2026_06]] (PCI scope via Stripe).
