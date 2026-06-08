---
id: ATL-060
type: task
status: todo
priority: p3
area: eng
parent: ATL-059
created: 2026-06-08
updated: 2026-06-08
target: 2026-11-15
estimate: S
---

# ATL-060 — Add Organization.regionId + region-aware claim guard

## Why

The smallest, cheapest pre-emption against the "cross-region zombie loop" failure mode. By making every org's owner-region explicit at the schema level, every downstream sweep + claim can scope itself correctly without additional design work. Today this is a one-line column add + one-line claim guard; once a second region exists, retrofitting is a multi-day refactor.

## Definition of Done

### Schema

- [ ] Prisma: add `regionId String @default("us-east")` to `model Organization` in `packages/shared/prisma/schema.prisma`
- [ ] Add `@@index([regionId])` for reaper sweep performance — sweeper joins `sync_jobs → organizations` filtered by `regionId`
- [ ] Migration: `prisma migrate dev --name add_org_region_id`. Migration auto-backfills existing rows with `'us-east'` via the `@default`.
- [ ] `pnpm db:generate`
- [ ] Verify in dev psql: `SELECT region_id, COUNT(*) FROM organizations GROUP BY region_id` returns one row, `us-east`, total count = current row count

### Worker env + runtime config

- [ ] Add `WORKER_REGION: z.string().default("us-east")` to `packages/worker/src/config.ts` Zod schema
- [ ] Worker boot logs region at startup: `logger.info({ region: config.WORKER_REGION }, "Worker region")`
- [ ] Expose `config.WORKER_REGION` as `currentRegion` on a shared module so `RefreshLifecycle` can reach it without re-reading env

### RefreshLifecycle claim guard

- [ ] In `RefreshLifecycle.start(ctx)` (from ATL-055):
  ```ts
  const org = await prisma.organization.findUnique({where: {id: ctx.orgId}, select: {regionId: true}});
  if (!org) throw new OrgNotFoundError(ctx.orgId);
  if (org.regionId !== this.deps.currentRegion) {
    throw new WrongRegionError({orgId: ctx.orgId, orgRegion: org.regionId, workerRegion: this.deps.currentRegion});
  }
  // ... existing claim logic
  ```
- [ ] `WrongRegionError` is a typed error class; API routes catch and return `409 {error: "wrong_region", orgRegion}` (UI can redirect to the correct region's domain — that's their problem, ours is just refusing to corrupt state)

### API route catch

- [ ] `freshness.ts /freshness/refresh` route catches `WrongRegionError` → returns 409 with structured body; logs `refresh.rejected_wrong_region` with `orgId`, `orgRegion`, `workerRegion`
- [ ] Same pattern on `settings.ts` re-sync endpoint

### Tests

- [ ] Unit test in `packages/shared/src/__tests__/refresh/RefreshLifecycle.test.ts`:
  - `start()` for org with `regionId: "us-east"` on worker `currentRegion: "us-east"` → succeeds
  - `start()` for org with `regionId: "eu-west"` on worker `currentRegion: "us-east"` → throws `WrongRegionError`
  - `start()` for org with `regionId: null` (defensive — shouldn't happen post-migration) → throws `OrgNotFoundError`
- [ ] Integration test in `packages/api/src/__tests__/integration/refresh-flow.integration.test.ts`:
  - Configure 2 orgs: `org_us` (regionId='us-east') + `org_eu` (regionId='eu-west')
  - Run API with `WORKER_REGION="us-east"`
  - Refresh `org_us` → 202
  - Refresh `org_eu` → 409 with body `{error:"wrong_region", orgRegion:"eu-west"}`

### Quality gates

- [ ] Full test suite green (no regression — single-region default behavior identical to before)
- [ ] Manual: dev environment unchanged in behavior (default region = "us-east" = old behavior)
- [ ] Migration reversibility: drop the column in a test branch, ensure app still builds (default fallback works)

## Notes

- **No behavior change for current single-region deployment.** Every existing org gets `regionId="us-east"`; the only worker has `WORKER_REGION="us-east"`; the guard always passes. This is intentional — additive, latent infrastructure that activates the moment a second region exists.
- **Don't add a `region` table yet.** A `String` field is enough until we have 2+ regions actually deployed. Once we do, a follow-up migration converts to FK against a `regions` table with capacity/status columns.
- ~2h work.

## Linked

- Parent story: [[ATL-059-story-multi-region-refresh-readiness]]
- Successor: [[ATL-061-task-region-aware-reaper]]
- Predecessor: [[ATL-055-task-build-refresh-lifecycle-module]] (needs `RefreshLifecycle` to exist)
