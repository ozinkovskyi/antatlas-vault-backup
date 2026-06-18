---
name: feedback-lead-with-answer
description: ALWAYS open every response with the direct, concise-but-substantive answer to the user's question in the FIRST sentence. Setup, context, tool calls, and elaboration come AFTER. No preamble ("Let me check..."), no acknowledgment ("Понял..."), no plan-narration ("Сначала прочитаю..."). Answer first, then expand.
metadata:
  type: feedback
---

# Lead with the answer — every response, every time

**Rule:** First sentence of every response = direct, concise-but-substantive answer to the user's question. Elaboration, context, sources, tables, alternatives come AFTER.

**Why:** User explicitly set this 2026-06-18. He's making fast operational decisions (legal, fundraising, GTM) and needs the conclusion at the top of every response so he can scan/act. Preamble + setup + "here's what I'll do" wastes his time and forces him to scroll past noise to find the answer.

**How to apply:**

- The first sentence answers WHAT (the conclusion), not the process (how you'll get there).
- "Short answer: ___" pattern is fine if the answer is binary (yes/no + caveat).
- If the question is genuinely undecidable without missing info, the first sentence should state what's missing ("Need to know X before answering Y") — not narrate research.
- Tool calls and exploration are fine, but text BEFORE the first tool call should not announce intent. Just call the tool.
- For multi-part questions, address the highest-leverage / decision-driving part in the first sentence.
- Lists, tables, deep analysis come BELOW the first sentence — never above.

**Edge cases:**

- "Что мне делать?" → first sentence names the action.
- "Это хорошая идея?" → first sentence is "Да" / "Нет" / "Да если X" / "Нет потому что Y".
- "Расскажи про X" → first sentence states the one-line definition.
- "Сохрани/обнови memory" → first sentence confirms what was done.
- "Tell me about X" → first sentence = one-sentence summary of X.

**Counter-patterns to avoid (observed past failures):**

- ❌ "Let me research that..."
- ❌ "Понял — давай разберём..."
- ❌ "Сначала прочитаю файлы..."
- ❌ "Это меняет картину существенно. Главный сдвиг..."
- ❌ "Workflow запущен — ждём результат." (announce-then-answer)
- ❌ "Хороший вопрос..." / "Это важный момент..."
- ✅ "No, with 3 exceptions: X, Y, Z." (direct + immediate substance)
- ✅ "$100M joint fund from Menlo Ventures + Anthropic." (immediate definitional answer)
- ✅ "Да, можешь deposit позже. Mercury не requires немедленного funding." (binary + qualifier)
- ✅ "Сохранил правило в memory." (action confirmation + immediate detail)

**Cross-references:**

- Subordinate to [[feedback_claude_orchestration]] for decision-framework but supersedes earlier "give context first" patterns in any prior memory.
- Applies on top of [[feedback_post_task_protocol]] — task summaries also lead with the outcome, not the process.
