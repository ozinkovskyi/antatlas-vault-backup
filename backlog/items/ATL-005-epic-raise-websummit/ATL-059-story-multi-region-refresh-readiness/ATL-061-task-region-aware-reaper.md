---
id: ATL-061
type: task
status: todo
priority: p3
area: eng
parent: ATL-059
created: 2026-06-08
updated: 2026-06-08
target: 2026-11-22
estimate: M
---

# ATL-061 — Region-aware reaper + cross-region zombie detection

## Why

`runReaperLoop` currently sweeps EVERY stuck row across all orgs. If region-A's reaper is running while region-B has a legitimate long-running ingest for `org_eu` (region=eu-west), region-A's reaper will sweep `org_eu`'s active row because it doesn't know it's not its responsibility. The org will see false `"failed"` writes, the user sees broken Refresh, the actual region-B worker continues running, and we now have **two regions disagreeing about state** which is much worse than one region misbehaving.

Scoping the sweep to `WHERE org.regionId = WORKER_REGION` fixes the false-positive class. **Real cross-region zombies** (a row active >24h with no BullMQ activity in ANY region) still need detection — that's the alert path.

## Definition of Done

### Reaper scoping

- [ ] `runReaperLoop` signature change in `packages/shared/src/sync/reapStuckSyncs.ts`:
  ```ts
  export function runReaperLoop(
    prisma: PrismaClient,
    options: {
      intervalMs?: number;
      stuckAfterMs?: number;
      region: string;            // NEW — required
      onSweep?: (r: SweepResult) => void;
      onError?: (e: unknown) => void;
    },
  ): () => void;
  ```
- [ ] `reapStuckSyncs(prisma, {region, stuckAfterMs})` — adds `WHERE org.regionId = $region` via a JOIN. Prisma query:
  ```ts
  await prisma.confluenceConnection.updateMany({
    where: {
      org: { regionId: options.region },     // NEW filter
      syncStage: { in: [...IN_FLIGHT_STAGES] },
      syncStartedAt: { lt: stuckBefore },
    },
    data: { /* ... */ },
  });
  ```
  (Or equivalent raw SQL if Prisma's relation filtering on `updateMany` is too clunky — measure first.)
- [ ] Same JOIN added to `reapStuckSyncJobs(prisma, {region, stuckAfterMs})`
- [ ] Worker boot in `packages/worker/src/index.ts`:
  ```ts
  runReaperLoop(reaperPrisma, {
    region: config.WORKER_REGION,
    onSweep: r => logger.warn({...r, region: config.WORKER_REGION}, "Periodic reaper swept stuck state"),
    onError: e => logger.error({err: e, region: config.WORKER_REGION}, "Periodic reaper iteration failed"),
  });
  ```

### BullMQ-aware heartbeat check

- [ ] Before sweeping a row, check whether ANY of the region's queues have an active/waiting/delayed job for that `orgId`. Currently the threshold-only check produces false-positives when a real ingest just happens to be slow (5min threshold + 600 repos = legitimate timeout). Add:
  ```ts
  async function findOrgsWithLiveWork(queues: Queue[], orgIds: Set<string>): Promise<Set<string>> {
    const live = new Set<string>();
    for (const q of queues) {
      const jobs = await q.getJobs(["active", "waiting", "delayed"]);
      for (const j of jobs) {
        const oid = (j.data as {orgId?: string})?.orgId;
        if (oid && orgIds.has(oid)) live.add(oid);
      }
    }
    return live;
  }
  ```
- [ ] Reaper logic becomes: find candidates by threshold → check `findOrgsWithLiveWork` → exclude live orgs from the sweep. Live orgs stay active beyond threshold without false-sweep.
- [ ] At 200 orgs × 4 queues, the `getJobs(["active","waiting","delayed"])` call is ~4 small Redis scans/sweep. Acceptable. If it becomes hot, add `lastHeartbeatAt` column on `sync_jobs` updated per-stage and use that as the cheap signal.

### Cross-region zombie alert path

- [ ] Define "cross-region zombie": `sync_jobs.status='active' AND startedAt < NOW() - 24h` (way past any legitimate ingest)
- [ ] After per-region sweep, run a global pass (no region filter) to find these:
  ```ts
  const crossRegionZombies = await prisma.syncJob.findMany({
    where: {status: "active", startedAt: {lt: new Date(Date.now() - 24 * 3600_000)}},
    select: {id: true, orgId: true, org: {select: {regionId: true}}},
  });
  for (const z of crossRegionZombies) {
    logger.error({orgId: z.orgId, syncJobId: z.id, ownerRegion: z.org.regionId, sweeperRegion: opts.region},
      "cross_region_zombie_detected — manual investigation required");
  }
  ```
- [ ] Do NOT auto-sweep cross-region zombies — manual investigation only. Sentry/log monitoring picks up the structured event.
- [ ] Document the alert path in the function docstring + add it to ops runbook (file under `docs/runbook/cross-region-zombie.md`)

### Tests

- [ ] Unit test (mock Prisma): 2 orgs in same region — reaper sweeps both threshold-exceeded ones; live one survives
- [ ] Unit test: 2 orgs in DIFFERENT regions — reaper in region-A sweeps org-A only, never org-B regardless of staleness
- [ ] Unit test: cross-region zombie detection fires `onCrossRegionZombie` callback (add to options)
- [ ] Integration test in `packages/worker/src/__tests__/integration/reaper-region.integration.test.ts`:
  - Setup: 2 orgs, regionId='us-east' and 'eu-west', both with stale active rows
  - Run `runReaperLoop({region: 'us-east'})` for 2 ticks
  - Assert: us-east org's row → "failed"; eu-west org's row → still "active"

### Backward compatibility

- [ ] Single-region deployment unchanged — `region: "us-east"` reaches the same 5min threshold + 60s cadence, sweeps the same set of zombies as today
- [ ] All existing reaper tests pass — add `region: "us-east"` to the test fixtures (one-line per call)

### Quality gates

- [ ] `pnpm typecheck` clean
- [ ] Full test suite green
- [ ] Manual chaos: in a 2-region dev setup (2 workers, different `WORKER_REGION`), kill one worker mid-ingest → confirm only that region's reaper sweeps; the other region's reaper does NOT touch
- [ ] Verify the cross-region log line surfaces in dev when a synthetic >24h-old row is seeded

## Notes

- **The single-region case is the common case** for the next 12 months. Tests should be heavily biased toward verifying it doesn't regress; multi-region behavior is the additive correctness story.
- **`getJobs(["active","waiting","delayed"])` returns all jobs across all orgs.** At 200 orgs the call returns 200+ Job objects per queue × 4 queues = 800/sweep × every 60s = 800/min Redis ops. Fine. At 2000 orgs reconsider with a per-org Redis SET that workers maintain on job enqueue.
- ~half-day work.

## Linked

- Parent story: [[ATL-059-story-multi-region-refresh-readiness]]
- Predecessor: [[ATL-060-task-org-region-routing]]
- Successor: [[ATL-062-task-sharding-adr-and-impl]]
- Related: today's `runReaperLoop` patch in `packages/shared/src/sync/reapStuckSyncs.ts`
