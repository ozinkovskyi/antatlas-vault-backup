---
name: feedback-adr-decisions
description: Always record architectural decisions as ADRs in tasks/adr-NNN-*.md while working through tasks
metadata: 
  node_type: memory
  type: feedback
  last_validated: 2026-06-08
  originSessionId: 0ed5f743-8ec4-4b64-9f35-ba0948e5627b
---

When making an architectural / design / trade-off decision during task work, write or update an ADR (Architecture Decision Record) in the repo at `tasks/adr-NNN-{slug}.md`.

**Why:** Founder wants traceability across sessions. Decisions made in conversation evaporate unless captured. A future reader (Claude in next session, or another dev, or founder 6 months later) opens an ADR and understands *why* the code is shaped the way it is — not just *what* it does. Avoids "let's rewrite this, looks weird" thrash.

**How to apply:**
- Trigger conditions: choosing between alternatives (e.g. provider abstraction vs direct integration); changing source-of-truth ownership; rejecting a path the reader would expect (e.g. "why not per-user OAuth?"); introducing a new abstraction across multiple modules.
- File layout: `tasks/adr-NNN-{kebab-slug}.md`. Increment NNN. Don't reuse numbers.
- Structure: Status / Context / Decision / Consequences (positive + negative + neutral) / Alternatives rejected / References to relevant code files.
- Do NOT write ADRs for trivial things (refactor a function, rename a variable, fix a bug). Reserve for decisions someone might disagree with later.
- Example: [[multi-provider-doc-abstraction]] — ADR-001 captured why AntAtlas is source of truth for doc-update attribution instead of relying on Confluence's native audit log.
