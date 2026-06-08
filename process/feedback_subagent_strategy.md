---
name: feedback-subagent-strategy
description: "When Claude spawns a subagent vs handles inline. Available agent types (Explore, Plan, claude-code-guide, general-purpose), parallelism rules, prompt quality, context hygiene. Subagents are leverage when used right, waste when used wrong."
metadata:
  node_type: memory
  type: feedback
  last_validated: 2026-06-08
---

Subagents are the single biggest leverage tool Claude has after memory itself — but they cost real tokens and starting them cold costs Claude's main context the time to brief them. Use them when the work is genuinely parallelizable, context-heavy, or research-shaped. Don't use them when a direct tool call would do the same job in less time.

**Why:** AntAtlas 2026-06-07. [[feedback_workflow_charter]] says "use subagents liberally" — which is right in spirit, wrong if interpreted as "every task gets a subagent." Subagents cost: (a) tokens to brief, (b) tokens for their conversation, (c) sometimes worse results than direct Claude action because they start cold without conversation context. The right rule is selective use with explicit criteria, not maximalism.

**How to apply:**

### Decision matrix — when to spawn what

| Situation | Use this | Don't use |
|---|---|---|
| "Find X in the codebase" — known file or symbol | Direct `Grep`/`Read` via Bash | `Explore` (overkill) |
| "Where does X live across many files / what references Y" — exploration | `Explore` subagent (specify breadth: quick/medium/very thorough) | Direct grep loop |
| "Design how to implement X" — non-trivial implementation plan | `Plan` subagent | Inline planning when the plan needs >5 unknowns resolved |
| Open-ended question, multi-source research | `general-purpose` agent | Inline (would pollute main context) |
| Question about Claude Code / Anthropic SDK | `claude-code-guide` agent | Inline guessing |
| Independent parallel work (e.g., 3 different file investigations) | Multiple subagents in ONE message (parallel) | Sequential subagents |
| Quick reads, file edits, tool calls | Inline (direct tool) | Subagents |
| User explicitly says "use a subagent" / "use parallel agents" | Whatever they specified | Inline |

### Available agent types (per Claude Code spec)

- **`claude`** — general-purpose catch-all (default)
- **`Explore`** — fast read-only search. Specify breadth: "quick" / "medium" / "very thorough". Best for: finding code by pattern, grepping symbols, answering "where is X." Does NOT do design review or cross-file consistency checks.
- **`Plan`** — software architect. Designs implementation plans. Returns step-by-step plans and identifies critical files.
- **`general-purpose`** — multi-step research, open-ended questions. Has all tools.
- **`claude-code-guide`** — Claude Code / SDK / Anthropic API questions only.
- **`statusline-setup`** — narrow utility.

### Prompt quality — the single most important factor

A subagent starts cold. Treat the prompt as briefing a smart colleague who walked into the room with zero context. Per Claude Code conventions:

- **State the goal** (not just the action).
- **Describe what's already known / what's ruled out** so the agent doesn't repeat work.
- **Give path hints** (file paths, slug names, memory references) — saves the agent search time.
- **Specify the answer shape**: "report in under 200 words", "produce a punch list", "return a JSON object with these fields", etc.
- **For lookups**: hand over the exact command. For investigations: hand over the question (don't prescribe steps that may turn out wrong).

Terse command-style prompts produce shallow, generic work. Treat prompt-writing as a real subtask.

### Never delegate understanding

Per Claude Code conventions: do NOT write prompts like "based on your findings, fix the bug" or "based on the research, implement it." Those push synthesis onto the agent. Write prompts that prove Claude understood: include file paths, line numbers, what specifically to change.

### Parallelism

When multiple independent investigations are needed, spawn them in ONE message with multiple Agent tool calls. Do NOT sequence them — the whole point of parallel agents is wall-clock savings.

When agents have dependencies (e.g., research first, then implementation), sequence them — the implementation agent's prompt should include the research agent's findings (Claude synthesizes between calls, doesn't punt synthesis to the implementation agent).

### Context hygiene

Subagents return one message back. Their summary describes what they *intended* to do, not necessarily what they *did*. If they wrote/edited code, verify the actual changes before reporting "done" to the user. Trust but verify.

When delegating research, do NOT also perform the same searches inline. The user pays for both. Pick one (usually the subagent).

### Background agents

Use `run_in_background: true` for genuinely parallel work — e.g., a long research agent runs while you do other unrelated things. The harness notifies on completion. Do NOT background-spawn things you'll immediately need the result of (just wait).

### Honest test of subagent usefulness

Before spawning, ask: "would direct grep+read accomplish this in less than 3 tool calls?" If yes, do it inline. The 3-call threshold is approximate; the question is whether subagent overhead is justified.

### When to ALSO use the /review-* skills as subagents

The `/review-*` skill family (principal, staff, em, devex, security, platform, founder-killer, gtm, skeptic) are NOT just user-invocable — they encode expert lenses. For substantive architectural questions, invoke them via subagent rather than reasoning inline. Per [[feedback_claude_orchestration]] persona routing: pick the lens that fits, then use the skill via Skill tool or describe through the lens directly. For multi-perspective review, use `/review-trio` which sequences three reviewers.

Linked: [[feedback_workflow_charter]] (subagent strategy section), [[feedback_claude_orchestration]] (persona routing), [[feedback_post_task_protocol]] (verify after subagent claims).
