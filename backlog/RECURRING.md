# Recurring Rituals

The rituals that keep the system honest. Skip these → backlog rots, risks compound silently.

## Weekly (Sundays — 30 min)

- [ ] Triage [[INBOX]] → promote, defer, drop.
- [ ] Review [[BACKLOG]] "In Progress" — anything stale >5 days? Move to `blocked` with reason or kill.
- [ ] Update WIP — close out `done` items, append to [[DONE]].
- [ ] Pull next 1-2 stories from "Up Next" into "In Progress" (respecting WIP=3).
- [ ] Glance at current epic — on track for phase exit gate?

## Monthly (1st Sunday — 60 min)

- [ ] Review [[RISKS]] — any trigger fired? Re-rate likelihood/impact for each.
- [ ] Cash check — runway calc, current burn vs cost-model assumptions ([[project_pricing_investigation_2026_06]]).
- [ ] Compare last month's [[DONE]] log against roadmap phase plan — drift?
- [ ] Open `process/feedback_*` memories — any rules being violated systematically?
- [ ] **Rule re-validation (ATL-038):** review every `feedback_*` memory whose `last_validated` is >90 days old. Either re-validate (bump to today's date) or archive if no longer load-bearing. Surface via: `grep -l "last_validated:" ~/Obsidian/antatlas/process/feedback_*.md | xargs grep -L "last_validated: 2026-0[3-9]"` (adjust window each month).
- [ ] Ping advisors / open conversations (track in `people/`).

## Phase exit (per roadmap phase)

- [ ] Verify all stories under the epic are `done` or explicitly carried over.
- [ ] Write a one-paragraph retro in the epic file: what worked, what didn't, what to change next phase.
- [ ] Promote the next epic to "Active" in [[BACKLOG]].

## Quarterly (Mar 1 / Jun 1 / Sep 1 / Dec 1)

- [ ] Sept 1 specifically: SLA gate decision ([[ATL-012-story-sept-sla-gate-decision]]).
- [ ] Mar 1 / Mar 15 2027: Legal deadlines per [[legal_entity_decision_2026_06]] (Form 5472, Delaware franchise tax).
- [ ] Quarterly memory audit — any `project_*` memories now stale? Update or delete.

## Pre-fundraise (one-shot, late Q3)

- [ ] Curate [[DONE]] log into "what we shipped" deck slide.
- [ ] Curate `people/` into prospect/investor pipeline view.
- [ ] Refresh [[project_pricing_investigation_2026_06]] §6 18-month trajectory with actuals.
