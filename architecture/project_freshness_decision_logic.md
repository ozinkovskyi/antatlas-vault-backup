---
name: AntAtlas Freshness Decision Logic — Canonical Reference
description: Canonical decision rules for the proposed (2026-05-01) freshness algorithm. 4-filter chain (trust → category → semantic → temporal), category weights table, BREAKING_SET enumeration, match-score thresholds, proposal state machine, 4 worked examples, blind spots. Load this when implementing/modifying computeFreshness, linkDocsToCode, or any freshness-related code.
type: project
originSessionId: afc1ac88-d1a3-41b7-aff5-cc279864d96d
---
# AntAtlas Freshness Decision Logic

**Status:** Proposed 2026-05-01. Not yet implemented. This file is the canonical decision reference for Phase 1.4 implementation. Companion: `project_engine_redesign_diagrams.md` (architecture views + backlog).

**Why:** Current freshness is pure-date (`max(codeChange, specChange) > docUpdate`). It can't distinguish "endpoint removed" from "comment fixed" and offers no explainability beyond "47 days". The new algorithm is a chain of deterministic gates so every state has an auditable cause.

**How to apply:** Any code change that touches freshness scoring, match trust, category classification, breaking-change detection, or proposal creation MUST conform to the rules in this file. PRs that adjust weights, thresholds, or the BREAKING_SET must call out the change explicitly. Constants live in `packages/shared/src/constants.ts`.

---

## 1. The decision in one formula

For each `DocCodeMatch m`:

```
IF m.status NOT IN {auto_linked, confirmed}:
    state = unknown            ← Filter 1 fails: no trusted match
ELIF spec_breaks(m).any:
    state = stale              ← Filter 3: contract broken
ELIF relevant_events(m).empty:
    state = fresh              ← Filter 2: no meaningful changes
ELIF days(latest_event - m.docSource.lastUpdatedAt) ≤ 30:
    state = drifting           ← Filter 4: recent drift
ELSE:
    state = stale              ← Filter 4: drift accumulated
```

Where:
- `relevant_events(m)` = `RepoChangeEvent` joined to `ChangedFileSignal` where `weight ≥ 0.4`, scoped to `m.repoId/m.specId`, `authoredAt > m.docSource.lastUpdatedAt`.
- `spec_breaks(m)` = `SpecChangeSignal` where `specId = m.specId AND changeType ∈ BREAKING_SET`.

Persist on `DocFreshnessState`: `state`, `reason`, `evidenceEventIds[]`, `evidenceSignalIds[]`, `computedAt`.

---

## 2. The 4 filters (chain order matters)

| # | Filter | Asks | Failure mode |
|---|---|---|---|
| 1 | Trust | "Is the match strong enough to trust?" | → `unknown`, do not score |
| 2 | Category | "Is the changed file the kind that affects docs?" | event ignored |
| 3 | Semantic | "Did a contract actually break?" | → `stale` immediately |
| 4 | Temporal | "Has enough time / accumulation passed?" | drifting vs stale split |

**Conservative principle:** if any gate is uncertain, default to `unknown`/silence. Never bother humans with weak signals.

---

## 3. Category weights (canonical table)

| FileCategory | Weight | Path-glob examples |
|---|---|---|
| API | 1.0 | `routes/**`, `handlers/**`, `controllers/**`, files importing route registration |
| SCHEMA | 0.9 | `schema.prisma`, `*.graphql`, `migrations/**`, `proto/**` |
| DOC | 0.6 | `README.md`, `docs/**`, `*.md` outside `node_modules` |
| OTHER | 0.5 | uncategorized source code |
| CONFIG | 0.4 | `*.config.{ts,js}`, `Dockerfile`, `docker-compose.yml`, `package.json` |
| INFRA | 0.3 | `terraform/**`, `k8s/**`, `helm/**`, `.github/workflows/**` |
| TEST | 0.1 | `*.test.*`, `*.spec.*`, `__tests__/**`, `e2e/**`, `cypress/**` |

**Relevance threshold:** `0.4`. Events with weight `< 0.4` are persisted (for audit) but ignored by `relevant_events`.

**Phase-2 plan:** allow per-org overrides for both the path-globs and the weights via Settings UI.

---

## 4. Spec change classification

`SpecChangeSignal.changeType` values and which are breaking:

### BREAKING_SET (any one → state=stale immediately)
- `ENDPOINT_REMOVED`
- `PARAM_REQUIRED_ADDED`
- `RESPONSE_SHAPE_CHANGED`
- `AUTH_REQUIREMENT_CHANGED`
- `SCHEMA_FIELD_REMOVED` (when in a request body)
- `SCHEMA_FIELD_TYPE_CHANGED`

### NON_BREAKING_SET (recorded; contributes to drifting calculation)
- `ENDPOINT_ADDED`
- `PARAM_ADDED` (optional)
- `SCHEMA_FIELD_ADDED`
- `PARAM_REMOVED` (optional)

### Diffing tool
Use `oasdiff` or equivalent. Library produces operation-level deltas; we map to our enum and persist normalized (≤2KB) `before`/`after` fragments — never the raw spec.

---

## 5. Match trust gate (upstream of freshness)

The match itself decides whether Filter 1 passes. Computed in `linkDocsToCode`:

### Signal weights

| Signal type | Weight | Source |
|---|---|---|
| GitHub repo URL in doc text | 1.0 | regex |
| Explicit file path mention | 1.0 | regex |
| CODEOWNERS team match | 1.0 | regex + RepoCodeowner |
| Service name in title | 0.95 | regex + ServiceNode |
| Endpoint path mentioned | 0.95 | regex + Spec.summary |
| OperationId mentioned | 0.95 | regex + Spec.summary |
| Schema name mentioned | 0.6 | regex + Spec.summary |
| Manual override | 1.0 | human action |
| LLM semantic support | ≤ 0.7 (cap) | Claude, only when distinct deterministic repos < 2 |

### Score → status

| Score | No conflict | With conflict (gap < 15) | LLM-only |
|---|---|---|---|
| ≥ 70 | `auto_linked` | `needs_review` | `needs_review` (cannot auto) |
| 40–69 | `needs_review` | `needs_review` | `needs_review` |
| < 40 | `unmapped` | `unmapped` | `unmapped` |

### Trust-gate invariants
- LLM signals **cannot** auto-link a match. Period.
- Manual `confirmed`/`rejected` from a human cannot be downgraded by the system.
- Only `auto_linked` and `confirmed` matches are eligible for freshness scoring (Filter 1).

---

## 6. Proposal state machine

`DocUpdateProposal` is created on **transitions only**, not on every recompute.

| From | To | Action |
|---|---|---|
| fresh | drifting | create new proposal |
| fresh | stale | create new proposal |
| drifting | stale | create new proposal (escalation) |
| stale | drifting | no-op (already covered by open proposal) |
| any | fresh | close any open proposal for the match |
| any | unknown | no-op (don't disturb closed proposals) |

### Dedup invariant
At most **one** open proposal per `DocCodeMatch`. If an open one exists, escalation updates it; new transitions don't spawn duplicates.

### Optional Claude summary
For the human reviewer's benefit, `changeSummary` can be generated by Claude. Inputs allowed: doc title + commit message **headlines** (≤200 chars each). Inputs forbidden: file content, full commit bodies, spec content. Summary is a candidate explanation, never an authority.

---

## 7. Worked examples (regression fixtures)

These four cases must each remain stable through any algorithm change. Keep as integration tests.

### Example A — Breaking spec change → stale immediately
- Action: PR removes `POST /orders` from `openapi.yaml`.
- Filter 1: match `auto_linked` ✓
- Filter 2: `openapi.yaml` → API, weight 1.0 ✓
- Filter 3: `extractSpecDiff` produces `ENDPOINT_REMOVED` ∈ BREAKING_SET → **stale**
- Reason: `endpoint POST /orders removed in commit a1b2c3d (PR #842)`

### Example B — Non-breaking spec change → drifting
- Action: PR adds `POST /returns` to `openapi.yaml`.
- Filter 1: ✓; Filter 2: ✓; Filter 3: `ENDPOINT_ADDED` not in BREAKING_SET; Filter 4: event ≤ 30d → **drifting**
- Reason: `new endpoint POST /returns appeared, not yet documented`

### Example C — Code-only refactor in API file → drifting (eventually) or fresh
- Action: PR renames internal variable in `OrderService.ts`. Commit message: `refactor: rename`.
- Filter 1: ✓; Filter 2: weight 1.0 ✓; Filter 3: not a spec file, no spec diff; Filter 4: only this one event → drifting if recent, fresh if not enough accumulated.
- `lastCommitKind = refactor` is recorded but does NOT downweight in Phase 1. Phase 2 may add a kind-based downweight.

### Example D — Test-only change → fresh
- Action: PR adds `OrderService.test.ts`.
- Filter 2: TEST, weight 0.1 < 0.4 → **event ignored**.
- Audit: row created in `RepoChangeEvent` and `ChangedFileSignal` (weight stored). Freshness state remains **fresh**.

---

## 8. Blind spots (acknowledge, don't fake)

The algorithm cannot detect:

| What we miss | Why | Customer message |
|---|---|---|
| Behaviour-only change with stable contract | spec-diff sees no signal | "We track contracts, not implementation behaviour." |
| Cross-repo schema break (A's change breaks B's doc) | no cross-repo dependency tracking in Phase 1 | "Phase 2 (planned)." |
| Renamed concepts / terminology drift | needs NLP we don't trust as truth | "We rely on deterministic signals; semantic drift requires human review." |
| Doc describes feature that doesn't exist yet | we look code → doc, not doc → code | "We don't validate doc forward-promises." |
| Repos without OpenAPI / no spec | spec-diff cannot run; falls back to file-level signals only | "Best results when API surface has a spec." |
| Comment-only changes in API file | classified as API; weight 1.0 → counts toward drifting | accept false positive; mitigations: per-doc opt-out, kind-based downweight in Phase 2 |

These are documented as product limitations, not algorithm bugs. Surface them in a customer-facing "What AntAtlas does not detect" page.

---

## 9. Constants reference (one place, all numbers)

```ts
// packages/shared/src/constants.ts (proposed)

export const RELEVANCE_THRESHOLD = 0.4;          // Filter 2 cutoff
export const DRIFTING_MAX_DAYS   = 30;           // Filter 4 split point
// Filter 4 stale boundary = anything > DRIFTING_MAX_DAYS

export const CATEGORY_WEIGHTS = {
  API:    1.0,
  SCHEMA: 0.9,
  DOC:    0.6,
  OTHER:  0.5,
  CONFIG: 0.4,
  INFRA:  0.3,
  TEST:   0.1,
} as const;

export const MATCH_AUTO_LINKED_THRESHOLD = 70;
export const MATCH_NEEDS_REVIEW_THRESHOLD = 40;
export const MATCH_CONFLICT_GAP = 15;
export const MATCH_LLM_WEIGHT_CAP = 0.7;

export const BREAKING_SPEC_CHANGES = new Set<SpecChangeType>([
  "ENDPOINT_REMOVED",
  "PARAM_REQUIRED_ADDED",
  "RESPONSE_SHAPE_CHANGED",
  "AUTH_REQUIREMENT_CHANGED",
  "SCHEMA_FIELD_TYPE_CHANGED",
]);
```

Any change to these constants requires:
1. Reviewer sign-off in the PR description.
2. Update to this file.
3. Regression run on the 4 worked examples in §7.

---

## 10. Quick lookup index

- "What weight does a test file get?" → §3, TEST = 0.1
- "Does this spec change make a doc stale?" → §4 BREAKING_SET
- "Why is the doc state `unknown`?" → §2, Filter 1 (match not trusted)
- "When do we create a proposal?" → §6, transition table
- "Why didn't AntAtlas catch this drift?" → §8 blind spots
- "What number controls drifting vs stale?" → §9, `DRIFTING_MAX_DAYS = 30`
