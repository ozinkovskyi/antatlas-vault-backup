# Backlog — AntAtlas

Single source of truth for what's being worked, what's next, and what's blocked.
Synced with [[project_roadmap_to_paid_2026_06|roadmap]] (5 phases, 22 weeks, target ≥5 paid by WebSummit Nov 2026).

## How this works

- **Hierarchy** (2026-06-08 reorg + same-day `done/` refinement — active backlog shows only live work):
  ```
  items/
  ├── ATL-001-epic-pre-flight/                  ← active epic
  │   ├── ATL-001-epic-pre-flight.md
  │   ├── ATL-006-story-phase-c-ein-bank-stripe/ ← active story
  │   │   ├── ATL-006-story-phase-c-ein-bank-stripe.md
  │   │   ├── ATL-050-task-ein-receive-from-atlas.md
  │   │   └── done/                              ← done tasks under an active story
  │   ├── done/                                  ← done stories under an active epic
  │   │   ├── ATL-007-story-oauth-callbacks/    (story-dir moved here in full)
  │   │   ├── ATL-014-story-api-observability/
  │   │   └── ...
  │   └── ...
  ├── ATL-002-epic-first-contact/                ← future epics (still todo)
  └── archive/                                    ← fully-done EPICS (whole-phase close)
  ```
  - **Epic** = directory containing story-dirs + an `ATL-NNN-epic-<slug>.md` file.
  - **Story** = directory containing task files + an `ATL-NNN-story-<slug>.md` file.
  - **Task** = leaf file inside its parent story dir (or directly inside an epic dir if no story makes sense).
  - **Two-tier archival** — `done/` for child-level cleanup within an active parent; `archive/` only at top level for whole-epic close. Keeps active dir listings showing only live work.
- **Status lives in frontmatter** (`status: todo | in-progress | blocked | done | cancelled`) AND mirrored on disk by location (done → moved to `done/` at the appropriate level).
- **Cascade close + move**: when a task is `done` → mv to `<story-dir>/done/`. When all tasks under a story are done → close + mv story to `<epic-dir>/done/`. When all stories under an epic are done → mv epic to top-level `archive/`. `standup_data.sh` + `backlog_audit.sh` surface cascade candidates automatically and exclude both `archive/` AND `done/` from scans.
- **Wikilinks** resolve by basename across the tree — `[[ATL-014-story-api-observability]]` finds the file regardless of how deep it's nested. Short form `[[ATL-014]]` also works as long as the prefix is unique.
- **Sprints**: one file per phase under `sprints/current/`, rotated to `sprints/past/` on exit. One sprint = one roadmap phase. Current: [[pre-flight-2026-06-01_2026-06-21]].
- **Numbering**: `ATL-NNN`, monotonic, never reused. Next ID: **ATL-079**.
- **Priority**: `p0` (drop everything) · `p1` (this week) · `p2` (this month) · `p3` (eventually).
- **Area**: `eng` · `product` · `gtm` · `legal` · `ops` · `fundraising`.
- **WIP limit**: ≤3 stories `in-progress` at once (epics don't count). If at limit, finish or pause one first.
- **New work?** Either drop in [[INBOX]] (triage later) or create the file inside the right epic/story dir. Always link from this dashboard.

## Active Epic (phase)

🟢 **[[ATL-001-epic-pre-flight|ATL-001: Pre-flight]]** — Jun 1-21, 2026 (current). Exit gate: legal entity formed · OAuth wired · API observable · engine redesign closeout · ICP list of 30 staged.

Upcoming: [[ATL-002-epic-first-contact|ATL-002 First Contact]] (Jun 22 - Jul 12) → [[ATL-003-epic-pilot-run|ATL-003 Pilot Run]] (Jul 13 - Sep 6) → [[ATL-004-epic-convert|ATL-004 Convert]] (Sep 7-27) → [[ATL-005-epic-raise-websummit|ATL-005 Raise + WebSummit]] (Sep 28 - Nov 10).

## In Progress

_(WIP limit: 3 stories+tasks, epics excluded — currently at limit)_

| ID | Title | Area | Priority | Status |
|---|---|---|---|---|
| [[ATL-073-story-wedge-reframing-ai-bill\|ATL-073]] | **🔥 Wedge re-framing: AI-bill-economics (must ship before Jun 22)** | gtm | **p0** | in-progress (created 2026-06-18, target Jun 21) |
| [[ATL-010-story-icp-prospect-list\|ATL-010]] | ICP list 50 **RETARGETED** → Head of AI Engineering / Staff (AI tooling) + AI-spend columns | gtm | **p0** | in-progress (created 2026-06-07, retargeted 2026-06-18, target Jun 20) |
| [[ATL-006-story-phase-c-ein-bank-stripe\|ATL-006]] | Phase C — EIN + Mercury + Stripe (story) | legal | p1 | in-progress (EIN ETA Jul 1-10, Atlas-managed — passive wait) |
| [[ATL-050-task-ein-receive-from-atlas\|ATL-050]] | └─ Receive EIN from IRS via Stripe Atlas | legal | p1 | in-progress (waiting — task, doesn't count toward WIP) |

## Up Next (this week — sprint scope)

Pre-flight focus — see [[pre-flight-2026-06-01_2026-06-21]] for full sprint plan.

| ID | Title | Area | Priority |
|---|---|---|---|
| [[ATL-074-story-doc-schema-authority\|ATL-074]] | Doc schema authority (ADR + MVP fields spec; implementation defers to Phase 2) | eng/product | p1 |

## Stretch / at-risk this sprint

MCP stack — ambitious for 13 remaining days. Likely candidate for slip into [[ATL-002-epic-first-contact|ATL-002]] at mid-sprint review.

| ID | Title | Priority |
|---|---|---|
| [[ATL-067-story-mcp-token-savings-measurement\|ATL-067]] | Empirical token-savings measurement (pilot pitch anchor) | p1 |
| [[ATL-068-story-mcp-pg-read-replica-prep\|ATL-068]] | PG read-replica routing prep for `packages/mcp` | p2 |
| [[ATL-011-story-sales-partner-pipeline\|ATL-011]] | Sales partner pipeline | p2 |

## Next sprint candidates (ATL-002 First Contact)

| ID | Title | Area | Priority |
|---|---|---|---|
| [[ATL-008-story-engine-redesign-b1-b2\|ATL-008]] | Confluence auto-subscribe webhooks + per-org secret | eng | p3 |

## Pilot Run prerequisites (must ship by Jul 12 — ATL-003 epic prep)

Surfaced 2026-06-19 by pilot architecture review (new Day 28 success metric per [[ATL-073-story-wedge-reframing-ai-bill]] = renewal-memo-shaped artifact). Without these, Pilot Run cohort 1 cannot validate the AI-bill-economics wedge.

| ID | Title | Area | Priority | Target |
|---|---|---|---|---|
| [[ATL-075-story-ai-spend-baseline-capture\|ATL-075]] | Customer AI-spend baseline capture (Option A manual + Option C MCP telemetry) | eng/product | p0 | Jul 12 |
| [[ATL-076-story-before-after-ai-spend-dashboard\|ATL-076]] | Before/after AI-spend dashboard (the renewal-memo artifact) | eng/product | p0 | Jul 12 |
| [[ATL-077-story-drift-caught-correlation\|ATL-077]] | "Drift caught before agent hit" correlation + event surfacing | eng/product | p1 | Jul 19 |
| [[ATL-078-story-pilot-operational-playbook\|ATL-078]] | Pilot operational playbook + daily check-in templates (founder ops discipline) | gtm/ops | p0 | Jul 11 |

## Future epics (ATL-003+)

| ID | Title | Area | Priority | Epic |
|---|---|---|---|---|
| [[ATL-012-story-sept-sla-gate-decision\|ATL-012]] | Sept 1 SLA gate decision — Path A/B/C | gtm | p2 | ATL-003 |
| [[ATL-013-story-llm-cost-audit\|ATL-013]] | LLM cost audit — actuals vs cost-model | eng/gtm | p2 | ATL-003 |
| [[ATL-059-story-multi-region-refresh-readiness\|ATL-059]] | Multi-region refresh chain readiness (3 tasks ATL-060…062) | eng | p3 | ATL-005 |
| [[ATL-063-story-chain-coordination-protocol-v2\|ATL-063]] | Chain coordination protocol v2 — per-side `sync_jobs` + ErrorPolicy + StateMachine | eng | p2 | ATL-005 |
| [[ATL-071-story-rls-phase-1b-restrictive\|ATL-071]] | RLS Phase 1b — RESTRICTIVE policies + ~50-file route/worker adoption (spawned from ATL-022) | eng | p2 | ATL-001 (post-pilot) |

## Blocked

| ID | Title | Blocker |
|---|---|---|
| [[ATL-051-task-mercury-open\|ATL-051]] | Open Mercury business banking | Waiting on EIN ([[ATL-050-task-ein-receive-from-atlas\|ATL-050]]) |
| [[ATL-052-task-stripe-activate-live\|ATL-052]] | Activate Stripe live | Waiting on Mercury ([[ATL-051-task-mercury-open\|ATL-051]]) |

## Recently Done

- 2026-06-09 — **[[ATL-072-story-mcp-jsonrpc-adapter|ATL-072]]** — MCP JSON-RPC over Streamable HTTP adapter. Discovered when [[ATL-043-story-mcp-self-dogfood|ATL-043]] dogfood verify hit `HTTP 404` from Claude Code. `POST /mcp` was the 503 stub deferred from [[ATL-019-story-mcp-core-tools|ATL-019]]. Wired `@modelcontextprotocol/sdk` `StreamableHTTPServerTransport` (stateless mode) + new `lib/mcpServerFactory.ts` registering the 3 v1 tools — each callback preserves the REST pipeline (rate-limit → tool → cache metrics → usage event → envelope). `CallToolResult` carries `structuredContent` + `content[0].text` + `_meta` (ATL-064 envelope into MCP's metadata slot). 8 integration tests + real-wire curl verify. **Bonus catch:** pre-existing SQL column-naming bug in `searchDocs.ts` `$queryRaw` (used snake_case `dfs.org_id` but Prisma only maps tables, columns stay camelCase requiring `"orgId"` quotes) — fixed inline since dogfood blocked on it. Latent because all existing tool tests mock `$queryRaw`. Full mcp suite 135/135 (baseline 127 + 8 new). Unblocks ATL-043 + every customer pilot.
- 2026-06-09 — **[[ATL-069-story-mcp-load-test-harness|ATL-069]]** — MCP load-test harness (Session 9 close). Pre-pilot verification of 3 scaling claims (500 SSE/pod, 60-80% cache hit, 1000 req/hr). 3 commits: `/healthz` metrics instrumentation (5 new tests) + `packages/mcp/load-test/` harness (3 k6 scripts + idempotent seed + Zipf query fixture + runner) + `docs/mcp/load-test.md` deep guide. Design doc capacity-planning numbers now marked **Projected** with `Last measured: —` line per row. Deferred (NOT story-blocking): actually running `pnpm load-test` + flipping projection markers (user-action ~30min); nightly cron + Slack alerts (no CI infra). Targets today's 503-stub `/mcp/sse` — measures Fastify connection-handling capacity; survives real SSE-transport upgrade unchanged.
- 2026-06-09 — **[[ATL-066-story-mcp-customer-rule-artifacts|ATL-066]]** — Customer AI client rule artifacts (Session 8 close). 4 paste-ready markdown bundles (`docs/mcp/clients/{cursor,claude-code,cline,windsurf}.md`) + canonical `BEHAVIORAL_CONTRACT.md` + `mcpClientSnippets.ts` shared data + `TokenCreatedDialog` 4-tab carousel (Radix Tabs — `onMouseDown` not `onClick`) + `/dashboard/docs/mcp` page. Bridges MCP-as-protocol → MCP-as-customer-value. 18 new tests. Deferred (NOT story-blocking): Loom demo (user-action) · 7-day dogfood ([[ATL-043-story-mcp-self-dogfood|ATL-043]] Session 10) · navigator landing section · docs.antatlas.dev hosting.
- 2026-06-08 — **[[ATL-053-story-refresh-lifecycle-aggregate|ATL-053]] STORY CASCADE-CLOSED** — RefreshLifecycle aggregate. All 5 child tasks (054 ADR-002 design + 055 module + 056 API-route migration + 057 worker-writer migration + 058 schema contraction) done same day. Single source of truth for refresh chain state is now `sync_jobs` row; the 8 denormalised `ConfluenceConnection.sync*` chain-state columns dropped via `20260608170000_drop_confluence_sync_state`; `reapStuckSyncs` collapsed to a no-op stub and `runReaperLoop` now calls `RefreshLifecycle.reconcile()`. `runWithOrgLock.onDropped` widened to scope-agnostic (any chain-row carrying job → `refreshLifecycle.finish("dropped", reason)`). Worker chain-hops forward `parentSyncJobId` end-to-end; `wrapWithLifecycle` wraps `ingestConfluence` + `linkDocsToCode` + `computeFreshness`. `/api/v1/confluence/status` projects `ChainStatus` into the legacy wire-shape (`syncErrorSummary`/`syncDroppedAt`/`syncDroppedReason` null — UI degrades via `stage='dropped'`). 2026-06-08's 4-disagreeing-sources-of-truth fragmentation is now architecturally impossible; the watchdog (`runReaperLoop` at 60s/5min) retained as defence-in-depth. Tests: shared 800/1 pre-existing · api 664/0 · worker 875/1 pre-existing. Pre-pilot architectural hardening ✅.
- 2026-06-08 — **[[ATL-016-story-zod-schema-scaffolding|ATL-016]]** — Zod Schemas at Top-3 Boundaries. 16 job-payload schemas + 4 GitHub webhook schemas + Confluence webhook schema + Anthropic response schema (discriminated union on content-block type). Deleted `types/jobs.ts` — payload types now `z.infer<typeof S>`. `Schema.parse()` wired at 16 worker handlers + 4 webhook event handlers + Confluence webhook + Anthropic client. 47 schema unit tests; 667+868 consumer tests stay green. Anthropic drift → drafter abstain (no silent `""` writes). Pre-flight exit gate ✅.
- 2026-06-08 — **[[ATL-015-story-job-dedup-keys|ATL-015]]** — Job Dedup Keys. `deriveJobId` discriminated-union helper (19 job classes) + 37-callsite migration + 24h dedup retention + lock-busy `:retry${N}` interaction. Closes GitHub-retry / double-click / restart-mid-chain duplicate-job classes before pilot. 1535 tests stay green; Pre-flight exit gate ✅.
- 2026-06-08 — **[[ATL-014-story-api-observability|ATL-014]] STORY CASCADE-CLOSED** — API Observability. All 4 child tasks (046+047+048+049) done same day; producer + consumer halves shipped + structurally enforced at lint time; Pre-flight exit gate ✅.
- 2026-06-08 — [[ATL-049-task-handler-action-logs|ATL-049]] — 5 explicit action logs (org.create / repo.refresh / freshness.refresh / proposal.approve+dismiss / webhook.github.received). 667/667 api tests stay green.
- 2026-06-08 — [[ATL-048-task-eslint-no-console-guard|ATL-048]] — ESLint `no-console` + structural grep guards. Stood up the monorepo's first ESLint surface (flat config, ESLint 9 + typescript-eslint 8) with `no-console: error` scoped to lib code + overrides for tests/scripts/eval; added `scripts/lint-guards.sh` enforcing the 2 structural invariants deferred from ATL-046 + ATL-047 (no `queue.add(JOBS.…)` bypassing `enqueue()`; no bare `pino({…})` outside `lib/logger.ts`). Fixed 3 lib-code console call sites (audit.ts, opsAlerts.ts, scheduler.ts) — all redaction-bypassing. 3/3 negative cases fire correctly.
- 2026-06-08 — [[ATL-047-task-worker-payload-reader|ATL-047]] — Worker `sharedLogger`. Built `packages/worker/src/lib/logger.ts` (`baseLogger` memoised per name + `sharedLogger(name, job)` binding `{jobId, orgId, parentRequestId}`); migrated all 24 worker files (14 job processors get function-scope shadow; 10 non-job files get file-level swap). Bonus: every worker logger now inherits `REDACT_PATHS` from `@antatlas/shared`, closing a quiet redaction-miss surface. 868/868 tests.
- 2026-06-08 — [[ATL-046-task-add-parent-request-id-callsites|ATL-046]] — `enqueue()` boundary wrapper for BullMQ. Shipped `packages/shared/src/queue/enqueue.ts` + 10-case tests + 37-site migration across api+worker (originally scoped 16; Principal review absorbed 3 already-wrapped + 18 worker re-enqueue sites). `withParentRequestId` deleted. End-to-end inbound trace verified live; outbound contract covered by 10+667+853 tests.
- 2026-06-08 — (reorg) — Backlog restructured into epic > story > task hierarchy. `items/{todo,in-progress,done}/` flat-status split (2026-06-07 + 2026-06-08) replaced by `items/ATL-NNN-epic-<slug>/ATL-NNN-story-<slug>/ATL-NNN-task-<slug>.md`. Status lives in frontmatter only. `standup_data.sh` walks recursively. Cascade close: tasks-done → story-done → epic-done (epic dir moves to `archive/`). ATL-014 atomized into 4 tasks (046-049); ATL-006 into 3 tasks (050-052). Convention captured in [[feedback_backlog_system]].
- 2026-06-08 — [[ATL-009-story-engine-redesign-c1-c2-c3|ATL-009]] — Engine Redesign C.1/C.2/C.3 — AUDIT CLOSE. Already on main via `b251217` (migration squash) + `2980191` (Confluence fingerprint backfill) + `0589e1f` (retention reaper dry-run). Sibling [[ATL-008-story-engine-redesign-b1-b2|ATL-008]] demoted to p3 + re-parented under [[ATL-002-epic-first-contact|ATL-002]].
- 2026-06-07 — [[ATL-024-story-freshness-render-unknown-state|ATL-024]] — Render `unknown` freshness state (antatlas-app `1743f19`)
- 2026-06-07 — [[ATL-025-story-freshness-row-evidence|ATL-025]] — Per-row evidence subtitle (antatlas-app `9c1eec7`)
- 2026-06-07 — [[ATL-007-story-oauth-callbacks|ATL-007]] — OAuth callbacks shipped (E2E test split to [[ATL-044-task-oauth-e2e-test|ATL-044]])
- 2026-06-07 — [[ATL-044-task-oauth-e2e-test|ATL-044]] — OAuth E2E test landed (antatlas-api `ecdc4e8`)
- 2026-06-07 — [[ATL-037-story-obsidian-vault-backup-cron|ATL-037]] — Vault backup cron live (Risk-3 → Risk-1)

_(see [[DONE]] for full log)_

## Related registers

- [[INBOX]] — capture-first, triage weekly
- [[DONE]] — chronological shipped log
- [[RISKS]] — things that could go wrong
- [[RECURRING]] — weekly + monthly rituals
- [[pre-flight-2026-06-01_2026-06-21]] — current sprint
