---
id: ATL-008
type: story
status: todo
priority: p3
area: eng
parent: ATL-002
created: 2026-06-07
updated: 2026-06-08
trigger: "first Confluence-paid customer feels the manual-setup friction"
---

# ATL-008 — Confluence Auto-Subscribe Webhooks + Per-Org Webhook Secret

## Why

Confluence onboarding currently shows a **"Manual setup required"** pill ([[ATL-007-story-oauth-callbacks|ATL-007]] shipped 2026-06-07 with the workaround in place: P3.A.3 UI + P3.C.4 runbook `antatlas-api/docs/runbooks/confluence-webhooks.md`). Receive-side webhook signature verification uses a global `CONFLUENCE_WEBHOOK_SECRET` env var rather than per-org secrets.

**No longer Pre-flight-blocking** (originally claimed to gate ATL-007 — that dependency was waived in favor of the manual-setup workaround). Real driver now: remove the onboarding-day friction before a paying Confluence customer hits the pill, and lift the global webhook secret to per-org so a compromised secret can be rotated org-scoped.

Re-parented under [[ATL-002-epic-first-contact|First Contact]] on 2026-06-08 (demoted p2 → p3, target removed) as part of the same series-relevance audit that closed sibling [[ATL-009-story-engine-redesign-c1-c2-c3|ATL-009]].

## Definition of Done

**B.1 — Auto-subscribe Confluence webhooks on OAuth callback:**
- [ ] Add `manage:configuration:confluence` (or current successor) to Confluence OAuth `SCOPES` in `packages/api/src/routes/confluence.ts` / service module
- [ ] Implement `subscribeConfluenceWebhooks(orgId)` that POSTs `/wiki/rest/api/webhooks` with the per-org secret (see B.2)
- [ ] Wire it into the OAuth callback success path (after token persistence)
- [ ] Implement `unsubscribeConfluenceWebhooks(orgId)` for org-disconnect path
- [ ] Re-consent notice in the dashboard for legacy customers (their old token lacks the new scope)
- [ ] Dynamic UI: P3.A.3's "Manual setup required" pill auto-hides once `ConfluenceConnection.webhookId` is set
- [ ] Manual-setup runbook (`docs/runbooks/confluence-webhooks.md`) stays as the legacy fallback

**B.2 — Per-org webhook secrets (coupled to B.1):**
- [ ] Add `ConfluenceConnection.webhookId String?` + `webhookSecret String?` (encrypted at rest via existing `config.ENCRYPTION_KEY` path)
- [ ] Generate per-org secret at subscribe time (32 bytes random, hex-encoded)
- [ ] Switch receive-route signature verification from global `CONFLUENCE_WEBHOOK_SECRET` env var to per-org lookup keyed on the incoming `webhookId`
- [ ] Migration writes per-org secrets for legacy connections (or marks them as legacy + retains env fallback) so existing customers don't break on the cutover

**Both:**
- [ ] Mocked unit tests cover subscribe / unsubscribe / signature-verify paths
- [ ] Live verification at first re-consent (no Atlassian admin sandbox in dev)
- [ ] Update [[project_engine_redesign_diagrams]] — strike 3.B.1/2 from "5 OPEN" → "all 17 shipped"

## Notes

- Specs live in [[project_engine_redesign_diagrams]] (Diagram 1 ingress layer, "Ownership for the 5 open items" section). Re-read before starting to confirm scope hasn't shifted since 2026-05-02.
- Existing global env var `CONFLUENCE_WEBHOOK_SECRET` should NOT be removed in the same change — keep it as fallback for legacy connections until backfill is verified.
- Encryption: reuse the same AES-256-GCM helper that wraps OAuth refresh tokens — do not invent a new path.

## Acceptance trigger

Move from p3 → p2 (and set a `target`) when either:
- A paying Confluence customer is days away from onboarding AND has a workflow that depends on real-time freshness (manual-setup friction blocks their pilot success criterion), OR
- A security review flags the global-secret model (compliance ask from enterprise prospect).

## Linked

- [[project_engine_redesign_diagrams]] (Diagram 1 + "Ownership for the 5 open items")
- [[ATL-007-story-oauth-callbacks]] (ships the manual-setup workaround this story replaces)
- [[ATL-009-story-engine-redesign-c1-c2-c3]] (sibling, closed 2026-06-08 as audit-find)
- [[ATL-002-epic-first-contact]] (new parent epic)
- [[feedback_security_boundaries]] (per-org secret = blast-radius reduction)
