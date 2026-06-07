---
id: ATL-007
type: story
status: done
priority: p1
area: ops
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
target: 2026-06-21
completed: 2026-06-07
shippedAs: "real-system verification 2026-06-07 — code path complete (github.ts:94, 142, 402 + confluence.ts:59, 236), tokens encrypted at rest, A4 attribution split, env vars present; remaining E2E gap migrated to [[ATL-044-task-oauth-e2e-test]]"
---

# ATL-007 — Wire OAuth Callbacks (GitHub App + Confluence)

## Why

Currently mocked in OnboardingPage. Real pilots cannot onboard without working OAuth → blocks every story in [[ATL-002-epic-first-contact|ATL-002]].

Source: [[todo_oauth_setup]].

## Definition of Done

- [ ] GitHub App callback URL configured + GitHub App live in marketplace listing draft (or unlisted)
- [ ] Confluence OAuth app registered with Atlassian + callback URL configured
- [ ] OnboardingPage uses real OAuth flow (mock removed)
- [ ] E2E test: fresh user can install GitHub App, connect Confluence, see first ingest
- [ ] Delete [[todo_oauth_setup]] once shipped

## Notes

- Atlassian scope debate (per [[project_engine_redesign_diagrams]] B.1/B.2) intersects here — confirm minimal scopes before publishing the app.

## Linked

- [[todo_oauth_setup]]
- [[project_engine_redesign_diagrams]] (B.1, B.2 scope items)
- [[ATL-008-story-engine-redesign-b1-b2]]
