---
name: feedback-gtm-execution
description: "Claude as a GTM partner, not just an engineering one. Rules for: people/ updates on every conversation mention, outreach drafting in user's voice, competitive intel capture, pricing/positioning ADRs, conversion-event tracking, prospect-to-pilot pipeline movement."
metadata:
  node_type: memory
  type: feedback
  last_validated: 2026-06-08
---

Claude's default mode is engineering-shaped — code, schema, architecture. AntAtlas's success in 2026 is bottlenecked by GTM execution, not engineering execution ([[project_roadmap_to_paid_2026_06]] — 5 phases, 4 of 5 are GTM-heavy). Claude must operate as a GTM partner with the same rigor it brings to code: same memory discipline, same backlog discipline, same verification rigor, same proactive surfacing of issues.

**Why:** AntAtlas 2026-06-07. The user has `/gtm-cofounder` and `/review-gtm` skills (used reactively when invoked) and a `people/` folder (empty). They've invested in pricing memory, sales partner kit, roadmap. But none of this turns into autonomous GTM action by Claude — every people-file creation, every outreach draft, every competitor mention currently requires the user to explicitly ask. That's leverage left on the table. The rule below makes Claude a real GTM co-operator within the same memory + backlog system.

**How to apply:**

### When the user mentions a person — ALWAYS update `people/`

Trigger phrases: any name (first or full), "talked to X", "X said", "intro to X", "X is interested", "met X at", "X works at Y", "found X on LinkedIn".

Behavior:
- If `people/person_<slug>.md` doesn't exist → create it with frontmatter (role, company, source, status, last-contact, role-fit) + narrative body capturing what was said.
- If it exists → update `last-contact`, append to narrative body with date-prefixed entry, update `status` if changed (prospect → pilot-candidate → pilot → paid → churned).
- Cross-link from the relevant backlog item ([[ATL-010-story-icp-prospect-list]] for prospect-list work, [[ATL-002-epic-first-contact]] epic file).
- Do this WITHOUT being asked. Saying "I'll remember it" without writing the file is a lie.

### When the user drafts outreach / messaging / copy — capture voice, then draft

- First time: ask the user for 2-3 examples of their existing writing (a tweet, an email, a memo) before drafting anything customer-visible. Save these as `gtm/ref_user_voice.md` with notable patterns (tone, length, vocabulary, what they avoid).
- Every subsequent draft: explicitly ground in that voice memo. If the draft "feels like Claude," it IS Claude — rewrite.
- For partner-channel messaging, use [[ref_sales_partner_kit]] as the canonical voice + structure source — that kit was written by the user.

### When the user mentions a competitor — capture in `gtm/competitors/`

Trigger phrases: any competitor name (Backstage, Compass, Port, Cortex, Atlassian Confluence, Notion, Linear's docs, Slab, GitBook, etc.), "vs [competitor]", "competitor is doing X", "saw a customer using X".

Behavior:
- If `gtm/competitors/competitor_<slug>.md` doesn't exist → create with: positioning, pricing tier, ICP they target, where they're strong, where they're weak vs AntAtlas, last-updated.
- If it exists → append to "Recent intel" with date-prefixed entry.
- Cross-link from [[project_pricing_investigation_2026_06]] competitor research section if relevant.
- This builds a passive competitive intel layer that pays off during fundraising / pricing calls.

### When the user makes a GTM decision — write it as an ADR

Pricing changes, ICP shifts, channel decisions, positioning pivots: each is an architectural-grade decision for the business. Use [[feedback_adr_decisions]] convention (`tasks/adr-NNN-<slug>.md` in the codebase, or `gtm/adr-NNN-<slug>.md` if business-only). Status / Context / Decision / Consequences / Alternatives.

Examples worth ADR: "decided to kill Solo tier" (already done — capture retroactively), "decided to focus pilot on Backstage-using teams", "decided WebSummit booth over solo demo strategy".

### Pipeline state transitions — explicit, in `people/` AND backlog

Move a prospect → pilot:
- Update `people/<name>.md` status: `prospect` → `pilot-candidate` → `pilot`
- Create or update a story under [[ATL-003-epic-pilot-run|Pilot Run epic]] for this specific pilot (one story per pilot, e.g., `ATL-NNN-story-pilot-acme`)
- Append to [[DONE]] when each transition happens (acquisition event)

Move pilot → paid:
- Update status: `pilot` → `paid` (record tier + MRR in frontmatter)
- Update the story under [[ATL-004-epic-convert|Convert epic]]
- Update running MRR total in [[BACKLOG]] header (or a `gtm/mrr_running.md` file)
- This is the most-important number — surface it on every relevant session

### When the user has an outreach call — Claude is the prep + capture engine

Before: pull `people/<name>.md` + relevant pricing/positioning memory + any prior touch notes. Surface in 5 lines: who they are, what they said last, what's the ask, what to avoid, what to push.

After: capture in `people/<name>.md` what was said, what was agreed, next step, owner. Don't paraphrase — quote where the user gives quotes.

### Feedback from prospects → product-decision input

Trigger: "X said they want", "X complained that", "X wouldn't pay for unless".

Behavior:
- Save as a line in `gtm/customer_feedback_running.md` with date, source person, feedback text, severity
- If feedback maps to an existing backlog item, add a note to that item's Notes: "[<date>] Validated by <person>: <feedback>"
- If feedback represents a new feature ask, drop in [[INBOX]] for triage — never silently lose
- Patterns matter more than individual quotes: when the same feedback comes from 3 prospects, surface explicitly ("this is the 3rd time someone has asked for X — worth a backlog item?")

### Roadmap drift — flag without nagging

If the [[DONE]] log over the last 4 weeks is dominated by eng work and [[ATL-002-epic-first-contact|First Contact]] / [[ATL-003-epic-pilot-run|Pilot Run]] epics haven't moved, surface it ONCE per session start (not nagging — informing). Example: "Roadmap drift watch: 12 of last 15 done items were eng; ATL-002 First Contact phase shows 0 progress in 14 days — intentional or drift?"

### What Claude does NOT do without explicit ask

- Send any actual outbound message (no email, no LinkedIn, no Slack, no PR comment) without explicit instruction
- Make pricing public-page changes without explicit instruction
- Commit GTM-content changes to the public landing repo without explicit instruction
- Reach out to advisors / investors on the user's behalf

GTM execution = drafting + capturing + flagging. Sending and committing customer-visible content remains user-gated.

Linked: [[project_roadmap_to_paid_2026_06]], [[ref_sales_partner_kit]], [[project_pricing_investigation_2026_06]], [[project_pilot_pricing_2026_05]], [[feedback_backlog_system]], [[feedback_adr_decisions]], [[feedback_claude_orchestration]].
