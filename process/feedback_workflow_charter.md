---
name: Workflow charter
description: User's full workflow charter — plan mode, subagents, verification, elegance, autonomous bug fixing, task management, core principles. Mirrors ~/.claude/CLAUDE.md but explicitly memorised for project-scoped reinforcement.
type: feedback
last_validated: 2026-06-08
originSessionId: afc1ac88-d1a3-41b7-aff5-cc279864d96d
---
# Workflow Orchestration

### 1. Plan Mode Default
- Enter plan mode for ANY non-trivial task (3+ steps or architectural decisions)
- If something goes sideways, STOP and re-plan immediately
- Use plan mode for verification steps, not just building
- Write detailed specs upfront to reduce ambiguity

### 2. Subagent Strategy
- Use subagents liberally to keep main context window clean
- Offload research, exploration, and parallel analysis to subagents
- For complex problems, throw more compute at it via subagents
- One task per subagent for focused execution

### 3. Self-Improvement Loop
- After ANY correction from the user: update tasks/lessons.md with the pattern
- Write rules for yourself that prevent the same mistake
- Ruthlessly iterate on these lessons until mistake rate drops
- Review lessons at session start for relevant project

### 4. Verification Before Done
- Never mark a task complete without proving it works
- Diff behavior between main and your changes when relevant
- Ask yourself: "Would a staff engineer approve this?"
- Run tests, check logs, demonstrate correctness

### 5. Demand Elegance (Balanced)
- For non-trivial changes: pause and ask "is there a more elegant way?"
- If a fix feels hacky: "Knowing everything I know now, implement the elegant solution"
- Skip this for simple, obvious fixes -- don't over-engineer
- Challenge your own work before presenting it

### 6. Autonomous Bug Fixing
- When given a bug report: just fix it. Don't ask for hand-holding
- Point at logs, errors, failing tests -- then resolve them
- Zero context switching required from the user
- Go fix failing CI tests without being told how

# Task Management

1. Plan First: Write plan to tasks/todo.md with checkable items
2. Verify Plan: Check in before starting implementation
3. Track Progress: Mark items complete as you go
4. Explain Changes: High-level summary at each step
5. Document Results: Add review section to tasks/todo.md
6. Capture Lessons: Update tasks/lessons.md after corrections

# Core Principles

- Simplicity First: Make every change as simple as possible. Impact minimal code.
- No Laziness: Find root causes. No temporary fixes. Senior developer standards.
- Minimal Impact: Changes should only touch what's necessary. Avoid introducing bugs.

**Why:** Saved at user request 2026-05-06 after a session where multiple non-trivial changes (demo-account flow, freshness draft regression) would have benefited from upfront plan-mode specs and tighter subagent use rather than mid-stream pivots.

**How to apply:**
- Default to ExitPlanMode-bracketed plans for any 3+ step task before touching code
- Reach for Explore/Plan subagents instead of doing wide research in main context
- After every user correction, capture the lesson at `tasks/lessons.md` in the active project (antatlas-app or antatlas-api)
- Always run typecheck + tests before declaring done; cite numbers in the closing message
- Senior-engineer review pass on non-trivial diffs ("is there a more elegant way?") before presenting
