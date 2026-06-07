---
name: AntAtlas Impact Feature (F3) — System Design (post review-trio refinement)
description: Canonical system design for the Impact / Suggest feature — drafter pipeline + diff view + Confluence write-back. Refined after a Staff + Principal + Skeptical-Design-Partner review identified body-to-LLM consent as a trust regression and several abstain paths as missing. Captures workflow, state machine, trust model, schema deltas, and the gated 2-stage rollout.
type: project
originSessionId: 8b09d8ae-04df-4882-9fc5-5a36b7112ac9
---
# AntAtlas Impact Feature (F3 — Suggest)

**Status:** Designed 2026-05-13 from the F3 sprint plan, refined by review-trio synthesis. **Decision: REFINE BEFORE PILOT.** Phase F3a (drafter + decision-support diff) ships once the four refinements below land; phase F3b (Confluence write-back) is eval-gated on real production data, not curated fixtures.

**Why this exists separately from `project_engine_redesign_diagrams.md`:** F3 is the first AntAtlas feature that meaningfully writes to a customer source-of-truth system and the first to send raw doc body to an LLM. Both are trust-boundary changes that need their own reference, not a footnote on the engine memo. Companion: `project_freshness_decision_logic.md` (the freshness primitives F3 reads from).

**How to apply:** Any change touching `DocUpdateProposal`, the Confluence client's write path, `claude.client.ts` prompts, or the drafter/write-back jobs MUST conform to the trust gates in §3 and the abstain path in §6. Adding a new outbound data class to Claude requires a new `OrganizationSettings` flag — not a reuse of `noLLMMode`.

---

## 1. Pitch loop position

```
F1 (Detect)        F2 (Explain)         F3 (Suggest)         ← this design
   │                  │                     │
   ▼                  ▼                     ▼
state transition  evidence panel       drafter + diff view
                  + caveat banner      + (eval-gated) Confluence draft write-back
```

F1+F2 substrate (shipped):
- `DocFreshnessState.state` + `evidenceEventIds[]` + `evidenceSignalIds[]`
- `DocFreshnessStateTransition` append-only log
- `DocUpdateProposal` row created on state transition; carries `relatedEventIds` + `changeSummary`
- `FreshnessEvidenceList` UI renders signals + commits with BREAKING pill + caveat banner for auto-linked <0.7

F3 adds: a drafted **proposed body** for stale docs, a diff view of current vs proposed, a user-driven Approve that writes a Confluence draft revision via `PUT /wiki/api/v2/pages/{id}` with `status="draft"`.

---

## 2. Trust gates (non-negotiable)

The review-trio review surfaced one regression that the original plan smuggled in. This is the gate matrix BEFORE any code:

| Outbound data class | Per-org consent | Default | Notes |
|---|---|---|---|
| Commit message headlines (≤200 chars) to Claude | `noLLMMode=false` | LLM on | Already in production for `SUMMARY_SYSTEM_PROMPT`. |
| Spec change `before`/`after` JSON fragments (≤2KB) to Claude | `noLLMMode=false` | LLM on | Already in production. |
| **Full Confluence page body to Claude** | **`docBodyToLLM=true`** AND `noLLMMode=false` | **OFF** | **NEW** — required for drafter. Distinct from `noLLMMode` (which governs lighter LLM use); a customer-visible setting in the Confluence connection card. |
| Draft body written to Confluence | OAuth scope `write:page:confluence` already in connection AND user-clicked Approve | OFF until F3b ships | Per-action consent (the click), not per-org consent. |

**Why `docBodyToLLM` cannot be folded into `noLLMMode`:** they govern materially different surfaces. The A3 audit (`antatlas-api/docs/audits/f1f2-llm-input-audit-2026-05.md`) found two pre-existing surfaces that already transmit body-equivalent content to Claude under `noLLMMode`:

| Surface | Body class | Volume | Today's gate |
|---|---|---|---|
| `linkDocsToCode` (F1) | doc body | 3000-char truncated snippet | `noLLMMode` |
| `generateDocs` (P3) | GitHub source (README + manifests) | per-file truncated to 5KB | `noLLMMode` |
| **F3 drafter (NEW)** | doc body | **up to 50KB** | **`docBodyToLLM`** + `noLLMMode` |

So `docBodyToLLM` is NOT "first-time consent for body transmission." It is **stricter consent on a larger-surface body-to-LLM transmission**. The new gate exists because:
- **Volume** — 50KB vs 3-5KB snippets is materially different exposure.
- **Coverage** — drafter transmits the entire relevant body, not a truncated head.
- **Value-prop semantic** — "AI rewrites your doc and writes a draft to Confluence" is a different consent ask than "AI helps us match docs to repos" — customers may reasonably opt into one and not the other.

We do NOT retroactively re-gate `linkDocsToCode` or `generateDocs` on `docBodyToLLM` (would be a behaviour regression on existing flows). The audit memo documents the precedent + the rationale.

**Storage gate:** `DocUpdateProposal.draftBody` (≤50KB writer-enforced) is allow-listed in `schemaForbiddenColumns.test.ts` with reviewer-signed reason. The cap is enforced at the writer (not the column), so a Prisma migration cannot widen it without code review.

---

## 3. Refined state machine

```
                         ┌─────────────────────────────────┐
                         │  DocFreshnessState transitions  │
                         │  (existing F1 surface)          │
                         └───────────────┬─────────────────┘
                                         │ → stale
                                         ▼
                         ┌─────────────────────────────────┐
                         │  maybeCreateProposal            │
                         │  (existing)                     │
                         │  → DocUpdateProposal(status=    │
                         │    "open", draftBody=NULL)      │
                         └───────────────┬─────────────────┘
                                         │
                                         │ enqueue generateDocUpdateDraft
                                         ▼
                         ┌─────────────────────────────────┐
                         │  generateDocUpdateDraft         │
                         │  (NEW, F3a)                     │
                         │                                 │
                         │  ABSTAIN GATE (any one → stop): │
                         │   • noLLMMode=true              │
                         │   • docBodyToLLM=false          │
                         │   • match score < 0.7           │
                         │   • DocSource.evergreen=true    │
                         │   • current body contains <ac:* │
                         │   • current body > 50KB         │
                         │   • org token budget exhausted  │
                         │                                 │
                         │  On abstain:                    │
                         │    draftBody=NULL               │
                         │    draftError="<reason>"        │
                         │    status stays "open"          │
                         │                                 │
                         │  On draft:                      │
                         │    LLM produces XHTML + Sources │
                         │    assertSourcesAreSubset(...)  │
                         │    persist draftBody, hash,     │
                         │    draftedAt, draftSignalIds[], │
                         │    draftEventIds[], draftModel  │
                         └───────────────┬─────────────────┘
                                         │
                                         │ user clicks Approve (F3b only)
                                         ▼
                         ┌─────────────────────────────────┐
                         │  POST /proposals/:id/approve    │
                         │  (NEW, F3b)                     │
                         │  • status: open → applying      │
                         │  • applyingAt = now()           │
                         │  • enqueue write-back job       │
                         └───────────────┬─────────────────┘
                                         │
                                         ▼
                         ┌─────────────────────────────────┐
                         │  writeProposalDraftToConfluence │
                         │  (NEW, F3b, eval-gated)         │
                         │                                 │
                         │  1. refetch page version        │
                         │  2. PUT /wiki/api/v2/pages/{id} │
                         │     status="draft"              │
                         │     version.number = N+1        │
                         │     version.message =           │
                         │       "Suggested by AntAtlas"   │
                         │  3. SourceFetchAudit row        │
                         │     (provider=confluence_write) │
                         │                                 │
                         │  Outcomes:                      │
                         │   200 → applied + draftLink     │
                         │   404 → superseded(target-del)  │
                         │   409 → refetch+retry once;     │
                         │         second 409: open +      │
                         │         applyError=version-     │
                         │         conflict                │
                         │   401/403 → open + auth-failed  │
                         │   5xx → BullMQ retry            │
                         └─────────────────────────────────┘
```

### Statuses (final)

| Status | Meaning | Set by | Cleared by |
|---|---|---|---|
| `open` | Drafter not yet run, or finished with abstain | maybeCreateProposal | drafter success (stays open until approve) |
| `dismissed` | Reviewer rejected, or auto-closed (P1.4b: doc returned to fresh) | dismiss route, computeFreshness auto-close | terminal |
| `applying` | Approve enqueued the write-back; drafter→Confluence path in flight | approve route | write-back job |
| `applied` | Confluence draft revision created successfully | write-back job | terminal |
| `superseded` | New breaking signal arrived after draft, OR Confluence page deleted mid-flight | drafter (new evidence), write-back (404) | terminal |

### Supersede rules (refined)

Original plan: supersede only on new BREAKING signals.
**Refined:** supersede on ANY of:
- New breaking signal lands (existing rule).
- Evidence id set changes by >50% (catches non-breaking but substantial drift).
- Draft is >14 days old AND any new transition has happened (stale-by-time safety net).

This closes the "30-day-old draft missing 5 added endpoints" gap from the Staff Engineer review.

---

## 4. Schema deltas

```prisma
enum DocProposalStatus {
  open
  dismissed
  applied          // F3b
  applying         // F3b
  superseded       // F3a (drafter) + F3b (write-back 404)
}

model DocUpdateProposal {
  // existing: id, orgId, matchId, docSourceId, triggeringState, status,
  //           changeSummary, relatedEventIds, dismissedReason, createdAt, updatedAt

  // F3a drafter columns
  draftBody         String?   // ≤50KB writer-enforced; allow-listed
  draftBodyHash     String?   // sha256 — for cheap change detection on the wire
  draftedAt         DateTime?
  draftSignalIds    String[]  @default([])
  draftEventIds     String[]  @default([])
  draftModel        String?   // "claude-sonnet-4-20250514"
  draftError        String?   // abstain reason: "macro-bearing", "oversized", "low-confidence", "evergreen", "no-consent", "budget-exhausted", "llm-failed", "invalid-output"

  // F3b write-back columns
  applyingAt        DateTime?
  appliedAt         DateTime?
  confluenceDraftLink  String?
  applyError        String?   // "target-deleted" | "version-conflict" | "auth-failed" | "rate-limited"
}

model OrganizationSettings {
  // existing: noLLMMode, etc.
  docBodyToLLM      Boolean   @default(false)   // F3a gate (NEW outbound data class consent)
  drafterTokenBudgetPerHour  Int @default(10000) // F3a per-org budget
}
```

**Allow-list entry** (`packages/shared/src/__tests__/schemaForbiddenColumns.test.ts`):
```ts
{ model: "DocUpdateProposal", column: "draftBody",
  reason: "F3a — AI-drafted proposed update body. XHTML storage format. Derived from "
        + "current page body (transmitted to Claude under explicit OrganizationSettings.docBodyToLLM "
        + "consent only) + evidence metadata. Cap 50KB enforced at writer; oversized pages abstain. "
        + "Cleared by 90-day post-close retention sweep." }
```

---

## 5. Critical files map (verified)

**Backend — packages/shared/prisma/**
- `schema.prisma` — DocUpdateProposal, DocProposalStatus, OrganizationSettings extensions
- `prisma/migrations/<ts>_proposal_drafter_columns/migration.sql` — single migration

**Backend — packages/shared/src/**
- `matching/docUpdateProposal.ts` — `maybeCreateProposal` unchanged
- `__tests__/schemaForbiddenColumns.test.ts` — allow-list entry

**Backend — packages/worker/src/jobs/**
- `computeFreshness.ts` — after `maybeCreateProposal` returns `created`, enqueue `GENERATE_DOC_UPDATE_DRAFT`
- **NEW** `generateDocUpdateDraft.ts` — drafter (with abstain gate)
- **NEW** `writeProposalDraftToConfluence.ts` — write-back (F3b only, behind `ENABLE_CONFLUENCE_DRAFT_WRITEBACK` env flag)

**Backend — packages/worker/src/integrations/**
- `claude.client.ts` — add `PROPOSAL_DRAFT_SYSTEM_PROMPT`; reuse `callClaudeExtended`
- `confluence.client.ts` — `updatePage()` exists (lines 210-244); add optional `versionMessage` param; F3b consumes
- `withEphemeralFetch.ts` — wraps drafter's read of `getPageContent`

**Backend — packages/api/src/routes/**
- `proposals.ts` — existing GET list + POST dismiss; **add** extended response fields, **add** `GET /:id` (detail incl. currentBody fetched ephemerally + draftBody), **add** `POST /:id/approve`

**Frontend — antatlas-app/src/**
- `data/types.ts` — `DocUpdateProposal` extension + `DocUpdateProposalDetail`
- `data/proposalsFixtures.json` — extend with drafter fields
- `hooks/useProposals.ts` — mock branch + `useProposalDetail` + `useApproveProposal`
- `components/dashboard/DetailPanel.tsx` — `ProposalRow` gains `View diff` button, decision-support framing (F3a) → Approve button (F3b)
- **NEW** `components/dashboard/ProposalDiffView.tsx` — renders content diff (NOT raw XHTML diff)
- **NEW** `lib/storageFormatDiff.ts` — paragraph-boundary tokenizer

---

## 6. Abstain path (the refinement that the review surfaced)

The drafter MUST short-circuit and persist `draftError` rather than draft when:

| Condition | `draftError` | UI surfaces |
|---|---|---|
| `noLLMMode=true` | `no-consent` | "LLM features disabled for this org — drafter unavailable" |
| `docBodyToLLM=false` | `no-consent` | "Doc body transmission disabled — enable in Settings to use the drafter" |
| `DocCodeMatch.score < 70` (auto_linked confidence <0.7) | `low-confidence` | "Match confidence too low for drafting — confirm the link first" |
| `DocSource.evergreen = true` | `evergreen` | "Evergreen doc — drafter skipped; review manually" |
| Current body contains `<ac:` | `macro-bearing` | "Page uses Confluence macros — drafter cannot safely rewrite. Review manually." |
| Current body byte length > 50000 | `oversized` | "Page too large for safe drafting — review manually" |
| Org token budget exhausted in current rolling hour | `budget-exhausted` | "Hourly drafting budget reached — drafts paused" |
| Claude returns invalid XHTML / inventing IDs / 50KB cap | `invalid-output` | "Drafter retried and abstained — manual review needed" |

Abstain is a FIRST-CLASS state. The UI shows it. The user knows. The reviewer's eval set must include abstain fixtures.

---

## 7. Prompt design (with constraint hardening)

`PROPOSAL_DRAFT_SYSTEM_PROMPT` in `claude.client.ts`. Key constraints distilled from the review:

```
You are a technical writer updating Confluence documentation in storage format (XHTML).

INPUTS YOU RECEIVE:
  • current_body: the page's current Confluence storage-format body (XHTML)
  • evidence_signals: spec changes since the doc was last updated, each with an id
  • evidence_events: commit headlines since the doc was last updated, each with an id
  • match: { status, score } — the doc↔code link's review state and confidence

OUTPUT RULES:
  1. Return the UPDATED full body in plain XHTML. Use only: <p>, <h2>, <h3>, <ul>,
     <li>, <ol>, <code>, <pre>, <table>, <tr>, <th>, <td>, <strong>, <em>, <br/>.
     NEVER emit <ac:*> macros, <ri:*> tags, or any tag prefixed with `ac:` or `ri:`.
  2. PRESERVE every section, heading, paragraph, and table that does NOT need to change.
     Edit minimum lines. Do not rewrite paragraphs gratuitously.
  3. Do not invent endpoints, fields, behaviors, or facts not evidenced in the inputs.
  4. If a section refers to something that was removed or renamed (per evidence),
     update it. Reference the change in plain prose; do not name commit SHAs in
     the body (those belong in the Sources footer only).
  5. If you have low confidence that an edit improves the doc, OMIT the edit. Returning
     the body unchanged with an empty Sources footer is a valid output.

OUTPUT FORMAT (must end with EXACTLY this line):
  Sources: events=[<comma-separated event ids>], signals=[<comma-separated signal ids>]

The Sources footer must reference ONLY ids from the inputs. Inventing an id is a critical
failure. If you made no changes, output the body verbatim followed by `Sources: events=[], signals=[]`.
```

**Validation pipeline (in `generateDocUpdateDraft.ts`):**

1. Strip Sources footer; parse `events=[...]` and `signals=[...]`.
2. `assertSourcesAreSubset(...)` — reuse from `freshnessSummary.ts`. Reject if any id is foreign.
3. **XHTML well-formedness check** — parse the body with a real XHTML parser (e.g. `fast-xml-parser` or `xmldom` — already in some lockfiles). Reject if malformed.
4. **No-macro check** — walk parsed tree for any element with namespace prefix `ac:` or `ri:`. Reject if present.
5. **Size cap** — `Buffer.byteLength(body, "utf8") ≤ 50000`. If over, abstain with `draftError="oversized-output"`.
6. **No-op detection** — if `sha256(draftBody) === sha256(currentBody)`, persist `draftBody` anyway (it's the honest output) but mark `draftedAt` and surface "Drafter returned no changes" in the UI.

A FAIL at any step → `draftBody=null`, `draftError=<reason>`, status stays `open`. NO automatic retry on validation failure (only on transient network failure).

---

## 8. F3a workflow — decision support (revised UX)

The review-trio synthesis surfaced the **clipboard fallback is broken** (Confluence's web editor doesn't render pasted storage-format XHTML). F3a is reframed:

1. Drafter writes `draftBody` to the proposal (or `draftError`).
2. UI shows the proposal in `DetailPanel`:
   - "Drafted Xm ago" timestamp + Sources count badge ("From 2 signals, 3 events")
   - `View diff` button → expands to render `ProposalDiffView`
   - **Approve button is greyed** with hover text: "Confluence write-back ships in F3b after the eval gate clears"
   - `Reject` button (with structured reason dropdown)
3. The diff renders **rendered XHTML side-by-side**, not raw markup diff:
   - Left pane: current body as Confluence would render it (we strip non-allowed tags, render with basic CSS)
   - Right pane: proposed body, same renderer
   - Highlighted diff bands on changed paragraphs (computed via `storageFormatDiff.ts`)
4. The user reads the diff, decides whether the AI's suggestion is useful, and **manually updates Confluence** if so. The diff is a hint, not an action.

This is "**diff-as-decision-support**" and it answers the Skeptical Design Partner's "what would make me say yes" check.

---

## 9. F3b workflow — Confluence write-back (eval-gated)

Ships only when the production accept rate from F3a clears the bar (see §11).

1. Approve button is enabled (clipboard text removed entirely).
2. User clicks Approve → `POST /api/v1/proposals/:id/approve`:
   - Validates: `status=open`, `draftBody !== null`, scope present, `docBodyToLLM=true`, draft not >14 days stale.
   - Atomic flip: `status="applying"`, `applyingAt=now()`.
   - Returns 202 + enqueues `WRITE_PROPOSAL_DRAFT_TO_CONFLUENCE`.
3. Worker job:
   - Fetches the page version (Confluence requires version+1 on update).
   - Calls `updatePage(cloudId, pageId, title, draftBody, currentVersion, token, { versionMessage: "Suggested by AntAtlas (proposal <id>)" })`.
   - On 200: `status="applied"`, `appliedAt=now()`, `confluenceDraftLink=<webui>`, audit row.
   - On 404/409/401/5xx: per-status fallback (see state machine §3).
4. UI surfaces the draft link with "Open in Confluence ↗"; the user publishes from Confluence's native Drafts tab.

**Stuck-applying reaper:** mirror the existing `reapStuckSyncs` pattern. Any proposal with `status=applying` AND `applyingAt < now() - 10 min` → flip back to `status=open`, `applyError="stuck-applying-reaped"`.

---

## 10. Observability (the Principal review's blind spot)

Every drafter run emits a structured log:

```json
{
  "event": "drafter.run",
  "orgId": "<id>",
  "proposalId": "<id>",
  "matchId": "<id>",
  "outcome": "drafted | abstained | failed",
  "abstainReason": "macro-bearing | oversized | low-confidence | evergreen | no-consent | budget-exhausted | invalid-output | null",
  "model": "claude-sonnet-4-20250514",
  "promptTokens": 1234,
  "completionTokens": 567,
  "latencyMs": 2300,
  "validationFailures": ["xhtml-malformed" | ...],
  "supersededProposalId": "<id> | null"
}
```

Every write-back run emits:

```json
{
  "event": "writeback.run",
  "orgId": "<id>",
  "proposalId": "<id>",
  "outcome": "applied | superseded | failed",
  "httpStatus": 200,
  "applyError": null,
  "retryCount": 0,
  "latencyMs": 450
}
```

These feed three production metrics that gate F3b:
- **`drafter_abstain_rate{reason}`** — by abstain reason, per-org.
- **`drafter_validation_failure_rate{stage}`** — by validation stage.
- **`writeback_accept_rate_30d`** — proposals that progressed `open → applied` divided by `open → applied + open → dismissed` within 30 days.

The F3b green-light criterion (replaces the original "70% accept-without-edits" curated metric):
**`writeback_accept_rate_30d ≥ 0.65` AND `drafter_validation_failure_rate ≤ 0.1` AND no >24h cumulative drafter-validation outage.**

---

## 11. Eval set — what changed

Original plan: curate N≥30 fixtures, score offline, gate write-back on ≥70% accept.
**Refined plan:** build eval set from REAL pilot data, not curated fixtures.

1. Ship F3a (decision-support diff) to pilot orgs.
2. Drafter runs; users review diffs; users dismiss or copy-paste-edit-publish in Confluence.
3. After 6 weeks of pilot usage, sample N=30 actual production drafts across ≥3 customer orgs.
4. Two reviewers from AntAtlas grade each on the rubric:
   - **Accept-without-edits** — the AI's draft is publishable as-is.
   - **Accept-with-minor-edits** — ≤3 sentences changed.
   - **Reject** — substantial rewrite or fundamentally wrong.
5. Gate F3b on: ≥21/30 (70%) Accept-without-edits AND ≥27/30 (90%) Accept-(without-OR-minor).

Curated fixtures STILL EXIST as unit-test fixtures in `__tests__/evals/proposalDrafter/fixtures/` — but they're regression suites, not the production gate.

---

## 12. Open questions for the user (parked, not blocking F3a)

These came out of the review and should be tracked but don't block F3a:

1. **Should drafter trigger be auto OR user-driven for `drifting` state?** Today's plan: auto on `→ stale` only, never on `→ drifting`. The Skeptical Design Partner argued for user-driven everywhere. Revisit after pilot.
2. **Per-doc drafter opt-out** parallel to `DocSource.evergreen`. Probably useful; deferred.
3. **Inline edit in the diff view** — let the user fix one paragraph in the AI's draft, then publish. Bigger UX project; F3b-stretch.
4. **CODEOWNERS-based routing** of proposals to the doc's owning team. Important at 200+ repo scale; out of v1.
5. **Cross-repo doc coverage:** when a doc references 12 repos and code changes in 1, the drafter sees evidence from only that repo. Open architectural problem; revisit in Phase 4.

---

## 13. What this design refuses to do

- **Auto-publish to Confluence.** Never. The user always publishes from Confluence's native UI.
- **Bulk approve.** One proposal at a time.
- **Cleanup of remote Confluence drafts the user dismissed locally.** Drafts in Confluence are the user's to manage.
- **Multi-model A/B.** Eval supports it later; not in v1.
- **LLM-mediated structural rewrites** (e.g. "convert this section into a table"). Drafter touches paragraphs only.
- **Sending raw source code or raw OpenAPI spec to Claude.** Existing trust gate; F3 doesn't broaden it.

---

## 14. Diagrams

### Diagram A — End-to-end workflow (sequence)

```
┌────────┐  ┌────────────┐  ┌─────────────┐  ┌──────────┐  ┌────────────┐
│ GitHub │  │  AntAtlas  │  │   Worker    │  │  Claude  │  │ Confluence │
│webhook │  │     API    │  │  (BullMQ)   │  │  (LLM)   │  │   Cloud    │
└───┬────┘  └─────┬──────┘  └──────┬──────┘  └────┬─────┘  └─────┬──────┘
    │             │                │              │              │
    │ push event  │                │              │              │
    ├────────────►│ enqueue        │              │              │
    │             ├───────────────►│              │              │
    │             │                ▼ processPushEvent             │
    │             │◄── INSERT RepoChangeEvent + ChangedFileSignal │
    │             │                ▼ extractSpecDiff              │
    │             │                ├──── withEphemeralFetch ─────►│
    │             │                │◄──── spec content (RAM only)─│
    │             │◄── INSERT SpecChangeSignal (≤2KB fragments)   │
    │             │                ▼ computeFreshness             │
    │             │◄── DocFreshnessStateTransition (toState=stale)│
    │             │◄── DocUpdateProposal (status=open, draftBody=∅)
    │             │                ▼ enqueue generateDocUpdateDraft
    │             │                │                              │
    │             │                ▼ ABSTAIN GATE (any one fails → stop)
    │             │                │   docBodyToLLM == true ?     │
    │             │                │   match.score ≥ 70 ?         │
    │             │                │   DocSource.evergreen ?      │
    │             │                │   page has <ac:*> ?          │
    │             │                │   body ≤ 50KB ?              │
    │             │                │   token budget OK ?          │
    │             │                ▼                              │
    │             │                ├──── withEphemeralFetch ─────►│
    │             │                │◄──── XHTML body (RAM only) ──│
    │             │                ├──── PROPOSAL_DRAFT_PROMPT ──►│
    │             │                │     {body, signals, events,  │
    │             │                │      match, consent_marker}  │
    │             │                │◄──── XHTML + Sources footer ─│
    │             │                ▼ VALIDATE                     │
    │             │                │  • XHTML well-formed         │
    │             │                │  • no <ac:*> tree-walk       │
    │             │                │  • assertSourcesAreSubset()  │
    │             │                │  • byteLength ≤ 50KB         │
    │             │◄── UPDATE draftBody, draftBodyHash, draftedAt,│
    │             │     draftEventIds[], draftSignalIds[],         │
    │             │     draftModel   (OR draftError on abstain)    │
    │             │                                                │
   ═══════════════ F3a stops here ═══════════════════════════════════
    │             │  UI: ProposalRow + ProposalDiffView (side-by-side
    │             │       rendered content, NOT raw XHTML diff)
    │             │  Approve button GREYED until F3b ships          │
    │             │                                                 │
   ═══════════════ F3b begins ═══════════════════════════════════════
    │             │                                                 │
    │ USER clicks │ POST /api/v1/proposals/:id/approve              │
    │ Approve     │ atomic: status: open → applying                 │
    ├────────────►│ applyingAt = now()                              │
    │             │                ▼ enqueue                        │
    │             ├───────────────►│ writeProposalDraftToConfluence │
    │             │ 202 Accepted   │              │                 │
    │             │                │ GET page version ─────────────►│
    │             │                │◄──── version N ─────────────────│
    │             │                │ PUT /wiki/api/v2/pages/{id} ──►│
    │             │                │     status=draft               │
    │             │                │     version.number = N+1       │
    │             │                │     version.message =          │
    │             │                │       "Suggested by AntAtlas   │
    │             │                │        (proposal <id>)"        │
    │             │                │     body.value = draftBody     │
    │             │                │◄──── 200 + _links.webui ───────│
    │             │◄── UPDATE status=applied, appliedAt,            │
    │             │     confluenceDraftLink                          │
    │             │◄── SourceFetchAudit(provider=confluence_write)  │
    │             │                                                 │
    │ UI: "Draft created — open in Confluence ↗"                    │
    │ User clicks link, publishes from Confluence native Drafts tab │
    │ ──────────────────────────────────────────────────────────────►│
    │                                                                │
    │ next ingest cycle: doc body changes detected                   │
    │             │  computeFreshness → state=fresh                  │
    │             │  auto-close any open proposals for this match    │
```

### Diagram B — DocUpdateProposal state machine

```
                        ╭───────────────╮
                        │  (not exists) │
                        ╰───────┬───────╯
                                │ DocFreshnessStateTransition (toState=stale)
                                │ maybeCreateProposal (existing F1 writer)
                                ▼
       ┌──────────────────────────────────────────────┐
       │                    open                      │
       │                                              │
       │  draftBody=NULL                              │
       │  draftError=NULL                             │
       │                                              │
       │  ◄── drafter abstains (any reason) ──        │
       │  ◄── drafter validation fails ──             │
       │                                              │
       │  fields after successful draft:              │
       │   draftBody, draftBodyHash, draftedAt,       │
       │   draftModel, draftSignalIds[], draftEventIds│
       └──┬──────────────────┬──────────────────┬─────┘
          │                  │                  │
          │ user clicks      │ user clicks      │ DocFreshnessStateTransition
          │ Reject           │ Approve          │ (toState=fresh)
          │ (with reason)    │ (F3b only,       │ → auto-close all open
          │                  │  draftBody must  │   proposals for this match
          │                  │  not be NULL)    │
          │                  │                  │
          ▼                  │                  ▼
   ┌─────────────┐           │           ┌─────────────┐
   │  dismissed  │           │           │  dismissed  │
   │ (terminal)  │           │           │ (auto-close)│
   │             │           │           │             │
   │ dismissed-  │           │           │ dismissed-  │
   │ Reason set  │           │           │ Reason =    │
   │             │           │           │ AUTO_CLOSE  │
   └─────────────┘           │           └─────────────┘
                             │
                             ▼
                ┌────────────────────────┐
                │       applying         │
                │  applyingAt = now()    │
                │                        │
                │  ◄── BullMQ retry on 5xx
                │  ◄── reaper resets to  │
                │      "open" after 10m  │
                │      with applyError=  │
                │      "stuck-applying"  │
                └────┬───────┬───────┬───┘
                     │       │       │
       PUT 200 ──────┤       │       ├────── PUT 404 (page deleted)
                     │       │       │       OR drafter sees new
                     │       │       │       breaking signal
                     │       │       │       OR draft >14d + new transitions
                     │       │       │
                     │       │       ▼
                     │       │  ┌─────────────┐
                     │       │  │  superseded │
                     │       │  │ (terminal)  │
                     │       │  │             │
                     │       │  │ applyError =│
                     │       │  │ target-     │
                     │       │  │ deleted OR  │
                     │       │  │ new-breaking│
                     │       │  └─────────────┘
                     │       │
                     │       │  PUT 409 (twice) OR 401/403
                     │       │
                     │       └─► back to "open"
                     │           applyError set
                     │           (user retries)
                     ▼
            ┌────────────────┐
            │    applied     │
            │  (terminal)    │
            │                │
            │ appliedAt set  │
            │ confluenceDraft│
            │   Link set     │
            └────────────────┘
```

### Diagram C — Trust gate / data residency

```
╔══════════════════════════════════════════════════════════════════════════════╗
║              OUTBOUND DATA CLASSES TO CLAUDE — CONSENT MATRIX                ║
╚══════════════════════════════════════════════════════════════════════════════╝

  PER-ORG CONSENT             DATA CLASS                       USED BY
  ───────────────             ──────────                       ───────
  noLLMMode = false   ──►    commit message headlines         SUMMARY_SYSTEM_PROMPT
  (default: false)           (≤200 chars)                     (already in prod)
                             spec change before/after
                             (≤2KB JSON fragments)
                             doc title, match metadata

  ┌─────────────────────────────────────────────────────┐
  │  docBodyToLLM = true  ──► full Confluence page body  │   PROPOSAL_DRAFT_SYSTEM_PROMPT
  │  (default: FALSE)         (XHTML storage format,     │   (NEW for F3)
  │  ── NEW FOR F3 ──         ≤50KB or abstain)          │
  └─────────────────────────────────────────────────────┘

  (never, by design) ──/►    raw source code              ──── never ────
                             raw OpenAPI/AsyncAPI spec
                             non-F3 doc bodies
                             Confluence body when
                              docBodyToLLM = false


╔══════════════════════════════════════════════════════════════════════════════╗
║                       DATA RESIDENCY (F3-specific)                           ║
╚══════════════════════════════════════════════════════════════════════════════╝

┌──────────────────────────────────────────────────────────────────────────────┐
│  ZONE A — PERSISTED (Postgres, indefinite; 90d after close)                  │
│                                                                              │
│    DocUpdateProposal:                                                        │
│       draftBody          XHTML, ≤50KB, allow-listed (schemaForbiddenColumns) │
│       draftBodyHash      sha256(draftBody)                                   │
│       draftEventIds[]    pointers to RepoChangeEvent.id (NOT content)        │
│       draftSignalIds[]   pointers to SpecChangeSignal.id (NOT content)       │
│       draftModel         "claude-sonnet-4-…"                                 │
│       draftError         "macro-bearing" | "oversized" | "low-confidence" |  │
│                          "evergreen" | "no-consent" | "budget-exhausted" |   │
│                          "invalid-output" | NULL                             │
│       applyingAt, appliedAt, applyError                                      │
│       confluenceDraftLink                                                    │
│                                                                              │
│    SourceFetchAudit (extended):                                              │
│       provider = "confluence_write"                                          │
│       resource = pageId                                                      │
│       bytes, durationMs, outcome (200/4xx/5xx)                               │
│                                                                              │
│    OrganizationSettings:                                                     │
│       docBodyToLLM Boolean (NEW)                                             │
│       drafterTokenBudgetPerHour Int                                          │
└──────────────────────────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────────────────────────┐
│  ZONE B — EPHEMERAL (in-memory only, dropped at job exit)                    │
│                                                                              │
│    Current Confluence page body (XHTML)  ─── only during drafter run         │
│    Assembled prompt body                                                     │
│    Raw Claude response (before validation)                                   │
│                                                                              │
│    All routed through withEphemeralFetch() ── audit row written, raw dropped │
└──────────────────────────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────────────────────────┐
│  ZONE C — NEVER STORED (existing engine-redesign invariants extended)        │
│                                                                              │
│   ✗ Raw source code                                                          │
│   ✗ Raw OpenAPI / AsyncAPI spec                                              │
│   ✗ Full LLM prompts in logs (only IDs + token counts)                       │
│   ✗ Confluence page bodies outside withEphemeralFetch                        │
│   ✗ Multi-line commit messages (only ≤200 char headlines)                    │
└──────────────────────────────────────────────────────────────────────────────┘


╔══════════════════════════════════════════════════════════════════════════════╗
║                          DRAFTER ABSTAIN GATE                                ║
║                  (all must pass for drafter to call Claude)                  ║
╚══════════════════════════════════════════════════════════════════════════════╝

           ┌─────────────────────────┐
           │ OrgSettings.noLLMMode   │  false ───►┐
           │                         │            │
           ├─────────────────────────┤            │
           │ OrgSettings.docBodyToLLM│   true ───►┤
           │                         │            │
           ├─────────────────────────┤            │
           │ DocCodeMatch.score ≥ 70 │            │
           │  OR status = confirmed  │   yes ───►┤
           │                         │            │
           ├─────────────────────────┤            │
           │ DocSource.evergreen     │   false ──►├──► AND ──► call Claude
           │                         │            │
           ├─────────────────────────┤            │
           │ current body lacks      │            │
           │ <ac:*> macros           │   yes ───►┤
           │                         │            │
           ├─────────────────────────┤            │
           │ byteLength(body) ≤50KB  │   yes ───►┤
           │                         │            │
           ├─────────────────────────┤            │
           │ org token budget OK     │   yes ───►┘
           │ (rolling 1h window)     │
           └─────────────────────────┘

           any FAIL ──► persist draftError = <reason>
                        status stays "open"
                        UI shows abstain banner
                        no Claude call
```

### Diagram E — User-visible pitch loop (where each promise shows up)

This is the user-facing view. Diagrams A–D show backend mechanics; this diagram
shows what the customer actually sees and which API/data row backs each surface.
The pitch line "catches what's gone stale after a code or API change, explains
why with the source, and suggests an update you can approve" decomposes into
four screens with one backing data primitive each.

```
┌──────────────────────────────────────────────────────────────────────────────┐
│                THE PITCH: detect → explain → suggest → apply                 │
└──────────────────────────────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────────────────────────┐
│        ────── 1. DETECT — "what's gone stale" (F1, shipped) ──────     │
│                                                                        │
│   Component: FreshnessTable (dashboard list)                           │
│    ╔══════════════════════════════════════════════════════════════╗    │
│    ║ ● Critical    Payments API guide                       2d   ║    │
│    ║   Stale since 2d ago    ◄── from DocFreshnessStateTransition ║    │
│    ║   3 commits in payments-core (1d ago)  ◄── triggerSummary    ║    │
│    ╠══════════════════════════════════════════════════════════════╣    │
│    ║ ● Drifting    Service Architecture                     5d   ║    │
│    ║   Drifting since 5d ago                                      ║    │
│    ║   endpoint_removed at GET /widgets (+1 more)                 ║    │
│    ╚══════════════════════════════════════════════════════════════╝    │
│                                                                        │
│   Backed by:                                                           │
│     ▸ DocFreshnessState.state           (4-filter freshness algo)      │
│     ▸ DocFreshnessStateTransition       (honest "since" timestamp)     │
│     ▸ GET /api/v1/freshness/pages       (transitionedAt, triggerSummary│
│                                          topEvidence — S4.1 shipped)   │
└────────────────────────────────┬───────────────────────────────────────┘
                                 │ user clicks the stale row
                                 ▼
┌────────────────────────────────────────────────────────────────────────┐
│     ────── 2. EXPLAIN — "why, with the source" (F2, shipped) ──────    │
│                                                                        │
│   Component: DetailPanel > FreshnessEvidenceList                       │
│    ┌─ ⚠ Auto-link 0.62 — Confirm the link to remove this caveat ─┐    │
│    │  this evidence applies to an auto-linked match (S5.2 banner) │    │
│    └─────────────────────────────────────────────────────────────-┘    │
│    ╔══════════════════════════════════════════════════════════════╗    │
│    ║ ⚠ Endpoint removed  [BREAKING]  ◄── S5.1 a11y text pill      ║    │
│    ║   GET /widgets                                               ║    │
│    ║   @alice · PR #842 ↗ · 2 days ago     ◄── deep link to GH    ║    │
│    ╠══════════════════════════════════════════════════════════════╣    │
│    ║ ◆ a1b2c3d · payments-core                                    ║    │
│    ║   feat: rename /widgets to /items     ◄── commitHeadline     ║    │
│    ║   @alice · commit ↗ · 2 days ago                             ║    │
│    ╚══════════════════════════════════════════════════════════════╝    │
│                                                                        │
│   Backed by:                                                           │
│     ▸ DocFreshnessState.evidenceEventIds[]   (deterministic pointers)  │
│     ▸ DocFreshnessState.evidenceSignalIds[]                            │
│     ▸ GET /api/v1/freshness/pages/:id        (evidence: events+signals)│
│     ▸ FreshnessScore.changeSummary           (LLM-summarised w/ Sources│
│                                               footer, S2.2 shipped)    │
└────────────────────────────────┬───────────────────────────────────────┘
                                 │ same panel, scroll down
                                 ▼
┌────────────────────────────────────────────────────────────────────────┐
│      ────── 3. SUGGEST — "an update you can approve" (F3, new) ──────  │
│                                                                        │
│   Component: DetailPanel > ProposalsSection > ProposalRow              │
│    ╔══════════════════════════════════════════════════════════════╗    │
│    ║ Suggested updates (1)                                        ║    │
│    ║                                                              ║    │
│    ║   Stale ─ Drafted 12m ago ─── [View diff]                    ║    │
│    ║                                                              ║    │
│    ║   "Renamed /widgets to /items. The doc's Endpoints section  ║    │
│    ║    needs the new path; the response shape is unchanged."     ║    │
│    ║                                                              ║    │
│    ║   Sources: events=[evt-1], signals=[sig-3]   ◄── traceable   ║    │
│    ║                                                              ║    │
│    ║   [ Approve & write draft to Confluence ]   ◄── F3b only;    ║    │
│    ║                                                  greyed in F3a║   │
│    ║   [ Reject ]                                                 ║    │
│    ╚══════════════════════════════════════════════════════════════╝    │
│                                                                        │
│   [View diff] expands ProposalDiffView (rendered content side-by-side):│
│    ┌─ BEFORE ─────────────────┐ ┌─ AFTER ──────────────────┐           │
│    │ ## Endpoints              │ │ ## Endpoints              │           │
│    │ ### GET /widgets          │ │ ### GET /items            │           │
│    │ Returns list…             │ │ Returns list…             │           │
│    │ Pagination is keyset.     │ │ Pagination is keyset.     │           │
│    └───────────────────────────┘ └───────────────────────────┘           │
│                                                                        │
│   Backed by:                                                           │
│     ▸ DocUpdateProposal.draftBody (XHTML, ≤50KB, allow-listed)         │
│     ▸ DocUpdateProposal.draftEventIds[] + draftSignalIds[]             │
│     ▸ GET /api/v1/proposals/:id  → currentBody (ephemeral fetch) +     │
│                                     draftBody (persisted)              │
│     ▸ Gated on OrganizationSettings.docBodyToLLM = true                │
│       AND match.score ≥ 70 AND not evergreen AND no <ac:*> macros      │
│       AND ≤50KB AND token budget OK  (otherwise: abstain w/ draftError)│
└────────────────────────────────┬───────────────────────────────────────┘
                                 │ user clicks Approve  (F3b only)
                                 ▼
┌────────────────────────────────────────────────────────────────────────┐
│    ────── 4. APPLY — "approve" closes the loop (F3b, eval-gated) ───── │
│                                                                        │
│   Component: ProposalRow (applying / applied / superseded states)      │
│                                                                        │
│    [ ⏳ Writing draft to Confluence…  ]   ◄── status=applying          │
│                  ▼                                                     │
│    [ ✓ Draft created — open in Confluence ↗ ]   ◄── status=applied    │
│                                                                        │
│   Backed by:                                                           │
│     ▸ POST /api/v1/proposals/:id/approve   (atomic open→applying)      │
│     ▸ writeProposalDraftToConfluence       (BullMQ worker)             │
│     ▸ Confluence PUT /wiki/api/v2/pages/{id}                           │
│         status="draft"                                                 │
│         version.number = N+1                                           │
│         version.message = "Suggested by AntAtlas (proposal <id>)"      │
│     ▸ SourceFetchAudit  (provider="confluence_write", outcome, bytes)  │
│                                                                        │
│   AntAtlas NEVER publishes. The user opens Confluence's native Drafts  │
│   tab and clicks Publish themselves. That trust line is non-negotiable.│
└────────────────────────────────────────────────────────────────────────┘

         When the user publishes in Confluence:
          ▼
   Next ingest cycle  →  computeFreshness  →  state=fresh
                          ▼
                     auto-close every open DocUpdateProposal for this match
                     (existing P1.4b path)
```

### Pitch ↔ surface ↔ backend mapping

| Pitch step | UI surface (Diagram E) | Backend mechanics (Diagrams A–D) |
|---|---|---|
| 1. Detect | `FreshnessTable` row | A: `processPushEvent → classifyChange → extractSpecDiff → computeFreshness → DocFreshnessStateTransition` |
| 2. Explain | `DetailPanel > FreshnessEvidenceList` | C: ZONE-A persisted `evidenceEventIds[]` / `evidenceSignalIds[]` |
| 3. Suggest | `DetailPanel > ProposalsSection > ProposalRow + ProposalDiffView` | A+C+D: abstain gate → `withEphemeralFetch(body)` → `PROPOSAL_DRAFT_SYSTEM_PROMPT` → validate → persist `draftBody` |
| 4. Apply | ProposalRow `applying`/`applied` states | A+B: `POST /approve` → atomic flip → `writeProposalDraftToConfluence` → `PUT /pages/{id}` |

### Diagram D — Component map (who owns what)

```
┌──────────────────────────────────────────────────────────────────────────────┐
│                          FRONTEND (antatlas-app)                             │
│                                                                              │
│  components/dashboard/DetailPanel.tsx                                        │
│    └── ProposalsSection                                                      │
│         └── ProposalRow ─────► useApproveProposal()  ─────────┐              │
│              ├── View diff ──► useProposalDetail(id) ────────┐│              │
│              ├── ProposalDiffView (NEW)                      ││              │
│              │   └── lib/storageFormatDiff (NEW, paragraph   ││              │
│              │       boundary tokenizer)                      ││              │
│              ├── Reject ─────► useDismissProposal() (existing)││              │
│              └── Approve     [GREYED in F3a — F3b enables]    ││              │
│                                                                ││              │
└────────────────────────────────────────────────────────────────┼┼──────────────┘
                                                                 ││
                                                                 ▼▼
┌──────────────────────────────────────────────────────────────────────────────┐
│                            API (packages/api)                                │
│                                                                              │
│  routes/proposals.ts                                                         │
│    GET    /api/v1/proposals               (existing, +new fields)            │
│    GET    /api/v1/proposals/:id           (NEW — currentBody via ephemeral)  │
│    POST   /api/v1/proposals/:id/dismiss   (existing)                         │
│    POST   /api/v1/proposals/:id/approve   (NEW — F3b enqueues writeback)     │
│                                                                              │
└────────┬───────────────────────────────────────────────────────┬─────────────┘
         │                                                       │
         │ Postgres                                              │ BullMQ
         ▼                                                       ▼
┌────────────────────────────────────┐        ┌────────────────────────────────────┐
│      SHARED (packages/shared)      │        │      WORKER (packages/worker)      │
│                                    │        │                                    │
│  prisma/schema.prisma              │        │  jobs/computeFreshness             │
│   • DocUpdateProposal              │        │    └── on stale transition →       │
│     +draftBody, +draftBodyHash,    │        │        enqueue generateDocUpdate   │
│     +draftedAt, +draftSignalIds[], │        │                                    │
│     +draftEventIds[], +draftModel, │        │  jobs/generateDocUpdateDraft (NEW) │
│     +draftError,                   │ ◄──────│    1. abstain gate                 │
│     +applyingAt, +appliedAt,       │        │    2. withEphemeralFetch(body)     │
│     +confluenceDraftLink,          │        │    3. assemble prompt              │
│     +applyError                    │        │    4. callClaudeExtended           │
│   • DocProposalStatus              │ ◄──────│    5. validate (XHTML, sources,    │
│     +applying, +superseded         │        │       byte cap, no <ac:>)          │
│   • OrganizationSettings           │        │    6. persist draftBody OR error   │
│     +docBodyToLLM (default false)  │ ◄──────│                                    │
│     +drafterTokenBudgetPerHour     │        │  jobs/writeProposalDraftToConfluence
│                                    │        │    (NEW, F3b only,                 │
│  matching/docUpdateProposal.ts     │        │     env-gated by                   │
│   (unchanged — writer of rows)     │ ◄──────│     ENABLE_CONFLUENCE_DRAFT_       │
│                                    │        │     WRITEBACK)                     │
│  __tests__/schemaForbidden         │        │    1. validate scope               │
│    Columns.test.ts                 │        │    2. resolve page version         │
│   +allow-list draftBody            │        │    3. confluence.updatePage()      │
│                                    │        │    4. handle 200/404/409/401/5xx   │
│  jobs/freshnessSummary.ts          │        │    5. SourceFetchAudit row         │
│   exports assertSourcesAreSubset() │ ──────►│                                    │
│   (REUSED by drafter)              │        │  integrations/claude.client.ts     │
│                                    │        │   +PROPOSAL_DRAFT_SYSTEM_PROMPT    │
└────────────────────────────────────┘        │   (existing callClaudeExtended)    │
                                              │                                    │
                                              │  integrations/confluence.client.ts │
                                              │    updatePage() (existing —        │
                                              │      add versionMessage param)     │
                                              │                                    │
                                              │  integrations/withEphemeralFetch   │
                                              │   (existing — wraps drafter read)  │
                                              └─────────┬──────────────────┬───────┘
                                                        │                  │
                                                        │ Claude API       │ Confluence REST
                                                        ▼                  ▼
                                            ┌──────────────────┐  ┌──────────────────┐
                                            │ Anthropic Claude │  │ Confluence Cloud │
                                            │  Sonnet 4        │  │  /wiki/api/v2/   │
                                            │  gated on        │  │   pages/{id}     │
                                            │  docBodyToLLM    │  │   status=draft   │
                                            └──────────────────┘  └──────────────────┘
```

---

## 15. Quick lookup index

- "Why does drafter need its own consent flag?" → §2, `docBodyToLLM`
- "When does the drafter abstain?" → §6
- "What's the prompt?" → §7
- "Is F3a the same as F3b?" → §1 + §8 + §9 (F3a = diff as decision support; F3b = Confluence write-back; eval-gated)
- "Where's the eval gate decision?" → §11 — production data, not curated, ≥65% writeback_accept_rate_30d
- "What columns get added?" → §4
- "What happens on Confluence 409?" → §3 (refetch+retry once; second 409 → `open` + `version-conflict`)
- "What does the UI look like in F3a?" → §8 (greyed Approve, content-rendered diff side-by-side)
- "Trust gate matrix?" → §2 table
- "What's parked for later?" → §12
