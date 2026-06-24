---
id: ATL-010
type: story
status: in-progress
priority: p0
area: gtm
parent: ATL-001
created: 2026-06-07
updated: 2026-06-18
target: 2026-06-20
---

# ATL-010 — Build ICP-Targeted Prospect List of 50 (RETARGETED to AI-tooling owners)

## Why

[[ATL-002-epic-first-contact|First Contact phase]] needs cold list ready Jun 22. Per discovery findings 2026-06-18, **ICP shift required:** the new wedge ([[ATL-073-story-wedge-reframing-ai-bill]]) anchors on monthly AI tooling bill, not engineer headcount. Old ICP "VP Engineering at Series B SaaS" was correct buyer for the WRONG message. New ICP buys the NEW message.

## Scope changes (vs original 2026-06-07 spec)

| Was | Now |
|---|---|
| 30 → 50 prospects (bumped 2026-06-09) | 50 confirmed |
| ICP: "eng/platform leads at 50-500 dev shops with multi-repo + Confluence pain" | **ICP: Head of AI Engineering / Staff Engineer (AI tooling) / Director Platform Eng at 100-500-eng companies where Cursor/Claude Code/Copilot bill exceeded $50K/quarter Q1 2026** |
| Trigger event: post-migration / new VPE / public incident | **Trigger event: monthly AI tooling bill review meeting** (recurring, every team has it) OR **incident postmortem citing wrong AI-suggested fix from outdated runbook** OR **AI-tooling rollout expanding from pilot to full org** |
| Required columns: `trigger_event`, `trigger_evidence_url`, `confluence_yes_no`, `github_org`, `repo_count_estimate` | Required columns ABOVE **PLUS:** `current_ai_tooling` (Cursor/Copilot/Claude Code/multiple), `est_monthly_ai_spend_usd` (best guess from team size + heaviness signal), `ai_tooling_owner_role` (named decision maker for AI-cost decisions) |

**No row goes on the list without a named trigger event with a URL AND an estimated AI-spend signal.**

## Where to find new ICP signals

- LinkedIn search: title contains "AI Engineering" / "AI tooling" / "DevEx AI" at companies 100-500 eng
- LinkedIn search: posts mentioning "Cursor bill" / "Copilot ROI" / "AI tooling spend" in last 60 days
- GitHub: orgs with active `.cursor/`, `.claude/`, `.continue/`, `.windsurf/` configs in repos (signals adoption)
- HN/Twitter/X: comments on "Cursor pricing" / "AI dev tools cost" / "Copilot Enterprise" threads
- AI tooling vendor blog posts featuring customers (Cursor case studies, Anthropic customer stories)
- YC W25/S25/W26 batches — high adoption of AI dev tools

## Definition of Done

- [ ] 50 contacts in `people/` (one file each per [[MEMORY|memory routing]])
- [ ] Each with: name, role, company size, **`current_ai_tooling`**, **`est_monthly_ai_spend_usd`**, **`ai_tooling_owner_role`** (if different from contact), `trigger_event`, `trigger_evidence_url`, `confluence_yes_no`, `github_org`, `repo_count_estimate`
- [ ] Tagged source: who/where surfaced them (referral, LinkedIn search, community, AI vendor case study)
- [ ] At least 5 are warm intros, not cold
- [ ] CSV exported to `backlog/icp-list-50-v2.csv` for outbound tooling consumption

## Notes

- Don't dilute the list with non-ICP — better 25 strong than 50 mixed. Original "30 strong" rule still applies; 50 is the upper bound not the target floor.
- Old ICP candidates (VP Eng at Backstage-installed orgs) may still match IF they also surface AI tooling spend signal. Re-screen prior prospects against new criteria before discarding.
- Capture rationale in each `people/` file — future-you needs to know why this person matters AND why this is an AI-tooling-budget conversation, not a docs conversation.

## Linked

- [[discovery-sequence]] — Apollo sequence (email×3 + LinkedIn×2) + copy + weekly research/add operating plan (built 2026-06-24)
- [[ATL-073-story-wedge-reframing-ai-bill]] — sibling work; same wedge powers both copy and ICP
- [[ATL-074-story-doc-schema-authority]] — schema authority makes the MCP value defensible per-customer
- [[ref_sales_partner_kit]] — to be updated §9 same Pre-flight window (sales partner kit lead with AI-cost economics)
- [[project_roadmap_v2_websummit_sf_2026_06]] — Phase 1 First Contact mix (200 messages over 15 working days)
- [[first-contact-2026-06-22_2026-07-12]] — sprint plan consuming this list
