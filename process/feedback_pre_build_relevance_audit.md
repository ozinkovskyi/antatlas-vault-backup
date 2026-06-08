---
name: feedback-pre-build-relevance-audit
description: Before building infrastructure to satisfy a DoD that frames a bug in terms of existing storage/state, grep for the WRITERS of that storage. Zero consumers = the failure mode cannot occur = the DoD may be solving a non-problem. Deletion of the dead infrastructure may be the right answer.
metadata:
  type: feedback
  last_validated: 2026-06-08
---

When a backlog item's Why-section blames existing infrastructure for a failure ("X is lost on browser clear", "X drifts when nobody's looking", "X is invisible to teammates"), the failure mode can only fire IF something writes to X in production. Before designing the migration or feature that "fixes" X, run a grep across the codebase for the writer of X.

**Why:** AntAtlas 2026-06-07. ATL-028 had a thoroughly framed problem ("two reviewers re-triage the same row endlessly without seeing each other's verdict") and a clean migration path to satisfy it (new `OrgDocReviewState` model + API routes + frontend writer). Reading the actual surface revealed `setItemState` — the writer of the `useReviewState` hook that ATL-028 was built around — had **ZERO consumers anywhere in `antatlas-app/src`**. The localStorage `stored` Record was always `{}` in production. The "two reviewers re-triage" scenario could not fire because no triage UI for unmatched docs existed. Building the DB column would have created a feature under the guise of fixing a bug. The right deliverable was DELETING the dead `useReviewState` hook + the dead branch in `deriveReviewState`. Without the relevance audit, ~90 minutes would have been spent shipping speculative infrastructure for a feature with no UI.

**How to apply:**

- **Trigger condition.** Any backlog item whose Why-section frames the bug in terms of existing storage / state / hook / module:
  - "X is lost when…"
  - "X drifts because…"
  - "X is invisible / can't be shared / falls out of sync"
- **First action.** `grep -rn "<writer-name>\|<storage-key>\|<the-hook-name>"` across the source tree. Find every CALLER of the writer, not just the writer itself.
- **Branch on count:**
  - **Zero callers** → the failure mode cannot manifest in production. The DoD is solving a non-problem. The honest close is DELETION of the dead infrastructure + an audit-finding `shippedAs` note. Do NOT build the migration / feature the DoD specified.
  - **Non-zero callers** → the failure mode is real. Proceed with the original DoD. Note in the closeout that consumers were verified live so the migration is grounded.
- **Document the audit.** Even when you delete, write the audit reasoning into the item's `shippedAs` field. Future readers should know whether the close was a deletion or a real migration, and why.
- **What this prevents.** Building speculative infrastructure for failure modes that cannot fire. Shipping a "feature for the bug" that has no UI to call it.

**Counter-cases (when NOT to apply):**

- If the writer IS being added in the SAME backlog item (e.g., "build UI to triage unmatched docs AND store in DB"), the grep audit is moot — there's no historical writer to check. Proceed normally.
- If the writer is in a SISTER codebase (a worker, a script, a notebook), grep that codebase too before declaring zero consumers.

Linked: [[feedback_workflow_charter]] (core principles include "don't add features for hypothetical future requirements"), [[feedback_post_task_protocol]] (verification rigor — "done = observed working").
