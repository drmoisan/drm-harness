# 2026-12-10-blast-radius-counts-read-only-citations (Spec)

- **Issue:** #1288
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31T00-45
- **Status:** Ready for planning
- **Version:** 1.0
- **Work Mode:** full-bug
- **Research:** `.dev/active/1288-blast-radius-counts-read-only-citations/research/research.2026-12-31T00-34.md`

## Context

The `parallel-plan` blast-radius computation treats any file a plan cites inside a writing task, or in prose, as written. Read-only citations of shared files therefore create conflict edges and force unrelated items into sequential cohorts.

Issue #1164 (merged to `main` through PR #1172 on 2026-11-13) added the `read_paths` access list, the `access-paths` subcommand of the parallel-admission helper, and the access-path pair weight under which a path read-only on either side of a pair costs 0. That mechanism is present on `main`. The defect in this issue remains because `access-paths` derives `read_paths` from a task-title heuristic, and the plan contract offers no way to state which citations are writes.

Environment:
- OS/version: any
- Python version: not applicable
- Command/flags used: `/parallel-plan` with three unrelated items, in a destination repository
- Data source or fixture: plans that cite shared configuration files they only read, for example `config/poshqc-coverage.json`, `config/ci-docs-only-paths.json`, and `.claude/lib/docs/Invoke-DocsCommand.ps1`

Impact / Severity:
- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

Rationale: the defect does not lose data, but it serializes unrelated items, removes the parallelism the run was requested for, and leaves the planner no sanctioned remedy.

## Repro & Evidence

Steps to Reproduce:
1. Prepare three unrelated items whose plans cite the same shared files without changing them.
2. Run `/parallel-plan`.
3. Inspect the computed blast radii and the cohort assignment.

Expected:
Only paths a plan creates, modifies, or deletes count toward conflict edges.

Actual:
- Three unrelated items (a PowerShell bug fix, a CI workflow wiring change, and a records-only commit) were placed in three separate cohorts.
- The run executed one item at a time, against an explicit owner instruction to run all three concurrently.
- The planner reported that it was not permitted to drop the read-only citations from the radii.

Logs / Screenshots:
- [ ] Attached minimal logs or screenshot
- Snippet: three cohorts of one item each for three unrelated items.

### Defect on main (evidence)

- D1, citation inside a writing task. `Get-BlastRadiusReadOnlyPath` in `.claude/lib/blast-radius/BlastRadiusAccess.psm1`, through `Get-PlanTaskWindow` and `Test-ReadOnlyWindowSet`, treats a radius path as read-only only when every task window that names it has a first title word in `$script:ReadTitleVerb` (`Read`, `Verify`, `Confirm`, `Inspect`, `Review`, `Baseline`, `Run`, `Execute`) and no write word in the title. A task window is the task line plus every following line up to the next task line or heading. A path that a `Fix`, `Update`, `Add`, or `Implement` task mentions only in its body is classified as written. The Pester case `Read-only path derivation` / `rejects a path named by an Update task` in `tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.Tests.ps1` asserts this behavior.
- D2, citation in prose. `Get-BlastRadiusReadOnlyPath` requires at least one naming task window, so a path cited only outside task windows (Pre-Mortem, Test Plan, Open Questions, phase prose) is never derived as read-only (documented as fail closed in the function help). The same citation is still harvested into the radius: `Get-WriteIntentPlanPath` in `.claude/lib/blast-radius/BlastRadiusWriteIntent.psm1` drops tokens only inside a read-task window (rule W3).
- D3, no marker in the plan contract. Neither `.claude/skills/atomic-plan-contract/SKILL.md` nor the plan templates `.dev/templates/{feature,bug,refactor}/plan.yyyy-MM-ddTHH-mm.md` define a write-set section or a per-task write list, and no plan-validator rule recognizes such a construct.
- D4, planner prohibition without alternative. `.claude/skills/parallel-plan/SKILL.md` (`### Planner procedure`), `.claude/agents/parallel-planner.md`, and `.claude/rules/parallel-orchestration.md` (`**Soft-overlap handling.**`, `### Write-intent extraction (issue #722)`) forbid narrowing a radius to suppress an edge. That text is correct under the current contract; the defect is that no sanctioned read-only declaration exists for D1 and D2.

Verified not defective on main (research): edges are priced by `Get-BlastRadiusConflictEdge` and `Get-BlastRadiusPairCost` in `.claude/lib/blast-radius/BlastRadiusScheduling.psm1` through `Get-BlastRadiusAccessPathPairWeight`, which already weighs a path read-only on either side at 0; `.claude/lib/bash/compute-cohorts.sh` consumes only keys and edges; drift re-evaluation already reports an observed write to a read-declared path as an escape.

Worked reproduction under the bundled table (committed weights `same_file` 90, `module` 10, band durations C1 30 and C2 45, tolerance 100): when the three cited files are in every radius and in no `read_paths`, each pair costs three same-file pairs plus one shared `config` module, which exceeds every benefit, so every pair is an edge and coloring yields single-item cohorts. With those files in one side's `read_paths`, each pair costs at most the module term, which is below every benefit; each item's tolerated total stays below its aggregate cap, so the items share one cohort.

## Scope & Non-Goals

- In scope:
  - An optional plan-level `## Write Set` section in the plan contract and the plan templates (research Approach A).
  - `access-paths` derivation of `read_paths` from a well-formed `## Write Set`, with fallback to the existing title heuristic.
  - Planner, skill, rule, and contract documentation stating the write set as the sanctioned read-only declaration.
  - Bundle mirrors of every changed surface and the generator run for generated surfaces.
- Out of scope / non-goals:
  - Narrowing `blast_radius.paths`. A write set never removes a path from the radius; only `read_paths` changes.
  - Changes to radius derivation (`Get-BlastRadius`, `Get-WriteIntentPlanPath`, rules W1 to W6), `normalize_declared_radius`, validators V1 to V3, cohort computation, `order-cohorts`, or the Python scheduling reference.
  - A per-task `writes:` list (rejected alternative).
  - R1 (follow-up): hard shared-surface classes (`shared_surface_overlap`, `contract_dependency`) ignore `read_paths`. Changing this alters the pinned doctrine sentence "Hard classes are always edges" and the Python reference `decide_pair`.
  - R2 (follow-up): the module term in `Get-BlastRadiusPairCost` is charged per shared module regardless of access.
  - R3 (follow-up): an owner override of cohort assignment recorded in the run manifest. Not added; `expected_conflict_components` stays an assertion and no owner directive changes a gate.
  - A plan-validator rule for a malformed `## Write Set` in `scripts/dev_tools/validate_orchestration_artifacts.py`.
- Explicitly excluded systems, integrations, or datasets:
  - `.agents/skills/parallel-plan/` does not exist on `main` although `config/harness-parity-matrix.json` lists it as a shared target; this fix does not create or edit it.
  - Destination-derived modules (`assembleModules` in `extensions/drm-harness/src/lib/push-down/claude-blast-radius-derive-core.ts`) are not changed.

## Root Cause Analysis

The plan contract does not distinguish a read citation from a write, so the blast-radius computation cannot tell them apart. The only read-only signal available to `access-paths` is the first word of the task title, which classifies a body citation inside a writing task as a write (D1) and cannot classify a citation outside every task window (D2). Because the contract offers no explicit declaration (D3), the planner text correctly forbids hand-narrowing and leaves no alternative (D4).

## Proposed Fix

### Design summary (what changes where):

Add an optional plan-level `## Write Set` section that lists every path the plan creates, modifies, or deletes. `Get-BlastRadiusReadOnlyPath` gains a write-set branch: when the plan carries exactly one well-formed `## Write Set` section, a radius path is read-only when no write-set entry equals or overlaps it. Otherwise the existing title heuristic applies unchanged. The scheduling entry point already prices read-only paths at 0, so no scheduling change is needed.

### Boundaries and invariants to preserve:

- `blast_radius.paths` is never narrowed; a write set changes only `read_paths`.
- The item's own feature-folder glob is never read-only.
- A plan without a well-formed `## Write Set` produces the same `read_paths` as before the change.
- Hard classes remain edges regardless of `read_paths`.
- An observed write to a read-declared path remains a drift escape.
- `Get-BlastRadiusReadOnlyPath` output stays in `RadiusPath` order without repeats; `access-paths` output stays in ascending `issue_num` order.

### Dependencies or blocked work:

None. The `read_paths` mechanism from #1164 is on `main`.

### Implementation strategy (what changes, not sequencing):

#### Files/modules to change:

- `.claude/lib/blast-radius/BlastRadiusAccess.psm1`: write-set parser and write-set branch of `Get-BlastRadiusReadOnlyPath`; module `.DESCRIPTION` update. If the file would approach 500 logical lines, place the parser in a new module `.claude/lib/blast-radius/BlastRadiusWriteSet.psm1` and add it to `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json`.
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/blast-radius/BlastRadiusAccess.psm1` (and any new module): byte-identical mirrors.
- `.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1`: no logic change; `.DESCRIPTION` wording only if needed, keeping the tokens `test-precedence`, `access-paths`, and `precedence_not_justified`.
- `.claude/skills/parallel-plan/SKILL.md`, `.claude/agents/parallel-planner.md`, `.claude/skills/parallel-add/SKILL.md` (alignment only where it describes derivation), and their mirrors under `extensions/drm-harness/resources/claude-customizations/`.
- `scripts/harness-generation/sources/rules/parallel-orchestration.md`, then the generator regenerates `.claude/rules/parallel-orchestration.md` and its bundle copy.
- The plan contract in each copy: `.claude/skills/atomic-plan-contract/SKILL.md`, `.agents/skills/atomic-plan-contract/SKILL.md`, `extensions/drm-harness/resources/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md`, and `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/atomic-plan-contract/SKILL.md`.
- The plan templates `.dev/templates/{feature,bug,refactor}/plan.yyyy-MM-ddTHH-mm.md` and `extensions/drm-harness/resources/feature-templates/{feature,bug,refactor}/plan.yyyy-MM-ddTHH-mm.md`.
- The generated `atomic-planner` agent only through `scripts/harness-generation/sources/agents/` and the generator, and only if the preloaded contract skill is insufficient.

#### Functions/classes/CLI commands impacted:

- `Get-BlastRadiusReadOnlyPath` (new branch; signature unchanged or extended with optional parameters only).
- New internal or exported write-set parser function (name chosen by the plan).
- `access-paths` subcommand (`Invoke-ParallelAdmissionAccessPath`): behavior changes only through `Get-BlastRadiusReadOnlyPath`.

#### Data flow and validation changes:

Plan text (read from `plan_path` through `Read-ParallelAdmissionJsonText`) -> write-set parser -> well-formed write set or fallback -> per-path read-only decision -> `read_paths` -> `Get-BlastRadiusConflictEdge` (unchanged).

#### Error handling and logging updates:

- A malformed, empty, or duplicated `## Write Set` is not an error; it selects the fallback heuristic.
- An unreadable plan path still exits 1 with the `parallel admission failed: ` prefix. No new rejection code is added.

#### Rollback/feature-flag considerations (if applicable):

No flag. The section is optional; removing it from a plan restores prior behavior for that plan. Reverting the change restores prior behavior for all plans.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:

Behavior rules:

1. Section recognition. The section starts at an ATX level-2 heading whose text is exactly `Write Set` (`## Write Set`). It ends at the next level-1 or level-2 heading or at end of text. Lines are split on `\r?\n`.
2. Entries. Each entry is a bullet line holding one backticked, repository-relative path token, for example ``- `scripts/foo.ps1` (modify)``. A trailing parenthetical (`create`, `modify`, `delete`) is informational and does not affect the decision.
3. Well-formedness. The section is well formed when it occurs exactly once, holds at least one entry, and every entry token is non-empty and contains no whitespace. A second `## Write Set` heading, an empty section, or an entry that violates the token rule makes the section malformed.
4. Read-only rule with a well-formed write set. Radius path P is read-only if and only if no entry E satisfies `E == P` or an overlap between E and P under the existing entry-overlap primitive of the blast-radius relation (`BlastRadiusGlob.psm1` / `BlastRadiusConflict.psm1`). P equal to the item's feature-folder glob is never read-only.
5. Fallback. When the section is absent or malformed, the existing title-heuristic derivation applies unchanged.
6. Ordering. Output follows `RadiusPath` order without repeats; per-item `access-paths` output follows ascending `issue_num`.
7. Failure behavior. Parsing never throws for malformed content; it selects the fallback. Existing I/O failure behavior is unchanged.

#### Required configuration keys and defaults:

None. No configuration key is added to `config/blast-radius.json` or its bundle copy.

#### Backward-compatibility expectations:

Every existing plan has no `## Write Set` section and therefore keeps its current `read_paths`. Every existing case of `Describe 'Read-only path derivation'` passes unchanged.

#### Performance constraints (latency/throughput/memory):

One additional linear scan of the plan text per item. No measurable constraint applies.

## Assumptions, Constraints, Dependencies

- Assumptions (environment, data, access): the destination receives the change through push-down and an extension release; until then destination runs keep the current behavior.
- Constraints (budget, performance, compatibility): `Invoke-ParallelAdmission.ps1` is at the 700-line advisory tier, so no logic is added there; new logic stays in `BlastRadiusAccess.psm1` or a new module below 500 logical lines. Pinned wording tokens listed under Data / API / Config Impact stay intact. Tests build plan text in memory without temporary files.
- External dependencies (services, libraries, releases): none.

## Data / API / Config Impact

- User-facing or API changes: plans may carry an optional `## Write Set` section; planners are directed to use it to declare read-only citations.
- Data or migration considerations: none; existing plans are unaffected.
- Logging/telemetry updates (if any): none.
- Compatibility notes (CLI flags, config schemas, versioning): `access-paths` arguments and output shape are unchanged. Pinned wording tokens that must remain intact:
  - `derive read_paths with access-paths` and `with a one-line rationale per path` (parallel-plan skill and parallel-planner agent, and mirrors).
  - `never removes it from blast_radius.paths` (parallel-orchestration rule source, generated rule, and bundle copy).
  - `Hard classes are always edges` (pinned doctrine sentence).
  - `test-precedence`, `access-paths`, `precedence_not_justified` (`Invoke-ParallelAdmission.ps1` `.DESCRIPTION`).

## Test Strategy

Seeded from issue (dispositions):

- Mark citations as read or write in the plan contract: adopted as the plan-level `## Write Set` section.
- Compute conflict edges from write sets only: adopted for `read_paths` derivation; hard classes and the module term are deferred (R1, R2).
- Owner override of cohort assignment: not adopted (R3).

- Regression tests to add or update:
  - `tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.Tests.ps1`: a new `Describe` for the write-set branch with one case per rule branch; existing `Describe 'Read-only path derivation'` cases unchanged.
  - `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.PrecedenceGate.Tests.ps1`: one `access-paths` CLI case whose mocked plan text carries a `## Write Set`; `It 'access-paths returns derived read paths per item'` unchanged.
  - A reproduction test that feeds derived `read_paths` into `Get-BlastRadiusConflictEdge` under the committed weights.
  - Optional pinned token for the new write-set wording in `tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1`.
- Unit tests (Pester) for the fixed behavior and boundaries: see the acceptance criteria.
- Edge cases and negative scenarios: absent, empty, duplicated, and malformed sections; whitespace in an entry token; glob radius entry overlapping a literal write-set entry; literal radius path covered by a glob write-set entry; feature-folder glob; CRLF line endings.
- Error handling and logging verification: unreadable plan path still exits 1 with the existing prefix.
- Coverage impact and targets for changed lines/modules: changed lines in `BlastRadiusAccess.psm1` (and any new module) are covered; module line coverage meets the repository threshold, measured from `artifacts/pester/powershell-coverage.xml` against the `Phase 0 baseline`.
- Toolchain commands to run: PowerShell format (Invoke-Formatter), lint (PSScriptAnalyzer), Pester through `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <paths>`; pytest contract tests through the launcher with `env -u VIRTUAL_ENV`; `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check`.
- Manual validation steps (if required): none.

## Acceptance Criteria

Behavior:

- [x] A Pester case in a new write-set `Describe` of `tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.Tests.ps1` passes, asserting that a radius path cited only in the body of an `Update` task and absent from a well-formed `## Write Set` is returned by `Get-BlastRadiusReadOnlyPath` as read-only.
- [x] A Pester case passes asserting that a radius path cited only in plan prose outside every task window, and absent from a well-formed `## Write Set`, is returned as read-only.
- [x] A Pester case passes asserting that a radius path equal to a `## Write Set` entry is not returned as read-only.
- [x] A Pester case passes asserting that a glob radius entry overlapping a literal `## Write Set` entry, and a literal radius path covered by a glob `## Write Set` entry, are not returned as read-only.
- [x] A Pester case passes asserting that the item's feature-folder glob is never returned as read-only, even when it is absent from the `## Write Set`.
- [x] Pester cases pass asserting that an absent section, an empty section, a duplicated `## Write Set` heading, and an entry token containing whitespace each produce the same result as the title heuristic for the same plan text.
- [x] A Pester case passes asserting that a trailing parenthetical (`create`, `modify`, `delete`) on an entry does not change the decision, and that plan text with CRLF line endings is parsed the same as LF text.
- [x] A Pester case passes asserting that write-set output follows `RadiusPath` order without repeats.
- [x] Every existing case of `Describe 'Read-only path derivation'`, including `rejects a path named by an Update task`, passes without modification.
- [x] A new case in `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.PrecedenceGate.Tests.ps1` passes, asserting that `access-paths` returns write-set-derived `read_paths` for an item whose mocked plan text carries a `## Write Set`; the existing case `access-paths returns derived read paths per item` passes unchanged.
- [x] A reproduction test passes in which the issue's items each cite `config/poshqc-coverage.json`, `config/ci-docs-only-paths.json`, and `.claude/lib/docs/Invoke-DocsCommand.ps1` only in write-task bodies or prose and declare their own writes in a `## Write Set`: the cited files are derived read-only for every item, `Get-BlastRadiusConflictEdge` under the committed weights of `config/blast-radius.json` returns no edge among the items, and every item falls into the same cohort.
- [x] A test asserts that `blast_radius.paths` for a plan carrying a `## Write Set` is identical to the radius derived for the same plan without the section (the write set never narrows the radius).
- [x] The unreadable-plan-path case of `access-paths` still exits 1 with the `parallel admission failed: ` prefix, and no new rejection code is introduced.

Documentation surfaces:

- [x] `.claude/skills/parallel-plan/SKILL.md` `### Planner procedure` states that `access-paths` derives `read_paths` from the plan's `## Write Set` when present, that declaring read citations through the write set is the sanctioned mechanism, and that the radius is not narrowed; the tokens `derive read_paths with access-paths` and `with a one-line rationale per path` remain present.
- [x] `.claude/agents/parallel-planner.md` states the same write-set mechanism while retaining the statement that the configured tolerance is the only sanctioned relaxation of an edge and that a radius is never hand-narrowed.
- [x] `.claude/skills/parallel-add/SKILL.md` wording on `read_paths` derivation is consistent with the write-set mechanism.
- [x] `scripts/harness-generation/sources/rules/parallel-orchestration.md` (`**Soft-overlap handling.**`) describes write-set derivation of `read_paths`, keeps the token `never removes it from blast_radius.paths`, and `.claude/rules/parallel-orchestration.md` and its bundle copy are produced by `scripts/harness-generation/Invoke-HarnessGeneration.ps1`, not by hand edits.
- [x] `.claude/skills/atomic-plan-contract/SKILL.md`, `.agents/skills/atomic-plan-contract/SKILL.md`, `extensions/drm-harness/resources/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md`, and `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/atomic-plan-contract/SKILL.md` each define the optional `## Write Set` section under `## Canonical Plan Format`, including the entry format, the well-formedness rule, and the fallback behavior.
- [x] `.dev/templates/feature/plan.yyyy-MM-ddTHH-mm.md`, `.dev/templates/bug/plan.yyyy-MM-ddTHH-mm.md`, `.dev/templates/refactor/plan.yyyy-MM-ddTHH-mm.md`, and their copies under `extensions/drm-harness/resources/feature-templates/` each carry a `## Write Set` section placeholder.
- [x] Residuals R1, R2, and R3 are recorded as follow-up candidates (non-goals) in the feature's review or PR description.

Mirror parity and regression:

- [x] `extensions/drm-harness/resources/claude-customizations/.claude/lib/blast-radius/BlastRadiusAccess.psm1` (and any new blast-radius module with its `pack-manifests/core.json` entry) is byte-identical to its source, and `test_push_down_claude_resource_contracts.py` and `test_push_down_claude_pack_manifest_completeness.py` pass (plus `test_push_down_pack_manifest_dependency_closure.py` when a new module is added).
- [x] The bundle copies of `parallel-plan`, `parallel-add`, `parallel-planner`, and the `atomic-plan-contract` skills match their sources, and `test_push_down_codex_and_agents_resource_contracts.py` and `test_push_down_codex_and_agents_pack_manifest_completeness.py` pass.
- [x] `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` reports no drift, and `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` passes.
- [x] `tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1`, `planning-contract-wording.Tests.ps1`, `test-cadence-wording.Tests.ps1`, `runtime-tier-wording.Tests.ps1`, and `parallel-gate-wording.Tests.ps1` pass, and the pinned sentence `Hard classes are always edges` is unchanged.
- [x] The plan-template suites `tests/scripts/dev_tools/test_new_active_feature_folder_part2.py` and `tests/scripts/dev_tools/test_single_pass_preflight_contracts.py`, together with `test_claude_rules_frontmatter.py` and `test_push_down_issue_824_follow_ups.py`, pass.
- [x] No change is made to `Get-BlastRadius`, `Get-WriteIntentPlanPath`, `Get-BlastRadiusConflictEdge`, `Get-BlastRadiusPairDecision`, `.claude/lib/bash/compute-cohorts.sh`, or `scripts/dev_tools/_blast_radius_scheduling.py`, and no logic is added to `.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1`.
- [x] Changed lines in `BlastRadiusAccess.psm1` (and any new module) are covered, and its line coverage meets the repository threshold against the `Phase 0 baseline`.
- [ ] Full toolchain pass completed for every language in scope (format, lint, type-check where applicable, tests) in one clean pass.

## Risks & Mitigations

- Technical or operational risks:
  - A reviewer may read the write set as radius narrowing.
  - A wrong write set (a written path omitted) marks a written path read-only.
  - Mirror drift across the bundle copies and the generated rule.
  - Coverage loss from new parser branches.
- Mitigations and rollbacks:
  - The radius-identity test and the retained `never removes it from blast_radius.paths` wording.
  - Drift detection already reports an observed write to a read-declared path as an escape.
  - One mirror task per surface, the generator run, and the push-down contract tests in the final QA loop.
  - One Pester case per branch. Rollback is a revert; plans without the section are unaffected.

## Rollout & Follow-up

- Release/rollout steps: merge to `main`; destinations receive the change through push-down and the next extension release.
- Post-fix monitoring or clean-up tasks: open follow-up issues for R1 (hard shared-surface classes ignore `read_paths`), R2 (module term ignores access), and R3 (owner cohort override) if the owner wants them pursued.
- Links: issue #1288; prior work #1164 (PR #1172); research `.dev/active/1288-blast-radius-counts-read-only-citations/research/research.2026-12-31T00-34.md`.
