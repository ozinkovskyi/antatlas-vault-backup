# Done Log

Chronological record of shipped items. Append-only.

Format: `- YYYY-MM-DD — ATL-NNN — Title — (one-line outcome)`.

When marking an item `done`:
1. Update its frontmatter `status: done` + `completed: YYYY-MM-DD`.
2. **Move the item file from `backlog/items/todo/` to `backlog/items/done/`** (2026-06-07 reorg — items live in subdirs by status).
3. Append a line here.
4. Remove from [[BACKLOG]] "In Progress" / "Up Next".
5. If it produced a lesson, save a `feedback_*` memory in `process/`.

## 2026

### Q2

- 2026-06-07 — (migration) — Reconciled two skill-managed backlogs (`freshness-table.md` 2026-04-30, `claude-automation-setup.md` 2026-06-07) into ATL-024…ATL-043. Closes B-9 of `claude-automation-setup.md` ("Reconcile two parallel backlog systems"). Source files tombstoned with forwarding pointers.
- 2026-06-07 — ATL-024 — Render `unknown` freshness state in the UI — shipped as antatlas-app `1743f19`. Track-B `state="unknown"` rows now render an explicit "Unknown" badge with reason tooltip instead of falling through to a misleading Track-A "Fresh" calendar bucket. Added Status filter chip (5th in the filter bar). 9 unit tests cover badge render, filter, hook passthrough.
- 2026-06-07 — ATL-025 — Per-row evidence subtitle on freshness table — shipped as antatlas-app `9c1eec7` (push pending approval). Actionable rows (red/yellow) now show a single-line subtitle below the title: `<file path> · @<author> · <signal | commit-kind>`. Explicitly omits drift days + relative date to avoid the 2026-05-15 visual-competition failure mode. 13 unit tests guard the render conditions + the regression case.
- 2026-06-07 — (reorg) — Backlog items split into `items/todo/` (anything not done) + `items/done/` (completed). `standup_data.sh` updated to glob both. Convention captured in [[feedback_backlog_system]].
- 2026-06-07 — ATL-007 — OAuth callbacks (GitHub App + Confluence) — verified shipped via real-system check: `github.ts:94/142/402` + `confluence.ts:59/236` handle install URL / OAuth callback / token encryption (`config.ENCRYPTION_KEY`) / A4 attribution split. OnboardingPage uses real API calls. Env vars wired. The only outstanding DoD item — "E2E test fresh user → install → connect → ingest" — split into [[ATL-044-task-oauth-e2e-test]] to land as standalone CI guard.
- 2026-06-07 — ATL-044 — OAuth E2E regression test landed as antatlas-api `ecdc4e8` at `packages/api/src/__tests__/e2e/onboarding-flow.test.ts`. Single test chains create-org → install-URL → github-callback → confluence-auth-URL → confluence-callback → freshness-refresh via Fastify `inject()`, asserts A4 attribution on both connections + token encryption-at-rest + `INGEST_CONFLUENCE` + `INGEST_REPOS` enqueued. Full API suite 670/670 green, typecheck clean.
- 2026-06-07 — ATL-037 — Vault backup cron live. Private repo `github.com/ozinkovskyi/antatlas-vault-backup` created; `git init` + 95-file initial commit + remote push to `5ffe346`; hourly cron installed (`17 * * * * scripts/backup.sh`) with log at `~/.cache/antatlas-vault-backup.log`. Smoke test passed: script auto-committed 3 pending vault edits as `947f379` and pushed to origin/main. Risk-3 catastrophic ("laptop loss = recreate ~67 founder-context files from scratch") → Risk-1 (automated hourly backup + documented restore path in `scripts/setup-backup.md`). Encryption-at-rest decision: GitHub default sufficient for current vault contents (no secrets, no PII); re-evaluate if vault ever holds credentials.
