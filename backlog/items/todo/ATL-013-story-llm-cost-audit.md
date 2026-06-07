---
id: ATL-013
type: story
status: todo
priority: p2
area: eng
parent: ATL-003
created: 2026-06-07
updated: 2026-06-07
target: 2026-08-15
---

# ATL-013 — LLM Cost Audit: Actuals vs Cost-Model Assumptions

## Why

[[project_pricing_investigation_2026_06]] cost model was built before live pilot traffic. Recommendation in §LLM cost audit: verify assumptions hold once pilots are running. Drift here flips pricing trajectory (Path A → B → C).

## Definition of Done

- [ ] Per-feature LLM spend tracked for ≥4 weeks (drafter, freshness scoring, doc match, anything else hitting Anthropic)
- [ ] Compared against cost-model line items — drift % per feature
- [ ] Prompt caching audit: which paths are cache-hit, which aren't, why
- [ ] Recommendations: model downgrades (Sonnet on lower-stakes), per-feature budgets, cache fixes
- [ ] Findings memo as `project_llm_cost_audit_<date>.md` in `gtm/` (it's a pricing input, not pure eng)
- [ ] Inputs feed [[ATL-012-story-sept-sla-gate-decision|Sept 1 gate]]

## Linked

- [[project_pricing_investigation_2026_06]]
- [[ATL-012-story-sept-sla-gate-decision]]
- [[RISKS#R-004 — Anthropic/LLM cost spike]]
