# Memory Index — AntAtlas

Organized by domain. Wikilinks `[[slug]]` resolve across folders automatically; markdown links below carry the full path.

## Convention for future memories

When saving a new memory, route by topic:

| Folder | What goes there |
|---|---|
| `architecture/` | System design, product logic, code references (backend/frontend/parsers/freshness/impact) |
| `gtm/` | Pricing, roadmap, sales, ICP, positioning, partner kits |
| `legal/` | Entity, payments/invoicing, tax, compliance, fundraising mechanics |
| `process/` | Feedback rules — how to work, when to verify, what not to do (all `feedback_*` memories) |
| `ops/` | Operational TODOs, config-to-do, time-bound action items |
| `people/` | Humans in the funnel — design partners, prospects, advisors, investors. One file per person (`person_<firstname>_<lastname>.md` or `person_<handle>.md`). Frontmatter: role, source, status, last-contact. Narrative beats fields. |
| `backlog/` | THE work backlog (epics/stories/tasks, ID `ATL-NNN`). Convention in [[process/feedback_backlog_system]]. Update on every work-related conversation. Items live in a hierarchy: `items/ATL-NNN-epic-<slug>/ATL-MMM-story-<slug>/ATL-PPP-task-<slug>.md` (since 2026-06-08). Status in frontmatter only; cascade close: tasks-done → story-done → epic-done → mv to `archive/`. |
| `sprints/` | One sprint = one roadmap phase. `sprints/current/` holds the active sprint file; `sprints/past/` archives shipped ones. Sprint file = Goals + In-sprint items (by track) + Exit gate + Retro. Convention in [[process/feedback_backlog_system]]. |

If a memory genuinely spans two domains, put it where its **primary action** lives, link from the other.

---

## Architecture

- [AntAtlas backend project context](architecture/project_antatlas_backend.md) — monorepo at backend/, local pnpm path, build commands, all 9 phases complete
- [AntAtlas Backend Reference](architecture/ref_backend.md) — Fastify API endpoints, BullMQ job chain, Prisma models, plugins, integrations, constants
- [AntAtlas Frontend Reference](architecture/ref_frontend.md) — React SPA: pages, components, hooks, all API endpoints, routing, types, state management
- [Engine redesign (P1+P2+12/17 P3 shipped 2026-05-02)](architecture/project_engine_redesign_diagrams.md) — webhook-first / event-log / spec-first hybrid; 4 diagrams + hot zones; 5 open: 2 Atlassian-scope-gated (B.1/2), 3 prod-cutover-gated (C.1/2/3) with explicit ownership
- [Freshness decision logic](architecture/project_freshness_decision_logic.md) — canonical rules for freshness algo: 4 filters, category weights, BREAKING_SET, match thresholds, proposal state machine, worked examples, blind spots, constants
- [AntAtlas Freshness Workflow](architecture/ref_freshness_workflow.md) — as-built dual-track scoring (legacy FreshnessScore vs new DocFreshnessState), triggers, weights, failure modes, Staff-Eng audit + 6/10 rating
- [Impact feature (F3) system design](architecture/project_impact_feature_system_design.md) — post review-trio refinement: drafter + diff + Confluence write-back; trust-gate adds `docBodyToLLM` consent; abstain path; gated 2-stage rollout (F3a decision-support, F3b eval-gated write-back)
- [AntAtlas MCP Server — System Design](architecture/project_mcp_server_system_design.md) — new `packages/mcp` (HTTP/SSE + stdio), **per-customer subdomain (`<orgSlug>.mcp.antatlas.dev`) + 5 isolation primitives (subdomain identity / PAT / Postgres RLS / per-org cache namespace / per-org rate limits)**, tier-based deployment upgrades (Team shared → Enterprise dedicated → optional self-host), PAT auth, 3 MVP tools, Postgres FTS for MVP→pgvector Phase 2, read-only by design, capacity plan 5/50/200 customers, unlocks $390→$990 pricing trajectory
- [AntAtlas MCP — App Connections & Boundaries](architecture/project_mcp_connections_diagram.md) — wildcard DNS → subdomain → orgId resolution → PAT auth → RLS → cache → query → SSE response flow; ownership table per resource; what MUST be shared (RLS GUC, Prisma version, logging) vs what may diverge between processes
- [API Observability](architecture/project_api_observability.md) — Structured pino logging on every Fastify route — requestId per request, orgId/userId attached, requestId propagated into BullMQ job payloads as parentRequestId, strict redaction. Day-one prerequisite for First Contact.
- [Job Dedup Keys (deterministic BullMQ jobId)](architecture/project_job_dedup_keys.md) — Deterministic BullMQ jobId derivation rule per call site. Closes the duplicate-chain class (GitHub retries, user double-click, restart mid-chain). Convention table + retention sizing + chain hand-off rules + orgId-scoped keys for multi-tenant safety.
- [Zod Schema Scaffolding at Process/Trust Boundaries](architecture/project_zod_schema_scaffolding.md) — Zod schemas at every process/trust boundary — webhooks, BullMQ job payloads, Anthropic responses, Fastify routes. Env is already Zod'd via config.ts; this design fills the remaining boundaries. Replaces JSON.parse-as-cast and naked TS interfaces.

## GTM

- [Pricing model snapshot 2026-06-01-v2 (cost-truthful)](gtm/project_pilot_pricing_2026_05.md) — 4-tier ladder: $0 Design Partner / $390 Team (list $500) / $1,490 Business / $4,500+ Enterprise (or $2,900 BYOK). Solo $150 KILLED. Sept 1 SLA gate: hours/week per customer must hit ≤1h or switch to Path B/C.
- [Pricing deep investigation 2026-06-01](gtm/project_pricing_investigation_2026_06.md) — standalone investigation: full competitor research (10 tools), cost model methodology, 3 scenarios (current/target/moderate), 3 paths (Team-keep/skip/raise), Sept 1 SLA gate decision framework, LLM cost audit recommendation. **§6: 18-month pricing trajectory** $390→$990 Team / $1,490→$3,490 Business / $4,500→$12,500 Enterprise tied to knowledge graph + MCP + spec drift; platform-earned-not-declared rule with 5 criteria. Re-read when actuals change.
- **[Roadmap v2 — WebSummit → SF 2026-06-18](gtm/project_roadmap_v2_websummit_sf_2026_06.md)** — 🟢 ACTIVE snapshot. North Star $4,500 MRR + ≥1 Business + Day-30 retention. 3-path fork (Primary/Backup/Third) with explicit Jul 20 + Sep 27 switch triggers. Phases 0-5 (Jun 2026 → Q3 2027) including SF relocation. YC F26/W27 reapply slots. Slush Helsinki parallel hedge. Wedge re-framed to AI-bill-economics. Hard NO list updated.
- [Roadmap v1 to paid + WebSummit](gtm/project_roadmap_to_paid_2026_06.md) — ⚠️ SUPERSEDED 2026-06-18. Historical reference for risk-mitigation table + sequencing rationale + target-metrics table. Read v2 first.
- [Social platform strategy 2026-06](gtm/project_social_platform_strategy_2026_06.md) — 3 active channels (LinkedIn company page · X launch-day · HackerNews) + 8 defensive name claims (npm/YouTube/Reddit/Dev.to/Bluesky/PH/IG/TT) + 2 domains (.com/.io). Personal accounts DARK until founder resignation. Post discipline = number + commit + CTA, all three required.
- [Sales Partner Kit](gtm/ref_sales_partner_kit.md) — pointer to `docs/sales/sales-partner-kit.md`: 17-section EN kit for commission B2B partner (pitch, ICP, templates, objections, 30-day plan)
- [Competitive landscape 2026-06-19](gtm/project_competitive_landscape_2026_06.md) — 4-layer model (model/prompt/context/observability) showing where each "competitor" sits. NO direct competitors on context-layer AI cost reduction today. Helicone/LiteLLM/Portkey/OpenRouter = adjacent (model layer) — position as COMPLEMENT not competitor. 3 commodification risks (Cursor 30%, Helicone/Portkey 20%, Anthropic/OpenAI 10%). Defensible pitch responses for 6 common buyer objections. Re-read before any pitch with competitor framing question.
- [Idea quality score 2026-06-20](gtm/project_idea_quality_score_2026_06.md) — YC-style 5/10 today, trajectory к 7/10 by Sep 27 if Primary Path. Breakdown — Idea size 7/10 · Founder/market fit 6/10 · Ease to start 6/10 · Early customer feedback 3/10. Sub-scores на founder fit dimension. Re-evaluate at each phase exit. Honest framing for YC F26 reapply "what's new" — deltas, не self-rating.
- [Launch strategy 2026-06-21](gtm/project_launch_strategy_2026_06.md) — 9 launch types ranked. NOW: Silent (default) + Stranger (PRIMARY, First Contact Jun 22-Jul 12) + Social (LinkedIn posts series). LATER Q4 2026+: Press + New product launch (gated on ≥3 paid + WebSummit). NEVER: Request access (artificial scarcity) + Pre-order (wrong category). Partial: Friends&family (smoke-test only) + Online community (Show HN OSS-audit only Jun 29). Sequencing diagram + re-evaluation triggers at each phase exit.
- [Discovery Playbook v1 — 2026-06-22](gtm/discovery_dm_template_2026_06.md) — Full progression playbook Discovery → Paid (Stages 0-8). Section 1: LinkedIn first-DM template (~115 words, Mom Test compliant, "stale doc is only the visible symptom" framing). Section 2: 4 qualification signals (pain severity + trigger event + tried-and-failed + budget/authority) + 30-min Discovery call structure (5 timeboxes) + post-call triage CSV fields + Validation follow-up script + Pilot offer template + Convert 3-options script + funnel math (200 msgs → 5 signed) + daily rhythm + 6 hard disqualify criteria + 3 founder failure modes. Core rule: don't advance prospect until they pull you forward. Reply-rate kill switch <2% Jul 1.
- [Grants & Accelerators Landscape — 2026-06-22](gtm/grants_landscape_2026_06.md) — Deep research synthesis from 4 parallel subagents (~80 programs verified Jun 22). Hard kills: US federal SBIRs (citizenship rule), AI-safety foundation grants (nonprofit-only), EU programs (entity-required), most PT grants (Lda required), IFICI (5-yr residency rule). Realistic grant ceiling ~$130-300K. Credits stack $1.5-2M in-kind. Tier A apply-now: Mercatus EV + Cosmos + NLnet NGI (Aug 1 deadline) + AWS GenAI + CF Workers Launchpad + Santander X Global (Sep 11). Retractions: Pioneer.app (closed 2024), Neo Accelerator (SF residency conflict), SPC downgraded to Tier C. 7 status-verify-before-action items. Re-verify quarterly + post-major-milestone.

## Legal

- [Legal — Delaware C-corp decision 2026-06](legal/legal_entity_decision_2026_06.md) — Delaware via Stripe Atlas (rejected Portugal Lda): SF-aligned, **best case $1.5-2.5K Y1 + $1.7-2.6K/yr Y2+ ≈ $140-220/mo** (verified 2026-06-03), $8-30K realistic credit cash-impact, Anthropic standard ONE-SHOT $300-1,300 solo, Anthology Fund separate, ITIN 7-11wk bottleneck, Form 5472 $25K penalty, PT CFC likely not triggered (verify), Jun 7-21 + Mar 1/Mar 15 2027 hard deadlines
- [Legal — Execution plan checklist 2026-06](legal/legal_execution_plan_2026_06.md) — 7-phase Delaware C-corp execution guide. **🟡 PHASE C ACTIVE 2026-06-05** (Atlas submitted Jun 5, EIN expected Jul 1-10). 10M/9M/1M structure, 4yr/1yr/double-trigger, IP contribution, no SSN/ITIN (using PT NIF strategy). EIN = 100% Atlas-managed, NO action from founder. ITIN DEFERRED. IFICI confirmed NOT eligible. Still pending: A3d social handles claim. A1 PT advisor visit OPTIONAL.
- [Legal — Payments implementation 2026-06](legal/legal_payments_implementation_2026_06.md) — Mercury + Stripe stack for EU + US B2B SaaS invoicing. EU reverse-charge VAT mechanics + W-8BEN-E, US sales-tax nexus thresholds ($100K/state), invoice template requirements, tier-specific flow (Team self-serve / Business invoiced / Enterprise wired). Use Phase 3 Sept 7+ when first customer signs.
- [SF relocation track 2026-06](legal/project_sf_relocation_track_2026_06.md) — E-2 Treaty Investor visa primary path (PT is treaty country, AntAtlas as investment vehicle). Capital floor ≥$150K committed. Burn rate jumps 2.5x ($3K PT → $5-8K SF). Realistic file Q1 2027 post-raise → approve Q2 → move Q3-Q4 2027. O-1A hedge if WebSummit press materializes. YC acceptance = forcing function.

## Process

### Workflow & collaboration — Claude's operating system

- **[Claude orchestration (READ FIRST)](process/feedback_claude_orchestration.md)** — top-level operating rule: session lifecycle, decision framework (act vs surface vs ask), persona routing (which expert lens for which problem), verification rigor tiers, context discipline. All other rules subordinate to this for HOW to behave.
- **[Lead with the answer — first sentence ALWAYS](process/feedback_lead_with_answer.md)** — 🚨 Every response opens with direct, concise-but-substantive answer in sentence 1. No preamble, no "Понял —", no plan-narration. Set 2026-06-18.
- **[Response density discipline](process/feedback_response_density.md)** — 🚨 Length caps: tactical Q ≤150 words, strategic Q ≤500, playbooks ≤1500. No reflexive "save to memory?", "anti-patterns" tables, "Variant B" stacks, or post-summary recaps. Lead-with-answer is necessary but not sufficient — also cap total length. Set 2026-06-22 after density-bloat drift observed across launch-types + evaluation-scheme + grants-research responses.
- **[Verify external status before recommending](process/feedback_verify_external_status.md)** — 🚨 Before recommending ANY external program / fund / grant / accelerator / tool / URL / deadline, WebFetch verify current status OR mark "STATUS UNVERIFIED — needs founder check". Training-data recall is stale by months-to-years. Caught after Pioneer.app (closed 2024) + Neo Accelerator (SF residency conflict) were recommended without verify. Set 2026-06-22.
- [Subagent strategy](process/feedback_subagent_strategy.md) — when to spawn what (Explore / Plan / general-purpose / claude-code-guide), parallelism rules, prompt quality, never delegate understanding
- [GTM execution](process/feedback_gtm_execution.md) — Claude as GTM partner not just eng: auto-update `people/`, capture voice, log competitors, write GTM ADRs, pipeline state transitions, never silently send customer-visible content
- [Premature visibility — finding-led not vision-led until Oct 2026](process/feedback_premature_visibility.md) — content must cite real OSS targets + specific numbers + commit attribution. No vision memos / platform-overclaim articles / public release / ProductHunt until ≥3 paid customers. 3-criteria check on every content proposal. Vision memos defer to Oct on pilot data.
- [Founder employment constraint — RESOLVED 2026-05](process/feedback_founder_employment_constraint.md) — 🟢 Founder dropped main job May 2026 (confirmed 2026-06-18). Personal LinkedIn/X UNBLOCKED. Constraint closed; First Contact mix reverts to 150 cold + 40 LinkedIn DM + 10 warm = 200. WebSummit attendance + investor outreach no longer gated.
- [Knowledge graph maintenance](process/feedback_knowledge_graph_maintenance.md) — memory hygiene: continuous (per-write), weekly, monthly. Broken-link check script. Contradiction detection. Forward-ref discipline.
- **Skill: `/standup`** — end-of-day ritual (DONE log update, learnings capture, tomorrow's top-3 with dependency-aware ordering, optional one-line journal). Defined in `~/.claude/skills/standup/SKILL.md`; uses `~/.claude/projects/-Users-vozinkovskyi-dev-antatlas/scripts/standup_data.sh`.
- **Skill: `/backlog-audit`** — weekly hygiene sweep (added 2026-06-08). Surfaces stale in-progress, cascade-close candidates (story + epic), broken wikilinks, hierarchy mismatch, WIP discipline, DONE.md sync gaps. Read-only by default; mutations batched and require explicit user yes per category. Defined in `~/.claude/skills/backlog-audit/SKILL.md`; uses `~/.claude/projects/-Users-vozinkovskyi-dev-antatlas/scripts/backlog_audit.sh`.
- [Workflow charter](process/feedback_workflow_charter.md) — plan mode default · subagent strategy · verification before done · demand elegance · autonomous bug fixing · task mgmt · core principles
- [Post-task protocol](process/feedback_post_task_protocol.md) — after every task: run tests, add tests, typecheck, verify trust model, summarize, stop. Never auto-advance.
- [Backlog system rules](process/feedback_backlog_system.md) — when user discusses work, update `backlog/`. Schema, transitions, cross-linking, never invent items.
- [ADR for every architectural decision](process/feedback_adr_decisions.md) — record design / trade-off decisions as `tasks/adr-NNN-{slug}.md`. Status / Context / Decision / Consequences / Alternatives.
- [Investigations & features in docs/](process/feedback_investigation_docs.md) — investigations → `docs/investigations/`, features → `docs/features/`. Separate from ADRs (decision-focused) and tasks/ (work tracking).
- [Pre-build relevance audit](process/feedback_pre_build_relevance_audit.md) — before building infra to satisfy a DoD that blames existing storage/state, grep the writers. Zero consumers = failure mode can't fire = deletion may be the answer (ATL-028 finding).
- [Schema-vs-code audit](process/feedback_schema_vs_code_audit.md) — when a DoD targets defensive code, check if schema (or sibling system layer) already enforces the invariant. If yes, code-comment + audit-SQL beats cascading refactor. Same pattern catches DoDs whose backend half was already shipped (ATL-031, ATL-034 findings).

### Engineering principles (Principal-tier — non-negotiable)

- [Multi-tenancy invariants](process/feedback_multi_tenancy_invariants.md) — `orgId` discipline at every layer: schema, query, index, log, test. One forgotten clause = cross-tenant leak. 34/42 models multi-tenant today.
- [Async job correctness](process/feedback_async_job_correctness.md) — BullMQ: idempotency, bounded fan-out, dedup keys, dead-letter visibility, schema-versioned payloads. Every job runnable 3× safely.
- [LLM cost discipline](process/feedback_llm_cost_discipline.md) — `modelForRole` mandatory, prompt caching mandatory, token accounting per call, per-feature budgets, never call LLM in loops. Pricing depends on this.
- [Type safety at boundaries](process/feedback_type_safety_boundaries.md) — Zod schemas in `packages/shared/src/schemas/` for every process/trust boundary. Job payloads, webhooks, env, external APIs. Never raw Prisma in API responses.
- [Observability baseline](process/feedback_observability_baseline.md) — every request + every job logs with structured fields. orgId/requestId/jobId always. Strict redaction (no doc bodies, no tokens). API has 0 logger calls today — fix.
- [Security boundaries](process/feedback_security_boundaries.md) — webhook sig verification first, OAuth scope minimization, encryption-at-rest, no untrusted HTML, outbound allowlist, audit log for sensitive actions.
- [Schema migration discipline](process/feedback_schema_migration_discipline.md) — expand→migrate→contract for any destructive change. Backfills run as jobs, not in migrations. Every migration reviewed for prod lock behavior. Forward-only.
- [Test strategy](process/feedback_test_strategy.md) — integration > unit for data paths. Real Postgres + Redis. Two-org tests for multi-tenancy. Golden tests for LLM. NEVER mock the database. Failing tests block merge.
- [Always follow SOLID + DRY](process/feedback_solid.md) — concrete AntAtlas examples: `modelForRole` (DIP), `docProviders/` (OCP), `packages/shared/` (DRY). Bar is reachable; drift is the risk.

### Code-level rules

- [No hardcoded IDs](process/feedback_no_hardcoding.md) — never paste UUIDs/proposal IDs/env-specific values into code or throwaway scripts; query dynamically (latest-failed, most-recent, argv)
- [Delay auto-close when watching optimistic state](process/feedback_optimistic_watcher_delay.md) — auto-close UI tied to optimistic cache must lag the state change by ~700ms so the user registers the visual transition

### Dev environment

- [Restart BOTH on commit](process/feedback_restart_both_on_commit.md) — after any HEAD-moving antatlas-api commit, restart api AND worker; otherwise dashboard shows "Updates may be delayed" pill
- [Orphan process hygiene](process/feedback_orphan_process_hygiene.md) — always use `pnpm dev:restart`, not `kill $(cat .pids/*.pid)`. Orphan workers from old sessions silently consume half the BullMQ jobs and mask fixes
- [Radix Tabs activates on mouseDown not click](process/feedback_radix_tabs_mousedown.md) — `fireEvent.mouseDown(...)` for tab-switching in tests; `fireEvent.click(...)` is a no-op for Radix Tabs state. Source-only finding from ATL-066 Session 8

## Ops

- [OAuth setup TODO](ops/todo_oauth_setup.md) — GitHub App and Confluence OAuth callback URLs need to be configured (mocked in OnboardingPage)
- [GTM Learning & Discovery tracker](ops/gtm_learning_discovery_tracker.md) — prioritized Apollo Academy learning path (3 phases) + discovery-call funnel progress (200→5 signed). Update as courses complete and reach-outs go live. Tied to First Contact sprint + ATL-010.
- [Programs & applications tracker](ops/programs_applications.md) — single source of truth for every external program AntAtlas applies to (VC funds, accelerators, grants, events, credit programs). Status legend + Active/TODO/Closed/Skipped/Credits tables. YC S26 = rejected May 2026. Anthology Fund todo Jul 15. YC F26 Aug · W27 Oct · Slush Aug 14 · WebSummit Aug 15. Update on every state change; weekly Friday scan.

## Backlog

The single source of truth for work. Entry point: **[[backlog/BACKLOG|BACKLOG]]**. Conventions: [[process/feedback_backlog_system|backlog system rules]].

- [BACKLOG](backlog/BACKLOG.md) — active dashboard
- [INBOX](backlog/INBOX.md) — capture-first
- [DONE](backlog/DONE.md) — chronological log
- [RISKS](backlog/RISKS.md) — risk register
- [RECURRING](backlog/RECURRING.md) — weekly/monthly rituals
- Items: `backlog/items/ATL-NNN-epic-<slug>/ATL-MMM-story-<slug>/ATL-PPP-task-<slug>.md` (hierarchy since 2026-06-08; 5 epics ATL-001…005, stories+tasks ATL-006…052, archive/ for fully-done epics)

## Sprints

One sprint = one [[gtm/project_roadmap_to_paid_2026_06|roadmap]] phase. Active sprint file under `sprints/current/`, rotated to `sprints/past/` on phase exit. Convention in [[process/feedback_backlog_system]].

- [Pre-flight sprint (Jun 1-21, 2026)](sprints/current/pre-flight-2026-06-01_2026-06-21.md) — active. Goals: legal entity live · onboarding works end-to-end · engine hardened · ICP list of 50 staged (scope bumped 2026-06-09). 9/10 GTM execution lift section added 2026-06-09 with day-by-day landing collapse + ICP CSV + Backstage OSS-audit build.
- [First Contact sprint (Jun 22 - Jul 12, 2026)](sprints/current/first-contact-2026-06-22_2026-07-12.md) — planned (promotes 2026-06-22). Goal: 5 signed design partners. Mix: 190 cold email + ~20 company-page-driven + 10 warm intros = ~220 messages. Backstage OSS-audit launch 29 Jun. Reply-rate kill switch 1 Jul. Honors [[feedback_founder_employment_constraint]] until resignation.

## People

One file per human in the funnel (design partners, prospects, advisors, investors, co-founder candidates). Convention: `people/person_<firstname>_<lastname>.md`.

- [Marion Zoé Puertas](people/person_marion_puertas.md) — YC co-founder-matching candidate, non-technical GTM/marketing, Lisbon. Vetted 2026-06-23: real senior marketing operator + complementary to founder's GTM gap, BUT consultant-not-founder risk + marketing≠dev-sales mismatch. Play = discovery call → trial as sales-partner → co-founder decision at Sep 27. Not yet contacted.
