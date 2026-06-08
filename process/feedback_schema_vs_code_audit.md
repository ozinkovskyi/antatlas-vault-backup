---
name: feedback-schema-vs-code-audit
description: When a DoD targets defensive or speculative code, FIRST verify whether the schema (or some other system layer) already enforces the invariant the code is redundantly checking. If yes, prefer a documentation close (code-comment + audit query) over a refactor that cascades through tests. Same pattern catches DoDs whose backend half was already shipped.
metadata:
  type: feedback
  last_validated: 2026-06-08
---

Some backlog items describe a "code smell" that is in fact defensive scaffolding from before a database constraint, type, or other system invariant was added. Other items describe "we need to ship X + Y" without realising X was already shipped in a prior session. The naive fix — refactor the code to match its true semantics, or build the new backend — can cascade through tests, mocks, and interface contracts that depended on the historical shape. The right answer is often a documentation close: code comment + audit query + frontmatter note that the apparent problem is already solved.

**Why:** AntAtlas 2026-06-07.

- **ATL-031:** asked to refactor `docCodeMatch.findFirst` + `orderBy: decidedAt desc` to `findUnique` for the read in `computeFreshness.ts`. Schema audit showed `@@unique([orgId, docSourceId])` on the model — only one row can exist per pair. The `findFirst` was historical defense; the `orderBy` was meaningless against a 1-row set. Refactoring to `findUnique` broke 12 existing tests because a sibling `docCodeMatch.findUnique({where:{id}})` call in `maybeCreateProposal` shared the same mock surface — argument-based mock dispatch would have been needed. The right answer: keep `findFirst`, add a code comment explaining the schema-enforced invariant, plus the audit SQL the DBA can run to confirm zero duplicates. ATL-031 closed as documentation-only with `status: done`.
- **ATL-034:** asked for "FreshnessEvent / state-transition log" — schema + worker + UI timeline. Audit during the relevance check revealed `DocFreshnessStateTransition` (schema.prisma:1217) was ALREADY in place with richer fields than the DoD requested (`triggerEventId` / `triggerSignalId` instead of a single `reason` string), and `persistDocFreshness.ts:150` writes a row in the same transaction as every freshness-state upsert. The backend half of the DoD was shipped before ATL-034 even entered the backlog. Closing ATL-034 with the audit finding + splitting the remaining UI half into a fresh story (ATL-045) was the honest move.

Both cases would have wasted 30-90 minutes on cascading refactors or duplicate backend work.

**How to apply:**

- **Trigger condition.** Any backlog item asking to refactor "defensive", "redundant", or "speculative" code; or to build infrastructure whose Why-section presumes that infrastructure doesn't already exist.
- **First action — schema/system audit.** Locate the authoritative enforcement layer for the invariant the code or DoD is targeting:
  - Schema constraint (`@@unique`, `@@check`, foreign key)
  - Type system narrowing
  - Validation middleware / Zod schema at the boundary
  - Existing shipped model + write path in a sibling file
- **Branch on finding:**
  - **Invariant already enforced or backend already shipped:** the code is harmless defense, or the DoD describes already-done work. Prefer a CODE COMMENT documenting the redundancy + an audit query / repro path the operator can run to confirm. Mark the item `done` with the audit finding in `shippedAs`.
  - **Invariant NOT enforced (or backend genuinely missing):** the code is real defense, or the DoD is real work. Either add the missing constraint (with migration) or proceed with the original scope.
- **When the refactor cost is non-trivial, prefer documentation.** Specifically: if the change cascades through ≥5 tests because of shared mock surfaces, the documentation close is almost always the right answer at p3/p2 priority. Refactor-vs-document is a judgment call at p1.
- **What this prevents.** Test cascades for purely cosmetic refactors. Duplicate backend work for DoDs whose premise outraced reality. Wasted hours on "fixing" code that was already correct under the schema.

**Counter-cases (when NOT to apply):**

- If the defense is performance-critical (e.g., paranoid retries in a billing path), keep the code AND add a test asserting the schema invariant holds — belt and suspenders.
- If the DoD is p0/p1 and the schema-vs-code mismatch could cause silent corruption, do the refactor even with test cascade cost.

Linked: [[feedback_schema_migration_discipline]] (when the constraint IS missing and you do need to add it), [[feedback_workflow_charter]] (no over-engineering), [[feedback_post_task_protocol]] (verification rigor).
