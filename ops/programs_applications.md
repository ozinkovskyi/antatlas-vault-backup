---
name: programs-applications-tracker
description: Single tracker for ALL external program applications — accelerators, VC funds, grants, events, in-kind credit programs. One row per program with status, dates, outcomes, next action. Updated every time a program is applied to, hears back, or is decided NOT to pursue. Reviewed weekly per [[RECURRING]].
metadata:
  type: project
---

# Programs & Applications Tracker — AntAtlas

Single source of truth for every external program AntAtlas applies to. Update on every state change (applied · response received · decision made · deadline shifted).

## Status legend

| Status | Meaning |
|---|---|
| 🟢 `accepted` | Approved / accepted into program |
| 🔵 `interview` | Past initial screen, in diligence/interview phase |
| 🟡 `applied` | Application submitted, awaiting first response |
| ⚪ `todo` | Planning to apply, deadline known |
| 🔴 `rejected` | Rejected at any stage |
| ⚫ `withdrawn` | Pulled own application |
| ⏰ `expired` | Missed deadline, can re-apply next cycle |
| 💎 `claimed` | For in-kind credits — received and active |

---

## Active applications (awaiting decision)

_(empty until first application sent)_

| Program | Type | Applied | Stage | Expected decision | Next action |
|---|---|---|---|---|---|

---

## TODO — applications planned

| Program | Type | Deadline | Apply by | Owner | Notes |
|---|---|---|---|---|---|
| **Anthology Fund** (Anthropic + Menlo Ventures joint fund, est. late 2024) | VC SAFE — $100K-$500K + $25K Anthropic credits | Rolling | **2026-07-15** | Founder | Find warm intro Jul 1-10 via Anthropic Startup Program / All Hands portfolio fnd / Menlo partner LinkedIn. Lead pitch with MCP angle, not freshness. `menlovc.com/anthology-fund-application/` |
| **Anthropic Startup Program** | In-kind — $300-1,300 Claude credits ONE-SHOT | Rolling | **2026-06-22** (this week) | Founder | ONE-SHOT — applying for Solo tier per [[legal_entity_decision_2026_06]]. Decision documented. |
| **Stripe Atlas perks bundle** | In-kind — ~$50K vendor credits (AWS / Datadog / Linear / etc.) | Expire 2027-06-05 (12 mo from incorp) | **2026-06-22** | Founder | Claim from Atlas dashboard. Audit unclaimed perks. |
| **NVIDIA Inception** | In-kind — free tier credits + GPU access | Rolling | **2026-06-22** | Founder | Apply only — no equity, no lock-in. Useful if AntAtlas adds parser-side ML training. |
| **Microsoft for Startups Founders Hub** | In-kind — $150K Azure credits | Rolling | **2026-06-22** | Founder | Free credits only. SKIP Pegasus (invite-only, requires PMF). |
| **YC F26 batch** | Accelerator — $500K standard SAFE ($125K @ 7% + $375K MFN) | ~2026-08-10 (typically) | **2026-08-03** | Founder | Re-apply after S26 reject. **Forces SF relocation Oct-Dec 2026 if accepted** → conflicts with WebSummit Nov 9-12. File E-2 within 7 days of acceptance per [[project_sf_relocation_track_2026_06]]. |
| **YC W27 batch** | Accelerator — $500K standard SAFE | ~2026-10-30 (typically) | **2026-10-23** | Founder | Parallel hedge. File ДО WebSummit. W27 batch Jan-Mar 2027 = clean post-WebSummit SF slot. |
| **Slush Helsinki Alpha 2026** | Event — startup booth + investor platform | 2026-08-14 | **2026-08-12** | Founder | Booth ~EUR 1,500-3,000. Better investor/startup ratio than WebSummit. Run as parallel raise venue Nov 18-19. |
| **WebSummit Lisbon Alpha 2026** | Event — startup booth + Mosaic investor platform | ~2026-08-15 | **2026-08-13** | Founder | $950-1,650 USD tier. Primary raise venue Nov 9-12. Apply via `websummit.com/startups`. |
| **500 Global** (formerly 500 Startups) | Accelerator — $150K for 6% | Batch-based, check next cohort | TBD when batch announced | Founder | Lower bar than YC, batch-based. Apply if next deadline fits between FC and Convert phases. |
| **Web Summit Qatar 2027 Alpha** | Event — Gulf investor density | ~Dec 2026 (6 wk pre-event) | **2026-12-15** | Founder | Backup raise venue Jan 31-Feb 3 2027. Apply only if WebSummit Lisbon → at least 1 send-deck conversation, else skip. |

---

## TODO — grants added 2026-06-22 (from [[antatlas-grants-landscape-2026-06-22]] research)

| Program | Type | Deadline | Apply by | Owner | Notes |
|---|---|---|---|---|---|
| **Mercatus Emergent Ventures** (Tyler Cowen, AI vertical w/ Schmidt) | Grant — $1K-$50K, no equity, global | Rolling | **2026-06-25** | Founder | Top-rec from grants research. Solo PT OK, individual or entity. AI/dev tools in scope. Application: mercatus.tfaforms.net/5099527. ~4-8h prep. Decision private = no signal leak. |
| **Cosmos Institute Grants** | Grant — $1K-$10K, no equity | Rolling (~3wk decision) | **2026-06-25** | Founder | Fast decision cycle. "AI tools for human autonomy/truth-seeking" thesis maps to AntAtlas "schema-structured architecture context preserving engineer judgment". URL: cosmosgrants.org. ~3-5h prep. |
| **Cloudflare Workers Launchpad** | Accelerator — $250K CF credits + 40+ VC intros, **0% equity from CF** | Rolling/quarterly | **2026-06-26** | Founder | AntAtlas-navigator already on CF Workers — technical fit perfect. VC partners decide separately (не forced cap). URL: cloudflare.com/startups/workers-launchpad. ~4-6h prep. |
| **AWS Generative AI Accelerator** | Accelerator — up to **$1M AWS credits**, 0% equity | ~July annual cutoff (**VERIFY exact 2026 date**) | **2026-06-25 status check + apply** | Founder | Massive credits, AI vertical fit, global accepted. 8-week hybrid format. <2% accept rate but bar matches MCP infra story. URL: aws.amazon.com/startups/generative-ai/accelerator. ~15-25h prep если accepted to apply. |
| **Anthropic Economic Futures Research Awards** | Grant — $10K-$50K, no equity | ~Jun 2026 (**VERIFY exact deadline + for-profit eligibility**) | **2026-06-23 status check** | Founder | Research-flavored — reframe AntAtlas data as "research output" on AI economic impact. URL: anthropic.com/economic-futures/program. ~8-12h prep если eligible. |
| **NLnet NGI Taler + Fediversity** | Grant — €5K-€50K each, no equity | **2026-08-01** (hard deadline) | **2026-07-25** | Founder | OSS REQUIRED но ТОЛЬКО funded deliverable (carve out MCP-connector schema, не core engine). PT-resident eligible. URL: nlnet.nl/commonsfund + nlnet.nl/fediversity. ~8-12h prep. |
| **Santander X Global Challenge "Quantum AI Leap 2026"** | Prize — €30K national / **€120K global pool**, no equity | **2026-09-11** | **2026-09-05** | Founder | Global track accepts Delaware C-corp. AI vertical fit. URL: santander.com/.../santander-x-global-challenge. ~1-2 days prep. |

---

## TODO — Tier B conditional (apply only if specific criteria match)

| Program | Type | Trigger condition | Deadline | Owner | Notes |
|---|---|---|---|---|---|
| **Google for Startups AI-First Europe** | Accelerator — $350K GCP credits, 0% equity | EU cycle dates verified + 5h slack window | Annual EU cycle (verify) | Founder | EU hub = no relocation conflict. Verify exact 2026 cycle dates on startup.google.com/programs/accelerator/ai-first |
| **Sovereign Tech Fund (DE)** | Grant — €50K+ no upper cap, no equity | If AntAtlas extracts credible OSS infrastructure component (e.g. MCP server reference impl) | Rolling | Founder | 20-30h prep. Only proceed если OSS connector strategy formally adopted post-Sep 6 |
| **Portugal Ventures (foreign-entity exception)** | Co-invest — €100K-€2M | After 20-min IR call confirms "PT footprint" path для Delaware-only entity | Rolling | Founder | URL: portugalventures.pt. Worth the IR call BEFORE writing full application |
| **EIT Digital Venture Incubation** | Up to €60K + mentorship, no equity | Next batch TBD post-Jun 9 close | TBD | Founder | Team-residency-based; founder PT counts. Monitor eit.europa.eu для next call |
| **Horizon Europe FSTP cascade calls** | Grant — €30K-€150K per call, varies | Per-call basis — some accept non-EU SMEs | Multiple rolling | Founder | **Weekly scan ritual via cascadefunding.eu/open-calls**. Add to RECURRING. ~4h per call to evaluate |
| **NVIDIA Inception Premier** (upgrade from base) | In-kind — $100K DGX credits + 30% hw discount | Post-First Contact traction | Rolling | Founder | Base Inception already claimed Jun 18. Premier earned via traction milestones |
| **MS Founders Hub Pegasus tier** | In-kind — $350K Azure/GitHub/OpenAI credits | PMF / revenue signal | Invite-only | Founder | Earned into via base Founders Hub. Track post-Sep 6 |

---

## Status uncertain — verify before action (2026-06-22)

| Program | Action needed | URL |
|---|---|---|
| Mozilla Builders Accelerator | Confirm 2026 cohort open? Perfect MCP/Agentic AI theme fit if rerun | builders.mozilla.org/programs/ |
| GitHub Accelerator | Sign up для cohort updates | accelerator.github.com |
| AWS Generative AI Accelerator | Verify exact 2026 cutoff date | aws.amazon.com/startups/generative-ai/accelerator |
| Anthropic Economic Futures Awards | Verify Jun 2026 deadline + for-profit eligibility | anthropic.com/economic-futures/program |
| Google for Startups AI-First Europe | Verify current EU cycle dates | startup.google.com/programs/accelerator/ai-first |
| Portugal Ventures foreign-entity footprint | 20-min IR call — what counts as PT footprint для Delaware-only? | portugalventures.pt |
| IFICI residency-break loophole | 1 PT-tax-advisor call — есть ли calendar-year break that recovers eligibility? | (advisor) |

---

## Closed — past results

| Program | Type | Applied | Decided | Outcome | Learnings |
|---|---|---|---|---|---|
| **YC S26** | Accelerator — $500K standard SAFE | 2026-05 (~May 4 deadline) | 2026-06 | 🔴 **rejected** | Solo founder + pre-revenue likely the gating filter. Re-apply F26 (Aug) + W27 (Oct) per [[project_roadmap_to_paid_2026_06]]. Use S26 application narrative as baseline — iterate pitch with MCP wedge sharper and traction signal (when present). Request feedback from YC if not provided. |

---

## Skipped — explicitly NOT pursuing (and why)

| Program | Why skipped | When to revisit |
|---|---|---|
| **Techstars** | 6% equity for $20K cash + $100K convertible. Solo + pre-revenue filters out. NYC/Boulder/Berlin location requirement. | Only if SF-anchored + 1 paid customer + warm partner intro |
| **Entrepreneur First (EF)** | Cofounder-matching thesis — will push to abandon AntAtlas-as-is. Wrong stage. | Never (per [[project_roadmap_to_paid_2026_06]] Hard NO) |
| **Antler** | Cofounder-matching, $100-300K for ~10% + 6mo program. Wrong stage (AntAtlas is post-formation). | Never |
| **Reg CF (Republic / Wefunder)** | Wrong instrument for B2B + LinkedIn DARK era + B2B SaaS underperforms vs DTC. | Essentially never for this profile |
| **EU EIC Pre-Accelerator** | Requires PT subsidiary (undoes Delaware C-corp decision). 6-mo time-to-money post-WebSummit. | Only if free PT-side advisor pre-files |
| **Microsoft Pegasus** | Invite-only B2B upgrade — requires PMF + B2B traction. | Only if Microsoft-stack design partner emerges |
| **Capchase / Pipe / Lighter Capital (RBF)** | Blocked by ARR floor ($100-200K). Wrong instrument until Q1 2027 minimum. | Post $15K MRR |
| **Pioneer.app** | **CLOSED 2024** — "We stopped making new investments in 2024" per their site. Verified 2026-06-22. | Never (program ended) |
| **Neo Accelerator** | **RETRACTED prior rec 2026-06-22** — requires SF 3-month residency + Oregon 2-wk bootcamp = conflicts с PT-based founder constraint per [[project_sf_relocation_track_2026_06]] | Post-SF-move Q3 2027 only |
| **South Park Commons Founder Fellowship** | SF in-person preferred (not remote-friendly as initially implied) — conflicts с PT-based until SF move | Post-SF-move Q3 2027 or if remote track opens |
| **US Federal SBIRs** (NSF / DARPA / NIH / NASA / DOE / DoC) | **HARD KILL** — require ≥51% US citizen/PR ownership. Solo PT founder ineligible across entire federal track. Verified 2026-06-22. | Only if US co-founder added or founder gets US PR/citizenship |
| **NSF I-Corps** | Prereq blocker (requires prior NSF award OR Regional I-Corps Hub letter — heavy lift, duplicative of WebSummit/First Contact discovery work) | If a sponsoring NSF-funded research collaborator joins |
| **Schmidt Sciences Trustworthy AI / Open Phil AI Safety / EA LTFF / MacArthur AI Opportunity / Ford Public Interest Tech / Knight Foundation / Tides / Survival and Flourishing Fund / AI Safety Fund (FMF) / Wikimedia Research / Internet Society Foundation Research** | **All nonprofit-only or academic-researcher-only** — for-profit Delaware C-corp ineligible. Verified 2026-06-22. | Only if AntAtlas spins up nonprofit research arm (highly unlikely strategic move) |
| **EU EIC Accelerator / Eurostars / Prototype Fund DE / EIT Health regional hubs / NGI Zero Commons & Core** | **Require EU/PT entity formation** — incompatible с Delaware-only roadmap. Verified 2026-06-22. | Only if AntAtlas opens PT/EU subsidiary (rejected per roadmap) |
| **Portugal 2030 / COMPETE 2030 / ANI SIID / Startup Voucher (IAPMEI) / Startup Status (Law 21/2023) / Portugal Startup Visa / Tech Visa (D3) / Madeira IBC / BPF direct / AICEP grants / Startup Lisboa-Beta-i-UPTEC accelerator programs** | **Require PT Lda entity** — incompatible с Delaware-only roadmap. Co-working/membership tracks open но grant tracks blocked. | Only if AntAtlas opens PT subsidiary (rejected) |
| **IFICI (NHR 2.0)** | **5-year prior non-residency rule** = founder disqualified (PT-resident since pre-2025). Re-confirmed 2026-06-22. Memory previously flagged this — re-verified accurate. | Only if calendar-year residency-break loophole confirmed by PT tax advisor |
| **Mozilla MOSS** | Indefinite hiatus since 2020. Verified 2026-06-22. | If Mozilla reactivates program |
| **OpenAI Converge / Converge 2 / Grove** | All closed (Grove Jan 2026 cohort closed, next not announced). Verified 2026-06-22. | If new OpenAI accelerator launches |
| **Mozilla Pioneers** | US-residency required для 2026 cohort. Closed. | Next cohort if remote/international track opens |
| **Founder Institute** | Paid program + Equity Collective; brand devalued in dev-tools/AI infra circles. Verified 2026-06-22. | Never for dev-tools positioning |
| **Apache Software Foundation Incubator / CNCF Sandbox / Eclipse Foundation / LFX Mentorship** | OSS-of-core required = conflicts с [[antatlas-roadmap-v2-websummit-sf-2026-06-18]] Hard NO list ("OSS / Show HN freemium of freshness engine OR MCP") | Only if Hard NO list relaxes post-Series A (Q4 2027 earliest per pricing trajectory) |
| **Hugging Face Fellowship / Anthropic Fellows / NIH Director's Pioneer Award** | Individual researcher fellowships, not startup capital. Would require founder to pause AntAtlas full-time. | Never (off-mission) |
| **Lightspeed AI Launch Pad (NYC EDC)** | Requires $5M+ revenue OR $5M+ raised — not pre-seed eligible | Post-Series A |
| **UpWest** | Built для Israeli founders bridging to US — wrong cohort для PT-based AntAtlas | Never |
| **OpenAI Startup Fund** | Equity VC ($1-3M seed checks), not a grant. Wrong track для current grant focus | Q4 2026+ as equity option if WebSummit yields warm intro |

---

## Credits — claimed / pending (in-kind, no equity)

| Provider | Value | Status | Claimed date | Expires |
|---|---|---|---|---|
| Anthropic Startup Program (ONE-SHOT) | $300-1,300 | ⚪ todo | — | Apply 2026-06-22 |
| Stripe Atlas perks bundle | ~$50K vendor credits | ⚪ todo | — | 2027-06-05 (12 mo from incorp) |
| NVIDIA Inception | Free tier + GPU | ⚪ todo | — | Apply 2026-06-22 |
| Microsoft for Startups Founders Hub | $150K Azure | ⚪ todo | — | Apply 2026-06-22 |

---

## Recurring review

- **Weekly** (Friday) — scan TODO column for upcoming deadlines within next 14 days. Promote to Active if applied this week.
- **Monthly** (1st of month) — review Closed table for re-apply windows. Audit Skipped table for trigger conditions that may have flipped.
- **Per [[RECURRING]] ritual cadence.**

## Cross-references

- [[antatlas-grants-landscape-2026-06-22]] — **deep research synthesis (2026-06-22) — source of Tier A grant entries above + Skipped category reasoning**
- [[antatlas-roadmap-v2-websummit-sf-2026-06-18]] — strategic context (active roadmap v2)
- [[project_roadmap_to_paid_2026_06]] — v1 historical reference
- [[project_sf_relocation_track_2026_06]] — YC acceptance = forcing function for SF + E-2 filing
- [[legal_entity_decision_2026_06]] — Anthropic Startup Program ONE-SHOT decision rationale + Delaware-only decision driving most EU/PT exclusions
- [[legal_execution_plan_2026_06]] — Phase F (credit programs batch) execution timing
- [[feedback_premature_visibility]] — gates Press launch + grant-related publicity
- [[antatlas-idea-quality-score-2026-06-20]] — 5/10 today affects which programs are realistic vs aspirational
