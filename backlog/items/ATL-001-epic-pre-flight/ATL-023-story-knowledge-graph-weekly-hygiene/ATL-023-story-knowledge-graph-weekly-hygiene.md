---
id: ATL-023
type: story
status: todo
priority: p3
area: ops
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
target: ongoing
estimate: S
---

# ATL-023 — Knowledge Graph Weekly Hygiene Ritual

## Why

Memory + backlog now have ~67 files. Without active hygiene, drift compounds: broken wikilinks, stale `in-progress` items, contradictions between memories, orphan forward references. The hygiene script + ritual are codified in [[feedback_knowledge_graph_maintenance]]; this item makes the ritual a tracked recurring action so it actually happens.

## Definition of Done

This is an ONGOING story — never marked `done`, only updated. Each weekly tick:

- [ ] Run `python3 ~/Obsidian/antatlas/scripts/check_links.py` — fix any genuinely-broken links (not intentional forward refs)
- [ ] Review `in-progress` items >5 days old (surfaced by SessionStart hook): close, kill, or unblock
- [ ] Triage [[INBOX]] — promote / defer / drop
- [ ] Verify MEMORY.md entries match files in `process/`, `architecture/`, `gtm/`, `legal/`, `ops/`, `people/`
- [ ] Check for `project_*` memories with dates >60 days — archive or update

## Cadence

Sunday 30-min window per [[RECURRING]].

## Notes

This is the only "always-todo" item in the backlog by design. It doesn't get done; it gets executed and re-queued. Mark `status: in-progress` Sunday morning, back to `todo` Sunday night after the ritual completes.

## Linked

- [[feedback_knowledge_graph_maintenance]]
- [[RECURRING]]
- Epic: [[ATL-001-epic-pre-flight]] (during Pre-flight; will move to no parent or "ongoing" pseudo-epic after Pre-flight)
