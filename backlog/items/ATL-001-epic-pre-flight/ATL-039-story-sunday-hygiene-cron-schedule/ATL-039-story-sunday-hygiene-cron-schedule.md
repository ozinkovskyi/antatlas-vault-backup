---
id: ATL-039
type: story
status: todo
priority: p2
area: ops
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
estimate: S
---

# ATL-039 — Cron-scheduled Sunday hygiene check via `/schedule`

## Why

Weekly link-check + INBOX surface + stale-item flagging are codified in [[feedback_knowledge_graph_maintenance]] but currently rely on the user remembering to run `check_links.py`. Automating closes the rule→reality gap.

## Definition of Done

- [ ] `/schedule` invocation creates a Sunday-9am routine
- [ ] Routine runs `python3 ~/Obsidian/antatlas/scripts/check_links.py` and outputs short report: broken links count, INBOX count, stale-in-progress count
- [ ] Report is delivered somewhere the user actually checks (Slack DM / email / morning Claude Code session greeting)

## Notes

Migrated from `claude-automation-setup.md#B-5` ("other auto-work" Tier 1).

Original noted dep on B-1 (now [[ATL-035-story-paste-project-hooks]]) — only soft dep, can ship independently.

## Linked

- [[feedback_knowledge_graph_maintenance]]
- [[ATL-023-story-knowledge-graph-weekly-hygiene]] (this automates the ritual it tracks)
