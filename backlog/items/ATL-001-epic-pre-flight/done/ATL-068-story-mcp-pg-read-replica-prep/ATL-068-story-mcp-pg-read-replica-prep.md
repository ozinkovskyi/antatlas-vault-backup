---
id: ATL-068
type: story
status: done
priority: p2
area: eng
parent: ATL-001
created: 2026-06-08
updated: 2026-06-08
completed: 2026-06-08
target: 2026-06-21
estimate: S
shippedAs: Read-replica routing wired on feat/mcp-implementation (commit fc53ae4). @prisma/extension-read-replicas extension applied unconditionally in lib/prisma.ts; MCP_REPLICA_DATABASE_URL env var flips actual routing on (no-op when unset). Refactoring cost prevented: zero, since path was wired at scaffold time. 3 new tests in prisma.test.ts verify both paths (env-set → readReplicas called with replica URL; env-unset → base client, no extension call). Smoke verified live: both paths boot and work.
---

# ATL-068 — `packages/mcp` Prisma read-replica routing prep (env-driven, deploy-deferred)

## Why

At 50+ customers, MCP read traffic dominates total Postgres load (`project_mcp_server_system_design.md:253-255`). The fix is a PG read replica with `mcp` routing reads to it while `api` keeps the primary. The replica DEPLOY can wait — but the Prisma client CONFIG to support routing is a foundational call. Add it now (one env var, two-line Prisma extension config) → flip a single env var on deploy day. Add it later → refactor every tool handler.

**Free now. Refactor later.** This is the cheapest "prevents-future-rewrite" story in the MCP backlog.

Source: Principal review on MCP architecture, 2026-06-08 §7 — strategically missing items.

## Definition of Done

- [ ] `packages/mcp/src/lib/prisma.ts` — Prisma client with `@prisma/extension-read-replicas` extension wired:
  ```typescript
  import { PrismaClient } from "@prisma/client";
  import { readReplicas } from "@prisma/extension-read-replicas";
  import { config } from "../config.js";

  const baseClient = new PrismaClient();

  // When MCP_REPLICA_DATABASE_URL is set, reads go to the replica;
  // writes (none in MCP today, by design) would route to primary.
  // When unset, the extension is a no-op — all queries hit primary.
  // Wire the extension UNCONDITIONALLY so the routing path exists today;
  // deployment just sets the env var.
  export const prisma = config.MCP_REPLICA_DATABASE_URL
    ? baseClient.$extends(readReplicas({ url: config.MCP_REPLICA_DATABASE_URL }))
    : baseClient;
  ```
- [ ] `packages/mcp/src/config.ts` Zod schema adds `MCP_REPLICA_DATABASE_URL: z.string().url().optional()` — optional means today's deploy doesn't break
- [ ] **All MCP tool handlers MUST import from `lib/prisma.ts`** — not direct `PrismaClient` instantiation. Lint guard (extend `scripts/lint-guards.sh`): `grep -rn "new PrismaClient" packages/mcp/src | grep -v lib/prisma.ts` must return empty
- [ ] `packages/mcp/README.md` documents: "MCP reads route through `lib/prisma.ts`. Set `MCP_REPLICA_DATABASE_URL` to a PG read replica connection string to offload from the primary."
- [ ] Integration test under `MCP_REPLICA_DATABASE_URL` set to the same dev DB: verify the extension is wired and tool handlers complete without error (proves the routing path is active, even pointing at the same DB)
- [ ] `docker-compose.yml` includes a commented-out `postgres-replica` service stanza — uncommenting it spins up a streaming replica locally for full E2E testing

### Out of scope (deliberately)

- [ ] Actually deploying a PG replica in prod — that's a deploy story, not a code story. File when first customer's MCP traffic justifies it.
- [ ] Per-org connection pool slice — that's `pg_bouncer` config, separate from Prisma routing. Different story.
- [ ] Replica lag handling — at single-region streaming replication, lag is typically <10ms. If MCP traffic moves to multi-region, replica lag handling becomes its own concern (file as Phase 3).

## Notes

- The Prisma read-replica extension is the LEAST clever path. Don't try to do query-by-query routing in handlers — that's exactly the refactor we're avoiding.
- This story exists because **the cost of the prep is one PR; the cost of the retrofit is touching every tool handler**. The asymmetry is the entire justification.

## Linked

- [[project_mcp_server_system_design]] §Capacity planning + §What deliberately scales sublinearly with customer count
- [[ATL-017-story-mcp-package-scaffold]] (where `lib/prisma.ts` lives)
- [[ATL-019-story-mcp-core-tools]] (the tools that consume this prisma instance)
- [[ATL-059-story-multi-region-refresh-readiness]] (multi-region is the next level; this story is single-region prep)
- Epic: [[ATL-001-epic-pre-flight]]
