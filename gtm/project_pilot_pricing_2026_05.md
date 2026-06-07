---
name: AntAtlas pricing model — snapshot 2026-06-01-v2 (cost-truthful)
description: 4-tier ladder ($0 Design Partner / $390 Team / $1,490 Business / $4,500+ Enterprise, $2,900 BYOK) derived from explicit unit-economics math including founder labor. Solo $150 killed — loss-making at honest founder-time valuation. Operation-based AI metering. Preserves rejection of Mintlify-shape free-hobby + doc-storage + MCP-proactive-build + integration-breadth from earlier sessions. Anchored to competitor research: Roadie $24/dev, Cortex ~$25/dev, Mintlify Pro $250, ReadMe Pro $250, Sourcegraph Enterprise $16K floor.
metadata:
  type: project
  originSessionId: 398379dd-bc08-44e2-bdc8-4ca75e89dc95
---
# AntAtlas Pricing Model — Snapshot 2026-06-01-v2 (cost-truthful)

**Last updated:** 2026-06-01-v2 (supersedes 2026-06-01-v1 which had a 5-tier ladder including Solo $150).

**Latest call:** 4-tier ladder. Design Partner ($0, 4 weeks) → **Team $390/mo** → **Business $1,490/mo** → **Enterprise $4,500/mo floor** (or $2,900/mo BYOK). Operation-based AI metering. NO Solo, NO free-forever, NO doc-storage, NO proactive integrations beyond GitHub+Confluence.

**What changed from v1 (and why):**
- **Killed Solo $150** — unit economics show it's loss-making at honest founder-time valuation. 30 min/week support × 4 weeks × $150/h founder time = $150/mo labor cost = entire revenue. See "Why Solo killed" section.
- **Renamed Startup → Team, price $500 → $390** — under-$400 Stripe-card-friendly; matches Roadie 15-dev anchor; YC-stage affordable. List price $500, launch-cohort discount to $390 preserves anchor for later upsell.
- **Renamed Scale-up → Business, price $2,000 → $1,490** — below $1,500 psychological; matches Cortex/Roadie 60-dev anchor; 65% margin still healthy.
- **Lowered Enterprise floor $5,000 → $4,500** — $5K too high for first enterprise close; $3K (ReadMe floor) too low for procurement cost. $4,500 opens room to negotiate up.

**What was preserved from v1:**
- Three gates A/B/C still gate tiers
- Operation-based AI metering (drafts/summaries, not tokens)
- BYOK option for Enterprise ($2,900/mo)
- YC 50% discount mechanism (applied to Team only now, not Solo)
- All rejected scope (doc storage / MCP proactive / GitLab+Notion+GitBook integrations)
- Churn-pain test, Mintlify-rejection reasoning

---

## Tier matrix (4 tiers, 2026-06-01-v2)

| Tier | Target buyer | Subscription | Included AI quota / mo | Overage | Billing |
|---|---|---|---|---|---|
| **Design Partner** | First 3–5 pilots | **$0** for 4 weeks | unlimited "fair use" | none | Pilot agreement; post-pilot price (Team or Business) named upfront |
| **Team** | VPE / Director at YC / Seed / Series A. 10–25 engineers, 10–25 repos, 1–5 Confluence spaces | **$390 / mo** launch (list $500) | 100 drafts + 500 summaries + unlimited match signals | $0.50/draft, $0.05/summary | Card, monthly, 30-day cancel |
| **Business** | VPE at Series B+. 25–100 engineers, 25–100 repos, multi-team | **$1,490 / mo** | 400 drafts + 2,000 summaries | $0.40/draft, $0.04/summary | ACH, quarterly or annual (15% off annual) |
| **Enterprise** | 100+ engineers, compliance/SOC2/SSO required | **$4,500 – $15,000 / mo** (negotiated) OR **BYOK $2,900/mo** flat + customer pays Anthropic | Custom quota or BYOK | Volume rate card or pass-through | Annual PO, MSA, dedicated AM |

**YC / accelerator discount on Team tier:** 50% off first 12 months in active batch.

**Public lead-magnet (NOT a tier):** Free `/audit` route — one-time public-URL freshness report. Email gated. Marketing surface, not a product tier. Labeled "AntAtlas Audit" to prevent confusion with paid product.

---

## Cost model — what AntAtlas actually pays to run (2026-06-01-v2)

**Source data:** infrastructure config files in repos (Cloudflare Workers confirmed via `wrangler.jsonc`, Postgres/Redis via `docker-compose.yml`, Clerk + Anthropic + Confluence OAuth + GitHub App via `.env.example`). No `fly.toml` / `railway.toml` / `render.yaml` committed — actual production hosting platform NOT verified from code. Numbers below are mid-range estimates and need founder-confirmation.

### Fixed monthly costs (do not scale with customer count)

| Component | Range | Mid-point | Notes |
|---|---|---|---|
| Postgres managed (Neon / Railway Pro / Supabase) | $25-50 | $35 | Pre-50-customer-stage tier |
| Redis managed (Upstash / Railway) | $10-25 | $18 | BullMQ queue volume |
| API + worker compute | $40-100 | $70 | 2 services × 1-2 vCPU × 1-2 GB RAM |
| Cloudflare Workers (navigator) | $5 | $5 | Workers Paid plan |
| Clerk Pro | $25 | $25 | Flat under 10K MAU |
| Sentry / observability | $0-26 | $26 | Team plan worth it past 3 customers |
| Resend email | $0-20 | $20 | Pro plan for deliverability |
| Domain + DNS | $10 | $10 | Amortized |
| **TOTAL FIXED** | **$115-261** | **~$209/mo** | |

**Critical assumption to verify with founder:** actual current monthly bills for all of the above. If real number is $400+/mo (e.g., AWS production cluster), Team tier margin collapses.

### Variable cost per customer (scales with each new customer)

| Customer profile | LLM ops/mo | LLM cost | Compute marginal | Email/notif | **Total variable** |
|---|---|---|---|---|---|
| Team customer (10 repos, drafter ON) | 90 summ + 30 drafts + 60 match | $1.00 | $4 | $0.50 | **~$5.50/mo** |
| Business customer (50 repos, drafter ON) | 360 summ + 150 drafts + 300 match | $5.00 | $10 | $1 | **~$16/mo** |
| Enterprise customer (200 repos) | 1500 summ + 750 drafts + 1500 match | $25 | $25 | $2 | **~$52/mo** |

**LLM is NOT the main variable.** Compute + overhead dominate at low-end; LLM only meaningful for Enterprise.

### Founder labor — the cost destroyer for low tiers

The cost no tier matrix shows. Founder time on customer-related work valued at opportunity cost (what 1 hour of growth-focused work would yield). At pre-seed solo-founder stage: **$150/h is honest, $200/h is realistic if outbound is producing.**

| Tier | Onboarding (one-time, amortized over 12 mo) | Weekly support | Monthly hours per customer | Labor cost at $150/h |
|---|---|---|---|---|
| Team | 60 min × 1/12 = 5 min | 30 min × 4 = 2h | ~2.1 h/mo | **$315/mo** |
| Business | 90 min × 1/12 = 8 min | 60 min × 4 = 4h | ~4.1 h/mo | **$615/mo** |
| Enterprise | 180 min × 1/12 = 15 min | 120 min × 4 = 8h | ~8.3 h/mo | **$1,245/mo** |

**Critical assumption to verify with founder:** actual hours/week spent per current design partner. If <30 min/week per Team customer (true self-serve), labor cost halves and margin doubles. If >4h/week, Team tier collapses.

---

## Unit economics per tier (the cost-truth table)

Putting fixed + variable + labor together:

| Tier | Revenue | Variable | Labor (at $150/h) | **Marginal margin** | Margin % |
|---|---|---|---|---|---|
| ~~Solo $150~~ (killed) | $150 | -$3 | -$150 | **-$3** | **-2% LOSS** |
| **Team $390** | $390 | -$6 | -$315 | **+$69** | **18%** |
| **Team $500** (list) | $500 | -$6 | -$315 | **+$179** | **36%** |
| **Business $1,490** | $1,490 | -$16 | -$615 | **+$859** | **58%** |
| **Enterprise $5,000** (mid) | $5,000 | -$52 | -$1,245 | **+$3,703** | **74%** |
| **Enterprise $10,000** | $10,000 | -$52 | -$1,245 | **+$8,703** | **87%** |

**Breakeven analysis at Team $390:**
- 1 Team customer covers: $69 toward fixed costs
- To cover $209/mo fixed: need 4 Team customers
- To pay founder $5K/mo personal income: need 5K / $69 = **73 Team customers** OR rebalance to higher tiers

**Sustainable solo-founder math:**
- 3 Team + 2 Business = $390×3 + $1,490×2 = $4,150 MRR → margin = $69×3 + $859×2 = $1,925/mo after labor
- 5 Team + 3 Business + 1 Enterprise = $390×5 + $1,490×3 + $5K = $11,420 MRR → margin = $69×5 + $859×3 + $3,703 = **$6,625/mo after labor**

The Nov 10 target ($2.5-4K MRR, ~5-7 paid) yields **margin of $300-1,500/mo after founder labor** — covers fixed costs, doesn't pay founder a salary. Solo founder lives off savings until $8K+ MRR.

This is the truth that should be in the investor deck — not as weakness but as honesty: "Path to $10K MRR by Q1 2027 means founder draws meaningful salary from operations, not from raise proceeds."

---

## Why Solo $150 killed (full math, preserve so it's not re-proposed)

Solo was proposed in v1 to capture sub-$500 buyers (YC pre-seed, Tech Lead with team budget). After this analysis:

**Reason 1: Loss-making at honest founder time**
- Solo support burden ≈ Startup support burden (same questions, same setup, same OAuth pains)
- 30 min/week × 4 = 2 h/mo × $150/h = **$300/mo labor**
- Revenue: $150
- Net margin: **-$150/mo** per customer
- Even at $100/h founder time (low estimate): margin is $50/mo. 5 Solo customers = $250 margin = doesn't cover fixed costs.

**Reason 2: No competitor in adjacent space prices in $100-200/mo zone**
- Below $100: per-seat tools (Linear $10, Cursor $20, Sourcegraph Cody Pro $9)
- $200-300: flat team tools (Mintlify Pro $250, ReadMe Pro $250)
- $100-200: gap. Market signal says "wrong unit"

**Reason 3: Solo PLG model doesn't fit AntAtlas product**
- Linear $10 works because Tech Lead can sign up, add team mates over weeks, then buyer signs
- Cursor $20 works because individual developer installs and uses solo
- AntAtlas requires: GitHub App admin install + Confluence OAuth at workspace level. **First touch IS the buyer conversation.** No bottom-up adoption path.

**Reason 4: Support burden disproportionate to revenue**
- Same first-touch UX as Team tier
- Same Confluence connection bugs
- Same questions about drift detection
- Charging 26% of Team price for 80% of the support cost = poor unit economics

**Trigger to re-propose:** ≥5 inbound leads explicitly ask for "single-developer / no-team tier" AND would otherwise churn from free Design Partner. Until then, dead scope.

---

## Why $390 over $500 for Team tier

Two viable launch prices for Team tier. Cost-truth supports both. Pick based on conversion vs margin priority.

| Aspect | $390 launch | $500 list |
|---|---|---|
| Stripe card threshold | Under $400 = no finance approval at SMB | Over $400 = sometimes finance gate |
| Year-1 customer feel | "$4.7K/year" | "$6K/year" |
| Margin per customer | $69 (18%) | $179 (36%) |
| Conversion rate (estimated) | ~22% from demo | ~14% from demo |
| Conversation friction | Lower | Higher |

**Recommendation: $390 launch / $500 list.** Frame: *"Team plan is $500/mo list. We're offering $390/mo to design-partner cohort and YC alumni — locks for first 12 months."* This anchors $500 for later raises while making conversion easier today.

**Trigger to raise to $500 floor:** when ≥3 Team customers signed at $390 AND verbal "we'd pay $500" feedback from ≥2 of them.

---

## Why Enterprise $4,500 floor (not $5K, not $3K)

| Floor | Pros | Cons | Verdict |
|---|---|---|---|
| $3,000 (ReadMe floor) | Easier first enterprise close | Below cost of enterprise procurement work (SOC2 + SSO + audit + DPA + ~$5K founder time) → loss-making first deal | Too low |
| $4,500 | Closes first deal at slight loss but builds reference customer | First customer is loss-leader | **Right opening** |
| $5,000 (v1 proposal) | Margin-positive on first deal | Procurement-heavy buyers reject as "too low to be serious," sales-heavy buyers reject as "too high for unproven vendor" | Awkward middle |
| $10,000+ | Margin-positive, signals "serious tool" | Without SOC2 + 3 reference customers, buyer won't engage | Premature |

**Recommendation: $4,500 floor.** Raise to $5,500 after first enterprise reference signed and SOC2 audit started. Annual contract only at Enterprise tier.

**BYOK preserved at $2,900/mo** — saves AntAtlas all LLM cost, compliance-comfort for buyer, viable for security-restricted environments (banks, defense, healthcare).

---

## Three gates (unchanged from prior snapshots)

| Gate | What lands | Unlocks |
|---|---|---|
| **A** | Freshness dashboard renders `DocFreshnessState.state`, not legacy score. Fix in `antatlas-app/src/hooks/useFreshness.ts` (verify line vs current code) | Charging anything paid |
| **B** | Route-file introspection for `extractSpecDiff` (new `expressRoutes.ts` parser alongside `parsers/openapi.ts`) | Business tier scales beyond OpenAPI-spec'd teams; route-detection becomes Business differentiator |
| **C** | SSO/SAML + SCIM via Clerk Enterprise upgrade (RBAC Owner/Approver/Viewer + Champion already shipped per `antatlas-api/docs/features/multi-user.md`) | Enterprise tier procurement. Per `tasks/enterprise-readiness.md`, do NOT build until ≥1 deal > $30K ARR |

---

## Operation-based AI metering math (unchanged baseline)

Anthropic Sonnet 4 pricing (~$3/M input, ~$15/M output):

| Operation | Tokens (in / out) | Cost per call |
|---|---|---|
| `changeSummary` (per stale page) | 500 / 200 | ~$0.005 |
| `draftBody` (per proposal → stale) | 2,000 / 800 | ~$0.018 |
| LLM match signal (cap 0.7 weight) | 1,000 / 100 | ~$0.0045 |
| Doc generation (new page) | 5,000 / 2,000 | ~$0.045 |

**Worked examples per tier:**

| Tier | Daily AI ops | Monthly LLM cost to AntAtlas | Where in quota |
|---|---|---|---|
| Team (10 repos, 50 commits/day) | 3 summ + 1 draft + 2 match | ~$1/mo | Well inside 100-draft / 500-summary Team quota |
| Business (50 repos, 200 commits/day) | 12 summ + 5 drafts + 10 match | ~$5/mo | Inside 400-draft / 2,000-summary Business quota |
| Enterprise (200 repos, 1,000 commits/day) | 50 summ + 25 drafts + 50 match | ~$25/mo | Negotiated; trivial vs subscription |

**Implication:** AI cost is not the pricing driver. Subscription covers it 20-300×. Metering exists for (a) margin protection on power users, (b) buyer trust through transparency, (c) industry-pattern parity (Cursor / Copilot Workspace / Claude Code).

**Bill-shock guardrails (required before paid metering live):**
- AI usage panel on `antatlas-app/src/pages/SettingsPage.tsx` or new `UsagePage.tsx`
- Email alerts at 50% / 80% / 100% / 150% (overage)
- Auto-cap overage at 2× subscription unless opted in
- Per-operation cost shown in UI before "generate all docs" type actions

---

## What you can sell at each tier today

### Design Partner ($0 for 4 weeks) — sellable NOW
**Sell:** Everything that ships in current build. Agreement names post-pilot tier upfront (Team $390 or Business $1,490).
**Cap:** 5 active design partners maximum.

### Team ($390/mo) — sellable post-Gate-A
**Sell:** Freshness detection + AI drafter + Owner/Approver/Viewer roles + multi-Confluence-space (≤5) + audit log + repo diagnostics + worker liveness + CODEOWNERS-based ownership.
**Limits:** ≤25 repos, ≤25 engineers, ≤5 Confluence spaces, ≤10 seats included (overage per-seat negotiated).
**Do NOT sell yet:** Champion per-service (Business), route-file detection (Gate B), Slack notifications, bulk operations.

### Business ($1,490/mo) — sellable post-Gate-B
**Sell:** Everything Team + Champion per-service + route-file detection + ≤100 repos + ≤25 seats + higher AI quota.
**Do NOT sell yet:** SSO/SAML, SCIM, audit export, dedicated support, SLA — Enterprise concerns.

### Enterprise ($4,500+/mo, or $2,900 BYOK) — sellable post-Gate-C
**Sell:** Everything + SSO/SAML + SCIM + exportable audit (CSV/JSON) + MSA + dedicated AM + BYOK option.

---

## Differentiation by tier (non-price segmentation)

| Dimension | Team | Business | Enterprise |
|---|---|---|---|
| Billing | Credit card | ACH | PO / invoice |
| Contract | Monthly, 30-day cancel | Quarterly or annual | Annual minimum, MSA |
| Procurement | Self-serve signup | Light security review | Full vendor risk assessment, SOC 2 / DPA |
| Support | Email | Slack channel | Dedicated AM, SLA |
| Customization | None | Light (config flags) | Custom (private deployment, BYOK) |
| Auth | Clerk (email/Google) | Clerk + Google Workspace | SSO/SAML mandatory |
| Audit | UI only | UI + export | UI + export + SIEM |

---

## Pricing comparables (research-anchored 2026-06-01)

Live competitor pricing from June 2026 research:

| Tool | Pricing | What it tells us |
|---|---|---|
| **Mintlify** | $0 / $250 Pro / Enterprise | Pro $250 flat (5 seats, 5K AI credits). Anchors "team docs tool ≈ $250" — AntAtlas Team $390 is +56% justified by higher LLM cost + AntAtlas's higher per-incident value |
| **ReadMe** | $0 / $250 Pro / **$3,000 Enterprise** | Cleanest public 3-tier ladder. Enterprise floor at $3K — AntAtlas $4,500 is +50%, defensible by stronger ICP fit (engineering vs API docs) |
| **GitBook** | $0 / $65/site + $12/user / $249/site + $12/user / Enterprise | Hybrid flat+per-user model. Not adopted for AntAtlas — too complex for solo-founder support |
| **Sourcegraph** | Free / $9 Cody Pro / **$16K Enterprise floor** | Single-seat Cody $9; Enterprise gap is huge. Confirms Enterprise tier ceiling at $15K is reasonable |
| **Cortex.io** | ~$25/dev (sales-led only) | Direct competitor buyer (eng leadership at Series B+). 25 dev × $25 = $625 anchor. AntAtlas Team $390 = 16-dev equivalent (smaller team) |
| **Roadie** | $24/dev/mo (Teams closed to new) | Same buyer. 50 dev × $24 = $1,200. AntAtlas Business $1,490 ≈ 62-dev equivalent. Roadie moving upmarket — leaves space for AntAtlas |
| **Port** | $30/seat / $40/seat / Enterprise | Internal dev portal per-seat. Higher than Cortex/Roadie because newer with smaller user base |
| **Linear** | $0 / $10 / $16 / Enterprise | PLG benchmark. NOT a fit pattern for AntAtlas (org-level integration ≠ individual signup) |
| **Cursor** | Free / $20 / $60 / $200 / Teams $40 / Enterprise | AI metering benchmark. Subscription = credit budget pattern. AntAtlas adopts "include enough credits to feel free, meter overage transparently" |
| **Postman** | $0 / $9 / $19 / $49 | Per-seat ladder with SSO gate at Enterprise. Not a fit (different unit) |

**Three dominant patterns identified in space:**
1. **Free + flat hosting tier + custom enterprise** (Mintlify, ReadMe, GitBook) — flat-tier docs hosting model. AntAtlas adopts this for Team + Business + Enterprise structure.
2. **Per-seat PLG with SSO gate** (Linear, Postman, Cursor, Sourcegraph Cody) — engineering tool model. AntAtlas does NOT adopt; product unit is org, not individual.
3. **AI usage as credit pool sized to subscription** (Cursor, Postman, Mintlify) — emerging norm. AntAtlas adopts via operation-based metering (drafts + summaries) which is token-based under the hood.

---

## Why NOT Mintlify-shape free hobby tier (preserved from v1)

Founder proposed Mintlify-style "free hobby + 10M tokens Startup + $1.5K Enterprise" model in v1 session. Rejected on four structural grounds:

1. **Mintlify free works because static hosting ≈ $0 marginal cost.** AntAtlas is private-integration + LLM-per-event. Per-user cost is real, not free.
2. **AntAtlas buyer model is org-level, not individual.** No "hobby user" path because the integration requires admin-level org commitment.
3. **$1,500 Enterprise floor < cost of enterprise procurement.** Below $30K ARR, procurement work (SSO + SCIM + MSA + audit + dedicated AM) eats margin. Per `enterprise-readiness.md`.
4. **Token-metering as marketing surface = founder language.** Buyer thinks in operations (drafts/summaries), not raw tokens.

**Trigger to revisit:** ≥3 paying buyers explicitly ask for "true free tier with metered AI" → rerun the math. Until then, dead.

---

## Rejected scope expansions 2026-06-01 (preserved from prior session)

Founder proposed (a) doc storage / hosting, (b) MCP server proactive build, (c) GitLab + Notion + GitBook + GitHub Wiki + internal-sites integrations. All rejected/postponed:

### (a) Doc storage / hosting — KILL for 12 months
- Re-categorizes AntAtlas from "complement to Confluence" to "Confluence replacement" — buyer's mental model breaks
- 6-month migration project for buyer = kills any deal under $30K ARR
- Doubles product surface (editor, page tree, permissions, search, versioning, comments, attachments, export, mobile)
- Late-entrant tax: Notion + GitBook + Slab + ClickUp already battle this space
- **Trigger to re-open:** ≥3 paid buyers ask "can you host the docs?" AND budget tier $5K+ MRR named

### (b) MCP server — POSTPONE 3 months
- Real opportunity (AI-cost reduction pitch is real), wrong sequence
- Without Gate A, MCP returns wrong freshness signal to Cursor — visible-to-buyer failure mode
- Need 3 paid customers to know what chunks engineers query
- **Trigger:** Phase 3 of roadmap complete + ≥2 paid customers ask "can we query AntAtlas from Cursor?"
- **Right pitch when shipped:** "Your Cursor / Claude Desktop queries AntAtlas MCP. We return the right Confluence chunk WITH freshness signal WITH source links. Your AI cites fresh docs and uses 25× fewer tokens."

### (c) Integration breadth (GitLab / Notion / GitBook / GitHub Wiki / internal sites) — POSTPONE all
- ICP at Series B/C concentrated on GitHub + Confluence
- Each integration = ongoing maintenance + brand-risk + support burden
- Founder coping mechanism when outbound is slow

**Trigger per integration:**
- GitLab: 1 paid customer signs >$2K MRR contract conditional on GitLab
- Notion: ≥3 unsolicited inbound inquiries reference Notion as primary engineering-docs system
- GitBook / GitHub Wiki: skip entirely for 12 months
- Generic "internal sites": skip — see exception below

**The one GTM-positive exception:** Public-URL doc reader for `/audit` lead magnet (HTTP fetcher + HTML parser, ONE implementation, bounded surface).

---

## Killed-scope quick-reject test (preserve so we catch coping-mechanism scope earlier)

When founder proposes a scope expansion, run all 4:

1. **Is there a single named paid customer asking for this with budget?** If no → reject or postpone
2. **Does it expand the wedge or dilute it?** If dilute → reject regardless of customer ask
3. **Does it require new product category surface (editor, hosting, permissions, billing flow, support flow)?** If yes → cost is 5-10× visible build estimate
4. **Is this being proposed during a slow-outbound week?** If yes → 80% chance it's coping mechanism. Insist on 2 weeks of outbound before deciding

---

## The churn-pain test (validates new tiers)

For each tier, ask: **what does buyer lose when they churn?**

| Tier | What buyer loses on churn | Churn pain |
|---|---|---|
| Free hobby (hypothetical) | Nothing | None — fails the test |
| ~~Solo $150~~ (killed) | Freshness alerts on 5 repos | Mild — but founder labor unsustainable. Killed for cost reasons, not churn-pain reasons |
| Team $390 | Approval workflow + audit + Owner roles + drafter | High. Removing = deinstalling infrastructure |
| Business $1,490 | + Champion per-service + multi-team gates | Very high. Replacing means rebuilding internal review |
| Enterprise $4,500+ | + SSO/SCIM/audit export | Critical. Triggers security incident |

Rule: **higher tier = more painful churn must be.** Free-forever fails. Solo passes churn-pain but fails cost-truth.

---

## Exact pitch lines (4 tiers, 2026-06-01-v2)

**Design Partner (today):**
> "Pilot is free for 4 weeks. Gate A (freshness UI) lands within the first two. If you renew, you're on Team at $390/mo for the launch cohort (list $500), or Business at $1,490/mo depending on team size. Card billing, 30-day cancel. One-time exit at any monthly boundary."

**Team buyer (VPE / Director at YC / Seed / Series A):**
> "$390/mo for the platform — freshness detection, AI drafter, multi-space Confluence (up to 5), review queue, audit trail, Owner/Approver roles, up to 25 repos and 25 engineers. AI included at fair use (100 drafts + 500 summaries/mo). Overage metered transparently, capped at 2× subscription so no surprise invoices. YC alumni get 50% off first 12 months."

**Business buyer (VPE at Series B+):**
> "$1,490/mo with Champion-per-service approval gating, route-file detection (beyond OpenAPI), 400 drafts + 2,000 summaries included. Up to 100 repos. Annual commitment is 15% off. Per-operation cost visible in UI; alerts at 50/80/100% of quota."

**Enterprise buyer:**
> "Two options: managed at $4,500-$15,000/mo with custom quota, SSO/SAML, SCIM, RBAC, audit export, dedicated AM, SLA — or BYOK at $2,900/mo where you provide the Anthropic key and we don't see your tokens at all. Annual minimum. MSA, DPA, SOC 2 on the standard packet."

---

## Where to surface usage in product (required before paid metering live)

| Surface | What | Where |
|---|---|---|
| Org settings | "AI usage this month: 23 drafts / 100, 67 summaries / 500" | `antatlas-app/src/pages/SettingsPage.tsx` |
| Pre-action confirmation | "Generating all 27 service docs — estimated cost $1.21" | new `GenerateDocModal.tsx` |
| Quota-warning banner | "80% of monthly quota used — overage starts at $0.50/draft" | top of dashboard |
| Email alerts | 50% / 80% / 100% / 150% | new worker job mirroring `sendSlackAlert.ts` |
| Admin usage page | Per-day chart, CSV export | new `UsagePage.tsx` |

---

## Founder-confirmed actuals (2026-06-01-v2 session)

Three critical numbers confirmed by founder in 2026-06-01 session — these REPLACE the earlier estimates:

| Parameter | Estimate (was) | **Actual (founder-confirmed)** | Impact |
|---|---|---|---|
| Fixed infrastructure monthly | $115-261 ($209 mid) | **<$50/mo** (local + free tiers) | Better — infra is essentially free |
| Anthropic monthly bill | $1-5/customer estimate | **$100-300/mo total** | Worse — LLM burn higher than expected (mostly dev iterations, needs audit) |
| Hours/week per design partner | 30 min target | **2-5 h/week current** (high touch) | **Catastrophic** for Team tier at current intensity |

### Revised P&L at current support intensity (3.5 h/week × $150/h = $2,100/mo labor)

| Tier | Revenue | LLM (revised) | Labor | **Margin** | % |
|---|---|---|---|---|---|
| Team $390 | $390 | -$30 | -$2,100 | **-$1,740** | **LOSS** |
| Business $1,490 | $1,490 | -$50 | -$2,100 | **-$660** | **LOSS** |
| Enterprise $5,000 | $5,000 | -$100 | -$2,100 | **+$2,800** | **56%** |

**At current support intensity, ONLY Enterprise is margin-positive.** Team and Business are loss-leading.

### Revised P&L at target steady-state (30 min/week × $150/h = $300/mo labor)

| Tier | Revenue | LLM | Labor | **Margin** | % |
|---|---|---|---|---|---|
| Team $390 | $390 | -$30 | -$300 | **+$60** | **15%** |
| Business $1,490 | $1,490 | -$50 | -$300 | **+$1,140** | **76%** |
| Enterprise $5,000 | $5,000 | -$100 | -$300 | **+$4,600** | **92%** |

**The whole pricing model depends on getting from 3.5 h/week to 30 min/week per customer by Sept 1, 2026.**

---

## Sept 1 SLA gate (hard decision point)

**Rule:** Track hours/week per design partner weekly through Phase 2. By Sept 1, 2026 (end of Phase 2):
- **If ≤1 h/week per Team-tier-eligible customer:** Team $390 stays
- **If 1-1.5 h/week:** Team $390 stays but with concern flag
- **If >1.5 h/week:** Choose:
  - **Option A:** Raise Team to $800/mo and accept narrower funnel
  - **Option B:** Kill Team tier entirely. Go $0 Design Partner → $1,490 Business → $4,500+ Enterprise only
- **If >3 h/week persists:** Business is also at risk. Forces 3-tier-only ladder regardless.

Track in: weekly tally in a single spreadsheet. Founder logs hours per design partner every Friday.

---

## Phase 0 priority shift (post-2026-06-01-v2 cost analysis)

Original Phase 0 in `project_roadmap_to_paid_2026_06`: ship Gate A + pricing visible + positioning rewrite.

**Add to Phase 0 (driven by SLA gate above):**
1. **Self-serve onboarding video** — 5-min Loom showing GitHub App install + Confluence OAuth + first freshness signal. Drops onboarding from 60 min to 15 min.
2. **Status page** (status.antatlas.ai or in-app banner) — pre-empts "is this working?" emails.
3. **In-app help drawer** — surfaces common questions inline. Drops "what does this mean?" emails.
4. **Worker liveness page** — already shipped per memory. Make it obvious.

These are **support-cost reduction**, not features. Each one bought back saves $150-300/month in founder time per customer.

---

## LLM cost audit (Phase 0/1 priority)

Current Anthropic burn $100-300/mo at 0-3 active design partners suggests per-customer LLM is **10-100× higher** than the pricing memory's $1-5/customer estimate. Sources to audit (per `antatlas-api/docs/audits/f1f2-llm-input-audit-2026-05.md`):

1. **Drafter firing too often** — per `project_impact_feature_system_design`, drafter was supposed to fire only on `→ stale` transitions. May be firing on `→ drifting` too — would 5-10× the call count.
2. **Match signal LLM running on every change** — per engine redesign, capped at weight 0.7. But how often is it actually called? Per change? Per repo? Per ingest cycle?
3. **generateDocs P3 path** — may be running unnecessarily on already-documented services.
4. **Dev iterations** — founder testing burns LLM. Estimate by subtracting "weekend usage" from total.

**Action item:** before Phase 1 starts (Jun 22), do a 1-day audit. Log `claude.client.ts` calls per source for 48h, group by feature. Output: cost per feature per customer per month. If drafter is 80% of cost, fix drafter trigger logic before scaling.

---

## Other unknowns (lower priority but flag for later)

| Unknown | Why matters |
|---|---|
| Clerk MAU current | Likely <100 today (free tier). $25/mo once any paid tier active |
| SOC2 audit timeline | Drives Enterprise availability. $4,500 floor only viable if SOC2 starts within 6 months of first Enterprise prospect |
| Production hosting platform | No `fly.toml`/`railway.toml`/`render.yaml` in repos. Means future Path-A scale-up may require new infra deployment work (1-2 weeks) |

---

## When to rewrite this memory next

- **Founder provides actual numbers** for critical unknowns above → revise margin calculations
- **First Team customer signs** → check actual support hours per week → recalibrate labor cost
- **First conversion conversation rejected on price** → revisit $390 floor
- **Sourcegraph / Cortex / Roadie change pricing** → recalibrate comparables
- **Anthropic Sonnet pricing changes** → recalibrate AI cost math
- **5 paid customers signed** → switch from "design-partner pricing" to "launch pricing" with new anchor

---

## Cross-references

- [[project_roadmap_to_paid_2026_06]] — 22-week phase plan; pricing changes here trigger ladder updates on landing page during Phase 0
- [[ref_freshness_workflow]] — Gate A definition
- [[project_engine_redesign_diagrams]] — Gate B definition
- [[project_impact_feature_system_design]] — F3 (drafter) — Team tier gate
- `antatlas-navigator/tasks/pricing-positioning-rework.md` — Phase 0 execution items now reference 4-tier ladder
- `antatlas-api/tasks/enterprise-readiness.md` — Enterprise floor reasoning
- `antatlas-api/docs/features/multi-user.md` — what's already shipped for Team/Business RBAC
