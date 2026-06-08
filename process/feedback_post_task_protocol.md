---
name: Post-task protocol
description: After every implementation task on AntAtlas, run tests + add tests + typecheck + verify trust model + summarize. Auto-advance through ordered backlogs unless the user asks to stop.
type: feedback
last_validated: 2026-06-08
originSessionId: a0951db7-7acd-4f28-971e-a81f8a6e6a5a
---
After completing any implementation task on AntAtlas:

1. Run relevant tests (vitest in `packages/api`, `packages/worker`, and frontend).
2. Add or update tests covering the changed behaviour.
3. Run typechecking/linting (`pnpm --filter <pkg> typecheck`, `pnpm lint` if it exists).
4. Double-check the implementation matches the product trust model — explicitly verify confidence thresholds, evidence preservation, review-state gating, and explainability surfaces.
5. Summarize, in this exact order:
   - files changed
   - tests added
   - risks remaining
   - next recommended task

**On auto-advance:** When working through an ordered backlog (e.g. Phase 1 of the engine redesign, the 14-priority matching rebuild), continue to the next item automatically after the summary unless:
- The user has said "stop after each step" / "don't proceed without asking" *in this session*, or
- A test, typecheck, or trust-model check failed (then stop and report).

**On commits (added 2026-05-01 by user instruction "и дальше делай на каждую задачу отдельный коммит"):** Each task gets its own commit. Don't accumulate multiple tickets into a single commit. Run `git add <specific-files>` per ticket; never `git add -A` blindly. Commit message format: `<type>(<scope>): <ticket-id> — <imperative summary>` (e.g. `feat(worker): P1.2b — push webhook handler + processPushEvent job`).

**Why:** Updated 2026-05-01 — user instruction "proceed without asking me" during the engine-redesign Phase 1 backlog work. Earlier guidance was "stop after each step"; that has been superseded for ordered-backlog sessions. The 5-item summary + green checks remain non-negotiable; only the trailing pause was lifted.

**Reaffirmed 2026-05-14:** user re-asserted the 5-step post-task protocol verbatim (run tests → add tests → typecheck/lint → verify trust model → summarize files/tests/risks/next). The auto-advance + commit-per-task addenda are still active unless explicitly reversed.

**How to apply:** If the user briefs an ordered backlog and gives no "stop after each" qualifier, chain through items. If they brief a single task or say "do X next" without referencing a list, treat as a single-task brief and stop after summary. Always stop on failure regardless of mode.
