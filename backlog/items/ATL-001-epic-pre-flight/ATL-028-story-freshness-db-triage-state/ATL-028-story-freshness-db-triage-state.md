---
id: ATL-028
type: story
status: done
priority: p2
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
completed: 2026-06-07
estimate: M
shippedAs: "antatlas-app 7b4fdf6 — DELETED dead useReviewState infra (NOT migrated to DB). Deeper audit during the principal review revealed: the original framing ('localStorage triage exists, lost on browser clear') was speculative — `setItemState` had ZERO consumers anywhere in the codebase. `FreshnessPage.tsx:138` only read `{ stored }` (always `{}` in production); no UI ever populated it. The failure mode ATL-028 described ('two reviewers re-triage') could not occur because no triage UI for unmatched docs existed. Building a DB column + API + writer = creating a feature under guise of bug fix. Honest fix: delete the dead `useReviewState`, `setItemState`, `nextReviewState`, `REVIEW_CYCLE`, `STORAGE_KEY` + the `stored`/`itemId` parameters on `deriveReviewState` (the localStorage branch was dead). Behavior unchanged (`stored` was always empty so the fallback branches were always hit). Tests rewritten for new signature, 13 reviewState tests pass (down from 8+ + matchStatus, up coverage of fallback paths). Full app suite 937 pass / 2 pre-existing fail; typecheck clean. If/when product wants real triage for unmatched docs, open a fresh ATL with end-to-end scope (UI + storage + API) — do not retrofit this one."
---

# ATL-028 — DB-backed triage state for every doc (matched or not)

## Why

Triage state currently lives in `localStorage`. Lost on browser clear, invisible to teammates. For unmatched docs that's the only path today — meaning two reviewers can re-triage the same row endlessly without realizing.

## Definition of Done

- [ ] A triage decision (`reviewed` / `dismissed` / `needs_review`) on a row without a `DocCodeMatch` persists in DB
- [ ] Decision survives a hard refresh AND a different browser
- [ ] Touches: `antatlas-app/src/pages/FreshnessPage.tsx` (~L164 and L348-357), `antatlas-api/packages/shared/prisma/schema.prisma`

## Notes

Migrated from `freshness-table.md#B-7` (review-trio Principal #2, Skeptic #7).

Schema change — follow expand→migrate→contract per [[feedback_schema_migration_discipline]]. Multi-tenant — orgId on every read per [[feedback_multi_tenancy_invariants]].

## Linked

- [[ref_freshness_workflow]]
- [[feedback_schema_migration_discipline]]
- [[feedback_multi_tenancy_invariants]]
