---
id: ATL-040
type: story
status: done
priority: p2
area: ops
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
completed: 2026-06-08
estimate: S
shippedAs: Statusline at .claude/statusline.sh, wired in .claude/settings.json. Output: WIP 2/3 . ATL-001 . 13d to gate.
---

# ATL-040 — Status line showing WIP / active epic / next deadline

## Why

Ambient situational awareness without prompting. Persistent visual reminder of `WIP=N/3`, active epic ID, days to next phase exit gate. Removes "what should I focus on" friction at the start of every working session.

## Definition of Done

- [ ] Claude Code statusline shows something like `WIP 2/3 · ATL-001 · 14d to gate`
- [ ] Refreshes per session (reads from `~/Obsidian/antatlas/backlog/`)
- [ ] Configured via `/statusline-setup` skill

## Notes

Migrated from `claude-automation-setup.md#B-6` ("other auto-work" Tier 1).

## Linked

- [[feedback_claude_orchestration]]
