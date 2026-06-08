---
id: ATL-052
type: task
status: blocked
priority: p1
area: legal
parent: ATL-006
created: 2026-06-08
updated: 2026-06-08
target: 2026-07-24
estimate: S
---

# ATL-052 — Activate Stripe live (US entity, EU + US payouts)

## Why

Last step in the Phase C chain — once activated, the $390 Team / $1,490 Business / $4,500+ Enterprise flows are wire-ready. Blocked on Mercury (Stripe payout target).

## Blocker

- [ ] Waiting on [[ATL-051-task-mercury-open]] (Stripe payout target = Mercury account)

## Definition of Done

- [ ] Stripe dashboard switched from test mode to live (after EIN + officer ID + Mercury payout details verified)
- [ ] Tax settings configured: US sales-tax handling per state thresholds, EU reverse-charge VAT for B2B (see [[legal_payments_implementation_2026_06]])
- [ ] First test invoice end-to-end: create customer in Stripe → issue invoice → mark paid → payout lands in Mercury (use a small real charge or Stripe test card-in-live-mode if available)
- [ ] W-8BEN-E + VAT invoice templates uploaded as Stripe invoice attachments
- [ ] Mark Phase C complete in [[legal_execution_plan_2026_06]] and promote Phase D

## Linked

- [[ATL-006-story-phase-c-ein-bank-stripe]] (parent story)
- [[ATL-051-task-mercury-open]] (blocker)
- [[legal_payments_implementation_2026_06]]
- [[gtm/project_pilot_pricing_2026_05]] (revenue flows depend on Stripe live)
