---
id: ATL-037
type: story
status: todo
priority: p1
area: ops
parent: none
created: 2026-06-07
updated: 2026-06-07
estimate: S
---

# ATL-037 — Auto-commit + push `~/Obsidian/antatlas/` to private backup repo

## Why

Memory + backlog now hold ~68 files of irreplaceable founder context: legal decisions, pricing investigation, roadmap, GTM rules, code rules, MCP design. Laptop loss without backup = recreate from scratch (weeks of work, much of it irrecoverable). Risk = 3 (catastrophic) → P1 regardless of effort.

## Definition of Done

- [ ] Private GitHub repo created for vault backup
- [ ] `cron` job runs hourly: `cd ~/Obsidian/antatlas && git add -A && git commit -m "auto: $(date)" && git push origin main` (allow-empty disabled, won't push on no-change)
- [ ] Verify path: intentionally edit a memo, wait ≤1h, confirm remote has it
- [ ] Encryption-at-rest decision documented (private GH repo is fine; if anything ever contains secrets, switch to GH private + repo-level encryption discussion)

## Notes

Migrated from `claude-automation-setup.md#B-3` (Tier 2 "other auto-work"). Risk-3 = P1 per backlog system rules.

## Linked

- [[feedback_knowledge_graph_maintenance]]
