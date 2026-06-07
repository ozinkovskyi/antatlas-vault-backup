#!/usr/bin/env python3
"""Verify every markdown link + wikilink in the vault resolves. Skip code blocks.
Used by the weekly hygiene ritual + after any memory rename / restructure.
Per feedback_knowledge_graph_maintenance."""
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
        raw = open(path).read()
        # strip fenced code blocks first (``` ... ```), then inline `code`
        text = re.sub(r'```.*?```', '', raw, flags=re.DOTALL)
        text = re.sub(r'`[^`]*`', '', text)
        for l in re.findall(r'\]\(([^)]+\.md)\)', text):
            t = os.path.normpath(os.path.join(os.path.dirname(path), l))
            if not os.path.exists(t):
                md_broken.append((path, l))
        for m in re.finditer(r'\[\[([^\]|#\\]+)(?:#[^\]|]*)?(?:\\?\|[^\]]+)?\]\]', text):
            t = os.path.basename(m.group(1).strip())
            if t.startswith(':') or t in by_name:
                continue
            wl_broken.append((path, t))

ambig = {k: v for k, v in by_name.items() if len(v) > 1}

print(f"Files indexed: {sum(len(v) for v in by_name.values())}")
print(f"Broken markdown links: {len(md_broken)}")
for p, l in md_broken:
    print(f"  {p}: {l}")
print(f"Broken wikilinks: {len(wl_broken)}")
for p, t in wl_broken:
    note = " (intentional forward ref)" if t in ('multi-provider-doc-abstraction',) else ""
    print(f"  {p} -> [[{t}]]{note}")
print(f"Ambiguous slugs (same basename in 2+ folders): {len(ambig)}")
for k, v in ambig.items():
    print(f"  {k}: {v}")

import sys
sys.exit(1 if (md_broken or any(t not in ('multi-provider-doc-abstraction',) for _, t in wl_broken)) else 0)
