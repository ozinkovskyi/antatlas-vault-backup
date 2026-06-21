---
name: antatlas-launch-strategy-2026-06-21
description: 9 launch types ranked for AntAtlas stage (pre-GA, solo founder, design partner, 0 paid). Active NOW (Jun 21): Silent + Stranger + Social. Later (Q4 2026+, gated on 3 paid + WebSummit milestone): Press + New product/feature launch. Partial: Friends&family (smoke-test only) + Online community (Show HN OSS-audit only). Never: Request access (artificial scarcity) + Pre-order (wrong category). Primary motion = Stranger launch through First Contact sprint Jun 22-Jul 12 (200 messages).
metadata:
  type: project
---

# AntAtlas Launch Strategy — 2026-06-21

Launch type ladder evaluated against AntAtlas stage: pre-GA, solo founder, design partner phase, 0 paid customers, First Contact sprint starting Jun 22, WebSummit Nov 9-12.

**TL;DR — NOW: Silent + Stranger + Social. LATER (Q4 2026+): Press + New product. NEVER: Request access + Pre-order.**

---

## Distribution by AntAtlas stage

| # | Launch type | Verdict | When | Why |
|---|---|---|---|---|
| 1 | **Silent launch** | ✅ **YES — default mode** | Now (через весь Pre-flight) | Product shipped (MCP ATL-072), landing live, pilot offer live. Это текущее состояние. |
| 2 | Friends & family | ⚠️ **PARTIAL** | Now для smoke-test only | Portugal network не overlaps с ICP (per [[antatlas-idea-quality-score-2026-06-20]] 3/10 network). Useful для catching UX bugs до cold outbound, useless для validation. |
| 3 | Request access | ❌ **NEVER на этой stage** | Skip | Artificial scarcity убивает funnel когда нет demand. Counter-productive: ты ХОЧЕШЬ pilots, не gate их. `PilotOffer.tsx` уже = "access" CTA. |
| 4 | Pre-order | ❌ **NEVER** | Wrong category | B2B SaaS не имеет SKU для pre-order. Consumer/hardware tactic. |
| 5 | **Stranger launch** | ✅ **YES — PRIMARY MOTION** | Jun 22 → Jul 12 | [[first-contact-2026-06-22_2026-07-12]] = literal stranger launch. 150 cold email + 40 LinkedIn DM + 10 warm = 200 messages. |
| 6 | Online community | ⚠️ **PARTIAL** | Jun 29 (Show HN OSS-audit only) | OSS-audit Show HN "We ran AntAtlas on Backstage" = finding-led, fits. Generic Reddit / Discord / dev.to blast = low signal, distraction. |
| 7 | **Social media / blogger** | ✅ **YES — secondary motion** | Jun 22 → Jul 13 | LinkedIn UNBLOCKED после May resignation (per [[feedback-founder-employment-constraint]] RESOLVED). 5-post series с discovery findings. Blogger outreach — не сейчас, нет story. |
| 8 | Press launch | ❌ **NO NOW** / ✅ later | Post-WebSummit Q4 2026 (если ≥3 paid + milestone) | [[feedback_premature_visibility]] explicit: no press до ≥3 paid. Premature TC = forced pitch mode без proof. |
| 9 | New feature/product launch | ❌ **NO NOW** / ✅ later | Post-paid Q4 2026 | "Show HN: AntAtlas" vision-launch нарушает same rule. Жди до 3 paid + 1 case study. |

---

## Sequencing — какой launch когда

```
JUN 21  → Silent (default) + smoke-test 2-3 ex-colleagues
JUN 22  → STRANGER (cold outbound) + Social (LinkedIn post #1)
JUN 25  → Social post #2
JUN 29  → Online community (Show HN OSS-audit, finding-led)
JUL 02  → Social post #3
JUL 06  → Social post #4
JUL 09  → Social post #5
JUL 12  → Stranger sprint closes — 5 signed pilots target
SEP 06  → Pilot data + 3 yes-renew confirmed
SEP 27  → 3-5 paid + $1.5K MRR (Convert exit)
OCT 15  → First case study published
NOV 09-12 → WebSummit (Press + New product launch IF milestone hit)
Q1 2027 → Press launch (after Series A close)
Q2 2027 → "New product launch: AntAtlas MCP Connector OSS"
```

---

## Why this distribution (decision logic)

### Why Silent + Stranger + Social compound

- **Silent** = product baseline. Без него остальные launches не имеют куда направлять traffic.
- **Stranger** = direct buyer contact. Это единственный launch type который generates pipeline measurably at solo-founder pre-paid stage.
- **Social** (personal LinkedIn) = warming multiplier. LinkedIn post Jun 22 morning = когда cold email landит того же дня, prospect Googling твоё имя видит fresh content + active founder, не empty profile.

Each один-of-these alone ≈ 1× leverage. Все three together ≈ 3-4× (compound), не 3× (additive).

### Why Press / New product launch postponed

- Per [[feedback_premature_visibility]]: no public release / ProductHunt / press until ≥3 paid customers.
- Press без story = forced pitch mode (журналисты wanting concrete numbers ты ещё не имеешь).
- Single-shot opportunities — "Show HN: AntAtlas" можно сделать once; spending shot на pre-paid stage = wasted.
- Press при WebSummit Nov 9-12 имеет sense только если ≥3 paid + WebSummit booth/talk milestone — тогда есть "AntAtlas just closed N customers" story для journalist.

### Why Request access killed (даже если popular tactic)

- Artificial scarcity работает при demand > supply (Linear early days, Superhuman).
- AntAtlas: 0 demand, 5 slots = тип unfilled looks ridiculous.
- "Request access" UX делает funnel longer для buyer: signup → wait → email → eventual access. Direct pilot CTA = signup → schedule call.
- Save этот tactic для post-paid когда есть actual waitlist (Q1 2027+).

### Why Pre-order N/A

- B2B SaaS billing model = subscription, не one-time SKU.
- Pre-order требует deliverable product features pinpointed для customer — несовместимо с design-partner co-creation phase.
- Только relevant для hardware (Rabbit R1) или launched consumer (Notion AI launch).

---

## Quick reference card (печатай и держи у монитора)

```
NOW (Jun 21 → Jul 12):
  [✅] Silent — default
  [✅] Stranger — PRIMARY (cold outbound)
  [✅] Social — LinkedIn posts series
  [⚠️] Friends&family — smoke test only
  [⚠️] Community — Show HN OSS-audit Jun 29 ONLY

NEVER (на любой stage):
  [❌] Request access (artificial scarcity counter-productive)
  [❌] Pre-order (wrong category для B2B SaaS)

LATER (Q4 2026+, gated on 3 paid + WebSummit milestone):
  [⏰] Press
  [⏰] New product/feature launch
```

---

## Re-evaluation triggers

Re-score launch mix при:

- **First Contact exit Jul 12** — если 5 signed → Stranger остаётся primary, добавляется case-study writing. Если <3 signed → escalate Online community (более Show HN-style posts) + потенциально pivot к Friends-of-friends warm intros.
- **Convert exit Sep 27** — при ≥3 paid → unlock Press preparation (журналист outreach Q4) + plan WebSummit New product launch. При <3 paid → defer ALL public launches.
- **WebSummit Nov 12** — milestone evaluation: если booth/talk landed → Press launch goes Q1 2027. Если нет → defer Press к Series A timing.
- **Major competitor launch** — per [[project_competitive_landscape_2026_06]] — если Helicone/Cursor ship competing context-layer feature → может accelerate New product launch (defensive positioning).
- **Macro shift** — если AI bills regulation hits или Anthropic releases native catalog feature → entire strategy re-evaluation.

---

## Cross-references

- [[project_roadmap_v2_websummit_sf_2026_06]] — strategic context (Primary/Backup/Third paths) the launch sequencing serves
- [[first-contact-2026-06-22_2026-07-12]] — Stranger launch sprint operationalized (200 messages mix)
- [[feedback_premature_visibility]] — rule что gates Press + New product launch
- [[feedback-founder-employment-constraint]] — RESOLVED 2026-05; unlocked Social media (personal LinkedIn) for AntAtlas content
- [[project_social_platform_strategy_2026_06]] — channel-by-channel Social tactical detail
- [[antatlas-idea-quality-score-2026-06-20]] — 3/10 network constraint that limits Friends & family launch effectiveness
- [[project_competitive_landscape_2026_06]] — risks that could force re-evaluation
- [[ATL-010-story-icp-prospect-list]] — Stranger launch target list (50 ICP, retargeted к Heads of AI Eng)
- [[ATL-073-story-wedge-reframing-ai-bill]] — messaging that powers Stranger + Social launches
