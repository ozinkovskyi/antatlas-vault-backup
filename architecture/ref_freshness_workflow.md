---
name: AntAtlas Freshness Workflow — Staff-Eng Reference
description: How FreshnessScore is computed per document. Dual-track (FreshnessScore vs DocFreshnessState). All triggers, decision rules, weight model, audit trail, failure modes. File:line cited. Staff-Engineer review answers and rating included.
type: reference
originSessionId: 398379dd-bc08-44e2-bdc8-4ca75e89dc95
---
# AntAtlas Freshness Workflow — As-Built Reference

**Audience:** Future Claude sessions and humans investigating why a page shows a particular freshness badge. Companion to `project_freshness_decision_logic.md` (the **proposed** canonical algorithm). This doc is the **as-built** audit: what the code actually does at the time of writing.

---

## 1. End-to-end pipeline (one diagram)

```
git push  ──▶  GitHub webhook  ──▶  POST /api/v1/webhooks/github          [routes/github.ts:372]
                                            │
                                            ▼
                                   webhookQueue.add(PROCESS_PUSH_EVENT)   [routes/github.ts:518]
                                            │
                                            ▼
                                   processPushEvent                       [jobs/processPushEvent.ts]
                                   ├─ upsert RepoChangeEvent (commit row)
                                   ├─ update File.lastCommitDate per path
                                   └─ enqueue CLASSIFY_CHANGE
                                            │
                                            ▼
                                   classifyChange                         [jobs/classifyChange.ts]
                                   ├─ classifyPath → category + weight    [shared/utils/classifyPath.ts]
                                   ├─ upsert ChangedFileSignal
                                   ├─ if api  & isLikelySpecPath → EXTRACT_SPEC_DIFF
                                   └─ if doc  & event.repoId   → EXTRACT_DOC_IN_REPO_DIFF
                                            │
                                            ▼
                                   affectedPagesForCommit (join DocCodeRef)
                                            │
                                            ▼
                                   freshnessQueue.add(COMPUTE_FRESHNESS, {pageIds})
                                            │
                                            ▼
                                   computeFreshness                       [jobs/computeFreshness.ts:34-580]
                                   ├─ Track A:  scoreFromStaleDays(...)   → FreshnessScore row    (legacy)
                                   ├─ Track B:  decideFreshnessFromEvents → DocFreshnessState row (new)
                                   ├─ maybeCreateProposal (on transition)
                                   └─ enqueue drafter on → stale
                                            │
                                            ▼
                                   GET /api/v1/freshness/pages            [routes/freshness.ts:69-200]
                                            │  reads FreshnessScore.score (legacy)
                                            │  also returns DocFreshnessState.{state,reason} as fields
                                            ▼
                                   useFreshness → table badge color       [app/hooks/useFreshness.ts]
                                   scoreToStatus(item.score) → fresh|drifting|stale|dead
```

---

## 2. The two-track architecture (the load-bearing insight)

Two parallel freshness verdicts are computed in the same job and persisted to **different tables**. The dashboard renders one and silently ignores the other.

| Track | Table | Decision input | Decision rule | Surfaces on |
|---|---|---|---|---|
| **A — Legacy** | `freshness_scores.score` | `max(code, spec) − doc` in days | Bucket thresholds 7 / 30 / 90 | Dashboard badge color |
| **B — New** | `doc_freshness_states.state` | Match trust + relevant events + breaking spec signals + 30-day temporal gate | 4-filter chain (trust / category / semantic / temporal) | Returned by API as extra field; **not rendered on the table** |

**Where they diverge (real-world consequence):** A document can have `score = fresh` (legacy: pure calendar gap inside 7 days) while `state = drifting` or `stale` (new: detects a breaking endpoint removal that just landed). The dashboard's table shows green. This is by design today and not yet harmonized.

The author of `computeFreshness.ts` acknowledges this at lines 237–254 — they patched the `codeLastChangedAt` timestamp drift between tracks (now both use the most recent `RepoChangeEvent.authoredAt` when available), but the **rule-level divergence remains**: Track A buckets calendar days, Track B honors breaking spec semantics. Aligning timestamps does not align verdicts.

---

## 3. Triggers — every place that enqueues `COMPUTE_FRESHNESS`

| Caller | Targeted (`pageIds`) | Notes |
|---|---|---|
| `jobs/linkDocsToCode.ts:288` | No — org-wide | End of link phase in the sync chain |
| `jobs/processWebhook.ts:113` | Yes — union of affected pages | PR / issue webhook |
| `jobs/processPushEvent.ts:166` | Yes — `affectedPageIds` | GitHub push webhook |
| `jobs/backfillRepoChangeEvents.ts` | Yes — pages touched by backfilled events | After repo backfill |
| `routes/freshness.ts:881` (`POST /freshness/refresh`) | No — org-wide, delayed 60s | User-initiated refresh button |
| `routes/freshness.ts:926` (`POST /freshness/pages/:id/mark-updated`) | Yes — `[page.id]` | User attests doc is updated |
| `routes/matches.ts:356` (`POST /matches/:id/confirm-match`) | Yes — matched pages | Reviewer confirms a doc↔code match |
| `routes/settings.ts:445` (`PUT /settings`) | No — org-wide | Freshness config changed |

Org-wide computes stamp `confluence_connections.syncStage='done'` on success. Targeted computes do **not** (`computeFreshness.ts:45, :572`) — unless caller sets `advanceSyncStage`.

There is **no plain BullMQ-only trigger**. Without one of the callers above, a stored event will not be reflected in `FreshnessScore` even if it is persisted in `repo_change_events`.

---

## 4. Decision logic — side by side

### 4a. Track A (legacy) — `computeFreshness.ts:354-364`

```ts
staleDays = computeStaleDays(lastRelevantChangeAt, docLastUpdatedAt)   // shared/utils/dates.ts:6
score     = scoreFromStaleDays(staleDays)                              // shared/utils/dates.ts:18
```

```ts
FRESH_MAX_DAYS    = 7
DRIFTING_MAX_DAYS = 30
STALE_MAX_DAYS    = 90    // > 90 → "dead"
```

Pure calendar gap. **No semantic awareness.** A breaking spec change does not influence this score.

### 4b. Track B (new) — `shared/matching/decideFreshnessFromEvents.ts:67-215`

```
Filter 1 — Trust:    match.status ∈ {auto_linked, confirmed} else → unknown
Filter 2 — Category: caller pre-filters events by weight ≥ RELEVANCE_THRESHOLD (0.4)
Filter 3 — Semantic: any breaking SpecChangeSignal → stale (immediate)
Filter 4 — Temporal: daysBehind ≤ DRIFTING_MAX_DAYS (30) → drifting; else → stale
```

Evergreen short-circuit (`evergreen=true` on DocSource) keeps state `fresh` unless Filter 3 fires.

### 4c. The two-table drift fix (`computeFreshness.ts:237-254`)

Comment summary: "two tables, one job, drifting outputs". The fix prefers `relevantEvents[0].authoredAt` over `File.lastCommitDate` when events exist (`:255-257`). This aligns the **input timestamp** to both tracks. It does **not** align the **decision rules**.

---

## 5. Weight model

### Category weights — `shared/constants.ts:69-77` (`CATEGORY_WEIGHTS`)

| Category | Weight | Path patterns (from `shared/utils/classifyPath.ts:23-75`) |
|---|---|---|
| `api` | 1.0 | `routes/`, `handlers/`, `controllers/`, `endpoints/`, `openapi.*.{yaml,json}`, `swagger.*`, `asyncapi.*` |
| `schema` | 0.9 | `schema.prisma`, `*.graphql`, `*.proto`, `migrations/` |
| `doc` | 0.6 | `*.md`, `*.mdx`, `*.rst`, `docs/`, `README*`, `CHANGELOG*` |
| `other` | 0.5 | uncategorized |
| `config` | 0.4 | `*.config.{ts,js,json}`, `Dockerfile`, `docker-compose.*`, `tsconfig*`, `package.json`, lockfiles |
| `infra` | 0.3 | `terraform/`, `k8s/`, `helm/`, `charts/`, `.github/workflows/`, `Makefile` |
| `test` | 0.1 | `*.test.*`, `*.spec.*`, `__tests__/`, `tests/`, `e2e/`, `cypress/`, `*_test.go` |

`RELEVANCE_THRESHOLD = 0.4` (`constants.ts:81`). Events with effective weight below this are stored for audit but ignored by `relevant_events`.

### Commit-kind multiplier — `shared/utils/commitKind.ts:151-164`

```ts
COMMIT_KIND_MULTIPLIER = {
  feat: 1.0, fix: 1.0, perf: 1.0, revert: 1.0, other: 1.0,
  refactor: 0.5, chore: 0.5, style: 0.5, build: 0.5,
  ci: 0.5, docs: 0.5, test: 0.5,
}
```

**Effective weight = `categoryWeights[cat] × commitKindMultiplier(kind)`** (`computeFreshness.ts:223-232`).

**Operational consequence:** A `refactor:` commit on a `doc`-category file (0.6) yields effective `0.3` → **below 0.4 threshold → dropped from drift**. A `docs:` commit on an `api`-category file (1.0) yields `0.5` → just barely above. Authors who format breaking changes as `refactor:` or `docs:` can silently bypass drift detection.

### Breaking spec changes — `shared/constants.ts:92-98`

```
BREAKING_SPEC_CHANGES = {
  endpoint_removed,
  param_required_added,
  response_shape_changed,
  auth_requirement_changed,
  schema_field_type_changed,
}
```

Filter 3 fires on any one. `endpoint_added`, `param_added (optional)`, `schema_field_added`, `param_removed (optional)` are recorded but non-breaking.

### Spec-diff gate — `jobs/classifyChange.ts:72-77`

`extractSpecDiff` only enqueues when `category === "api"` AND `isLikelySpecPath(path)` returns true. `isLikelySpecPath` (`parsers/openapi.ts:32-38`) matches `openapi.*.{ya?ml,json}`, `swagger.*`, `asyncapi.*` — **explicit spec files only**. Express/Fastify route files (`routes/foo.ts`) are classified `api=1.0` but **never produce a `SpecChange`**. The system has no code-introspection for routes; it requires a committed spec to detect contract changes.

---

## 6. Audit trail — where the "why" lives

| Surface | Table / Column | When written |
|---|---|---|
| Why a page was skipped | `freshness_skip_events.reason` | Every skip; reasons include `NO_TRUSTED_MATCH`, `NO_DOC_SOURCE`, `NO_RELEVANT_EVENTS`, `NO_TRANSITION`, `DEDUP_OPEN_PROPOSAL`, `MATCH_UNTRUSTED_MID_COMPUTE` |
| Why state is what it is | `doc_freshness_states.reason` (human string) + `evidenceEventIds[]` + `evidenceSignalIds[]` | Every Track B persistence (`computeFreshness.ts:307-313`) |
| LLM-summarized "this is stale because..." | `freshness_scores.changeSummary` | Only when score ∈ {`stale`, `dead`} and `produceSummary` succeeds (`computeFreshness.ts:384-436`) |
| Sync chain progress | `confluence_connections.syncStage` | Set to `done` only by org-wide computes |
| Proposal lineage | `doc_update_proposals.{triggeringState, relatedEventIds, draftSignalIds, draftEventIds}` | On proposal create / drafter run |

No other table captures freshness "why". The combination of `doc_freshness_states.reason` + `evidence*Ids` + `freshness_skip_events.reason` is the full audit story.

---

## 7. Failure modes

| Symptom | Cause | Where to look |
|---|---|---|
| Page silently shows `fresh` despite recent breaking change | Track A buckets calendar gap < 7d. Track B might say `drifting`/`stale` but dashboard does not render Track B. | `freshness_scores` vs `doc_freshness_states` for the page |
| Page silently disappears from table | `NO_TRUSTED_MATCH` skip: match status not in `auto_linked`/`confirmed`, or repo FK got nulled. Row in `freshness_scores` is **deleted** (`computeFreshness.ts:330`). | `freshness_skip_events WHERE reason='NO_TRUSTED_MATCH'` |
| Push happened, queue stayed empty | No webhook delivery to local API (no tunnel) OR `RepoChangeEvent` did not enqueue because `RepoChangeEvent.parentSha` missing | `bull:webhook-processing:*` queue lengths, `repo_change_events` for the SHA |
| Refactor commit not flagged as drift | `commit_kind_multiplier(refactor) = 0.5`, dropping effective weight below 0.4 for `doc`/`other` categories | `changed_file_signals.weight` vs `RELEVANCE_THRESHOLD` |
| Express route change made breaking, no proposal | `extractSpecDiff` only runs on spec files; route files do not produce `SpecChange` rows | `classifyChange.ts:72-77` gate, `spec_change_signals` empty |
| Duplicate-looking proposals not created | Open proposal already exists → `DEDUP_OPEN_PROPOSAL` skip. Score is **still updated** (delete + re-create at `:438-455` runs regardless). | `doc_update_proposals WHERE status='open' AND matchId=...` |
| Stale → stale re-compute does not re-draft | Drafter only fires on **transitions to** `stale` AND a NEW proposal (`computeFreshness.ts:522`). Re-computing stale produces no draft. | Check `doc_update_proposals.draftedAt` |
| `extractSpecDiff` throws | Error logged inside `runWithOrgLock`; not surfaced to caller. Resulting `breakingSpecSignals=[]` → Track B falls through to Filter 4 (temporal). | Worker logs, no DB symptom |
| Repo deleted between match creation and compute | `match.repoId` is nulled; `hasTarget=false` (`:158`). Match treated as untrusted; FreshnessScore row deleted. Avoids fabricating "fresh" with null inputs. | Code comment at `computeFreshness.ts:159-168` |
| Two computes race on same page | Org-wide computes serialize via `runWithOrgLock(DOC_PIPELINE_SCOPE)`. Targeted computes **do not** hold the lock; last-write-wins on `freshness_scores` row. | No DB symptom; can produce surprising flip-flops under heavy webhook load |

---

## 8. API + UI rendering specifics

`GET /api/v1/freshness/pages` (`routes/freshness.ts:69-200`):

- Query params: `score`, `spaceKey`, `page`, `pageSize`, `sortBy ∈ {staleDays, computedAt}`, `order`.
- Response item includes: `score` (Track A), `state`, `reason` (Track B), `staleDays`, `codeLastChangedAt`, `docLastUpdatedAt`, `transitionedAt`, `matchId`, `matchStatus`, `matchConfidence`, `triggerSummary` (server one-liner), `topEvidence[]` (events + signals).
- Pagination: `prisma.freshnessScore.findMany` at line 151; serializes `score` directly at line 401.

`useFreshness.ts:~92-108` (frontend): `scoreToStatus(item.score)` is what powers the badge color. `state` and `reason` are present in the response object but not rendered on the table. The detail panel (`GET /api/v1/freshness/pages/:id`) returns full evidence; the summary table does not highlight Track A/B divergence anywhere.

---

## 9. Staff-Engineer Pass-2 — answers

1. **What would immediately create trust?** — A row in the table whose tooltip names both tracks side-by-side ("Score: fresh; State: drifting — because breaking endpoint X was removed in commit Y"). Today the divergence is invisible; surfacing it would prove the system actually sees what it claims to see (`routes/freshness.ts:402-403` returns the field; the UI just does not render it).

2. **What would immediately create distrust?** — Pushing a `refactor:` commit that removes an endpoint in a real spec file and watching the page stay green. The bucket-only Track A plus the `0.5×` refactor multiplier (`commitKind.ts:151-164`) means a commit can be both genuinely breaking and silently below threshold within a 7-day calendar window. A Staff Eng who runs that probe will close the tab.

3. **Which parts feel technically strong?** — Track B (`decideFreshnessFromEvents.ts:67-215`) is well-factored, idempotent, evidence-emitting, and has clear filter semantics. The audit-trail trio (`doc_freshness_states.reason`, `evidence*Ids`, `freshness_skip_events.reason`) gives a real investigator the data they need.

4. **Which parts feel superficial or weak?** — Track A is a calendar bucket masquerading as a quality signal. It does not honor breaking semantics, it does not honor commit kind, and it is the only thing the dashboard renders. Two systems were built; the wrong one is shown to users.

5. **Where can false positives appear?** — `commitKindMultiplier` × low-base-weight categories. A `docs:`-prefixed commit touching a `doc`-category file becomes `0.6 × 0.5 = 0.3`, dropped at `RELEVANCE_THRESHOLD = 0.4`. Anyone using `docs:` to update a doc that references an outdated endpoint can silently look fresh. Similarly, route-file changes never produce `SpecChange` rows (`classifyChange.ts:72-77`), so non-spec-file API changes have no Track B breaking signal — only Track B Filter 4 (temporal), which the dashboard does not show anyway.

6. **Would I actually use this during weekly engineering work?** — No, not yet for trusting verdicts. Yes, exactly once, the day after an API migration, to scan a generated list of "pages that reference removed endpoints" — but that requires me to trust Filter 3 fires AND to see it surface on the table. Today I would have to query `doc_freshness_states` by hand.

7. **What evidence must be visible?** — The match status and score (so I know why this row exists at all), the specific changed file paths driving the latest drift, the commit headlines (`repo_change_events.commitHeadline`) and the breaking spec change type if any (`spec_change_signals.changeType` + `pointer`). The detail endpoint at `:975-1136` returns this; the table row does not.

8. **What is missing before this becomes truly useful?** — One change: render `DocFreshnessState.state` as the primary badge (use Track A as a fallback when Track B says `unknown`). Optionally: hover-card showing the diverging verdicts and which Filter fired. The data is already in the API response (`:402-403`); this is purely a frontend swap.

9. **Would this create real pilot value?** — Yes in a 4-week pilot, conditional on the above swap. Without it, a pilot would generate user feedback like "the green check is wrong" within week one and erode the brand. With it, the existing 4-filter chain plus audit trail is a credible v1 signal product.

---

## 10. Closing rating

I would give this **6/10** as a Staff-Engineer signal-quality tool today, and the single change that would push it to **8/10** is rendering `DocFreshnessState.state` (with `reason`) as the primary badge in the Freshness table instead of the legacy `FreshnessScore.score` bucket — the data is already in the API response, the new track honors breaking-change semantics, and the legacy track's calendar-bucket logic is the dominant source of false-negatives that a real reviewer will encounter on day one.
