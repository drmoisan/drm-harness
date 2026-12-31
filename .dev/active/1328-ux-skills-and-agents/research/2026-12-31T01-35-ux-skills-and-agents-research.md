# Research Addendum: ux-skills-and-agents Numeric Derivation (Issue #1328)

- Supplements: `.dev/active/1328-ux-skills-and-agents/research/research.2026-12-31T01-28.md`
- Purpose: re-derive the numeric claims used in `spec.md` and `user-story.md` over an exhaustive repository search scope.
- Timestamp note: the file-name stamp was not read from a clock (the prd-feature agent has no shell). It was chosen after the stamp `2026-12-31T01-28` of the primary research record. Orchestrator to confirm or rename.

## Numeric Derivation Evidence

### Claim N1: Codex profile variants generated per agent family

- Complete Family: `config/orchestration-routing.json`, `scripts/dev_tools/generate_codex_agent_variants.py`, `scripts/dev_tools/resolve_codex_deployment.py`, `.claude/lib/codex-routing/CodexDeployment.psm1`, `extensions/drm-harness/src/lib/validate/orchestrator-state-codex-model-routing.ts`, `.codex/agents/`
- Exhaustive Search Scope: the entire repository at the worktree root `/home/danmoisan/src/drm-harness/.claude/worktrees/agent-a038836c9cef5db2e`, covering every authority that defines the Codex profile-suffix set (configuration, Python generator and resolver, PowerShell port, TypeScript port) and every generated variant file under `.codex/agents/`; byte-equal bundle mirrors under `extensions/drm-harness/resources/` and the records under `.dev/` and `docs/` are mirrors or records, not authorities.
- Inclusion Rules: a suffix for which a per-family `.codex/agents/<family>-<suffix>.toml` variant is generated, as defined by `codex_model_policy.profile_order`, `BASE_PROFILES`, `C3_ELEVATED_PROFILE`, or `PROFILES`, or as materialized by an existing generated variant file.
- Exclusion Rules: `codex_model_policy.forced_personas` (empty suffix, not per family); the base alias `.codex/agents/<family>.toml` (not a variant).
- Primary Search Strategy or Query Expression: repository-wide regex content search `profile_order|^PROFILES|BASE_PROFILES|C3_ELEVATED_PROFILE`, then reading each matched definition block: `config/orchestration-routing.json` lines 331-337, `scripts/dev_tools/generate_codex_agent_variants.py` lines 63-89, `scripts/dev_tools/resolve_codex_deployment.py` from line 77, `.claude/lib/codex-routing/CodexDeployment.psm1` lines 87-95, `extensions/drm-harness/src/lib/validate/orchestrator-state-codex-model-routing.ts` lines 61-86; the variant generator writes its output to `.codex/agents/`.
- Primary Member Set: c1, c2, c3, c3-elevated, c4
- Primary Count: 5
- Cross-check Search Strategy or Query Expression: file-system enumeration of the directory `.codex/agents/` with the glob `.codex/agents/task-researcher*.toml` over the generated files of an existing generated family, dropping the base alias and taking the suffix after the family name; then confirming that each enumerated suffix is accepted by `config/orchestration-routing.json`, `scripts/dev_tools/generate_codex_agent_variants.py`, `scripts/dev_tools/resolve_codex_deployment.py`, `.claude/lib/codex-routing/CodexDeployment.psm1`, and `extensions/drm-harness/src/lib/validate/orchestrator-state-codex-model-routing.ts`.
- Cross-check Member Set: c1, c2, c3, c3-elevated, c4
- Cross-check Count: 5
- Member-set Comparison: the primary set from the definitions and the cross-check set from the generated files are identical, member by member: c1 equals c1, c2 equals c2, c3 equals c3, c3-elevated equals c3-elevated, c4 equals c4; no member appears in only one set.

### Claim N2a: skills delivered by this child

- Complete Family: `.dev/epics/ux-gated-workflow/epic.md`, `.dev/epics/ux-gated-workflow/intake/aligned-design-decisions.md`, `.dev/active/1328-ux-skills-and-agents/issue.md`, `.agents/skills/`, `.claude/skills/`
- Exhaustive Search Scope: the entire repository at the worktree root `/home/danmoisan/src/drm-harness/.claude/worktrees/agent-a038836c9cef5db2e`, all files with no path exclusion, covering the planning records that assign skills and the skill trees where a skill would exist.
- Inclusion Rules: a UX skill name assigned to wave 2 or to `ux-skills-and-agents`.
- Exclusion Rules: `ux-implementation-handoff` (assigned to wave 3 by `epic.md` and D9).
- Primary Search Strategy or Query Expression: repository-wide regex content search `ux-(orchestrate|brief|design|review|implementation-handoff|brief-facilitator|designer|reviewer)\b` with no path filter (138 occurrences in 9 files, all under `.dev/`; no hit under `.agents/skills/` or `.claude/skills/`), then reading the `Skills and agents` row of `## Planned Contract Names` in `.dev/epics/ux-gated-workflow/epic.md`, checked against D9 in `.dev/epics/ux-gated-workflow/intake/aligned-design-decisions.md` and the scope of `.dev/active/1328-ux-skills-and-agents/issue.md`.
- Primary Member Set: ux-orchestrate, ux-brief, ux-design, ux-review
- Primary Count: 4
- Cross-check Search Strategy or Query Expression: repository-wide file-name glob `**/*ux-*` (no UX file under `.agents/skills/` or `.claude/skills/`), then reading the D9 skill list in `.dev/epics/ux-gated-workflow/intake/aligned-design-decisions.md` and the `## Proposed Behavior` list of `.dev/active/1328-ux-skills-and-agents/issue.md`, checked against the wave table of `.dev/epics/ux-gated-workflow/epic.md`.
- Cross-check Member Set: ux-orchestrate, ux-brief, ux-design, ux-review
- Cross-check Count: 4
- Member-set Comparison: the primary and cross-check sets are identical name by name; the excluded `ux-implementation-handoff` is absent from both.

### Claim N2b: agents delivered by this child

- Complete Family: `.dev/epics/ux-gated-workflow/epic.md`, `.dev/epics/ux-gated-workflow/intake/aligned-design-decisions.md`, `.dev/active/1328-ux-skills-and-agents/issue.md`, `.claude/agents/`, `.codex/agents/`
- Exhaustive Search Scope: the entire repository at the worktree root `/home/danmoisan/src/drm-harness/.claude/worktrees/agent-a038836c9cef5db2e`, all files with no path exclusion, covering the planning records that assign agents and the agent trees where an agent would exist.
- Inclusion Rules: a UX agent name assigned to wave 2 or to `ux-skills-and-agents`.
- Exclusion Rules: none applicable; no UX agent is assigned to another wave.
- Primary Search Strategy or Query Expression: repository-wide regex content search `ux-(orchestrate|brief|design|review|implementation-handoff|brief-facilitator|designer|reviewer)\b` with no path filter (no hit under `.claude/agents/` or `.codex/agents/`), then reading the `Skills and agents` row of `## Planned Contract Names` in `.dev/epics/ux-gated-workflow/epic.md`, checked against D9 in `.dev/epics/ux-gated-workflow/intake/aligned-design-decisions.md` and `.dev/active/1328-ux-skills-and-agents/issue.md`.
- Primary Member Set: ux-brief-facilitator, ux-designer, ux-reviewer
- Primary Count: 3
- Cross-check Search Strategy or Query Expression: repository-wide file-name glob `**/*ux-*` (no UX file under `.claude/agents/` or `.codex/agents/`), then reading the D9 agent list in `.dev/epics/ux-gated-workflow/intake/aligned-design-decisions.md` and the agents bullet of `.dev/active/1328-ux-skills-and-agents/issue.md`, checked against the `## Goal` paragraph of `.dev/epics/ux-gated-workflow/epic.md`.
- Cross-check Member Set: ux-brief-facilitator, ux-designer, ux-reviewer
- Cross-check Count: 3
- Member-set Comparison: the primary and cross-check sets are identical name by name.

## Scope Statement

Matrix entry totals, manifest line counts, and test counts are not asserted as acceptance criteria; they follow from the inventories in `spec.md` `## Files` and are checked by the repository gates.
