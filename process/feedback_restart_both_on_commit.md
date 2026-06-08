---
name: restart-both-on-commit
description: "After any HEAD-moving commit in antatlas-api, restart BOTH api and worker — not just the one whose code changed. Otherwise the \"Updates may be delayed\" / skew pill fires."
metadata: 
  node_type: memory
  type: feedback
  last_validated: 2026-06-08
  originSessionId: 398379dd-bc08-44e2-bdc8-4ca75e89dc95
---

After every commit to antatlas-api that moves HEAD, restart BOTH the API process AND the worker process. Restarting only one leaves the other on the old `gitSha`, and the deploy-skew check at `/api/v1/health/worker` returns `skewSince: <ts>`, which triggers the dashboard's "Updates may be delayed" pill.

**Why:** Both processes snapshot `gitShaShort()` at boot. The health endpoint compares them. Code-only changes in `packages/worker/` still register a HEAD bump for the API process (same monorepo, same SHA), so even worker-only changes need an API restart to clear skew.

**How to apply:**
- After `git commit && git push`, restart BOTH:
  ```
  pkill -f "packages/api/dist" && pkill -f "packages/worker/dist"
  # then start both via the existing nohup pattern
  ```
- Or use the `/fix-skew` recipe which handles both.
- Verify with `curl -s http://localhost:3001/api/v1/health/worker` — `skewSince` should be `null`.

Related: [[project_antatlas_backend]]
