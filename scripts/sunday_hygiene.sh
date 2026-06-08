#!/usr/bin/env bash
# ATL-039 — Sunday weekly hygiene check.
#
# Runs from cron at 09:00 every Sunday. Produces a one-screen report:
#   - broken wikilinks count (and first 5 lines so the user can act
#     without opening the script's output file)
#   - INBOX untriaged count
#   - in-progress items >5 days stale
#   - feedback_* memories whose last_validated is >90 days old
#
# The report is appended to ~/.cache/antatlas/hygiene-report.log AND
# (when a Claude Code session opens next) surfaced by session_start.sh
# which tails the log.
#
# Exit codes: always 0. This is informational; cron's MAILTO catches
# any non-zero from the underlying tools.

set -uo pipefail

VAULT="$HOME/Obsidian/antatlas"
REPORT_DIR="$HOME/.cache/antatlas"
REPORT="$REPORT_DIR/hygiene-report.log"
mkdir -p "$REPORT_DIR"

NOW="$(date '+%Y-%m-%d %H:%M:%S %Z')"
{
  echo ""
  echo "=== Sunday hygiene tick — $NOW ==="

  # 1. Broken wikilinks.
  if [[ -f "$VAULT/scripts/check_links.py" ]]; then
    LINKS_OUT="$(python3 "$VAULT/scripts/check_links.py" 2>&1 || true)"
    BROKEN_WL="$(printf '%s\n' "$LINKS_OUT" | grep -E "^Broken wikilinks: " | head -1)"
    BROKEN_MD="$(printf '%s\n' "$LINKS_OUT" | grep -E "^Broken markdown links: " | head -1)"
    echo "$BROKEN_MD"
    echo "$BROKEN_WL"
    # Detail (first 5 broken — without the "intentional forward ref" lines)
    printf '%s\n' "$LINKS_OUT" \
      | grep -E "^  /" \
      | grep -v "intentional forward ref" \
      | head -5 \
      | sed 's/^/    /'
  else
    echo "  (check_links.py not found at $VAULT/scripts/)"
  fi

  # 2. INBOX untriaged.
  INBOX="$VAULT/backlog/INBOX.md"
  if [[ -f "$INBOX" ]]; then
    INBOX_COUNT="$(awk '/^## Untriaged/{found=1; next} /^## /{found=0} found && NF && !/^_\(.*empty/{c++} END{print c+0}' "$INBOX")"
    echo "INBOX untriaged: $INBOX_COUNT"
  fi

  # 3. In-progress stories older than 5 days.
  STALE=0
  CUTOFF="$(date -v-5d '+%Y-%m-%d' 2>/dev/null || date -d '-5 days' '+%Y-%m-%d')"
  for f in "$VAULT"/backlog/items/ATL-*-epic-*/ATL-*-story-*/ATL-*-story-*.md; do
    [[ -f "$f" ]] || continue
    if grep -q "^status: in-progress" "$f" 2>/dev/null; then
      UPDATED="$(grep "^updated:" "$f" | head -1 | awk '{print $2}')"
      if [[ -n "$UPDATED" && "$UPDATED" < "$CUTOFF" ]]; then
        STALE=$((STALE+1))
      fi
    fi
  done
  echo "Stale in-progress (>5d): $STALE"

  # 4. Rule-rot: feedback_* memories last_validated >90 days old.
  # ATL-038 introduces last_validated. ATL-039 surfaces drift.
  CUTOFF_90="$(date -v-90d '+%Y-%m-%d' 2>/dev/null || date -d '-90 days' '+%Y-%m-%d')"
  ROTTING=0
  for f in "$VAULT"/process/feedback_*.md; do
    [[ -f "$f" ]] || continue
    LV="$(grep "last_validated:" "$f" | head -1 | sed -E 's/.*last_validated:[[:space:]]*//' | tr -d ' ')"
    if [[ -n "$LV" && "$LV" < "$CUTOFF_90" ]]; then
      ROTTING=$((ROTTING+1))
    fi
  done
  echo "Rules potentially rotting (last_validated <$CUTOFF_90): $ROTTING"

  echo "=== end ==="
} >> "$REPORT"

exit 0
