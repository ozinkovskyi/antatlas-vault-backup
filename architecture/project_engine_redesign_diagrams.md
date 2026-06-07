---
name: AntAtlas Engine Redesign — Architecture Diagrams
description: Data-minimization engine for AntAtlas — webhook-first, event-log-anchored, spec-first hybrid. Phase 1+2 + 12/17 Phase 3 shipped on dev-engine-redesign 2026-05-02. 5 open: 2 Atlassian-scope-gated (3.B.1/2), 3 production-rollout-gated (3.C.1/2/3).
type: project
originSessionId: afc1ac88-d1a3-41b7-aff5-cc279864d96d
---
# AntAtlas Engine Redesign — Architecture & Backlog (2026-05-01, finalized 2026-05-02)

**Status:** Phase 1 (18/18) + Phase 2 (10/10) + Phase 3 (12/17) shipped on `dev-engine-redesign` across `antatlas-api` + `antatlas-app`. The 5 open items are explicitly gated — 2 on adding the `manage:configuration:confluence` OAuth scope (customer re-consent required), 3 on production cutover coordination. Architecture content below (4 diagrams, hot-zone audit, Prisma model, freshness algorithm, GitHub perms, test plan, risks) is evergreen reference for anyone picking up the open items.

**Why:** Customer-trust constraint — AntAtlas must NOT store all source files from customer repositories. Investigation found the GitHub side already ~80% metadata-only, but identified concrete gaps: full Confluence page bodies stored, full git commit messages duplicated across multiple tables, a `/tmp/github_app_credentials.json` write in the GitHub setup callback, no atomic `RepoChangeEvent` log, no audit trail of source-content fetches, no per-org data retention, and a poll-driven (cron 02:00 UTC) rather than webhook-driven model for code changes.

**How to apply:** When working on engine/ingestion/freshness changes, refer to these diagrams as the target architecture. Phase 1 ordering is fixed: (1) plug leaks → (2) audit trail wrapper → (3) event log → (4) spec-diff signals → (5) freshness v2. Do not skip ahead. Every raw-content read must go through `withEphemeralFetch()` and produce a `SourceFetchAudit` row. LLM input must never carry source code; LLM signals capped at weight 0.7 and cannot auto-link.

**Recommended pattern:** Hybrid (webhook-driven event log + ephemeral diff processing + spec-first contract model). Patterns NOT chosen: customer-side worker (Phase 3), full code embedding/indexing (never), BYOK (Phase 3).

---

## Diagram 1 — System Topology (high-level)

```
┌────────────────────────────────────────────────────────────────────────────────┐
│                              CUSTOMER PERIMETER                                │
│                                                                                │
│   ┌──────────────┐   ┌────────────────┐   ┌──────────────────┐                 │
│   │   GitHub     │   │   Confluence   │   │ Customer Browser │                 │
│   │  (App inst.) │   │  (Cloud OAuth) │   │   (Dashboard)    │                 │
│   └──────┬───────┘   └────────┬───────┘   └────────┬─────────┘                 │
└──────────┼────────────────────┼────────────────────┼───────────────────────────┘
           │ webhooks           │ webhooks /         │ HTTPS
           │ (push, PR,         │ poll              (Clerk auth)
           │  install)          │
           ▼                    ▼                    ▼
┌────────────────────────────────────────────────────────────────────────────────┐
│                            ANTATLAS PERIMETER                                  │
│                                                                                │
│   ┌─────────────────────────────────────────────────────────────────────────┐  │
│   │                      INGRESS LAYER  (api package)                       │  │
│   │                                                                         │  │
│   │   ┌──────────────────┐   ┌──────────────────┐   ┌──────────────────┐    │  │
│   │   │ /webhooks/github │   │/webhooks/confluen│   │   /api/v1/*      │    │  │
│   │   │  HMAC verify     │   │   sig verify     │   │  (Clerk-auth'd)  │    │  │
│   │   └────────┬─────────┘   └────────┬─────────┘   └────────┬─────────┘    │  │
│   └────────────┼──────────────────────┼──────────────────────┼──────────────┘  │
│                │                      │                      │                 │
│                ▼                      ▼                      ▼                 │
│   ┌─────────────────────────────────────────────────────────────────────────┐  │
│   │                       QUEUE LAYER (BullMQ / Redis)                      │  │
│   │                                                                         │  │
│   │   github-ingest  ·  doc-pipeline  ·  classify  ·  spec-diff             │  │
│   │   freshness  ·  proposals  ·  notifications  ·  audit                   │  │
│   │                                                                         │  │
│   │   ── runWithOrgLock(scope, orgId) — per-scope serialization ──          │  │
│   └─────────────────────────────────────────────────────────────────────────┘  │
│                │                                                               │
│                ▼                                                               │
│   ┌─────────────────────────────────────────────────────────────────────────┐  │
│   │                  WORKER LAYER  (worker package)                         │  │
│   │                                                                         │  │
│   │   ┌──────────────┐  ┌──────────────┐  ┌──────────────┐                  │  │
│   │   │processPush   │  │processPRMrge │  │processConfP  │   INGRESS JOBS   │  │
│   │   │(no I/O)      │  │(no I/O)      │  │(no I/O)      │                  │  │
│   │   └──────┬───────┘  └──────┬───────┘  └──────┬───────┘                  │  │
│   │          │                 │                 │                          │  │
│   │          └────────┬────────┴─────────────────┘                          │  │
│   │                   ▼                                                     │  │
│   │     ┌──────────────────────────┐                                        │  │
│   │     │  classifyChange          │  paths → FileCategory  (no I/O)        │  │
│   │     └──────────┬───────────────┘                                        │  │
│   │                ├────────────────────────────┬─────────────────┐         │  │
│   │                ▼                            ▼                 ▼         │  │
│   │   ╔════════════════════════╗  ╔════════════════════════╗  ┌──────────┐  │  │
│   │   ║   EPHEMERAL FETCH      ║  ║   EPHEMERAL FETCH      ║  │ link     │  │  │
│   │   ║   ────────────────     ║  ║   ────────────────     ║  │ DocsTo   │  │  │
│   │   ║ extractSpecDiff        ║  ║ extractDocInRepoDiff   ║  │ Code     │  │  │
│   │   ║ (raw → signals → drop) ║  ║ (raw → signals → drop) ║  │          │  │  │
│   │   ╚════════════╤═══════════╝  ╚════════════╤═══════════╝  └────┬─────┘  │  │
│   │                │                           │                   │        │  │
│   │                └─────────┬─────────────────┘                   │        │  │
│   │                          ▼                                     │        │  │
│   │              ┌──────────────────────────┐                      │        │  │
│   │              │  computeFreshness        │ ◄────────────────────┘        │  │
│   │              │  (DB-only, evidence ptrs)│                               │  │
│   │              └──────────┬───────────────┘                               │  │
│   │                         ▼                                               │  │
│   │              ┌──────────────────────────┐                               │  │
│   │              │  maybeCreateProposal     │                               │  │
│   │              └──────────────────────────┘                               │  │
│   └─────────────────────────────────────────────────────────────────────────┘  │
│                          │                                                     │
│                          ▼                                                     │
│   ┌─────────────────────────────────────────────────────────────────────────┐  │
│   │                       PERSISTENCE LAYER                                 │  │
│   │   Postgres (Prisma)  ·  Redis (queues + locks)                          │  │
│   │   ── EVERY write tagged with orgId; cascade delete on org removal ──    │  │
│   └─────────────────────────────────────────────────────────────────────────┘  │
│                          ▲                                                     │
│                          │  read-side                                          │
│   ┌─────────────────────────────────────────────────────────────────────────┐  │
│   │                       READ API  (api package)                           │  │
│   │   /freshness  ·  /matches  ·  /proposals  ·  /trails  ·  /audit         │  │
│   └─────────────────────────────────────────────────────────────────────────┘  │
│                                                                                │
└────────────────────────────────────────────────────────────────────────────────┘
                                    │
                                    │ outbound (LLM signals only, never raw)
                                    ▼
                         ┌──────────────────────┐
                         │   Anthropic Claude   │
                         │  (gated, opt-in,     │
                         │   no source content) │
                         └──────────────────────┘
```

---

## Diagram 2 — Data Flow (per change event)

```
                            push webhook
                                 │
                                 │  payload: {repo, ref, commits[{sha, added[], modified[], removed[]}]}
                                 ▼
                     ┌───────────────────────┐
                     │  HMAC verify          │
                     │  enqueue minimal      │
                     │  payload → BullMQ     │
                     └───────────┬───────────┘
                                 │
                                 ▼
            ┌──────────────────────────────────────────┐
            │  processPushEvent                        │
            │  ──────────────                          │
            │  INSERT RepoChangeEvent                  │   ◄── persists
            │    {orgId, repoId, sha, ref, files[]}    │       (paths only,
            │  → enqueue classifyChange(eventId)       │        no content)
            └──────────────────────┬───────────────────┘
                                   ▼
            ┌──────────────────────────────────────────┐
            │  classifyChange  (PURE — no I/O)         │
            │  ─────────────                           │
            │  for each path:                          │   ◄── persists
            │    cat = pathGlobs(path)                 │       ChangedFileSignal
            │    INSERT ChangedFileSignal              │       (1 row per
            │      {eventId, filePath, cat, weight}    │        changed file)
            │  if any cat == API && isLikelySpec(path):│
            │    enqueue extractSpecDiff               │
            │  if any cat == DOC:                      │
            │    enqueue extractDocInRepoDiff          │
            │  enqueue computeFreshness(affectedDocs)  │
            └────┬──────────────┬──────────────┬───────┘
                 │              │              │
                 │              │              └──────────►  computeFreshness
                 │              │                            (skip to bottom)
                 ▼              ▼
   ┌─────────────────────┐  ┌─────────────────────┐
   │ extractSpecDiff     │  │ extractDocInRepoDiff│
   │ ────────────────    │  │ ────────────────    │
   │ withEphemeralFetch: │  │ withEphemeralFetch: │
   │   GET contents/path │  │   GET contents/path │
   │   @ parentSha       │  │   @ parentSha       │
   │   GET contents/path │  │   GET contents/path │
   │   @ eventSha        │  │   @ eventSha        │
   │   ↓                 │  │   ↓                 │
   │   oasDiff(b, a)     │  │   structuralDiff()  │
   │   ↓                 │  │   ↓                 │
   │   normalize signals │  │   normalize signals │
   │   ↓                 │  │   ↓                 │
   │   INSERT            │  │   INSERT            │
   │   SpecChangeSignal  │  │   DocInRepoSignal   │   ◄── persists
   │   ↓                 │  │   ↓                 │       normalized
   │   DROP raw content  │  │   DROP raw content  │       signals only
   │   ↓                 │  │   ↓                 │
   │   INSERT            │  │   INSERT            │
   │   SourceFetchAudit  │  │   SourceFetchAudit  │   ◄── persists
   │   {bytes, durMs,    │  │   {bytes, durMs,    │       audit record
   │    retainedUntil:nil│  │    retainedUntil:nil│       (proves the
   │   }                 │  │   }                 │        drop happened)
   └──────────┬──────────┘  └──────────┬──────────┘
              │                        │
              └─────────────┬──────────┘
                            ▼
            ┌──────────────────────────────────────────┐
            │  computeFreshness                        │
            │  ─────────────                           │
            │  for each DocCodeMatch m affected:       │
            │    events = RepoChangeEvent              │
            │             ∩ paths under m.target       │
            │             ∩ weight ≥ THRESHOLD         │
            │             ∩ authoredAt > docUpdatedAt  │
            │    breaks = SpecChangeSignal             │
            │             ∩ specId = m.specId          │
            │             ∩ type ∈ BREAKING_SET        │
            │    state = decideState(events, breaks)   │
            │    UPSERT DocFreshnessState              │   ◄── persists
            │      {state, reason,                     │       state with
            │       evidenceEventIds[],                │       evidence
            │       evidenceSignalIds[]}               │       pointers
            │  if transition fresh→{drifting,stale}:   │
            │    enqueue maybeCreateProposal           │
            └──────────────────────┬───────────────────┘
                                   ▼
            ┌──────────────────────────────────────────┐
            │  maybeCreateProposal                     │
            │  ─────────────                           │
            │  dedup: at most 1 open per match         │
            │  INSERT DocUpdateProposal                │   ◄── persists
            │    {triggeringState, relatedEventIds[],  │       (refs to
            │     changeSummary?}                      │        events,
            │  optional: callClaude for summary        │        not bodies)
            │    (input: titles + commit msg headlines │
            │     ONLY; no source code)                │
            └──────────────────────────────────────────┘
```

---

## Diagram 3 — Storage Zones (what is and isn't kept)

```
                              ╔══════════════════════════════════════╗
                              ║        DATA RESIDENCY MAP            ║
                              ╚══════════════════════════════════════╝

┌──────────────────────────────────────────────────────────────────────────────┐
│  ZONE A — PERSISTENT METADATA (Postgres, indefinite)                         │
│                                                                              │
│   • Organization, *Connection (encrypted secrets)                            │
│   • Repository, File (path, hash, size, lastCommit{Sha,Date,Author,Kind,     │
│                       MessageHeadline})                                      │
│   • Spec.summary  (endpoints, schemas, operationIds — no raw spec)           │
│   • RepoCodeowner (pattern, teams — no rawLine)                              │
│   • RepoChangeEvent      ← NEW                                               │
│   • ChangedFileSignal    ← NEW                                               │
│   • SpecChangeSignal     ← NEW                                               │
│   • DocInRepoChangeSignal← NEW (Phase 2)                                     │
│   • DocSource, ConfluencePage (hash + structuralFingerprint;                 │
│                                NO body in Phase 2)                           │
│   • DocCodeMatch, MatchSignal, MatchDecisionLog                              │
│   • DocFreshnessState (with evidenceEventIds[], evidenceSignalIds[])         │
│   • DocUpdateProposal (relatedEventIds[]; not commit bodies)                 │
│   • ServiceNode, ServiceEdge                                                 │
│   • SourceFetchAudit  ← NEW                                                  │
│   • TrailEvent (capped arrays)                                               │
└──────────────────────────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────────────────────────┐
│  ZONE B — EPHEMERAL PROCESSING (in-memory only, lifetime ≤ 1 job)            │
│                                                                              │
│   • OpenAPI/AsyncAPI raw spec (before/after)                                 │
│   • CODEOWNERS raw text                                                      │
│   • Doc-in-repo raw markdown                                                 │
│   • Confluence page body (during matching only)                              │
│   • ASTs from tree-sitter / regex parsers                                    │
│   • LLM prompts assembled for Claude                                         │
│                                                                              │
│   ── ALL routed through withEphemeralFetch() ──                              │
│   ── exit of stack frame = dropped reference + GC ──                         │
│   ── audit row written for every fetch ──                                    │
└──────────────────────────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────────────────────────┐
│  ZONE C — NEVER STORED (anywhere, by design)                                 │
│                                                                              │
│   ✗ Raw source files                                                         │
│   ✗ Raw OpenAPI/AsyncAPI spec text                                           │
│   ✗ Raw CODEOWNERS file                                                      │
│   ✗ Confluence page body (after Phase 2)                                     │
│   ✗ Diffs / patches / hunks (only normalized op-level signals)               │
│   ✗ Full git commit message bodies (only headline ≤200 chars)                │
│   ✗ Repo archives, tarballs, clones                                          │
│   ✗ GitHub installation tokens                                               │
│   ✗ LLM prompt bodies (only decision + signal IDs that fed it)               │
│   ✗ /tmp/* files containing customer data                                    │
└──────────────────────────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────────────────────────┐
│  ZONE D — RETENTION (Phase 2; per-org configurable)                          │
│                                                                              │
│   RepoChangeEvent          → default 365 days, then purge                    │
│   ChangedFileSignal        → cascade with parent event                       │
│   SpecChangeSignal         → cascade with parent event                       │
│   SourceFetchAudit         → default 90 days                                 │
│   TrailEvent               → default 365 days                                │
│   MatchDecisionLog         → indefinite (compliance)                         │
│   DocFreshnessState        → live (mirrors current truth)                    │
│   DocUpdateProposal        → indefinite while open; 90d after close          │
└──────────────────────────────────────────────────────────────────────────────┘
```

---

## Diagram 4 — Trust & Audit Boundary

```
                ┌───────────────────────────────────────┐
                │       ┌─────────────┐                 │
                │       │  GitHub     │                 │
                │       └──────┬──────┘                 │   (1) Least-priv App:
                │              │ token (15 min TTL)     │       contents:read,
                │              │ minted on demand,      │       pull_requests:read,
                │              │ never persisted        │       metadata:read,
                │              ▼                        │       members:read
                │     ┌──────────────────┐              │
                │     │ github.client.ts │              │
                │     └──────┬───────────┘              │
                │            │                          │
   ┌────────────┼────────────┼──────────────────────────┼─────────────┐
   │            │            │                          │             │
   │  TRUST     │   ╔════════▼═══════════════╗          │             │
   │  GATE      │   ║  withEphemeralFetch()  ║◄── (2) ALL raw-content │
   │  (cannot   │   ║  ─────────────────     ║         reads MUST go  │
   │   bypass)  │   ║  • execute fetch       ║         through here   │
   │            │   ║  • run process(content)║                        │
   │            │   ║  • drop reference      ║                        │
   │            │   ║  • write audit row     ║                        │
   │            │   ╚════════╤═══════════════╝                        │
   │            │            │                                        │
   │            │            ▼                                        │
   │            │   ┌──────────────────┐                              │
   │            │   │ Signal extractor │  (deterministic, code-only)  │
   │            │   └────────┬─────────┘                              │
   │            │            │                                        │
   │            │            ▼ normalized signals                     │
   │            │   ┌──────────────────┐                              │
   │            │   │   Postgres       │ (3) Postgres write           │
   │            │   │   (orgId-scoped) │     allowed; raw content     │
   │            │   └──────────────────┘     blocked at column        │
   │            │                            level (schema test)      │
   │            │                                                     │
   │   ╔════════▼═══════════════╗                                     │
   │   ║   SourceFetchAudit     ║◄── (4) every fetch produces a row;  │
   │   ║   ─────────────        ║       customer-visible at           │
   │   ║   provider, resource,  ║       /api/v1/audit/source-fetches  │
   │   ║   bytes, durationMs,   ║                                     │
   │   ║   retainedUntil: null  ║                                     │
   │   ║   = "dropped after job"║                                     │
   │   ╚════════════════════════╝                                     │
   │                                                                  │
   │  TRUST GATE INVARIANTS                                           │
   │  ─────────────────                                               │
   │  • LLM cannot auto-link    (cap weight 0.7, decide() rule)       │
   │  • LLM cannot mutate state (only suggests)                       │
   │  • LLM input never carries source code (Phase 1 audit)           │
   │  • LLM disabled per-org via setting (Phase 2)                    │
   │  • Schema test in CI fails if any new column matches             │
   │    /(content|body|raw|diff|patch|snippet)/i without              │
   │    explicit reviewer approval                                    │
   │                                                                  │
   └──────────────────────────────────────────────────────────────────┘
                              │
                              ▼ outbound
                ┌───────────────────────────┐
                │   Anthropic Claude        │
                │   ─────────────           │
                │   inputs allowed:         │
                │     • doc titles          │
                │     • commit headlines    │
                │     • signal summaries    │
                │   inputs forbidden:       │
                │     • source code         │
                │     • spec bodies         │
                │     • doc bodies (Ph2)    │
                └───────────────────────────┘
```

---

## Implementation status (canonical — finalized 2026-05-02)

Decision rules (weights, thresholds, BREAKING_SET, examples) live in `project_freshness_decision_logic.md`. Constants are not duplicated here.

### Phase 1 — 18/18 SHIPPED

Plug data leaks (P1.1a-c), audit trail (P1.5a-d: `withEphemeralFetch` + `SourceFetchAudit` + `/audit/source-fetches` endpoint + CI guard), event log (P1.2a-c: `RepoChangeEvent` + `ChangedFileSignal` + classifier + push webhook), spec-first signals (P1.3a-b: `SpecChangeSignal` + `extractSpecDiff`), freshness v2 (P1.4a-f: 4-filter chain + event-driven proposals + worked-example regression suite + UI evidence list + Limitations page + relatedCommits deprecated).

Plus mid-phase additions: P1.2d (RepoChangeEvent backfill on ingest + `repoIds` filter — `9ee0db4`) and a granular sync-progress fix (`c7b2bd0`).

### Phase 2 — 10/10 SHIPPED

| Ticket | Commit | Surface |
|---|---|---|
| P2.1 | `34f1728` | ConfluencePage.content → structuralFingerprint + ephemeral fetch |
| P2.2 | `691c519` | Confluence webhook receiver + processConfluencePageEvent |
| P2.3 | `1be48a9` | DocInRepoChangeSignal for README + docs/** |
| P2.4 | `7b5fa42` | OrganizationSettings infrastructure (also delivers P2.5, P2.6) |
| P2.5 | (P2.4) | Per-org RELEVANCE_THRESHOLD override |
| P2.6 | (P2.4) | Per-org DRIFTING_MAX_DAYS override |
| P2.7 | `06559a8` | Per-org retention TTLs + nightly reaper |
| P2.8 | `7627796` | Commit-kind downweight (refactor/chore × 0.5) |
| P2.9 | `28b4860` | DocSource.evergreen opt-out |
| P2.10 | `f586bc4` | Org-level noLLMMode |
| (audit) | `3269457` | P2 integration test gap-fill |

### Phase 3 — 12/17 SHIPPED, 5 OPEN

#### 3.A — Frontend — 4/4 ✅

| Ticket | Commit | Surface |
|---|---|---|
| P3.A.1 | `262ef66` | Freshness tuning panel (Settings) |
| P3.A.2 | `504864b` + `8cb3ac6` | Evergreen toggle in DetailPanel |
| P3.A.3 | `e0c13a9` | Confluence webhook setup status surface |
| P3.A.4 | `50bfd74` + `a641f2c` | Data retention card |

#### 3.B — Backend — 5/7 ✅, 2 OPEN

| Ticket | Status | Detail |
|---|---|---|
| P3.B.1 | 🔓 OPEN | **Auto-subscribe Confluence webhooks on OAuth callback.** Gated on adding `manage:configuration:confluence` to the Atlassian OAuth scope set — existing customers must re-consent. Code can be drafted with mocked tests, but the live POST `/wiki/rest/api/webhooks` call isn't verifiable without an Atlassian admin instance. **Manual workaround in place** via P3.A.3 (UI) + P3.C.4 (runbook). |
| P3.B.2 | 🔓 OPEN | **Per-org webhook secrets.** Coupled to P3.B.1 — the per-org secret is generated and stored at subscription time on `ConfluenceConnection.webhookSecret` (encrypted). Today's receive-side uses a global `CONFLUENCE_WEBHOOK_SECRET` env var. |
| P3.B.3 | ✅ `b95ca88` + `35611da` | Drop `FreshnessScore.relatedCommits`. |
| P3.B.4 | ✅ `7555967` | Stale-sync reaper for `SyncJob.status='active'`. |
| P3.B.5 | ✅ `26b92c4` | Spec differ extension — full `BREAKING_SPEC_CHANGES` set. |
| P3.B.6 | ✅ `027a5ce` | ADF parser path for fingerprint extractor. |
| P3.B.7 | ✅ `c24cd78` + `6c307f3` | Persist retention sweep history (added mid-flight when 3.A.4 surfaced the gap). |

#### 3.C — Production cutover — 1/4 ✅, 3 OPEN

| Ticket | Status | Detail |
|---|---|---|
| P3.C.1 | 🔓 OPEN | **Migration squash.** Should be the **last step** before merging `dev-engine-redesign` → main. Branch carries ~17 incremental migrations now (Phase 1 + Phase 2 + Phase 3 additions). Premature to squash while items are still landing. |
| P3.C.2 | 🔓 OPEN | **ConfluencePage.content → fingerprint backfill.** Production-only — engine_redesign DB has nothing to backfill. One-shot job: read each row, compute fingerprint, persist; then drop the `content` column in a follow-up migration. |
| P3.C.3 | 🔓 OPEN | **Retention reaper dry-run window.** Production-only. Run the reaper for one week with `deleteMany` swapped for `count` and log to Slack before enabling actual deletes. Guards against a misconfigured TTL nuking history silently. |
| P3.C.4 | ✅ `cebd8bb` | Confluence webhook manual-setup runbook (`antatlas-api/docs/runbooks/confluence-webhooks.md`). |

#### 3.D — Test hardening — 2/2 ✅

| Ticket | Commit | Surface |
|---|---|---|
| P3.D.1 | `f7e1e0c` | Schema column trust gate (no name matching `/(content\|body\|raw\|diff\|patch\|snippet)/i` outside the allow-list). |
| P3.D.2 | `f7e1e0c` | DocInRepoChangeSignal upsert idempotency test. |

---

## Ownership for the 5 open items

**Backend engineering — 3.B.1 + 3.B.2 (couple together):**
- Add `manage:configuration:confluence` (or successor) to `confluence.service.ts` SCOPES, ship a "re-consent required" notice in the dashboard.
- Implement subscribe/unsubscribe service functions; store `webhookId` + encrypted `webhookSecret` on `ConfluenceConnection`.
- Switch the receive-route signature verification from the global env var to per-org secret lookup.
- Mocked unit tests are sufficient for code review; live verification happens at deploy alongside the first customer who re-consents.
- Once shipped: P3.A.3's "Manual setup required" pill becomes dynamic; P3.C.4 runbook stays as a fallback for legacy customers who haven't re-consented yet.

**Rollout DRI — 3.C.1, 3.C.2, 3.C.3 (sequential during cutover window):**
1. C.3 first: a week-long retention dry-run with deletes swapped for counts, results to Slack. If counts look surprising, fix per-org TTLs before going live.
2. C.2 second: backfill `ConfluencePage.structuralFingerprint` from existing `content` rows, then drop the `content` column. Schedule during a low-edit window.
3. C.1 last: squash all `dev-engine-redesign` migrations into one, merge to main.

---

## Patterns explicitly NOT chosen (final, post-engine-redesign)

- Customer-side worker — operationally heavy; revisit only on enterprise demand.
- Full code embedding / vector index — data-retention exposure too high.
- BYOK (Bring Your Own Key) — compliance-only ask; not a default path.
- Proposal auto-apply to Confluence — read-only stays the trust message.

---

## Current state — hot zones (diagnosed 2026-05-01)

The GitHub side is already ~80% metadata-only (no `git clone`, no archive download, ephemeral installation tokens, raw file content fetched and dropped). Real risks live in a small set of fields and behaviours:

| # | Field / Behaviour | Severity | What to do |
|---|---|---|---|
| 1 | `ConfluencePage.content` (full HTML/ADF body, indefinite) | HIGH | Replace with hash + `structuralFingerprint`; fetch body on demand |
| 2 | `/tmp/github_app_credentials.json` write in GitHub setup callback | HIGH | Return creds in HTTP response, never disk |
| 3 | `File.lastCommitMessage` (full multi-line body) | MEDIUM | Replace with `lastCommitMessageHeadline` (≤200 chars) |
| 4 | `FreshnessScore.relatedCommits` / `DocUpdateProposal.relatedCommits` JSON | MEDIUM | Reference event IDs, not embedded commit bodies |
| 5 | `TrailEvent.{changedFiles, affectedServices, affectedDocs}` unbounded JSON | MEDIUM | Cap to top-N |
| 6 | `RepoCodeowner.rawLine` (redundant — `pattern`+`teams` already cover) | LOW | Drop column |
| 7 | No data retention TTLs anywhere | MEDIUM | Per-org configurable in Phase 2 |
| 8 | `extractDependencies` re-fetches every parseable file every ingest | LOW | Move to delta-based via change events |
| 9 | No `RepoChangeEvent` / atomic event log | DESIGN GAP | Phase 1.2 — keystone |
| 10 | Only PR `closed+merged` webhook subscribed; no `push` | DESIGN GAP | Phase 1.2 — subscribe push |

Already correct (don't regress): no `git clone`, ephemeral tokens, AES-256-GCM for stored OAuth tokens (Confluence, Slack), all customer tables have `orgId` with cascade delete, LLM signals capped at 0.7 weight and cannot auto-link.

---

## Proposed Prisma data model (new + modified)

```prisma
// NEW — atomic change record (the keystone)
model RepoChangeEvent {
  id              String   @id @default(uuid())
  orgId           String
  repoId          String
  commitSha       String
  ref             String                       // "refs/heads/main"
  parentSha       String?
  authorLogin     String?
  authoredAt      DateTime
  receivedAt      DateTime @default(now())
  source          ChangeEventSource             // PUSH | PR_MERGE | BACKFILL
  prNumber        Int?
  fileSignals     ChangedFileSignal[]
  specSignals     SpecChangeSignal[]
  org             Organization @relation(...)
  repo            Repository   @relation(...)
  @@unique([orgId, repoId, commitSha])
  @@index([orgId, authoredAt])
  @@index([orgId, repoId, authoredAt])
}
enum ChangeEventSource { PUSH PR_MERGE BACKFILL }

// NEW — per-file classification. NO content, NO diff.
model ChangedFileSignal {
  id           String   @id @default(uuid())
  orgId        String
  eventId      String
  filePath     String
  changeKind   FileChangeKind                  // ADDED REMOVED MODIFIED RENAMED
  category     FileCategory                    // API SCHEMA DOC TEST CONFIG INFRA OTHER
  weight       Float
  event        RepoChangeEvent @relation(...)
  @@index([orgId, eventId])
  @@index([orgId, category])
}
enum FileChangeKind { ADDED REMOVED MODIFIED RENAMED }
enum FileCategory   { API SCHEMA DOC TEST CONFIG INFRA OTHER }

// NEW — deterministic, normalized contract change.
model SpecChangeSignal {
  id           String   @id @default(uuid())
  orgId        String
  eventId      String
  specId       String
  changeType   SpecChangeType
  pointer      String                          // JSON-pointer or "METHOD /path"
  before       Json?                           // ≤2KB normalized fragment, NOT raw spec
  after        Json?
  event        RepoChangeEvent @relation(...)
  spec         Spec            @relation(...)
  @@index([orgId, specId])
  @@index([orgId, changeType])
}
enum SpecChangeType {
  ENDPOINT_ADDED ENDPOINT_REMOVED
  PARAM_ADDED PARAM_REMOVED PARAM_REQUIRED_ADDED
  RESPONSE_SHAPE_CHANGED
  SCHEMA_FIELD_ADDED SCHEMA_FIELD_REMOVED SCHEMA_FIELD_TYPE_CHANGED
  AUTH_REQUIREMENT_CHANGED
}

// NEW — explicit per-fetch audit. Customer-visible.
model SourceFetchAudit {
  id            String   @id @default(uuid())
  orgId         String
  jobId         String
  jobName       String
  provider      String                         // "github" | "confluence"
  resource      String                         // path or pageId
  bytes         Int
  durationMs    Int
  result        String                         // "ok" | "empty" | "error"
  fetchedAt     DateTime @default(now())
  retainedUntil DateTime?                      // null = "in-memory only, dropped after job"
  @@index([orgId, fetchedAt])
}

// MODIFIED
model File {
  // ADD:    lastCommitMessageHeadline String?  (≤200 chars)
  // REMOVE: lastCommitMessage
}
model RepoCodeowner {
  // REMOVE: rawLine
}
model FreshnessScore {
  // REMOVE: relatedCommits  (recompute from RepoChangeEvent)
  // KEEP:   changeSummary
}
model DocUpdateProposal {
  // CHANGE: relatedCommits Json?  →  relatedEventIds String[]
}
model ConfluencePage {
  // ADD (Phase 1):    structuralFingerprint Json?
  // REMOVE (Phase 2): content
}
model DocFreshnessState {
  // ADD: evidenceEventIds  String[]
  // ADD: evidenceSignalIds String[]
}
```

---

## Freshness algorithm (replaces pure-date logic)

Current logic: `max(codeLastChangedAt, specLastChangedAt) > docLastUpdatedAt → drifting (≤30d) | stale (>30d)`. Per-file commit dates only; no change-impact weighting; missing breaking-spec-change detection.

New logic per `DocCodeMatch m` where `status ∈ {auto_linked, confirmed}`:

```
relevant_events = RepoChangeEvent
                    ∩ paths under m.repoId / m.specId
                    ∩ category weight ≥ THRESHOLD_LOW (=0.4)
                    ∩ authoredAt > m.docSource.lastUpdatedAt
spec_breaks     = SpecChangeSignal
                    ∩ specId = m.specId
                    ∩ changeType ∈ BREAKING_SET
                       (ENDPOINT_REMOVED, PARAM_REQUIRED_ADDED,
                        RESPONSE_SHAPE_CHANGED, AUTH_REQUIREMENT_CHANGED)

IF spec_breaks.exists:                           state = stale  (reason: breaking spec)
ELIF relevant_events.empty:                      state = fresh
ELIF days(latest_event - lastUpdatedAt) ≤ 30:    state = drifting
ELSE:                                            state = stale
IF m.status NOT IN trusted OR no events covered: state = unknown

DocFreshnessState.evidenceEventIds  = relevant_events.ids
DocFreshnessState.evidenceSignalIds = spec_breaks.ids
```

Default category weights (per-org overridable in Phase 2): API=1.0, SCHEMA=0.9, DOC=0.6, CONFIG=0.4, INFRA=0.3, OTHER=0.5, TEST=0.1.

UI evidence rendering: every state shows a list of bullets, each linking back to a deterministic persisted record (commit/PR or SpecChangeSignal). No "Claude said so".

---

## GitHub App permissions

| Permission | Mode | Reason |
|---|---|---|
| `metadata` | read | mandatory baseline |
| `contents` | read | tree, on-demand spec/CODEOWNERS/doc-in-repo |
| `pull_requests` | read | PR file lists, blast radius |
| `members` | read (org) | resolve CODEOWNERS team membership |
| `actions` | read (OPT-IN) | CI status as freshness input — default OFF |
| `checks` | read (OPT-IN) | same as actions — default OFF |
| `issues` | read (OPT-IN) | tie issues→docs — default OFF |
| `contents` | write | **NEVER** |
| `administration` | any | **NEVER** |
| `secrets` | any | **NEVER** |
| `pull_requests` | write | only when proposal-apply ships, even then per-PR opt-in |

Webhook events: `push`, `pull_request`, `installation`, `installation_repositories`, `repository`, `member`.

---

## Test plan (Phase 1)

**Unit:** `classifyChange` path→category table-driven coverage; `extractSpecDiff` fixture pair per `SpecChangeType`; freshness state machine truth table; `withEphemeralFetch` content-not-retained assertion.

**Integration:** push webhook → `RepoChangeEvent` + signals end-to-end; spec breaking change → matched doc flips to stale within one job; PR merge → `TrailEvent` preserved (no regression); org delete → cascade through events/signals/audit.

**Security / data retention:**
- assert no `Spec` raw content column
- assert no `RepoChangeEvent` content/diff column
- assert `SourceFetchAudit` row exists for every `withEphemeralFetch` call
- assert `lastCommitMessage` column dropped post-migration
- grep test in CI: `/tmp/github_app_credentials.json` write absent
- schema snapshot test: any new column matching `/(content|body|raw|diff|patch|snippet)/i` requires explicit reviewer approval

**Regression:** existing freshness states match (within tolerance) post-migration; existing `MatchDecisionLog` rows still readable; `processWebhook` PR-merge path produces identical `TrailEvent`.

**Edge cases:** push payload >3000 files (fall back to `compare`); force-push (parent SHA mismatch); repo rename mid-flight; spec moved (rename detection); spec invalid YAML at HEAD; concurrent push events same repo (idempotency on `(orgId,repoId,commitSha)` unique).

---

## Risks & trade-offs (be honest)

**Cannot detect:**
- Semantic refactors that preserve API but change behaviour
- Cross-repo type/schema breakage (no cross-repo dependency tracking)
- Breaking changes in repos without OpenAPI specs
- Docs that live outside Confluence/in-repo (chat, video, private wikis)

**False positives** (says "drifting" when fine):
- Comment-only / whitespace edits in API files
- Cross-monorepo refactors (import reordering)
- Evergreen / aspirational docs (need per-doc opt-out)

**False negatives** (says "fresh" when not):
- Behaviour-only changes in non-spec'd APIs
- Wrong-repo match → freshness computed against wrong repo
- Breaking change classified as `chore` / `fix` heuristic miss

**Customer opt-in required for:**
- `push` webhook (some orgs disallow)
- Sending Confluence body to LLM at any point (`MATCHING_LLM_MODE`)
- LLM-based doc generation (already opt-in; verify)

**Enterprise pilot blockers:**
- No data retention controls (current)
- No customer-visible audit log of source fetches (current)
- No "no-LLM" mode (current)
- `/tmp/github_app_credentials.json` write — automatic disqualifier in any vendor security review (current)
- Confluence body deletion path on org disconnect — verify cascade behaviour
