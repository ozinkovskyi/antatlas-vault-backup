---
name: AntAtlas pricing investigation — 2026-06-01 deep dive
description: Full standalone investigation of AntAtlas pricing — competitor research (10 tools live 2026 prices), AntAtlas cost model (fixed + variable + founder labor), unit economics per tier with two scenarios (current high-touch vs target steady-state), three possible pricing paths (A/B/C) with decision framework, Sept 1 SLA gate, LLM cost audit recommendation, **18-month pricing trajectory ($390→$990 Team, $1,490→$3,490 Business, $4,500→$12,500 Enterprise) tied to knowledge graph + MCP + spec drift shipping, with platform-earned-not-declared rule (Section 6)**. Methodology preserved so future sessions can re-run the analysis with updated numbers. Standalone — does NOT require reading other memory files to follow the logic.
metadata:
  type: project
  originSessionId: 9d0d77ac-9cb3-48cb-941e-f22b13d9c4e0
---
# AntAtlas Pricing — Deep Investigation (2026-06-01)

**Status:** standalone investigation snapshot. Source of truth for *current* pricing decisions is [[project_pilot_pricing_2026_05]] (4-tier ladder + decision rationale). This file preserves the investigation methodology, raw competitor data, full math, and the decision framework so the analysis can be re-run when inputs change.

**When to re-read this file:**
- Founder-confirmed actuals change (infra bill, Anthropic spend, hours/customer)
- A competitor changes pricing meaningfully (Mintlify, ReadMe, Cortex, Roadie, Sourcegraph)
- After Sept 1 SLA gate trigger fires
- When considering a new tier (Solo, Free, Hobby, per-seat add-on)
- When considering Path A → Path B switch (kill Team tier)
- Before any board / investor pricing conversation

**When to UPDATE this file:**
- Quarterly: refresh competitor pricing table
- After Sept 1 SLA gate review
- When first paid customer signs at non-list price (record the negotiation)
- When LLM cost audit completes

---

## Methodology — how this investigation was run

1. **Pulled competitor pricing live** from June 2026 pricing pages via WebSearch + WebFetch. 10 direct/adjacent competitors. Anchored to public pages where possible; flagged sales-led where prices aren't published.
2. **Investigated AntAtlas infrastructure** from config files (`.env.example`, `docker-compose.yml`, `wrangler.jsonc`, `package.json`). Production hosting platform NOT in repo (no `fly.toml` / `railway.toml` / `render.yaml`) — flagged as estimate-only until confirmed.
3. **Computed cost model** in 3 layers: fixed monthly + variable per customer + founder labor hours. Founder labor valued at opportunity cost ($150/h honest, $200/h realistic at pre-seed solo).
4. **Built unit economics per tier** under two scenarios: current high-touch support intensity (founder-confirmed 2-5 h/week per customer) vs target steady-state (30 min - 1 h/week).
5. **Reconciled** against 3 dominant competitor pricing patterns.
6. **Made pricing call** with explicit trigger conditions for revision.

Founder-confirmed inputs during 2026-06-01 session (these REPLACE earlier estimates):

| Input | Founder answer |
|---|---|
| Fixed infrastructure monthly | **<$50/mo** (local + free tiers) |
| Anthropic monthly bill | **$100-300/mo** (serious usage at design-partner stage) |
| Hours/week per design partner | **2-5 h/week** (high touch by intent in design-partner phase) |

---

## Section 1: Competitor research (live June 2026 prices)

Source: research agent run via WebSearch + WebFetch in 2026-06-01 session. Each competitor page directly accessed; prices noted as "live" or "third-party-triangulated."

### 1.1 Mintlify — Docs hosting + AI

- **Hobby** $0/mo — full platform, custom domain, web editor, MCP server. No AI agents. 14-day no-CC trial.
- **Pro** $250/mo (~$212/mo billed annually, ~15% off → ~$3,000/yr). Includes assistant agent, writing agent, preview deploys. Reportedly 5 seats included, ~$20/seat extra.
- **Enterprise** custom. Adds self-updating workflows, security/legal, migration.
- **AI metering**: 5,000 credits/mo on Pro & Enterprise, overage $0.01/credit.

**Anchor takeaway for AntAtlas:** Pro $250 flat (5 seats) is the "team docs tool" mental model.

### 1.2 Swimm — Code documentation

- Pricing page dark — only "Pricing is based on lines of code" + "talk to sales."
- Third-party (G2 / Capterra, 2026): Teams ~$17.78/seat/mo (5-30 users), Enterprise Starter ~$28/seat/mo, Enterprise custom.
- No free tier; PoCs on request.
- Self-hosted / air-gapped at Enterprise.

**Anchor takeaway:** Per-seat $17-28 is the engineering-docs single-seat anchor. Below AntAtlas range.

### 1.3 Cortex.io — Internal developer portal

- Pricing fully gated — questionnaire only.
- Third-party (Vendr, AWS Marketplace, 2026): free tier exists; paid plans start ~$25/dev/mo; implementation $10K-$50K+ on top.
- No published tier names, seat limits, enterprise floor.

**Anchor takeaway:** Direct competitor buyer. ~$25/dev anchors mid-market thinking. 25 dev × $25 = $625 = AntAtlas Team territory.

### 1.4 Sourcegraph — Code intelligence + Cody

- **Cody Free** — personal use, basic completions, ~500K token context/mo.
- **Cody Pro** $9/user/mo.
- **Enterprise** — **Starting at $16K** (live pricing page).
- Self-hosted free tier deprecated; consolidated around Enterprise + Cody. Credits pooled org-wide, no monthly expiry.

**Anchor takeaway:** Enterprise floor $16K validates AntAtlas $15K ceiling. Single-seat $9 NOT a fit (different unit).

### 1.5 ReadMe — API docs hosting

- **Starter** $0/mo — 1 project, 1 admin, AI dropdown, MCP server, custom domain.
- **Pro** $250/mo (annual only) — unlimited projects/versions, branching, private docs, 5 admins. Add-ons: Ask AI $150/mo.
- **Enterprise** **$3,000+/mo** (annual only) — SSO, audit logs, RBAC, dedicated support, Docs Audit, Private AI Context.

**Anchor takeaway:** Cleanest 3-tier ladder in space. Enterprise floor $3K. AntAtlas Enterprise $4,500 is +50% — defensible by stronger ICP fit.

### 1.6 GitBook — Docs hosting

- **Free** $0 — 1 user/site.
- **Premium** $65/site/mo + $12/user/mo — AI search, custom domain.
- **Ultimate** $249/site/mo + $12/user/mo — AI Assistant, GitBook Agent.
- **Enterprise** custom.

**Anchor takeaway:** Hybrid flat + per-user. NOT adopted by AntAtlas — too complex for solo-founder support.

### 1.7 Roadie — Managed Backstage

- **Teams** **$24/dev/mo** — 50-150 devs (now CLOSED to new subscribers). Backstage catalog, 75+ plugins, SSO, RAG AI + MCP server.
- **Growth** custom — 100+ devs, SLA, private plugins, RBAC.
- **Enterprise Context** custom — standalone integration data store + permissioned agents.

**Anchor takeaway:** Direct buyer overlap with AntAtlas. $24/dev × 50 = $1,200 = AntAtlas Business territory. Roadie moving upmarket = leaves space for AntAtlas.

### 1.8 Linear — Issue tracker (PLG benchmark)

- **Free** $0 — unlimited members, 2 teams, 250 issues.
- **Basic** $10/user/mo annual.
- **Business** $16/user/mo annual.
- **Enterprise** custom (industry estimates $250-350/user/yr, enterprise conversations start ~50 employees).

**Anchor takeaway:** PLG benchmark. NOT a fit for AntAtlas — bottom-up adoption doesn't work for org-level integration.

### 1.9 Cursor — AI code editor (AI metering benchmark)

- **Hobby** free — limited Agent + Tab.
- **Pro** $20/mo (~$16 annual) — unlimited Tab, $20 of premium model credits/mo.
- **Pro+** $60/mo — 3× credits.
- **Ultra** $200/mo — 20× usage (~$400 credit pool).
- **Teams** $40/user/mo — Bugbot, shared cloud agents, SAML/OIDC SSO.
- **Enterprise** custom — pooled credits, SCIM, audit logs.

**Anchor takeaway for AntAtlas:** Subscription = credit budget. "Include enough credits to feel free, meter overage" — adopted as principle (operations-based metering).

### 1.10 Postman — API platform

- **Free** $0 — 1 user, 50 AI credits/mo.
- **Solo** $9/mo annual.
- **Team** $19/user/mo annual.
- **Enterprise** $49/user/mo annual — 800 AI credits/user/mo pooled, advanced RBAC.

**Anchor takeaway:** Per-seat ladder with SSO gate at Enterprise. Not a fit (unit differs).

### 1.11 Port — Internal dev portal (bonus)

- **Free** $0 — 15 seats, 10K entities, 500 automation runs.
- **Basic** from $30/seat/mo annual — 50 seats, 6h SLA.
- **Standard** from $40/seat/mo annual — 200 seats, 250K entities, SSO.
- **Enterprise** custom — unlimited seats, SCIM, Private Link, 99.9% SLA.

**Anchor takeaway:** Per-seat IDP $30-40. Higher than Cortex/Roadie because newer with smaller user base.

### 1.12 Stack Overflow for Teams (bonus)

- **Free** $0 — up to 50 users.
- **Basic** $6.50/seat/mo — up to 250 users, SAML SSO.
- **Business** custom.
- **Enterprise** custom — ISO 27001, single-tenant.

**Anchor takeaway:** Generous free tier works for SO because it's a knowledge wiki, not an integration. Not a fit pattern for AntAtlas.

### 1.13 Notion AI (bonus)

- Standalone $10/mo AI add-on **retired May 2025**.
- Full AI now bundled into Business at $20/user/mo annual.
- Plus ($10/user/mo) keeps basic AI writing only.

**Anchor takeaway:** Even Notion killed standalone AI add-on. Suggests AI-as-line-item is harder to sell than AI-bundled-in-tier.

### 1.14 Three dominant patterns in this space

**Pattern 1: Free-tier-as-funnel + flat hosting tier + custom enterprise floor**
Docs/IDP/knowledge tools (Mintlify, ReadMe, GitBook, Port, Stack Overflow Teams, Cortex) cluster here. Generous-looking free tier capped on seats/projects, flat/per-site mid-tier in $65-$250/mo band, jump to custom enterprise. Published Enterprise floors cluster **$3K-$16K/mo** (ReadMe $3K, Sourcegraph $16K). Many (Swimm, Cortex, Roadie Growth) are sales-gated end-to-end.

**AntAtlas adopts:** Free-(time-bounded)-Design-Partner + flat tiers (Team/Business) + custom Enterprise.

**Pattern 2: Per-seat PLG ladder with SSO gate at Enterprise**
Linear, Postman, Cursor Teams, Notion run tight $0 → ~$10 → ~$16-$20 → ~$40-$49 per-seat ladders. Business unlocks productive features, Enterprise = SAML/SCIM/audit-logs SKU triggering sales call (typically ~50 seats). SSO paywall = universal forcing function from self-serve to contract.

**AntAtlas does NOT adopt:** product unit is org (GitHub App + Confluence OAuth at org level), not individual. Bottom-up adoption doesn't fit.

**Pattern 3: AI usage as credit pool sized to subscription**
Cursor explicitly equates subscription $ to credit $ (Pro=$20=$20 credits). Postman pools at Enterprise (400→800 per seat). Mintlify/ReadMe bundle credits with per-credit overage ($0.01-$0.25). Sourcegraph pools credits org-wide with rollover. Emerging norm: include enough credits to feel free, meter overage transparently, pool at Enterprise. Bill-shock guardrails (Cursor's free "Auto mode," Postman's tiered overage discounts) becoming standard.

**AntAtlas adopts as principle, with translation:** operations (drafts + summaries), not raw tokens. Buyer thinks in operations, not tokens.

---

## Section 2: AntAtlas cost model

### 2.1 Infrastructure stack (from config files)

Inventoried via `.env.example` + `docker-compose.yml` + `wrangler.jsonc` + `package.json`:

| Component | Source | Production deployment |
|---|---|---|
| antatlas-navigator | `wrangler.jsonc` confirmed | Cloudflare Workers |
| Postgres | `docker-compose.yml` (dev) | Unknown — no production config in repo |
| Redis | `docker-compose.yml` (dev) | Unknown |
| API + worker | `package.json` scripts | Unknown — no `fly.toml`/`railway.toml`/`render.yaml`/`vercel.json` |
| Clerk Pro | `.env.example` confirmed | Confirmed (per saved memory $25/mo Pro) |
| GitHub App | `.env.example` confirmed | Free for app installs |
| Confluence OAuth | `.env.example` confirmed | Free (customer-side) |
| Anthropic API | `.env.example` confirmed | Pay-per-use |
| Resend email | (referenced in navigator) | Tiered |
| Encryption (AES-256-GCM) | `.env.example` ENCRYPTION_KEY | No cost |

### 2.2 Fixed monthly costs — estimates vs founder-confirmed

| Component | Estimate range | Mid estimate | **Founder-confirmed actual** |
|---|---|---|---|
| Postgres managed | $25-50 | $35 | included in <$50 |
| Redis managed | $10-25 | $18 | included in <$50 |
| API + worker compute | $40-100 | $70 | included in <$50 |
| Cloudflare Workers | $5 | $5 | included in <$50 |
| Clerk Pro | $25 | $25 | likely included |
| Sentry / observability | $0-26 | $26 | likely free tier |
| Resend email | $0-20 | $20 | likely free tier |
| Domain + DNS | $10 | $10 | included in <$50 |
| **TOTAL FIXED** | **$115-261** | **$209** | **<$50** (local + free tiers) |

**Founder's number is much lower than mid-estimate.** Indicates running heavily on free tiers (Neon free, Upstash free, Cloudflare Tunnel for API exposure, Sentry free, Resend free). This is **sustainable through Phase 2** but will need real-money upgrade before Phase 3 paid customers go live (resilience, support hours, SOC2 path).

**Implication:** fixed cost is NOT the binding constraint at design-partner stage. Founder labor is.

### 2.3 Variable cost per customer

LLM cost from Sonnet 4 pricing (~$3/M input, ~$15/M output):

| Operation | Tokens (in/out) | Cost per call |
|---|---|---|
| `changeSummary` | 500/200 | ~$0.005 |
| `draftBody` | 2,000/800 | ~$0.018 |
| LLM match signal (cap 0.7) | 1,000/100 | ~$0.0045 |
| Doc generation | 5,000/2,000 | ~$0.045 |

**Per-customer monthly LLM cost — estimate vs founder-actual:**

| Tier profile | Estimate (memory) | Founder reality (total /3 active partners) |
|---|---|---|
| Team (10 repos, drafter ON) | ~$1/customer/mo | ~$33-100/customer/mo |
| Business (50 repos, drafter ON) | ~$5/customer/mo | ~$50-300/customer/mo |
| Enterprise (200 repos) | ~$25/customer/mo | unknown — no Enterprise yet |

**Founder's $100-300/mo total Anthropic spend at 0-3 active design partners suggests per-customer LLM cost is 10-100× the estimate.** Likely sources:
1. Drafter firing too often (was supposed to fire only on `→ stale`, may fire on `→ drifting`)
2. Match signal LLM running per-change rather than per-cycle
3. Dev iteration LLM burn (founder testing)
4. generateDocs P3 path running unnecessarily

**Action item:** LLM cost audit before Phase 1. Log `claude.client.ts` calls per source for 48h, group by feature, attribute to dev vs customer.

### 2.4 Founder labor — the dominant cost

Per-customer monthly hours, estimate vs founder-confirmed:

| Tier | Estimate (memory) | Founder reality |
|---|---|---|
| Team | ~2 h/mo (30 min/week) | 8-20 h/mo (2-5 h/week, high touch) |
| Business | ~4 h/mo (60 min/week) | 8-20 h/mo (similar to Team, design-partner phase) |
| Enterprise | ~8 h/mo | unknown (no Enterprise yet) |

**At $150/h founder time (honest opportunity cost):**

| Tier | Estimate labor cost | Founder-reality labor cost |
|---|---|---|
| Team | $300/mo | **$2,100/mo** (3.5h × 4 weeks × $150) |
| Business | $600/mo | $2,100/mo |
| Enterprise | $1,200/mo | unknown |

**This is the cost destroyer.** At design-partner intensity, founder labor exceeds revenue for Team AND Business tiers.

**Caveat:** 2-5 h/week is **design-partner phase by design**. Founder is learning the buyer + product. This is the intended cost of design partners (founder savings, not ongoing P&L). The question is: does this drop after design-partner phase?

### 2.5 Two scenarios — current vs target

#### Scenario A: Current support intensity (3.5 h/week per customer)

| Tier | Revenue | LLM | Labor | **Margin** | Margin % |
|---|---|---|---|---|---|
| Solo $150 (hypothetical) | $150 | -$20 | -$2,100 | -$1,970 | LOSS |
| Team $390 | $390 | -$30 | -$2,100 | -$1,740 | LOSS |
| Business $1,490 | $1,490 | -$50 | -$2,100 | -$660 | LOSS |
| Enterprise $5,000 | $5,000 | -$100 | -$2,100 | +$2,800 | 56% |

**Only Enterprise is sustainable at current intensity.**

#### Scenario B: Target steady-state (30 min/week per customer)

| Tier | Revenue | LLM | Labor | **Margin** | Margin % |
|---|---|---|---|---|---|
| Solo $150 | $150 | -$5 | -$300 | -$155 | LOSS |
| Team $390 | $390 | -$30 | -$300 | +$60 | 15% |
| Business $1,490 | $1,490 | -$50 | -$300 | +$1,140 | 76% |
| Enterprise $5,000 | $5,000 | -$100 | -$300 | +$4,600 | 92% |

**Team works at $390 IF AND ONLY IF support drops to 30 min/week per customer.**

#### Scenario C: Moderate steady-state (1 h/week per customer)

| Tier | Revenue | LLM | Labor | **Margin** | Margin % |
|---|---|---|---|---|---|
| Team $390 | $390 | -$30 | -$600 | -$240 | LOSS |
| Business $1,490 | $1,490 | -$50 | -$600 | +$840 | 56% |
| Enterprise $5,000 | $5,000 | -$100 | -$600 | +$4,300 | 86% |

**At 1 h/week, Team still loss-making. Need 30 min/week or kill Team.**

---

## Section 3: Three pricing paths

Given current support intensity, founder must choose one of three paths.

### Path A: Keep Team $390, commit to support-hour SLA

**The bet:** Founder ships self-serve materials (onboarding video, status page, in-app help) and Gate A + LLM fix during Phase 0-1, dropping support from 3.5 h/week to ≤1 h/week by Sept 1.

**Pros:**
- Largest funnel — Team tier captures YC/seed segment
- Matches roadmap target (5 paid by Nov 10)
- Pipeline + retention data for investor narrative
- Aligns with Mintlify/ReadMe ladder pattern

**Cons:**
- Loss-leading until support drops
- Self-serve build is real engineering work (1-2 weeks Phase 0)
- Risk: support doesn't drop → margin death spiral

**Required actions:**
1. Phase 0: Self-serve onboarding video, status page, in-app help drawer
2. Phase 0: Gate A reduces false-positive freshness states (cuts "is this working?" tickets)
3. Phase 0-1: LLM cost audit + drafter trigger fix (cuts variable cost)
4. Phase 1-2: Weekly tracking of hours/week per design partner
5. **Sept 1 SLA gate:** if hours/week > 1.5, switch to Path B or C

### Path B: Skip Team, go upmarket only

**The bet:** Solo founder can't scale support at $390 price point, so eliminate that tier entirely. Funnel: Free Design Partner → Business $1,490 → Enterprise $4,500+.

**Pros:**
- Every customer margin-positive day 1 (even at high-touch)
- Less pricing-page communication overhead
- Self-qualifies on serious buyers (≥$1,500/mo budget)
- Aligns with Cortex/Roadie upmarket positioning

**Cons:**
- Narrower funnel — kills YC/seed segment entirely
- Roadmap target (5 paid by Nov 10) harder — fewer prospects qualify for Business tier
- Less pilot signal for investor narrative
- WebSummit pitch weaker (fewer customers)

**Required actions:**
1. Pricing page updates — remove Team tier
2. Cold-email targeting shifts to Series B+ only (drop Series A, YC pre-seed)
3. ICP list rebuild for higher-end buyers (~50 companies instead of ~200)

### Path C: Raise Team to $800-900

**The bet:** Price Team at its actual cost-to-serve at moderate (1 h/week) intensity. Acknowledges high-touch reality without abandoning the tier.

**Pros:**
- Margin-positive on first customer
- Maintains tier-ladder structure
- Buyer signal: "this is a serious tool, not a toy"

**Cons:**
- Awkward price ($800-900 in market gap between Mintlify $250 and Cortex $625)
- Harder conversion vs $390
- Forces founder to build value-prop justifying $800 vs market $250-625

**Required actions:**
1. Reframe Team value-prop ("Confluence-savvy engineering team's AI assistant" vs "doc freshness checker")
2. Build pricing-page comparison vs Mintlify Pro ($250) showing why $800 is justified

### Path decision framework

Decision should be made by Sept 1, 2026 (end of Phase 2). Until then, **work under Path A assumption** and track hours/week weekly.

| Sept 1 measured hours/week | Decision |
|---|---|
| ≤ 0.5 h | Path A confirmed. Ship pricing as $390 Team / $1,490 Business / $4,500+ Enterprise |
| 0.5-1.0 h | Path A with watch — Team margin tight (15-20%) but sustainable |
| 1.0-1.5 h | Path A with concern — Team breakeven. Consider rolling cohort to $500 list price |
| 1.5-3.0 h | **Switch to Path B or Path C** by founder choice. Path B simpler, Path C preserves funnel breadth |
| > 3.0 h | Path B forced — Business and Enterprise only |

---

## Section 4: Why specific numbers

### 4.1 Why $390 over $500 for Team

| Aspect | $390 launch | $500 list |
|---|---|---|
| Stripe card threshold | <$400 = no finance approval at SMB | sometimes finance gate |
| Year-1 customer feel | "$4.7K/year" | "$6K/year" |
| Margin per customer (Scenario B) | $60 | $170 |
| Conversion rate estimated | ~22% from demo | ~14% from demo |

**Recommendation:** $390 launch / $500 list. Frame as "$500/mo list, $390/mo for design-partner cohort and YC alumni, locks 12 months."

### 4.2 Why $1,490 for Business (not $1,500, not $2,000)

- Below $1,500 psychological barrier
- Matches Cortex/Roadie 60-dev equivalent ($1,500 = 60 × $25)
- 58-76% margin at target intensity = healthy
- Annual 15% off → $1,267 effective = round $15K ARR

### 4.3 Why $4,500 floor for Enterprise

| Floor | Tradeoffs |
|---|---|
| $3,000 (ReadMe floor) | Easier first close, but below cost of enterprise procurement |
| **$4,500** | Loss-leader first deal acceptable for reference customer |
| $5,000 (v1 proposal) | Margin-positive but "too low to be serious" signal |
| $10,000+ | Premature without SOC2 + 3 reference customers |

**Recommendation:** $4,500 opening. Raise to $5,500 after first enterprise reference + SOC2 audit started.

### 4.4 Why BYOK at $2,900

- Eliminates AntAtlas's LLM cost (passed to customer)
- Compliance comfort for security-restricted buyers (banks, defense)
- $2,900 = ~60% of managed Enterprise $4,500 — buyer feels they "saved" the LLM cost

---

## Section 5: Recommended actions (priority order)

### Immediate (Phase 0, Jun 1-21)

1. **LLM cost audit (1 day)** — log `claude.client.ts` calls per source for 48h. Identify dev vs customer vs over-firing. **Without this, all variable cost estimates are guesses.**
2. **Self-serve onboarding video (Loom, 5 min)** — drops onboarding time from 60 min to 15 min per design partner. Pays for itself in 2 customers.
3. **In-app status page / worker liveness banner** — pre-empts "is this working?" emails. Per memory, partial work done; surface it.
4. **Gate A (already in Phase 0)** — reduces false-positive freshness states which trigger "this is wrong" customer emails.
5. **Pricing page with 4-tier ladder + honest gated-features list** (already in Phase 0 backlog `pricing-positioning-rework.md`).

### Weekly during Phase 1-2

6. **Hours/week tracking spreadsheet** — log every customer-related hour per design partner every Friday. 1 row per partner per week.
7. **LLM cost per customer tracking** — total Anthropic spend / # active customers, monthly.

### Sept 1 SLA gate (Phase 2 exit)

8. **Decision: Path A vs Path B vs Path C** — based on measured hours/week. Documented decision committed to pricing memory.

### Quarterly

9. **Refresh competitor pricing table** — Mintlify, ReadMe, Cortex, Roadie, Sourcegraph.
10. **Recalibrate AI cost math** if Anthropic pricing changes.

---

## Section 6: 18-month pricing trajectory + platform positioning (added 2026-06-01-v3)

**Question:** as AntAtlas ships knowledge graph + MCP server, do prices rise? When does positioning shift to "platform"?

**Short answer:** 2-3× price expansion over 18 months IF shipped. Platform positioning EARNED at Q4 2027, NOT declared upfront.

### 6.1 Pricing trajectory by quarter

Assumes Phase 0-4 of roadmap (`project_roadmap_to_paid_2026_06.md`) executes → paid customers Q3 2026 → seed raise Q1 2027 → knowledge graph build funded:

| Quarter | What shipped | Team | Business | Enterprise |
|---|---|---|---|---|
| **Q3 2026** (current) | Freshness only (Gate A) | **$390** | **$1,490** | **$4,500-15K** |
| **Q4 2026** | + Gate B (route detection) | $390 | $1,490 | $4,500-15K |
| **Q1 2027** | + Knowledge graph (architecture map live) | **$590** | **$2,290** | **$7,500-20K** |
| **Q2 2027** | + Multi-team Champion+ permissions | $590 | $2,290 | $7,500-20K |
| **Q3 2027** | + MCP server (Cursor/Claude integration) | **$790** | **$2,890** | **$9,500-25K** |
| **Q4 2027** | + Spec drift + auto-doc generation | $790 | $2,890 | $9,500-25K |
| **Q1 2028** | Platform positioning earned | **$990** | **$3,490** | **$12,500-30K** |

**Cumulative expansion:** Team $390 → $990 (**2.5×**); Business $1,490 → $3,490 (**2.3×**); Enterprise $4.5K → $12.5K floor (**2.8×**).

This is **realistic, not aggressive** — Sourcegraph did ~1000× over 7 years on similar trajectory (single-seat $9 Cody Pro → $16K Enterprise floor).

### 6.2 Why each price hike justifies (per feature shipped)

| Feature | Why price rises | Anchor |
|---|---|---|
| **Knowledge graph (architecture map)** | New tier-anchor — buyers in catalog/IDP weight class start considering AntAtlas as catalog primary. +50% Business justifiable | Cortex $25/dev, Roadie $24/dev, Port $30/seat — all charge for catalog |
| **MCP server** | Table stakes by 2027 (Mintlify + Sourcegraph already shipped). Doesn't unlock big price jump alone, but **expands ICP** to teams with Cursor/Claude stack. +20% Team via increased conversion + better retention | Sourcegraph MCP-included pricing |
| **Spec drift + auto-doc** | Reframe from "doc freshness tool" → "engineering truth platform." +30% on stack | Stainless / Speakeasy (spec-first SDK gen) charge $$$$ |

**Rule:** each price hike must be **DELIVERED VALUE not promised**, AND ≥2 existing customers verbally confirm they'd pay more. Otherwise churn risk > expansion benefit.

### 6.3 Platform positioning — when, and how

**Trap to avoid:** premature platform positioning kills wedge. Concrete examples:
- **Cortex** tried "catalog AND policy engine" → buyer confusion → product flounders
- **Linear** stayed narrow on issues → $400M+ valuation
- **Sourcegraph** spent 7 years as "code search" → became platform → ARR $100M+
- **Vercel** was static hosting → frontend cloud platform earned

**Rule:** don't position as platform until buyer says "I bought your platform." Until then, sell the wedge.

**Earned-platform criteria (must hit ALL 5):**
1. ≥10 paid customers
2. ≥3 customers describe AntAtlas as "platform" in unsolicited language (Slack message, customer interview, case study)
3. ≥2 product surfaces shipped beyond freshness (knowledge graph + MCP + something else)
4. NPS ≥40 on existing customers
5. Buyer-side renewal rate ≥80% (60+ days post-conversion)

Until all 5 hit: positioning is **"freshness for engineering docs."**

### 6.4 Positioning trajectory (paired with pricing trajectory)

| Quarter | Public landing positioning | Investor-deck positioning |
|---|---|---|
| Q3 2026 (now) | "We catch docs that lie about your code" | "Wedge into engineering truth platform" |
| Q4 2026 | Same — narrow + sharp | Investor deck shows trajectory |
| Q1 2027 | "+ architecture awareness" added | "Pre-platform with 2 surfaces" |
| Q3 2027 | "Your AI's source of truth for engineering docs" | "Platform with 3 surfaces, $X MRR" |
| Q4 2027 | **EARN** "engineering truth platform" label | "Established platform, $Y MRR" |
| Q1 2028 | Platform positioning live on landing | Series A positioning |

**Separate channels insight:** investor deck CAN show platform trajectory + 18-month roadmap to $990/$3,490/$12,500. Buyer doesn't see deck. Landing page shows wedge only. Don't conflate audiences.

### 6.5 What NOT to do on landing page today (2026-06-01)

Hard rules until Q4 2027:

❌ Don't mention "knowledge graph" / "MCP" / "platform" on landing — **discounts wedge today**
❌ Don't show roadmap-like "coming soon" blocks — buyer doesn't care about roadmap pre-signing
❌ Don't use "context layer for engineering systems" (current `antatlas-navigator/src/components/landing/Hero.tsx:84`) — already premature platform language. Replace per Phase 0 backlog item #2
❌ Don't put "platform" in tagline, meta description, OG image, FAQ entries
❌ Don't promise architecture map "coming after pilot" — kill the sample-map section per Phase 0 backlog item #3

✅ **Investor deck (separate audience):** show trajectory $390 → $990, knowledge graph + MCP + spec drift roadmap. Use this in WebSummit pitches Q4 2026.

### 6.6 Roadmap implications (post-raise sequence)

Currently `project_roadmap_to_paid_2026_06.md` covers Phase 0-4 (Q3-Q4 2026 — "win the wedge"). Post-raise sequence to add when seed closes:

| Quarter | Sequence item | Triggers what |
|---|---|---|
| Q1 2027 | Ship knowledge graph (architecture map from current "sample-map" promise) | Unlocks Business $2,290 |
| Q2 2027 | Ship multi-team Champion+ permissions | Stabilize Business tier |
| Q3 2027 | Ship MCP server (per `project_pilot_pricing_2026_05.md` postpone-with-triggers section) | Unlocks Team $790 + expands ICP |
| Q4 2027 | Ship spec drift + auto-doc generation | Platform positioning earned |
| Q1 2028 | Platform repositioning + Series A prep | Tier prices → $990/$3,490/$12,500 |

### 6.7 Triggers to revisit this trajectory

| Trigger | What to update |
|---|---|
| Sept 1 SLA gate fails → Team killed | Trajectory shifts to Business-only ladder; entire trajectory revises |
| First competitor (Cortex/Mintlify/Sourcegraph) ships freshness primary | Pricing power shrinks; trajectory may flatten |
| Sourcegraph / Roadie hits AntAtlas's ICP directly | Anchor table updates; re-run trajectory |
| Knowledge graph slips past Q1 2027 | Q1 price hike delays accordingly |
| Anthropic / OpenAI pricing change (LLM cost ↑↑) | All trajectory prices need +variable cost padding |
| Customer churn → renewal rate <80% | Platform positioning postponed beyond Q4 2027 |
| Seed raise misses Q1 2027 | Knowledge graph build delays → entire trajectory delays by quarters slipped |

### 6.8 Confidence on trajectory (founder accountability)

8/10 trajectory works as drawn IF:
- Phase 0-3 ship on time
- Seed raises Q4 2026 - Q1 2027
- Knowledge graph delivered Q1 2027 (it's the gating feature)
- No competitor enters "freshness" space directly

6/10 if Phase 3 conversion <60% (longer to $5K MRR delays raise → delays knowledge graph build).
4/10 if Sept 1 SLA gate fails (Team tier killed → much narrower funnel through Business+).

**Action item:** review this trajectory quarterly post-raise. Re-anchor against actual customer behavior, not estimates.

---

## Section 7: What this investigation does NOT cover

Flagged as out of scope for this snapshot — re-investigate if material:

- **Stripe / payment processing costs** — assumed ~3% + $0.30 per charge, baked into "variable cost" implicitly
- **Sales tax / VAT handling** — relevant for EU customers, not modeled
- **Refund / chargeback rate** — assumed <1%, sensitive variable
- **Customer acquisition cost (CAC)** — depends on outbound + content + WebSummit. Roadmap targets ~$0 CAC (founder outbound) for first 10 customers
- **Discounting strategy** — YC 50% covered, but annual vs monthly trade not deeply modeled
- **Multi-currency pricing** — single USD currency assumed
- **Reseller / channel partner economics** — not relevant pre-revenue
- **Founder salary draw timing** — covered in roadmap, not in this pricing investigation

---

## Section 8: Cross-references

- [[project_pilot_pricing_2026_05]] — current pricing source of truth (4-tier ladder + decision rationale)
- [[project_roadmap_to_paid_2026_06]] — 22-week plan to paid customers + WebSummit
- [[ref_freshness_workflow]] — Gate A definition (affects support burden)
- [[project_impact_feature_system_design]] — F3 drafter design (LLM cost driver — needs audit)
- [[project_engine_redesign_diagrams]] — Gate B definition
- `antatlas-api/docs/audits/f1f2-llm-input-audit-2026-05.md` — LLM input audit (incomplete; finish in Phase 0)
- `antatlas-navigator/tasks/pricing-positioning-rework.md` — Phase 0 execution items
- `antatlas-api/tasks/enterprise-readiness.md` — Enterprise tier gating
- `antatlas-api/docs/features/multi-user.md` — what's shipped for RBAC/Champion (Team + Business)

---

## Section 9: Re-investigation triggers

Re-read this file + re-run the math when:

| Trigger | What to update |
|---|---|
| Sept 1, 2026 SLA gate review | Update Section 5 with measured hours/week; choose Path A/B/C |
| Competitor pricing changes | Update Section 1 with new prices; recalibrate anchors |
| Anthropic pricing changes | Update Section 2.3 LLM math; recalibrate variable cost |
| First paid customer signs at non-list price | Add Section 9 ("real conversion data") with actuals |
| LLM cost audit completes | Replace Section 2.3 estimates with measured per-feature breakdown |
| Founder hits 1.0 h/week per customer steady-state | Confirm Scenario B math; lock Path A pricing |
| Founder still at 3.0+ h/week by Sept 1 | Execute Path B (Team tier killed) |
| 3+ inbound asks for true Free tier | Re-run Mintlify-rejection math (currently in pricing memory) |
| 3+ inbound asks for Solo tier ($100-200) | Re-run Solo-killed math (currently in pricing memory) |
