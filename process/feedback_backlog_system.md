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

- **Item filesystem layout — hierarchy** (since 2026-06-08 reorg; replaces the prior status-dir scheme):
  ```
  backlog/items/
  ├── ATL-NNN-epic-<slug>/
  │   ├── ATL-NNN-epic-<slug>.md
  │   ├── ATL-MMM-story-<slug>/
  │   │   ├── ATL-MMM-story-<slug>.md
  │   │   └── ATL-PPP-task-<slug>.md
  │   └── ...
  └── archive/    ← fully-done epics relocate here
  ```
  - Epic = dir containing story-dirs + an `_epic_.md` file (named `ATL-NNN-epic-<slug>.md` so wikilinks stay stable).
  - Story = dir containing task files + an `_story_.md` file.
  - Task = leaf `.md` file inside its parent story dir (or inside an epic dir if no story is appropriate).
  - **Status lives in frontmatter** (`status: todo | in-progress | blocked | done | cancelled`) — NOT in directory path. Status changes do NOT move files.
  - Wikilinks `[[ATL-NNN-...]]` resolve by basename across the tree.
  - `standup_data.sh` walks recursively (find under `items/`, excluding `archive/`); keep this invariant when adding scripts.

- **When the user mentions new work** (any phrasing: "I should...", "let's add...", "we need to...", "next I want to..."):
  - If genuinely ambiguous or speculative → append one line to `backlog/INBOX.md`.
  - If clear and prioritizable → place the new file at the correct level of the hierarchy:
    - New epic → `backlog/items/ATL-NNN-epic-<slug>/ATL-NNN-epic-<slug>.md`
    - New story under an existing epic → `backlog/items/<epic-dir>/ATL-NNN-story-<slug>/ATL-NNN-story-<slug>.md`
    - New task under an existing story → `backlog/items/<epic-dir>/<story-dir>/ATL-NNN-task-<slug>.md`
  - Get next ID from `backlog/BACKLOG.md` ("Next ID: ATL-NNN") and increment that line.
  - Add a row to the appropriate section in `backlog/BACKLOG.md` ("In Progress" / "Up Next" / "Blocked").

- **When the user reports something done**:
  - Update the item's frontmatter: `status: done`, add `completed: YYYY-MM-DD`, optional `shippedAs: "<repo> <sha>"`.
  - **DO NOT move the file** — it stays in its hierarchical location. (The prior status-dir scheme is gone.)
  - **Cascade check**: if this was a task, check whether all sibling tasks under the parent story are done — if yes, close the story (run the same routine on the story file). If all stories under the epic are done, move the entire epic dir to `archive/` and mark the epic done.
  - Append a line to `backlog/DONE.md` under the current quarter.
  - Remove the row from `backlog/BACKLOG.md` "In Progress" / "Up Next" / "Blocked" sections.
  - Add a one-line entry to `backlog/BACKLOG.md` "Recently Done" section (keep last 5-7 visible).
  - If the work produced a reusable lesson, save a new `feedback_*` memory in `process/`.

- **When the user hits a blocker**:
  - Update item: `status: blocked`, add a `## Blocker` section with what's blocking + on whom.
  - Move row to "Blocked" section in `BACKLOG.md`.

- **When the user starts work on something**:
  - Verify WIP ≤3 first (stories+tasks `in-progress`; epics don't count). If at limit, push back or ask which to pause.
  - Update item `status: in-progress` in frontmatter. **No file move** — it stays in its hierarchical location.
  - Move row to "In Progress" in `BACKLOG.md`.
  - Add a wikilink under the **current sprint file** (`sprints/current/*.md`) "In sprint → In-progress" section.

- **Frontmatter schema** (item files):
  - `id: ATL-NNN` (required, immutable)
  - `type: epic | story | task` (matches level in hierarchy)
  - `status: todo | in-progress | blocked | done | cancelled`
  - `priority: p0 | p1 | p2 | p3`
  - `area: eng | product | gtm | legal | ops | fundraising`
  - `parent: ATL-NNN` — REQUIRED for non-epics. Story.parent = epic ID; task.parent = story ID (or epic ID if no story).
  - `created: YYYY-MM-DD`, `updated: YYYY-MM-DD`, `target: YYYY-MM-DD` (optional), `completed: YYYY-MM-DD` (when done)

- **Filename convention**: `ATL-NNN-<type>-<kebab-slug>.md` — never rename after creation (breaks links).

- **Cross-linking is mandatory**: every item must link to its parent epic and any source memory (e.g., a story drawn from `gtm/project_pricing_investigation_2026_06` must `[[link]]` it).

- **Never invent items the user hasn't authorized.** Extraction from existing memory is fine (see initial seeding). Pure speculation goes in `INBOX.md` as a question, not the backlog.

- **Recurring rituals** (`backlog/RECURRING.md`): proactively remind the user on Sundays ("weekly review window") and on the 1st of the month ("monthly risk + cash review"). Don't auto-execute — flag it.

- **Sprints** (added 2026-06-08): one sprint = one [[project_roadmap_to_paid_2026_06|roadmap]] phase. Files live under `sprints/current/` and rotate to `sprints/past/` on phase exit. Sprint file shape: Goals (2-4) · In sprint (in-progress / up next / stretch by track) · Already shipped · Scope changes · Exit gate (from epic) · Retro (filled at sprint close). Current: [[pre-flight-2026-06-01_2026-06-21]].
  - On sprint exit (epic promotion): `mv sprints/current/<file> sprints/past/`, fill the Retro section, then create the new sprint file under `current/` mirroring the next epic's exit gate.
  - Never put more than one file in `sprints/current/` — solo founder, one phase at a time.

Linked: [[feedback_workflow_charter]] (overall workflow rules), [[feedback_post_task_protocol]] (post-task hygiene), [[feedback_adr_decisions]] (decisions live as ADRs in `tasks/adr-*` in the codebase, NOT as backlog items).
