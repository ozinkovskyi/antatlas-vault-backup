---
id: ATL-063
type: story
status: todo
priority: p2
area: eng
parent: ATL-005
created: 2026-06-08
updated: 2026-06-08
target: 2026-11-30
estimate: L
---

# ATL-063 — Chain coordination protocol v2 (per-side sync_jobs + ErrorPolicy + StateMachine)

## Why

**Source: 2026-06-08 Principal review after the cc_app incident** (commits `b4ab4dc` 4-layer hardening + earlier `ATL-053` story). The review surfaced an architectural mismatch that today's defenses bound but do not eliminate:

> **One `sync_jobs` row, two writers, no coordination protocol.** The Confluence-side chain (`ingestConfluence` → optional terminal) and the GitHub-side chain (`ingestRepos → extractDeps → buildArch → linkDocsToCode → computeFreshness`) write to the SAME `sync_jobs` row in parallel. There is no protocol for **who closes it** when both sides are done. Today's hack: declare `computeFreshness` the sole terminal writer via a CI lint guard (`scripts/lint-guards.sh` Guard 3). That works for two-side races; it does not survive a 3rd writer.

### Today's defenses (post `b4ab4dc`) bound the symptom

- `RefreshLifecycle.advance()` no-ops on terminal row + emits `onTerminalRace` event → no silent chain death
- `wrapWithLifecycle` distinguishes `IllegalTransitionError` from runtime failures → no blanket `failed` overwrites
- CI grep enforces: only `computeFreshness.ts` may call `finish(..., "done")` → convention encoded
- Regression tests pin the parallel-chain race semantics ("cc_app incident")

These are **invariant guards**, not an architecture. They survive the current 2-writer case. They do NOT survive:

1. **Multi-installation orgs** (enterprise — a customer connects 2 GitHub installations to one org → 2 parallel `ingestRepos` chains + 1 `ingestConfluence` chain = 3 writers on one row). Today's lint guard catches `finish("done")` collisions but the underlying race surface is wider.
2. **New chain hops added later** (e.g. a `drafter` post-`computeFreshness` step that runs Anthropic calls). The "computeFreshness is the last hop" convention becomes wrong; lint guard needs hand-edits to match every refactor.
3. **`wrapWithLifecycle` still blanket-stamps `"failed"`** on uncaught runtime errors. A transient network error in `extractDependencies` (say, a 503 from GitHub) terminates the row, the next BullMQ retry hits a terminal row, the retry silently no-ops. The reaper sweeps eventually but the user sees nothing for 5 minutes.
4. **`Stage` is just `Set<Stage>` constants** in `packages/shared/src/refresh/RefreshLifecycle.ts:33`. Illegal transitions (`advance("done")`) are caught at runtime via `IllegalTransitionError`, not at compile time. A future AI-generated handler will violate this convention and the lint guard won't catch it.

### Why now (filing the story, not implementing)

Today's bound is **defensive-correct** for the 1-installation / 2-chain case we ship. The architectural cleanup pays compounding interest:

- **Customer demos before WebSummit** (Nov 2026): a single `Refresh hangs` incident on a live call kills credibility. Today's reaper bounds blast radius to ~6 min; that's an eternity on Zoom.
- **First enterprise contract** (Y3 raise target): multi-installation org. Today's code is undefined-behavior territory.
- **6 months of additional hops** (drafter, linker tier-2, summary regen): each new convention compounds the invariant maintenance cost.

**Pre-empt now by recording the design.** Implementation lands post-WebSummit (target Q1 2027) unless a customer ask forces it sooner.

## Definition of Done

- [ ] **ADR-007** documents the protocol: per-side `sync_jobs` rows + composite `RefreshAggregate` derived state, ErrorPolicy interface, typed `ChainStage` state machine, multi-installation semantics (task `adr-chain-coordination-v2` — created when story activates; ID assigned then)
- [ ] **Schema split**: one `sync_jobs` row per (orgId, scope, sourceId). `scope` becomes `"confluence" | "github_installation" | "<future>"` instead of just `"org"`. New `RefreshAggregate` row groups them by `refreshTriggerId`. (task `schema-per-side-rows` — created when story activates)
- [ ] **ErrorPolicy interface**: each worker handler declares `policy: { transient: ErrorMatcher[], lifecycleFailure: ErrorMatcher[], default: "transient" | "permanent" }`. `wrapWithLifecycle` consults the policy before writing to `sync_jobs.status`. (task `error-policy-interface` — created when story activates)
- [ ] **ChainStage state machine**: TypeScript-level `Stage.canTransitionTo(other)` API replaces `Set<Stage>` constants. Illegal transitions caught at compile time, not runtime. (task `chain-stage-state-machine` — created when story activates)
- [ ] **Multi-installation tests**: 3-writer race test (2 GitHub installations + 1 Confluence) passes without `onTerminalRace` warnings or premature closure
- [ ] **Backward-compat shim**: existing `RefreshLifecycle` surface preserved during migration; CI lint Guard 3 retired only after the state machine + per-side rows are live
- [ ] **No regression** in today's behavior under single-installation orgs

## Notes

- **Hard prerequisite:** [[ATL-053-story-refresh-lifecycle-aggregate]] (shipped 2026-06-08). This story refactors what ATL-053 built.
- **Order matters.** ADR-007 first; then state machine (compile-time net before runtime refactor); then ErrorPolicy (per-handler additive); then schema split (destructive migration — dedicated session per [[feedback_schema_migration_discipline]]); then enterprise multi-installation testing.
- **Out of scope:**
  - SSE/WebSocket for chain progress (separate concern — polling architecture)
  - Replace BullMQ with custom queue (not warranted at current scale)
  - Cross-region chain coordination ([[ATL-059-story-multi-region-refresh-readiness]] — separate story under same epic)
  - Distributed tracing for chain hops (observability follow-up; nice-to-have not load-bearing)
- **Trigger to pull this story forward:** any of (a) first enterprise contract with multi-installation requirement, (b) a 2nd `Refresh hangs` incident with a different root cause, (c) drafter or any post-`computeFreshness` hop is added.
- **Trigger to defer this story further:** product roadmap pivots away from `Refresh`-centric UX (e.g. webhook-only push model that makes refresh chains rare). Unlikely but possible.

## Linked

- Parent epic: [[ATL-005-epic-raise-websummit]]
- Hard predecessor: [[ATL-053-story-refresh-lifecycle-aggregate]] (shipped 2026-06-08)
- Companion architectural story: [[ATL-059-story-multi-region-refresh-readiness]] (multi-region — different concern, same epic, often touched together)
- Source incident: 2026-06-08 cc_app refresh chain silent kill — root cause `ingestConfluence:407` premature `finish("done")`. Bounded by commit `b4ab4dc` (4-layer hardening); architectural cleanup deferred to this story.
- Source rules: [[feedback_async_job_correctness]] · [[feedback_schema_migration_discipline]] · [[feedback_multi_tenancy_invariants]] · [[feedback_observability_baseline]]
