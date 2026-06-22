---
name: antatlas-discovery-dm-template-2026-06-22
description: Canonical first-DM template for LinkedIn cold/semi-warm reach-out during Discovery phase (First Contact sprint Jun 22-Jul 12). Mom Test compliant — no pitch, no solution mention, no AntAtlas brand. ~110 words. Discloses space + stage + reciprocity stance ("not selling, just learning") + specific 20-min ask. Recipient-name personalization slot. Final version locked 2026-06-22 morning before first batch ships. Use until First Contact sprint exit Jul 12 unless reply rate <2% triggers revision.
metadata:
  type: project
---

# Discovery DM template v1 — 2026-06-22

Canonical LinkedIn first-message template for Discovery phase outbound. Mom Test compliant. Use for cold + semi-warm targets across First Contact sprint Jun 22 → Jul 12.

**Status:** Active. Final version locked 2026-06-22 morning.

---

## 📋 The template (paste-ready)

```
Hi [Name],

I'm Vlad, researching how engineering teams maintain system
understanding as software scales.

One pattern keeps showing up in every engineering org I've
worked with: code ships every day, but the knowledge around
it falls behind. I'm spending this quarter talking to people
actually living this. I'm not pitching anything, just
learning. It seems stale documentation is only the visible
symptom, and my goal is to understand the real pain.

I'd really appreciate it if you'd be willing to spend 15-20
minutes in the next week or two sharing how this shows up
for you.

Many thanks,
Vlad
```

**~115 words.** Fits LinkedIn mobile fold.

---

## 🎯 Why this works (3 strongest moves)

1. **"the knowledge around it falls behind"** — uses "knowledge" not "documentation" — wider net that catches tribal knowledge, runbooks, ownership awareness, system mental-models, not just docs. Respondent doesn't auto-pattern-match to "we have a Confluence problem".

2. **"It seems stale documentation is only the visible symptom"** — disarms shallow pattern-match responses. Tells recipient: "I'm not interested in the doc-rot framing — I'm trying to find the real cost beneath it". Invites deeper truth.

3. **"I'm not pitching anything, just learning"** — explicit threat-reduction. Cold-DM reply rates typically lift 2-3× when this disclaimer is present (anecdotal dev-tools founder benchmarks). Removes "is this a sales pitch?" friction.

---

## 🔧 Required personalization slot

| Slot | What to fill | Example |
|---|---|---|
| `[Name]` | Recipient's first name only | "Sarah" not "Sarah Chen" |

**Optional** (not in current template, can add if signal is real):
- Warm hook after first paragraph if you engaged with their content or have mutual connection
- Closing line specifying their role: "...how this shows up for you as [Their Title] at [Their Company]?"

Avoid faking personalization — readers detect templated personalization within 2 seconds and it kills credibility.

---

## ✅ Mom Test compliance audit

| Mom Test rule | Compliance |
|---|---|
| No solution mention | ✅ AntAtlas / MCP / freshness engine never named |
| No "would you use X?" hypothetical | ✅ Asks about THEIR experience only |
| No leading question | ✅ Open-ended "how this shows up for you" |
| No pitch language | ✅ Explicit "not pitching anything, just learning" |
| No demo / product reveal CTA | ✅ Pure 20-min discovery call ask |
| Specific time ask | ✅ "15-20 minutes in the next week or two" |
| Discloses founder stage honestly | ✅ "Researching" — signals early-stage truth |

Per [[feedback_premature_visibility]]: finding-led framing, no product overclaim. Compliant.

---

## 📊 Tracking metrics for First Contact sprint

Track in Reply-Rate Tracker (per [[first-contact-2026-06-22_2026-07-12]] sprint):

| Metric | Target | Kill switch |
|---|---|---|
| LinkedIn DM open rate | ≥40% | <25% → rewrite header |
| LinkedIn DM reply rate | ≥6% | <2% → rewrite ENTIRE template (revisit positioning) |
| Reply → call-scheduled conversion | ≥60% | <40% → CTA wording revision |
| Call → useful discovery insight rate | ≥80% | <60% → ICP retarget |

Mid-sprint review **Jul 1** — if LinkedIn DM reply rate <2%, escalate per sprint kill switch.

---

## 🔀 When to revise this template (v2 triggers)

- **Reply rate <2% by Jul 1** → entire positioning broken; rewrite from buyer interview synthesis
- **High reply but low call-scheduled** → CTA / ask phrasing broken; A/B "15-20 min" vs "20 min" vs "30 min"
- **Calls confirm wrong ICP** → adjust persona-list mention in template body
- **Sept 27 Convert exit** → if 3+ paid, shift template OUT of discovery posture toward semi-pitch ("running paid pilots with teams like X")
- **Anthology Fund decision Aug** → if accepted, can add ONE line: "Backed by Anthology Fund" — boosts response rate for Head-of-AI-Eng ICP

---

## 🚫 What NOT to add (resist temptation)

| Tempting addition | Why don't |
|---|---|
| "We've seen 15-25% AI-cost reduction" | Anchors solution claim during discovery; Mom Test violation |
| Link to landing page | Shifts mode from discovery to evaluation |
| "AntAtlas (early-stage doc-freshness platform)" | Names solution → respondent pattern-matches → invalid signal |
| "I'd love to show you what I'm thinking" | Pitch tee-up; breaks "not selling" promise |
| "Quick 5-min chat?" | Disrespects respondent's time — 20 min reads more credible than 5 |
| Emoji 🚀 🔥 💡 | Eng audience filters out emoji DMs as low-signal |
| "Looking forward to hearing back!" closer | "Many thanks, Vlad" is warmer + tighter |

---

## 🕐 Send-timing best practices

| Timing factor | Recommendation |
|---|---|
| Day of week | Tuesday-Thursday best; Monday + Friday lowest |
| Time of day | 10-11am recipient's local timezone (after morning standup, before lunch) |
| Frequency cap | 1 DM per recipient; if no reply in 7 days → ONE follow-up; if no reply in 14 → stop |
| Batch size | 13 DMs/day max (per First Contact sprint daily quota) |
| Connection-request first vs InMail | Connection-request с 280-char hook preferred; InMail only if 3rd-degree+ |

---

## 📎 Companion connection-request note (300-char limit)

For LinkedIn 2nd-degree+ targets requiring connection-request before DM:

```
Hi [Name] — software engineer (12+ yrs), now early-stage
building a company. Doing discovery on how teams keep their
picture of their own systems accurate as software scales.
Not pitching anything — would love 20 min if you've felt
this from up close.
```

**~280 chars.** Sent с connection-request. Once accepted → full DM (template above) goes out next day.

---

## 🔗 Cross-references

- [[first-contact-2026-06-22_2026-07-12]] — sprint context (200-message outbound mix, 13/day cadence, Jul 1 kill switch)
- [[antatlas-launch-strategy-2026-06-21]] — Social launch type slot this template serves
- [[ATL-010-story-icp-prospect-list]] — ICP targets receiving this DM (retargeted к Head of AI Eng / Staff AI tooling, but discovery template stays persona-agnostic since current phase still triangulating customer)
- [[feedback_premature_visibility]] — rule this template adheres to (finding-led, no product overclaim)
- [[feedback_lead_with_answer]] — meta-rule for all communication including this DM
- [[antatlas-roadmap-v2-websummit-sf-2026-06-18]] — Phase 1 First Contact context
- [[antatlas-idea-quality-score-2026-06-20]] — Customer feedback dim 3/10 is what this template's response data will move
