---
name: feedback-test-strategy
description: "Test pyramid for AntAtlas: integration > unit for data paths, golden tests for LLM and parser outputs, contract tests for job payloads, two-org tests for multi-tenancy. NEVER mock the database. Failing tests block merge."
metadata:
  node_type: memory
  type: feedback
  last_validated: 2026-06-08
---

Tests in AntAtlas exist to make refactoring safe and to catch the bug classes that production cannot debug after the fact. The shape of the pyramid is product-specific: heavy on integration (data flows through DB → worker chain → API), thin on isolated unit tests of pure functions, golden for non-deterministic outputs (LLM, parsers). The wrong shape — lots of unit tests on mocked Prisma calls — produces a green CI and a broken product.

**Why:** AntAtlas 2026-06-07. 124 test files exist, the worker chain has good integration coverage (`computeFreshness`, `meteredRecorder`, `workerSingletonGuard`, `runWithOrgLock`). The danger is drift: as new features ship under time pressure, the temptation is to write fast unit tests against mocked Prisma or mocked Anthropic. Those tests pass with code that doesn't work. The user's standing rule is to verify with real systems ([[feedback_post_task_protocol]]); this memory codifies it for tests specifically.

**How to apply:**

- **Integration tests use a real Postgres + real Redis.** `docker compose up` is the test prerequisite, not a nice-to-have. The test DB is reset per-test or per-suite (use savepoints, not mocks). Mocking Prisma to "make tests faster" produces tests that lie about what production does.
- **The only legitimate mocks:** outbound HTTP to third parties (Anthropic, GitHub, Confluence). Even there, prefer recorded fixtures (nock, msw, or hand-written response files) over inline mocks that drift from real shapes.
- **Multi-tenancy is tested with two orgs.** Every data-path test creates `orgA` + `orgB`, exercises the path under `orgA`, then verifies `orgB` sees nothing. This is the single most valuable test pattern for AntAtlas. Without it, a multi-tenancy regression ships green.
- **LLM-touching code uses golden tests.** Record a real Anthropic response once, commit the JSON fixture, replay in CI. Live calls in CI = surprise bills + flakiness + non-determinism. Update goldens explicitly when output changes; never silently regenerate to make a test pass.
- **Parsers (Go, Python, TS — `packages/worker/src/parsers/`) get fixture-based tests.** A real file goes in, an expected AST/extraction goes out. Add a new language? Add a fixture suite.
- **Job payloads are contract-tested.** Every job class has a test that constructs the payload, validates it through the Zod schema (see [[feedback_type_safety_boundaries]]), then runs the handler. Schema drift between producer and consumer = test failure, not prod incident.
- **Idempotency tests.** Every job runs twice in a row in tests; second run is a no-op or produces identical state. This is the cheap test that catches the expensive bug class.
- **Webhook tests verify signature handling explicitly.** Bad signature → 401, no side effects. Good signature → expected DB writes. `github.routes.test.ts` is the pattern to copy.
- **API tests use the full Fastify instance + Inject.** Not the route handler in isolation. Middleware (orgContext, requireRole) is part of the contract being tested.
- **No flaky tests tolerated.** A test that fails 1 in 20 runs is a bug. Fix it or delete it; flaky tests retrained-into-noise hide real failures.
- **Coverage is a diagnostic, not a target.** Don't gate on a coverage %. Gate on: every public route has a test, every job class has a test, every parser has a fixture suite, every shared utility has direct coverage.
- **`pnpm test` runs in CI on every PR; failing tests block merge.** Pre-merge run includes `pnpm typecheck` and `pnpm lint`. No `--no-verify`, no "I'll fix tests next PR".
- **Test names describe the behavior, not the function.** `it("rejects cross-org doc access")` > `it("findDoc")`. The name is the spec.

**The single test rule that prevents the most damage:** the two-org test pattern. Make it a snippet/template; require it on any PR touching data access.

Linked: [[feedback_multi_tenancy_invariants]] (two-org tests are the enforcement), [[feedback_async_job_correctness]] (idempotency tests), [[feedback_type_safety_boundaries]] (contract tests), [[feedback_post_task_protocol]] (always run tests before declaring done).
