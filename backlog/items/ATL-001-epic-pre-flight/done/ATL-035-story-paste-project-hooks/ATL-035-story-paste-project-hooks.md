---
id: ATL-035
type: story
status: done
priority: p1
area: ops
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
completed: 2026-06-08
estimate: S
shippedAs: Settings.json wired with SessionStart + PreToolUse Bash + PostToolUse Edit/Write/MultiEdit hooks pointing at existing scripts. Verified JSON valid + all 3 scripts executable.
---

# ATL-035 — Paste project hooks into `antatlas/.claude/settings.json`

## Why

SessionStart status hook + PreToolUse Bash guard + PostToolUse link-check were drafted and tested but never wired. Until pasted, the orchestration rule depends on Claude remembering context every session — exactly the failure mode the hooks were built to prevent.

## Definition of Done

- [ ] Hooks pasted into `/Users/vozinkovskyi/dev/antatlas/.claude/settings.json`
- [ ] Fresh session in `~/dev/antatlas` opens with status snapshot ("📋 ANTATLAS SESSION START") as the first system message
- [ ] A Bash call to `git push --force` is blocked with explanation

## Notes

Migrated from `~/.claude/projects/-Users-vozinkovskyi-dev-antatlas/backlog/claude-automation-setup.md#B-1` (generated 2026-06-07 from rule-system Principal review + hooks/scripts buildout). JSON was drafted in that prior session.

## Linked

- [[feedback_claude_orchestration]]
