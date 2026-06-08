---
name: feedback-orphan-process-hygiene
description: "Always discover-and-kill via pgrep, never trust .pids/ alone. Orphan workers consume half the BullMQ jobs and silently bypass any fix you just deployed."
metadata: 
  node_type: memory
  type: feedback
  last_validated: 2026-06-08
  originSessionId: 398379dd-bc08-44e2-bdc8-4ca75e89dc95
---

When restarting antatlas-api dev (api + worker), ALWAYS use `pnpm dev:restart` (which calls `scripts/dev-restart.sh`). NEVER `kill $(cat .pids/*.pid)` — that only kills the last-tracked PID. Orphan workers from prior interactive `pnpm dev:worker` sessions stay alive and BullMQ round-robins drafter/freshness jobs to them. Half your fixes will appear "not to work" because half the jobs hit a pre-fix worker.

**Why:** AntAtlas 2026-05-22. Spent two iterations (Wins #33 and #34) chasing phantom drafter abstain bugs. The fixes were correct, but BullMQ was routing ~50% of jobs to an orphan worker process (PID 8724, alive since 20:01:05, pre-Win-#31 code in memory). The orphan ran the OLD drafter logic so:
- Win #33's `local-id` strip never ran for those jobs
- Win #34's new `failedFind` diagnostics column stayed NULL (the old code didn't pass it)
- The user's "the fix didn't work" reports were correct AND the fixes worked — both were true, depending on which worker grabbed each job.

The orphan started under the OLD invocation pattern `node --env-file=.env packages/worker/dist/index.js` (via `scripts/service.sh`). My subsequent `pnpm dev:worker` restarts used the NEW pattern `node --env-file=../../.env --watch dist/index.js`. Both connect to the same Redis BullMQ queue; both pick up jobs. `service.sh`'s stop_service only kills its own tracked PID — it doesn't discover orphans from the other invocation pattern.

**How to apply:**
- Discover ALL antatlas dist processes via `ps -axo pid,command | awk '/packages\/(api|worker)\/dist\/index\.js/ || /--watch[[:space:]]+dist\/index\.js/'` BEFORE any restart, not just the `.pids/` content.
- The `pnpm dev:restart` script (`scripts/dev-restart.sh`) does this correctly: SIGTERM all matching procs, wait 5s, SIGKILL stragglers, verify clean, then start fresh.
- Before claiming "fix shipped, restart done", verify exactly TWO antatlas runtime processes are alive (one api, one worker) and the worker PID matches what the latest log line reports.
- If a user reports "the fix didn't work" twice in a row after you confidently restarted, suspect orphans BEFORE chasing prompt/code issues.

Linked: [[feedback_restart_both_on_commit]] (the other restart rule), [[feedback_post_task_protocol]] (verification before done).
