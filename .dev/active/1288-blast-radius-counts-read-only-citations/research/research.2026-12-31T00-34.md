# Research: blast radius counts read-only citations as writes (Issue #1288)

- Issue: #1288
- Work mode: full-bug
- Parallel slug: open-bugs-20261230 (preparation mode)
- Tree read: worktree HEAD, stated by the orchestrator to equal `origin/main`
- Researcher limits: no Bash, no `git`, no `gh`. Facts that need either are marked **[ORCHESTRATOR CONFIRM]**.

## Remaining Defect on origin/main

Verdict: **NOT FULLY FIXED.** Issue #1164 added the `read_paths` mechanism and the `access-paths` subcommand, and a path in one side's `read_paths` does cost 0 in a pair's merge time. The defect reported in #1288 remains for the two citation positions the issue names, because the plan contract still has no read or write marker and the `access-paths` classifier relies on a task-title heuristic that classifies those positions as writes.

Remaining defect D1 (citation inside a writing task). `Get-BlastRadiusReadOnlyPath` in `.claude/lib/blast-radius/BlastRadiusAccess.psm1` (through `Get-PlanTaskWindow` and `Test-ReadOnlyWindowSet`) treats a radius path as read-only only when every task window that names it has a first title word in `$script:ReadTitleVerb` (Read, Verify, Confirm, Inspect, Review, Baseline, Run, Execute) and no write word in the title. A task window is the task line plus every following line up to the next task line or heading. A path that a `Fix`, `Update`, `Add`, or `Implement` task only mentions in its body (for example "Design: the parser lives in `src/app.py`") is therefore classified as written. The Pester case `Read-only path derivation` / `rejects a path named by an Update task` in `tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.Tests.ps1` asserts this behavior explicitly.

Remaining defect D2 (citation in prose). `Get-BlastRadiusReadOnlyPath` requires at least one naming task window (`$naming.Count -gt 0`); a path cited only outside task windows (Pre-Mortem, Test Plan, Open Questions, phase prose) is never derived as read-only (documented "fail closed" in the function help). The same citation is still harvested into the radius: `Get-WriteIntentPlanPath` in `.claude/lib/blast-radius/BlastRadiusWriteIntent.psm1` drops tokens only inside a read-task window (rule W3, read-verb set Read, Verify, Confirm, Inspect, Review, Baseline), so prose lines outside any window and lines inside write-task windows are harvested.

Remaining defect D3 (no marker in the plan contract). Neither `.claude/skills/atomic-plan-contract/SKILL.md` (headings `## Canonical Plan Format` through `## Mode-Specific Mandatory Plan Gates`) nor the plan templates (`.dev/templates/{feature,bug,refactor}/plan.yyyy-MM-ddTHH-mm.md`) define a write-set section or a per-task `writes:` list. A search of `scripts/` for a write-set construct found no plan-validator rule (the matches are agent `tools:` lists and unrelated code). The planner has no sanctioned way to state that a citation is read-only.

Remaining defect D4 (planner prohibition). `.claude/skills/parallel-plan/SKILL.md` `### Planner procedure` step 2 states "Both lists stay members of `blast_radius.paths`: a declaration never removes a path from the radius, and narrowing a radius to suppress an edge stays prohibited", and `.claude/agents/parallel-planner.md` states "The configured tolerance is the only sanctioned relaxation: never hand-narrow a radius to suppress an edge." `.claude/rules/parallel-orchestration.md` (`**Soft-overlap handling.**`, `### Write-intent extraction (issue #722)`) states the same. The planner text therefore still forbids the action the issue reports the planner refused. This text is correct under the current contract; the defect is that no sanctioned read-only declaration exists for D1 and D2, so the planner has no alternative.

Not a defect on main (verified):

- Cohorts and edges are computed only from the scheduling entry point's `edges`. `Get-BlastRadiusConflictEdge` in `.claude/lib/blast-radius/BlastRadiusScheduling.psm1` passes each item's `read_paths` and `separable_paths` into `Get-BlastRadiusPairCost`, which prices each overlapping path pair through `Get-BlastRadiusAccessPathPairWeight` (row 1: read-only on either side weighs 0). The Python reference `_path_pair_weight` in `scripts/dev_tools/_blast_radius_scheduling.py` applies the same row. `.claude/lib/bash/compute-cohorts.sh` takes only `--keys` and `--edges`, so it consumes no citation data. Drift re-evaluation passes peer access lists through `Get-ParallelDriftAccessList` in `.claude/lib/parallel-drift/ParallelDriftAccess.psm1`, and an observed write to a read-declared path is reported as an escape (spec B5.5 of #1164).
- `.claude/lib/bash/validate-parallel-manifest.sh` contains no blast-radius, cohort, or `read_paths` logic.

Residuals that the recommended fix does not address (scope notes, not part of #1288's reproduction):

- R1: hard classes ignore `read_paths`. `Get-BlastRadiusPairDecision` sets `hard` from the relation's reasons (`$script:HardReasonKind` = `shared_surface_overlap`, `contract_dependency`) before any access list is read, so two items that both cite a configured shared surface (bundled table: `.claude/settings.json`, `config/blast-radius.json`, `config/orchestration-routing.json`, `package-lock.json`, `poetry.lock`) get a hard edge even when both only read it. None of the three files named in the issue is a shared surface in either committed truth table (verified in `config/blast-radius.json` and `extensions/drm-harness/resources/claude-customizations/config/blast-radius.json`). Changing this alters the pinned doctrine sentence "Hard classes are always edges" (pinned by `tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1`) and the Python reference, so it is recorded as a follow-up candidate.
- R2: the module term ignores `read_paths`. `Get-BlastRadiusPairCost` adds `weights.module` (committed 10) per shared module regardless of access. With the committed minimum band duration of 30 this never creates a pairwise edge on its own, and the aggregate cap binds only when one item accumulates more than its band duration in tolerated cost.
- R3: owner override of cohorts does not exist. The only operator inputs are `precedence[]` (a separating input that adds edges, never removes them) and the manifest assertion `expected_conflict_components` (advisory; "NEVER overrides a derived conflict edge"). The `owner-directives` skill's honorable class `scheduling` conveys task direction only and grants no hook or gate an allow path, so it cannot remove an edge.

Context needing confirmation **[ORCHESTRATOR CONFIRM]**:

- Whether the #1164 change (feature folder `.dev/active/1164-parallel-planner-time-based-edge-rule/`, evidence dated 2026-11-09 through 2026-11-13) was merged to `main` before 2026-12-10, and whether the destination repository of the #1288 run had received a push-down and extension release carrying it. If it had not, the reported run predates `access-paths`; D1 to D3 remain on main either way.
- The `config/harness-parity-matrix.json` entry `claude:skill:parallel-plan` has disposition `shared` with target `.agents/skills/parallel-plan/SKILL.md`, but no file exists under `.agents/skills/parallel*` (Glob). Confirm whether the generator `-Check` treats the target as absent-by-design before a plan edits the skill.

## Current State Analysis

Pipeline for one item, as implemented on main:

1. Radius derivation: `derive_blast_radius` / `Get-BlastRadius` with `Get-PlanPathForConfig` (`BlastRadiusWriteIntent.psm1`); `write_intent_extraction` is `true` in both committed tables, so W1 to W6 apply. Citations in read-task windows are dropped; citations in write-task windows and in prose are kept.
2. `normalize_declared_radius` re-applies token rules and mandate-read exclusions (`mandate_reads`), and the planner appends genuine writes the rules drop.
3. `access-paths` (`Invoke-ParallelAdmissionAccessPath` in `.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1`) reads each item's plan text from `plan_path` through the seam `Read-ParallelAdmissionJsonText` and returns `Get-BlastRadiusReadOnlyPath -PlanText -RadiusPath` per `issue_num`.
4. Scheduling: `Get-BlastRadiusConflictEdge` with items carrying `key`, `radius`, `band`, `read_paths`, `separable_paths`; edge iff conflict and (hard, or tolerance 0, or `cost * 100 > benefit * tolerance_percent`), then the aggregate cap.
5. Cohorts: `compute-cohorts.sh --keys --edges`, then `order-cohorts`.

Worked reproduction under the bundled table (committed weights `same_file` 90, `module` 10, bands C1 30, C2 45, tolerance 100): three items whose plans cite `config/poshqc-coverage.json`, `config/ci-docs-only-paths.json`, and `.claude/lib/docs/Invoke-DocsCommand.ps1` inside write tasks or prose carry those paths in every radius and in no `read_paths`. Each pair costs three same-file pairs at 90 plus one shared `config` module at 10, which exceeds any benefit of 30 or 45, so every pair is an edge and coloring yields three single-item cohorts. This matches the issue's "three cohorts of one item each". With those paths in one side's `read_paths`, each pair costs at most the module term 10, which is below every benefit, so each pair is tolerated; each item then carries at most two tolerated overlaps of 10, a total of 20, below its cap of 30, so no promotion occurs and the three items share one cohort. Destination-derived modules (`assembleModules` in `extensions/drm-harness/src/lib/push-down/claude-blast-radius-derive-core.ts`) could add module terms in a specific destination; that layout is unknown.

Key file sizes relevant to placement (logical lines read through the Read tool): `Invoke-ParallelAdmission.ps1` 711 (advisory tier), `BlastRadiusScheduling.psm1` 542, `BlastRadiusAccess.psm1` 326. New logic should not go into `Invoke-ParallelAdmission.ps1` beyond thin wiring.

## Candidate Approaches

Approach A (recommended): plan-level write set consumed by `access-paths`.

- Add an optional plan section `## Write Set` to the plan contract and templates: one bullet per path the plan creates, modifies, or deletes, each a single backticked repository-relative path, for example ``- `scripts/foo.ps1` (modify)``.
- `access-paths` uses the section when the plan carries exactly one well-formed `## Write Set` section: a radius path is read-only when no write-set entry equals it or overlaps it (glob-aware, through the existing overlap primitive in `BlastRadiusGlob.psm1` / `BlastRadiusConflict.psm1`), and the item's own feature-folder glob is never read-only. When the section is absent, empty, duplicated, or malformed, `access-paths` falls back to today's title heuristic unchanged (fail closed to current behavior).
- Advantages: fixes D1 to D3 at the one point that already feeds `read_paths`; no change to the detection relation, derivation, V1 to V3, `normalize_declared_radius`, cohort computation, the Python scheduling reference, or the validators; the radius is not narrowed, so the doctrine "never narrows a radius" and the drift backstop (an observed write to a read-declared path is an escape) stay intact; PowerShell-only, matching where the derivation already lives (spec B5.2 of #1164 places it only in PowerShell).
- Limitations: residuals R1 and R2; a plan that omits the section keeps today's behavior.

Rejected alternatives:

- Per-task `writes:` sub-lines: same effect, but every task repeats paths and the parser must merge windows; the plan-level list is one parse and one review point.
- Deriving the radius from the write set (radius = write set): would remove read citations from paths, modules, and shared surfaces at once, but changes derivation and V1 coverage in both Python and PowerShell and conflicts with the "never narrow" doctrine; larger blast radius for this fix.
- Downgrading hard shared-surface overlaps by `read_paths` (R1): changes the pinned "Hard classes are always edges" rule and the Python reference `decide_pair`; defer to a follow-up issue.
- Owner override of cohort assignment in the manifest: adds an unvalidated scheduling bypass that conflicts with `expected_conflict_components` being an assertion only and with the owner-directive framing that no directive changes a gate; not needed once read citations are declarable.

## Behavior Semantics

- Section recognition: an ATX level-2 heading whose text is exactly `Write Set`; the section ends at the next level-1 or level-2 heading. Entries are bullet lines holding one backticked token; any trailing parenthetical (`create`, `modify`, `delete`) is informational.
- Well-formed: at least one entry; every entry a non-empty token without whitespace. A second `## Write Set` heading, or an empty section, is malformed and selects the fallback.
- Read-only rule with a write set: radius path P is read-only iff no entry E satisfies `E == P` or an overlap between E and P under the relation's entry-overlap primitive; P equal to the item's feature-folder glob is never read-only.
- Ordering: output stays in `RadiusPath` order without repeats (existing contract of `Get-BlastRadiusReadOnlyPath`), and per-item output stays in ascending `issue_num` order (existing `Invoke-ParallelAdmissionAccessPath`).
- Failure: an unreadable plan path still exits 1 with the `parallel admission failed: ` prefix; no new rejection code.
- Backstop: a wrong write set (a written path omitted) is caught by drift detection as an escape of a read-declared path; this is existing behavior.

## Requirements Mapping

Production files (Approach A):

- `.claude/lib/blast-radius/BlastRadiusAccess.psm1`: add the write-set parser and the write-set branch to `Get-BlastRadiusReadOnlyPath` (or a new exported helper it calls); update the module `.DESCRIPTION`. If the size approaches 500 lines, place the parser in a new module such as `.claude/lib/blast-radius/BlastRadiusWriteSet.psm1` (then add it to `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` and satisfy `test_push_down_pack_manifest_dependency_closure.py`).
- `.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1`: no logic change expected; update the `.DESCRIPTION` sentence on `access-paths` only if wording changes (the `.DESCRIPTION` must keep the tokens `test-precedence`, `access-paths`, `precedence_not_justified`, pinned by `parallel-scheduling-rule-wording.Tests.ps1`).
- Bundle mirrors (byte-equal, pinned by `test_push_down_claude_resource_contracts.py`): `extensions/drm-harness/resources/claude-customizations/.claude/lib/blast-radius/BlastRadiusAccess.psm1` and any new module.

Documentation and contract surfaces:

- `.claude/skills/parallel-plan/SKILL.md` `### Planner procedure` step 2, and `.claude/agents/parallel-planner.md` (scheduling paragraph): state that `access-paths` derives `read_paths` from the plan's `## Write Set` when present, and that declaring read citations through the write set is the sanctioned mechanism (the radius is still not narrowed). Keep the pinned tokens `derive read_paths with access-paths` and `with a one-line rationale per path`. Mirrors: the same paths under `extensions/drm-harness/resources/claude-customizations/`. `parallel-planner` is `native` in `config/harness-parity-matrix.json`; `parallel-plan` is `shared` (see the confirmation item above).
- `.claude/skills/parallel-add/SKILL.md` (mentions `read_paths`): align wording if it describes derivation; mirror copy.
- `.claude/rules/parallel-orchestration.md` is GENERATED from `scripts/harness-generation/sources/rules/parallel-orchestration.md` (matrix entry `claude:path-scoped-rule:parallel-orchestration`, generator `harness-generation/rules`): edit the source (`**Soft-overlap handling.**` sentence on `read_paths`) and run `scripts/harness-generation/Invoke-HarnessGeneration.ps1`; the bundle copy `extensions/drm-harness/resources/claude-customizations/.claude/rules/parallel-orchestration.md` follows. Keep the pinned token `never removes it from blast_radius.paths`.
- Plan contract: `.claude/skills/atomic-plan-contract/SKILL.md` (`native`), `.agents/skills/atomic-plan-contract/SKILL.md`, and the bundles `extensions/drm-harness/resources/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md` and `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/atomic-plan-contract/SKILL.md`: add a `## Write Set` subsection under `## Canonical Plan Format`.
- Plan templates: `.dev/templates/{feature,bug,refactor}/plan.yyyy-MM-ddTHH-mm.md` and `extensions/drm-harness/resources/feature-templates/{feature,bug,refactor}/plan.yyyy-MM-ddTHH-mm.md`: add an empty `## Write Set` section placeholder. Note that `Get-ParallelAdmissionTemplateLine` reads only task lines of the template, so an added section does not change `assess` inference.
- The `atomic-planner` agent is GENERATED (`scripts/harness-generation/sources/agents/atomic-planner.json` and its source text under `scripts/harness-generation/sources/agents/`); change it only through the source and the generator if the planner must be instructed to author the section beyond the contract skill it preloads.
- Optional: a plan-validator advisory rule in `scripts/dev_tools/validate_orchestration_artifacts.py` plan modules for a malformed `## Write Set`. Not required for the fix; omit unless the plan reviewer asks for it, because installed MCP would apply it only after an extension release.

## Testing Implications

Tests that assert current behavior:

- `tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.Tests.ps1`, `Describe 'Read-only path derivation'`: every existing case has no write set and must stay unchanged (fallback path). Add a `Describe` for the write-set branch: a path cited in an `Update` task body and absent from the write set is read-only; a prose-only citation is read-only; a write-set entry keeps its path written; a glob radius entry overlapping a write-set entry stays written; the feature-folder glob is never read-only; empty, duplicated, and malformed sections fall back to the heuristic.
- `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.PrecedenceGate.Tests.ps1`, `It 'access-paths returns derived read paths per item'`: unchanged; add one CLI case whose mocked plan text carries a `## Write Set`.
- `tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1`: pins tokens in `parallel-plan`, `parallel-add`, `parallel-planner`, the rule, their mirrors, and the helper `.DESCRIPTION`; edits must keep every listed token and the pinned sentence. Add a token for the new write-set wording if the plan wants it pinned.
- Plan-contract wording suites over the four `atomic-plan-contract` copies: `tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1`, `tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1`, `tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1`; an additive subsection should not break them, but preflight must re-read each against the edit.
- Template suites that read `feature-templates` (for example `tests/scripts/dev_tools/test_new_active_feature_folder_part2.py`, `tests/scripts/dev_tools/test_single_pass_preflight_contracts.py`, `tests/scripts/claude-runtime/parallel-gate-wording.Tests.ps1`): preflight searches each for exact-content or section-list assertions on the plan templates.
- Python tests: none change (`tests/scripts/dev_tools/test_blast_radius_access_weights.py` covers weights only; no Python read-only derivation exists).

Contract tests that pin mirrored files: `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py`, `test_push_down_codex_and_agents_pack_manifest_completeness.py`, `test_push_down_pack_manifest_dependency_closure.py` (if a new module is added), `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` (generated rule and agent), `test_claude_rules_frontmatter.py`, and `test_push_down_issue_824_follow_ups.py` (pushed rules and skills name no consuming product). `parallel_orchestrator_surface_expectations.py` `PINNED_FROZEN_SURFACE_HASHES` pins only `.claude/agents/epic-orchestrator.md` and `.claude/skills/epic-orchestrate/SKILL.md`, which this fix does not touch.

Cadence: Pester task checks run the selection through `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <paths>`; pytest selection for the contract tests through the launcher with `env -u VIRTUAL_ENV`.

## Automation Feasibility

No human interaction is required. Every change is a repository edit, a generator run, and toolchain runs available to the orchestrator and executor; no external service, credential, or owner decision is needed. The two **[ORCHESTRATOR CONFIRM]** items are read-only `git`/`gh` checks and do not block planning. The fix changes only branch files, so no hook behavior depends on an isolated subagent exercising a branch hook.

## Numeric Derivation Evidence

No numeric count, enumeration, or population is proposed for a `spec.md` acceptance criterion in this research. Counts that appear above (copies of a mirrored file, line counts) are descriptive and are not proposed as acceptance assertions; a plan that turns any of them into an acceptance criterion must derive it with the required primary and cross-check records.

## Pre-Mortem

- Review checklists: a reviewer may flag that the write-set branch narrows a radius; mitigation: the plan states and tests that `blast_radius.paths` is unchanged and only `read_paths` changes, and keeps the "never removes it from blast_radius.paths" wording.
- Coverage: the new parser branches (absent, empty, duplicated, malformed, glob overlap, feature-folder glob) could leave `BlastRadiusAccess.psm1` below 85% line coverage; mitigation: one Pester case per branch, measured from `artifacts/pester/powershell-coverage.xml` against the `Phase 0 baseline`.
- Mirror parity: the bundle copies of `BlastRadiusAccess.psm1`, `parallel-plan`, `parallel-add`, `parallel-planner`, the four `atomic-plan-contract` copies, the six plan templates, and the generated rule can drift; mitigation: one mirror task per surface, generator run for `parallel-orchestration.md`, and the push-down resource and pack-manifest contract tests in the final QA loop.
- File size: `Invoke-ParallelAdmission.ps1` is at the 700-line advisory tier; mitigation: no logic is added there, and new parsing goes into `BlastRadiusAccess.psm1` or a new module kept below 500 lines.
- Test isolation: plan text must be passed in memory; mitigation: tests build plan strings inline and mock `Read-ParallelAdmissionJsonText`, with no temporary files, as the existing suites do.
- CI-only behavior: the Linux hook-suite job is not involved, but Pester shards run on `windows-latest` and fixtures with CRLF are normalized by `eol=lf`; mitigation: the parser splits on `\r?\n` like `Get-PlanTaskWindow`, and tests do not depend on CRLF input surviving checkout.
- Evidence: task-check and gate artifacts must follow `<FEATURE>/evidence/<kind>/` with clock-read stamps; mitigation: the plan names each artifact as `<name>.<timestamp>.md` under the canonical kinds and records `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`.
