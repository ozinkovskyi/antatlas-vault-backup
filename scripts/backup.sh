#!/usr/bin/env bash
# ATL-037 — hourly backup of the AntAtlas Obsidian vault to a private
# GitHub repo. Runs from cron. Idempotent: no commit + no push when
# nothing changed.
#
# Risk-3 motivation (see backlog/items/done/ATL-037-*): ~67 founder-
# context files (legal decisions, pricing strategy, GTM rules, person
# notes, architecture memories) — irreplaceable on laptop loss. Cron
# closes the "I'll back it up later" failure mode mechanically.
#
# Encryption-at-rest decision: private GitHub repo + GitHub's default
# encryption-at-rest is sufficient for the current vault contents
# (no credentials, no customer PII, no API keys). If vault content
# changes to include secrets, switch to git-crypt or move secrets to
# a separate vault — re-evaluate at that point.

set -euo pipefail

VAULT="$HOME/Obsidian/antatlas"
LOG="$HOME/.cache/antatlas-vault-backup.log"

mkdir -p "$(dirname "$LOG")"
# Append everything below to the log so cron stdout/stderr is captured
# in one place. The log is local-only (not synced); keep it small by
# truncating on each run to last 200 lines.
{
  if [[ -f "$LOG" ]]; then
    tail -n 200 "$LOG" > "$LOG.tmp" && mv "$LOG.tmp" "$LOG"
  fi
  echo ""
  echo "=== $(date) ==="
} >> "$LOG"

exec >> "$LOG" 2>&1

cd "$VAULT" || { echo "ERROR: vault dir not found at $VAULT"; exit 1; }

# Fail fast if this is not a git repo or has no origin — the runbook
# expects the user to have wired both before installing this cron.
if ! git rev-parse --git-dir > /dev/null 2>&1; then
  echo "ERROR: $VAULT is not a git repo. Run scripts/setup-backup.md steps first."
  exit 1
fi
if ! git remote get-url origin > /dev/null 2>&1; then
  echo "ERROR: no 'origin' remote configured. Run scripts/setup-backup.md steps first."
  exit 1
fi

# Stage everything (including new files + deletions).
git add -A

# Skip when there's nothing to commit. `git diff --cached --quiet`
# exits 0 = no diff (skip), 1 = diff (proceed).
if git diff --cached --quiet; then
  echo "no changes, skip"
  exit 0
fi

# Commit + push. The commit message is intentionally machine-readable
# so a future audit can distinguish auto-backups from manual edits.
git commit -m "auto: $(date '+%Y-%m-%d %H:%M:%S')"
git push origin main
echo "backup ok"
