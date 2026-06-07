# Vault backup setup — ATL-037

One-time setup steps. After these, `scripts/backup.sh` runs hourly via cron and the vault is replicated to a private GitHub repo.

## Status

- ✅ Vault is git-initialised (`git init` done, `main` branch, initial commit `<run git log -1 --oneline>`)
- ✅ `.gitignore` in place (excludes `.DS_Store`, Obsidian workspace state)
- ✅ `scripts/backup.sh` written + executable
- ❌ Private GitHub repo — **you need to create**
- ❌ `origin` remote — **you need to wire**
- ❌ crontab entry — **you need to install**

## Steps you run

### 1. Create the private GitHub repo

```sh
# Requires `gh` CLI authenticated. If you don't have it: brew install gh && gh auth login
gh repo create antatlas-vault-backup --private --description "Backup of ~/Obsidian/antatlas (AntAtlas founder context)"
```

This creates the empty repo under your GitHub account. **Must be private** — vault contains legal decisions, pricing strategy, person notes.

### 2. Wire the remote + initial push

```sh
cd ~/Obsidian/antatlas
git remote add origin git@github.com:ozinkovskyi/antatlas-vault-backup.git
git push -u origin main
```

This pushes the initial seed commit (95 files) to GitHub.

### 3. Install the cron job

```sh
crontab -e
```

Add this line (runs hourly at minute 17 — staggered off the hour to avoid contention with other cron jobs):

```cron
17 * * * * /Users/vozinkovskyi/Obsidian/antatlas/scripts/backup.sh
```

Save + exit. macOS uses `vi` by default. To switch to `nano`: `EDITOR=nano crontab -e`.

### 4. Verify

Edit a file in the vault (e.g., add a `# test` line to `MEMORY.md`), save, then wait ≤1h and check `https://github.com/ozinkovskyi/antatlas-vault-backup` — the new line should appear.

For faster verification: run the script manually right after a vault edit:

```sh
~/Obsidian/antatlas/scripts/backup.sh
tail ~/.cache/antatlas-vault-backup.log
```

Expected log line: `backup ok` followed by a timestamp.

## What's backed up

Everything in `~/Obsidian/antatlas/` EXCEPT:
- `.DS_Store` and swap files
- `.obsidian/workspace*.json` (per-machine UI state, not content)
- `.trash/` (Obsidian's local trash)

**Note:** the vault is a symlink to `~/.claude/projects/-Users-vozinkovskyi-dev-antatlas/memory/`. Both paths point at the same content — backup writes through the symlink, no special handling needed.

## Encryption-at-rest decision

- Private GitHub repo + GitHub's default encryption-at-rest is sufficient for current vault contents.
- Vault does NOT contain: API keys, customer PII, OAuth tokens, passwords.
- Vault DOES contain: legal decisions (Delaware C-corp), pricing strategy, GTM notes, person memos, architecture decisions.
- If anything ever changes to include secrets (e.g., API keys for new integrations), migrate to `git-crypt` or move secrets to a separate vault. Re-evaluate at that point.

## Restoration (if the laptop dies)

```sh
git clone git@github.com:ozinkovskyi/antatlas-vault-backup.git ~/Obsidian/antatlas
ln -s ~/Obsidian/antatlas ~/.claude/projects/-Users-vozinkovskyi-dev-antatlas/memory
```

The symlink restores the Claude memory path. Open Obsidian, select `~/Obsidian/antatlas` as vault — done.

## Logs

`scripts/backup.sh` writes to `~/.cache/antatlas-vault-backup.log` (last 200 lines kept). Check this if backups stop running.

## Operational notes

- Cron will fail silently if `origin` push fails (e.g., expired SSH key). Check the log if you go a day without seeing remote updates.
- The script is idempotent — no commit when nothing changed.
- Cron emails (mac default) are suppressed because all output redirects to the log.
