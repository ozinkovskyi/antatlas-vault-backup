---
name: feedback-solid
description: "Apply SOLID + DRY to AntAtlas code with concrete examples grounded in the codebase: doc providers, parsers, modelForRole, integration clients. The standard, not a slogan."
metadata:
  node_type: memory
  type: feedback
  last_validated: 2026-06-08
---

SOLID is not a slogan or a hiring filter — it is the discipline that lets a 42-model multi-tenant SaaS evolve without rewrites. AntAtlas already has SOLID-correct examples worth copying; it also has surfaces where SOLID drift will become expensive. Apply pragmatically: do not abstract a one-shot script; do introduce the abstraction the third time a pattern recurs.

**Why:** AntAtlas 2026-06-07. Existing code shows the bar IS reachable: `modelForRole` (`packages/worker/src/integrations/claude.client.ts:7-39`) is a textbook DIP/OCP/ISR example — callers depend on an abstraction (`LlmRole`), implementation can change via env without code change, no caller knows model strings. `packages/shared/src/docProviders/` separates doc sources behind a common interface (OCP — adding Notion = new file, not edits across the codebase). `packages/worker/src/parsers/` follows the same shape per language. The drift risk: a future "let's just call Anthropic SDK directly here, it's faster" PR collapses these abstractions overnight.

**How to apply (AntAtlas-specific):**

- **SRP — Single Responsibility.**
  - A worker job does ONE stage (`computeFreshness` does not also generate drafts; that's why `generateDocUpdateDraft` exists separately).
  - A route handler does request shape → service call → response shape. Business logic lives in `packages/shared/` or in a service module, not inline.
  - A parser parses; a matcher matches; a scorer scores; a drafter drafts. Mixing them is the path to a 2000-line "freshness" file no one can change.
  - SMELL: a function name with "And" in it (`computeAndPersist`, `extractAndScore`).

- **OCP — Open/Closed.**
  - Adding a new doc source (Notion, Slab, Linear docs) = 1 new file in `docProviders/` implementing the existing interface. Zero changes to consumers. Test: can a junior engineer add a source without modifying 5 files? If no, the interface leaks.
  - Adding a new code language for parsing = 1 new file in `parsers/`. Same test.
  - Adding a new LLM role = 1 line in `modelForRole`. Same test.
  - Adding a new external integration = 1 new client in `integrations/` with the same shape (init, encrypted token storage, audit hooks).

- **LSP — Liskov Substitution.**
  - Every doc provider must honor the interface contract: same return shapes, same error taxonomy, no surprise side effects. A provider that returns `null` where the base returns `[]` breaks consumers silently.
  - Subclass inheritance is rare in AntAtlas (good — prefer composition). When you DO subclass, ensure substitutability — or use a discriminated union instead.

- **ISP — Interface Segregation.**
  - Job payloads are per-job, not a god-payload with optional fields. `ComputeFreshnessPayload` ≠ `GenerateDocUpdateDraftPayload`.
  - Service interfaces split by consumer: a route that needs `getDocById` shouldn't have to import a 12-method `DocService`. Split into `DocReader`, `DocWriter`, `DocLister`.

- **DIP — Dependency Inversion.**
  - High-level modules depend on abstractions (`LlmRole`, `DocProvider`, `Logger`), not concretions (`Anthropic`, `ConfluencePage`, `pino`).
  - `modelForRole` is the canonical example: drafter code asks for `"drafter"`, not `"claude-sonnet-4-6"`. Operator changes the mapping; code doesn't change.
  - In tests, this is what makes mocking outbound HTTP easy and mocking Prisma forbidden ([[feedback_test_strategy]]) — the abstraction is at the right level.

- **DRY — Don't Repeat Yourself (with judgment).**
  - Shared logic lives in `packages/shared`. API + worker both import from it. If the API has a copy of `decideFreshnessFromEvents` and the worker has another, the eventual divergence is a silent correctness bug.
  - Constants: `JOBS`, `BREAKING_SPEC_CHANGES`, `SCORE_SEVERITY` — single source of truth in `packages/shared`.
  - Schemas: every Zod schema lives once in `packages/shared/src/schemas/` (see [[feedback_type_safety_boundaries]]). Both producer and consumer import the same schema.
  - Anti-pattern: three lines of repetition is fine. Three different files doing the same DB lookup with different ad-hoc shapes is not.
  - Counter-pattern (avoid premature DRY): a "BaseJob" class trying to capture every job's shape. Each job is different enough that the abstraction leaks more than it saves.

**The standard to hold:** when reviewing a PR, ask "where does the next instance of this pattern go?" If the answer is "edit 5 files", the design is wrong. If the answer is "add 1 file implementing the interface", the design is right.

Linked: [[feedback_llm_cost_discipline]] (modelForRole as DIP exemplar), [[feedback_type_safety_boundaries]] (shared schemas = DRY), [[feedback_async_job_correctness]] (one job, one responsibility — SRP), [[feedback_multi_tenancy_invariants]] (repository pattern = DIP at the data layer).
