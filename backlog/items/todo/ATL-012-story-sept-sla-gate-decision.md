---
id: ATL-012
type: story
status: todo
priority: p2
area: gtm
parent: ATL-003
created: 2026-06-07
updated: 2026-06-07
target: 2026-09-01
---

# ATL-012 — Sept 1 SLA Gate Decision (Path A / B / C)

## Why

Per [[project_pricing_investigation_2026_06]] §SLA gate: if per-customer support hours >1h/week sustained, the $390 Team tier is loss-making at scale. Decision must be made by Sept 1 to avoid baking the wrong model into the [[ATL-004-epic-convert|Convert phase]].

## Definition of Done

- [ ] Per-pilot support hours measured weekly across [[ATL-003-epic-pilot-run|Pilot Run]] (logged in pilot's `people/` file)
- [ ] Decision recorded as ADR: Path A (keep Team) / Path B (raise prices) / Path C (drop Team)
- [ ] Memory [[project_pilot_pricing_2026_05]] updated with Sept 1 outcome
- [ ] Landing page pricing surface aligned with decision before [[ATL-004-epic-convert|ATL-004]] kickoff

## Decision criteria

- Path A — average hours/week/pilot ≤1h sustained for 4 weeks
- Path B — 1-3h/week and willingness-to-pay signal supports raise (push to $500-700 Team)
- Path C — >3h/week or Path B raises bounce — kill Team tier entirely, focus on $1,490 Business

## Linked

- [[project_pilot_pricing_2026_05]]
- [[project_pricing_investigation_2026_06]]
- [[RISKS#R-001 — SLA cost blowout]]
