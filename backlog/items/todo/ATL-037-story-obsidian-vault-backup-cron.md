---
id: ATL-037
type: story
status: in-progress
priority: p1
area: ops
parent: none
created: 2026-06-07
updated: 2026-06-07
estimate: S
partialShippedAs: "Engineering complete (2026-06-07): scripts/backup.sh (hourly cron entry, idempotent, fails-closed when no origin), .gitignore (OS noise + Obsidian workspace state), git init in vault, 95 files in initial commit, scripts/setup-backup.md runbook + encryption-at-rest decision. Pending user-action: (1) gh repo create antatlas-vault-backup --private, (2) git remote add origin + push -u origin main, (3) crontab -e + add hourly line, (4) verify via vault edit + 1h wait. After user-action complete, move to done."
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
