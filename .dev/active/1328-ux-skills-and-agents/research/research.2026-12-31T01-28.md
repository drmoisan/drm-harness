# Research: ux-skills-and-agents (Issue #1328)

- Epic: ux-gated-workflow (#1325), wave-2 child
- Mode: preparation research feeding `spec.md`, `user-story.md`, and the atomic plan
- Environment facts (tool routes, batch budget, hook context, CI shape, contract tests) are in the `execution-environment` skill and are cited, not restated.
- Timestamp note: the file-name stamp was not read from a clock (the researcher has no shell). It was chosen after the clock-read stamp `2026-12-31T01-20` of `evidence/baseline/test-cadence-tier.2026-12-31T01-20.md`. Orchestrator to confirm or rename.

## Scope Recap (from D1, D9, D11, D15 and the epic manifest)

- Four skills: `ux-orchestrate`, `ux-brief`, `ux-design`, `ux-review`. Three agents: `ux-brief-facilitator`, `ux-designer`, `ux-reviewer`.
- Produced through harness sources and `scripts/harness-generation/Invoke-HarnessGeneration.ps1` for Claude, Codex, and Copilot, with `config/harness-parity-matrix.json` entries (D1, D3).
- `ux-orchestrate` runs in the main session as `orchestrate` does (D9). An approval is recorded only by the coordinator after it consumes a matching, unexpired receipt (D11, epic `## Shared Design`). `ux-reviewer` is read-only except for writing findings and can never record an approval (D9).
- Owned scenarios: UX-01 (primary), skill side of UX-03, UX-04, UX-10, UX-15 (epic `## Acceptance Scenario Ownership`).
- Out of scope: `ux-implementation-handoff`, pack-manifest and distribution completeness, Codex-only install test (wave 3); state schema, receipt capture, write-boundary hook, evidence capture, Penpot adapter (waves 0 and 1).

## 1. Current State: Harness Generation

### Skill surface (`HarnessSkillMirror.psm1`)

- Selection: `Get-HarnessSkillMirrorSelection` selects matrix entries with `kind` `skill`, `ecosystem` `claude`, `disposition` `generated`, `owner_child` 3, whose `generated_from` lies under `.agents/skills/<name>/`.
- Rendering: `Get-HarnessSkillMirrorFileMap` copies every file of `.agents/skills/<name>/` except `agents/openai.yaml` and `references/standard.md` (`Get-HarnessSkillMirrorExcludedFile`) to `.claude/skills/<name>/` and to its bundle copy `extensions/drm-harness/resources/claude-customizations/.claude/skills/<name>/` (`Get-HarnessBundlePath` in `HarnessGeneration.psm1`).
- Claude-only differences are ordered exact-once substitutions in `scripts/harness-generation/sources/skills/<name>.substitutions.json` (`Read-HarnessSkillSubstitution`, `Invoke-HarnessSkillSubstitution`; schema `config/harness-generation/skill-substitutions.schema.json`). The file is optional: an absent file yields an empty list. Precedents: `pr-author.substitutions.json` inserts `allowed-tools`; `epic-plan.substitutions.json` inserts `argument-hint`, `context: fork`, `agent: epic-planner`, and the `$ARGUMENTS` block.
- The `.agents/skills/<name>/` source itself is not generated, and neither is its Codex bundle copy under `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/<name>/`. `test_bundled_codex_and_agents_payload_contains_all_repo_runtime_contracts` in `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py` requires every `.agents` and `.codex` file to exist in that bundle with equal text, so the plan writes the Codex bundle copy itself.

### Agent surface (`HarnessAgentGeneration.psm1`)

- Source pair: `scripts/harness-generation/sources/agents/<name>.json` (schema `config/harness-generation/agent-source.schema.json`) and `<name>.md`, whose body is split by `<!-- harness-section: <key> -->` markers (`Get-HarnessAgentSection`; text before the first marker throws).
- JSON targets: `claude { path, frontmatter: [{key, value}], sections, substitutions? }` and `codex { path, keys: [{key, value}], delimiter, sections, substitutions?, separator?, trailer? }`. Frontmatter values are raw text including the leading space or newline (see `task-researcher.json`, `feature-review.json`, `pr-author.json`).
- `Get-HarnessAgentFileMap` renders `.claude/agents/<name>.md` and `.codex/agents/<name>.toml` plus both bundle copies (claude-customizations and codex-and-agents-customizations). Both paths must be `target_paths` of selected matrix entries (`kind` `agent`, `disposition` `generated`, `owner_child` 3), or the source throws.
- For a name in `codex_model_policy.generated_agent_families` (read by `Get-HarnessAgentAliasPolicy`), the codex keys must not declare `model` or `model_reasoning_effort`; the module inserts the C3 pair after `description` (`ConvertTo-HarnessCodexAgentText`).

### Codex variants (`scripts/dev_tools/generate_codex_agent_variants.py`)

- For each family in `GENERATED_AGENT_FAMILIES` (imported from `scripts/dev_tools/resolve_codex_deployment.py`), `_synchronize` checks or writes the C3 base alias and five profile variants (`PROFILES`: `c1`, `c2`, `c3`, `c3-elevated`, `c4`) in the repository and in the codex-and-agents bundle, and rewrites the Codex pack manifests listed in `PACK_FAMILIES` (`render_manifest` appends the base and variant paths). `CORE_FAMILIES` decides which families are added to `core.json`.
- `--check` is the module-form gate named in the execution-environment brief (`## Contract Tests That Pin Mirrored Files`).

### Copilot surface

- No `.github/skills/` tree exists. Copilot reaches skills through the matrix `consumers` of the Claude and Codex skill entries (`copilot-vscode`, `copilot-cli` on `claude:skill:pr-author` and `codex:skill:pr-author`).
- `.github/agents/*.agent.md` is `native` and has no generator target (`copilot:agent:task-researcher` `reason`: "no .github/agents generator target exists"). The generated agent precedent `epic-planner` has no `.github/agents` file; Copilot VS Code reaches it through the `copilot-vscode` consumer of `claude:agent:epic-planner`.
- Recommendation: no `.github/agents` or `.github/prompts` file in this child (D1 and D3 require generation through the generator, which cannot produce them). Disclose that Copilot CLI and Copilot cloud do not see the three agents; wave 3 decides whether a native Copilot entry point is added.

### Parity matrix (`config/harness-parity-matrix.json`)

Rules come from `Get-HarnessParityMatrixRuleSet` and `Get-HarnessParityMatrixViolation` in `scripts/harness/HarnessParityMatrix.psm1`, checked by `tests/scripts/harness/HarnessParityMatrix.RepoGate.Tests.ps1`:

- Entry properties are closed; required: `id`, `ecosystem`, `kind`, `name`, `source_path`, `disposition`, `parity_group`, `consumers`, `owner_child`, `decision_status`.
- `shared` and `generated` require `target_paths`; `generated` requires `generated_from`; `provisional` requires `decision_ref` matching `^#\d+:[^\s]+$`; `owner_child` is null or 3 to 7.
- `features` must be sorted ordinally by `id`, ids unique, and every inventoried feature (`Get-HarnessInventory` in `scripts/harness/HarnessInventory.psm1`) needs an entry; an entry that is not inventoried must be `dropped`.
- Every codex skill entry with `disposition` `shared` requires `.agents/skills/<name>/references/standard.md` conforming to `Get-HarnessSkillContractViolation` in `scripts/harness/HarnessSkillContract.psm1`: first line `# Gold Standard: <name>`, H2 sections exactly `Objective`, `Observable Behaviors`, `Acceptance Checks`, items `- **OB-<n>** ` and `- **AC-<n>** (OB-<n>[, OB-<n>]) `, sequential numbering, every OB cited, no checkbox, no H3, no `TaskMaster` or `No-COM`.
- `parity_group` follows `Get-HarnessParityGroup`: `skill:<name>`, `agent:<name>` with the `-c1|-c2|-c3|-c4|-c3-elevated` suffix removed, `hook:<script stem>`.

Entry shapes to copy:

- Claude skill: `claude:skill:pr-author` (`disposition` `generated`, `target_paths` `[".claude/skills/pr-author/SKILL.md"]`, `generated_from` `.agents/skills/pr-author/SKILL.md`, `generator` `harness-generation/skills`, `parity_group` `skill:pr-author`, `consumers` `claude-code`, `copilot-vscode`, `copilot-cli`, `owner_child` 3).
- Codex skill: `codex:skill:pr-author` (`source_path` `.agents/skills/pr-author/SKILL.md`, `disposition` `shared`, `target_paths` `[".claude/skills/pr-author/SKILL.md"]`, `consumers` `codex`, `copilot-vscode`, `copilot-cli`, `owner_child` 3).
- Claude agent: `claude:agent:task-researcher` (`generated`, `generated_from` the JSON source, `generator` `harness-generation/agents`, `consumers` `claude-code`, `copilot-vscode`, `owner_child` 3).
- Codex base agent: `codex:agent:task-researcher` (`generated`, same source and generator, `consumers` `codex`, `owner_child` 3).
- Codex variant: `codex:agent:task-researcher-c1` (`generated`, `generated_from` `.codex/agents/task-researcher.toml`, no `generator`, `owner_child` null, `decision_status` `approved`).
- Hook registration from a registry: `claude:hook-registration:PreToolUse/Write%7CEdit%7CMultiEdit%7CNotebookEdit%7CBash/enforce-docs-role-write-scope`.

Frontmatter-field entries already exist for every key the recommended design uses: `claude:skill-frontmatter-field:` `agent`, `allowed-tools`, `argument-hint`, `context`, `description`, `name`; `codex:skill-frontmatter-field:` `description`, `name` only; `claude:subagent-frontmatter-field:` `description`, `hooks`, `memory`, `model`, `name`, `skills`, `tools`; `codex:subagent-frontmatter-field:` `default_permissions`, `description`, `developer_instructions`, `model`, `model_reasoning_effort`, `name`. Consequence: `.agents/skills/<name>/SKILL.md` frontmatter stays `name` and `description` only; every Claude-only key enters through the substitution file. A new key (for example `disallowedTools`) would need its own matrix entry.

`-Check`: `Invoke-HarnessGenerationEntry -Check` writes nothing and prints one line per drifted, missing, or extra file; exit 1 on a finding or malformed source. `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` runs `Get-HarnessRepositoryDrift` (no drift) and requires a `generator` on every selected entry whose source exists.

### Files per new skill (x4)

| Surface | File | Origin |
|---|---|---|
| Codex source | `.agents/skills/<n>/SKILL.md` | authored |
| Codex contract | `.agents/skills/<n>/references/standard.md` | authored (required by the shared disposition) |
| Claude substitutions | `scripts/harness-generation/sources/skills/<n>.substitutions.json` | authored (needed for `ux-orchestrate`; optional for the phase skills) |
| Claude | `.claude/skills/<n>/SKILL.md` | generated |
| Claude bundle | `extensions/drm-harness/resources/claude-customizations/.claude/skills/<n>/SKILL.md` | generated |
| Codex bundle | `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/<n>/SKILL.md` and `references/standard.md` | copied (byte-equal) |
| Matrix | `claude:skill:<n>`, `codex:skill:<n>` | authored |
| Manifests | claude `core.json`: `.claude/skills/<n>/SKILL.md`; codex `shared.json`: `.agents/skills/<n>/SKILL.md` and `references/standard.md` | see `## Pack-Manifest Conflict` |
| Copilot | none (consumers on the two matrix entries) | |

### Files per new agent (x3)

| Surface | File | Origin |
|---|---|---|
| Source | `scripts/harness-generation/sources/agents/<n>.json` and `<n>.md` | authored |
| Claude | `.claude/agents/<n>.md` + claude bundle copy | generated |
| Codex base | `.codex/agents/<n>.toml` + codex bundle copy | generated (C3 alias keys inserted when a generated family) |
| Codex variants | `.codex/agents/<n>-{c1,c2,c3,c3-elevated,c4}.toml` + bundle copies | generated by `generate_codex_agent_variants.py` |
| Matrix | `claude:agent:<n>`, `codex:agent:<n>`, `codex:agent:<n>-c1`, `-c2`, `-c3`, `-c3-elevated`, `-c4` | authored |
| Manifests | claude `core.json`: `.claude/agents/<n>.md`; codex `core.json`: base and variants (written by the variant generator when the family is in `CORE_FAMILIES`) | see `## Pack-Manifest Conflict` |

## 2. Agent Model Routing

### Claude runtime

- `model_policy` in `config/orchestration-routing.json` has no per-agent list except `preferred_overlay.agents` (`atomic-planner`, `prd-feature`, `feature-review`, `task-researcher`). `resolve_delegation_model` in `scripts/dev_tools/resolve_delegation_model.py` and `Resolve-DelegationModel` in `.claude/lib/model-routing/ModelRouting.psm1` accept any agent name; the name only affects overlay eligibility.
- Therefore the three Claude agents are model-routed with no config change: the coordinator applies `## Model Selection` of the `orchestrate` skill (assess band, resolve model, record a receipt, pass `model` on the `Agent` call).
- Do not add the agents to `preferred_overlay` (a contract change across the config, the Python constant `PREFERRED_OVERLAY_AGENTS`, and the PowerShell list in `ModelRouting.psm1`, with no stated need).
- Do not add them to `Get-ModelRoutingGatedAgent` in `.claude/hooks/enforce-model-routing-receipt.ps1`. That gate reads `model_routing_receipts[]` of an `orchestrator-state` checkpoint; a UX run in a consuming application keeps its state in `artifacts/orchestration/ux-state.json` (D13), so gating would deny every UX delegation.
- Receipt storage: the coordinator records `complexity_assessments[]` and `model_routing_receipts[]` in the run state. Whether the wave-0 `ux-state` schema tolerates those keys is unknown in this worktree; the plan's Phase 0 reconciliation task confirms the key names against the integration branch (see section 4).

### Codex runtime

`resolve_codex_deployment` raises `Unsupported Codex logical agent` for a family outside `GENERATED_AGENT_FAMILIES`, so Codex model routing requires adding `ux-brief-facilitator`, `ux-designer`, and `ux-reviewer` to every authority of the family list:

| Authority | File | Symbol | Parity test |
|---|---|---|---|
| Central config | `config/orchestration-routing.json` and its bundle copies `extensions/drm-harness/resources/config/orchestration-routing.json` and `extensions/drm-harness/resources/claude-customizations/config/orchestration-routing.json` | `codex_model_policy.generated_agent_families` | `test_agent_families_and_contexts_match_routing_config` in `tests/scripts/dev_tools/test_codex_model_policy_config_parity.py`; `test_routing_config_remains_a_shared_resource_outside_codex_bundle` |
| Python authority | `scripts/dev_tools/resolve_codex_deployment.py` | `GENERATED_AGENT_FAMILIES` | `CodexDeployment.GeneratedFamilies.Parity.Tests.ps1` |
| PowerShell port | `.claude/lib/codex-routing/CodexDeployment.psm1` and bundle copies `extensions/drm-harness/resources/lib/codex-routing/CodexDeployment.psm1`, `extensions/drm-harness/resources/claude-customizations/.claude/lib/codex-routing/CodexDeployment.psm1` | `$script:GENERATED_AGENT_FAMILIES` | `tests/scripts/claude-lib/codex-routing/CodexDeployment.GeneratedFamilies.Parity.Tests.ps1` |
| TypeScript port | `extensions/drm-harness/src/lib/validate/orchestrator-state-codex-model-routing.ts` | `GENERATED_AGENT_FAMILIES` | no parity test found; kept aligned for consistency |
| Variant generator | `scripts/dev_tools/generate_codex_agent_variants.py` | `CORE_FAMILIES` (manifest placement) | `tests/scripts/dev_tools/test_generate_codex_agent_variants.py` |

Generated variants needed per agent: the base alias plus `-c1`, `-c2`, `-c3`, `-c3-elevated`, `-c4` (see `## Numeric Derivation Evidence`). No `logical_agent_aliases` entry is needed (names are used as-is). Fixture corpus `tests/fixtures/codex_routing/deployment.json` need not change; `test_codex_routing_cli_corpus.py` pins record counts, so adding records there changes asserted counts.

Rejected alternative: a static Codex model (forced-persona style, `codex_model_policy.forced_personas`). It removes band selection, contradicting "model-routed like existing workers" (D9).

## 3. Agent Frontmatter Conventions and Reviewer Restriction

### Conventions (generated sources)

- Keys in use: `name`, `description`, `model` (`sonnet` for `task-researcher` and `pr-author`, `opus` for `feature-review`), `tools` (YAML list), `skills` (preloads), `memory: project`, `hooks` (agent-scoped `SubagentStop`, and `PreToolUse` for `pr-author`).
- Read-only reviewers: `feature-review` (`Read`, `Grep`, `Glob`, `Bash(git diff *)`, `Bash(git log *)`, `Write(/docs/features/active/**)`, `Write(/.dev/active/**)`, one MCP tool), `staged-review` (`Write(/artifacts/**)`), `epic-review` (`Write(/docs/features/**)`, `Write(/.dev/**)`).
- Path patterns are not a verified write restriction: the execution-environment brief (`## Tool Routes by Agent`) states that a `(pattern)` suffix on a `tools:` entry admits the bare tool. A `Write(<path>)` entry therefore grants `Write` and is documentation, not a mechanical boundary.
- Mechanical precedent: `.claude/hooks/enforce-docs-role-write-scope.ps1`, registered in `.claude/hooks/pretooluse-dispatch.json` on `Write|Edit|MultiEdit|NotebookEdit|Bash`, acts only when the payload `agent_type` names a documentation role and denies Bash and out-of-scope writes with `DOCS_ROLE_WRITE_SCOPE_BLOCKED:`. It has no Codex twin.

### Recommended design for the three agents

| Agent | `tools` | `skills` preload | `model` default | Notes |
|---|---|---|---|---|
| `ux-brief-facilitator` | `Read`, `Grep`, `Glob`, `Write`, `Edit` | `ux-brief` | `sonnet` | Writes brief drafts under the durable record layout; no Bash. |
| `ux-designer` | `Read`, `Grep`, `Glob`, `Write`, `Edit`, Bash entry for the wave-1 capture command | `ux-design` | `opus` | Bash form fixed in Phase 0 from the evidence-capture contract. |
| `ux-reviewer` | `Read`, `Grep`, `Glob`, `Write(/.dev/ux/**/review/**)` | `ux-review` | `opus` | No Bash, no Edit, no MCP. |

All three: `memory: project`; no `SubagentStop` hook in this child (each would add a hook script and a hook-registration matrix entry). The coordinator always passes `model`, so the frontmatter default applies only to an unrouted call.

Reviewer approval prohibition, in layers:

1. No Bash: the reviewer cannot run the receipt lookup or any approval-recording command (wave-1 lookup function, wave-0 `UxWorkflow.psm1`).
2. New Claude PreToolUse hook `enforce-ux-agent-write-scope.ps1`, modeled on `enforce-docs-role-write-scope.ps1` and registered in `.claude/hooks/pretooluse-dispatch.json` (never beside the dispatcher, per the brief `## Hook Execution Context`): for `agent_type` `ux-reviewer` it denies Bash, Edit, and any Write outside `.dev/ux/<slug>/review/`; for all three UX agents it denies writes to the approval-record path, `artifacts/orchestration/ux-state.json`, and the receipt store. The approval-record subpath is not yet defined in this worktree; the allowlist for the reviewer works without it, and the denylist path constant is fixed by the Phase 0 reconciliation task.
3. Procedure: only `ux-orchestrate` records approvals, after consuming a matching unexpired receipt; the `ux-review` skill states that the reviewer never approves (handoff section 7: "should not approve its own design work on behalf of the user").

Codex: no Codex PreToolUse hook reads an agent identity (the docs-role hook has no Codex twin), and no `.codex/agents` file declares a sandbox key. `default_permissions` exists (`orchestrator-workspace`, defined under `[permissions.orchestrator-workspace]` in `.codex/config.toml` with per-path `read` entries). A read-only profile for `ux-reviewer` is a candidate, but whether a Codex permissions profile can admit writes to a variable subpath such as `.dev/ux/<slug>/review/` is not verified. Recommendation: Codex reviewer restriction is policy-level in this child, disclosed in the skill, with the receipt requirement (D11) as the backstop.

Rejected alternative: reviewer with no `Write` at all, findings returned in the final message and persisted by the coordinator. It is mechanically stronger but conflicts with D9 ("read-only except for writing its findings") and lets the coordinator transcribe independent findings.

## 4. Upstream Contracts (state in this worktree)

| Contract | Planned name (epic `## Planned Contract Names`) | Present in this worktree |
|---|---|---|
| Run-state artifact | `artifact_type: "ux-state"`, `artifacts/orchestration/ux-state.json`, `scripts/dev_tools/validate_ux_state.py`, TS port, MCP type `ux-state` | No |
| Shared library | `.claude/lib/ux-workflow/UxWorkflow.psm1` (manifest build and recompute, staleness, invalidation, gate-state query, profile read) | No |
| Application profiles | `electron-react-sidecar`, `web-react` with `production_paths`, `preview_paths` | No |
| Durable layout | `.dev/ux/<workflow-slug>/` (brief, alternatives, evidence, approval records, handoff) | No |
| Approval record | gate, scope, option, `manifest_sha256`, receipt reference (`receipt_sha256`, session, time), accepted uncertainties, next permitted scope, `depends_on` | No |
| Receipt capture and lookup | `/ux-approve <gate> <option>`, Claude UserPromptSubmit hook, Codex extension of `authorize-root-epic-invocation.ps1`, lookup function | No (`.codex/hooks/authorize-root-epic-invocation.ps1` exists as the pattern, registered under `[[hooks.UserPromptSubmit]]` in `.codex/config.toml`) |
| Write-boundary hook | one PreToolUse hook for Claude and Codex | No |
| Evidence capture | headless Chrome PNG capture producing manifest entries | No |
| Penpot adapter, preview templates | fixture-tested adapter, runbook; Storybook, MSW, IPC templates | No |

Negative-evidence record:

- SearchScope: the worktree root (all paths except `.dev/epics/**` for the content search), `.dev/active/`, `.dev/epics/ux-gated-workflow/`.
- SearchPatterns: file glob `**/*ux*`; content `ux-state|UxWorkflow|ux-approve|ux_state`; heading `^## Contract Changes` under `.dev/`; glob `.dev/active/13*/**`.
- SearchResult: content hits only in `.dev/potential/promoted/2026-12-31-ux-gated-workflow-epic.md`; no `## Contract Changes` section anywhere under `.dev/`; no sibling child folder (`ux-run-state-and-approval-manifest`, `ux-approval-capture-and-write-boundaries`, `ux-visual-evidence-and-design-tools`) under `.dev/active/`. The sibling preparations run in other worktrees; their specs exist only on their branches (orchestrator to confirm through `git show` on `epic/ux-gated-workflow-integration` after fan-in).

Fallback: the skills cite the planned names. The plan's Phase 0 task reads each upstream `spec.md` `## Contract Changes` on the integration branch and reconciles the cited names (function names, approval-record subpath, receipt store root, capture command, `ux-state` keys for model-routing receipts) before any skill text is written.

Open upstream risk (wave 1, not this child): `/ux-approve` is a slash form that no skill defines. Whether the Claude Code runtime delivers an undefined slash command to a UserPromptSubmit hook before rejecting it is not verified here. `ux-orchestrate` only instructs the owner to type the form; it does not define it.

## 5. Coordinator Skill Precedents

- Claude `orchestrate` (`.claude/skills/orchestrate/SKILL.md`, matrix `claude:skill:orchestrate` `native`): frontmatter `argument-hint: "[objective]"`, body `## Invocation Argument` with `$ARGUMENTS`, no `context: fork`, so it runs in the main session; it reads the checkpoint first (`## Checkpoint Handling`) and resumes from `next_step`.
- Claude `epic-plan` (generated from `.agents/skills/epic-plan/SKILL.md`): `context: fork` and `agent: epic-planner` inserted by substitution, so it runs in a forked agent. This is the wrong model for `ux-orchestrate`, which must stay in the main session (D9) and must talk to the owner at each gate.
- Codex `.agents/skills/orchestrate/SKILL.md` and `.agents/skills/epic-plan/SKILL.md`: "root session" wording, the objective "supplied in the invoking user request" (no `$ARGUMENTS`), frontmatter `name` and `description` only.
- Recommended `ux-orchestrate` shape: one `.agents/skills/ux-orchestrate/SKILL.md` source with root-session wording; a substitution file adding `argument-hint: "[start|resume|status|revise|select|approve|handoff] [workflow-slug] [args]"` and an `## Invocation Argument` block with `$ARGUMENTS` for Claude. Operations: start, resume, status, revise, select, approve (consume receipt, then record), handoff request (delegates to the wave-3 skill name; until it exists the operation reports it unavailable). Each gate presentation lists the review material with hashes, recommendation, tradeoffs, uncertainties, and next permitted scope (handoff section 4).
- Phase skills: preloaded into their agents through `skills:` and read by the Codex agents from `.agents/skills/<n>/SKILL.md`; no `context: fork`. Reason: a forked subagent cannot hold a multi-turn owner interview; the coordinator relays interview batches between owner and `ux-brief-facilitator` (handoff section 3, `### Interview behavior`).
- Recommended over the native split used by `orchestrate` (separate hand-maintained Claude and Codex texts) because D3 resolves generated-file conflicts by regeneration, and one source keeps the three surfaces in parity.

## 6. Test Patterns and Affected Tests

### Behavior and integration contract tests (recommended, no exact-prose assertions)

- Frontmatter structure (parse YAML/TOML): `ux-orchestrate` Claude copy has `argument-hint` and no `context`/`agent`; each agent preloads its phase skill; `ux-reviewer` `tools` contains no `Bash`, `Edit`, or MCP entry and exactly one `Write(...)` under `.dev/ux/`.
- Cross-reference resolution: every skill, agent, and repository path cited by the new skills resolves to an existing file or to a name listed in the epic Planned Contract Names table (data-driven list in the test).
- Section presence by heading only, for the operations of UX-01 and the gate fields (material, recommendation, tradeoffs, uncertainties, next permitted scope).
- Routing: `Resolve-CodexDeployment` and `resolve_codex_deployment` return `<agent>-c<n>` for each new family; `resolve_delegation_model` returns the base table model for each new agent under each `fable_policy`.
- Hook behavior (Pester, synthetic in-memory payloads, no files): reviewer Write inside and outside the findings path, reviewer Bash, approval-record and `ux-state.json` writes by each UX agent, non-UX agent and main-thread passthrough.
- Approval semantics in skill tests use synthetic receipts labeled as fixtures; no real receipt store.

### Existing tests that change outcome when files are added

| Test | Effect | Plan handling |
|---|---|---|
| `tests/scripts/harness/HarnessParityMatrix.RepoGate.Tests.ps1` | missing-entry for every new skill, agent, variant, and hook registration; ordering; skill contract | add sorted entries and four `references/standard.md` |
| `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` | drift unless the generator is run | run generator, then `-Check` |
| `test_push_down_codex_and_agents_resource_contracts.py` | `.agents` and `.codex` files must have equal bundle copies | copy `.agents/skills/ux-*` to the bundle; variants come from the generator |
| `test_push_down_claude_resource_contracts.py` | `.claude` files must have equal bundle copies | generated |
| `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_codex_and_agents_pack_manifest_completeness.py`, `extensions/drm-harness/test/lib/push-down/push-down-bundle-manifest-completeness.test.ts`, `claude-pack-manifest-completeness.test.ts` | every bundled agent, hook, and skill must be in a manifest; exception sets are empty and may not mask new files | see `## Pack-Manifest Conflict` |
| `test_push_down_pack_manifest_dependency_closure.py` | hook scripts named by manifested agent frontmatter must be in core plus pack | no frontmatter hooks in the recommendation; the registry hook is listed in claude `core.json` |
| `generate_codex_agent_variants.py --check`, `test_generate_codex_agent_variants.py` | stale variants or manifests | run the generator in write mode |
| `CodexDeployment.GeneratedFamilies.Parity.Tests.ps1`, `test_codex_model_policy_config_parity.py` | family sets must be equal across config, Python, PowerShell | edit all together |
| `CodexDeployment.Parity.Tests.ps1` (`accepts every generated agent family`) | still passes (explicit subset); extend for the new families | add rows |
| `test_claude_rules_frontmatter.py` (`test_every_agent_preloaded_skill_resolves_to_an_existing_skill_file`, `test_no_unqualified_spec_section_citation_under_claude`) | preloads must resolve; no bare `spec.md` section citation in `.claude` Markdown | author accordingly |
| `test_scratch_location_contracts.py` (`NORMATIVE_SURFACE_GLOBS` include `.claude/agents/*.md`, `.claude/skills/**/SKILL.md`, `.agents/skills/**/SKILL.md`, `.codex/agents/*.toml`) | no bare `SCRATCH` definition or scratchpad-root path | avoid scratch wording or use the issue-scoped form |
| `test_push_down_issue_824_follow_ups.py` | pushed skills name no consuming product | use only the synthetic profile names |
| `tests/scripts/claude-hooks/mcp-tool-name-matchers.Tests.ps1` | reads both dispatch registries | re-run after the registry edit |

### Pack-Manifest Conflict

Every bundled file this child creates (generated Claude skill and agent copies, Codex base agents and variants, the `.agents` skill copies, the hook copy) fails the completeness tests above unless it is listed in a manifest, and the variant generator itself rewrites the Codex `core.json` for families in `CORE_FAMILIES`. Fast mode merges the child on local final QC (`child_ci: integration_only`), so these tests must pass in this child. Recommendation: this child registers its own files in the existing manifests (claude `core.json`; codex `core.json` through the generator; codex `shared.json` for the shared skills), and records this in `spec.md` as a scope note for the wave-3 child, which keeps distribution completeness, any separate UX pack, `ux-implementation-handoff`, and the Codex-only install test. Orchestrator to record the scope clarification (not an approval; no owner directive is implied).

## 7. File-Size and Batch-Budget Implications

- Markdown (skills, agent bodies, contracts) is exempt from the size tiers (`general-code-change` rule). Keep each skill readable; no hard limit applies.
- JSON sources and configuration are not in the covered code population (`tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1`); none of the touched code files is listed in `config/file-size-baseline.json`.
- PowerShell production files: `.claude/hooks/enforce-ux-agent-write-scope.ps1` and its claude bundle copy (2), `.claude/lib/codex-routing/CodexDeployment.psm1` and its two bundle copies (3): five distinct files, above the direct-mode cap of three, so the work needs the large, preparation, or epic route checkpoint exemption described in the brief `## Batch Budget`. Bundle copies count.
- Python production files: `scripts/dev_tools/resolve_codex_deployment.py`, `scripts/dev_tools/generate_codex_agent_variants.py` (2, within the cap).
- TypeScript: `extensions/drm-harness/src/lib/validate/orchestrator-state-codex-model-routing.ts` (existing file with an existing coverage entry). This brings the `jest-extension` suite into scope; `evidence/baseline/test-cadence-tier.2026-12-31T01-20.md` resolved only `pester` and `pytest`, so the orchestrator re-runs the cadence resolution with `jest-extension` before planning.
- Generator writes are not seen by the batch-budget hooks (brief `## Batch Budget`).

## 8. Requirements Mapping

| Criterion | Design element | Verification |
|---|---|---|
| UX-01 coordinator operations | `ux-orchestrate` operations and gate presentation sections; resume reads run state and verifies artifacts and hashes through the wave-0 functions | heading and cross-reference contract test; end-to-end in wave 3 |
| Receipt-gated approval | approve operation consumes a matching unexpired receipt via the wave-1 lookup before recording; recommendation, directive, validator success, or hash never counts | contract test on the procedure section; wave-0/1 tests own validation |
| UX-03 skill side | `ux-design`: two or three structurally different alternatives with equivalent tasks and content; visual alternatives on the selected structure; rendered evidence only, never prose (D5) | heading test |
| UX-04 skill side | revised or combined candidate is rendered and presented before approval; no approval transfer | heading test |
| UX-10 skill side | gate does not claim readiness with missing material or an unresolved blocking finding; next required action stated | heading test |
| UX-15 skill side | explicit reuse of an approved shared visual foundation with its dependencies; new decisions reviewed | heading test |
| Agents on all surfaces, model-routed | three generated agents, Codex families and variants | parity matrix gate, generator checks, routing tests |
| Reviewer cannot record an approval | tool list plus write-scope hook | Pester hook tests, frontmatter test |
| Generated files match sources | generator write then `-Check` | RepoGate suites |

## Numeric Derivation Evidence

### Claim N1: each new Codex family needs five generated variants plus the base alias

- Complete Family: the Codex deployment profiles generated per family.
- Exhaustive Search Scope: `config/orchestration-routing.json` `codex_model_policy`; `scripts/dev_tools/generate_codex_agent_variants.py` `PROFILES`.
- Inclusion Rules: every profile suffix for which a `.codex/agents/<family>-<suffix>.toml` file is generated.
- Exclusion Rules: `forced_personas` (no suffix, not per family).
- Primary Search Strategy or Query Expression: read `codex_model_policy.profile_order`.
- Primary Member Set: `c1`, `c2`, `c3`, `c3-elevated`, `c4`.
- Primary Count: 5.
- Cross-check Search Strategy or Query Expression: read the `PROFILES` tuple construction in `generate_codex_agent_variants.py` (`BASE_PROFILES` C1, C2, C3, `C3_ELEVATED_PROFILE`, `BASE_PROFILES` C4) and the existing matrix entries `codex:agent:task-researcher-*`.
- Cross-check Member Set: `c1`, `c2`, `c3`, `c3-elevated`, `c4` (matrix: `task-researcher-c1`, `-c2`, `-c3`, `-c3-elevated`, `-c4`).
- Cross-check Count: 5.
- Member-set Comparison: identical sets; the claim may be asserted.

### Claim N2: four skills and three agents in this child

- Complete Family: skills and agents assigned to `ux-skills-and-agents`.
- Exhaustive Search Scope: `.dev/epics/ux-gated-workflow/epic.md`, `.dev/epics/ux-gated-workflow/intake/aligned-design-decisions.md` (D9), `.dev/active/1328-ux-skills-and-agents/issue.md`.
- Inclusion Rules: a skill or agent named for wave 2 or for this child.
- Exclusion Rules: `ux-implementation-handoff` (wave 3).
- Primary Search Strategy or Query Expression: the `Skills and agents` row of `## Planned Contract Names` in `epic.md`.
- Primary Member Set: skills `ux-orchestrate`, `ux-brief`, `ux-design`, `ux-review`; agents `ux-brief-facilitator`, `ux-designer`, `ux-reviewer`.
- Primary Count: 4 skills, 3 agents.
- Cross-check Search Strategy or Query Expression: the `## Proposed Behavior` list of `issue.md`, minus the wave-3 skill named in D9.
- Cross-check Member Set: identical names.
- Cross-check Count: 4 skills, 3 agents.
- Member-set Comparison: identical sets.

Matrix entry totals and manifest line counts are not proposed as acceptance criteria; they follow from the tables in section 1 and are checked by the repository gates.

## Testing Implications

- Test cadence per the `atomic-plan-contract` skill; suites in scope: `pester`, `pytest`, `jest-extension` (pending cadence resolution).
- New Pester suites: hook behavior (`tests/scripts/claude-hooks/enforce-ux-agent-write-scope.Tests.ps1`), skill and agent contract (`tests/scripts/claude-runtime/ux-skills-and-agents-contract.Tests.ps1`), with in-memory payloads and repository reads only.
- Extend routing tests in Python, PowerShell, and Jest for the new families.
- PowerShell line coverage of the new hook at least 85%; TypeScript and Python edits are list additions covered by existing tests.
- Gates run through the test-execution launcher (brief `## Test Execution Policy`).

## Pre-Mortem

- Review checklists: a reviewer may flag `Write(<path>)` as a claimed restriction or the absence of a Codex reviewer hook; mitigation: the skill and agent text state that the path pattern is not mechanical, name the Claude hook as the control, and disclose the Codex gap as policy-level.
- Coverage: the new hook could fall below 85% line coverage if its seams are not injectable; mitigation: model it on `enforce-docs-role-write-scope.ps1` seams and cover each deny rule and each passthrough with synthetic payloads.
- Mirror parity: generated targets, `.agents` bundle copies, three routing-config copies, three `CodexDeployment.psm1` copies, and four family-list authorities can drift; mitigation: a plan task runs `Invoke-HarnessGeneration.ps1`, then `-Check`, then `generate_codex_agent_variants.py` write and `--check`, and edits all family authorities in one task; the execution-environment brief is unchanged because no CI job, required context, tool route, or batch-budget rule changes.
- File size: Markdown is exempt; the hook stays under 500 lines by keeping one function per rule; no listed baseline file grows.
- Test isolation: hook tests must not write files or leak environment or global state; mitigation: in-memory payloads, injected seams, and a clean `Invoke-PoshQCLeakScan` result.
- CI-only behavior: Linux hook-suite job runs `tests/scripts/claude-hooks` on a case-sensitive file system; mitigation: forward-slash relative paths, exact case, no drive letters in fixtures; fast mode defers CI-dependent criteria to integration CI.
- Evidence: Phase 0 must reconcile upstream contract names against the integration branch before skill text is written, and the pack-manifest scope note must be recorded; mitigation: a Phase 0 evidence file under `evidence/other/` lists each planned name with its resolved name and source spec.

## Automation Feasibility

- Every step of this child is automatable: authoring sources, running the generators, editing configuration, and running the Pester, pytest, and Jest gates.
- No step needs a human. Approvals in tests are synthetic receipts labeled as fixtures; no real `/ux-approve` input, receipt store, or Penpot session is used.
- The live Penpot check (D6, UX-12) is out of this child's scope.
- Facts that need `git show` or `gh` (upstream `## Contract Changes` on `epic/ux-gated-workflow-integration`, and the research file-name stamp) are marked for the orchestrator to confirm.

## Recommendation Summary

1. Author each skill once in `.agents/skills/<n>/` (frontmatter `name` and `description` only) with a conforming `references/standard.md`; add a Claude substitution file where Claude-only frontmatter or `$ARGUMENTS` is needed; register `claude:skill:<n>` (generated, owner_child 3) and `codex:skill:<n>` (shared).
2. Author each agent as a JSON plus sectioned Markdown source; register Claude, Codex base, and five Codex variant entries; add the three names to the Codex family list in all four authorities and to `CORE_FAMILIES`.
3. Keep `ux-orchestrate` in the main session (no `context: fork`); phase skills are agent preloads.
4. Enforce the reviewer restriction with tool lists plus a Claude PreToolUse write-scope hook keyed on `agent_type`; disclose the Codex gap.
5. Register this child's bundled files in the existing pack manifests so the completeness tests pass under fast mode, and record the scope note for wave 3.
6. Reconcile all upstream contract names in Phase 0 against the integration branch.

Rejected alternatives: native split Claude and Codex skill texts (drift, contrary to D3); `context: fork` phase skills (cannot hold an owner interview); static Codex models (not model-routed); reviewer without `Write` (contrary to D9 wording); adding the agents to the model-routing receipt gate (denies UX delegations that have no `orchestrator-state` checkpoint).
