# Backlog — AntAtlas

Single source of truth for what's being worked, what's next, and what's blocked.
Synced with [[project_roadmap_to_paid_2026_06|roadmap]] (5 phases, 22 weeks, target ≥5 paid by WebSummit Nov 2026).

## How this works

- **Item files** live under `items/` in subdirs by lifecycle state (since 2026-06-07 reorg, three-way split 2026-06-08):
  - `items/todo/ATL-NNN-<type>-<slug>.md` — queued (status: `todo` · `blocked`)
  - `items/in-progress/ATL-NNN-<type>-<slug>.md` — actively being worked this sprint (status: `in-progress`)
  - `items/done/ATL-NNN-<type>-<slug>.md` — completed (status: `done` · `cancelled`)
  - On status change: update frontmatter (`status: ...`, `completed: YYYY-MM-DD` if done) **and** `mv` the file into the matching subdir. Wikilinks `[[ATL-NNN-...]]` resolve by basename across folders so links survive the move.
- **This file** is the dashboard — hand-maintained, shows current state.
- **Sprints** live in [[sprints]] (added 2026-06-08): one file per phase under `sprints/current/`, rotated to `sprints/past/` on exit. One sprint = one [[project_roadmap_to_paid_2026_06|roadmap]] phase. Current: [[pre-flight-2026-06-01_2026-06-21]].
- **Numbering**: `ATL-NNN`, monotonic, never reused. Next ID: **ATL-046**.
- **Status**: `todo` · `in-progress` · `blocked` · `done` · `cancelled`.
- **Priority**: `p0` (drop everything) · `p1` (this week) · `p2` (this month) · `p3` (eventually).
- **Area**: `eng` · `product` · `gtm` · `legal` · `ops` · `fundraising`.
- **WIP limit**: ≤3 stories `in-progress` at once. If you'd exceed it, finish or move one to `blocked`/`todo` first.
- **New work?** Either drop it in [[INBOX]] (triage later) or create an item file directly in `items/todo/`. Always link from this dashboard.

## Active Epic (phase)

🟢 **[[ATL-001-epic-pre-flight|ATL-001: Pre-flight]]** — Jun 1-21, 2026 (current). Exit gate: legal entity formed, OAuth wired, engine redesign closeout shipped, prospect list of 30 staged.

Upcoming: [[ATL-002-epic-first-contact|ATL-002 First Contact]] (Jun 22 - Jul 12) → [[ATL-003-epic-pilot-run|ATL-003 Pilot Run]] (Jul 13 - Sep 6) → [[ATL-004-epic-convert|ATL-004 Convert]] (Sep 7-27) → [[ATL-005-epic-raise-websummit|ATL-005 Raise + WebSummit]] (Sep 28 - Nov 10).

## In Progress

_(WIP limit: 3)_

| ID | Title | Area | Priority | Status |
|---|---|---|---|---|
| [[ATL-006-story-phase-c-ein-bank-stripe\|ATL-006]] | Complete Phase C — EIN + Mercury + Stripe | legal | p1 | in-progress (EIN ETA Jul 1-10, Atlas-managed) |
| [[ATL-014-story-api-observability\|ATL-014]] | Wire API observability (foundation shipped 2026-06-07 — 16/19 sites + worker reader + ESLint guard + 5 high-value handler logs remain) | eng | p1 | in-progress |

## Up Next (queued, this week / next)

| ID | Title | Area | Priority | Epic |
|---|---|---|---|---|
| [[ATL-015-story-job-dedup-keys\|ATL-015]] | Job dedup keys (deterministic `jobId` on every `.add()`) | eng | p1 | ATL-001 |
| [[ATL-045-story-freshness-timeline-ui\|ATL-045]] | Freshness transition timeline UI on DetailPanel (backend already shipped) | eng | p3 | — |
| [[ATL-016-story-zod-schema-scaffolding\|ATL-016]] | Zod schema scaffolding at process/trust boundaries | eng | p2 | ATL-001 |
| [[ATL-022-story-postgres-rls-rollout\|ATL-022]] | Postgres RLS rollout (MCP-relevant tables, Phase 1) — prereq for MCP defense-in-depth | eng | p1 | ATL-001 |
| [[ATL-017-story-mcp-package-scaffold\|ATL-017]] | Scaffold `packages/mcp` (HTTP/SSE + stdio, wildcard DNS+cert, no tools) | eng | p1 | ATL-001 |
| [[ATL-018-story-mcp-pat-auth\|ATL-018]] | PAT auth for MCP (Prisma model + API CRUD + middleware) | eng | p1 | ATL-001 |
| [[ATL-019-story-mcp-core-tools\|ATL-019]] | MCP core tools: search_docs, get_doc, check_doc_freshness | eng | p1 | ATL-001 |
| [[ATL-020-story-mcp-cache-invalidation\|ATL-020]] | MCP cache invalidation (Redis pub/sub on corpus bump) | eng | p2 | ATL-001 |
| [[ATL-021-story-mcp-customer-onboarding\|ATL-021]] | MCP customer onboarding (PAT UI + config snippets + docs) | product | p1 | ATL-001 |
| [[ATL-008-story-engine-redesign-b1-b2\|ATL-008]] | Confluence auto-subscribe webhooks + per-org webhook secret (no longer Pre-flight gate; trigger = first Confluence-paid customer feels manual-setup friction) | eng | p3 | ATL-002 |
| [[ATL-010-story-icp-prospect-list\|ATL-010]] | Build ICP-targeted prospect list of 30 | gtm | p1 | ATL-002 |
| [[ATL-011-story-sales-partner-pipeline\|ATL-011]] | Activate sales partner pipeline | gtm | p2 | ATL-002 |
| [[ATL-012-story-sept-sla-gate-decision\|ATL-012]] | Sept 1 SLA gate decision — Path A/B/C | gtm | p2 | ATL-003 |
| [[ATL-013-story-llm-cost-audit\|ATL-013]] | LLM cost audit — actuals vs cost-model assumptions | eng/gtm | p2 | ATL-003 |

## Blocked

_(none)_

## Migrated 2026-06-07 (from prior `~/.claude/.../backlog/` skill-managed files)

Two skill-generated backlogs (`freshness-table.md` 2026-04-30 + `claude-automation-setup.md` 2026-06-07) reconciled into ATL-NNN format. Closes B-9 of `claude-automation-setup.md` ("Reconcile two parallel backlog systems"). 20 items added.

**Freshness UI / signal-quality** (source: `/review-trio` synthesis on Freshness doc table)

| ID | Title | Area | Priority |
|---|---|---|---|

**Claude automation / hooks / hygiene** (source: rule-system Principal review + hooks buildout)

| ID | Title | Area | Priority |
|---|---|---|---|
| [[ATL-035-task-paste-project-hooks\|ATL-035]] | Paste project hooks into `antatlas/.claude/settings.json` | ops | p1 |
| [[ATL-036-task-paste-global-bash-guard\|ATL-036]] | Paste global Bash guard into `~/.claude/settings.json` | ops | p1 |
| [[ATL-037-story-obsidian-vault-backup-cron\|ATL-037]] | Auto-commit + push `~/Obsidian/antatlas/` to backup repo | ops | p1 |
| [[ATL-038-story-last-validated-rollout\|ATL-038]] | `last_validated` frontmatter + monthly audit ritual | ops | p2 |
| [[ATL-039-task-sunday-hygiene-cron-schedule\|ATL-039]] | Cron-scheduled Sunday hygiene check via `/schedule` | ops | p2 |
| [[ATL-040-task-claude-statusline-wip\|ATL-040]] | Status line: WIP / active epic / next deadline | ops | p2 |
| [[ATL-041-task-antatlas-api-precommit-hook\|ATL-041]] | Pre-commit hook in `antatlas-api` | ops | p2 |
| [[ATL-042-story-person-mention-prompt-inspector\|ATL-042]] | Person-mention → `people/` prompt inspector | ops | p2 |
| [[ATL-043-story-mcp-self-dogfood\|ATL-043]] | AntAtlas self-MCP integration (dogfood) | product | p3 |

## Recently Done

- 2026-06-08 — [[ATL-009-story-engine-redesign-c1-c2-c3|ATL-009]] — Engine Redesign C.1/C.2/C.3 — AUDIT CLOSE. Already on main via `b251217` (migration squash) + `2980191` (Confluence fingerprint backfill) + `0589e1f` (retention reaper dry-run). Sibling [[ATL-008-story-engine-redesign-b1-b2|ATL-008]] demoted to p3 + re-parented under [[ATL-002-epic-first-contact|ATL-002]] (manual-setup workaround in place; no longer blocks Pre-flight).
- 2026-06-07 — [[ATL-024-story-freshness-render-unknown-state|ATL-024]] — Render `unknown` freshness state (antatlas-app `1743f19`)
- 2026-06-07 — [[ATL-025-story-freshness-row-evidence|ATL-025]] — Per-row evidence subtitle (antatlas-app `9c1eec7` — push pending)
- 2026-06-07 — [[ATL-007-story-oauth-callbacks|ATL-007]] — OAuth callbacks shipped (real-system verification; E2E test split to [[ATL-044-task-oauth-e2e-test|ATL-044]])
- 2026-06-07 — [[ATL-044-task-oauth-e2e-test|ATL-044]] — OAuth E2E test landed (antatlas-api `ecdc4e8`, 670/670 api suite green)
- 2026-06-07 — [[ATL-037-story-obsidian-vault-backup-cron|ATL-037]] — Vault backup cron live (private repo + hourly cron + verified smoke test). Risk-3 → Risk-1
- 2026-06-07 — [[ATL-026-story-freshness-table-pagination|ATL-026]] — Truncation banner: "Showing X of N" when server returns more pages than the hardcoded fetch (antatlas-app `3614a79`)
- 2026-06-07 — [[ATL-027-task-freshness-empty-state-fallback|ATL-027]] — Empty-state split: genuine-empty (onboarding hint) vs filtered-empty (Clear escape hatch) (antatlas-app `2199152`)
- 2026-06-07 — [[ATL-029-task-freshness-relative-time-client-clock|ATL-029]] — Skew-resistant `formatRelative`: drop Today/Yesterday day-labels; hours <24h, absolute date ≥24h (antatlas-app `65ae778`)
- 2026-06-07 — [[ATL-030-task-freshness-table-keyboard-scope|ATL-030]] — Scope j/k handler to surface element; auto-focus on mount (antatlas-app `7f29cd2`)
- 2026-06-07 — [[ATL-031-task-doc-code-match-1to1-audit|ATL-031]] — Audit: schema `@@unique([orgId, docSourceId])` already enforces 1:1; `findFirst` documented as defensive scaffolding (antatlas-api `ab14ca9`)
- 2026-06-07 — [[ATL-032-story-freshness-url-state-persistence|ATL-032]] — Filter/sort/search round-trip through URL; foreign params (matchId) preserved (antatlas-app `3602263`)
- 2026-06-07 — [[ATL-033-task-freshness-priority-thresholds|ATL-033]] — Doc-only: priority threshold rationale + recalibration trigger comment (antatlas-app `34f9c3d`)
- 2026-06-07 — [[ATL-034-story-freshness-event-state-log|ATL-034]] — Audit close: backend (DocFreshnessStateTransition + worker write) already in place; UI timeline split to [[ATL-045-story-freshness-timeline-ui|ATL-045]]
- 2026-06-07 — [[ATL-028-story-freshness-db-triage-state|ATL-028]] — Deep audit: original DoD was speculative; `useReviewState` writer had zero consumers. Deleted dead infra instead of building DB column for non-existent UI (antatlas-app `7b4fdf6`)

_(see [[DONE]] for full log)_

## Related registers

- [[INBOX]] — capture-first, triage weekly
- [[DONE]] — chronological shipped log
- [[RISKS]] — things that could go wrong
- [[RECURRING]] — weekly + monthly rituals
