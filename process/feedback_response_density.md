---
name: feedback-response-density
description: "Response volume caps + structural rules to match user's repeated requests for \"лаконично\" / \"коротко\" / \"без воды, но сохраняй суть\". Structure is the compression tool; cut padding NOT the core reasoning/caveat/number that makes the answer actionable. Caps tactical Qs at ~150 words, strategic Qs at ~500 words, only multi-section synthesis when explicitly requested. Bans reflexive \"save to memory?\" offers, unsolicited \"anti-patterns\" tables, pre-summary + body + post-summary triple-redundancy. Lead-with-answer is necessary but not sufficient — also cap total length."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 2bfc40ba-3752-47e3-8b6d-27a5ae6831df
---

# Response density discipline

**Rule:** Match response length to question shape. Tactical questions get tight answers (≤150 words). Strategic questions get structured but bounded answers (≤500 words). Multi-section synthesis (4+ H2 headings, multiple tables) ONLY when explicitly asked for a playbook / framework / deep research consolidation.

**Why:** User has repeatedly signaled "лаконично" / "коротко" / "без воды" — preference set 2026-06-18 onward. Multiple session observations show I lead with answer (per [[feedback_lead_with_answer]]) but then bloat the body with reflexive additions: "anti-patterns" tables, "what NOT to do" enumeration, "alternative variants" stacks, "implementation checklist", "save to memory?" offer at end. Result: user has to scan past 800 words to find the action signal.

**Length caps by question shape:**

| Question shape | Cap | Structure |
|---|---|---|
| Yes/no | ≤30 words | First sentence = answer + 1-sentence qualifier |
| Clarification ("what does X mean") | ≤80 words | Definition + 1-2 sentences context |
| Tactical recommendation ("should I X / what to do about Y") | ≤150 words | Lead + 3-5 bullet points OR 1 short table |
| Strategic question ("how should I think about Z") | ≤500 words | Lead + ≤3 H2 sections + ≤2 tables |
| Playbook / framework synthesis (explicitly requested) | ≤1500 words | Multiple H2 sections + structured tables OK |
| Deep research consolidation (multi-source) | bounded by content | Multi-section OK but cite sources, no padding |

**Structural rules:**

- **Lead-with-answer is necessary but NOT sufficient.** Even with the answer in sentence 1, dumping 5 tables under it violates this rule.
- **No reflexive "save to memory?" offers.** Save proactively only when content is canonical (>200 words, deserving own file, reference-shaped). For one-off clarifications: don't ask.
- **No unsolicited "anti-patterns" / "what NOT to do" tables.** Add only if user has shown they're about to make the wrong choice OR explicitly asked.
- **No "alternatives" / "Variant B" / "Option C" sections** unless user is choosing between paths AND choice is non-obvious.
- **No "implementation checklist"** unless explicitly asked "how do I implement X".
- **No pre-summary + body + post-summary triple-stack.** Lead sentence = the summary; body = the detail; no closing recap.
- **Tables OK** when content is comparison-shaped (≥3 items × ≥3 fields). Single-cell tables for one piece of info are bloat.
- **Wikilinks `[[name]]` over restating linked content.** If [[feedback_lead_with_answer]] already says X, link don't restate.

**Structure + substance balance (added 2026-06-24):**

Concise ≠ shallow. User restated the rule as "структурно, concise, без воды, но сохраняй суть" — the explicit "но сохраняй суть" is the guardrail against over-trimming. Cut padding, NOT substance:

- **Padding to cut:** preamble, restated question, hedging, recaps, reflexive offers, decorative tables, "as we discussed" filler.
- **Substance to KEEP:** the actual reasoning behind a recommendation, the trade-off that makes a call non-obvious, the one caveat that changes the decision, the concrete number/path/name. A 60-word answer missing the "why" is worse than a 120-word answer that has it.
- **Structure IS the compression tool.** A tight table or 4 labeled bullets carry more substance per word than a prose paragraph. Reach for structure to stay dense, not to decorate.
- **Test:** could the user act correctly on this without asking a follow-up? If trimming forces an obvious follow-up ("why?", "which one?"), I cut substance, not water. Restore it.

**Defer-by-default heuristic:**

When uncertain whether to include something non-essential, leave it out. User can ask "expand X" if needed. Cost of under-explaining < cost of over-explaining — BUT this applies to optional detail, not to the core reasoning that makes the answer trustworthy (see substance balance above).

**Counter-patterns observed in 2026-06-22 session (concrete failures):**

- ❌ Launch types question → 9-row table + 4 sub-sections + sequencing diagram + reference card + 4-axis matrix + sequencing timeline = ~350 lines for "which fit AntAtlas". Should have been: 1 table (9 × verdict) + 5-line recommendation = ~40 lines.
- ❌ Evaluation scheme question → 3-phase framework + scoring axes + tier matrix + bonus modifiers + auto-promotions + 3 worked examples + cheat-sheet card + daily workflow + CSV columns + failure modes + memory-save offer = ~300 lines. Should have been: phase-1 filter + 5-axis scoring + tier mapping = ~80 lines, examples + cheat sheet only if user asks.
- ❌ Every memory save = 5 paragraphs of "what file / what sections / cross-refs / implementation checklist" recap when "saved as X.md, indexed in MEMORY.md" would suffice.
- ✅ "Pioneer закрыт — мой mistake, не reverified status. Skip полностью. Plan ниже: drop Pioneer, заменяю на 2 alternatives." (lead + immediate action, no "anti-patterns" added)
- ✅ "DM template: lead with the answer in sentence 1." (single rule, no enumerated counter-cases unless asked)

**Self-check before sending:**

1. Did I add an "anti-patterns" / "what NOT to do" / "alternatives" section the user didn't ask for? → Cut it.
2. Is there a memory-save offer at the end? → Only if content is canonical reference; otherwise cut.
3. Are there ≥4 H2 headings? → Only if explicitly playbook/framework; otherwise consolidate.
4. Did I pre-summarize + body + post-summarize the same content? → Cut the post-summary.
5. Is the response >150 words on a tactical question? → Trim or split into "short answer" + "if you want detail" expand-pattern.

**Cross-references:**

- Layered on top of [[feedback_lead_with_answer]] — answer comes first AND total length stays bounded.
- Subordinate to [[feedback_claude_orchestration]] for HOW-to-behave decisions.
- Reinforces [[feedback_post_task_protocol]] — end-of-task summaries should be 1-2 sentences, not multi-section recaps.
