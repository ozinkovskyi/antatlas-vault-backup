---
name: feedback-investigation-docs
description: Save investigation findings and feature documentation to a discoverable directory (not buried in code comments)
metadata: 
  node_type: memory
  type: feedback
  last_validated: 2026-06-08
  originSessionId: 0ed5f743-8ec4-4b64-9f35-ba0948e5627b
---

Whenever investigating something (root-cause analysis, exploration, "why doesn't this work") OR implementing a non-trivial new feature, save the related documentation to a separate, discoverable directory in the repo.

**Why:** Founder wants reviewable documentation that survives the session. Investigations done only in chat history vanish; feature decisions buried in PR descriptions or code comments are unfindable later. A `docs/` directory makes the paper trail explicit and grep-friendly.

**How to apply:**
- **Investigations** → `docs/investigations/{topic-slug}.md`. Capture: question being investigated, files/code paths examined, findings, root cause, recommended fix. Even if the investigation was unblocked mid-flight, write what was learned.
- **Features** → `docs/features/{feature-name}.md` OR for larger work `docs/features/{feature-name}/` with sub-files (spec, design, test-plan, etc.). Capture: problem statement, user-visible behavior, key design decisions (link to ADRs), critical files, verification plan.
- **Roadmaps & ops docs** → `tasks/` (existing convention — todos, lessons, ADRs, roadmaps live here).
- **Distinction from ADRs:** ADRs are decision-focused ("we chose X over Y"). Investigation/feature docs are description-focused ("here's how this works / what we found").
- Keep it terse — 1-2 pages of focused content beats 10 pages of preamble. Reviewer's time is the bottleneck, not page count.
- Per-repo: antatlas-api/docs/, antatlas-app/docs/, etc. Don't centralise unless cross-repo content demands it.
