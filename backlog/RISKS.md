# Risk Register

Things that could go wrong — not tasks yet, but monitored. Review monthly (see [[RECURRING]]).

Format:

```
### R-NNN — <short name>
- Likelihood: low / medium / high
- Impact: low / medium / high
- Status: monitored / mitigating / accepted / closed
- Trigger: <observable signal that escalates this to a task>
- Mitigation: <what we'd do>
- Linked: [[memory or item]]
```

## Active risks

### R-001 — SLA cost blowout
- Likelihood: medium
- Impact: high
- Status: monitored
- Trigger: per-customer support hours >1h/week sustained for 2+ weeks (Sept 1 gate per [[project_pricing_investigation_2026_06]] §SLA gate)
- Mitigation: switch to Path B (raise prices) or Path C (drop Team tier) — decision logic in [[ATL-012-story-sept-sla-gate-decision]]
- Linked: [[project_pilot_pricing_2026_05]], [[project_pricing_investigation_2026_06]]

### R-002 — EIN delay past Jul 10
- Likelihood: low
- Impact: medium
- Status: monitored
- Trigger: no EIN by Jul 15 (Atlas-managed, ETA Jul 1-10 per [[legal_execution_plan_2026_06]])
- Mitigation: cannot open Mercury/Stripe without EIN → blocks invoicing; if late, defer first paid contract or use personal account temporarily (NOT recommended — pierces corporate veil)
- Linked: [[legal_execution_plan_2026_06]], [[ATL-006-story-phase-c-ein-bank-stripe]]

### R-003 — Pilot conversion <40%
- Likelihood: medium
- Impact: high
- Status: monitored
- Trigger: <2 of 5 pilots commit to paid by Sept 27 (Convert exit gate per [[project_roadmap_to_paid_2026_06]])
- Mitigation: extend Pilot Run, drop weakest pilot to reclaim time, escalate to Founder Mode outreach
- Linked: [[project_roadmap_to_paid_2026_06]]

### R-004 — Anthropic/LLM cost spike
- Likelihood: medium
- Impact: medium
- Status: monitored
- Trigger: monthly Anthropic bill >2× cost-model assumption (see [[ATL-013-story-llm-cost-audit]])
- Mitigation: prompt caching audit, model downgrade where safe (Sonnet on lower-stakes paths), per-feature LLM budget
- Linked: [[project_pricing_investigation_2026_06]]
