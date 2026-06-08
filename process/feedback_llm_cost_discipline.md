---
name: feedback-llm-cost-discipline
description: "AntAtlas margin survives or dies on LLM cost. Rules: prompt caching mandatory, model tiering via modelForRole, token accounting per request, per-feature budgets, never call LLM in hot loops."
metadata:
  node_type: memory
  type: feedback
  last_validated: 2026-06-08
---

LLM spend is the single largest variable cost in AntAtlas's cost model ([[project_pricing_investigation_2026_06]]). At the $390 Team tier, a single uncached 50K-token drafter run for one doc eats meaningful margin. A regression in caching, model selection, or fan-out can flip the unit economics overnight. Treat LLM cost as a first-class engineering invariant, not an optimization to revisit later.

**Why:** AntAtlas 2026-06-07. Current good practice: `modelForRole(role)` abstraction at `packages/worker/src/integrations/claude.client.ts:7-39` separates intent (role) from concretion (model id) — SOLID-correct, env-overridable. Prompt caching IS in use (`cache_control: ephemeral` at line 165 + 432). But there's no enforcement layer: a future PR can call the Anthropic SDK directly bypassing `modelForRole`, omit `cache_control`, or call from inside a per-document loop and silently 10× the bill before the next monthly invoice arrives. The [[ATL-013-story-llm-cost-audit|LLM cost audit story]] exists precisely because drift is the expected path.

**How to apply:**

- **Never import `@anthropic-ai/sdk` directly outside `claude.client.ts`.** Every LLM call goes through the role-based client (`makeRoleCaller`, `callClaudeWithUsage`, etc.). Adding a new use case means adding a new `LlmRole`, not bypassing the abstraction. If reviewing a PR that imports the SDK directly, reject it.
- **Prompt caching is mandatory** when the system prompt is >1024 tokens and reused across calls. The client wraps system prompts with `cache_control: { type: "ephemeral" }` already — preserve this. If you write a new prompt without cache_control because it's "just a one-off", you're wrong; instrument or remove the call.
- **Token accounting per call.** `callClaudeWithUsage` returns `cacheReadInputTokens`, `inputTokens`, `outputTokens`. Every caller MUST persist these via `PrismaUsageRecorder` (already wired for drafter). No usage event = no visibility = no budget enforcement = no pricing decisions.
- **Model tiering is a product decision, not a perf knob.** Sonnet for drafters, Haiku for classification/extraction, Opus only for the rare hard reasoning task. The role-to-model map lives in config — operators can swap a tier under cost pressure without code change. Adding a new role? Default to Haiku and justify upgrade explicitly.
- **Never call an LLM inside a per-document loop.** Batching, structured output, or moving the loop into a single LLM call with a list payload — pick one. A loop over 50 docs that calls the LLM each iteration is a 50× cost regression masquerading as "thoroughness".
- **Per-feature LLM budget.** Each feature using the LLM has an implicit cost envelope. Document it (e.g., "drafter: 1 call per proposal, ≤50K input tokens, ≤8K output, cached system prompt"). On cost-model audit (see [[ATL-013-story-llm-cost-audit]]), drift here triggers the Sept 1 SLA gate decision.
- **Streaming is for UX, not cost.** A streaming call costs the same as a non-streaming call. Do not enable streaming on background worker jobs.
- **Test discipline**: golden tests with recorded responses for LLM-touching paths (see [[feedback_test_strategy]]). Live-call tests in CI = surprise bills + flakiness.

**Sept 1 SLA gate ([[ATL-012-story-sept-sla-gate-decision]]) depends on this rule holding.** If LLM-cost discipline drifts, the cost-model assumptions in [[project_pricing_investigation_2026_06]] break, and the Path A / B / C decision flips.

Linked: [[project_pricing_investigation_2026_06]], [[project_pilot_pricing_2026_05]], [[ATL-013-story-llm-cost-audit]], [[feedback_solid]] (modelForRole is the canonical DIP example).
