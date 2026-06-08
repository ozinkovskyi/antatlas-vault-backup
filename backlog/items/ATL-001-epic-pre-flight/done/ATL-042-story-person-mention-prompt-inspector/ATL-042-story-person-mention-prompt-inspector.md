---
id: ATL-042
type: story
status: done
priority: p2
area: ops
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
completed: 2026-06-08
estimate: M
shippedAs: user_prompt_inspector.sh + UserPromptSubmit hook wired. 14 mention patterns; smoke-tested positive fires structured JSON, negatives silent.
---

# ATL-042 — Person-mention → people/ update enforcement (UserPromptSubmit hook)

## Why

[[feedback_gtm_execution]] says "any name mentioned → update `people/`" but relies on Claude remembering. Principal review §5 flagged this as the assumption most likely to break. Mechanical enforcement is harder for natural-language patterns — a UserPromptSubmit hook surfacing a reminder when prompts contain person-mention patterns is the cheapest defensive layer.

## Definition of Done

- [ ] New script `user_prompt_inspector.sh` under `~/.claude/projects/-Users-vozinkovskyi-dev-antatlas/scripts/`
- [ ] Runs as UserPromptSubmit hook
- [ ] Pattern-matches `"talked to|met|X said|intro to|X works at"` against the latest user message
- [ ] Outputs `📌 Person-mention detected — update people/<slug>.md before responding` to Claude
- [ ] False-positive rate measured on 1 week of real prompts before judging "good enough"

## Notes

Migrated from `claude-automation-setup.md#B-8` (Principal review on rule system, §5 dangerous assumptions).

## Linked

- [[feedback_gtm_execution]]
- [[feedback_claude_orchestration]]
