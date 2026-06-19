---
id: ATL-073
type: story
status: in-progress
priority: p0
area: gtm
parent: ATL-001
created: 2026-06-18
updated: 2026-06-18
target: 2026-06-21
---

# ATL-073 — Wedge re-framing: AI-bill-economics (must ship before First Contact Jun 22)

## Why

Discovery calls May-Jun 2026 validated the PAIN but invalidated the FRAMING. Buyers don't budget for "doc freshness" — they budget against AI tooling bills which grew 40-60% in 2025-26 as Cursor/Copilot/Claude usage spread. The wedge stays (docs↔code linkage + MCP layer), the headline moves from passive freshness-detection to AI-context-economics.

Per [[project_roadmap_v2_websummit_sf_2026_06]] Phase 1 prep — First Contact sprint starts Jun 22 with cold email going out. **Current landing copy and pilot success metric would actively undercut the new wedge if shipped as-is.** GTM review (`/review-gtm` 2026-06-18) rated current wedge 5/10; this story takes it to 8/10. Single highest-leverage GTM work in Pre-flight remaining 3 days.

## Honest math backing the new framing

Per deep AI-cost analysis 2026-06-18:
- Realistic AI-bill reduction: **20-30%** for typical 100+ eng teams with heavy Cursor/Claude Code agent-mode usage
- Best case 40-60% for microservice arch + agentic loops + heavy adoption
- Payback at Business $1,490 tier: <3 weeks for 100+ eng teams
- Hard requirements: MCP integrated on engineer machines + schema-typed doc delivery + before/after measurement dashboard

Wedge defensible at 20-30% reduction (do NOT promise 60-80%). Acknowledge MCP setup friction and doc-quality dependency in pitch.

## Definition of Done

- [ ] **Hero copy** — `Hero.tsx:84` (delete "context layer for engineering systems" line) + `Hero.tsx:89` (rewrite subheadline to AI-bill-economics framing). New subheadline anchors on monthly AI tooling spend + MCP delivery + once-per-team cost model.
- [ ] **ProductPillars** — Pillar 1 (`ProductPillars.tsx`) rewritten: "Doc freshness, not vibes" → "Always-current architecture context for your AI agents". Mock label changes from "12 stale pages · 4 coverage gaps" to "Cursor bill: -X% on covered services after Week 2".
- [ ] **MCP section lifted** — Lift MCP angle from `FAQ.tsx:22-23` bottom → dedicated landing section between Pillars and PilotOffer. Change "ships late 2026" to "live today, install in 5 min" (MCP server already shipped per ATL-072).
- [ ] **Pilot success metric** — `PilotOffer.tsx:113-115` rewritten to Day 28 framing (per pilot architecture review 2026-06-19, ATL-075/076/077/078): "By Day 28, your before/after log shows measurable AI-query cost reduction on the 5-10 services we cover, plus N documented drift incidents caught before they grounded an AI agent on stale context. Specifically: ≥15% token-spend reduction on covered services OR ≥3 high-impact drift incidents caught. If we miss BOTH bars, your first paid month is on us." Renewal-memo-shaped. Also update `PilotOffer.tsx:25-29` deliverables list: Day 2 (connected + baseline measurement begins), Day 7 (baseline frozen + drafter outputs ready), Day 14 (MCP active, agents grounded on fresh schema), Day 28 (full before/after report).
- [ ] **Cold email template** — Rewrite First Contact opener to lead with monthly AI bill trigger event (not stale-docs trigger). Per [[first-contact-2026-06-22_2026-07-12]] section "Templates (paste-ready)".
- [ ] **Sales partner kit §9** — Updated to lead with AI-cost economics, demote runbook/incident story to secondary. File `docs/sales/sales-partner-kit.md`.
- [ ] All shipped to antatlas-navigator prod by Jun 21 EOD. Smoke test in incognito Jun 22 morning before first cold email goes out.

## Defensible vs avoid claims (paste over the desk before each demo)

**Defensible:**
- "Teams with heavy Cursor/Claude Code agent-mode usage typically see 20-35% AI-query cost reduction on covered services"
- "Payback for Business tier ($1,490/mo) usually inside 2-3 weeks for 100+ engineer teams"
- "Biggest impact on system-understanding queries and cross-service exploration"
- "Before/after measurement dashboard included in pilot"

**Avoid (will get called out on demo / due diligence):**
- "Cut your Cursor bill in half"
- "60-80% AI cost reduction"
- "Replaces Cursor/Copilot"
- "Works automatically" (MCP setup is real)

## Linked

- [[project_roadmap_v2_websummit_sf_2026_06]] — strategic context, North Star $4,500 MRR justified by this wedge
- [[project_pricing_investigation_2026_06]] — pricing trajectory $1,490 → $1,990 unlocked by validated AI-bill ROI
- [[ATL-010-story-icp-prospect-list]] — ICP retarget VP Eng → Head of AI Engineering / Staff (AI tooling) — sibling work to this story
- [[ATL-074-story-doc-schema-authority]] — schema authority architecture decision (makes the MCP delivery actually deterministic)
- [[ATL-066-story-mcp-customer-rule-artifacts]] — customer MCP setup artifacts (already shipped — reference in new landing section)
- [[ATL-072-story-mcp-jsonrpc-adapter]] — MCP server actually shipped (kills "ships late 2026" copy in FAQ)
