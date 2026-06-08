---
id: ATL-036
type: story
status: todo
priority: p1
area: ops
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
estimate: S
---

# ATL-036 — Paste global Bash guard into `~/.claude/settings.json`

## Why

Universal protection across all projects (cc_api, todo-api, mcp-notes, antatlas) against `rm -rf` outside temp, `git push --force`, `DROP`/`TRUNCATE`, `sudo`, `dd of=`, shell-init writes. Catches the highest-blast-radius commands before they execute anywhere. Today these only exist as drafted JSON.

## Definition of Done

- [ ] Guard pasted into `/Users/vozinkovskyi/.claude/settings.json`
- [ ] `git push --force` in any project (incl. non-antatlas) is blocked with `🛑 BLOCKED by global_pre_bash_guard`
- [ ] Existing Stop hook (Glass.aiff) still plays — no regression

## Notes

Migrated from `claude-automation-setup.md#B-2`. JSON drafted in source session.

## Linked

- [[feedback_claude_orchestration]]
- [[feedback_security_boundaries]]
