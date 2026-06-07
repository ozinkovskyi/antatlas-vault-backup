---
name: AntAtlas Backend (antatlas-api) Reference
description: Complete map of Fastify API + BullMQ worker — all endpoints, job handlers, Prisma models, plugins, integrations, constants
type: reference
---

# AntAtlas Backend Reference

## Stack
- TypeScript → compiled to `dist/`, Node.js
- **API**: Fastify 5 (port 3001), Clerk JWT auth, `--env-file=../../.env`
- **Worker**: BullMQ (Redis), Tree-sitter parsing, Anthropic Claude
- **DB**: PostgreSQL 16 via Prisma ORM
- **Queue**: Redis (BullMQ) — REDIS_HOST / REDIS_PORT

## Dev Workflow
```bash
# From antatlas-api/
pnpm dev:api     # runs compiled dist/ (needs build first)
pnpm dev:worker  # runs worker dist/
pnpm build       # compiles all packages

# Individual build for API:
pnpm --filter @antatlas/api build  # tsc
pnpm --filter @antatlas/api start  # run compiled

# DB:
pnpm db:generate  # prisma generate
pnpm db:migrate   # prisma migrate dev
pnpm db:push      # db push (no migration file)
```

## Auth Pattern
1. `clerkPlugin` registered BEFORE `authPlugin` (hookName: "onRequest")
2. `authPlugin` (fp()) — decorates `fastify.authenticate`, sets `request.userId`
3. `orgContext` middleware — sets `request.org` (Organization) from `createdByClerkUserId`
4. Routes add: `addHook("onRequest", app.authenticate)` + `orgContext` preHandler per group
5. Webhook route is in its own `fastify.register()` scope (raw body parser for HMAC)

---

## All API Endpoints

| Method | Path | Auth | Purpose |
|--------|------|------|---------|
| GET | /health | No | `{status:"ok", timestamp}` |
| POST | /api/v1/orgs | Clerk | Create org (idempotent) |
| GET | /api/v1/me | Clerk+Org | User profile + connections |
| GET | /api/v1/github/install-url | Clerk | GitHub App install URL |
| GET | /api/v1/github/status | Clerk | `{connected, accountLogin?}` |
| GET | /api/v1/github/manage-url | Clerk+Org | GitHub settings URL |
| POST | /api/v1/github/sync-repos | Clerk+Org | Reconcile DB repos with GitHub install; → `{status:"sync_started", syncJobId}` |
| GET | /api/v1/github/sync-status | Clerk | Last 24h sync jobs (max 10); auto-fails jobs >10min |
| POST | /api/v1/github/callback | Clerk+Org | Store GitHub connection + queue INGEST_REPOS |
| GET | /api/v1/repos | Clerk+Org | List repos (ordered by updatedAt desc) |
| GET | /api/v1/repos/:id | Clerk+Org | Single repo |
| DELETE | /api/v1/repos/:id | Clerk+Org | Delete repo + cascade |
| POST | /api/v1/repos/:id/sync | Clerk+Org | Single-repo sync (dedup check) → `{status:"sync_started", syncJobId}` (202) |
| GET | /api/v1/repos/:id/files | Clerk+Org | List files; `?extension&isDoc&page&pageSize` |
| GET | /api/v1/confluence/auth-url | Clerk+Org | OAuth URL (state in Redis 10min TTL) |
| GET | /api/v1/confluence/status | Clerk | `{connected, siteUrl?, lastSyncedAt?}` |
| GET | /api/v1/confluence/callback | Browser | OAuth redirect → decrypt/store tokens + queue INGEST_CONFLUENCE |
| GET | /api/v1/freshness/summary | Clerk+Org | `{fresh, drifting, stale, dead}` counts |
| GET | /api/v1/freshness/pages | Clerk+Org | Paginated; `?score&spaceKey&page&pageSize&sortBy&order` |
| GET | /api/v1/freshness/pages/:id | Clerk+Org | Detail with changeSummary + relatedCommits |
| GET | /api/v1/architecture | Clerk+Org | `{nodes: ArchitectureNode[], edges: ArchitectureEdge[]}` |
| GET | /api/v1/architecture/:nodeId | Clerk+Org | Single node + edges + related names |
| GET | /api/v1/trails | Clerk+Org | Paginated PR impact feed (last 30d); `?page&pageSize&repoId` |
| GET | /api/v1/trails/:id | Clerk+Org | Trail event detail |
| GET | /api/v1/settings | Clerk+Org | GitHub/Confluence/Slack status + champions[] |
| PUT | /api/v1/settings/slack | Clerk+Org | Store Slack webhook (encrypted); `{webhookUrl, channelName?}` |
| POST | /api/v1/settings/champions | Clerk+Org | Add champion; `{clerkUserId, displayName, email?, serviceName}` → 201 |
| DELETE | /api/v1/settings/champions/:id | Clerk+Org | Remove champion (204) |
| POST | /api/v1/sync | Clerk+Org | Full manual sync; queues INGEST_REPOS + INGEST_CONFLUENCE |
| POST | /api/v1/webhooks/github | HMAC | GitHub webhook; `pull_request` merged → PROCESS_PR_WEBHOOK |

---

## Job Handlers & Job Chain

```
GitHub App install
  → POST /github/callback
    → INGEST_REPOS (queue: github-ingestion)
      → EXTRACT_DEPENDENCIES (queue: github-ingestion)
        → BUILD_ARCHITECTURE (queue: architecture-build)

Confluence OAuth
  → GET /confluence/callback
    → INGEST_CONFLUENCE (queue: confluence-ingestion)
      → LINK_DOCS_TO_CODE (queue: llm-analysis)
        → COMPUTE_FRESHNESS (queue: freshness-computation)
          → SEND_SLACK_ALERT (queue: slack-alerts) [on score downgrade]

GitHub PR merged webhook
  → POST /webhooks/github
    → PROCESS_PR_WEBHOOK (queue: webhook-processing)
      → COMPUTE_FRESHNESS (affected pages only)
```

### Worker Concurrency
GitHub=1, Confluence=2, Freshness=3, Webhook=5, LLM=3, Slack=5, Architecture=1

### Job Details

**INGEST_REPOS** `{orgId, installationId, syncJobId?, repoIds?}`
- Fetches GitHub install token → lists repos → upserts Repository+File records
- Fetches file tree recursively, batch-gets last commits (500/repo limit)
- isDoc=true for: `.md .mdx .rst .txt`; code: `.ts .tsx .js .jsx .py .go .java .rb .rs`
- Updates SyncJob progress 5%→100%

**EXTRACT_DEPENDENCIES** `{orgId}`
- Tree-sitter parses imports from `.ts .tsx .js .jsx .mjs .py .go` files
- Resolves relative imports → upserts Dependency (sourceFileId → targetFileId)

**INGEST_CONFLUENCE** `{orgId}`
- Decrypts OAuth token, refreshes if expired, re-encrypts
- Upserts ConfluenceSpace + ConfluencePage records (SHA256 content hash, 50/batch)

**LINK_DOCS_TO_CODE** `{orgId, pageIds?}`
- Regex: GitHub URLs, file paths (src/lib/etc), REST endpoints
- Claude API: LLM reference detection
- Creates DocCodeRef (confidence: 1.0 regex, 0.5-0.9 LLM)

**COMPUTE_FRESHNESS** `{orgId, pageIds?}`
- staleDays = max(0, codeLastCommit - docLastUpdated in days)
- fresh ≤7d, drifting ≤30d, stale ≤90d, dead >90d
- Claude API: generates changeSummary for stale/dead pages
- Upserts FreshnessScore; dispatches SEND_SLACK_ALERT on downgrade

**PROCESS_PR_WEBHOOK** `{orgId, repoId, prNumber, prTitle, prAuthor, mergedAt}`
- Gets PR file changes → matches to File records → maps to ServiceNodes
- Traces ServiceEdges (downstream impact)
- Creates TrailEvent {blastRadius, affectedServices, affectedDocs}
- Dispatches COMPUTE_FRESHNESS for affected pages

**BUILD_ARCHITECTURE** `{orgId}`
- Detects monorepo dirs: packages/ services/ apps/ modules/ libs/
- Creates ServiceNode per package/service (basePath, fileCount)

**SEND_SLACK_ALERT** `{orgId, pageId, previousScore, newScore, prNumber, prTitle}`
- Decrypts Slack webhook → posts formatted message with page title, score, staleDays

---

## Prisma Models

| Model | Key Fields |
|-------|-----------|
| Organization | id, name, clerkOrgId, createdByClerkUserId |
| GitHubConnection | orgId(1:1), installationId, accountLogin, accountType |
| Repository | orgId, githubRepoId, name, fullName, defaultBranch, language, lastSyncedAt, fileCount |
| File | repoId, path, extension, contentHash, lastCommitDate, lastCommitSha, lastCommitAuthor, sizeBytes, isDoc |
| Dependency | sourceFileId, targetFileId, dependencyType, rawImportPath |
| ConfluenceConnection | orgId(1:1), cloudId, siteUrl, accessToken(enc), refreshToken(enc), tokenExpiresAt, scopes |
| ConfluenceSpace | orgId, confluenceSpaceId, key, name, type |
| ConfluencePage | spaceId, confluencePageId, title, contentHash, lastUpdatedAt, lastUpdatedBy, parentPageId, status |
| DocCodeRef | pageId, fileId, repoId, refType, refValue, confidence |
| FreshnessScore | orgId, pageId, score(fresh\|drifting\|stale\|dead), staleDays, codeLastChangedAt, docLastUpdatedAt, relatedCommits(JSON), changeSummary |
| ServiceNode | orgId, name, repoId, basePath, fileCount, healthScore, metadata(JSON) |
| ServiceEdge | sourceNodeId, targetNodeId, edgeType, weight |
| TrailEvent | orgId, repoId, prNumber, prTitle, prAuthor, prMergedAt, changedFiles(JSON), affectedServices(JSON), affectedDocs(JSON), blastRadius |
| SyncJob | orgId, scope(org\|repo), repoId, status(active\|done\|failed), progress(0-100), error, startedAt, completedAt |
| Champion | orgId, clerkUserId, displayName, email, serviceName |
| SlackConnection | orgId(1:1), webhookUrl(enc), channelName |

---

## Shared Constants (packages/shared/src/constants.ts)

```typescript
QUEUES = { GITHUB_INGESTION, CONFLUENCE_INGESTION, FRESHNESS_COMPUTATION, LLM_ANALYSIS, WEBHOOK_PROCESSING, SLACK_ALERTS, ARCHITECTURE_BUILD }
JOBS = { INGEST_REPOS, EXTRACT_DEPENDENCIES, INGEST_CONFLUENCE, LINK_DOCS_TO_CODE, COMPUTE_FRESHNESS, PROCESS_PR_WEBHOOK, BUILD_ARCHITECTURE, SEND_SLACK_ALERT, NIGHTLY_FULL_SYNC }
FRESHNESS = { FRESH_MAX_DAYS:7, DRIFTING_MAX_DAYS:30, STALE_MAX_DAYS:90 }
SYNC_STATUS = { ACTIVE, DONE, FAILED }
SYNC_STALE_MINUTES = 10
type FreshnessScore = "fresh"|"drifting"|"stale"|"dead"
```

## Crypto (packages/shared/src/utils/crypto.ts)
- AES-256-GCM; 12-byte IV, 16-byte auth tag; hex key = 64 chars (32 bytes)
- Format: `iv:authTag:ciphertext` (all hex)
- `encrypt(plaintext, hexKey)`, `decrypt(encryptedValue, hexKey)`

## Errors (packages/shared/src/errors.ts)
- `AppError(message, statusCode?, code?)` → base class
- Subclasses: `NotFoundError(404)`, `UnauthorizedError(401)`, `BadRequestError(400)`, `ConflictError(409)`

## Integration Clients (packages/worker/src/integrations/)
- **github.client.ts**: App JWT (RS256, 10min), `getInstallationToken`, `listRepos`, `getFileTree`, `getFileCommits`, `getFileContent`, `getPRFiles`
- **confluence.client.ts**: `getValidToken(orgId)` (decrypt+refresh+re-encrypt), `listSpaces`, `listPages`, `getPageContent`
- **claude.client.ts**: `callClaude(systemPrompt, userMessage)` → Anthropic API
- **slack.client.ts**: `sendSlackMessage(webhookUrl, payload)`

## File Locations
- API routes: `packages/api/src/routes/` (health, orgs, me, github, repos, confluence, freshness, architecture, trails, settings)
- Job handlers: `packages/worker/src/jobs/` (ingestRepos, extractDependencies, ingestConfluence, linkDocsToCode, computeFreshness, processWebhook, buildArchitecture, sendSlackAlert)
- Plugins: `packages/api/src/plugins/` (auth, cors, errorHandler)
- Middleware: `packages/api/src/middleware/orgContext.ts`
- Shared: `packages/shared/src/` (constants.ts, errors.ts, types/, utils/)
- Prisma: `packages/shared/prisma/schema.prisma`
- Integrations: `packages/worker/src/integrations/`
