---
id: ATL-051
type: task
status: blocked
priority: p1
area: legal
parent: ATL-006
created: 2026-06-08
updated: 2026-06-08
target: 2026-07-17
estimate: S
---

# ATL-051 — Open Mercury business banking with new entity

## Why

Mercury is the operating account for the Delaware C-corp — Stripe payouts land here, software subscriptions and contractor invoices go out from here. Blocked on [[ATL-050-task-ein-receive-from-atlas]] (Mercury intake form requires EIN).

## Blocker

- [ ] Waiting on EIN from [[ATL-050-task-ein-receive-from-atlas]] (ETA Jul 1-10)

## Definition of Done

- [ ] Mercury intake form submitted (EIN, formation docs, officer ID)
- [ ] Account approved + funded with seed transfer (small test wire to validate plumbing)
- [ ] Wire/ACH credentials recorded in [[legal_payments_implementation_2026_06]] section "Mercury account"
- [ ] Linked to bookkeeping tool of choice for transaction sync

## Linked

- [[ATL-006-story-phase-c-ein-bank-stripe]] (parent story)
- [[ATL-050-task-ein-receive-from-atlas]] (blocker)
- [[ATL-052-task-stripe-activate-live]] (downstream — Stripe payout target needs Mercury verified)
- [[legal_payments_implementation_2026_06]]
