---
id: ATL-045
type: story
status: todo
priority: p3
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
estimate: M
---

# ATL-045 — Freshness transition timeline UI on DetailPanel

## Why

Split from [[ATL-034-story-freshness-event-state-log]] (closed 2026-06-07). The backend half of ATL-034 is already in place: `DocFreshnessStateTransition` (schema.prisma:1217) carries `orgId`, `docSourceId`, `fromState`, `toState`, `transitionedAt`, plus `triggerEventId` / `triggerSignalId` (richer than ATL-034's originally-specified `reason` string). `persistDocFreshness.ts:150` writes a row on every state change. So the audit story is fully captured server-side — the missing piece is reading + rendering it on the dashboard.

Customer ask the backend already answers: "Why did this doc flip last week?" — what's missing is the surface to surface the answer.

## Definition of Done

- [ ] New API endpoint `GET /api/v1/freshness/pages/:pageId/transitions` returns the last N transitions ordered by `transitionedAt desc`, joined to the triggering event/signal for human-readable context
- [ ] DetailPanel renders a Timeline section: each row shows `fromState → toState`, when, the trigger reason (commit headline / signal type), and a link to the underlying evidence
- [ ] Empty state when no transitions: "No state changes recorded yet" — distinguishable from "couldn't load"
- [ ] Tests cover: empty timeline, single transition, multi-transition ordering, evidence-link click-through

## Notes

- ATL-034 had two DoD bullets; bullet 1 (schema + worker write) was already shipped prior to discovery during 2026-06-07 relevance audit. This task carries bullet 2 (UI timeline) as standalone work.
- The DoD field `reason` from ATL-034 is **superseded** by triggerEventId/triggerSignalId — the timeline renders by joining to those rather than reading a denormalised string.

## Linked

- [[ATL-034-story-freshness-event-state-log]] (parent — backend half)
- [[ref_freshness_workflow]]
