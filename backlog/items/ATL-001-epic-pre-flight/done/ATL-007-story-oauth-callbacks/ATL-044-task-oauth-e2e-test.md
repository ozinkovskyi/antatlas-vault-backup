---
id: ATL-044
type: task
status: done
priority: p2
area: eng
parent: ATL-007
created: 2026-06-07
updated: 2026-06-07
completed: 2026-06-07
estimate: S
shippedAs: "antatlas-api ecdc4e8 — packages/api/src/__tests__/e2e/onboarding-flow.test.ts — chained user-journey E2E: create org → install URL → github callback → confluence auth-url → confluence callback → freshness refresh via Fastify inject(); asserts A4 attribution on both connections + token encryption-at-rest + INGEST_CONFLUENCE + INGEST_REPOS enqueued. Full API suite 670/670 green."
---

# ATL-044 — OAuth E2E regression test (fresh user → install → connect → ingest)

## Why

[[ATL-007-story-oauth-callbacks]] shipped (real OAuth flow, tokens encrypted at rest, A4 attribution split) — but the final DoD item ("E2E test: fresh user can install GitHub App, connect Confluence, see first ingest") was not landed at closeout time. The individual route+service tests cover each step in isolation; the chained user-journey test does not exist.

This task closes that gap so a regression in ANY step of the onboarding journey (org create → GitHub install → Confluence connect → ingest enqueue) fails CI before it ships.

## Definition of Done

- [ ] New test file `packages/api/src/__tests__/e2e/onboarding-flow.test.ts`
- [ ] Single user-journey test drives the full sequence via Fastify `.inject()`:
  1. Create org via `POST /api/v1/orgs`
  2. Get install URL via `GET /api/v1/github/install-url`
  3. Simulate GitHub installation callback `POST /api/v1/github/callback`
  4. Get Confluence OAuth URL via `GET /api/v1/confluence/auth-url`
  5. Simulate Atlassian callback `GET /api/v1/confluence/callback?code=...&state=...`
  6. Trigger first ingest via `POST /api/v1/freshness/refresh`
- [ ] Assertions at each step:
  - GitHubConnection upserted with A4 attribution (`originallyConnectedByClerkUserId` set to first user, `lastRefreshedByClerkUserId` matches)
  - ConfluenceConnection upserted with encrypted tokens (`encryptedAccessToken` and `encryptedRefreshToken` non-null, distinct from plaintext)
  - `INGEST_CONFLUENCE` and `INGEST_REPOS` jobs enqueued on `freshness/refresh`
- [ ] Test follows existing mock conventions (`buildTestServer`, hoisted Prisma + bullmq + ioredis mocks)
- [ ] No new mock services beyond what `github.routes.test.ts` + `confluence.routes.test.ts` already define

## Notes

This is an API-level integration test, not a browser-driven E2E (Playwright). A full browser flow would require live OAuth app credentials and a dev DB — out of scope for this CI guard. The API-level chain catches the regression class that matters most: a refactor that breaks one step in the journey while leaving the per-step unit tests green.

## Linked

- [[ATL-007-story-oauth-callbacks]] (closes the final DoD item)
- [[feedback_test_strategy]] (two-org / chained-journey patterns)
