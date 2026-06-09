---
id: ATL-070
type: story
status: done
priority: p2
area: product
parent: ATL-001
created: 2026-06-08
updated: 2026-06-09
completed: 2026-06-09
target: 2026-06-28
estimate: S
---

> **2026-06-09 Session 7 close note — MANUAL ROTATION END-TO-END SHIPPED.** Session 6 shipped the API (rotate endpoint + 7-day grace reaper + `mcp.pat.rotated` audit); Session 7 shipped the dashboard UI on antatlas-app `feat/mcp-implementation`:
>
> - Rotate button per PAT row → inline confirm "Rotate? Old keeps working for 7 days. Yes / Cancel"
> - On confirm: `useRotatePat()` → POST → on success TokenCreatedDialog opens in `mode="rotated"` with the new token + `graceUntil` (drives the "Old token keeps working until <formatRelative(graceUntil)>" callout)
> - Rotated rows display "Rotated, expires in Xd" status badge with daily countdown (computed from `rotatedAt + 7d - now`)
> - Rotated rows hide BOTH Rotate + Revoke buttons — only remaining action is automatic revocation by the reaper at +7d
> - `lastUsedAt` rendered as relative time via shared `lib/timeFormat.ts`
>
> Deferred until customer-pull signal (per the story's own notes — "first 5 pilots can revoke + recreate"):
> - `autoRotateDays` field on PersonalAccessToken
> - Daily cron that rotates PAT 7 days before `createdAt + autoRotateDays`
> - Email/in-app notification pipeline
>
> Tests across both sessions: 11 api (Session 6) + 4 worker reaper (Session 6) + 17 TokensPanel (Session 7, covers all rotate paths) + 8 TokenCreatedDialog (Session 7, covers grace-window callout).

> **2026-06-09 Session 6 close note — MANUAL ROTATION SHIPPED, UI HALF + AUTO-ROTATION HALF DEFERRED.** Shipped on `feat/mcp-implementation` in 2 commits:
> - `1fef5b6` — Migration `20260609000000_pat_rotation_fields` (rotated_at + rotated_from_token_id self-FK + partial index on rotated-but-not-revoked rows) · `POST /api/v1/tokens/:id/rotate` route (Owner-gated, transactional new-insert + old-update, preserves name/scope/repoAllowlist/expiresAt, SHOW-ONCE token response with `rotatedFromTokenId` + `graceUntil` ISO-8601, `mcp.pat.rotated` audit event with `{oldTokenPrefix, newTokenPrefix, newTokenId, graceUntil}` metadata). 404 `PAT_NOT_FOUND_OR_ALREADY_ROTATED` covers cross-org / revoked / already-rotated cases with the same error code (no existence-disclosure leak). +7 tests.
> - `f3810ff` — Worker `reapRetentionJob` extension that revokes PATs past their 7-day grace via `prisma.personalAccessToken.updateMany({ where: { rotatedAt: { lte: now - 7d }, revokedAt: null }, data: { revokedAt: NOW() } })`. Inherits the existing nightly 03:00 UTC cadence + Slack ops summary integration. New `reapRotatedPats` helper exported for future surfaces. Constant `PAT_ROTATION_GRACE_DAYS = 7` mirrors the `ROTATION_GRACE_DAYS` literal in `routes/tokens.ts` so audit + reaper agree. Skipped in dry-run. Wrapped in try/catch so PAT sweep failure does NOT abort the TTL sweep. Return shape gains `patsRevokedAfterGrace: number`. +4 tests.
>
> Deferred to Session 7:
> - Dashboard "Rotate" button + confirmation modal + one-time-display of new token + 4-tab snippets reuse from ATL-021 UI
> - "Rotated, expires in Xd" status badge with countdown
> - PAT list shows `lastUsedAt` formatted as relative time
>
> Deferred until customer-pull signal (per the story's own notes — "first 5 pilots can revoke + recreate"):
> - `autoRotateDays` field on PersonalAccessToken
> - Daily cron that rotates PAT 7 days before `createdAt + autoRotateDays`
> - Email/in-app notification pipeline (one-time-display security model for the auto-generated new token)
>
> ATL-018's `lastUsedAt` patAuth touch was verified already shipped (Session 3 ATL-018c); GET `/api/v1/tokens` already returns it (Session 3 ATL-018b). No additional API work needed there.

# ATL-070 — PAT rotation UX (rotate-without-revoke + 7-day grace + last-used surface)

## Why

[[ATL-018-story-mcp-pat-auth]] ships PAT create + revoke. **No rotation flow.** First customer who switches laptops, onboards a new dev, or hits the 90-day "should I rotate?" instinct → has to revoke the old PAT (instant break) + create a new one + re-paste into every AI tool. That breaks the dev's flow for 10-30 minutes.

Real-world pattern (every SaaS dev tool that ships PATs adds within 6 months): **rotate** = create the new PAT, leave the old one valid for a grace window, both work in parallel until the customer confirms the new one is in use everywhere.

Source: Principal review on MCP architecture, 2026-06-08 §5 — dangerous assumptions ("customers will paste subdomain + PAT and never think about it again — no they won't").

## Definition of Done

### API

- [ ] `POST /api/v1/tokens/:id/rotate` — creates a new PAT with the same `name + scope + repoAllowlist`, returns the new token ONCE; the OLD token gets a `rotatedAt: <now>` timestamp + automatic `revokedAt: <now + 7 days>` (auto-revoke after grace window)
- [ ] `GET /api/v1/tokens` — list now includes `lastUsedAt` (from middleware that touches the PAT row on every successful MCP request — `mcp.usage.events` already has this signal; surface it on PAT)
- [ ] `OrgAuditEvent` written on rotate (per [[feedback_security_boundaries]])

### Dashboard (in [[ATL-021-story-mcp-customer-onboarding]] surface)

- [ ] "Rotate" button next to each PAT in the list, alongside "Revoke"
- [ ] Rotate flow:
  1. User clicks Rotate → modal: "New token will be created. The old token keeps working for 7 days; we'll revoke it automatically. Confirm?"
  2. After confirm: show new token ONCE (same one-time-display pattern as create from ATL-018)
  3. Show ready-to-paste config snippets (same 4 tabs as ATL-021 / ATL-066)
- [ ] PAT list shows `lastUsedAt` ("used 2 min ago" / "never used" / "used 14 days ago — consider revoking")
- [ ] Token with `rotatedAt` but not yet `revokedAt` shows status badge "Rotated, expires in 5d" with countdown

### Auto-rotation (the optional safety net)

- [ ] PAT model gets `autoRotateDays: number?` field — if set, a daily cron job (extends `nightly-retention-reap` or its own scheduler) rotates the PAT automatically when `now - createdAt > autoRotateDays - 7` (rotates 7 days BEFORE expiry, leaving 7-day overlap)
- [ ] Auto-rotated PATs send an email/in-app notification to the org owner with the new token (reusing the same one-time-display security model)
- [ ] Default `autoRotateDays = null` (opt-in, not opt-out — auto-rotation is a sharp tool)

### Validation

- [ ] Integration test: rotate PAT, both old + new return 200 for 7 days; on day 8, old returns 401, new still works
- [ ] Audit log: rotate event includes old PAT prefix + new PAT prefix + actor user id

## Notes

- **7-day grace** is the load-bearing UX number. Long enough that a dev on PTO can come back to a working setup; short enough that "I'll rotate later" doesn't become "I never rotated and a revoked PAT is in someone's Cursor config" 6 months on. Don't make it configurable in MVP.
- This story is `p2` because it's not pilot-blocking — first 5 pilots can revoke + recreate. By customer #10 it becomes pilot-blocking. File now, ship before the 10th customer.
- If [[ATL-018-story-mcp-pat-auth]] has shipped `lastUsedAt` on the PAT row already, this story's API work is just the rotate endpoint + UI. Verify before scoping.

## Linked

- [[ATL-018-story-mcp-pat-auth]] (the PAT model this story extends)
- [[ATL-021-story-mcp-customer-onboarding]] (the dashboard surface this story enhances)
- [[ATL-066-story-mcp-customer-rule-artifacts]] (rotation flow reuses the same snippet bundle)
- [[feedback_security_boundaries]] (PAT lifecycle is a security boundary)
- Epic: [[ATL-001-epic-pre-flight]]
