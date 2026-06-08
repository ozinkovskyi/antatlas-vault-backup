---
name: feedback-no-hardcoding
description: "Never hardcode IDs, UUIDs, or environment-specific values — even in throwaway investigation scripts. Always query dynamically (most-recent, latest-failed, etc.)"
metadata: 
  node_type: memory
  type: feedback
  last_validated: 2026-06-08
  originSessionId: 398379dd-bc08-44e2-bdc8-4ca75e89dc95
---

Never paste a hardcoded UUID, proposal ID, page ID, or org ID into a script — even a throwaway debugging script in `/tmp/` or `packages/api/inspect-foo.mjs`. The same rule applies to test data, example commands, and one-off Prisma probes.

**Why:** AntAtlas 2026-05-22. While diagnosing a drafter abstain I wrote `const PROPOSAL_ID = "1b1aef2f-…"` directly into the inspection script. User flagged immediately: "что это за хуйня, никакого хардкода" — no hardcode. Hardcoded IDs are brittle (the value goes stale), opaque (no reader knows why THIS id), and they leak environment-specific state into code review.

**How to apply:**
- Always query for the target dynamically: `prisma.docUpdateProposal.findFirst({ where: { draftError: "patch-not-applied" }, orderBy: { updatedAt: "desc" } })` instead of `findUnique({ id: "<literal-uuid>" })`.
- For tests: derive IDs in `beforeEach` via factories, not as top-level constants.
- For CLI tools: accept the id as an argv.
- For one-off debug scripts: still query, even if it's "just to look once".
- Same rule for spaces, page IDs, repo names — any value that varies between environments.
- Even when the user just gave you the ID verbally in chat, write code that *finds* the entity, not one that hardcodes it. Future readers (including future-me reading the agent's checkpoint) shouldn't see stale literals.

Linked: [[feedback_solid]] (Open/Closed — code shouldn't change when the target id changes).
