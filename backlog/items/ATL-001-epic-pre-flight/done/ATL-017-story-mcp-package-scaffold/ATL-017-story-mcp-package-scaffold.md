---
id: ATL-017
type: story
status: done
priority: p1
area: eng
parent: ATL-001
created: 2026-06-07
updated: 2026-06-07
completed: 2026-06-08
target: 2026-06-13
estimate: M
shippedAs: packages/mcp scaffold shipped on feat/mcp-implementation (commit 3c0707c). Fastify v5 + @modelcontextprotocol/sdk; subdomain extraction (15 reserved subdomains, 404 fail-closed, /healthz skipped); /healthz contract locked at scaffold time (status/dbOk/redisOk/mcpSdkVersion/processUptime/processStartedAt/processPid/subdomainCacheSize=0); Prisma singleton in lib/prisma.ts + Guard 4 added to scripts/lint-guards.sh (api+mcp scope; worker excluded pending migration story). Root files updated (package.json scripts, scripts/service.sh accepts mcp, docker-compose.yml has commented postgres-replica stanza). No tools registered yet (503 stubs); ATL-018 wires PAT auth, ATL-019 ships tools. 34 tests across 3 test files.
---

# ATL-017 — Scaffold `packages/mcp` (HTTP/SSE + stdio transports, health check, no tools yet)

## Why

MCP server is a new runtime process — needs its own package, build, deploy story, health check, and base middleware before any tool can land. Doing the scaffolding as one story lets [[ATL-018-story-mcp-pat-auth|ATL-018]], [[ATL-019-story-mcp-core-tools|ATL-019]] move in parallel afterward.

Source: [[project_mcp_server_system_design]], [[project_mcp_connections_diagram]].

## Definition of Done

- [ ] New package `packages/mcp/` with `package.json`, `tsconfig.json`, `Dockerfile`, `pnpm` workspace entry
- [ ] Uses `@modelcontextprotocol/sdk` (verify current package name + version on npm)
- [ ] Two transports wired: HTTP/SSE (primary, port 3002) + stdio (fallback for tools that don't support remote MCP)
- [ ] **Wildcard DNS + cert**: `*.mcp.antatlas.dev` A record → cluster load balancer; wildcard TLS cert via Let's Encrypt **DNS-01** challenge (HTTP-01 doesn't support wildcards); auto-renewal verified
- [ ] **Reserved subdomain list** at the cluster level: refuses `admin`, `www`, `api`, `mcp`, `app`, `dashboard`, `status`, `docs`, `root`, `postmaster`, `support`, `help`, `mail`, `staging`, `dev` — these can never be claimed as org slugs
- [ ] Subdomain extraction middleware: parses `Host` header, extracts org slug, returns 404 (fail-closed) if subdomain not in resolution cache
- [ ] `/healthz` endpoint returns: DB connectivity, Redis connectivity, MCP SDK version, subdomain-resolution cache size, process uptime
- [ ] `pino` structured logging from day one (per [[feedback_observability_baseline]]) — no `console.log`
- [ ] Reads `packages/shared` (Prisma client, types, errors)
- [ ] `pnpm dev:mcp` script added; `pnpm dev:restart` updated to include the mcp process
- [ ] Docker compose entry alongside api + worker (use `localhost` subdomain + `/etc/hosts` entries for local dev: `acme.mcp.localtest.me` resolves to 127.0.0.1 — no DNS setup needed)
- [ ] Boot-time crash on missing env vars (per [[feedback_type_safety_boundaries]])
- [ ] **SSE keepalive tuned**: idle timeout 5 min, per-pod max-connection limit (default 500), per-org max-connection limit (default 100)
- [ ] No tools implemented in this story — empty router that returns "no tools registered" if anything is called

## Notes

- Use Hono if MCP SDK fits cleanly; otherwise Fastify for consistency with `api`. Pick what makes the SDK happiest, not what's symmetric.
- The boot guard pattern from [[feedback_orphan_process_hygiene]] applies — add `mcpSingletonGuard` analogous to `workerSingletonGuard`.

## Linked

- ADR-005 (`antatlas-api/tasks/adr-005-mcp-package-location.md`) — package location decision (workspace layout, separate-process rationale, alternatives rejected)
- [[project_mcp_server_system_design]]
- [[project_mcp_connections_diagram]]
- [[feedback_observability_baseline]], [[feedback_type_safety_boundaries]]
- Epic: [[ATL-001-epic-pre-flight]]
