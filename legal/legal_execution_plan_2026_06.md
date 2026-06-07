---
name: legal-execution-plan-2026-06
description: "Step-by-step execution guide for Delaware C-corp formation via Stripe Atlas for solo Portugal-resident founder. 7 phases A-G covering pre-flight, submission, incorporation + EIN waiting (15-25 biz days bottleneck), parallel ITIN application via Portugal CAA, banking + IP + domain transfer, credit programs batch, ongoing maintenance. Every step has time estimate, wait period, cost, and direct URL. Use as execution checklist — companion to legal_entity_decision_2026_06.md (decision rationale). Verified 2026-06-03 with WebSearch across IRS, Stripe Atlas, Delaware, Mercury sources."
metadata: 
  node_type: memory
  type: project
  originSessionId: 9d0d77ac-9cb3-48cb-941e-f22b13d9c4e0
---

# Delaware C-corp execution plan — Vlad Ozinkovskyi 2026-06

**Status:** 🟡 **PHASE C ACTIVE — 2026-06-05.** Stripe Atlas application SUBMITTED Jun 5 ("AntAtlas, Inc.", 10M/9M/1M, 4yr/1yr/double-trigger, IP contribution, no SSN/ITIN). Passive waiting for IRS EIN (~Jul 1-10 expected). Decision rationale in [[legal_entity_decision_2026_06]].

**Founder context:** Solo, Portugal-resident, no US SSN, antatlas.ai live, planning SF move medium-term.
**Forcing function:** Phase 0 buffer Jun 7-21; Phase 3 first invoice gate Sept 7.

**Critical path:** Jun 8 (Atlas submit) → Jul 15-20 (full operational, EIN + Mercury + credits) ≈ **5-6 weeks**.
**ITIN deferred** — not part of active critical path (use Portuguese NIF + Reference ID instead per [IRS Form 5472 instructions](https://www.irs.gov/instructions/i5472)). Apply only on trigger event (salary / dividends / US move).

---

## Critical path Gantt

```
✅ Jun 4-5     ── Phase A: Pre-flight DONE (DE name + USPTO + handles checked, corp email live; IFICI confirmed not eligible)
✅ Jun 5       ── Phase B: Stripe Atlas SUBMIT DONE ($500 charged, AntAtlas Inc. filed)
🟡 Jun 6-9    ── [in progress] Incorporation by Atlas (1-2 biz days, automatic)
🟡 Jun 8-12   ── [in progress] Atlas auto-files 83(b) + EIN application (automatic)
🟡 Jun 6-Jul 10 ─ PASSIVE WAIT: IRS processes EIN (15-25 biz days)
              ├── Your only action: check Atlas dashboard for 83(b) confirmation by Jun 19
              └── Use waiting time for Phase 1 outbound prep (per roadmap)
   Jul 10-15   ── Phase E: Mercury bank + W-8BEN (with NIF) + IP + domain transfer
   Jul 15-17   ── Phase F: Credit programs batch apply
   Apr-Jun 2027 ── First PT Modelo 3 + Anexo J declarations (€200-400 accountant)
   Mar 1, 2027 ── First DE franchise tax + annual report ($450)
   Mar 15, 2027 ── First Form 1120 + 5472 via CPA ($500-800) — uses NIF + Reference ID, no ITIN

[DEFERRED] Phase D: ITIN application — skip until trigger event
           (salary / dividends / US move). Form 5472 uses NIF + Reference ID.

[STILL PENDING IN PARALLEL] A1: PT tax advisor consult — CFC + Anexo J + Social Security clarification (OPTIONAL — IFICI confirmed NOT eligible 2026-06-05, lower urgency without that upside)
[STILL PENDING IN PARALLEL] A2: PT immigration counsel — IF on Startup Visa
[STILL PENDING IN PARALLEL] A3d: Claim 4 social handles (Reddit/GitHub/LinkedIn/Bluesky) — 15min during wait
```

## Status tracking

Use this checklist to track progress. Update STATUS column as you complete each step.

---

## Phase A — Pre-flight (Jun 4-7, 4 days)

Goal: Verify CFC + visa OK before paying $500 to Atlas.

| Step | Action | Time | Cost | STATUS | Link |
|---|---|---|---|---|---|
| A1 | **PT tax advisor consult** — CFC clarification + Anexo J reporting + Startup Visa interaction | 1.5h | €100-200 | ☐ | [htj.tax US Expat Tax PT](https://htj.tax/us-expat-tax-portugal/) or [DMA Tax](https://dmatax.pt/) or [HK Consulting](https://www.hkconsulting.pt/) |
| A2 | **PT immigration counsel** (only IF on Startup Visa) — confirm Delaware-only filing OK | 1h | €100-200 | ☐ | Any PT immigration lawyer |
| A3 | Verify "AntAtlas, Inc." name availability | 5min | $0 | ✅ DONE 2026-06-05 (available) | [DE Name Search](https://icis.corp.delaware.gov/Ecorp/EntitySearch/NameSearch.aspx) |
| A3b | **USPTO trademark search** for "AntAtlas" | 3min | $0 | ✅ DONE 2026-06-05 (clean) | [USPTO TESS](https://tmsearch.uspto.gov/) |
| A3c | **Social handles batch check** (10 platforms) | 5min | $0 | ✅ DONE 2026-06-05 | Results below |
| A3d | **Claim available social handles** (15 min batch — Reddit, GitHub org, LinkedIn company, Bluesky) | 15min | $0 | ☐ pending — do during EIN waiting period | See "A3c results" below |
| A3e | **Set up corporate email** v.ozinkovskyi@antatlas.ai via Cloudflare Email Routing (free) BEFORE Atlas filing | 10min | $0 | ✅ DONE 2026-06-05 | [Cloudflare Email Routing](https://www.cloudflare.com/products/email-routing/) |
| A4 | Prep Atlas application data: single founder, **10M authorized / 9M issued (90%) / 1M unissued option pool (10%)** — Stripe Atlas 2026 default (correction from earlier 8M/2M recommendation: 10% pool reflects current Series A market) | 1h | $0 | ✅ DONE 2026-06-05 (submitted via Atlas form) | — |

### A3c results — social handles check (2026-06-05)

| Platform | Status |
|---|---|
| GitHub `/AntAtlas` | ✅ AVAILABLE — claim today |
| LinkedIn `/company/antatlas` | ✅ AVAILABLE — claim today |
| Reddit `u/AntAtlas` | ✅ AVAILABLE — claim today |
| Bluesky `antatlas.bsky.social` + `antatlas.ai` custom domain | ✅ AVAILABLE — claim today |
| Twitter/X `@AntAtlas` | ❌ TAKEN by "Tusem rimed" (squatter) — TM dispute Q3 2027 |
| Instagram `@antatlas` | ❌ TAKEN — TM dispute later if needed |
| TikTok `@antatlas` | ❌ TAKEN — low priority for B2B dev-tool |
| YouTube `@AntAtlas` | ❌ TAKEN — continue using existing channel for demo |
| Product Hunt `@antatlas` | ⚠️ Cloudflare-blocked — manual check needed |

**Strategic:** 4 most important platforms for B2B dev tool (GitHub + LinkedIn + Reddit + Bluesky) all available. Other platforms can be recovered via USPTO trademark dispute after Q3 2027 if needed.

**Phase A output:** Confirmation that CFC not triggered (per [[legal_entity_decision_2026_06]] — US 21% > 50% PT threshold) + visa OK + Atlas form data ready + corp email (vlad@antatlas.ai) live + 4 social handles claimed.

---

## Phase B — Stripe Atlas submission ✅ **COMPLETED 2026-06-05**

Goal: Get the corp on the wire. **DONE.**

| Step | Action | Time | Cost | STATUS | Link |
|---|---|---|---|---|---|
| B1 | Create Stripe account | 5min | $0 | ✅ DONE | [stripe.com](https://stripe.com) |
| B2 | **Submit Stripe Atlas application** as "AntAtlas, Inc." | 30min | $500 | ✅ DONE | [stripe.com/atlas](https://stripe.com/atlas) |
| B3 | Specified: non-US founder, Delaware **C-corp**, single founder, 10M/9M/1M structure, 4yr vesting + 1yr cliff + double-trigger, IP contribution, no SSN/ITIN | within B2 | — | ✅ DONE | — |
| B4 | Pay $500 setup | — | $500 charged | ✅ DONE | — |

**Phase B output:** Atlas application submitted, $500 charged, **Phase C started 2026-06-05** (passive waiting for IRS).

**Phase C expected completion:** ~July 1-10, 2026 (EIN target Jul 1-10 = 15-25 biz days from Jun 5 submission).

---

## Phase C — Incorporation + EIN waiting 🟡 **IN PROGRESS (started 2026-06-05)** — **100% Atlas-managed, NO action required from founder**

Goal: Passive waiting. Atlas handles EVERYTHING — incorporation, share issuance, 83(b) filing, EIN application end-to-end. Your only role: wait + occasional dashboard check.

| Step | Action | Wait time | STATUS | Who does it |
|---|---|---|---|---|
| C1 | Delaware Certificate of Incorporation filed | 1-2 business days | 🟡 expected by Jun 8-9 | **Atlas automatic** |
| C2 | 9M shares issued to founder + bylaws + stock purchase agreements generated | auto with C1 | 🟡 expected by Jun 8-9 | **Atlas automatic** |
| C3 | **83(b) election auto-filed with IRS by Atlas** — **verify confirmation in Atlas dashboard by Jun 19 (day 14)** | 1-3 days | 🟡 expected by Jun 8-12 | **Atlas automatic** (verify via dashboard) |
| C4 | EIN application (Form SS-4) submitted to IRS via fax (non-SSN path) | submitted instantly by Atlas | 🟡 expected by Jun 6-8 | **Atlas automatic** |
| C5 | **IRS processes EIN** — bottleneck is IRS, NOT Atlas. No party can speed this up | **15-25 business days** = 3-5 calendar weeks | 🟡 expected Jul 1-10 | **IRS** |
| C6 | Atlas receives EIN letter (CP 575) from IRS → delivers to your Atlas dashboard | 1-3 days after IRS issues | 🟡 expected Jul 3-13 | **Atlas automatic** |

**Critical:** no forms to fill, no faxes to send, no IRS calls from you. Atlas owns the entire pipeline end-to-end.

### Your ONLY actions during the 5-week window

| When | Action | Why |
|---|---|---|
| **Jun 12-19** (Day 7-14) | Open Atlas dashboard → verify 83(b) confirmation visible | 30-day 83(b) deadline = ZERO tolerance, hard cutoff (~Jul 5) |
| **Jun 19** (Day 14) if no 83(b) confirmation in dashboard | Manually file [Form 15620 online](https://www.irs.gov/forms-pubs/about-form-15620) as backup | Don't risk missing deadline; takes 10 minutes |
| **Jun 20 - Jul 10** (Day 15-25) | Periodically check Atlas dashboard for EIN status | Just passive monitoring |
| **Jul 17+** (Day 30+ business days without EIN) | Contact [Atlas support](https://support.stripe.com/) | Escalation path (rare; IRS occasionally delays) |

### What EIN bottleneck blocks while you wait

EIN waiting period prevents: Mercury bank application, credit program applications, signing contracts in corp name. Use the 5-week passive window for:
1. Phase D (ITIN) **IF you decided to apply** — runs fully in parallel, doesn't need EIN
2. Phase A pre-flight items (if not done)
3. Phase 1 outbound prep (per [[project_roadmap_to_paid_2026_06]] Phase 1 starts Jun 22)
4. Sales Partner can namecheck "AntAtlas, Inc. (US C-corp in formation)" until EIN arrives

**Phase C output (by Jul 15):** Company incorporated, 83(b) filed (CONFIRMED in Atlas dashboard), EIN received in Atlas dashboard, bylaws + stock purchase agreements available for download.

---

## Phase D — ITIN application (OPTIONAL — skip for Vlad's current setup)

**Updated 2026-06-05 after IRS Form 5472 instructions re-verification:** ITIN is **NOT mandatory** for C-corp (non-DE) foreign shareholder reporting. Form 5472 accepts **Portuguese NIF (as FTIN) + Reference ID Number** combination. Reference ID Number is assigned by your CPA in Form 5472 itself — no IRS application required.

### Recommended: SKIP Phase D for now

| Why skip | Detail |
|---|---|
| ITIN not required for Form 5472 | Use NIF + Reference ID per IRS Form 5472 instructions (12/2024) |
| ITIN not required for Mercury W-8BEN | Portuguese NIF goes in "Foreign tax identifying number" field |
| ITIN not required for any current operational need | C-corp banking, contracts, credits all work via EIN (company) + NIF (you) |
| Saves $200-400 CAA fee + 7-11 weeks waiting | No benefit at this stage |

### Trigger events that would make ITIN necessary later

Apply for ITIN ONLY when one of these happens:

| Trigger | Why ITIN needed | Lead time |
|---|---|---|
| Start paying yourself salary from C-corp | US payroll requires personal TIN | Apply ~12 weeks before payroll start |
| Receive dividend distribution from C-corp | Without ITIN = automatic 30% backup withholding (vs 15% US-PT treaty rate with ITIN) | Apply 12 weeks before first distribution |
| Move to US on O-1A/E-2/L-1 visa | New US tax filing obligations as resident/non-resident alien | Immigration lawyer handles in parallel with visa |
| Need to file personal US tax return (Form 1040-NR) | US-source personal income | Apply with first return |
| Open US bank account on personal name (not corp) | Required for personal US banking | If/when needed |

### If trigger event activates — process (Exception 4 allows advance application)

| Step | Action | Time | Cost | Link |
|---|---|---|---|---|
| D1 | Find Portugal IRS Certifying Acceptance Agent (CAA) | 30min | $0 | [IRS Acceptance Agents Portugal](https://www.irs.gov/individuals/international-taxpayers/acceptance-agents-portugal) — KNOW2GROW in Algés |
| D2 | Schedule CAA appointment, bring passport (CAA certifies locally — no need to mail original to IRS) | 1h | $200-400 CAA fee | — |
| D3 | CAA fills [Form W-7](https://www.irs.gov/forms-pubs/about-form-w-7) + Certificate of Accuracy | within D2 | — | — |
| D4 | CAA submits W-7 + certified passport copy to IRS Austin TX | 1 day | — | — |
| D5 | ITIN processing wait | **7-11 weeks** | passive | [ITIN status check](https://www.irs.gov/tin/itin/checking-your-itin-status) |

**Phase D current status:** **DEFERRED**. Not part of active critical path. Revisit only when trigger event becomes imminent.

---

## Phase E — Banking + IP + Domain (post-EIN, Jul 15-20, 5 days)

Goal: Activate operational infrastructure once EIN unblocks it.

| Step | Action | Time | Cost | STATUS | Link |
|---|---|---|---|---|---|
| E1 | **Mercury bank application** via Atlas referral | 30min apply, 1-7 days approval | $0 | ☐ | [Mercury via Atlas](https://mercury.com/atlas) or [mercury.com](https://mercury.com/) |
| E2 | Sign **W-8BEN form** at Mercury account opening — prevents auto 30% backup withholding | 15min | $0 | ☐ | [IRS Form W-8BEN](https://www.irs.gov/forms-pubs/about-form-w-8-ben) |
| E3 | Initial capital contribution: wire $500-1000 personal → C-corp Mercury (paid-in capital) | 15min | wire fee if any | ☐ | Document in board minutes |
| E4 | **Founder IP Assignment Agreement** sign (Atlas template) | 1h | $0 | ☐ | [Cooley GO free templates](https://www.cooleygo.com/documents/) as backup |
| E5 | **Transfer antatlas.ai domain ownership** personal → C-corp via registrar | 30min | $0 | ☐ | Cloudflare Registrar admin panel |
| E6 | GitHub org transfer / create AntAtlasInc org and migrate repos | 30min | $0 | ☐ | [GitHub org transfer docs](https://docs.github.com/en/organizations) |

**Phase E output:** Mercury active, IP cleanly assigned to corp, domain + code under corp ownership.

---

## Phase F — Credit programs batch (Jul 20-22, 2 days)

Goal: Activate all credit programs in one focused batch. EIN required.

| # | Program | Apply time | Wait | STATUS | Link |
|---|---|---|---|---|---|
| F1 | **Microsoft for Startups Founders Hub** ($150K Azure + $2.5K OpenAI + GitHub Enterprise + LinkedIn Premium) | 30min | 1-2 weeks | ☐ | [foundershub.startups.microsoft.com](https://foundershub.startups.microsoft.com/) |
| F2 | **AWS Activate Founders** ($1K credits) | 15min | instant-1 week | ☐ | [aws.amazon.com/activate](https://aws.amazon.com/activate/) |
| F3 | **Anthropic Startup Program** ⚠️ ONE-SHOT — solo $300-1,300 + priority rate limits + community. Cannot reapply. | 30min | rolling, 1-3 weeks | ☐ | [claude.com/programs/startups](https://claude.com/programs/startups) |
| F4 | **Anthology Fund** (separate from F3, doesn't burn one-shot — fund, not credits) | 30min | months | ☐ | [anthology.anthropic.com](https://anthology.anthropic.com/) |
| F5 | **Atlassian for Startups** (Free Confluence × 12mo) | 15min | 1-2 weeks | ☐ | [atlassian.com/software/startups](https://www.atlassian.com/software/startups) |
| F6 | **Notion for Startups** ($1K credits) | 15min | days | ☐ | [notion.so/startups](https://www.notion.so/startups) |
| F7 | **Linear for Startups** (Free × 12mo) | 15min | days | ☐ | [linear.app/method/startups](https://linear.app/method/startups) |
| F8 | **Brex for Startups** (corporate card + sign-up bonus) | 30min | 1 week | ☐ | [brex.com/startups](https://www.brex.com/startups) |
| F9 | **NVIDIA Inception** (GPU discounts + resources) | 30min | 1-2 weeks | ☐ | [nvidia.com/en-us/startups](https://www.nvidia.com/en-us/startups/) |
| F10 | **Vanta for Startups** ($5K SOC 2 credit) — CLAIM IN PHASE 3 ONLY, not now | wait | — | ☐ | Atlas perks dashboard |

**Phase F output:** $8-30K real cash impact credits activated (most via Stripe Atlas perks bundle + standalone applications).

**Anti-pattern:** don't migrate workload (e.g., to Azure to "use" $150K MS credits) — Cloudflare Workers stack works. Credits are passive perks, not infra-decision drivers.

---

## Phase G — Ongoing maintenance (recurring)

Set calendar reminders NOW for these. Missing them is catastrophic.

| Date | Recurring action | Cost | Miss-penalty | STATUS | Link |
|---|---|---|---|---|---|
| **30 days after stock grant (~Jul 14, 2026)** | Verify 83(b) confirmation received | $0 | Lose preferential tax forever on founder shares | ☐ | [Form 15620 backup](https://www.irs.gov/forms-pubs/about-form-15620) |
| **Sep 1, 2026** | Verify ITIN received | $0 | Form 5472 risk in Mar 2027 | ☐ | [ITIN status check](https://www.irs.gov/tin/itin/checking-your-itin-status) |
| **Jan 2027** | Book CPA for Form 1120 + 5472 filing | $0 | scrambling later | ☐ | See "CPA selection" below |
| **Mar 1, 2027** | DE Franchise Tax + Annual Report ($450) — self-file | $450 | $200 + 1.5%/mo interest | ☐ | [DE Pay Taxes](https://corp.delaware.gov/paytaxes/) |
| **Mar 15, 2027** | First **Form 1120 + 5472** filing via CPA | $500-800 | **$25,000 per missed form, +$25K after 90-day IRS notice** | ☐ | [Form 1120](https://www.irs.gov/forms-pubs/about-form-1120) + [Form 5472](https://www.irs.gov/forms-pubs/about-form-5472) |
| **April-May 2027** | PT Modelo 3 + Anexo J (PT personal IRS, includes Mercury reporting) | €200-400 | PT IRS penalties | ☐ | [Portal das Finanças](https://www.portaldasfinancas.gov.pt/) |
| **June 2027** | Stripe Atlas registered agent renewal ($100/yr) | $100 | service lapse | ☐ | Atlas dashboard |
| **Annually thereafter** | Same cycle | ~$1,675-2,600 | same penalties | recurring | — |

---

## CPA selection — Foreign-specialist options (NOT Kruze)

For pre-revenue zero-income Y1, foreign-specialist CPAs $500-800. Avoid premium VC-focused firms (Kruze $2K+) at this stage.

| CPA firm | Form 1120 + 5472 cost (Y1 zero-revenue) | Specialization | Link |
|---|---|---|---|
| **Greenback Tax Services** | $500-800 | Foreign founders + US expats | [greenbacktaxservices.com](https://www.greenbacktaxservices.com/) |
| **Bright!Tax** | $600-900 | US expat / foreign-owned entities | [brighttax.com](https://brighttax.com/) |
| **O&G Tax & Accounting** | $500-700 | Foreign-owned LLC/corp specialty | [oandgaccounting.com](https://oandgaccounting.com/) |
| **SDC CPA** | $500-1,000 | Form 5472 focus | [sdocpa.com](https://www.sdocpa.com/) |
| **Shay CPA** | $600-1,000 | Foreign founder Delaware C-corp focus | [shaycpa.com](https://shaycpa.com/) |

**Action:** book CPA in January 2027 for March 15 filing. Don't wait until February.

---

## Hidden gotchas (execution-specific)

1. **Verify 83(b) confirmation explicitly.** Atlas auto-files but ASK Atlas support for filing receipt. If silence within 2 weeks → manually file [Form 15620](https://www.irs.gov/forms-pubs/about-form-15620) online as backup. **30-day window has ZERO tolerance.** Set reminder for 28-day mark to verify.

2. **EIN delay = 3-5 weeks for non-SSN founder, but 100% passive on your side.** Atlas submits SS-4 to IRS automatically (no action from you). Bottleneck is IRS manual processing time for non-SSN founders, not Atlas. Blocks Mercury, credit applications, contracts in corp name. Use the wait window for Phase 1 outbound prep, Sales Partner enablement, content creation — NOT for ITIN (deferred per Phase D update).

3. **Mercury approval not guaranteed.** Rare for DE C-corp + Atlas pedigree but happens. Fallback: Brex Business or Wise Business (more friction for foreign). Don't open multiple bank applications simultaneously — looks suspicious.

4. **Capital contribution audit trail.** Wire $500-1000 personal → Mercury on day 1 as paid-in capital. Document in board minutes (template via Atlas). This creates clean accounting baseline.

5. **GitHub IP transfer.** If AntAtlas code is in your personal GitHub, create org `AntAtlasInc` and transfer repos AFTER E4 (IP assignment). Otherwise IP transfer is incomplete at code level — investor DD red flag.

6. **AntAtlas trademark (optional, defensive).** USPTO TEAS Plus $250 + ~$0 for DIY search. Not Phase 0 priority but consider Phase 2-3 to prevent squatter risk. Self-file possible via [USPTO TEAS](https://www.uspto.gov/trademarks/apply).

7. **Don't change Atlas defaults without reason.** 10M authorized + 80% issued + 4-year vesting + 1-year cliff is investor-default. Changing requires lawyer review. Keep KISS.

---

## Status summary template

When returning to this guide, fill out your current state:

```
Today's date: _______________
Current phase: A / B / C / D / E / F / G
Days since Atlas submission: _______
Days since ITIN application: _______
EIN status: pending / received (___________)
ITIN status: pending / received (___________)
Mercury status: not opened / pending / open (___________)
Next deadline: _______________
Blockers: _______________
```

---

## Stop conditions (when to pause + reassess)

- **PT advisor flags CFC trigger as material** → restructure (PT holding + DE operating sub) before Atlas submission
- **Atlas EIN delayed >30 business days** → contact Atlas support; rare but happens
- **Mercury application rejected** → fall back to Brex Business; do NOT open Wise Business in parallel
- **ITIN delayed >12 weeks** → call IRS 1-800-908-9982 to check status; resubmit if lost
- **83(b) confirmation missing at day 25** → manually file Form 15620 online IMMEDIATELY as backup

---

## Cross-references

- [[legal_entity_decision_2026_06]] — decision rationale, cost verification, sources, hidden risks
- [[project_roadmap_to_paid_2026_06]] — Phase 0 buffer Jun 7-21 is the execution window; Phase 3 Sept 7 first invoice gate REQUIRES entity
- [[project_pilot_pricing_2026_05]] — Business tier $1,490 customer legal teams need C-corp to sign

---

## All sources (verified 2026-06-03)

### Stripe Atlas
- [Stripe Atlas official](https://stripe.com/atlas)
- [Stripe Atlas Documentation — Signup](https://docs.stripe.com/atlas/signup)
- [Stripe Atlas docs — incorporation documents](https://docs.stripe.com/atlas/incorporation-documents)
- [Stripe Atlas company types](https://docs.stripe.com/atlas/company-types)

### Delaware
- [DE Division of Corporations — Name Search](https://icis.corp.delaware.gov/Ecorp/EntitySearch/NameSearch.aspx)
- [DE Franchise Tax payment portal](https://corp.delaware.gov/paytaxes/)
- [DE Franchise Tax calculator](https://corp.delaware.gov/frtaxcalc/)
- [DE Annual Report info](https://corp.delaware.gov/frtax/)

### IRS forms
- [Form SS-4 (EIN)](https://www.irs.gov/forms-pubs/about-form-ss-4)
- [How to apply for EIN (international)](https://www.irs.gov/businesses/small-businesses-self-employed/how-to-apply-for-an-ein)
- [Form 15620 (83(b) election online)](https://www.irs.gov/forms-pubs/about-form-15620)
- [Form W-7 (ITIN)](https://www.irs.gov/forms-pubs/about-form-w-7)
- [Form W-8BEN](https://www.irs.gov/forms-pubs/about-form-w-8-ben)
- [Form 1120](https://www.irs.gov/forms-pubs/about-form-1120)
- [Form 5472](https://www.irs.gov/forms-pubs/about-form-5472)
- [Form 5472 instructions](https://www.irs.gov/instructions/i5472)
- [Acceptance Agents — Portugal](https://www.irs.gov/individuals/international-taxpayers/acceptance-agents-portugal)
- [ITIN status check](https://www.irs.gov/tin/itin/checking-your-itin-status)
- [Obtaining ITIN from abroad](https://www.irs.gov/individuals/international-taxpayers/obtaining-an-itin-from-abroad)

### Banking
- [Mercury Business Banking](https://mercury.com/business-banking)
- [Mercury via Atlas](https://mercury.com/atlas)
- [Mercury Eligibility](https://support.mercury.com/hc/en-us/articles/28770467511060-Eligibility)

### Credit programs
- [Microsoft Founders Hub](https://foundershub.startups.microsoft.com/)
- [AWS Activate](https://aws.amazon.com/activate/)
- [Anthropic Startup Program](https://claude.com/programs/startups)
- [Anthropic VC Partner Program](https://claude.com/contact-sales/vc-partner)
- [Anthology Fund](https://anthology.anthropic.com/)
- [Atlassian for Startups](https://www.atlassian.com/software/startups)
- [Notion for Startups](https://www.notion.so/startups)
- [Linear for Startups](https://linear.app/method/startups)
- [Brex for Startups](https://www.brex.com/startups)
- [NVIDIA Inception](https://www.nvidia.com/en-us/startups/)

### CPAs (foreign-specialist)
- [Greenback Tax Services](https://www.greenbacktaxservices.com/)
- [Bright!Tax](https://brighttax.com/)
- [O&G Tax & Accounting](https://oandgaccounting.com/)
- [SDC CPA](https://www.sdocpa.com/)
- [Shay CPA](https://shaycpa.com/)

### Portugal
- [Portal das Finanças (PT IRS)](https://www.portaldasfinancas.gov.pt/)
- [htj.tax — US Expat Tax in Portugal](https://htj.tax/us-expat-tax-portugal/)
- [DMA Tax](https://dmatax.pt/)
- [HK Consulting](https://www.hkconsulting.pt/)

### Templates + reference
- [Cooley GO — Free legal templates](https://www.cooleygo.com/documents/)
- [USPTO TEAS — Trademark filing](https://www.uspto.gov/trademarks/apply)
- [83(b) Election Guide — Carta](https://carta.com/learn/equity/stock-options/taxes/83b-election/)
- [GitHub org transfer docs](https://docs.github.com/en/organizations)
