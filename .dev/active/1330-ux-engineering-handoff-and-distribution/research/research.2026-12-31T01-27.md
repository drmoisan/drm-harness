# Research: ux-engineering-handoff-and-distribution (Issue #1330)

- Timestamp: 2026-12-31T01-27 (UTC, read from an external time service because the task-researcher has no shell; the orchestrator may confirm)
- Epic: #1325 `ux-gated-workflow`, wave 3 (final child)
- Mode: preparation, research only
- Owner decisions D1 to D16 in `.dev/epics/ux-gated-workflow/intake/aligned-design-decisions.md` take precedence over the intake proposal.
- Upstream children (`ux-run-state-and-approval-manifest`, `ux-approval-capture-and-write-boundaries`, `ux-visual-evidence-and-design-tools`, `ux-skills-and-agents`) are not on the integration branch. Their names below come from `## Planned Contract Names` of `.dev/epics/ux-gated-workflow/epic.md`. Every upstream dependency is listed under `## Phase 0 Verification Items`.

## Summary of Recommendations

1. Author `ux-implementation-handoff` as a shared Codex skill under `.agents/skills/ux-implementation-handoff/` (`SKILL.md` plus `references/standard.md`), rendered to `.claude/skills/ux-implementation-handoff/` by `scripts/harness-generation/Invoke-HarnessGeneration.ps1`, with three parity-matrix entries modeled on `pr-context-artifacts`.
2. Implement the writer in PowerShell as `.claude/lib/ux-workflow/UxImplementationHandoff.psm1` (pure render and refusal logic) plus `.claude/lib/ux-workflow/Invoke-UxImplementationHandoff.ps1` (thin CLI with default seams), modeled on `.claude/lib/child-recovery/ChildWorktreeRecovery.psm1` and `Invoke-ChildWorktreeRecovery.ps1`. Hash recomputation reuses the upstream `UxWorkflow.psm1` function and follows the check order of `Test-PrAuthorReceiptVerification`.
3. The written entry keeps the five `##` headings of `.dev/potential/template.md` exactly and carries the D16 elements as `###` subsections inside them, so `potential_to_issue` copies every element into the GitHub issue body without code change.
4. List every new UX file in the `core` pack of each surface (hooks registered in settings must be in `core` for the dependency-closure test), list shared skills also in Codex `shared.json`, and publish the UX library to Codex through a new `VIRTUAL_RESOURCE_DIRECTORIES` pair `.codex/lib/ux-workflow` <- `resources/lib/ux-workflow` (Python and TypeScript publishers), unless wave 0 already chose a different Codex route.
5. Add the Codex-only install test as a Jest unit-lane test that drives `pushDownHarness` with only the `codex` ecosystem over the real bundle through `ReadThroughPushDownFileSystem` with `dryRun`, and asserts presence, closure, and the absence of `.claude/` paths.
6. Run the end-to-end acceptance suite in Pester under `tests/scripts/ux-workflow/acceptance/`, over a text-only synthetic fixture application under `tests/fixtures/ux_electron_react_sidecar/`, with a pytest consumability test for UX-14 and a JSON traceability data file checked by Pester.
7. Write user documentation as `docs/ux-gated-workflow.md` (enforced versus policy, uncovered write paths, traceability table), and reference it from the handoff skill.

## 1. Current State Analysis

### A. Harness generation

- Entry point: `scripts/harness-generation/Invoke-HarnessGeneration.ps1` (`-Surface skills|rules|mcp|agents|instructions|all`, `-Check`, `-Root`). It calls `Invoke-HarnessGeneration` from `scripts/harness-generation/HarnessGeneration.psm1`. Surface order (`Get-HarnessSurfaceOrder`): instructions, mcp, skills, rules, agents. Exit codes: 0 clean, 1 finding or malformed source, 2 rejected arguments. `instructions` is check-only.
- Skills (`HarnessSkillMirror.psm1`, `Get-HarnessSkillMirrorFileMap`): the source is the whole folder `.agents/skills/<name>/`. Every file except `agents/openai.yaml` and `references/standard.md` (`Get-HarnessSkillMirrorExcludedFile`) is rendered to `.claude/skills/<name>/` and to its bundle copy `extensions/drm-harness/resources/claude-customizations/.claude/skills/<name>/` (`Get-HarnessBundlePath`). Optional per-skill exact-text substitutions come from `scripts/harness-generation/sources/skills/<name>.substitutions.json` (schema `config/harness-generation/skill-substitutions.schema.json`); each `find` must occur exactly once. Selection (`Get-HarnessSkillMirrorSelection`) takes only matrix entries with `kind` `skill`, `ecosystem` `claude`, `disposition` `generated`, `owner_child` 3, and a `generated_from` under `.agents/skills/`. An entry without `owner_child` 3 is silently not generated.
- The generator does not write the Codex bundle copy `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/<name>/`. That copy is hand-copied and pinned by `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py` (scoped roots `.codex`, `.agents`, equal text).
- Copilot has no generated skill copy. `.github/skills/` no longer exists; Copilot reads `.agents/skills/` natively (matrix entries `copilot:skill:<name>` are `dropped` with reason "Superseded by the shared .agents/skills/<name>, which Copilot reads natively"). Copilot receives `.agents/skills/` through the shared push-down layer (`extensions/drm-harness/src/lib/push-down/push-down-shared-layer.ts`, `shared.json`).
- Agents (`HarnessAgentGeneration.psm1`): source pair `scripts/harness-generation/sources/agents/<name>.json` and `<name>.md` (sections marked `<!-- harness-section: <key> -->`), rendering `.claude/agents/<name>.md` and `.codex/agents/<name>.toml`. Agents belong to `ux-skills-and-agents`; this child only verifies them.
- Parity matrix `config/harness-parity-matrix.json` (schema `config/harness-parity-matrix.schema.json`): entries sorted by `id` (ordinal; rule `ordering`), `id` pattern `<ecosystem>:<kind>:<name>`, `owner_child` null or 3 to 7, `decision_ref` pattern `#<issue>:<path>`. A shared skill has three entries; model `pr-context-artifacts`:
  - `claude:skill:<name>`: `disposition` `generated`, `source_path` and `target_paths` `.claude/skills/<name>/SKILL.md`, `generated_from` `.agents/skills/<name>/SKILL.md`, `generator` `harness-generation/skills`, `parity_group` `skill:<name>`, `consumers` claude-code, copilot-vscode, copilot-cli, `owner_child` 3.
  - `codex:skill:<name>`: `disposition` `shared`, `source_path` `.agents/skills/<name>/SKILL.md`, `target_paths` `.claude/skills/<name>/SKILL.md`, consumers codex, copilot-vscode, copilot-cli, `owner_child` 3.
  - A `copilot:skill:<name>` entry is required only if a `.github/skills/<name>/` file is inventoried; for a new skill none exists, so none is needed (rule `orphan` rejects a non-dropped entry that is not inventoried). Verify with the RepoGate rather than by assumption.
- Checks:
  - `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`: (1) `Get-HarnessRepositoryDrift` reports no drifted, missing, or extra generated file; (2) every selected generated entry whose source exists has a `generator` and no `pending-source:` value; (3) a negative control on `.mcp.json`.
  - `tests/scripts/harness/HarnessParityMatrix.RepoGate.Tests.ps1`: schema and module rule agreement, no violation against the live inventory (`Get-HarnessInventory` in `scripts/harness/HarnessInventory.psm1`: skills, skill frontmatter fields, `agents/openai.yaml`, rules, agents, subagent frontmatter fields, handoffs, prompts, hook registrations from `.claude/settings.json`, both `pretooluse-dispatch.json` registries, `.codex/config.toml`, Copilot hook JSON, permissions, settings, MCP servers), every shared Codex skill has a conforming `references/standard.md` (`scripts/harness/HarnessSkillContract.psm1`: first line `# Gold Standard: <name>`, exactly the H2 headings `Objective`, `Observable Behaviors`, `Acceptance Checks`, no H3), and UTF-8/LF/two-space formatting of the matrix.
  - Libraries, templates, and profiles are not inventoried, so they need no matrix entry.
- Structural model: `.agents/skills/pr-context-artifacts/` (SKILL.md frontmatter `name`, `description`; gold standard `references/standard.md`; three matrix entries; no substitutions). For a skill that names per-runtime script paths, `scripts/harness-generation/sources/skills/feature-promotion-lifecycle.substitutions.json` shows the substitution mechanism, and `.claude/skills/child-worktree-recovery/SKILL.md` shows an `allowed-tools` entry of the form `Bash(pwsh -NoProfile -File .claude/lib/<lib>/Invoke-<X>.ps1 *)`.

### B. Pack manifests and bundle copies

| Surface | Bundle root | Manifests | Notes |
| --- | --- | --- | --- |
| Claude | `extensions/drm-harness/resources/claude-customizations/` | `pack-manifests/core.json`, `python.json`, `powershell.json`, `typescript.json`, `csharp-modern.json`, `csharp-legacy.json` | Shape `{ "name", "label", "paths": [...] }`. Lists agents, hooks, skills (all files incl. `scripts/`, `templates/`), and `.claude/lib/...` files (for example `.claude/lib/child-recovery/ChildWorktreeRecovery.psm1`). |
| Codex and AGENTS | `extensions/drm-harness/resources/codex-and-agents-customizations/` | `core.json`, language packs, and `shared.json` | A shared skill is listed in `core.json` (`SKILL.md`) and in `shared.json` (`SKILL.md` and `references/standard.md`). Codex `core.json` is partly rewritten by `scripts/dev_tools/generate_codex_agent_variants.py` (`render_manifest`, `json.dumps(indent=2)`), so hand edits must keep that format. |
| Copilot | `extensions/drm-harness/resources/customizations/` | `core.json` and language packs | Roots `.github/agents`, `.github/hooks`, `.github/instructions`, `.github/prompts` (`COPILOT_ROOT_FOLDERS`). |
| Shared resources | `extensions/drm-harness/resources/lib/<name>/` | none (virtual) | Published to `.codex/lib/<name>/` by `VIRTUAL_RESOURCE_DIRECTORIES` in `scripts/dev_tools/push_down_codex_and_agents_customizations.py` and `extensions/drm-harness/src/lib/push-down/codex-agents-customizations.ts` (today: discovery-validation, epic-wave, development-docs). |

Tests:

- `test_push_down_claude_pack_manifest_completeness.py` and `test_push_down_codex_and_agents_pack_manifest_completeness.py`: every bundled agent, hook, and `skills/<name>/SKILL.md` is in some manifest; exception sets must stay empty.
- `extensions/drm-harness/test/lib/push-down/push-down-bundle-manifest-completeness.test.ts`: stronger; every file under every bundle root (including libraries, templates, profiles, and Codex virtual paths) is listed, and `shared.json` lists only the shared set derived from the matrix (`codex`/`skill`/`shared` entries).
- `test_push_down_pack_manifest_dependency_closure.py`: every `$PSScriptRoot` dependency of a manifested `.ps1`/`.psm1` is in `core` plus the owning pack; every hook named by `.claude/settings.json`, `.claude/hooks/pretooluse-dispatch.json`, manifested agent frontmatter, `.codex/config.toml`, and `.codex/hooks/pretooluse-dispatch.json` is in the effective set; `find_unrecognized_psscriptroot` fails any `$PSScriptRoot` form it does not recognize.
- `test_push_down_claude_resource_contracts.py` / `test_push_down_codex_and_agents_resource_contracts.py`: every distributable `.claude`, `.agents`, `.codex` file exists in the bundle with equal text.
- `tests/scripts/dev_tools/test_skill_bundle_contract_repo.py` (`scripts/dev_tools/skill_bundle_contract.py`): every script a `.claude/skills/<name>/SKILL.md` invokes (`pwsh ... -File <path>`, `Import-Module`, dot-source) is published in the skill's pack.
- Byte parity of `.claude/lib/<x>` with `resources/lib/<x>` is pinned per library (for example `tests/scripts/claude-lib/discovery-validation/DiscoveryValidation.Manifest.Tests.ps1`).

Bundle production: generated skills and agents are written with their bundle copies by the generator; `.agents/...` bundle copies, `.claude/lib`, hooks, `resources/lib` copies, and manifests are hand-maintained (no sync script exists; `skill_bundle_contract.py` only checks).

Epic file kinds and their manifests (pack `core` throughout, because hooks registered in settings must be in `E(core)` and the UX capability is language-neutral; a new pack name would need publisher and UI changes):

| Kind (owner) | Repository path (planned or proposed) | Claude `core.json` | Codex `core.json` | Codex `shared.json` | Copilot `core.json` | Other |
| --- | --- | --- | --- | --- | --- | --- |
| 5 skills (wave 2 and this child) | `.agents/skills/<ux-skill>/SKILL.md`, `references/standard.md`; generated `.claude/skills/<ux-skill>/SKILL.md` | `.claude/skills/<ux-skill>/SKILL.md` (and any other mirrored file) | `.agents/skills/<ux-skill>/SKILL.md` | `SKILL.md`, `references/standard.md` | none (shared layer) | 3 matrix entries per skill |
| 3 agents (wave 2) | `.claude/agents/<ux-agent>.md`, `.codex/agents/<ux-agent>.toml` (+ variants if added to `codex_model_policy.generated_agent_families`) | agent file | toml and variants | none | `.github/agents/<ux-agent>.agent.md` only if wave 2 creates one | matrix agent and frontmatter-field entries |
| Claude UserPromptSubmit approval hook (wave 1) | `.claude/hooks/<approval-hook>.ps1` + `.claude/settings.json` registration | hook file and helpers | none | none | none | hook-registration matrix entry |
| Codex approval capture (wave 1) | extension of `.codex/hooks/authorize-root-epic-invocation.ps1` or a sibling + `.codex/config.toml` | none | hook file | none | none | hook-registration entry |
| Write-boundary hook (wave 1) | `.claude/hooks/<boundary>.ps1`, `.codex/hooks/<boundary>.ps1`, both `pretooluse-dispatch.json` | Claude file | Codex file | none | none | registry entries |
| Shared library (wave 0) + handoff writer (this child) | `.claude/lib/ux-workflow/*.psm1`, `Invoke-*.ps1` | each file | via `resources/lib/ux-workflow/` virtual directory (no manifest entry; listed by virtual-path rule) | none | none | Phase 0 item V-4 |
| Profiles (wave 0) | location not yet fixed (for example under `.claude/lib/ux-workflow/profiles/` or `config/`) | listed if under `.claude/` or `config/` (`PUBLISHED_ROOT_FOLDERS` of `skill_bundle_contract.py` is `.claude`, `config`) | via the same virtual directory or a `VIRTUAL_RESOURCE_PAIRS` pair | none | none | Phase 0 item V-5 |
| Evidence capture and Penpot adapter (wave 1) | expected under `.claude/lib/ux-workflow/` or a sibling folder | each file | virtual directory | none | none | V-5 |
| Preview templates (wave 1) | expected in a skill folder `templates/` (precedent `.claude/skills/docs-author-page/templates/`) | each template | if in `.agents/skills/<skill>/templates/`, in `core.json` and `shared.json` | yes if shared | none | V-5 |
| Python validator `scripts/dev_tools/validate_ux_state.py`, TypeScript port, MCP valid type (wave 0) | not pushed down; ships in the extension and MCP package | none | none | none | none | — |
| User documentation (this child) | `docs/ux-gated-workflow.md` | none | none | none | none | not distributed |

### C. Codex-only install path

- Python publisher: `scripts/dev_tools/push_down_codex_and_agents_customizations.py` (`push_down_customizations`; roots `.codex`, `.agents`, plus virtual roots). Extension: `pushDownHarness` in `extensions/drm-harness/src/lib/push-down/push-down-harness.ts` with `ecosystems: { codex: {...} }` builds the shared layer (`.agents`, `config`, `AGENTS.md`) and the Codex layer (`buildCodexLayer`), and supports `dryRun`.
- No existing test exercises a Codex-only install as a scenario (search for `codex-only` and `Codex-only` under `tests/` and `extensions/drm-harness/test/` found no install test). Closest precedents: `extensions/drm-harness/test/lib/push-down/codex-bundle-publish.integration.test.ts` (real bundle, in-memory destination via `ReadThroughPushDownFileSystem` and `collectRegisteredHookClosure` from `real-bundle-filesystem.test-helpers.ts`; integration lane, so excluded locally by `config/test-execution-policy.json`) and `codex-agents-epic-wave-directory.test.ts` (unit lane, virtual directory publish).
- Codex-only constraint: a Codex-only destination receives no `.claude/` tree. Any Codex hook or `.agents` skill text that names `.claude/lib/ux-workflow/...` fails there. The library must reach `.codex/lib/ux-workflow/` (virtual directory) and the shared skill text must name runtime-neutral or Codex paths, with Claude paths supplied by substitutions.

Recommended test: `extensions/drm-harness/test/lib/push-down/codex-only-ux-install.test.ts` (unit lane; not `.integration.test.ts`). Arrange a `ReadThroughPushDownFileSystem` over the real extension root with an in-memory `/dest`; act with `pushDownHarness({ ecosystems: { codex: { packs: ['core'] } }, dryRun: true, ... })` (or non-dry run into the in-memory destination). Assert: (1) every UX path from a fixed expected list (the five `.agents/skills/<ux-skill>/SKILL.md`, the three `.codex/agents/<ux-agent>.toml`, the Codex hooks, every `.codex/lib/ux-workflow/*` file, profiles, templates) is published; (2) no published path starts with `.claude/`; (3) every `.codex/...` and `.agents/...` path named in a published UX skill or hook text resolves to a published path; (4) the Codex hook closure from `collectRegisteredHookClosure` is contained in the published set; (5) a non-UX control: named pre-existing core paths (for example `.agents/skills/orchestrate/SKILL.md`, `.codex/hooks/validate-bash.ps1`) are still published. A comparison with the pre-UX published set would need git history, which the test does not read. No network, no temp files. A Python twin is optional; `test_push_down_codex_and_agents_virtual_paths.py` already models in-memory publisher tests with `RecordingFileSystem` if a Python assertion is wanted.

### D. Potential-entry format and consumability

- `mcp__drm-harness__new_potential_entry` runs `extensions/drm-harness/resources/templates/new-potential-entry.ps1` (`newPotentialEntry` in `extensions/drm-harness/src/repo-automation-service.ts`): copies `<root>/potential/template.md` to `<root>/potential/<yyyy-MM-dd>-<short-name>.md`, replacing `<feature-name>`, `- Author: name`, `- Date captured: YYYY-MM-DD`. `<root>` is `.dev` or `docs/features` (`-DevelopmentDocsRoot`). Short name must match `^[a-z0-9]+(-[a-z0-9]+)*$`.
- Template `.dev/potential/template.md`: H1 `# <feature-name> (Potential)`, metadata lines, then `## Problem / Why`, `## Proposed Behavior`, `## Acceptance Criteria (early draft)`, `## Constraints & Risks`, `## Test Conditions to Consider`, `## Next Step`.
- `promote_potential` in `scripts/dev_tools/potential_to_issue.py`: title from the first `# ` heading with `(Potential...)` stripped (`get_feature_name`, `strip_potential_marker`); full-feature body from exactly five sections read by `get_section` (regex `^##\s+<heading>\s*\r?\n(.*?)(?=^##\s+|\Z)`, multiline): `Problem / Why`, `Proposed Behavior`, `Acceptance Criteria (early draft)`, `Constraints & Risks`, `Test Conditions to Consider`; missing sections become `(not provided in potential file)`. Other `##` sections are not copied into the issue body. `###` headings do not end a section (the regex needs whitespace after `##`). Smart punctuation is normalized. Folder token: `format_feature_folder_name(issue, strip_date_first_prefix(stem))` in `scripts/dev_tools/json_config.py` (stem after the date must match `^[a-z0-9]+(?:[-_][a-z0-9]+)*$` and must not begin `dd-dd-`).
- `new_active_feature_folder` copies a promoted source into the active folder as `issue.md` (verified by `.dev/active/1330-ux-engineering-handoff-and-distribution/issue.md`, which keeps every section), so `prd-feature` (`.claude/agents/prd-feature.md`) reads the full entry including any extra sections.
- `.claude/hooks/enforce-promotion-mcp-only.ps1` denies Bash command text containing `new-potential-entry.ps1`, `new_potential_bug_entry`, `potential_to_issue`, or `new_active_feature_folder`. The writer's file and parameter names must avoid these tokens; promotion stays on the MCP path.

Required entry shape (consumable unchanged):

```text
# ux-<workflow-slug>-slice-<n> (Potential)

- Date captured: <yyyy-MM-dd from the injected clock>
- Author: ux-implementation-handoff (generated)
- Status: Draft
- UX Workflow: <workflow-slug>
- UX Handoff Manifest SHA-256: <hash of the canonical citation list>

## Problem / Why
<approved brief problem statement, cited>

## Proposed Behavior
### Approved Scope and Revisions
### Approved Artifacts (SHA-256)        (one row per manifest entry: gate, path or Penpot target, sha256)
### Screen, State, and Transition Mapping
### Components, Styles, Tokens, and Assets
### Platform Boundaries to Preserve     (Electron main/preload/renderer, React, sidecar HTTP and IPC)
### First Bounded Slice
### Exclusions

## Acceptance Criteria (early draft)
- [ ] UX-AC-<n> ... (Evidence: ...)

## Constraints & Risks
### Return-to-Design Conditions        (derived from the D15 dependency tags)
### Accepted Uncertainties
### Enforcement Limits                 (uncovered write paths; preview evidence is not native Electron validation)

## Test Conditions to Consider
- [ ] <required evidence per criterion>

## Next Step
- [ ] Promote with mcp__drm-harness__potential_to_issue (work_mode full-feature)
- [ ] Create the active folder with mcp__drm-harness__new_active_feature_folder, then /orchestrate (or /epic-plan when the slice exceeds one feature)
```

Rules: ASCII only; no line inside a section begins with `## ` (code fences included); stem `ux-<slug>-slice-<n>` satisfies both name patterns; the potential root comes from `Resolve-DevelopmentDocsRoot` (`.claude/lib/development-docs/DevelopmentDocsRoot.psm1`, seams `ReadText`, `TestDirectory`), default `.dev`. A durable copy of the citation list is written under `.dev/ux/<workflow-slug>/handoff/` (D13).

### E. Writer language, location, seams

- Language: PowerShell 7, matching the upstream library `.claude/lib/ux-workflow/UxWorkflow.psm1` and the hooks; enforcement hooks must not invoke Python (`tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`), and the coordinator calls it from a skill with `pwsh -NoProfile -File`.
- Location: `.claude/lib/ux-workflow/UxImplementationHandoff.psm1` (pure functions: input validation, refusal decision, citation list, Markdown render) and `.claude/lib/ux-workflow/Invoke-UxImplementationHandoff.ps1` (argument parsing, default seams, exit codes). Both have byte-identical copies in `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/` and `extensions/drm-harness/resources/lib/ux-workflow/` (Codex route, V-4). `.claude/lib` is a coverage root in `config/poshqc-coverage.json`; `.agents/skills` is not, so the writer must not live only in a skill folder.
- Tests: `tests/scripts/claude-lib/ux-workflow/UxImplementationHandoff.Tests.ps1` and `tests/scripts/claude-lib/ux-workflow/Invoke-UxImplementationHandoff.Tests.ps1` (layout of `tests/scripts/claude-lib/child-recovery/`).
- Model writer: `Invoke-ChildRecoveryPlan` in `.claude/lib/child-recovery/ChildWorktreeRecovery.psm1` takes mandatory `GitInvoker`, `ReadText`, `WriteText`, `Clock` script blocks; `New-ChildRecoveryReceipt` is a pure JSON factory; `Get-ChildRecoveryPathHash` uses `[System.Security.Cryptography.SHA256]::HashData` with lowercase hex.
- Hash recomputation (D12): follow `Test-PrAuthorReceiptVerification` in `.claude/hooks/enforce-pr-author-skill-helpers.ps1`: ordered, short-circuiting checks, each with its own reason code; bytes read through an injected seam; SHA-256 computed inline as lowercase hex; documented as a policy-level integrity check, not a cryptographic control. The writer should call the upstream recompute function rather than duplicate it (V-2).
- Proposed seams: `ReadBytes` (path -> byte[] or null), `ReadText`, `WriteText`, `TestPath`, `Clock`, and `Resolve-DevelopmentDocsRoot` seams. Ordered refusal codes (prefix `UX_HANDOFF_REFUSED:`): `STATE_MISSING`, `G4_NOT_APPROVED`, `APPROVAL_RECORD_INVALID`, `UPSTREAM_GATE_NOT_CURRENT` (any G1 to G3 approval stale or reopened), `MANIFEST_HASH_MISMATCH` (names the first differing path), `BLOCKING_FINDING_OPEN` (UX-10), `HANDOFF_INPUT_INCOMPLETE` (names the missing D16 element), `TARGET_EXISTS_DIFFERENT` (same inputs rewrite byte-identical output; different content at the target is refused). Exit codes: 0 written or unchanged, 1 refused, 2 invalid arguments.
- Handoff input: the D16 content not already in approval records (mapping, components and tokens, boundaries, acceptance criteria and evidence, first slice, exclusions) is read from a coordinator-authored record `.dev/ux/<workflow-slug>/handoff/handoff-input.json`; this child defines its schema. Receipt expiry is not re-checked at handoff: receipts are consumed when the approval is recorded (D11); the writer re-validates the approval record and recomputes the manifest (V-3).

### F. End-to-end suite

- Framework: Pester 6 for the scenario suite (library, hooks, and writer are PowerShell). Scan folders are `scripts`, `tests/powershell`, `tests/scripts` (`config/poshqc-scan.json`), so the suite lives under `tests/scripts/ux-workflow/acceptance/` and is sharded automatically. One pytest module covers UX-14 consumability; the Codex-only test is Jest.
- Fixture application: `tests/fixtures/ux_electron_react_sidecar/`. Store source-like files with a `.txt` suffix (precedent `tests/fixtures/discovery_dotnet_vsto/*.cs.txt`) so Pyright, Ruff, ESLint, tsc, and Jest do not pick them up: for example `app/package.json.txt`, `app/src/main/main.ts.txt`, `app/src/preload/preload.ts.txt`, `app/src/renderer/App.tsx.txt`, `sidecar/server.py.txt`, plus `fixture-manifest.json` mapping each fixture file to its virtual repository path and labeling every simulated approval and Penpot response `"fixture": true`. Do not commit a real `.dev/` or `artifacts/` directory inside the fixture; the loader maps fixture content to virtual paths in memory. Evidence bytes (PNG) are generated in memory or kept as small committed binaries; committed expected hashes are computed over LF text (`.gitattributes` `* text=auto eol=lf`).
- Hooks in-process: dot-source the hook and call its entry function with a payload string, as `tests/scripts/codex-hooks/authorize-root-epic-invocation.Tests.ps1` does (`ConvertFrom-RootEpicHookPayload`, `-EnsureDirectory` and `-OpenFile` seams with `MemoryStream`). For the dispatcher path, `Invoke-HookDispatchRunner` in `.claude/lib/hook-dispatch/HookDispatchRunner.psm1` accepts `InvokeScript` and `ReplayInput` seams (stdin replayed from a `StringReader`). No process, no temp file.
- UX-14 consumability: Pester asserts the writer output for the fixture equals a committed golden entry `tests/fixtures/ux_electron_react_sidecar/expected/ux-sample-slice-1.md`; pytest `tests/scripts/dev_tools/test_ux_handoff_potential_consumability.py` runs `promote_potential` on that golden text with `FakeFileSystem` and `FakeGhClient` from `tests/scripts/dev_tools/potential_to_issue_test_support.py` and asserts the issue title, all five sections, every SHA-256 citation in the body, and the folder token. This links writer and consumer without a temp file.
- File-size tiers: one test file per scenario group, each kept under 500 lines: `UxAcceptance.DiscoveryToHandoff.Tests.ps1` (UX-01, UX-02, UX-03, UX-15), `UxAcceptance.Candidates.Tests.ps1` (UX-04), `UxAcceptance.WriteBoundaries.Tests.ps1` (UX-05, UX-06), `UxAcceptance.ApprovalValidity.Tests.ps1` (UX-07), `UxAcceptance.InvalidationResume.Tests.ps1` (UX-08, UX-09, UX-10), `UxAcceptance.DesignTools.Tests.ps1` (UX-11, UX-12 fixture portion, UX-13), `UxAcceptance.Handoff.Tests.ps1` (UX-14, UX-05 handoff side), `UxAcceptance.Distribution.Tests.ps1` (UX-16 inertness: non-UX prompt and non-UX write emit no decision), shared loader `UxAcceptanceFixture.ps1` (dot-sourced; leak scan applies), and `UxAcceptance.Traceability.Tests.ps1`.
- Traceability: source of truth `tests/scripts/ux-workflow/acceptance/data/ux-acceptance-traceability.json` (one object per scenario: `id`, `primary_owner`, `tests[]` of `{ path, name }`, `status` `verified` or `unverified-live`, `note`). `UxAcceptance.Traceability.Tests.ps1` asserts every scenario of the family has at least one entry, every `path` exists, every `name` text occurs in that file, and only UX-12 may carry `unverified-live`. The rendered table goes in `docs/ux-gated-workflow.md` with columns Scenario, Owner child, Tests (path :: name), Status. Pattern precedent: `tests/scripts/claude-runtime/data/runtime-tier-wording.json`.

### G. Documentation

- `docs/README.md` states `docs/` holds production documentation only; development records live under `.dev/`. For this repository the harness is the product, so `docs/ux-gated-workflow.md` qualifies. No docs estate exists (`docs/documentation-estate/docs-profile.json` is absent), so the docs-complete gate and docs-estate legs do not apply. CI (`.github/workflows/_docs-validation.yml`) checks only `README.md` and `LICENSE`; there is no Markdown lint or link check. Markdown is exempt from file-size tiers.
- `docs/` is not pushed down. D14 requires uncovered paths "documented in the skill", so the handoff `SKILL.md` carries a short `## Enforcement Boundary` section, and the uncovered-path list in `ux-orchestrate` is a Phase 0 check (V-7). The root `README.md` `### Other ecosystem surfaces` or a new short subsection under `## Agentic runtime architecture` can link the document.
- Required content: mechanically enforced (write-boundary hook on Edit, Write, `apply_patch`, and Bash with a visible target; receipt capture hooks; validator rejection of stale or unbound approvals; writer refusals) versus agent policy (gate presentation, reviewer materiality, Bash with an invisible target, external tools, Penpot canvas edits, edits made outside agent sessions); the receipt prevents agent fabrication and is not cryptographic authentication (D11); uncovered write paths; preview evidence is not native Electron validation (UX-13); the UX-12 live check is unverified pending owner sign-in.

### H. Execution-environment brief facts this change alters

- `## Contract Tests That Pin Mirrored Files`: adding the `.claude/lib/ux-workflow` to `resources/lib/ux-workflow` byte-parity test and the Codex-only install test adds pinning tests; add one bullet naming them.
- No CI job, required context, tool route, batch-budget rule, or hook fact of the brief changes in this child (hook facts belong to wave 1, whose plan must carry its own brief task).
- Edit path: `.agents/skills/execution-environment/SKILL.md` is the source; `.claude/skills/execution-environment/SKILL.md` and its Claude bundle copy are generated (no substitutions file exists for this skill); the Codex bundle copy is hand-copied. Existing tests that read the four copies (`documentation-workflow.CommitStage.Tests.ps1`, `documentation-workflow.EpicRouting.Tests.ps1`, `runtime-tier-wording.Tests.ps1`, `child-ci-opt-out-skill-contract.Tests.ps1`, `fast-mode-skill-contract.Tests.ps1`, the operands and classify parity tests) use contains or section-scoped checks; an added bullet keeps them passing, but they must be in the task selection. Check whether `.agents/skills/execution-environment/references/standard.md` needs a matching observable behavior.

### I. Batch budget and file counts

- Expected route: the epic child runs on the orchestrated large path, so `Test-BatchBudgetLargePathRoute` exempts it only when the item worktree's `artifacts/orchestration/orchestrator-state.json` selects `large` (or `preparation`) and is not terminal. An isolated subagent worktree has no checkpoint and falls back to the three-per-kind direct-mode cap; the executor must therefore edit in the item worktree, not in an isolated worktree.
- Production PowerShell files written by Write or Edit (bundle copies count): `UxImplementationHandoff.psm1` and `Invoke-UxImplementationHandoff.ps1`, each in three locations, is six, above the direct-mode cap of three. Python: `push_down_codex_and_agents_customizations.py` (one, if V-4 falls to this child). TypeScript: `codex-agents-customizations.ts` (edit of an existing file; no new `coverageThreshold` entry). JSON and Markdown: `config/harness-parity-matrix.json`, five or more pack manifests, `.agents` skill source and gold standard plus their Codex bundle copies, substitutions source, brief source plus Codex bundle copy, `docs/ux-gated-workflow.md`. Generated files written by the generator are not seen by the hook.

## 2. Candidate Approaches

### Writer placement

- Selected: library module plus CLI under `.claude/lib/ux-workflow/`, published to Codex through `resources/lib/ux-workflow/`. Reuses the upstream module by sibling `$PSScriptRoot` import (a form the closure scanner recognizes), sits in a coverage root, and follows the epic-wave and child-recovery precedents.
- Rejected: script inside `.agents/skills/ux-implementation-handoff/scripts/`. It would ship to all three surfaces through the shared layer, but it must import the UX library from `.claude/lib` or `.codex/lib`, which makes it an ecosystem-layer exception like the test-execution-policy scripts, and `.agents/skills` is not a coverage root.
- Rejected: Python writer under `scripts/dev_tools/`. `scripts/` is not pushed down, and it would duplicate the PowerShell hash and gate logic.

### Entry shape

- Selected: the five template headings with D16 elements as `###` subsections; consumed unchanged by `potential_to_issue`.
- Rejected: separate `## UX Handoff` sections. They survive in `issue.md` but are dropped from the GitHub issue body, so the orchestrator's issue would lack the citations.
- Rejected: changing `potential_to_issue` to read new sections; it adds a Python change and contradicts "no second scheduler, existing path unchanged".

### Codex-only test

- Selected: Jest unit-lane test through `pushDownHarness` over the real bundle with `ReadThroughPushDownFileSystem`; it exercises the extension path users install through.
- Rejected: only the Python publisher; it is a CLI parity path and does not exercise the shared layer. Rejected: an `.integration.test.ts` file; it would not run in local gates.

## 3. Behavior Semantics

- Success: the G4 approval exists, validates, is not stale, and its manifest recomputes; G1 to G3 approvals are current; no blocking finding is open; the handoff input names every D16 element; the target is absent or byte-identical. Output: one potential entry and one durable citation record; stdout `Created: <relative path>` (matching `stdoutArtifactPattern` style) or `Unchanged: <relative path>`.
- Failure: first failing check in the order listed in section E; nothing is written; stderr carries `UX_HANDOFF_REFUSED: <CODE>: <detail>` with repository-relative paths only.
- Ordering: refusal checks run before any write; the citation list is sorted ordinally by gate then path; the same inputs and clock give byte-identical output.
- Edge cases: Penpot entries without a file path (cite file, page, board IDs and export hash); evidence file deleted after approval (`MANIFEST_HASH_MISMATCH`); a reopened G2 after a tagged-input change (`UPSTREAM_GATE_NOT_CURRENT`); a combined candidate approved at G3 (cite the combined candidate only, UX-04); a reused shared visual foundation (cite the foundation approval with its scope, UX-15); CRLF input text is hashed as bytes, not normalized.
- No second scheduler: the writer never calls MCP, `gh`, or git; the coordinator invokes `mcp__drm-harness__potential_to_issue` and `new_active_feature_folder`, then `/orchestrate` or `/epic-plan`.

## 4. Requirements Mapping

| Draft criterion | Design | Files (this child) |
| --- | --- | --- |
| Writer produces the entry with every D16 element and SHA-256 citations; refuses without a valid current G4 | Section E module and CLI; section D shape | `.claude/lib/ux-workflow/UxImplementationHandoff.psm1`, `Invoke-UxImplementationHandoff.ps1`, bundle and `resources/lib` copies; `.agents/skills/ux-implementation-handoff/SKILL.md`, `references/standard.md`, Codex bundle copies; generated Claude copies; optional `scripts/harness-generation/sources/skills/ux-implementation-handoff.substitutions.json` (Codex path to Claude path) |
| Every new epic artifact listed; completeness, closure, Codex-only test | Section B table; Codex-only test of section C | pack manifests of the three bundles; `config/harness-parity-matrix.json`; `extensions/drm-harness/test/lib/push-down/codex-only-ux-install.test.ts`; virtual directory edits if V-4 |
| Fixture application and end-to-end suite with traceability; UX-12 live unverified | Section F | `tests/fixtures/ux_electron_react_sidecar/**`; `tests/scripts/ux-workflow/acceptance/**`; `tests/scripts/dev_tools/test_ux_handoff_potential_consumability.py` |
| Documentation separates enforcement from policy and lists uncovered paths | Section G | `docs/ux-gated-workflow.md`; `## Enforcement Boundary` in the handoff skill; brief update of section H |

State model consumed (upstream, planned): `artifacts/orchestration/ux-state.json` gate states; approval records under `.dev/ux/<workflow-slug>/approvals/`; the writer adds `.dev/ux/<workflow-slug>/handoff/handoff-input.json` (input) and `handoff-citations.json` (output). Transition: G4 `approved` and current -> handoff `written`; any upstream invalidation afterwards marks the handoff stale through the upstream dependency-tag function (D15), which the return-to-design conditions describe.

## Numeric Derivation Evidence

- Numeric spec.md acceptance criterion: the traceability table maps each of the 16 acceptance scenarios UX-01 to UX-16 to at least one test.
- Complete Family: UX-01, UX-02, UX-03, UX-04, UX-05, UX-06, UX-07, UX-08, UX-09, UX-10, UX-11, UX-12, UX-13, UX-14, UX-15, UX-16
- Exhaustive Search Scope: entire worktree, all files, searched for any scenario identifier outside UX-01 to UX-16 (pattern UX-00 and UX-17 to UX-99) with no match, then the two tables that define the family
- Inclusion Rules: a scenario identifier is a member when it is a row ID of the acceptance scenario table in the intake proposal or of the Acceptance Scenario Ownership table in the epic manifest.
- Exclusion Rules: mentions of scenario identifiers in prose, notes, or other documents do not add members.
- Primary Search Strategy or Query Expression: read the ID column of the table under section 8 Acceptance scenarios of .dev/epics/ux-gated-workflow/intake/drm-harness-ux-handoff.md row by row: UX-01, UX-02, UX-03, UX-04, UX-05, UX-06, UX-07, UX-08, UX-09, UX-10, UX-11, UX-12, UX-13, UX-14, UX-15, UX-16
- Primary Member Set: UX-01, UX-02, UX-03, UX-04, UX-05, UX-06, UX-07, UX-08, UX-09, UX-10, UX-11, UX-12, UX-13, UX-14, UX-15, UX-16
- Primary Count: 16
- Cross-check Search Strategy or Query Expression: ripgrep count of the regex ^\| UX-\d\d \| over .dev/epics/ux-gated-workflow/epic.md (16 lines, Acceptance Scenario Ownership table) listing UX-01, UX-02, UX-03, UX-04, UX-05, UX-06, UX-07, UX-08, UX-09, UX-10, UX-11, UX-12, UX-13, UX-14, UX-15, UX-16, plus the repository-wide regex UX-(1[7-9]|[2-9]\d|00) returning no file
- Cross-check Member Set: UX-01, UX-02, UX-03, UX-04, UX-05, UX-06, UX-07, UX-08, UX-09, UX-10, UX-11, UX-12, UX-13, UX-14, UX-15, UX-16
- Cross-check Count: 16
- Member-set Comparison: the normalized primary and cross-check member sets are equal (identical sixteen identifiers in both).

## 5. Testing Implications

- Unit (Pester): writer refusal matrix (one `It` per refusal code, ordered-precedence cases), citation sorting, render of each D16 subsection, `## `-line guard, byte-identical rerun, `TARGET_EXISTS_DIFFERENT`, CLI exit codes 0/1/2 through injected seams; coverage of both new files at 85% line or more (no branch gate for PowerShell).
- Parity (Pester): byte identity of `.claude/lib/ux-workflow/*` with the Claude bundle and `resources/lib/ux-workflow/*` (model `DiscoveryValidation.Manifest.Tests.ps1`).
- Distribution: existing completeness, closure, resource-contract, skill-bundle-contract, `HarnessGeneration.RepoGate`, `HarnessParityMatrix.RepoGate`, `generate_codex_agent_variants.py --check`, and the full-bundle Jest completeness test; new Codex-only Jest test.
- Acceptance (Pester plus pytest): section F; every simulated approval and Penpot response labeled fixture in data and in test names.
- Non-UX workflows unaffected: the distribution test group asserts the approval hook emits nothing for an ordinary prompt and the write-boundary hook emits no decision when no `ux-state.json` exists; the existing full suites at the `Phase 0 baseline` and final QA show no regression.
- Cadence: `evidence/baseline/test-cadence-tier.2026-12-31T01-21.md` resolves `pester`, `pytest`, and `jest-extension` to CURRENT (local full baseline and final QA, selection at phase gates). Fast mode with `child_ci` `integration_only`: CI-dependent criteria (integration-lane tests, the Linux hook-suite job) are pending integration CI.

## 6. Phase 0 Verification Items (upstream contracts)

| ID | Upstream (planned name) | What this child needs | Check on the integration branch |
| --- | --- | --- | --- |
| V-1 | `.claude/lib/ux-workflow/UxWorkflow.psm1` gate-state query | G4 state and whether G1 to G3 are current | exported function names and result shape |
| V-2 | approval-manifest build and recompute, staleness check | recompute every manifest entry through an injected byte reader | function accepts a reader seam; reason codes |
| V-3 | approval record shape (`manifest_sha256`, receipt reference, `depends_on`) and receipt lookup | record validation without re-checking receipt expiry | record validator name; whether the record already stores receipt consumption |
| V-4 | Codex route for the library | `.codex/lib/ux-workflow/` via `VIRTUAL_RESOURCE_DIRECTORIES`, or another route | publisher constants in Python and TypeScript; owner of the change |
| V-5 | profiles, templates, capture tool, Penpot adapter, runbook | exact paths for manifest listing and the Codex-only expected list | file list on the integration branch |
| V-6 | `$script:CheckpointPaths` gains `artifacts/orchestration/ux-state.json` | the coordinator's `pwsh -File` writer call is admitted by the preimplementation gate in a consuming repository | gate behavior test exists |
| V-7 | skills and agents (wave 2), uncovered-path list in `ux-orchestrate` | handoff skill cross-references; documentation accuracy | skill text and matrix entries present |
| V-8 | write-boundary hook | `.dev/potential/` and `.dev/ux/` are not production or preview paths in either shipped profile | profile path lists |
| V-9 | UserPromptSubmit hook and Codex extension entry functions | in-process invocation with payload strings and stream seams for the e2e suite | entry function names and seams |
| V-10 | `ux-state.json` validators (Python, TypeScript, MCP type) | e2e fixture state validates | `scripts/dev_tools/validate_ux_state.py` CLI shape |

A child that renamed a contract records it in its spec; reconcile here before planning tasks that call it.

## Automation Feasibility

| Step that could need a human | Classification | Handling |
| --- | --- | --- |
| Owner-typed `/ux-approve <gate> <option>` approvals for G1 to G4 (D11) | Fixture-simulated | Synthetic UserPromptSubmit payloads labeled fixture are passed in-process; receipts are written to `MemoryStream` seams; no real owner text, session, or receipt store is used. The acceptance suite proves the deterministic behavior; it does not claim a real owner approval. |
| Live Penpot check: scoped read, one reversible change on a designated test board, export (D6) | Must be reported unverified | Requires owner account and sign-in on the hosted endpoint. The suite runs the adapter against labeled fixture responses (UX-12 disconnect, missing export, resumed write); the traceability row for UX-12 carries `unverified-live` naming the missing prerequisite (owner authentication) and the runbook. |
| Headless Chrome capture of HTML/CSS evidence to PNG (D5) | Automatable, fixture-simulated in unit tests | Unit and acceptance tests inject the capture invoker and use fixture bytes (no external process). A real capture is an integration-lane concern of the visual-evidence child; if not run locally it is recorded as CI evidence or unverified, not as a unit result. |
| GitHub issue creation from the handoff entry (`potential_to_issue`) | Fixture-simulated | pytest uses `FakeGhClient` and `FakeFileSystem`; no network. The real promotion runs only in operational use. |
| Active folder creation and `/orchestrate` pickup (UX-14) | Fixture-simulated in part | Consumability is proven by parsing; launching `/orchestrate` on the fixture is out of scope for an automated test and is described, not executed. |
| Brief facilitation questions to the owner (UX-01) | Fixture-simulated | Scripted fixture answers; the test asserts that questions are raised and facts are separated from assumptions, not owner responses. |
| Codex-only install on a real machine (UX-16) | Automatable without a human | In-memory destination over the real bundle; a live install into a real Codex workspace is not required for acceptance. |
| Owner sign-off on the integration-to-main PR (D4) | Human, out of scope | Not part of this child; the run stops at the integration PR. |
| Generated-file conflicts with concurrent runs (D3) | Automatable | Resolve by rerunning the generator and `-Check`; no hand merge. |

## Pre-Mortem

- Review checklists: a reviewer finds a D16 element missing from the GitHub issue body or a refusal code untested; mitigation: the plan maps each D16 element to one `###` subsection and one unit test, and the pytest consumability test asserts each subsection and every SHA-256 citation in the promoted body.
- Coverage: the two new PowerShell files fall below 85% line coverage because the CLI default seams are untested, or coverage is read from a non-gate run; mitigation: keep the CLI thin, test it through injected seams, and read per-file figures from `artifacts/pester/powershell-coverage.xml` of the gate run.
- Mirror parity: hand copies of the `.agents` skill, the library in two bundle locations, pack manifests, and the four brief copies drift, or a generated `.claude` copy is edited by hand; mitigation: one task regenerates with `Invoke-HarnessGeneration.ps1` and runs `-Check`, the resource-contract, completeness (Python and Jest), closure, skill-bundle, and library parity tests, and a named brief-update task adds the contract-test bullet to all four execution-environment copies.
- File size: the acceptance suite or the writer module grows past 500 lines; mitigation: split by scenario group as in section F and keep render and refusal logic in separate functions, with a split into a second module if the writer exceeds 500 lines.
- Test isolation: fixture loaders or hook tests leave modules, environment variables, or script-scope state behind, or a test writes a file; mitigation: all writes go to in-memory seams, `AfterAll` removes imported modules as `authorize-root-epic-invocation.Tests.ps1` does, and `Invoke-PoshQCLeakScan` runs in the final QA loop.
- CI-only behavior: fixture paths with drive letters or backslashes fail on the Linux hook-suite job, CRLF expectations break under `eol=lf`, and `.txt`-less fixture sources get linted; mitigation: forward-slash relative paths, hashes computed over LF bytes, `.txt` suffixes, and no dependence on gitignored `artifacts/`; integration-lane and Linux-job results are pending integration CI under fast mode.
- Evidence: a fixture result is reported as a live Penpot or real owner approval, or evidence lands outside `<FEATURE>/evidence/<kind>/`; mitigation: every simulated item is labeled fixture in data and test names, UX-12 live is `unverified-live` in the traceability data, and evidence files carry `Timestamp`, `Command`, `EXIT_CODE`, `Output Summary`.

## 7. Risks

- Concurrent generated-file edits (D3): the parallel run and #1294 change `config/harness-parity-matrix.json` (sorted by `id`), pack manifests, the Codex `core.json` (also rewritten by `generate_codex_agent_variants.py`), and generated `.claude/skills` copies. Mitigation: insert matrix entries at their sorted position and rerun both RepoGates; resolve manifest conflicts as a union; regenerate generated files after each merge and run `-Check`; when the integration worktree holds a valid `config/orchestration-regeneration.json`, the epic orchestrator's integration-tip regeneration applies (`## Integration-Tip Regeneration` of `.claude/skills/epic-orchestrate/SKILL.md`; the file must not be committed, per `regeneration-path-skill-contract.Tests.ps1`).
- Upstream contract drift: any rename in V-1 to V-10 breaks the writer and the e2e suite; mitigation: Phase 0 reconciles against the integration branch before Phase 1, and tasks that call upstream functions name them through one adapter function in the writer module.
- Codex reachability: if the library ships only under `.claude/lib`, Codex-only installs fail closure; the Codex-only test detects it.
- Promotion hook tokens: a writer path or argument containing `potential_to_issue` or `new-potential-entry.ps1` is denied by `enforce-promotion-mcp-only.ps1`; mitigation: the names chosen above avoid them.
- Hook execution on branches: isolated subagents run `main`'s hooks, so branch hooks are proven only by Pester; acceptance criteria must not depend on a live isolated-agent hook run.
- File-size tiers: test helper and suite files near 500 lines; mitigation in Pre-Mortem.

## 8. Rejected Alternatives (brief)

- Python writer: not distributed, duplicates hash logic.
- Writer in the skill folder: closure and coverage problems.
- New `ux` pack manifest: requires publisher and UI pack-name changes and would split hooks out of `core`, breaking the settings-hook closure rule.
- Extra `##` sections in the potential entry: dropped from the issue body.
- Integration-lane Codex-only test: excluded from local gates.
