# Discovery Outreach Sequence + Operating Plan

Apollo sequence (email × 3 + LinkedIn × 2) and the weekly research/add loop for First Contact discovery. Sibling to [[ATL-010-story-icp-prospect-list]]. Wedge per [[ATL-073-story-wedge-reframing-ai-bill]]; playbook [[discovery_dm_template_2026_06]].

Built 2026-06-24. Region: **NA-only (US+Canada)** until ≥2% reply-rate, then expand UK/NL/DE.

---

## The Sequence

| Step | Day | Delay | Type | Content |
|---|---|---|---|---|
| 1 Email | 0 | start | Auto | First touch (below) |
| 2 View profile | 1 | +1d | Manual | — (action only) |
| 3 Connection | 2 | +1d | Manual | **EMPTY connect** (no note — higher accept; profile + Step 5 carry context) |
| 4 Email bump | 3 | +1d | Auto | Bump, ✅ send as reply |
| 5 LinkedIn msg | 5 | +3d (accept) | Manual | After accept (below) |
| 6 Email final | 8 | +3d | Auto | Close-loop, ✅ send as reply |

**Timing rule:** 1-day gaps for warm-up touches (look human, not bot); 3-day gaps where waiting on his action (accept). Don't compress further — same-day email+connect reads as automation.

---

## Copy

### Step 1 — Email (Day 0)
**Subject:** `how {{company}} handles this`

```
Hi {{first_name}},

The "this" from the subject: code ships at {{company}} every day, but the knowledge around it falls behind. I'm talking to engineering leaders this quarter about how teams actually handle that gap.

I'm not pitching anything — just learning. It seems stale documentation is only the visible symptom, and I want to understand the real pain underneath.

Would you be open to 15–20 minutes in the next week or two, sharing how this shows up for your team?

Many thanks,
Vlad Ozinkovskyi
Founder, AntAtlas
https://www.linkedin.com/in/v-ozinkovskyi/
```
*(Opt-out appended automatically via Sequence Settings, NOT in body: "If this isn't relevant, just [let me know].")*

### Step 3 — LinkedIn connection (Day 2)
**EMPTY** — no note. Accept decided by profile. Ensure LinkedIn headline carries context (Founder, AntAtlas + research angle).

### Step 4 — Email bump (Day 3, send as reply)
```
Hi {{first_name}} — circling back. The short version: I'm talking to eng leaders about how system knowledge drifts from code as teams scale — not selling, just learning. Even 15 min would be genuinely useful. Open to it in the next week or two?
```
*(Self-contained — works even if Email 1 unopened.)*

### Step 5 — LinkedIn message (Day 5, after accept)
```
Hi {{first_name}} — thanks for connecting, I appreciate it. I'm Vlad, founder of AntAtlas. I'll keep this short out of respect for your time. This quarter I'm genuinely listening to eng leaders about one pattern I keep seeing: code ships every day, but the knowledge around it quietly falls behind. I'm not selling anything — just trying to learn from people actually living it. If you could spare 15 minutes in the next week or two, I'd be truly grateful to hear how this shows up for your team.
```
*(Self-contained + introduces self + empathetic — it's the first real touch if email unopened.)*

### Step 6 — Email final (Day 8, send as reply)
```
Hi {{first_name}} — this is my last note, I don't want to crowd your inbox. I completely understand how full your days are, and no reply is a reply — I won't take it personally. If the timing is ever better for a short 15 min, my door stays open, genuinely. Either way, thank you for the work you put out there — it doesn't go unnoticed.
```

---

## Sequence Settings (set before launch)

- Reply detection / **Pause on reply: ON** — auto-stops email steps when they reply.
- **Opt-out: ON** + message `If this isn't relevant, just <%let me know%>.`
- Tracking (open/click): ON
- Daily limit: 20–30 (mailbox-level — covers all sequences, no separate sequence limit needed)
- Schedule: NA business hours
- Mailbox: outbound domain (NOT personal Gmail). **Single mailbox** — no rotation until 100+/day + 2nd warmed domain.
- 3 emails = Automatic · 2 LinkedIn = Manual (Apollo can't auto-send LinkedIn).

**Reply-detection gap:** Apollo does NOT see LinkedIn replies. If someone replies on LinkedIn → manually Finish/Remove them from sequence, else emails keep sending.

---

## Operating Plan

### A. Research (weekly, ~2h block — Monday)
1. **Saved Apollo search** (configure once). Title priority — sharpest pain first:
   - **Tier 1 (target first — owns the pain):** Platform Engineer · Developer Experience (DevEx) Engineer · Developer Productivity Engineer · AI Enablement / AI Tooling lead
   - **Tier 2 (rich pain signal):** Staff Engineer (Platform/DevEx) · Senior Engineer (cross-cutting)
   - **Tier 3 (pain + budget — hold for pilot):** Head of AI Engineering · Director Platform Eng · VP Engineering
   - Employees 201–1000. Location US+Canada. Technologies Confluence+GitHub.
   - **Why this order:** DevEx/Platform owns docs + onboarding + AI-tooling rollout → feels doc-drift AND AI-on-stale-context daily and is *accountable* for it (not just tolerating). Leads feel it abstractly via metrics — bring them in at pilot for authority/budget, not raw discovery.
2. **Screen for trigger** (ATL-010 rule — no trigger = no add): LinkedIn posts (Cursor bill / Copilot ROI / AI spend, last 60d) · GitHub orgs with `.cursor/` `.claude/` configs · YC W25/S25/W26 · Cursor/Anthropic case studies.
3. **Save to List** only those with trigger + AI-spend signal. Target ~100–125/week.

### B. Add to sequence (daily, ~20 min)
1. My Lists → filter **«Is in sequence = No»**.
2. Select batch per warm-up ramp.
3. **Add to Sequence**.

**Warm-up ramp (protect domain):** Week 1 = 10–15/day · Week 2 = 20 · Week 3+ = 25–30.

### C. Weekly rhythm
| Day | Action | Time |
|---|---|---|
| Mon | Research block → Save to List (~100–125) | 2h |
| Tue–Fri | Filter «not in sequence» → add batch | 20 min/day |
| Fri | Metrics: reply-rate, finished, replenish list | 30 min |

### D. Tracking who's added
- List column: enable **Sequence / Sequence Status**.
- Filter «Is in sequence = Yes/No» to see added vs pending.

---

## Metrics & gates
- **Metric that matters: calls booked**, NOT open-rate. Goal ~200 contacts / 15 working days → ~5 signed.
- **Kill switch:** reply-rate <2% by Jul 1 → stop, rewrite template, don't keep blasting.
- **Expand gate:** ≥2% reply on NA by Jul 1 → add UK/NL/DE. Cold = NA only; warm = anywhere.

## Pre-launch blockers (NOT yet closed)
1. **Domain warm-up** — new domain + cold volume = spam folder. Warm 2–3 weeks first.
2. **Calendar link** ready (Calendly/Cal.com) — what happens when they say yes.
3. **SPF/DKIM/DMARC** configured on sending domain.
4. **Reply-playbook** — fast slot-send when someone replies, don't lose momentum.
