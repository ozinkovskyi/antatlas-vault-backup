---
id: ATL-050
type: task
status: in-progress
priority: p1
area: legal
parent: ATL-006
created: 2026-06-08
updated: 2026-06-08
target: 2026-07-10
estimate: XS
---

# ATL-050 — Receive EIN from IRS via Stripe Atlas

## Why

EIN is the unblocker for the entire payments stack — no Mercury, no Stripe, no invoices until it arrives. Stripe Atlas submitted 2026-06-05; ETA Jul 1-10. **Atlas-managed: zero founder action**. This task exists solely to track the wait and re-evaluate if Jul 10 slips.

## Definition of Done

- [ ] Email from Stripe Atlas confirming EIN issued
- [ ] EIN number recorded in [[legal_execution_plan_2026_06]] frontmatter
- [ ] Forward EIN confirmation to bookkeeper / Mercury intake (for [[ATL-051-task-mercury-open]])

## Escalation triggers

- If no EIN by Jul 10: open ticket with Stripe Atlas; verify ITIN is not being demanded (we use PT NIF strategy)
- If no EIN by Jul 17: invoke risk path → [[RISKS#R-002 — EIN delay past Jul 10]]

## Linked

- [[ATL-006-story-phase-c-ein-bank-stripe]] (parent story)
- [[legal_execution_plan_2026_06]] (canonical execution doc)
- [[ATL-051-task-mercury-open]] (downstream)
