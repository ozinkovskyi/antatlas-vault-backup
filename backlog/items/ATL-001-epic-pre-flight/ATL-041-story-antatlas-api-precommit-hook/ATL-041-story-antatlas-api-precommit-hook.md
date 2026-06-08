---
id: ATL-041
type: story
status: todo
priority: p2
area: ops
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
estimate: S
---

# ATL-041 — Wire pre-commit git hook in `antatlas-api` for lint + typecheck + check_links

## Why

Catches lint / type / link errors before commit, not after CI. Fits the verification rigor tier-2-evidence rule in [[feedback_claude_orchestration]] — and shrinks the "Claude committed broken code" failure mode.

## Definition of Done

- [ ] `husky` or `lefthook` installed in `antatlas-api`
- [ ] Pre-commit hook runs: `pnpm lint && pnpm typecheck && python3 ~/Obsidian/antatlas/scripts/check_links.py`
- [ ] Hook blocks commit on any non-zero exit
- [ ] Touches: `/Users/vozinkovskyi/dev/antatlas/antatlas-api/package.json`

## Notes

Migrated from `claude-automation-setup.md#B-7` ("other auto-work" Tier 1).

## Linked

- [[feedback_claude_orchestration]]
