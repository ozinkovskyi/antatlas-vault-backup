---
id: ATL-018
type: story
status: done
priority: p1
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-08
completed: 2026-06-08
target: 2026-06-15
estimate: M
---

> **2026-06-08 close note** — Shipped on `feat/mcp-implementation` in 3 commits:
> - `7525d9e` — migration `20260608223000_add_personal_access_tokens` (PersonalAccessToken table + Organization.mcpSubdomain + RLS) + `packages/shared/src/mcp/{tokenFormat,subdomain}.ts` + 23 unit tests
> - `c08ab43` — `packages/api/src/routes/tokens.ts` (POST/GET/DELETE /api/v1/tokens) + 8 integration tests
> - `f8b5975` — `packages/mcp/src/middleware/patAuth.ts` (full pipeline: subdomain→orgId via Redis cache → Bearer parse → scrypt verify → expiry/revoked/cross-tenant → per-IP/prefix/subdomain failure rate limits → per-org success bucket → request.org+userId+pat decoration → lastUsedAt touch) + 13 hermetic tests
>
> Dashboard PAT UI is a separate story (deferred per the original "CLI/Postman for MVP" note). RLS Phase 1b tightening on `personal_access_tokens` rolls into [[ATL-071-story-rls-phase-1b-restrictive|ATL-071]] alongside every other multi-tenant table.

# ATL-018 — PAT (Personal Access Token) Auth for MCP

## Why

MCP is machine-to-machine; the existing Clerk session model doesn't apply. PATs are what every dev tool integrates with (Cursor, Claude Code, etc.). Must land before any tool ships because every tool inherits the auth/orgContext.

Source: [[project_mcp_server_system_design]] §Auth model.

## Definition of Done

- [ ] Prisma model `PersonalAccessToken` added: `id`, `orgId`, `userId`, `prefix` (8 char, plaintext for display), `secretHash` (bcrypt/argon2 of secret), `scope` (enum: `mcp:read`), `name`, `createdAt`, `lastUsedAt`, `expiresAt?`, `revokedAt?`, `repoAllowlist?` (string[])
- [ ] Prisma model `Organization` adds `mcpSubdomain` (unique, lowercase, 3-30 chars, kebab — validated on org create + change); default derived from org name on first PAT creation
- [ ] Migration follows expand pattern ([[feedback_schema_migration_discipline]])
- [ ] Token format: `aamcp_<prefix>_<secret>` (Auth Antatlas MCP); secret is 32 char base64url, generated via `crypto.randomBytes`
- [ ] API routes (in `packages/api/src/routes/tokens.ts`):
  - `POST /api/v1/tokens` — create new PAT, returns full token ONCE (never again) + the customer's MCP URL `https://<orgSlug>.mcp.antatlas.dev`
  - `GET /api/v1/tokens` — list (prefix + name + dates only)
  - `DELETE /api/v1/tokens/:id` — revoke (sets `revokedAt`)
- [ ] **Subdomain → orgId resolution cache** (Redis key `mcp:subdomain:<slug>` → orgId) — populated on cluster boot from DB, refreshed on subdomain change or PAT revoke. Hot path never hits Postgres for resolution.
- [ ] MCP middleware `patAuth`:
  - [ ] Extract subdomain from `Host` header → resolve to orgId (Redis cache, 404 if unknown)
  - [ ] Parse Bearer token prefix, lookup hash, constant-time compare
  - [ ] Check expiry, revocation, scope
  - [ ] **Cross-tenant probe detection**: if `token.orgId != subdomain.orgId` → 401 + `OrgAuditEvent` with `eventType: "mcp.cross_tenant_attempt"` + log warning
  - [ ] Decorate `request.org` with orgId
  - [ ] **`SET LOCAL app.org_id = '<uuid>'`** on the Prisma connection for this request (activates RLS — depends on [[ATL-022-story-postgres-rls-rollout]])
- [ ] `OrgAuditEvent` written on PAT create, revoke, cross-tenant attempt (per [[feedback_security_boundaries]])
- [ ] Rate-limit auth failures: per-prefix + per-IP + per-subdomain (slow credential stuffing + subdomain enumeration)
- [ ] **Per-org rate limit** on successful requests: Redis token bucket key `mcp:rl:<orgId>` — default 1000 req/hour, configurable per org. Returns 429 with `Retry-After` header.
- [ ] Two-org tests: token from org-A cannot read org-B data; token from org-A on subdomain-B returns 401 + audit ([[feedback_test_strategy]])
- [ ] Token never appears in logs; redact `Authorization` header (per [[feedback_observability_baseline]])

## Notes

- Dashboard UI for token management is a separate frontend story (defer; CLI/Postman for MVP).
- OAuth 2.1 is Phase 2 — capture as ADR but don't build for MVP.

## Linked

- ADR-005 (`antatlas-api/tasks/adr-005-mcp-package-location.md`) — package location decision (PAT routes live in `packages/api`, validation in `packages/mcp`)
- [[project_mcp_server_system_design]]
- [[feedback_security_boundaries]], [[feedback_multi_tenancy_invariants]], [[feedback_schema_migration_discipline]]
- Epic: [[ATL-001-epic-pre-flight]]
