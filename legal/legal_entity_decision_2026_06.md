---
name: legal-entity-decision-2026-06
description: "Legal entity registration decision 2026-06 — Delaware C-corp via Stripe Atlas chosen over Portugal Lda. Rationale tied to SF move plan + US investor readiness. Includes full credit-program eligibility matrix with REAL cash-impact ranking (gross headline values are misleading), monthly burn comparison vs no-entity status quo, hidden risks (CFC, AWS migration trap, visa pathway, 83b election), and action timeline in Phase 0 buffer Jun 7-21."
metadata: 
  node_type: memory
  type: project
  originSessionId: 9d0d77ac-9cb3-48cb-941e-f22b13d9c4e0
---

# Legal entity decision — Delaware C-corp 2026-06

## Decision status

**Status:** 🟡 **EXECUTION IN PROGRESS as of 2026-06-05.** Stripe Atlas application SUBMITTED Jun 5 2026 ("AntAtlas, Inc.", 10M/9M/1M structure, 4yr/1yr/double-trigger vesting, IP contribution, no SSN/ITIN — used Portuguese NIF strategy). $500 charged. Now in **Phase C passive wait** for IRS EIN (~Jul 1-10 expected). Decision logic in this file — execution status in [[legal_execution_plan_2026_06]].

**Founder context:** Solo, Portugal-resident, medium-term goal = move to SF. Pre-revenue. Current cash burn ~$100-200/mo (Claude Code Max only). Planned AWS infra in Phase 1+. NOT considering Portugal entity.

**Forcing function:** WebSummit Nov 10 — ≥5 paid + ≥$1.5K MRR.

**Active next action (as of 2026-06-03):** Book Portuguese tax advisor consult for Jun 7 (Sat) — must understand CFC + Portuguese Startup Visa interaction BEFORE Stripe Atlas filing.

**Open questions to revisit:**
- Anthropic Startup Program: VERIFIED 2026-06-03 — solo realistic $300-1,300, NOT $5-25K. Cannot reapply after receiving credits. See "Anthropic verification" subsection below.
- Anthropic VC Partner Program — if raising pre-Nov via Anthropic-partner VC, verify if partner-tier credits accessible AFTER having taken standard solo credits (Anthropic discretion, not documented as guaranteed)
- Portuguese Startup Visa interaction with Delaware-only filing — needs PT immigration counsel
- Portuguese CFC trigger — VERIFIED 2026-06-03 — likely NOT triggered (US C-corp federal rate 21% > 50% of PT corporate rate threshold per PwC), but PT advisor must confirm given exceptions. See "Cost verification" subsection below.
- **IFICI eligibility — CONFIRMED NOT ELIGIBLE 2026-06-05** (founder did not meet criteria — became PT tax resident before Jan 1, 2024 cutoff, or didn't meet EQF Level 6 + high-skilled occupation combo). No 0% PT tax on future dividends via IFICI. Standard PT IRS rates apply (28% on foreign dividends if/when distributed). PT advisor visit reprioritized to OPTIONAL.
- Visa pathway (E-2 / O-1A / EB-1A) — separate Q3 2026 research task, NOT Phase 0 scope
- Founder salary structure Y1 — DEFAULT: contractor / dividend, no US payroll Y1 (complex from PT)
- Best-case Y1 cost — VERIFIED 2026-06-03 as $1,500-2,500 (was previously estimated $2,200-4,100). Steady state Y2+ ≈ $140-220/mo. See "Cost verification" subsection.

**Decision lock-in rationale:** any future "should I use Portugal Lda instead?" question is auto-NO unless founder cancels SF move plan. If SF plan changes, revisit this memory and the related visa-pathway research.

---

## Choice: Delaware C-corp via Stripe Atlas, NOT Portugal Lda

**Portugal Lda rejected** because:
- Medium-term goal is SF, not Lisbon. Lda → Delaware flip later costs €5-10K legal + tax friction.
- US VC raise is the natural exit. Delaware C-corp is investor-default.
- Enterprise customer legal teams sign cleaner with Delaware C-corp than with foreign Lda.

**Delaware C-corp chosen** because:
- Aligned with SF move plan.
- Stripe Atlas streamlines: $500 setup, includes EIN, 83(b) election, registered agent, Mercury bank intro, $5K AWS, ~$50K Mercury Stack perks, Notion + Vanta + Sentry partner credits.
- Pre-revenue Year 1 burn $1,500-2,500 (US) + €500-1K (Portugal personal tax accountant for CFC) = ~$2-3.5K — cheaper than Portugal Lda Year 1 (€3-4K) AND investor-ready out-of-box.
- E-2 visa-ready when Portuguese passport obtained (E-2 treaty since 2020).

## Credit programs — eligibility + REAL cash impact for solo Delaware C-corp

Headline gross credit numbers ($200-400K) are misleading. Real-cash impact = credits × eligibility-probability × actual-use-probability for AntAtlas's current stack.

| Program | Gross credit | Solo eligibility | Real $ for AntAtlas |
|---|---|---|---|
| **Stripe Atlas perks bundle** | $5K AWS + $50K Mercury Stack + $5K Vanta + $1K Notion + $5K Sentry + assorted | Bundled with $500 Atlas setup | **$5-10K real Y1** (AWS + Vanta when SOC 2 starts) |
| **Microsoft Founders Hub** | $150K Azure + $2.5K OpenAI + GitHub Enterprise + LinkedIn Premium | High, no VC required | **$0-5K real** — Azure useless unless migrate (don't), OpenAI useless (uses Claude), GitHub Enterprise = $5K if needed |
| **Anthropic Startup Program (standard)** ⚠️ ONE-SHOT | $300-$1,300 solo / $5-25K with partner-VC | **VERIFIED solo eligible** at lower band (2026-06-03) | **$300-$1,300 real Y1 solo.** ⚠️ Cannot reapply after taking — burns the shot. Includes priority rate limits + community + early model access. |
| **Anthology Fund** (separate Anthropic venture arm) | Pre-seed / Series A investment, structurally distinct from Startup Program credits | Open application | $0 cash credit BUT potential funding event + Anthropic affiliation NOT through standard program — preserves standard one-shot |
| **AWS Activate Founders** | $1K AWS | Guaranteed | **$1K real** |
| **AWS Activate Portfolio** | $5K-100K AWS | Requires accelerator/VC | $0 solo today; revisit post-YC or post-raise |
| **Atlassian for Startups** | $5K+ free Confluence × 12mo | Eligible | $0 solo today (no team); $5K when team grows |
| **Mercury Bank** | Free banking + Mercury Raise / Stack | Eligible | $500/yr saved + Stack perks overlap Atlas |
| **Google Cloud Start** | $2K GCP × 12mo | Eligible | $0 unless migrate workload to GCP |
| **Google Cloud Scale** | $200K GCP × 2yr | Requires VC | $0 solo |
| **OpenAI Startup** | up to $1M | Requires VC fund | $0 solo |
| **NVIDIA Inception** | GPU discounts + training | Eligible | $0 today (no GPU workload) |
| **Cloudflare for Startups** | $5K Cloudflare | Usually accelerator-gated | Low solo probability |
| **HubSpot for Startups** | 30-90% off CRM | Eligible | $0 today (no CRM yet) |
| **Notion for Startups** | $1-6K | Via Atlas | $0-1K real |
| **Linear for Startups** | Free × 12mo | Eligible | ~$200 real |
| **Vanta for Startups** | $5K | Via Atlas | $5K real Phase 3+ (SOC 2 needed for enterprise) |
| **Sentry for Startups** | $5-50K | Via Atlas / direct | $0-2K real |
| **DigitalOcean Hatch** | $25K DO | Eligible | $0 unless DO becomes infra |
| **Brex for Startups** | Sign-up bonus + cards | Eligible | $1-3K bonus, depends on spend |

**Headline gross total: $200-400K.**
**Realistic Year-1 cash impact for AntAtlas (solo, pre-revenue, current Cloudflare+Anthropic stack) — REVISED 2026-06-03 after Anthropic verification:**
- **$8-30K cash impact Y1** (was previously estimated $15-40K — corrected DOWN due to Anthropic standard tier being $300-1,300 solo, not $5-25K)
- Primary contributors: Stripe Atlas bundle ($5-10K via AWS + Vanta), AWS Activate Founders ($1K), Anthropic standard solo ($300-1,300), GitHub Enterprise via MS Founders Hub ($0-5K when team grows), Mercury banking + sign-up bonuses ($1-3K)
- Anthropic upgrade to $25K tier only available IF/WHEN raise via Anthropic-partner VC OR accepted into YC — verify partner-tier accessibility post standard claim

## Monthly burn comparison

| | Today (no entity) | Delaware C-corp Y1 with credits | Delta |
|---|---|---|---|
| Claude Code Max (personal) | $200 | $200 (later expensable through corp) | $0 |
| Anthropic API (AntAtlas drafter) | $50-300 variable | $25-100/mo offset Y1 if standard credits land ($300-1,300 / 12 mo) | -$25 to -$100/mo (realistic) |
| AWS infra (planned) | $0 today | $0 for 12-24mo from $6K Atlas+Activate credits | -$200-500/mo when AWS plan executes |
| Cloudflare Workers | $0 | $0 | $0 |
| Resend + Mixpanel | $0-20 | $0-20 | $0 |
| **Compliance overhead** (US filings + PT tax accountant pro-rated) | $0 | **$150-250** | **+$150-250** |
| **Effective monthly** | **$250-520** | **$425-545 (worst case)** / **$275-345 (best case Anthropic credits land + AWS uses Atlas)** | -$25 to +$175 |

**User's "примерно тот же бюджет помесячно" hypothesis — REVISED 2026-06-03 after Anthropic verification: APPROXIMATELY CORRECT.** Worst case +$175/mo overhead (was previously estimated +$100); best case still nets to roughly flat (-$25/mo to +$25/mo). Anthropic standard credits at $300-1,300/year amortize to $25-100/mo offset, not $50-300 as previously assumed. Strategic value (invoicing, contracts, investor-ready) still dominates the monthly delta.

## Hidden risks user did not surface

1. **CFC tax exposure** — Portugal-resident owning Delaware C-corp = potential controlled-foreign-corp. Once profits exist, Portugal may impute C-corp income to founder personally. **Mitigation:** don't accumulate retained earnings during PT residency; pay self salary/contractor flowing to PT tax base. Validate with PT tax advisor BEFORE filing.

2. **AWS migration trap** — current stack is Cloudflare Workers + Fastify, works at solo scale. Migrating to AWS just to claim $6K credits = ~2 weeks founder time = $4K+ opportunity cost during Phase 0. **Decision: stay on Cloudflare, claim AWS credits passively for future use only.**

3. **Anthropic Startup Program — VERIFIED ONE-SHOT 2026-06-03.** Official terms explicitly state: "not previously received Anthropic startup credits" as condition. Solo realistic credit = $300-$1,300 (not $5-25K). Once taken, **cannot reapply** to standard program. $25K+ tier requires Anthropic-partner VC / accelerator (YC, Techstars, etc.) — accessed via VC firm's partner channel, NOT by individual reapply. **Strategic choice made: apply NOW for $300-1,300 + priority rate limits + community access.** Higher-tier wait-and-pray EV is worse: ~$250 (YC probability × upside) and forfeits 5 months of priority rate limits during Phase 2-3 pilot demos.

4. **California nexus on SF move** — CA franchise tax $800/yr minimum + CA filings + sales nexus once you have CA customers. Add $1.5-3K/yr ongoing post-move.

5. **Visa pathway NOT solved by Delaware C-corp.** Delaware C-corp is necessary but not sufficient for SF move. Solo founder paths:
   - **E-2** (fastest if Portuguese passport via citizenship — treaty since 2020 — investment $100-200K in C-corp)
   - **O-1A** (need extraordinary-ability record — build via Show HN / Top of HN / press coverage / awards 2026-2027)
   - **L-1** (requires foreign sub — contradicts no-Portugal-entity preference; skip)
   - **EB-1A** (slower; needs strong record)
   - Plan visa research as separate Q3 2026 task.

6. **83(b) election 30-day window** — Stripe Atlas handles paperwork but Vlad MUST sign + mail within 30 days of stock grant. Miss it = lose preferential tax treatment forever on founder shares.

7. **Founder IP assignment** — sign immediately upon Atlas formation. Existing AntAtlas code is currently personal IP; corp has no rights until assigned. Investor due-diligence red flag if missing.

8. **Stripe Atlas legal templates not enterprise-grade** — fine for first design partners; needs lawyer review before first Business-tier ($1,490/mo) signed contract.

9. **Portugal startup visa interaction** — if currently on Portuguese Startup Visa, registering ONLY Delaware C-corp with no Portuguese activity may complicate visa renewal. Verify with PT immigration counsel before filing.

10. **Mercury account latency** — Mercury bank intro via Atlas takes 1-2 weeks; without Mercury, US banking from Portugal is hard. Plan timing.

11. **ITIN application is 7-11 week bottleneck** (VERIFIED 2026-06-03) — required for Form 5472 filing as 25%+ foreign shareholder. Apply via W-7 form with original passport OR certified copy via IRS Acceptance Agent ($200-400). **Must start in first week after Atlas filing** (Jun 15) or first 2027 Form 5472 risks $25K penalty.

12. **Assumed Par Value Method MANDATORY** (VERIFIED 2026-06-03) — Delaware default Authorized Shares Method on 10M shares = $85K-180K tax bill (!). Stripe Atlas defaults to 10M authorized + $0.00001 par value which lands on $400 minimum under Assumed Par Value. CPA must elect this method on Mar 1 filing each year. Trivial but if missed = catastrophic.

13. **W-8BEN form to Mercury + to C-corp itself** (VERIFIED 2026-06-03) — sign at account opening. Declares non-US person status. Without it = automatic 30% backup withholding on any distributions.

14. **Founder loan AFR rate ~5%** — if you personally pay AWS/Anthropic and expect reimbursement: under $1K = OK without interest. Over $10K = strict AFR (currently ~5%) required. Alternative: equity contribution (paid-in capital, no return required, no interest). Default for solo Y1: expense reimbursement under Accountable Plan rules (receipts + business purpose + reimburse within 60 days).

15. **PT Modelo 3 + Anexo J** — not FBAR. As PT tax resident, mandatory annual declaration of ALL foreign bank accounts including Mercury. FBAR does NOT apply to Vlad personally (FBAR is for US persons; Vlad is non-US person), but PT has its own reporting regime — covered by PT accountant in annual filing.

16. **Domain ownership transfer to corp** — antatlas.ai currently personal. Transfer to C-corp post-formation. Trivial via registrar (~30min). Missing = IP investor DD red flag.

17. **PT CFC LIKELY NOT TRIGGERED** (VERIFIED 2026-06-03 via PwC PT corporate guide + Sérvulo CFC analysis) — PT CFC rule applies if foreign entity has effective taxation <50% of PT rate. US C-corp federal rate 21% exceeds threshold → not CFC. BUT EU exceptions + facts-and-circumstances matter; PT advisor consult before Atlas filing is non-negotiable.

## Action timeline (Phase 0 buffer Jun 7-21)

| Date | Action | Time |
|---|---|---|
| Jun 7 (Sat) | PT tax advisor consult — CFC + personal tax with Delaware C-corp + startup visa interaction | 1.5h |
| Jun 8 | Stripe Atlas application: single-founder 10M shares standard, corp name (likely "AntAtlas Inc."), select Atlas tier | 1h |
| Jun 9-14 | Atlas processes filing (~5-7 days) | passive |
| Jun 14-15 | Mercury bank application via Atlas intro link | 30min |
| Jun 15 | **Sign + mail 83(b) election — 30-day hard deadline starts now** | 30min |
| Jun 15 | **Apply for ITIN via W-7 form (IRS Acceptance Agent route, $200-400)** — REQUIRED for Form 5472, takes 7-11 weeks IRS processing | 1h |
| Jun 15 | Sign W-8BEN to Mercury — prevents automatic 30% backup withholding | 15min |
| Jun 16 | Founder IP Assignment Agreement (Atlas template) | 1h |
| Jun 16 | Transfer antatlas.ai domain ownership to C-corp via registrar | 30min |
| Jun 17 | Batch apply: Microsoft Founders Hub, AWS Activate Founders, Atlassian, Notion via Atlas, Linear, Brex, NVIDIA Inception | 3h |
| Jun 18 | Apply Anthropic Startup Program (standard) — ONE-SHOT, attach AntAtlas pitch deck + drafter usage evidence. Realistic: $300-1,300 + priority rate limits + community. | 1h |
| Jun 18 | Apply Anthology Fund (separate from Startup Program — does NOT burn one-shot) — pitch as pre-seed/Series A candidate | 1h |
| **Mar 1, 2027** | **First DE franchise tax + annual report due ($450)** — late = $200 penalty + 1.5%/mo interest | 30min |
| **Mar 15, 2027** | **First Form 1120 + 5472 due** — book CPA by Jan 2027 ($500-800 simple zero-revenue). Missing = $25K penalty per form | book Jan 2027 |
| Jun 19-21 | Buffer for delays | passive |

**Total founder time: ~8-10 hours concentrated in Phase 0 buffer.** Fits 20% admin budget without cutting build/outbound.

## Stop conditions

- If Atlas application stuck >2 weeks → reassess (rare; Atlas typically clean)
- If PT tax advisor flags CFC exposure as material → consider PT holding + DE operating sub structure instead
- If Anthropic Startup Program ineligible → don't bank those credits; revisit post-YC application
- If PT Startup Visa renewal flagged → defer Delaware filing until immigration counsel cleared

## Why this is the right move now (vs waiting)

- **Phase 3 (Sept 7) first invoice gate REQUIRES entity.** Filing in Phase 0 leaves 12 weeks of slack for banking, accountant onboarding, contract templates.
- **Phase 1 outbound (Jun 22) is cleaner with entity** — sales partner can namecheck "AntAtlas, Inc., Delaware C-corp" instead of "Vlad, solo founder."
- **WebSummit Nov 10 investor meetings** require entity + cap table + clean IP — minimum 3-month prior setup to look credible.
- **Founder IP assignment delayed = compounding investor-DD risk** — every commit between today and IP assignment is contested ownership.

## Anthropic verification 2026-06-03 (source-backed)

Verified via WebSearch + WebFetch on Anthropic official pages and multiple secondary sources on 2026-06-03 after founder asked specifically about reapply possibility post-VC.

**Confirmed facts:**

1. **Standard Startup Program is ONE-SHOT.** Official terms state condition: "not previously received Anthropic startup credits." Once taken, you cannot reapply to the standard program.

2. **Solo / bootstrapped eligible at LOWER tier.** Programme membership open to "any early-stage founder or startup with or without VC backing." But credits tier scales with funding status:
   - Standard solo: $300-$1,300
   - Standard with VC: $1K-$5K typical
   - Partner / Premium ($5K-$25K+): requires Anthropic-partner VC / accelerator affiliation

3. **VC Partner Program is STRUCTURALLY SEPARATE.** Top-tier accelerators (YC, Techstars) and select VCs are Anthropic partners. Their portfolio companies access higher-tier benefits through the VC's partner channel, NOT by reapplying as individual company. Same company having both standard solo credits AND later partner-tier credits is Anthropic discretion, not documented as guaranteed.

4. **Geographic eligibility:** Portugal is NOT in the exclusion list (excluded: Belarus, China, Cuba, Iran, Myanmar, NK, Russia, Sudan, Syria, Crimea). Vlad's Portugal residency is OK.

5. **Application mechanics:**
   - ~2 min application form at claude.com/programs/startups
   - Required: Claude Console account, company email (corp domain), website, short description
   - Decisions on rolling basis (no published SLA)
   - 14 calendar days to sign affidavit if accepted
   - Credits valid 12 months from issuance, no extensions

6. **Anthology Fund is SEPARATE program** — Anthropic's venture arm for pre-seed / Series A. Different application, does NOT burn the Startup Program one-shot. Strategic to apply both independently.

**Strategic call documented 2026-06-03:** Apply NOW solo (Jun 18 in timeline) for $300-1,300 + priority rate limits + community. EV analysis: solo-now ($800 mid-point) > waiting-for-YC ($25K × ~1% acceptance = $250 EV) + losing 5 months of priority rate limits during Phase 2-3 pilot demos.

**Sources** (captured 2026-06-03):
- claude.com/programs/startups — official page
- anthropic.com/startup-program-official-terms — legal terms
- anthropic.com/contact-sales/startup-program — application
- claude.com/contact-sales/vc-partner — VC partner program
- amitkoth.com/anthropic-vc-partner-program/ — partner program explained
- creditforstartups.com/resources/anthropic-claude-startup-credits — tier breakdown
- aicredits.co/en/blogs/anthropic-startup-program-2026 — solo realistic numbers
- aicreditmart.com/ai-credits-providers/anthropic-startup-program-how-to-get-25k-in-credits-2026/

## Cost verification 2026-06-03 (source-backed)

Verified via WebSearch on Delaware Division of Corporations official site, Stripe Atlas official, IRS Form 5472 instructions, Mercury official, PwC Portugal corporate tax guide, and multiple specialist CPA firms on 2026-06-03 after founder asked for best-case all-in maintenance cost.

### Best-case Year 1 breakdown (solo, pre-revenue, no salary, single owner)

| Item | Cost | Notes |
|---|---|---|
| Stripe Atlas one-time | $500 | DE incorporation + EIN + 83(b) + Y1 RA + $2,500 Stripe credits + AWS/Carta/Perplexity partner perks |
| DE Franchise Tax + Annual Report | $0 in calendar Y1 | First filing due Mar 1, 2027 for fiscal year 2026 (will be $450) |
| Registered Agent | $0 | Included Y1 via Atlas |
| CPA — Form 1120 + 5472 (zero-revenue, simple) | $500–$800 | Foreign-specialist CPAs (Greenback, BrightTax, SDC, O&G). Filed Mar 15, 2027. NOT Kruze tier ($2K+) at this stage. |
| ITIN application (W-7) | $0–$400 | DIY = $0 + passport hassle. Acceptance Agent = $200-400. 7-11 weeks IRS processing. |
| PT accountant (personal IRS, Modelo 3 + Anexo J, basic, no corp income yet) | €200–€400 ($215–$430) | Annual filing |
| Mercury bank | $0 | Free forever for startup tier; international USD wires free |
| Misc (DocuSign, Notion, accounting tool — many via Atlas perks) | $0–$200 | Atlas perks cover most |
| Founder IP Assignment + domain transfer | $0 | Atlas template + registrar transfer |
| **TOTAL Year 1 best case** | **$1,215–$2,330** | Includes one-time Atlas |

### Year 2+ steady state (no salary, $0-1.5K MRR)

| Item | Cost | Notes |
|---|---|---|
| DE Franchise Tax + Annual Report | $450 | Mar 1 deadline — late = $200 penalty + 1.5%/mo interest |
| Registered Agent | $100 | After Atlas Y1 free |
| CPA Form 1120 + 5472 | $700–$1,200 | Slightly higher when small revenue exists |
| PT accountant + foreign assets reporting | €300–€600 ($325–$650) | Modelo 3 + Anexo J each year |
| Misc | $100–$200 | |
| **TOTAL Year 2+ ongoing** | **$1,675–$2,600/yr ≈ $140–$220/mo** | |

### Critical hard deadlines (set calendar reminders NOW)

| Date | Action | Miss-penalty |
|---|---|---|
| **30 days after stock grant (~Jul 14, 2026)** | Sign + mail 83(b) election | Lose preferential tax forever |
| **Mar 1, 2027** | First DE franchise tax + annual report | $200 + 1.5%/mo interest |
| **Mar 15, 2027** | First Form 1120 + 5472 (book CPA by Jan 2027) | **$25,000 per missed form, +$25K after 90-day IRS notification** |
| **Annually** | DE franchise tax (Mar 1), Form 1120+5472 (Mar 15), PT Modelo 3 (typical May/Jun) | Same penalties recurring |

### When SF move happens

Add to ongoing budget:
- CA Franchise Tax: $800/yr minimum
- CA Form 100 filing: $500-1,000
- Potentially SF gross receipts tax if physical presence
- **Total additional: $1,500-2,000/yr** post-move

### Sources (captured 2026-06-03)

- corp.delaware.gov/frtaxcalc/ — Assumed Par Value Method calculation
- corp.delaware.gov/frtax/ — annual report fee + deadline
- stripe.com/atlas — official pricing + included services
- sparklaun.ch/compare/stripe-atlas — registered agent renewal pricing
- irs.gov/instructions/i5472 — Form 5472 official instructions
- greenbacktaxservices.com/knowledge-center/form-5472/ — penalty structure
- shaycpa.com/form-5472-the-silent-25000-trap-for-foreign-founders-building-in-the-u-s/ — foreign founder specifics
- mercury.com/business-banking — fees
- mercury.com/pricing — pricing structure
- support.mercury.com/hc/en-us/articles/28770467511060-Eligibility — foreign founder eligibility
- terms.law/2025/10/26/delaware-c-corporations-for-non-u-s-residents/ — non-US resident C-corp guide
- kruzeconsulting.com/form-5472/ + form-1120/ — startup CPA perspective
- taxsummaries.pwc.com/portugal/corporate/group-taxation — PT CFC rules
- servulo.com/en/knowledge/ATAD-Express-2... — ATAD CFC amendment analysis
- irs.gov/businesses/small-businesses-self-employed/report-of-foreign-bank-and-financial-accounts-fbar — FBAR official
- fincen.gov/report-foreign-bank-and-financial-accounts — FinCEN 114

### Strategic implication

**Best case $1,500-2,500 Y1 + $1,675-2,600/yr Y2+ ≈ $140-220/mo ongoing** is sustainable on personal runway through WebSummit Nov 10 2026 and into 2027 without revenue. This is LOWER than originally estimated ($2,200-4,100 Y1) because: (1) franchise tax not triggered in fiscal Y1, (2) foreign-specialist CPAs cheaper than premium VC firms, (3) Y1 PT accountant is simple filing not complex CFC structuring. Compliance failures (Form 5472 = $25K each) are the only real risk — calendar discipline neutralizes that.

## Cross-references

- [[project_roadmap_to_paid_2026_06]] — registration is Phase 0 buffer task; first invoice gate is Phase 3 (Sept 7)
- [[project_pilot_pricing_2026_05]] — Business tier $1,490 contracts need Delaware C-corp for enterprise legal teams to sign
- [[ref_sales_partner_kit]] — partner needs entity name to namecheck in Phase 1 cold emails
