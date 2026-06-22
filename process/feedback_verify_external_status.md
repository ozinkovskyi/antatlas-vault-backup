---
name: feedback-verify-external-status
description: Before recommending ANY external program, fund, accelerator, grant, tool, service, or specific URL/deadline — verify current operating status via official site OR flag "STATUS UNVERIFIED — needs founder check". Training-data recall is stale by months-to-years. Pioneer.app (closed 2024) and Neo Accelerator (SF-residency conflict) were both recommended in 2026-06 without verify checks; both caught only after user pushback. Cost of one bad rec = wasted founder hours during sprint-critical phases.
metadata:
  type: feedback
---

# Verify external status before recommending

**Rule:** Before suggesting any external program / fund / accelerator / grant / tool / service / specific URL / deadline, verify the source is currently operating AND eligibility matches AntAtlas profile. If verification not possible in <2 min of WebSearch/WebFetch, explicitly mark "STATUS UNVERIFIED — needs founder check".

**Why:** Training-data knowledge is stale by months-to-years. External programs change status (close, restructure, pause, change eligibility) yearly. Two failures caught in 2026-06:

1. **Pioneer.app (2026-06-22)** — recommended as "low-friction $20K grant, 0% equity" based on training memory. Their site clearly states "We stopped making new investments in 2024." Caught only after user pasted screenshot. Cost: ~30 min user reading + cognitive distraction during Pre-flight exit.

2. **Neo Accelerator (2026-06-22)** — recommended as replacement for Pioneer based on training memory ("solo-tech-founder bet, async-friendly"). Actually requires SF 3-month residency + Oregon 2-week bootcamp — directly conflicts with PT-based founder constraint. Caught via deep-research subagent verification. Cost: would have wasted ~3-5h on application before discovery.

Both errors share the same root: I trusted training-data recall over current-state verification.

**How to apply:**

Trigger this rule when recommending ANY of:
- External programs (accelerators, funds, grants, fellowships, residencies)
- Specific URLs, application links, or web tools
- Deadlines / cycle dates / cohort timelines
- Specific check sizes or terms
- SaaS tools / paid services (especially with "free tier" or "trial" claims)
- Eligibility-dependent options (entity type / vertical / geography / founder requirements)

For each recommendation:

1. **Best case:** WebFetch the official program page, extract status + check size + deadline + eligibility. Cite source URL inline.
2. **Acceptable:** WebSearch for "<program> 2026 deadline" or "<program> applications" — if recent (≤90 days) authoritative source confirms, proceed. Note source.
3. **Fallback:** Mark "STATUS UNVERIFIED — needs founder check" with the official URL for them to verify themselves. Do NOT silently recommend based on training-data memory.
4. **Hard skip:** if I cannot find ANY 2025-2026 reference to the program being active, do not recommend it without explicit caveat.

Exempt from this rule:
- Recommendations sourced from <30-day verified memory entries (e.g. [[antatlas-grants-landscape-2026-06-22]])
- AntAtlas's own previously-claimed credits (those are user-verified)
- Generic well-known tools where status is stable (e.g. Stripe Atlas — known active because user just used it)

**Counter-patterns to avoid:**

- ❌ "Apply to Pioneer.app — $20K grant, no equity, async tournament format" (no verify, status assumed)
- ❌ "Neo Accelerator is async-friendly and accepts solo founders" (training-data attribute, never verified for current cycle)
- ❌ "Try MOSS — Mozilla Open Source Support gives $50K-$250K" (program in hiatus since 2020)
- ❌ "OpenAI Converge accelerator accepts pre-seed" (closed Jan 2026)
- ✅ "Mercatus Emergent Ventures — verified active 2026-06-22 via mercatus.tfaforms.net/5099527, rolling applications, $1K-$50K"
- ✅ "Mozilla Builders Accelerator — STATUS UNVERIFIED, builders.mozilla.org/programs/ shows no 2026 cohort announcement. Worth 5-min direct check before applying."

**Special case — programs already in [[programs_applications]]:**

When updating an existing tracker entry, also verify status hasn't drifted since last update. If entry is >30 days old, re-confirm before treating it as actionable.

**Cross-references:**

- Subordinate to [[feedback_claude_orchestration]] (verification rigor section, Tier 3 "Observed").
- Reinforces [[feedback_lead_with_answer]] — the verified status IS the answer; "I think it's active" is preamble.
- Memory hygiene per [[feedback_knowledge_graph_maintenance]] — stale program memories should be flagged when caught.
- Applies during all GTM/legal/fundraising work per [[feedback_gtm_execution]].
