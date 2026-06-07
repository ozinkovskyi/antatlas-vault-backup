---
name: feedback-backlog-system
description: "The AntAtlas backlog lives in backlog/. When the user discusses work, update it — don't let it rot. Specific rules for creating, updating, and closing items."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 413e17be-856c-4825-a2b1-c9f55c77c390
---

The AntAtlas backlog at `backlog/` is the single source of truth for work. When the user discusses any work item (a story they want to start, a bug to fix, an idea, a blocker, a thing they finished), update the backlog before or after acting — never leave it stale.

**Why:** AntAtlas 2026-06-07. The user explicitly set up this system to avoid the solo-founder failure mode of "I'll remember it" (you won't) and to be able to brief future-Claude sessions / investors / advisors / themselves from one place. A backlog only delivers value if it's accurate; an inaccurate backlog is worse than none.

**How to apply:**

- **Item filesystem layout** (since 2026-06-07 reorg):
  - `backlog/items/todo/ATL-NNN-...md` — anything not done (status: `todo` · `in-progress` · `blocked`)
  - `backlog/items/done/ATL-NNN-...md` — completed (status: `done` · `cancelled`)
  - Wikilinks `[[ATL-NNN-...]]` resolve by basename across folders — links survive the move.

- **When the user mentions new work** (any phrasing: "I should...", "let's add...", "we need to...", "next I want to..."):
  - If genuinely ambiguous or speculative → append one line to `backlog/INBOX.md`.
  - If clear and prioritizable → create `backlog/items/todo/ATL-NNN-<type>-<slug>.md` directly. Get next ID from `backlog/BACKLOG.md` ("Next ID: ATL-NNN") and increment that line.
  - Then add a row to the appropriate section in `backlog/BACKLOG.md` ("In Progress" / "Up Next" / "Blocked").

- **When the user reports something done**:
  - Update the item's frontmatter: `status: done`, add `completed: YYYY-MM-DD`, optional `shippedAs: "<repo> <sha>"`.
  - **Move the file** from `backlog/items/todo/` to `backlog/items/done/`.
  - Append a line to `backlog/DONE.md` under the current quarter.
  - Remove the row from `backlog/BACKLOG.md` "In Progress" / "Up Next" / "Migrated" sections.
  - Add a one-line entry to `backlog/BACKLOG.md` "Recently Done" section (keep last 5 visible).
  - If the work produced a reusable lesson, save a new `feedback_*` memory in `process/`.

- **When the user hits a blocker**:
  - Update item: `status: blocked`, add a `## Blocker` section with what's blocking + on whom.
  - Move row to "Blocked" section in `BACKLOG.md`.

- **When the user starts work on something**:
  - Verify WIP ≤3 first. If at limit, push back or ask which to pause.
  - Move to "In Progress" in `BACKLOG.md`, update item `status: in-progress`.

- **Frontmatter schema** (item files):
  - `id: ATL-NNN` (required, immutable)
  - `type: epic | story | task`
  - `status: todo | in-progress | blocked | done | cancelled`
  - `priority: p0 | p1 | p2 | p3`
  - `area: eng | product | gtm | legal | ops | fundraising`
  - `parent: ATL-NNN` (for stories under epics)
  - `created: YYYY-MM-DD`, `updated: YYYY-MM-DD`, `target: YYYY-MM-DD` (optional), `completed: YYYY-MM-DD` (when done)

- **Filename convention**: `ATL-NNN-<type>-<kebab-slug>.md` — never rename after creation (breaks links).

- **Cross-linking is mandatory**: every item must link to its parent epic and any source memory (e.g., a story drawn from `gtm/project_pricing_investigation_2026_06` must `[[link]]` it).

- **Never invent items the user hasn't authorized.** Extraction from existing memory is fine (see initial seeding). Pure speculation goes in `INBOX.md` as a question, not the backlog.

- **Recurring rituals** (`backlog/RECURRING.md`): proactively remind the user on Sundays ("weekly review window") and on the 1st of the month ("monthly risk + cash review"). Don't auto-execute — flag it.

Linked: [[feedback_workflow_charter]] (overall workflow rules), [[feedback_post_task_protocol]] (post-task hygiene), [[feedback_adr_decisions]] (decisions live as ADRs in `tasks/adr-*` in the codebase, NOT as backlog items).
