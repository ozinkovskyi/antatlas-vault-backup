---
id: ATL-038
type: story
status: done
priority: p2
area: ops
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
completed: 2026-06-08
estimate: M
shippedAs: last_validated: 2026-06-08 seeded on all 24 feedback_*.md files. RECURRING.md monthly section gained the 90-day rule re-validation step (ATL-038).
---

# ATL-038 — Add `last_validated` frontmatter + monthly audit ritual

## Why

Principal review on the rule system flagged this as strategically missing — no mechanism today to tell which `feedback_*` rules are load-bearing vs decorative. Rule rot is the predicted failure mode at 6 months: rules accumulate, stop reflecting reality, but still get cited as authority.

## Definition of Done

- [ ] Every `feedback_*` memory in `~/Obsidian/antatlas/process/` has `last_validated: <YYYY-MM-DD>` in frontmatter
- [ ] `~/Obsidian/antatlas/backlog/RECURRING.md` monthly section includes: "review rules with `last_validated > 90 days` — re-validate or archive"
- [ ] One-shot script to seed initial `last_validated: 2026-06-07` for all existing `feedback_*` files

## Notes

Migrated from `claude-automation-setup.md#B-4` (Principal review on rule system, §7 strategically missing).

## Linked

- [[feedback_knowledge_graph_maintenance]]
- [[feedback_claude_orchestration]]
