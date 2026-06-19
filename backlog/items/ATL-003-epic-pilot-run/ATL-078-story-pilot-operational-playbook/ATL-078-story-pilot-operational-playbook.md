---
id: ATL-078
type: story
status: todo
priority: p0
area: gtm/ops
parent: ATL-003
created: 2026-06-19
updated: 2026-06-19
target: 2026-07-11
---

# ATL-078 — Pilot operational playbook + day-by-day check-in template

## Why

Pilot Run cohort 1 = **5 customers × 4 weeks × daily check-in cadence = ~50 hours/week founder time**. Without operational discipline, founder context-switches between 5 customers loses 30% of time to mental overhead and chronically falls behind on Week 3-4 measurement steps. **This is THE bottleneck for Phase 2 per [[project_roadmap_v2_websummit_sf_2026_06]] risk assessment.**

Playbook makes execution deterministic + delegatable. If Anthology Fund lands mid-Aug ($25-50K), this playbook is what enables hiring a pilot success contractor to take Days 1-2 + Days 3-7 daily check-ins (~15 hours/week saved). Without the playbook, contractor delivery is impossible.

Must ship by Jul 11 (Saturday before First Contact Sun close + Pilot Run Monday start).

## Deliverables

### 1. Customer onboarding doc (template, fillable per customer)
- One-page PDF + Notion page template
- Day 0 readiness checklist: GitHub access · Confluence access · AI tool inventory · named champion + decision-maker · weekly check-in time slot
- Day 1 kickoff agenda (60-min call structure)
- Day 2-7 baseline tasks per customer
- Common objections + answers (cribbed from `/review-gtm` defensible-claims list)

### 2. Daily check-in template (Slack DM script)
- Day 3-7 baseline phase: 3-question template ("Are exports landing? Any blockers? Anything surprising?")
- Day 8-14 drafter review phase: 4-question template ("Which drafts to approve? Any wrong drafts to flag? Schema feedback? Anyone confused?")
- Day 15-21 measurement phase: 3-question template ("Telemetry coverage OK? Which drift events landed? Engineering reactions?")
- Day 22-28 wrap phase: 5-question template ("Report draft review? Edge cases to discuss? Quote attribution? Renewal questions? Next step?")

### 3. Customer success metrics tracker (founder-facing internal)
- Per-customer spreadsheet: status per phase · last-touch · blockers · estimated AI-spend reduction trajectory · renewal probability (Red/Yellow/Green)
- Updated daily after check-in (5 min/customer × 5 = 25 min/day)
- Surfaces "this customer is going Red" early, triggers founder escalation

### 4. Pilot report template (Day 28 deliverable to customer)
- 1-page PDF skeleton с sections: Executive summary · Coverage scope · AI-spend reduction (chart export from ATL-076) · Drift caught events (top 5 with attribution) · Renewal recommendation · Pricing for chosen tier
- Customer-quote slot: "Empty slot for VPE / Staff Eng confirming impact"
- Renewal CTA: "If you'd like to continue post-pilot, [Team $390 / Business $1,490] starts [date]"

### 5. Daily founder rhythm calendar
- 09:00-10:00 daily check-in batch (5 DMs × 12 min)
- 10:00-11:30 deep work на one pilot's drafter review / schema refinement
- 11:30-13:00 sales outreach (cohort 2 Phase 1)
- 14:00-15:00 ad-hoc support (Slack monitoring)
- 15:00-17:00 deep work на product (ATL-074 schema build / ATL-076 dashboard / ATL-077 correlation)
- 17:00-17:30 founder spreadsheet update + tomorrow prioritization
- Sundays off per [[project_roadmap_v2_websummit_sf_2026_06]] Hard Rule

## Definition of Done

- [ ] Customer onboarding doc template — `docs/pilots/onboarding-template.md` + auto-generates Notion page per pilot
- [ ] Daily check-in templates (4 phase versions) — `docs/pilots/daily-checkin-templates.md`
- [ ] Customer success metrics spreadsheet template — Google Sheet linked from main backlog
- [ ] Pilot report template — `docs/pilots/pilot-report-template.md` + auto-fills from dashboard exports
- [ ] Daily founder rhythm published in personal calendar (signal of commitment) + screenshot in retrospective records
- [ ] Pilot agreement PDF updated с new success metric language (Day 28 before/after AI-spend) — sub-task that overlaps с ATL-073
- [ ] First-customer dry-run before Jul 13 — walk through full playbook against a fake customer profile, time it, refine rough edges

## Scope considerations

This is GTM/ops scope, not pure engineering. Founder owns delivery. Could be drafted by founder + 1 round of Claude-assisted review for completeness. Estimated effort: 8-12 hours of focused work, doable Jul 8-11.

## Linked

- [[ATL-075-story-ai-spend-baseline-capture]] — playbook references this for Day 1-7 baseline tasks
- [[ATL-076-story-before-after-ai-spend-dashboard]] — pilot report template auto-fills from this dashboard
- [[ATL-077-story-drift-caught-correlation]] — Day 28 wrap report shows drift caught events
- [[ATL-073-story-wedge-reframing-ai-bill]] — pilot agreement PDF update overlaps с ATL-073 DoD
- [[project_roadmap_v2_websummit_sf_2026_06]] — Phase 2 Pilot Run execution capacity
- [[ref_sales_partner_kit]] — playbook may inform sales partner kit updates
