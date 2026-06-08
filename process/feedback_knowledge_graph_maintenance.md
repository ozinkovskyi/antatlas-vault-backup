---
name: feedback-knowledge-graph-maintenance
description: "Memory + backlog hygiene rules. Detect contradictions, prune stale, consolidate duplicates, link orphans, archive shipped epics. Without maintenance, the graph rots and becomes worse than no memory at all."
metadata:
  node_type: memory
  type: feedback
  last_validated: 2026-06-08
---

A growing knowledge graph is an asset only if it's accurate. Stale memories, contradictions between memories, orphan forward-references, and broken wikilinks compound: each one is small, the aggregate is a system that lies to future sessions. Maintenance is non-optional. The rules below codify when and how Claude prunes, consolidates, and detects rot.

**Why:** AntAtlas 2026-06-07. Memory grew from 13 to 27 process+architecture memories in one week. Backlog grew to 22 items. The graph is starting to be self-referential — memories link to memories, items link to memories, dashboard links to items. At 50+ memories, undetected drift (a `feedback_*` rule that contradicts a newer one, a memory that mentions a deprecated approach, a wikilink that points to a renamed file) will silently degrade Claude's decisions. Schedule maintenance now; don't wait for the rot to surface as a wrong answer to the user.

**How to apply:**

### Continuous (every time Claude touches memory)

- **When writing a new memory**: search for existing memories on the same topic first (`grep -l <keyword> ~/Obsidian/antatlas/process/`). If one exists, update it; don't create a duplicate.
- **When updating a memory**: if the change contradicts another memory, fix BOTH. Surface the contradiction to the user in one line (e.g., "This update conflicts with `[[the-other-memory-name]]` — I aligned both to the new state.").
- **When renaming a file**: search-and-replace wikilinks across all memories (`grep -rl "\[\[old-slug" ~/Obsidian/antatlas` → fix each). Use the verification script (see below).
- **When deleting a memory**: search for inbound references first. Either update those references or refuse to delete and surface the dependents.

### Per-session checks (light, fast, on session start via SessionStart hook output)

- Stale `in-progress` items (>5 days no update) — already surfaced by hook
- INBOX count >0 — surfaced
- Recurring ritual due today — surfaced

### Weekly (Sunday review window per [[RECURRING]])

- **Broken wikilink scan** — run `python3` integrity check (the same script used in this conversation's verification — keep a copy at `~/Obsidian/antatlas/scripts/check_links.py`). Output: list of broken links + ambiguous slugs. Triage each: rename, fix link, or accept as intentional forward ref.
- **MEMORY.md drift** — every memory file in `~/Obsidian/antatlas/` should appear exactly once in MEMORY.md. Detect: memories with no MEMORY.md entry (orphans, never findable); MEMORY.md entries pointing at non-existent files (stale).
- **Backlog drift** — items in `backlog/items/` not in BACKLOG.md "Up Next" / "In Progress" / "Blocked" / "Done" (orphans). Detect with grep.
- **Stale project memories** — `project_*` memories with dates older than 60 days. Either: update with current state, archive to `archive/` subfolder, or delete if obsoleted by a newer memory.

### Monthly (per [[RECURRING]])

- **Contradiction sweep** — read each `feedback_*` rule and flag any pair that gives conflicting guidance. Resolve by deprecating one or merging.
- **Memory consolidation** — if 3+ small memories cover one topic, consider merging into one larger one with sections. Inverse: if one memory has grown >200 lines, consider splitting.
- **Archive shipped epics** — when an epic reaches all-stories-done, move its file to `backlog/archive/` and update DONE. Reduces noise in active backlog.
- **Quarterly audit** of `project_*` memories — anything still load-bearing? If not, archive.

### Detection automation (where Claude reduces user burden)

These checks should run when Claude has reason to suspect drift, not just on schedule:

| Signal | Check |
|---|---|
| User mentions a memory by name | Verify it exists and is current; flag if stale |
| User asks "what do I have on X" | Search memory; surface 1-3 most relevant + warn on duplicates |
| User cites a rule that contradicts what's saved | Either update the rule or push back with the saved version |
| Backlog item references a memory that no longer exists | Fix the broken link |
| `[[forward-ref]]` exists without a matching file >30 days | Surface to user: "still planning to write this memory?" |

### Forward references — when they're OK vs when they're not

The auto-memory system explicitly allows `[[name]]` that doesn't match an existing file — "marks something worth writing later." This is good for **structural intent** (e.g., `[[multi-provider-doc-abstraction]]` — placeholder for a future architecture memory). It's bad when used as **lazy linking** (linking to "the rule I'll write someday but won't").

Heuristic: a forward reference is acceptable IF you can describe in one sentence what the future memory will contain AND there's a backlog item or roadmap commitment that creates it. Otherwise, write the memory now or remove the link.

### Verification script (recommended location: `~/Obsidian/antatlas/scripts/check_links.py`)

Save the link-integrity check used through this project's setup as a script Claude can run on demand:

```python
#!/usr/bin/env python3
"""Verify every markdown link + wikilink in the vault resolves. Skip code blocks."""
import os, re
VAULT = os.path.expanduser('~/Obsidian/antatlas')
by_name = {}
for root, dirs, files in os.walk(VAULT):
    dirs[:] = [d for d in dirs if not d.startswith('.')]
    for f in files:
        if f.endswith('.md'):
            by_name.setdefault(f[:-3], []).append(os.path.relpath(os.path.join(root, f), VAULT))

md_broken, wl_broken = [], []
for root, dirs, files in os.walk(VAULT):
    dirs[:] = [d for d in dirs if not d.startswith('.')]
    for f in files:
        if not f.endswith('.md'): continue
        path = os.path.join(root, f)
        text = re.sub(r'`[^`]*`', '', open(path).read())
        for l in re.findall(r'\]\(([^)]+\.md)\)', text):
            t = os.path.normpath(os.path.join(os.path.dirname(path), l))
            if not os.path.exists(t): md_broken.append((path, l))
        for m in re.finditer(r'\[\[([^\]|#\\]+)(?:#[^\]|]*)?(?:\\?\|[^\]]+)?\]\]', text):
            t = os.path.basename(m.group(1).strip())
            if t.startswith(':') or t in by_name: continue
            wl_broken.append((path, t))

print(f"Broken markdown links: {len(md_broken)}")
for p,l in md_broken: print(f"  {p}: {l}")
print(f"Broken wikilinks: {len(wl_broken)}")
for p,t in wl_broken: print(f"  {p} -> [[{t}]]")
```

Run after any memory rename / restructure. Saving it means the user can run it manually too.

### Anti-pattern: bureaucratic maintenance

Don't spend a 60-minute session "tidying memory" when no productive work is happening. Maintenance is a 5-min weekly tax, not a project. If memory feels like a project, the answer is fewer memories, not more cleanup.

Linked: [[feedback_backlog_system]], [[feedback_claude_orchestration]], [[RECURRING]] (where the cadence is documented).
