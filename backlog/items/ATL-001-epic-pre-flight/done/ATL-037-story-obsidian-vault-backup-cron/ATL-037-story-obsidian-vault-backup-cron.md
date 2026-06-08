---
id: ATL-037
type: story
status: done
priority: p1
area: ops
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
completed: 2026-06-07
estimate: S
shippedAs: "Full setup complete 2026-06-07: scripts/backup.sh (executable, idempotent, fails-closed) + .gitignore + git init + 95-file initial commit + scripts/setup-backup.md runbook (incl. encryption-at-rest decision + restore guide). Private repo github.com/ozinkovskyi/antatlas-vault-backup created + remote wired + initial push at SHA 5ffe346. Cron installed: `17 * * * * scripts/backup.sh` (hourly at minute 17, log at ~/.cache/antatlas-vault-backup.log). Smoke test passed: script auto-committed 3 pending edits (BACKLOG/ATL-037/setup-backup.md) as `947f379` + pushed to origin/main. Risk-3 catastrophic → Risk-1 (automated hourly backup with documented restoration path)."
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
