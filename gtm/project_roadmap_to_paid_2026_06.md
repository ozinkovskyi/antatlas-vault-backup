---
name: antatlas-roadmap-to-paid-customers-websummit-nov-2026
description: "22-week dated roadmap (2026-06-01 → 2026-11-10) in 5 sequenced phases — Pre-flight, First Contact, Pilot Run, Convert, Raise+WebSummit. Hard deadlines, exit gates, sequencing rationale, risk table, investor narrative target. Anchored to WebSummit Lisbon Nov 2026 where AntAtlas passed validation and will raise. Target end-state: ≥5 paid + ≥$1.5K MRR + 30 days retention data + 5 investor meetings at WebSummit."
metadata: 
  node_type: memory
  type: project
  originSessionId: 9d0d77ac-9cb3-48cb-941e-f22b13d9c4e0
---

# AntAtlas — Roadmap to Paid Customers + WebSummit

> **⚠️ SUPERSEDED 2026-06-18 by [[project_roadmap_v2_websummit_sf_2026_06]]**
> This v1 file is kept as historical reference for: full risk-mitigation table, sequencing rationale, target-metrics table, and "when to rewrite roadmap" trigger conditions. For the ACTIVE roadmap with updated North Star ($4,500 MRR floor), 3-path fork, SF Phase 5, YC F26/W27 reapply slots, resignation-done updates, and AI-bill-economics wedge re-framing — see v2.

**Span:** 2026-06-01 → 2026-11-10 (22 weeks).
**End anchor:** WebSummit Lisbon mid-November 2026. AntAtlas passed validation; will be raising.
**End-state target by Nov 10:** ≥5 paid customers, ≥$3K MRR, ≥30 days of paid retention data, ≥5 investor meetings booked at WebSummit. (MRR targets per 2026-06-01-v2 pricing: 5 Team $390 + 2 Business $1,490 = $4,930 stretch; 5 Team only = $1,950 floor.)

**Companion documents:**
- Pricing source of truth: [[project_pilot_pricing_2026_05]]
- Landing-page execution: `antatlas-navigator/tasks/pricing-positioning-rework.md`
- Why rejected scope NOT in this plan: [[project_pilot_pricing_2026_05]] section "Rejected scope expansions 2026-06-01"

---

## Sequencing rationale (why this order — non-negotiable)

The 5 phases are strictly ordered because each produces something the next phase REQUIRES.

| Phase | Produces | Without it, next phase fails because |
|---|---|---|
| **0. Pre-flight** | Gate A shipped, pricing visible, single-wedge positioning | Pilot demos show buyer green badges on drifting docs (false negative) → buyer doesn't trust product → no signed pilot |
| **1. First Contact** | 5 signed design partners | No pilot = no usage data = no conversion proof = no paid customers = no MRR |
| **2. Pilot Run** | 2 cohorts × 4 weeks × 5 partners = 40 pilot-weeks of usage data + Gate B | Single pilot is 4 weeks (founder decision, supersedes earlier 8-week target). Phase 2 window absorbs 2 cohorts back-to-back to keep pilot-weeks volume intact |
| **3. Convert** | 3-5 paid customers, first MRR booked | "MRR" without 30+ days of paid usage reads as "trial revenue" to investors |
| **4. Raise + WebSummit** | Investor deck with real numbers, demo loop, follow-ups | Without Phase 3 done, WebSummit conversations are pre-revenue pitch which raises 3× harder |

**You cannot skip ahead** for these specific structural reasons:
- Skipping Gate A → pilot fails (per pricing memory line about Staff/Principal buyers not signing today)
- Skipping pricing visibility → every email-lead requires a sales call → solo founder hits bandwidth wall at ~5 leads/week
- Shortening pilots to 4 weeks → buyer's CTO update lacks weight (≥6 weeks gives "habit formed" signal)
- Skipping 30-day paid usage → investor deck shows "trial conversion %" not "MRR + retention" — different valuation

**The 22-week budget has NO buffer for scope expansion.** Any new product surface (doc storage, MCP server, GitLab integration, Notion integration) explicitly rejected in [[project_pilot_pricing_2026_05]] until at least Phase 3 complete. Re-litigation of those decisions auto-fails the plan.

---

## Phase 0 — Pre-flight (Jun 1 → Jun 21, 3 weeks)

**Goal:** Ship the 3 things that gate every other phase. Nothing else.
**Hard deadline:** **2026-06-21**.
**Exit criteria:** Director-level buyer landing on antatlas.ai sees correct positioning, sees pricing, and the freshness dashboard shows correct state on a real Confluence + GitHub install.

### Week 1 (Jun 1-7) — Gate A + Hero
- **Mon-Wed:** Ship Gate A — freshness UI bug at `antatlas-app/src/hooks/useFreshness.ts` (verify line :108). Render `DocFreshnessState.state`, not legacy `FreshnessScore`. Restart api + worker per `feedback_restart_both_on_commit`. Test on local fixture.
- **Thu-Fri:** Ship P0 #1 (`Pricing.tsx` + `/pricing` route in antatlas-navigator). 4-tier ladder ($0 Design Partner / $390 Team / $1,490 Business / $4,500+ Enterprise) + honest gated-features list.
- **Sat:** Ship P0 #2 — `Hero.tsx` rewrite to single freshness wedge.

### Week 2 (Jun 8-14) — Collapse pillars + strengthen pilot offer
- **Mon-Tue:** P0 #3 (demote sample-map section in `Index.tsx:69-91`) + P0 #4 (collapse `ProductPillars.tsx` to lead with freshness)
- **Wed:** P0 #5 — strengthen `PilotOffer.tsx:112-114` success metric to "≥5 pages + 1-page report"
- **Thu:** P0 #6 (`FAQ.tsx:22-23` Backstage positioning weapon) + P0 #7 (`PilotOffer.tsx:217-222` pricing teaser)
- **Fri:** Deploy to production. Smoke test in incognito.

### Week 3 (Jun 15-21) — SEO foundation + buffer
- **Mon-Tue:** Google Search Console + Bing Webmaster per `seo-geo-playbook.md` Day 1. Submit sitemap, request indexing of `/` and `/pricing`.
- **Wed-Thu:** P1 #8 (Team vs Business decision tree) + P1 #9 (YC discount on Team) + P1 #10 ("what's not built yet" honest list)
- **Fri:** Cold-email template finalized + ICP list of 50 Series-B/C VPEs assembled (LinkedIn + GitHub + post-migration trigger search)
- **Sat:** Buffer for slippage

**PHASE 0 EXIT GATE — 2026-06-21:**
1. Open antatlas.ai in incognito → freshness wedge headline visible within 2s
2. See `/pricing` page with all 5 tiers without booking a sales call
3. Install AntAtlas on test repo → correct freshness state in dashboard
4. ICP list of 50 targets ready in CRM/spreadsheet

If ANY of the above 4 fail, **do not start Phase 1 outbound**. Slip Phase 0 by max 1 week; if longer, escalate (re-scope ICP, simplify, or call for advisor input).

---

## Phase 1 — First Contact (Jun 22 → Jul 12, 3 weeks)

**Goal:** Sign 5 design partners with pilot agreements naming post-pilot tier.
**Hard deadline:** **2026-07-12**.
**Exit criteria:** 5 signed design partner agreements. Each agreement names the post-pilot tier (Team $390 launch / $500 list, or Business $1,490) so buyer pre-commits to renewal price.

### Week 4 (Jun 22-28) — Calibrate outbound
- **Mon:** Send first 10 cold emails. Use template from session 2026-06-01.
- **Tue-Wed:** Ship `/vs/backstage` page (P1 #11) — first competitor positioning page
- **Thu-Fri:** Iterate cold-email based on response rate. Target ≥10% reply rate, ≥3% meeting-booked rate
- **Sat:** Ship `/audit` public-URL doc reader lead magnet (manual fulfillment for now, ~4h build)

### Week 5 (Jun 29 - Jul 5) — Distribution artifact
- **Mon-Tue:** Run AntAtlas on a chosen OSS project (e.g., Backstage plugin OR Kubernetes subproject with public docs). Document findings.
- **Wed-Thu:** Write blog post: "We ran AntAtlas on [project]. Here are 7 pages that disagreed with the code."
- **Fri:** Show HN Tuesday/Wednesday 8am EST. LinkedIn + X cross-post. Reddit r/devops + r/platformengineering.
- **Sat:** Send batch 2 of outbound (40 emails)

### Week 6 (Jul 6-12) — Close 5
- **Mon-Fri:** 20+ calls/demos. Hard goal: 5 signed design-partner agreements.
- **Sat:** Pilot agreement template + onboarding doc finalized

**PHASE 1 EXIT GATE — 2026-07-12:**
- ≥5 signed design-partner agreements
- Each agreement: 4-week scope, success metric ("≥5 stale pages reviewed, named owners, 1-page report"), post-pilot tier named

**If <3 signed by 2026-07-12: STOP outbound and reassess.** Likely root cause is positioning, ICP, or trigger event — NOT integration gaps. Do 10 buyer interviews (interviews, NOT demos) to debug positioning before resuming. Do not patch with new product features.

---

## Phase 2 — Pilot Run (Jul 13 → Sep 6, 8-week window = 2 cohorts × 4-week pilots)

**Goal:** Run pilots to a defensible outcome. Ship Gate B in parallel. Sign cohort 2.
**Hard deadline:** **2026-09-06**.
**Exit criteria:** All 5 pilots completed, each with 1-page pilot report. ≥3 partners with explicit "yes, we'd renew" signal.

### Weeks 7-8 (Jul 13-26) — Onboarding sprint
- Daily check-in with each design partner for first 2 weeks
- Build internal pilot tracking dashboard — what each partner found / fixed / dismissed per day
- Fix any first-touch bugs surfaced (priority over feature work)

### Weeks 9-10 (Jul 27 - Aug 9) — Mid-pilot
- Mid-pilot health check — is each partner on trajectory to hit success metric?
- Ship **Gate B** — route-file detection in `extractSpecDiff` (new `expressRoutes.ts` parser per pricing memory)
- Parallel outbound: 30 emails/week for cohort 2

### Weeks 11-12 (Aug 10-23) — Late pilot
- Stretch features per individual partner ask — **partner-specific only, do NOT generalize**
- Document "what each partner uses daily" — input to renewal conversation
- Sign 5 more design partners for cohort 2 (pilots start in Phase 3)

### Weeks 13-14 (Aug 24 - Sep 6) — Wrap
- Pilot retrospectives with each partner
- 1-page pilot report per partner (template: # stale docs found / # corrected / # killed / hours saved / named "near-miss" moments)
- Begin renewal conversations 7 days before each pilot end-date

**PHASE 2 EXIT GATE — 2026-09-06:**
- 5 pilot reports delivered
- ≥3 partners with verbal "yes, renew" signal
- Gate B shipped (Business tier route-file detection sellable)
- Cohort 2: 5 signed for Phase 3 start

**If <3 yes-signals: HARD PAUSE Phase 3.** Root cause is product-market, not sales. Do pilot post-mortem before pursuing paid conversion. Acceptable: extend Phase 2 by 2 weeks max while running paid conversion in parallel.

---

## Phase 3 — Convert (Sep 7 → Sep 27, 3 weeks)

**Goal:** Convert design partners to paid. First MRR booked.
**Hard deadline:** **2026-09-27**.
**Exit criteria:** ≥3 paid customers signed, ≥$1.2K MRR (3 Team minimum) ideally ≥$2.6K (3 Team + 1 Business), 5 cohort-2 pilots running.

### Week 15 (Sep 7-13) — Active conversion
- Convert renewal-yes partners to Team / Business / Enterprise based on size
- Negotiate annual: 12-month term gets 15% discount (anchors retention for raise narrative)
- Send pilot report as conversion artifact ("here's what your team would lose")

### Week 16 (Sep 14-20) — Onboard paid + cohort 2 starts
- Stripe / payment infrastructure live (if not already done in Phase 0)
- Onboard paid customers (transition from design-partner mode → paid mode in product)
- Start cohort 2 design-partner pilots (5 more, 4 weeks)

### Week 17 (Sep 21-27) — Stabilize
- Bug fixes for paid customers — fast SLA, weekly check-ins
- First customer case-study draft (with permission)
- **Resist building anything for paid customers that wasn't already promised** — see Hard Rules

**PHASE 3 EXIT GATE — 2026-09-27:**
- ≥3 paid customers
- ≥$1.2K MRR floor (3 Team) — stretch $2.6K+ (mix with 1 Business)
- 5 cohort-2 design partners onboarded
- ≥1 case-study draft started

**If <2 paid customers: WebSummit narrative weakens significantly.** Extend Phase 3 by 1 week max. Consider Phase 3.5 "discount cohort" — first 3 paid get $290 Team (25% off $390) for 6 months as anchor for retention data over dollar value.

---

## Phase 4 — Raise prep + WebSummit (Sep 28 → Nov 10, 6 weeks)

**Goal:** Convert WebSummit into term-sheet conversations.
**Hard deadline:** **2026-11-10** (WebSummit start).
**Exit criteria:** Demo loop refined, deck has 30 days of real MRR data, ≥5 investor meetings booked at WebSummit, ≥3 investors said "interested, send me the deck."

### Weeks 18-19 (Sep 28 - Oct 11) — Investor outreach
- Investor deck v1 — built on real Phase 3 numbers, not projections
- 20 warm intros sent via YC network, prior co-founders, advisors
- First 5 investor calls — pitch + gather feedback
- Iterate deck based on feedback patterns

### Weeks 20-21 (Oct 12-25) — WebSummit machinery
- Book WebSummit meetings via their platform (early, before slots fill)
- Demo loop refined: 5-min flow showing real freshness signal on a real pilot's repo (with permission)
- Sales materials: 1-pager, customer testimonials, pricing card, founder-story video
- Cohort 2 design partners hit mid-pilot — capture additional quotes for deck

### Weeks 22-23 (Oct 26 - Nov 10) — Final sprint + WebSummit
- Booth setup, demo schedule, materials shipped to Lisbon
- WebSummit attendance — daily debrief, daily LinkedIn post during event
- Within 48h post-event: follow-up email to every investor meeting

**PHASE 4 EXIT GATE — 2026-11-10:**
- ≥5 investor meetings booked at WebSummit
- ≥3 investors say "interested, send deck"
- Demo runs flawlessly in noisy WebSummit conditions

**If 0 follow-ups requested at WebSummit:** Narrative needs rework, not the company. Take 2 weeks post-WebSummit to redo deck before next investor cycle.

---

## Hard rules during 22 weeks (non-negotiable)

If broken, the plan slips. No exceptions.

1. **No new product surfaces until Phase 3 complete.**
   - No doc storage / hosting (rejected in [[project_pilot_pricing_2026_05]])
   - No MCP server (postponed to Phase 4+ per same)
   - No GitLab / Notion / GitBook / GitHub Wiki integration (rejected per same)
   - Only exception: 1 paid customer signs >$2K MRR contract conditional on a specific integration

2. **No A/B testing of positioning before Phase 3.** ICP must be sharp before variations are tested.

3. **No "what new feature should we build?" conversations with design partners until Phase 2 mid-point.** Listen, don't pitch new functionality.

4. **Time-box every Friday:** if a feature is taking >2× original estimate, kill it or simplify to MVP.

5. **Calendar discipline:** weekly target — 50% build, 30% outbound, 20% admin/health. Track in a simple spreadsheet. Drift >10% in any direction for >2 weeks = course-correct.

6. **No new branches in `antatlas-navigator` / `antatlas-app` / `antatlas-api` outside the planned phase work.** Means: no "let me quickly try X" side branches that suck a week.

7. **Sunday off.** Solo-founder burnout risk is the highest-probability failure mode of this plan.

8. **AI-cost / agent-context positioning stays SECONDARY frame.** Never lead a cold email, demo, or hero with "reduce your AI bill". Use only reactively when buyer surfaces AI cost OR matches AI Platform / DevEx-AI role. Promotion to primary frame gated on: (a) MCP server shipped, (b) before/after benchmark from ≥1 paid customer. Decision point: post-WebSummit Nov 10. Same guardrail mirrored in [[ref_sales_partner_kit]] §9b and the site FAQ.

---

## Risk-mitigation table

| Risk | Likelihood | Mitigation |
|---|---|---|
| Gate A reveals deeper bugs, slips Phase 0 past Jun 21 | Medium | If Gate A not shipping by Jun 14 (mid Phase 0), descope landing changes to absolute minimum (just pricing + hero) and ship freshness fix first. Skip P1 items, do them in Phase 1. |
| <3 design partners signed by Jul 12 | Medium | Pause outbound. Do 10 buyer interviews (NOT demos) to debug positioning. Adjust ICP definition + email template. Restart with new framing. **Do NOT patch with new integrations.** |
| Pilots show product doesn't deliver on freshness | Medium-High | If by week 4 of pilot ≥2 partners report "not finding useful stale docs" — hard pause Phase 2, do root-cause on freshness detection accuracy. May require Gate A.2 (depth fix on detection logic). |
| Conversion rate <60% in Phase 3 | Medium | Offer first paid cohort 6-month $290 Team (25% off $390) as anchor. Bank retention data over dollar value — investors weight retention 5× revenue at this stage. |
| Founder burnout (22 weeks intense) | **High** (single biggest risk) | Sunday off-limits. Weekly walk Monday morning. Therapist or equivalent monthly. Weekly tracker: did you sleep 7h ≥5 nights this week? If "no" two weeks in a row → cut scope, not sleep. |
| WebSummit doesn't yield investor interest | Low-Medium | Don't bet entire raise on WebSummit. Aim for 5 investor calls **before** WebSummit even starts. Phase 4 weeks 18-19 are about not depending on the event itself. |
| A paid customer asks for an integration during Phase 3 | Medium | Run the contract test: ≥$2K MRR conditional? If yes → build. If "would be nice" → log in `tasks/integration-requests.md` and refuse to build. Customer-revealed preference > customer-stated request. |
| Anthropic pricing changes mid-roadmap | Low | Recalibrate per-operation pricing in pricing memory math. Team quota (100 drafts + 500 summaries) is current exposure; Business and Enterprise scale with overage. |

---

## Target metrics by milestone

| Date | Design partners (active) | Pilots run | Paid customers | MRR | Investor calls |
|---|---|---|---|---|---|
| 2026-06-21 (end Phase 0) | 0 | 0 | 0 | $0 | 0 |
| 2026-07-12 (end Phase 1) | 5 | 0 | 0 | $0 | 0 |
| 2026-09-06 (end Phase 2) | 5 (cohort 2 signed) | 5 (cohort 1 done) | 0 | $0 | 0-2 (informal) |
| 2026-09-27 (end Phase 3) | 5 (cohort 2 mid-pilot) | 5 done + 5 running | **3-5** | **$1.2K-3K** (3 Team floor → 4 Team + 1 Business stretch) | 5 (initial outreach) |
| 2026-11-10 (WebSummit start) | 5 (cohort 2 wrapping) | 5 done + 5 nearly done | **5-7** | **$3K-6K** (5 Team floor → 4 Team + 3 Business stretch) | 5 booked at event |

---

## Investor narrative at Nov 10 (if plan executed)

> "We started building 2026 Q1. Spent Q2 narrowing positioning to a sharp wedge — freshness for engineering docs (Confluence + GitHub). Q3 ran 5 design-partner pilots, 3-5 converted to paid in September on monthly subscriptions averaging ~$830 (Team + Business blend at launch pricing). We're at $4-5K MRR, 60-80% pilot-to-paid conversion, 0 churn yet, second cohort of 5 already in pilot. Path to $10K MRR by Q1 2027 with the next conversion wave + first Enterprise close."

That story raises a seed round. The story "we built MCP and 5 integrations but don't have paid customers" does not.

---

## When to rewrite this roadmap

- **Phase 0 EXIT GATE missed by >1 week** — rebuild phase plan from new starting date
- **<3 design partners by Jul 12** — root-cause + rewrite Phase 1 strategy
- **<3 paid by Sep 27** — rewrite Phase 4 with different raise strategy (smaller round / bridge / extension)
- **Major external shock** (Anthropic pricing 3×, GitHub App policy change, Confluence API breaking change) — reassess affected phases
- **WebSummit dates shift** — recalculate Phase 4 timing

Otherwise, do NOT rewrite this. The plan working requires the founder to resist re-planning. Re-planning monthly is a coping mechanism for outbound friction.

---

## Cross-references

- [[project_pilot_pricing_2026_05]] — pricing tiers + rejected scope expansions
- [[ref_freshness_workflow]] — what Gate A actually fixes
- [[project_engine_redesign_diagrams]] — backend substrate (Gate B is a Phase 3 item there)
- [[project_impact_feature_system_design]] — F3 (drafter / Confluence write-back) — gated, NOT on this roadmap's critical path
- `antatlas-navigator/tasks/pricing-positioning-rework.md` — Phase 0 execution checklist
- `antatlas-api/tasks/enterprise-readiness.md` — why no SCIM/SAML on roadmap
- `antatlas-api/docs/features/multi-user.md` — what's shipped (RBAC + Champion), what's not (SSO/SCIM)
- `antatlas-navigator/docs/keyword-research.md` — content/SEO plan (Phase 1 #5 distribution artifact)
- `antatlas-navigator/docs/seo-geo-playbook.md` — Day 1 actions in Phase 0 Week 3
