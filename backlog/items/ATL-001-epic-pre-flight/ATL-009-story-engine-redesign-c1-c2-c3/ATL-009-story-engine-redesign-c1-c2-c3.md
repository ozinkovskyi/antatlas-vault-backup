---
id: ATL-009
type: story
status: done
priority: p2
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-08
completed: 2026-06-08
target: 2026-07-12
shippedAs: "antatlas-api b251217 (P3.C.1 — squash 13 engine_redesign migrations into 20260504130000_engine_redesign_squash + runbook docs/runbooks/engine-redesign-merge.md) + 2980191 (P3.C.2 — ConfluencePage fingerprint backfill script + runbook) + 0589e1f (P3.C.3 — retention reaper dry-run + Slack ops summary). Discovered already on main during 2026-06-08 series-relevance audit (Pre-flight exit-gate scrub): all three commits reachable from main; schema.prisma has structuralFingerprint, content column gone; engine-redesign branch fully merged."
---

# ATL-009 — Engine Redesign Closeout: C.1 + C.2 + C.3 (Prod Cutover)

## Why

Last 3 of 5 open items from engine redesign — prod-cutover-gated with explicit ownership per [[project_engine_redesign_diagrams]]. Should land before scaling pilot traffic in [[ATL-003-epic-pilot-run|Pilot Run phase]].

## Definition of Done

- [x] C.1 closed (squash 13 incremental migrations into one)
- [x] C.2 closed (ConfluencePage.content → structuralFingerprint backfill; content dropped)
- [x] C.3 closed (retention reaper dry-run + Slack ops summary)
- [x] Production cutover verified (engine-redesign branch merged into main; no events stuck in old path)
- [x] Update [[project_engine_redesign_diagrams]] — all open C-items resolved (handled at the close itself)

## Audit-close note (2026-06-08)

Closed via series-relevance audit, not via a fresh implementation session. The work had already shipped on `main` weeks earlier:

| Ticket | Commit | Surface |
|---|---|---|
| C.1 | `b251217` | `20260504130000_engine_redesign_squash` (278 SQL lines, 13 incremental migrations removed) + `docs/runbooks/engine-redesign-merge.md` |
| C.2 | `2980191` | ConfluencePage fingerprint backfill script + runbook |
| C.3 | `0589e1f` | Retention reaper dry-run + Slack ops summary |

Verification commands run:
- `git branch --contains b251217 / 2980191 / 0589e1f` → all three reachable from `main`
- `grep -A 30 "^model ConfluencePage" packages/shared/prisma/schema.prisma` → `structuralFingerprint Json?` present, `content` column absent
- `grep -c "RepoChangeEvent" packages/shared/prisma/schema.prisma` → 11 (engine-redesign keystone model on main)
- `grep -rln "withEphemeralFetch" packages/worker/src` → `packages/worker/src/integrations/withEphemeralFetch.ts` + audit tests present

Pattern: same audit-close shape as [[ATL-031-story-doc-code-match-1to1-audit|ATL-031]] (schema already enforces) and [[ATL-034-story-freshness-event-state-log|ATL-034]] (backend already shipped). Captured in [[feedback_schema_vs_code_audit]].

## Linked

- [[project_engine_redesign_diagrams]]
- [[ATL-008-story-engine-redesign-b1-b2]] (sibling — still TODO, demoted to p3 same day)
- [[ref_freshness_workflow]] (downstream beneficiary)
- [[feedback_schema_vs_code_audit]] (audit-find pattern)
