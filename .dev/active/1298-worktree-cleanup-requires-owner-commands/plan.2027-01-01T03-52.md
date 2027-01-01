# 2026-12-10-worktree-cleanup-requires-owner-commands (Plan)

- **Issue:** #1298
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01T03-52
- **Status:** Ready for preflight
- **Version:** 1.0. This plan supersedes `plan.2026-12-30T20-22.md` in the same folder, which was written against an earlier spec and stays unchanged.
- **Work Mode:** full-bug; `spec.md` version 0.3 in this folder is the only requirements source. Its 43 acceptance criteria are cited as AC-1 to AC-43 in document order.
- **Runtime tiers:** pester=CURRENT, pytest=CURRENT, bats=CURRENT (`evidence/baseline/test-cadence-tier.2027-01-01T08-41.md`).

**Conventions.** `<FEATURE>` is `.dev/active/1298-worktree-cleanup-requires-owner-commands`. `SCRATCH` resolves to `<session scratchpad>/issue-1298/`; evidence records the token, never a host path. Tool routes, launchers, hook context, and command-text restrictions are owned by `.claude/skills/execution-environment/SKILL.md`. Every evidence file carries `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`. Each task ends with a task check in `<FEATURE>/evidence/other/task-check.P<N>-T<M>.<timestamp>.md`. The bats launcher suite takes no file selection, so a check or gate that selects a bats file runs the whole bats suite. "Claude bundle" means the same relative path under `extensions/drm-harness/resources/claude-customizations/`, and a copy is byte-identical. The inventory below holds the exact fixtures and expected values; a task is complete only when every inventory row that names it has its test.

**Suite keys used in the inventory.** All hook suites are under `tests/scripts/claude-hooks/`.
- SHARED `hook-planner-worktree-removal.Tests.ps1`; PAR `hook-planner-worktree-removal-parallel.Tests.ps1`; PLAIN `hook-planner-worktree-removal-parallel.PlainCommand.Tests.ps1`; ADAPT `enforce-worktree-removal-gate-planner.Parallel.Tests.ps1`.
- SPURE `hook-standalone-worktree-removal.Tests.ps1`; SADAPT `enforce-worktree-removal-gate-standalone.Tests.ps1`.
- GATE-PW, GATE-ST, and GATE-LP: both `enforce-parallel-worktree-removal-gate.<X>.Tests.ps1` and `enforce-epic-worktree-removal-gate.<X>.Tests.ps1`, where X is `PlannerWorktree`, `Standalone`, and `LongPaths`; the named row exists in each of the two files.
- LOCK, LAUNCH, and LMAN: `AgentWorktreeLock.Tests.ps1`, `Invoke-AgentWorktreeUnlock.Tests.ps1`, and `WorktreeLock.Manifest.Tests.ps1` under `tests/scripts/claude-lib/worktree-lock/`.
- BATS `tests/shell/test_cleanup_worktrees_longpaths.bats`; TEXT `tests/scripts/claude-runtime/worktree-cleanup-skill-text-contract.Tests.ps1`; CLOSING `tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1`; PYTOL `tests/scripts/dev_tools/test_parallel_planner_state_planner_worktrees_tolerated.py`.

**Design decisions beyond the spec.**
- D1. Candidates are still read by one call of `Get-PlannerWorktreeCheckpointText`. The seam gains an optional `-AdditionalRelativePath` (string array, default empty) and each returned object gains `RelativePath`; an object without it belongs to `artifacts/orchestration/epic-planner-state.json`. Existing once-only call assertions therefore hold. The U6 read is a separate call under the U4 and U5 guard, and `$null` read entries are skipped.
- D2. `Get-StandaloneWorktreeCheckpointText` is a script-level seam that each gate suite mocks by name, because a module-scoped mock does not intercept it. It reads only through `Get-WorktreeRunCheckpointText`, as the planner seam does, and its file holds no `Get-Content`, `ReadAllText`, or `ReadAllLines` text. A direct read would place it in the census of `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`, which then fails the unedited Diagnostics suite.
- D3. The shared pure file absorbs U6, `Label`, and `BranchRef` inline, stays at or below 500 logical lines, and is not split.
- D4. Epic-plan text changes only on the `replace` side of `scripts/harness-generation/sources/skills/epic-plan.substitutions.json`; the `.agents` source and both Codex bundle skill copies do not change.

## Pre-Mortem

- Review checklists: [P4-T4] walks the three review templates against the branch diff; invariants I1 to I10 each have inventory rows.
- Coverage: [P0-T2] records the baselines; [P4-T2] holds each of the five new PowerShell files at or above 85% line coverage, and [P4-T3] compares edited files.
- Mirror parity: every copy is made in the task that edits its source; the shared pure file has four identical copies; generated files change only through [P3-T4]. No fact of the execution-environment brief changes, so its four copies are not edited.
- File size: the two gate files and the shared pure file stay at or below their suite-pinned 500-line bound; every other code, test, and script file stays below 700 logical lines ([P4-T3]).
- Test isolation: suites use seams and mocks, create no file, and read no `artifacts/`; [P2-T5] adds a meta row for the standalone seam; [P4-T3] runs the leak scan. Each gate uses one `Invoke-PoshQCParallelTest` run and one `pytest -n auto` run, each re-run only after a fix; Jest is not applicable because no TypeScript changes.
- CI-only behavior: fixtures use `/synthetic-worktrees/<name>` roots; drive-letter and UNC rows compare strings only. Integration and golden lanes run in CI only.
- Evidence: all evidence is under `<FEATURE>/evidence/<kind>/`; removal of over-long paths on Windows is recorded as not verified ([P4-T3]).

## Size Justification

The plan keeps to 20 tasks but exceeds 250 lines because the spec fixes four defects with 43 acceptance criteria, each testable rule has its own inventory row, and the write set must list every mirror copy. Earlier preflight rounds failed on untested rules, so rows are kept rather than merged.

### Phase 0 — Baseline Capture

- [x] [P0-T1] Capture static baselines, one artifact per language under `<FEATURE>/evidence/baseline/`: `powershell-static.<timestamp>.md` (format and analyze over `.claude/hooks/` and `tests/scripts/claude-hooks/`), `shell-static.<timestamp>.md` (shfmt and shellcheck on `cleanup_worktrees_actions_lib.sh`), `python-static.<timestamp>.md` (black check, ruff, pyright), and `scope-baseline.<timestamp>.md` (merge base of `origin/main` and `HEAD`, logical line counts of the files to be edited, and the `Invoke-HarnessGeneration.ps1 -Check` result).
- [ ] [P0-T2] Capture test baselines under `<FEATURE>/evidence/baseline/`: run `Invoke-TestCadence.ps1 baseline` for pester and pytest and record `ci-baseline.pester.<timestamp>.md` and `ci-baseline.pytest.<timestamp>.md`. A `ci-merge-base` result is the baseline. A `local-fallback` result requires one local full run with coverage of that suite, with the reason code recorded. Run bats once locally and record `bats-baseline.<timestamp>.md`. Each artifact records pass and fail counts, elapsed seconds, and, where the suite measures it, repo-wide and per-file coverage.

### Phase 1 — Regression Tests That Must Fail First

- [ ] [P1-T1] [expect-fail] Add the fail-before rows and record the evidence. (a) In both GATE-PW suites add `Context 'parallel planner rows (issue #1298)'` with the two allow rows R-090 and R-091; the planner seam mock returns the parallel checkpoint only when that path is requested. (b) Create both GATE-ST suites with the allow row R-170; seams that do not exist yet are mocked only when the command exists, and the suites register the epic-state baseline mocks and probe as the existing GATE-PW suites do. (c) Create `tests/shell/test_cleanup_worktrees_longpaths.bats` with R-250 to R-252, using `tests/fixtures/cleanup_worktrees/stub-bin/git`. Record each failing row with its observed deny text or argv in `<FEATURE>/evidence/regression-testing/fail-before.<timestamp>.md`. Record the absence of any lock helper in `fail-before-exception.<timestamp>.md` beside it, with `WhyFailingRunImpossible:`. Existing rows of the edited suites are unchanged (AC-42).
- [ ] [P1-T2] [phase-gate] Run the phase gate and write `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`. The only accepted failures, listed by name, are the [P1-T1] rows R-090, R-091, R-170 (each in both gate suites), and R-250 to R-252.

### Phase 2 — Removal Gates (Defects A and C)

- [ ] [P2-T1] Edit `.claude/hooks/hook-planner-worktree-removal.ps1` (D3): `Get-PlannerWorktreeRemovalDecision` gains U6 after U5 and the `Label` fact; `Get-PlannerWorktreeGitFactArgument` gains `BranchRef`. Copy it to `.codex/hooks/` and both bundles. Add the SHARED rows. Unchanged and passing: every existing row of that suite, and under `tests/scripts/codex-hooks/` `legacy-codex-hook-contracts.Tests.ps1`, `cross-tree-helper-identity.Tests.ps1`, and the `enforce-epic-worktree-removal-gate-*.Tests.ps1` suites.
- [ ] [P2-T2] Create `.claude/hooks/hook-planner-worktree-removal-parallel.ps1` with the four functions of the spec; copy it to the Claude bundle and add its entry to `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json`. Create the PAR and PLAIN suites and PYTOL, which uses `build_valid_planner_state`. Unchanged and passing: the push-down, pack-manifest, and `test_validate_parallel_planner_state*` suites under `tests/scripts/dev_tools/`.
- [ ] [P2-T3] Edit `.claude/hooks/enforce-worktree-removal-gate-planner.ps1` per the spec's adapter section and D1: one candidate set, detached matching, plain-command refusal, `item_branch` refusal, parallel facts, U6, guarded dot-source, and a corrected `.DESCRIPTION`. Copy it to the Claude bundle. Create the ADAPT suite. `tests/scripts/claude-hooks/enforce-worktree-removal-gate-planner.Tests.ps1` is unchanged: its mocks return objects without `RelativePath`, and the seam keeps one call site per module read. R-090 and R-091 stay expected failures until [P2-T6] passes the command text, and R-170 until the same task.
- [ ] [P2-T4] Create `.claude/hooks/hook-standalone-worktree-removal.ps1` with the six functions of the spec; copy it to the Claude bundle and add its `core.json` entry. Create the SPURE suite, including the parity block against `.claude/hooks/enforce-epic-merge-gate-green-ci.ps1`.
- [ ] [P2-T5] Create `.claude/hooks/enforce-worktree-removal-gate-standalone.ps1` with the three seams and two decision functions; dot-source it, guarded, from `.claude/hooks/enforce-worktree-removal-gate-planner.ps1`; copy both to the Claude bundle and add the `core.json` entry. Create the SADAPT suite. Add a standalone seam mock returning `$null` beside the planner seam mock in `tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1`, and on the same physical line as the planner mock in these suites, with no assertion change: `CleanupWorktreeManifestGateMatrix`, `hook-command-parser.AcceptanceCases`, `enforce-epic-worktree-removal-gate.{RelativeRecord,TriggerScoping,WorktreeResolution}`, and `enforce-parallel-worktree-removal-gate.{EpicAuthorization,RelativeRecord,Tests,TriggerScoping,WorktreeResolution}`. `enforce-epic-worktree-removal-gate.Diagnostics.Tests.ps1` is not edited (AC-34): its target is the absent synthetic path `/wt/item-a`, so the real seam returns `$null`, and the meta row R-160 exempts it by name with that reason.
- [ ] [P2-T6] Wire `.claude/hooks/enforce-parallel-worktree-removal-gate.ps1` and `.claude/hooks/enforce-epic-worktree-removal-gate.ps1`: optional `CommandText` on each target-denial function (sharing an existing parameter line), the caller passing the payload's command text, the one call replacement, and the `.DESCRIPTION` correction; each file stays at or below 500 lines. Copy both to the Claude bundle. Complete the GATE-PW and GATE-ST suites and create the GATE-LP suites. Every new suite also mocks `Get-PlannerWorktreeCheckpointText`, which the existing planner meta row requires, and every new suite that loads a gate registers the epic-state baseline, which the discovery guard requires. Unchanged and passing: `enforce-gate-suites.EpicStateIsolation.Discovery`, `enforce-epic-worktree-removal-gate.Diagnostics`, `session-root-reads-850.Constraints`, `hook-dependency-failure.Claude`, `hook-command-invocation.Issue824Regression`, and `PreToolUseDispatch.Parity` under `tests/scripts/claude-hooks/`; `planner-worktree-removal-contract`, `hook-dependency-guard-completeness`, and `enforcement-hooks-no-python-invocation` under `tests/scripts/claude-runtime/`; and all other rows of the existing gate suites.
- [ ] [P2-T7] [phase-gate] Run the phase gate and write `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md`. The [P1-T1] gate rows R-090, R-091, and R-170 now pass. No task of this phase selects a bats file; if bats is run, R-250 to R-252 are the only accepted failures.

### Phase 3 — Lock Helper, Long Paths, and Text (Defects B and D)

- [ ] [P3-T1] Create `.claude/lib/worktree-lock/AgentWorktreeLock.psm1` and `.claude/lib/worktree-lock/Invoke-AgentWorktreeUnlock.ps1` per the spec's B section; copy both to the Claude bundle and add their `core.json` entries. Add one entry to `quality-tiers.yml` for `.claude/lib/worktree-lock` at tier T3 with a rationale, in the form of the `.claude/lib/worktree-resolution` entry. After the new files are in the git index, run `python -m scripts.dev_tools.check_quality_tiers` through Poetry, because it reads tracked files only; it exits 0, and the task check records the result. Create the LOCK, LAUNCH, and LMAN suites, following `tests/scripts/claude-lib/agent-memory/Invoke-AgentMemoryCommitCheck.Tests.ps1` and `tests/scripts/claude-lib/worktree-resolution/WorktreeResolution.Manifest.Tests.ps1`. `tests/scripts/claude-lib/ClaudeLibModuleConvention.Tests.ps1` is unchanged and passes. Unchanged and passing under `tests/scripts/dev_tools/`: `test_quality_tiers_contract_classification.py`, whose 25-row `SPEC_TIER_ASSIGNMENTS` is a fixed subset and whose committed-tree tests accept a further T3 entry with an existing folder; and `test_check_quality_tiers.py` and `test_quality_tiers_contract.py`, which use in-memory manifests. No test pins the total number of entries.
- [ ] [P3-T2] In `.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_actions_lib.sh` use `cleanup_wt_git -c core.longpaths=true worktree remove "$path"` in `remove_worktree_safe` and `cleanup_consolidation_on_abort`; copy it to the Claude bundle. R-250 to R-252 now pass. Every existing `tests/shell/test_cleanup_worktrees_*.bats` suite is unchanged, because the assertions match the `worktree remove` text that follows the option; `tests/shell/parallel_abandon*.bats` is unaffected.
- [ ] [P3-T3] Edit the texts and copy each to the Claude bundle: `.claude/skills/parallel-plan/SKILL.md` and `.claude/agents/parallel-planner.md` (recording duty); `.claude/skills/parallel-orchestrate/SKILL.md` and `.claude/agents/parallel-orchestrator.md` (`### Run Closing` substeps 1, 4, 5, and the skill's `**Worktree removal gate.**` paragraph); `.claude/skills/orchestrate/SKILL.md` (new step 8 of `## Step S9 — CI Green Gate`; the text from "CI-dependent acceptance criteria:" through the DONE sentence stays byte-identical); `.claude/skills/cleanup-merged-worktrees/SKILL.md` (D form). No `tools` or `allowed-tools` list changes. Create the TEXT suite. In CLOSING, replace the RC2 and RA3 tokens `git worktree unlock`, `git worktree remove`, and `cleanup-merged-worktrees`, because that text leaves the section, and record this reason in the test. Unchanged and passing: `tests/scripts/dev_tools/test_parallel_planner_no_scratch_worktree_contracts.py` (every pinned fragment is kept); `parallel-coordinator-event-loop-skill-contract`, `child-ci-opt-out-skill-contract`, `fast-mode-skill-contract`, `regeneration-path-skill-contract`, `agent-memory-skill-contract`, `runtime-tier-wording`, `runtime-tier-ledger`, `push-down-privacy-wording`, `task-trial-skill-contract`, and `risk-scaled-route-contract` under `tests/scripts/claude-runtime/`; `tests/scripts/claude-hooks/cleanup-merged-worktrees.SkillText.Tests.ps1`; and under `tests/scripts/dev_tools/` `test_ci_gate_epic_child_contracts.py`, `test_ci_gate_all_checks_contracts.py`, `test_completion_gate_documentation_contracts.py`, `test_parallel_orchestrator_surface_contracts.py`, and `test_parallel_orchestrator_permission_contracts.py`. The last suite requires a persona `Bash` grant for every command span of the parallel-orchestrate skill, and no grant may be added, so that skill names the helper by its script path and parameters and carries no span or fenced line that begins with `pwsh` for it.
- [ ] [P3-T4] Edit the `replace` text of the removal step in `scripts/harness-generation/sources/skills/epic-plan.substitutions.json` and the `## Enforcement` text of `scripts/harness-generation/sources/rules/parallel-orchestration.md`; run `scripts/harness-generation/Invoke-HarnessGeneration.ps1` once; `-Check` then reports no drift. Add the TEXT rows for the generated files. The regenerated files are `.claude/skills/epic-plan/SKILL.md`, `.claude/rules/parallel-orchestration.md`, and their Claude bundle copies. No Codex or Copilot output changes, so no manual Codex bundle copy is needed. Unchanged and passing: `tests/scripts/claude-runtime/planner-worktree-removal-contract.Tests.ps1`, `tests/scripts/claude-runtime/epic-plan-fan-in-skill-contract.Tests.ps1` (the record order of `## Preparation Worktree Records` and the fan-in text of issue #1331 are kept), `tests/scripts/dev_tools/test_epic_skill_script_citations_shipped.py` (the cited helper is in `core.json` since [P3-T1]), and `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`.
- [ ] [P3-T5] [phase-gate] Run the phase gate with no expected failures and write `<FEATURE>/evidence/qa-gates/phase-gate.P3.<timestamp>.md`.

### Phase 4 — Final QA

- [ ] [P4-T1] Run the final static stages and write one artifact per language under `<FEATURE>/evidence/qa-gates/`: `final-qc-powershell-static.<timestamp>.md`, `final-qc-shell-static.<timestamp>.md`, and `final-qc-python-static.<timestamp>.md`. Each lists every step's command, exit code, and finding count, with zero findings and no rewritten file; a rewrite restarts the loop (AC-43).
- [ ] [P4-T2] Run the three full local test gates, with coverage for pester and pytest, and write `pester-final.<timestamp>.md`, `pytest-final.<timestamp>.md`, and `bats-final.<timestamp>.md` under `<FEATURE>/evidence/qa-gates/`. Each records `Pass type:`, `Tier:`, `Restart reason:`, `Trigger files:`, and `Duration seconds:`. Acceptance: zero failures, repo-wide thresholds met, and at least 85% line coverage for each of the five new PowerShell production files (AC-35, AC-40, AC-43).
- [ ] [P4-T3] Compare and check, writing under `<FEATURE>/evidence/`: `qa-gates/coverage-comparison.<timestamp>.md` (new failures and per-file drops are judged here only against a local baseline; for a `ci-merge-base` baseline it records that S9 compares CI with CI; changed lines of the four edited PowerShell hook files are covered); `qa-gates/contract-checks.<timestamp>.md` (`-Check`, file-size check, four-copy identity, `Invoke-PoshQCLeakScan`, `python -m scripts.dev_tools.check_quality_tiers` with exit 0 once every new file is in the git index, and the branch diff from the merge base of `origin/main` and `HEAD`, with `git status --porcelain` to show untracked files, proving AC-18, AC-27, and AC-41); and `other/nonblocking-validations.<timestamp>.md` (the live observations of R-310 to R-312, each recorded as performed or as a non-blocking deviation).
- [ ] [P4-T4] Self-review: resolve the templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, walk them against the branch diff from the merge base, and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` with one PASS, FAIL, or N/A row per item, including `Superseded statements` and `Multi-runtime edge values`. A FAIL is fixed and the QA loop is re-run before the file is rewritten.

## Requirement Test Inventory

<!-- Shared pure file: AC-3 and invariants I4, I5, I8 -->
- R-001 | U6 true with U1 to U5 false refuses IN_USE with detail `U6 a live parallel-orchestrator checkpoint records the worktree of branch '<Branch>' on an unfinished item` (AC-3) | P2-T1 | TEST: SHARED `refuses IN_USE with the U6 detail`
- R-002 | U6 is evaluated after U5: with both true the detail is the U5 detail | P2-T1 | TEST: SHARED `reports U5 before U6`
- R-003 | U6 is evaluated before the status check: with U6 true and no status fact the outcome is Refuse, not Pending | P2-T1 | TEST: SHARED `refuses U6 before requesting Status`
- R-004 | Label `detached worktree '.claude/worktrees/plan-a'` replaces the branch text in the NOT_ELIGIBLE, DIRTY, and NOT_PUSHED details | P2-T1 | TEST: SHARED `uses Label in the <Code> detail`
- R-005 | Label replaces the branch text in each of the U1 to U6 details | P2-T1 | TEST: SHARED `uses Label in the <Condition> in-use detail`
- R-006 | Listing exit 128 with Label gives exactly `detached worktree '.claude/worktrees/plan-a': git worktree list exited 128` | P2-T1 | TEST: SHARED `labels the worktree list GIT_FAILED detail`
- R-007 | MatchCount 2 and BranchRootCount 1 with Label gives `detached worktree '.claude/worktrees/plan-a' is ambiguous: 2 matching planner records, 1 live roots with it checked out` | P2-T1 | TEST: SHARED `labels the AMBIGUOUS detail`
- R-008 | Status exit 128 with Label gives the label followed by `: git status exited 128` | P2-T1 | TEST: SHARED `labels the git status GIT_FAILED detail`
- R-009 | HEAD exit 128 with Label gives the label followed by `: git rev-parse --verify HEAD exited 128` | P2-T1 | TEST: SHARED `labels the rev-parse GIT_FAILED detail`
- R-010 | Integration ancestry exit 128 with Label gives the label followed by `: git merge-base --is-ancestor against the integration ref exited 128` | P2-T1 | TEST: SHARED `labels the integration-ref ancestry GIT_FAILED detail`
- R-011 | Integration ancestry exit 1 then branch ancestry exit 128 with Label gives the label followed by `: git merge-base --is-ancestor against the branch ref exited 128` | P2-T1 | TEST: SHARED `labels the branch-ref ancestry GIT_FAILED detail`
- R-012 | No labeled detail of R-004 to R-011 contains the text `branch '` | P2-T1 | TEST: SHARED `labeled details carry no branch text`
- R-013 | A blank Label falls back to `branch '<Branch>'` | P2-T1 | TEST: SHARED `falls back to the branch label for a blank Label`
- R-014 | BranchRef `main` makes the BranchAncestor ref `refs/remotes/origin/main` | P2-T1 | TEST: SHARED `uses BranchRef in the BranchAncestor arguments`
- R-015 | A blank or absent BranchRef keeps `refs/remotes/origin/<Branch>` | P2-T1 | TEST: SHARED `falls back to Branch for a blank BranchRef`
- R-016 | With no U6, Label, or BranchRef fact, every outcome, code, and detail equals the current text (I4) | P2-T1 | TEST: SHARED existing rows unchanged, and `keeps every detail without Label`
- R-017 | The shared file holds only function definitions and does no I/O (I8) | P2-T1 | TEST: SHARED existing `purity (AST)` context
- R-018 | The shared file has four byte-identical copies within the 500-line bound (AC-36) | P2-T1 | TEST: `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1` `keeps hook-planner-worktree-removal.ps1 byte-identical across the four copies (issue #1161)`
- R-019 | The Codex adapter text contains none of `hook-planner-worktree-removal-parallel`, `parallel-planner-state.json`, `U6`, `Label`, `BranchRef` (I5) | P2-T3 | TEST: ADAPT `leaves the Codex adapter unchanged`
<!-- Parallel pure file: AC-1, AC-2, AC-4, AC-11 -->
- R-020 | A named record gives Branch, Record, Detached false, and Source `parallel` (AC-1) | P2-T2 | TEST: PAR `emits a named candidate`
- R-021 | A record with `branch` null and safe `path` gives Branch `$null`, Detached true, Source `parallel` | P2-T2 | TEST: PAR `emits a detached candidate`
- R-022 | A named record without `path` is still a candidate | P2-T2 | TEST: PAR `emits a named candidate without path`
- R-023 | A detached record without `path` is inert | P2-T2 | TEST: PAR `ignores a detached record without path`
- R-024 | A detached record with path `/abs/plan`, `C:/plan`, `a\b`, `a//b`, `./plan`, `a/../b`, `''`, or a number is inert, one case each | P2-T2 | TEST: PAR `ignores a detached record with unsafe path <Path>`
- R-025 | A string entry and a `$null` entry are inert | P2-T2 | TEST: PAR `ignores a non-object entry`
- R-026 | An entry whose `branch` is `''`, `5`, `true`, or absent is inert | P2-T2 | TEST: PAR `ignores an entry with branch <Case>`
- R-027 | Absent or non-list `planner_worktrees`, a non-object root, unparseable text, and blank text give no candidate and no error | P2-T2 | TEST: PAR `yields no candidate for <Case>`
- R-028 | IntegrationBranch is the valid `item_branch`, and `''` when it is absent or invalid | P2-T2 | TEST: PAR `derives IntegrationBranch for <Case>`
- R-029 | ItemBranchValid is false only when `item_branch` is present and invalid, including a present null | P2-T2 | TEST: PAR `derives ItemBranchValid for <Case>`
- R-030 | `item_branch` accepts `feature/item-a`, `release/1.2_rc-1`, and `A` (AC-2) | P2-T2 | TEST: PAR `accepts item_branch <Value>`
- R-031 | `item_branch` rejects `''`, `-item`, `.item`, `/item`, `_item`, and `item a` by pattern | P2-T2 | TEST: PAR `rejects item_branch <Value> by pattern`
- R-032 | `item_branch` rejects `a..b`, `a//b`, and `a@{b` | P2-T2 | TEST: PAR `rejects item_branch <Value> by content`
- R-033 | `item_branch` rejects the endings in `item/`, `item.`, and `item.lock` | P2-T2 | TEST: PAR `rejects item_branch <Value> by ending`
- R-034 | `item_branch` rejects a trailing newline, the Kelvin sign U+212A, `5`, and `$null` | P2-T2 | TEST: PAR `rejects item_branch case <Name>`
- R-035 | U6 fact is true for an unfinished item whose `worktree_path` matches the target, with `merge_status` absent and with `ci_green` (AC-4) | P2-T2 | TEST: PAR `U6 is true for a path match with merge_status <Case>`
- R-036 | U6 fact is true when `branch_name` ordinally equals a named record's branch | P2-T2 | TEST: PAR `U6 is true for a branch_name match`
- R-037 | U6 fact is false for `branch_name` differing only in case | P2-T2 | TEST: PAR `U6 compares branch_name ordinally`
- R-038 | U6 fact is false for a detached record (blank branch) even when an item has a blank `branch_name` | P2-T2 | TEST: PAR `U6 never matches a detached record by branch_name`
- R-039 | U6 fact is false for `merge_status` `merged` and `worktree_removed` | P2-T2 | TEST: PAR `U6 is false for merge_status <Value>`
- R-040 | U6 fact is false for `state` `withdrawn` and true for `Withdrawn` | P2-T2 | TEST: PAR `U6 treats state <Value> as <Expected>`
- R-041 | U6 fact is false for an absent `route_id`, `epic`, and `Parallel` | P2-T2 | TEST: PAR `U6 is false for route_id <Value>`
- R-042 | U6 fact is false for an unparseable checkpoint, a non-object root, absent `items`, and a non-object item | P2-T2 | TEST: PAR `U6 is false for <Case>`
- R-043 | A relative `worktree_path` matches through the main root in BaseRoot | P2-T2 | TEST: PAR `U6 matches a relative path at the main root`
- R-044 | A relative `worktree_path` matches through the checkpoint root in BaseRoot, and not when BaseRoot omits it | P2-T2 | TEST: PAR `U6 matches a relative path only through the supplied checkpoint root`
- R-045 | The parallel pure file holds only functions, does no I/O, and starts no `gh` (I7, I8) | P2-T2 | TEST: PAR `purity (AST)` context and `starts no gh`
- R-046 | The help text of the parallel pure file contains `policy-level control` (I9) | P2-T2 | TEST: PAR `discloses the policy-level control`
- R-047 | The Python validator returns the same errors with and without `planner_worktrees`, for a named record, a detached record, and both, on a valid and on an invalid state (AC-11) | P2-T2 | TEST: PYTOL `test_planner_worktrees_key_does_not_change_errors`
<!-- Plain command: AC-28 -->
- R-050 | Plain is true for `git worktree remove` with an unquoted word, a double-quoted path with a space, and a single-quoted path with a space (AC-28) | P2-T2 | TEST: PLAIN `accepts the <Form> argument form`
- R-051 | Plain is true with `-C <arg>` alone in each of the three argument forms | P2-T2 | TEST: PLAIN `accepts -C with the <Form> form`
- R-052 | Plain is true with `-c core.longpaths=true` alone, with `-C` before it, with `-C` after it, and with both repeated | P2-T2 | TEST: PLAIN `accepts global options <Case>`
- R-053 | Separators may be tabs or several spaces; a non-breaking space or vertical tab is rejected | P2-T2 | TEST: PLAIN `handles separator <Case>`
- R-054 | `--force`, `-f`, `--force --force`, `-ff`, and `--forc` are rejected before the path and after it | P2-T2 | TEST: PLAIN `rejects force flag <Flag> <Position> the path`
- R-055 | An argument starting with `-` is rejected unquoted, double-quoted, and single-quoted, for remove and for `-C`; `--` is rejected | P2-T2 | TEST: PLAIN `rejects a leading hyphen in <Case>`
- R-056 | A second operand is rejected | P2-T2 | TEST: PLAIN `rejects a second operand`
- R-057 | A command chained with a semicolon, `&&`, a pipe character, `&`, or a line break is rejected | P2-T2 | TEST: PLAIN `rejects chaining by <Operator>`
- R-058 | Leading space, leading text, trailing space, trailing text, trailing LF, and trailing CR LF are rejected | P2-T2 | TEST: PLAIN `rejects surrounding text <Case>`
- R-059 | `-c core.longpaths=false`, `-c core.longpaths`, `-c user.name=x`, and `-c "core.longpaths=true"` are rejected | P2-T2 | TEST: PLAIN `rejects config option <Case>`
- R-060 | Another global option (`--git-dir=x`), a path-qualified git, `git.exe`, and an environment prefix `A=b git` are rejected | P2-T2 | TEST: PLAIN `rejects invocation <Case>`
- R-061 | `Git`, `WORKTREE`, `Remove`, and `-c CORE.LONGPATHS=TRUE` are rejected | P2-T2 | TEST: PLAIN `is case-sensitive for <Case>`
- R-062 | In a double-quoted argument each of an inner quote, `$`, backtick, LF, and CR is rejected | P2-T2 | TEST: PLAIN `rejects <Character> in a double-quoted argument`
- R-063 | In a single-quoted argument each of an inner single quote, LF, and CR is rejected | P2-T2 | TEST: PLAIN `rejects <Character> in a single-quoted argument`
- R-064 | In an unquoted argument each excluded character of the spec list is rejected, one case each: double quote, single quote, `$`, backtick, backslash, semicolon, `&`, pipe, `<`, `>`, both parentheses, both braces, both brackets, `*`, `?`, `~` | P2-T2 | TEST: PLAIN `rejects <Character> in an unquoted argument`
- R-065 | An empty quoted argument in both quote forms and a missing argument are rejected | P2-T2 | TEST: PLAIN `rejects an empty argument <Case>`
- R-066 | `$null`, `''`, and whitespace-only text are rejected | P2-T2 | TEST: PLAIN `rejects missing text <Case>`
- R-067 | `git worktree add`, `git worktree prune`, and another command are rejected | P2-T2 | TEST: PLAIN `rejects command <Case>`
<!-- Planner adapter: AC-5, AC-6, AC-29 and the named and detached condition lists -->
- R-070 | A clean eligible named record allows through `refs/remotes/origin/<item_branch>` exit 0, with no second ancestry call (AC-5) | P2-T3 | TEST: ADAPT `allows a named record through item_branch`
- R-071 | A named record allows through `refs/remotes/origin/<branch>` when the item check exits 1, and without `item_branch` uses only the branch ref | P2-T3 | TEST: ADAPT `allows a named record through its branch for <Case>`
- R-072 | A clean detached record allows through the item branch ref | P2-T3 | TEST: ADAPT `allows a detached record through item_branch`
- R-073 | A detached record allows through `refs/remotes/origin/main` after item exit 1, and without `item_branch` uses only `main` | P2-T3 | TEST: ADAPT `allows a detached record through main for <Case>`
- R-074 | Exact git arguments in order: status, rev-parse, then ancestry with the item ref before the branch or main ref | P2-T3 | TEST: ADAPT `runs the target git checks in order for <Kind>`
- R-075 | A detached record with both ancestry checks at exit 1 refuses NOT_PUSHED with detail naming `detached worktree '.claude/worktrees/plan-a'` | P2-T3 | TEST: ADAPT `refuses NOT_PUSHED for a detached record`
- R-076 | A first ancestry check at exit 128 (pruned item ref) refuses GIT_FAILED and makes no second ancestry call, for named and detached | P2-T3 | TEST: ADAPT `does not fall through after an item ref error for <Kind>`
- R-077 | An untracked file in status refuses DIRTY; status or HEAD failure refuses GIT_FAILED | P2-T3 | TEST: ADAPT `refuses <Code> for a parallel record`
- R-078 | No candidate in either checkpoint returns NoRecord with zero git calls (AC-6) | P2-T3 | TEST: ADAPT `returns NoRecord without git when no candidate exists`
- R-079 | An epic and a parallel record naming one target refuse AMBIGUOUS (AC-6) | P2-T3 | TEST: ADAPT `refuses AMBIGUOUS across both checkpoints`
- R-080 | The same parallel record read beneath two live roots refuses AMBIGUOUS, for named and detached | P2-T3 | TEST: ADAPT `refuses AMBIGUOUS across live roots for <Kind>`
- R-081 | A named branch checked out at two roots, and a detached target root listed twice, refuse AMBIGUOUS | P2-T3 | TEST: ADAPT `refuses AMBIGUOUS for two listed roots of <Kind>`
- R-082 | A named record whose `path` is unsafe or names another worktree returns NoRecord | P2-T3 | TEST: ADAPT `returns NoRecord when the named path disagrees for <Case>`
- R-083 | A named branch checked out elsewhere, and a detached record whose target stanza has a `branch` line, return NoRecord | P2-T3 | TEST: ADAPT `returns NoRecord for stanza case <Case>`
- R-084 | Detached record at planner checkpoint root `/synthetic-worktrees/coord` whose path names the target only relative to that root, not to main root `/synthetic-worktrees/main`, returns NoRecord; the worktree listing is the only git call | P2-T3 | TEST: ADAPT `returns NoRecord when a detached path resolves only at the planner checkpoint root`
- R-085 | A listing failure with a named and a detached candidate names the branch and the recorded path in one detail; with epic candidates only the detail equals the current text | P2-T3 | TEST: ADAPT `names every candidate when the listing fails for <Case>`
- R-086 | One candidate-read call requests the epic path and passes the parallel path as additional; each object carries RelativePath, and `$null` entries are skipped (D1) | P2-T3 | TEST: ADAPT `reads both planner checkpoints in one call` and `skips null read entries`
- R-087 | The seam emits RelativePath and Root for each file it finds beneath every live root | P2-T3 | TEST: ADAPT `seam returns each relative path beneath each root`
- R-088 | The adapter starts no `gh` and dot-sources the parallel file in a single-statement `try` whose `catch` calls `Add-HookDependencyFailure` | P2-T3 | TEST: ADAPT `adapter shape (AST)` context
- R-089 | The adapter's `.DESCRIPTION` names both planner checkpoints and U1 to U6 | P2-T3 | TEST: ADAPT `describes both planner checkpoints`
- R-090 | Both gates allow a recorded named parallel planning worktree, and the row fails before the change (AC-7) | P1-T1, P2-T6 | TEST: GATE-PW `allows a recorded named parallel planning worktree`
- R-091 | Both gates allow a recorded detached parallel planning worktree, and the row fails before the change (AC-7) | P1-T1, P2-T6 | TEST: GATE-PW `allows a recorded detached parallel planning worktree`
- R-092 | Both gates deny an unrecorded planning worktree with the current text (AC-7, I3) | P2-T6 | TEST: GATE-PW `denies an unrecorded parallel planning worktree with the unchanged text`
- R-093 | Both gates deny `--force` and `-f` for named and detached records with `PLANNER_WORKTREE_COMMAND_NOT_PLAIN` (AC-30) | P2-T6 | TEST: GATE-PW `denies <Flag> for a <Kind> parallel record`
- R-094 | A non-plain command on a matched parallel record refuses COMMAND_NOT_PLAIN with detail `branch 'replan/item-a' is removed only by a plain git worktree remove command`, and with the detached label for a detached record (AC-29) | P2-T3 | TEST: ADAPT `refuses COMMAND_NOT_PLAIN for a <Kind> record`
- R-095 | Missing and blank command text refuse COMMAND_NOT_PLAIN for a parallel record | P2-T3 | TEST: ADAPT `refuses COMMAND_NOT_PLAIN for <Case> command text`
- R-096 | COMMAND_NOT_PLAIN makes zero U4, U5, and U6 reads, and the listing is the only git call | P2-T3 | TEST: ADAPT `COMMAND_NOT_PLAIN reads no in-use state`
- R-097 | AMBIGUOUS precedes COMMAND_NOT_PLAIN | P2-T3 | TEST: ADAPT `reports AMBIGUOUS before COMMAND_NOT_PLAIN`
- R-098 | COMMAND_NOT_PLAIN precedes the invalid `item_branch` refusal | P2-T3 | TEST: ADAPT `reports COMMAND_NOT_PLAIN before NOT_ELIGIBLE`
- R-099 | An epic record gives the same outcome, code, and detail with no text, plain text, and forced text (I4) | P2-T3 | TEST: ADAPT `ignores command text for an epic record <Case>`
- R-100 | An invalid `item_branch` refuses NOT_ELIGIBLE with `branch 'replan/item-a' has an invalid item_branch`, and the detached label for detached; no git call follows the listing (AC-2) | P2-T3 | TEST: ADAPT `refuses NOT_ELIGIBLE for an invalid item_branch on a <Kind> record`
- R-101 | `purpose` absent or `Preparation`, and `preparation_status` absent, `in_progress`, `removed`, or `Prepared`, refuse NOT_ELIGIBLE for a parallel record | P2-T3 | TEST: ADAPT `refuses NOT_ELIGIBLE for <Field> <Value>`
- R-102 | `preparation_status` `fanned_in` is eligible for a parallel record | P2-T3 | TEST: ADAPT `allows fanned_in`
- R-103 | U1 refuses a parallel target that equals the session root, encloses it, or is the planner checkpoint root | P2-T3 | TEST: ADAPT `refuses U1 when the target <Case>`
- R-104 | U2 refuses the main checkout as target | P2-T3 | TEST: ADAPT `refuses U2 for the main checkout`
- R-105 | U3 refuses a locked target stanza, for named and detached | P2-T3 | TEST: ADAPT `refuses U3 for a locked <Kind> target`
- R-106 | U4 refuses when the target's own checkpoint does not parse or has `next_step` other than `S5_atomic_execution`, and passes at that value | P2-T3 | TEST: ADAPT `evaluates U4 for <Case>`
- R-107 | U5 refuses a named record by branch and by path, and a detached record by path | P2-T3 | TEST: ADAPT `refuses U5 for <Kind> by <Match>`
- R-108 | U5 for a detached record makes no branch comparison: an epic feature with a blank branch and another path does not refuse | P2-T3 | TEST: ADAPT `U5 compares only the path for a detached record`
- R-109 | U6 refuses IN_USE for an epic record and for a named parallel record | P2-T3 | TEST: ADAPT `refuses U6 for <Source> records`
- R-110 | Detached record `.claude/worktrees/plan-a`, an unfinished parallel item whose path names the target, and a second detached stanza at another root: refuses IN_USE with `U6 a live parallel-orchestrator checkpoint records the worktree of detached worktree '.claude/worktrees/plan-a' on an unfinished item`, with exactly one read of `parallel-orchestrator-state.json` | P2-T3 | TEST: ADAPT `refuses IN_USE for a detached parallel record named by an unfinished parallel item`
- R-111 | Session and main root `/synthetic-worktrees/main`, target `/synthetic-worktrees/coord/.claude/worktrees/plan-b` on `replan/item-a`, and an item with path `.claude/worktrees/plan-b` and branch `feature/other` read at root `/synthetic-worktrees/coord`: refuses U6 for `branch 'replan/item-a'` | P2-T3 | TEST: ADAPT `refuses IN_USE when a parallel checkpoint at another root records the target relative to that root`
- R-112 | The R-111 fixture with the same item read at root `/synthetic-worktrees/main` and all git checks passing allows | P2-T3 | TEST: ADAPT `does not refuse U6 when the same relative record is read at the main root`
- R-113 | An item at any checkpoint root with a path relative to the main root that names the target refuses U6 | P2-T3 | TEST: ADAPT `refuses U6 for a path relative to the main root`
- R-114 | The U6 read does not happen for AMBIGUOUS, U1, U2, or U3, and happens once otherwise | P2-T3 | TEST: ADAPT `reads U6 state only under the in-use guard for <Case>`
- R-115 | A finished, withdrawn, or unparseable parallel checkpoint does not refuse through the adapter | P2-T3 | TEST: ADAPT `U6 does not refuse for <Case>`
<!-- Standalone pure decision: AC-19 to AC-21 -->
- R-120 | Step 0: absent checkpoint text gives NoRecord (AC-19) | P2-T4 | TEST: SPURE `step 0 returns NoRecord for an absent checkpoint`
- R-121 | Step 1: unparseable text, blank text, and a JSON array refuse CHECKPOINT_INVALID | P2-T4 | TEST: SPURE `step 1 refuses CHECKPOINT_INVALID for <Case>`
- R-122 | Step 2: `epic_mode` true, `parallel_mode` true, and a non-blank `parallel_slug` each give NoRecord | P2-T4 | TEST: SPURE `step 2 returns NoRecord for <Case>`
- R-123 | Step 2a: CommandPlain false or absent refuses COMMAND_NOT_PLAIN, after step 2 and before step 3 | P2-T4 | TEST: SPURE `step 2a refuses COMMAND_NOT_PLAIN for <Case>`
- R-124 | Step 3: PR number absent, string, 0, negative, fractional, or boolean refuses PR_NUMBER_INVALID, and the parsed PrNumber is `$null` for each non-integer value | P2-T4 | TEST: SPURE `step 3 refuses PR_NUMBER_INVALID for <Case>`
- R-125 | Step 4: `pr_merge` absent or a string refuses NOT_MERGED | P2-T4 | TEST: SPURE `step 4 refuses NOT_MERGED for pr_merge <Case>`
- R-126 | Step 4: a merge id of 39 characters, with uppercase, or absent refuses NOT_MERGED | P2-T4 | TEST: SPURE `step 4 refuses NOT_MERGED for merge id <Case>`
- R-127 | Step 4: target branch `Main`, `develop`, or absent refuses NOT_MERGED | P2-T4 | TEST: SPURE `step 4 refuses NOT_MERGED for target_branch <Case>`
- R-128 | Steps 0 to 4 precede the listing: the decision is Pending `Listing` once they pass | P2-T4 | TEST: SPURE `requests Listing after step 4`
- R-129 | Step 5: listing exit 128 or -1 refuses GIT_FAILED | P2-T4 | TEST: SPURE `step 5 refuses GIT_FAILED for exit <Code>`
- R-130 | Step 6: a target with no stanza and a target that is a bare stanza refuse NOT_REGISTERED | P2-T4 | TEST: SPURE `step 6 refuses NOT_REGISTERED for <Case>`
- R-131 | Step 7: the target as main checkout, as session root, and enclosing the session root each refuse IN_USE | P2-T4 | TEST: SPURE `step 7 refuses IN_USE when the target <Case>`
- R-132 | Step 8: a `locked` line with and without a reason refuses LOCKED, after step 7 | P2-T4 | TEST: SPURE `step 8 refuses LOCKED for <Case>`
- R-133 | Pending `RunRecord` follows step 8, and step 9 refuses RUN_RECORDED when the fact says recorded | P2-T4 | TEST: SPURE `requests RunRecord, then refuses RUN_RECORDED`
- R-134 | Pending `Status` follows step 9; non-zero refuses GIT_FAILED and any output refuses DIRTY | P2-T4 | TEST: SPURE `step 10 returns <Outcome> for <Case>`
- R-135 | Pending `MergeAncestor` follows step 10; exit 1 refuses MERGE_NOT_ON_MAIN and 128 refuses GIT_FAILED | P2-T4 | TEST: SPURE `step 11 returns <Outcome> for exit <Code>`
- R-136 | Pending `HeadAncestor` follows step 11; exit 0 allows, exit 1 (squash merge) refuses HEAD_AFTER_MERGE, and 128 refuses GIT_FAILED | P2-T4 | TEST: SPURE `step 12 returns <Outcome> for exit <Code>`
- R-137 | A valid checkpoint with PR 4321 parses to Parsed, NotParallel true, integer PrNumber 4321, the merge id, and TargetBranch `main` | P2-T4 | TEST: SPURE `parses a standalone checkpoint into facts`
- R-138 | The not-parallel predicate equals `Test-EpicMergeGateGreenCiNotParallel` over one table, including string `true` values, blank slug, and whitespace slug (AC-20) | P2-T4 | TEST: SPURE `Describe 'green-CI parity'` not-parallel rows
- R-139 | The object id predicate equals `Test-EpicMergeGateGreenCiObjectId` over lengths 39, 40, 41, 63, 64, and 65, uppercase, non-hex, trailing newline, non-string, and `$null` (AC-20) | P2-T4 | TEST: SPURE `Describe 'green-CI parity'` object-id rows
- R-140 | The suffix is a space plus `Standalone worktree: STANDALONE_WORKTREE_<CODE>: <detail>.` for each of the twelve codes (AC-21) | P2-T4 | TEST: SPURE `formats the suffix for <Code>`
- R-141 | The suffix is `''` for Allow, NoRecord, and `$null` (AC-21) | P2-T4 | TEST: SPURE `returns an empty suffix for <Case>`
- R-142 | The standalone pure file holds only functions, does no I/O, and starts no `gh`; its help contains `policy-level control` (I7, I8, I9) | P2-T4 | TEST: SPURE `purity (AST)` context and `discloses the policy-level control`
<!-- Standalone adapter: AC-22, AC-23 -->
- R-143 | No git call for an absent, unparseable, epic-child, parallel-child, S3-failing, or not-plain case (AC-22) | P2-T5 | TEST: SADAPT `starts no git for <Case>`
- R-144 | The checkpoint read names `<target>/artifacts/orchestration/orchestrator-state.json` once | P2-T5 | TEST: SADAPT `reads the target checkpoint`
- R-145 | Missing and blank command text refuse COMMAND_NOT_PLAIN for a standalone checkpoint | P2-T5 | TEST: SADAPT `refuses COMMAND_NOT_PLAIN for <Case> command text`
- R-146 | For PR 4321 and target `/synthetic-worktrees/standalone-a`, the epic `pr_number` query runs exactly once with value `4321` | P2-T5 | TEST: SADAPT `issues the four run-record queries` epic pr_number assertion
- R-147 | The parallel `pr_number` query runs exactly once with value `4321` | P2-T5 | TEST: SADAPT `issues the four run-record queries` parallel pr_number assertion
- R-148 | The epic `worktree_path` query runs exactly once with the target as value | P2-T5 | TEST: SADAPT `issues the four run-record queries` epic worktree_path assertion
- R-149 | The parallel `worktree_path` query runs exactly once with the target as value | P2-T5 | TEST: SADAPT `issues the four run-record queries` parallel worktree_path assertion
- R-150 | Each query alone resolving, with the other three NoTarget, refuses RUN_RECORDED with no status or ancestry call: four cases | P2-T5 | TEST: SADAPT `refuses RUN_RECORDED when only the <Kind> <RecordField> query resolves`
- R-151 | An `Ambiguous` status, a `$null` result, and a thrown query each refuse RUN_RECORDED (AC-22) | P2-T5 | TEST: SADAPT `refuses RUN_RECORDED for a <Case> query`
- R-152 | The record seam calls `Resolve-WorktreeRunTargetByRecord` exactly once and passes its four parameters | P2-T5 | TEST: SADAPT `adapter shape (AST)` run-record seam row
- R-153 | Exact git arguments for the listing, the status, and both ancestry checks, and exactly four calls for an allow | P2-T5 | TEST: SADAPT `runs four git calls in order for an allow`
- R-154 | A git seam returning ExitCode -1 refuses GIT_FAILED | P2-T5 | TEST: SADAPT `refuses GIT_FAILED when git cannot start`
- R-155 | Both new dot-sources are single-statement guarded `try` blocks, git runs only inside its seam, and no `gh` is started (AC-38, I7) | P2-T5 | TEST: SADAPT `adapter shape (AST)` context
- R-156 | The standalone adapter help contains `policy-level control` (I9) | P2-T5 | TEST: SADAPT `discloses the policy-level control`
- R-157 | When the planner allows, its decision is returned and the standalone function is not called (AC-23) | P2-T5 | TEST: SADAPT `returns the planner allow without the standalone branch`
- R-158 | The combined decision passes the same path, session root, and command text to both functions (AC-23) | P2-T5 | TEST: SADAPT `passes the command text to both branches`
- R-159 | Outcome and suffix for planner and standalone pairs: NoRecord with Allow, Refuse with Allow, Refuse with Refuse (planner suffix first), NoRecord with Refuse, Refuse with NoRecord, and NoRecord with NoRecord (empty suffix) (AC-23) | P2-T5 | TEST: SADAPT `combines planner <P> with standalone <S>`
- R-160 | Every Claude suite that names a removal gate intercepts the standalone seam, directly or through the baseline helper; only the Diagnostics suite is exempt | P2-T5 | TEST: SADAPT `mocks the standalone seam in every Claude suite that names a removal gate`
- PF-001 | The standalone checkpoint seam returns the text of an existing file and `$null` for an absent one | P2-T5 | TEST: SADAPT `checkpoint seam returns <Expected> for <Case>`, with the file reads mocked
<!-- Gate wiring: AC-24, AC-25, AC-30, AC-34, AC-35 -->
- R-170 | Both gates allow a merged standalone worktree that meets S1 to S7, and the row fails before the change (AC-24) | P1-T1, P2-T6 | TEST: GATE-ST `allows a merged standalone worktree that satisfies S1 to S7`
- R-171 | Both gates deny with each of HEAD_AFTER_MERGE, MERGE_NOT_ON_MAIN, DIRTY, LOCKED, and RUN_RECORDED as the standalone suffix (AC-24) | P2-T6 | TEST: GATE-ST `denies with STANDALONE_WORKTREE_<Code>`
- R-172 | Both gates deny removal issued from inside the target with the IN_USE suffix | P2-T6 | TEST: GATE-ST `denies a removal issued from inside the target`
- R-173 | Both gates deny `--force` and `-f` with `STANDALONE_WORKTREE_COMMAND_NOT_PLAIN` (AC-30) | P2-T6 | TEST: GATE-ST `denies <Flag> for a standalone worktree`
- R-174 | A target authorized by a parallel item record calls the recorded-branch decision zero times (AC-25) | P2-T6 | TEST: GATE-ST `parallel item allow precedes the recorded-branch decision`
- R-175 | A target authorized by an epic feature record calls the recorded-branch decision zero times (AC-25) | P2-T6 | TEST: GATE-ST `epic feature allow precedes the recorded-branch decision`
- R-176 | A recorded-branch allow calls `Test-CleanupWorktreeManifestAuthorizesRemoval` zero times, and a refusal calls it once (AC-25) | P2-T6 | TEST: GATE-ST `recorded-branch decision precedes the manifest for <Case>`
- R-177 | A manifest record still allows after a recorded-branch refusal (I1) | P2-T6 | TEST: GATE-ST `manifest allow survives a standalone refusal`
- R-178 | An `Ambiguous` run-target resolution denies before the recorded-branch decision (I2) | P2-T6 | TEST: GATE-ST `ambiguous run target denies before any recorded-branch allow`
- R-179 | The gates test only `Ambiguous`; no resolver under `.claude/lib/worktree-resolution/` returns a `Rejected` status | P4-T3 | NO-TEST: the status cannot occur, as the search recorded in `contract-checks` by P4-T3 shows; R-178 covers the reachable case
- R-180 | Deny text is byte-identical for an unrecorded target with no checkpoint, for a plain and for a forced command (AC-34, I3) | P2-T6 | TEST: GATE-ST `keeps the deny text for an unrecorded target with <Command>`
- R-181 | Deny text is byte-identical for an epic-child and for a parallel-child checkpoint, plain and forced (AC-34, I3) | P2-T6 | TEST: GATE-ST `keeps the deny text for a <Case> checkpoint`
- R-182 | With a planner DIRTY refusal and a standalone LOCKED refusal, the deny ends with the planner sentence, then the standalone sentence (I3) | P2-T6 | TEST: GATE-ST `appends the planner suffix before the standalone suffix`
- R-183 | The gate passes the payload's command text unmodified, including doubled spaces and quotes | P2-T6 | TEST: GATE-ST `passes the unmodified command text`
- R-184 | A load failure of `hook-planner-worktree-removal-parallel.ps1`, `hook-standalone-worktree-removal.ps1`, or `enforce-worktree-removal-gate-standalone.ps1` denies and names the file | P2-T6 | TEST: GATE-ST `fails closed when <File> does not load`
- R-185 | The parallel item, epic feature, epic planner, and manifest branches still accept a forced command as today (I1) | P2-T6 | TEST: GATE-ST `keeps the forced allow of the <Branch> branch`
- R-186 | The Diagnostics suite passes unchanged (AC-34) | P2-T6 | TEST: `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.Diagnostics.Tests.ps1` all rows
- R-187 | Existing gate, planner, and Codex planner suites pass with no assertion change (AC-35) | P2-T1, P2-T3, P2-T5, P2-T6 | TEST: the existing suites named in those tasks, run in full by P4-T2
- R-188 | Both gate `.DESCRIPTION` blocks name `artifacts/orchestration/parallel-planner-state.json` and the standalone branch, and no longer say that no parallel-planner checkpoint is read (AC-10) | P2-T6, P3-T3 | TEST: TEXT `gate descriptions name both planner sources` for each gate
- R-189 | Gate files stay within the 500-line bound (AC-41) | P2-T6 | TEST: `tests/scripts/claude-hooks/session-root-reads-850.Constraints.Tests.ps1` line-bound rows
- R-190 | New hooks use guarded dot-sources and invoke no Python (AC-38) | P2-T6 | TEST: `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` and `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1`
- R-191 | For each gate, decision and deny text for `git -c core.longpaths=true worktree remove <path>` equal the short form, over six targets: parallel-item, epic-feature, epic-planner, parallel-planner, and standalone allow, and unrecorded deny (AC-32) | P2-T6 | TEST: GATE-LP `decides the -c form like the short form for <Target>`
- R-192 | The same equality holds for `git -C <root> -c core.longpaths=true worktree remove <path>` over the six targets (AC-32) | P2-T6 | TEST: GATE-LP `decides the -C and -c form like the short form for <Target>`
- R-193 | Each command form of R-191 and R-192 is plain (AC-32) | P2-T6 | TEST: GATE-LP `is a plain command: <Form>`
<!-- Lock helper: AC-12 to AC-16 and I10 -->
- R-200 | `claude agent a1b2-c_3 (pid 4242)` gives AgentId `a1b2-c_3`, Int32 4242, and StartTime `$null` (AC-12) | P3-T1 | TEST: LOCK `parses a reason without start`
- R-201 | `claude agent agent-a1b2 (pid 4242 start 987654)` gives StartTime `987654` as a string (AC-12) | P3-T1 | TEST: LOCK `parses a reason with start`
- R-202 | Empty, leading text, trailing text, and trailing LF reasons give `$null` | P3-T1 | TEST: LOCK `rejects surrounding text <Case>`
- R-203 | `Claude agent ...`, a double-quoted reason, and agent id `a.b` give `$null` | P3-T1 | TEST: LOCK `rejects form <Case>`
- R-204 | Pid 0, `04242`, `2147483648`, and a negative pid give `$null`; `2147483647` is accepted | P3-T1 | TEST: LOCK `handles pid boundary <Value>`
- R-205 | `start` without digits, with letters, and with two spaces before it give `$null` | P3-T1 | TEST: LOCK `rejects start form <Case>`
- R-206 | The process seam returns false only for an error id beginning `NoProcessFoundForGivenId` (AC-13) | P3-T1 | TEST: LOCK `reports not running for no such process`
- R-207 | The process seam returns true for a found process and for another error (AC-13) | P3-T1 | TEST: LOCK `reports running for <Case>`
- R-208 | The directory seam returns true for an existing directory and false otherwise, and queries a container path | P3-T1 | TEST: LOCK `reports directory presence <Case>`
- R-209 | The stanza lookup gives Found, Locked, and LockReason as the text after `locked `, and `''` for a bare `locked` line | P3-T1 | TEST: LOCK `reads the lock stanza for <Case>`
- R-210 | Root comparison ignores separator style; POSIX roots are case-sensitive; drive-letter and UNC roots are not | P3-T1 | TEST: LOCK `compares roots for <Case>`
- R-211 | The decision returns each of UNLOCK, NOT_LOCKED, NOT_REGISTERED, FOREIGN_REASON, NOT_LOCAL, PID_ALIVE, and GIT_FAILED for its condition (AC-14) | P3-T1 | TEST: LOCK `decides <Code>`
- R-212 | Order: with each condition and every later one true, the earlier of GIT_FAILED, NOT_REGISTERED, NOT_LOCKED, FOREIGN_REASON, NOT_LOCAL, PID_ALIVE wins (AC-14) | P3-T1 | TEST: LOCK `reports <Code> before later codes`
- R-213 | NOT_LOCAL is returned for a missing directory with a running and with an absent pid (AC-14) | P3-T1 | TEST: LOCK `reports NOT_LOCAL when the pid is <Case>`
- R-214 | PID_ALIVE is returned for a running pid with no `start` and with a `start` that differs from the process (AC-14) | P3-T1 | TEST: LOCK `reports PID_ALIVE for start <Case>`
- R-215 | The process seam is not called for GIT_FAILED, NOT_REGISTERED, NOT_LOCKED, FOREIGN_REASON, or NOT_LOCAL | P3-T1 | TEST: LOCK `does not query a process for <Code>`
- R-216 | Exact calls for UNLOCK: `-C <RepositoryRoot> worktree list --porcelain`, then `-C <RepositoryRoot> worktree unlock <WorktreePath>` (AC-15) | P3-T1 | TEST: LOCK `lists and unlocks with exact arguments`
- R-217 | No unlock call for each of the other six decisions (AC-15, I10) | P3-T1 | TEST: LOCK `never unlocks for <Code>`
- R-218 | No git call carries `--force` or `-f` in any run (AC-15, I6) | P3-T1 | TEST: LOCK `never passes a force flag`
- R-219 | Listing and unlock failures with exit 128 and -1 give GIT_FAILED naming `list` or `unlock` (AC-15) | P3-T1 | TEST: LOCK `reports GIT_FAILED for <Step> exit <Code>`
- R-220 | `-WhatIf` on an UNLOCK decision makes no unlock call | P3-T1 | TEST: LOCK `honors WhatIf`
- R-221 | For `/synthetic-worktrees/agent-a` the launcher writes `AGENT_LOCK_UNLOCKED: <path>` and `AGENT_LOCK_NOT_LOCKED: <path>` with exit 0 (AC-16) | P3-T1 | TEST: LAUNCH `writes <Code> with exit 0`
- R-222 | The launcher writes NOT_REGISTERED and NOT_LOCAL with the path, FOREIGN_REASON with the path and reason, and PID_ALIVE with the path and `pid 4242`, exit 1 (AC-16) | P3-T1 | TEST: LAUNCH `writes <Code> with exit 1`
- R-223 | The launcher writes `AGENT_LOCK_GIT_FAILED: <path>: list exited 128` and the `unlock` form, exit 1 (AC-16) | P3-T1 | TEST: LAUNCH `writes GIT_FAILED for <Step>`
- R-224 | A bare `locked` line writes the FOREIGN_REASON line with an empty reason, exit 1 | P3-T1 | TEST: LAUNCH `writes FOREIGN_REASON for an empty reason`
- R-225 | A missing, blank, or relative path writes one `AGENT_LOCK_USAGE: ` line, exit 2, with no git call (AC-16) | P3-T1 | TEST: LAUNCH `writes USAGE for a <Case> path`
- R-226 | POSIX, drive-letter, and UNC absolute paths pass the absolute-path check | P3-T1 | TEST: LAUNCH `accepts the absolute path <Path>`
- R-227 | Every run writes exactly one stdout line (AC-16) | P3-T1 | TEST: LAUNCH `writes exactly one line for <Code>`
- R-228 | RepositoryRoot defaults to the current location, and a supplied value is passed through | P3-T1 | TEST: LAUNCH `resolves RepositoryRoot for <Case>`
- R-229 | Both lock files' help contains `policy-level control` (I9) | P3-T1 | TEST: LOCK and LAUNCH `discloses the policy-level control`
- R-230 | Two pid namespaces that share one absolute path cannot be told apart | P3-T1 | NO-TEST: disclosed residual of the spec; no fact available to the helper separates the two cases
- R-231 | Both lock files have `core.json` entries and byte-identical bundle copies (AC-37) | P3-T1 | TEST: LMAN `lists and mirrors <File>`
- R-234 | `quality-tiers.yml` classifies `.claude/lib/worktree-lock` at tier T3, so the tier check reports no QT008 (AC-43) | P3-T1, P4-T3 | NO-TEST: no unit test compares the manifest with the tracked file list; the `check_quality_tiers` run recorded in `contract-checks` proves it
<!-- Mirror parity: AC-37 -->
- R-232 | Every new or edited hook, skill, agent, and script has an identical Claude bundle copy (AC-37) | P2-T1, P2-T2, P2-T3, P2-T4, P2-T5, P2-T6, P3-T1, P3-T2, P3-T3 | TEST: `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`
- R-233 | Every new bundled file is in `core.json`, and each `$PSScriptRoot` dependency is in the closure (AC-37) | P2-T2, P2-T4, P2-T5, P3-T1 | TEST: `tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py` and `tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py`
<!-- Long-path script: AC-31 -->
- R-250 | `remove_worktree_safe` (scenario `merged_with_worktree`) logs `-c core.longpaths=true worktree remove <path>` and no `--force` or `-f` (AC-31) | P1-T1, P3-T2 | TEST: BATS `remove_worktree_safe passes core.longpaths`
- R-251 | `cleanup_consolidation_on_abort` (scenario `preexisting_consolidation_branch`) logs the same form (AC-31) | P1-T1, P3-T2 | TEST: BATS `cleanup_consolidation_on_abort passes core.longpaths`
- R-252 | `remove_detached_worktree` (scenario `detached_merged`) logs the same form through `remove_worktree_safe` (AC-31) | P1-T1, P3-T2 | TEST: BATS `remove_detached_worktree passes core.longpaths`
- R-253 | The existing cleanup behavior, including `BLOCKED-LOCKED`, is unchanged (AC-31) | P3-T2 | TEST: existing `tests/shell/test_cleanup_worktrees_*.bats` suites
<!-- Skill and agent text: AC-8 to AC-10, AC-17, AC-26, AC-33 -->
- R-260 | The parallel-plan skill and agent each name `planner_worktrees` and the seven fields `branch`, `path`, `purpose`, `preparation_status`, `feature_folder`, `item_branch`, `recorded_at` (AC-8) | P3-T3 | TEST: TEXT `Context 'parallel-plan recording'` field rows
- R-261 | Both texts state the null `branch` form with its required `path`, `path` relative to the main checkout root, and the `preparation` value | P3-T3 | TEST: TEXT `Context 'parallel-plan recording'` value rows
- R-262 | Both texts state `prepared` when the child returned and its branch is pushed, and `in_progress` otherwise | P3-T3 | TEST: TEXT `Context 'parallel-plan recording'` status rows
- R-263 | Both texts require a record after each preparation, re-plan, and combination re-plan child returns and before the next planning step, read from the completion notification or `git worktree list --porcelain` | P3-T3 | TEST: TEXT `Context 'parallel-plan recording'` timing rows
- R-264 | Both texts keep the statement that the planner runs no `git worktree add`, and Completion Requirement 8 stays last (AC-8) | P3-T3 | TEST: `tests/scripts/dev_tools/test_parallel_planner_no_scratch_worktree_contracts.py` unchanged
- R-265 | Run Closing substep 1 (skill and agent) runs `Invoke-AgentWorktreeUnlock.ps1` before the removal and no longer contains `git worktree unlock` (AC-17) | P3-T3 | TEST: TEXT `Context 'run closing helper'` substep 1 rows
- R-266 | Substep 1 proceeds only on `AGENT_LOCK_UNLOCKED` or `AGENT_LOCK_NOT_LOCKED`, and any other result is a deferral naming the code (AC-17) | P3-T3 | TEST: TEXT `Context 'run closing helper'` result rows
- R-267 | Substep 4 (skill and agent) iterates `planner_worktrees` from `parallel-planner-state.json` after the run-document pull request merge is confirmed (AC-9) | P3-T3 | TEST: CLOSING planning-worktree source rows
- R-268 | Substep 4 resolves the path from `git worktree list --porcelain` for the named and the detached form, and skips a worktree that is `no longer registered` (AC-9) | P3-T3 | TEST: CLOSING planning-worktree resolution rows
- R-269 | Substep 4 runs the helper, proceeds on the two codes, and removes in its own Bash call with `git -c core.longpaths=true worktree remove <path>`, helper first (AC-9, AC-17) | P3-T3 | TEST: TEXT `Context 'run closing helper'` substep 4 rows
- R-270 | Substep 4 records a `deferral` naming the path and the code for a helper or removal refusal (AC-9) | P3-T3 | TEST: CLOSING planning-worktree deferral rows
- R-271 | Run Closing in the skill and the agent contains neither `--apply` nor `Add no hook allow` nor `scratch worktrees` (AC-9) | P3-T3 | TEST: CLOSING `run closing omits <Token>`
- R-272 | Substep 5 refers to planning worktrees | P3-T3 | TEST: CLOSING substep 5 planning-worktree rows
- R-273 | The skill's `**Worktree removal gate.**` paragraph names `parallel-planner-state.json` and `planner_worktrees`, describes the standalone branch, and drops "reads no parallel-planner checkpoint" (AC-10) | P3-T3 | TEST: TEXT `worktree removal gate paragraph names the parallel source`
- R-274 | S9 step 8 stands directly after step 7 and before the paragraph "CI-dependent acceptance criteria:" (AC-26) | P3-T3 | TEST: TEXT `Context 'orchestrate post-merge step'` placement row
- R-275 | Step 8 applies only when step 7 recorded `pr_merge` (AC-26) | P3-T3 | TEST: TEXT `Context 'orchestrate post-merge step'` applicability row
- R-276 | Step 8 says a delegated orchestrator reports the absolute path and never removes the worktree, and the main session removes it after the agent has returned (AC-26) | P3-T3 | TEST: TEXT `Context 'orchestrate post-merge step'` delegated-run row
- R-277 | Step 8 says a main-session run removes the worktree as its last action, and never from inside the worktree (AC-26) | P3-T3 | TEST: TEXT `Context 'orchestrate post-merge step'` main-session row
- R-278 | Step 8 names `ORCHESTRATOR_CHECKPOINT_UNRESOLVED` as the reason | P3-T3 | TEST: TEXT `Context 'orchestrate post-merge step'` reason row
- R-279 | Step 8 contains `git worktree list --porcelain`, the helper, both proceed codes, then the D-form removal in its own Bash call, in that order (AC-17, AC-26) | P3-T3 | TEST: TEXT `Context 'orchestrate post-merge step'` procedure rows
- R-280 | Step 8 cites `## Agent Memory Commit Points` and `STANDALONE_WORKTREE_HEAD_AFTER_MERGE` | P3-T3 | TEST: TEXT `Context 'orchestrate post-merge step'` memory row
- R-281 | Step 8 contains `deferral`, says it names the code and goes into the final report, and names `completed_steps` for a main session that owns the checkpoint (AC-26) | P3-T3 | TEST: TEXT `Context 'orchestrate post-merge step'` deferral row
- R-282 | Step 8 contains `DONE` and says what DONE requires is unchanged, so a deferred removal still reports DONE (AC-26) | P3-T3 | TEST: TEXT `Context 'orchestrate post-merge step'` DONE row
- R-283 | The S9 text from "CI-dependent acceptance criteria:" through the DONE sentence is byte-identical (AC-27) | P3-T3, P4-T3 | NO-TEST: a unit test has no access to the earlier text; the branch diff in `contract-checks` proves it
- R-284 | The epic-plan removal step runs the helper first, proceeds on the two codes, and uses the D form (AC-17, AC-33) | P3-T4 | TEST: TEXT `Context 'epic-plan removal step'`
- R-285 | None of the five files of AC-33 contains the backticked instruction `git worktree remove <path>` (AC-33) | P3-T3, P3-T4 | TEST: TEXT `Context 'D form'` absence rows
- R-286 | Each of the five files uses `git -c core.longpaths=true worktree remove <path>` in every removal step (AC-33) | P3-T3, P3-T4 | TEST: TEXT `Context 'D form'` presence rows
- R-287 | Each removal step tells the agent to quote a path that is not a plain word | P3-T3, P3-T4 | TEST: TEXT `Context 'D form'` quoting rows
- R-288 | No removal command in those files carries `--force` or `-f` (I6) | P3-T3, P3-T4 | TEST: TEXT `Context 'D form'` no-force rows
<!-- Generated rule and toolchain: AC-18, AC-39 to AC-43 -->
- R-290 | The generated rule says both gates read `planner_worktrees` from `parallel-planner-state.json`, describes the standalone branch and plain-command limit, contains `policy-level control`, and drops "neither gate reads" (AC-39, I9) | P3-T4 | TEST: TEXT `Context 'generated rule'`
- R-291 | Every generated target equals its rendered source (AC-39) | P3-T4 | TEST: `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`
- R-292 | `.claude/settings.json` and every `tools` and `allowed-tools` list are unchanged (AC-18) | P4-T3 | NO-TEST: a statement about the diff; the branch diff in `contract-checks` proves it
- PF-002 | Every command span of the parallel-orchestrate skill is covered by an existing persona `Bash` grant after the helper step is added (AC-18) | P3-T3 | TEST: `tests/scripts/dev_tools/test_parallel_orchestrator_permission_contracts.py` `test_every_prescribed_command_invocation_has_a_persona_bash_grant`
- PF-003 | Every new suite that loads a removal gate or a gate adapter isolates the epic-state reads, and the standalone seam adds no census seam (D2) | P1-T1, P2-T3, P2-T5, P2-T6 | TEST: `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`
- R-293 | No `git config core.longpaths` write appears in the edited script, skills, or agents | P3-T2, P3-T3, P3-T4 | TEST: TEXT `writes no longpaths configuration`
- R-294 | Each new PowerShell file reaches 85% line coverage, and changed lines do not regress (AC-40) | P4-T2, P4-T3 | NO-TEST: measured by the coverage report in `pester-final` and `coverage-comparison`
- R-295 | Code, test, and script files stay below 700 logical lines, and gate edits are limited to the three stated changes (AC-41) | P4-T3 | NO-TEST: counts and the branch diff are recorded in `contract-checks`; R-189 tests the pinned bound
- R-296 | Fail-before evidence for A, C, and D and the B dossier exist (AC-42) | P1-T1 | NO-TEST: evidence files `fail-before` and `fail-before-exception`
- R-297 | The full toolchain passes in one clean pass (AC-43) | P4-T1, P4-T2, P4-T3 | NO-TEST: the final QA artifacts record the pass
<!-- Live behavior that this run cannot prove by unit test -->
- R-310 | Git removes a worktree whose paths exceed the Windows limit when given the option | P4-T3 | NO-TEST: not verified; needs a Windows host, and is listed as not verified in `nonblocking-validations`
- R-311 | Git on Linux accepts `-c core.longpaths=true worktree remove` | P4-T3 | NO-TEST: unit tests start no live git; one observation goes into `nonblocking-validations`
- R-312 | The live hook chain admits `git worktree unlock` | P4-T3 | NO-TEST: a branch hook chain is not exercised by isolated agents; one observation goes into `nonblocking-validations`

## Write Set

- `.claude/hooks/hook-planner-worktree-removal.ps1` (modify)
- `.codex/hooks/hook-planner-worktree-removal.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/hook-planner-worktree-removal.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/hook-planner-worktree-removal.ps1` (modify)
- `.claude/hooks/enforce-worktree-removal-gate-planner.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-worktree-removal-gate-planner.ps1` (modify)
- `.claude/hooks/enforce-parallel-worktree-removal-gate.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-parallel-worktree-removal-gate.ps1` (modify)
- `.claude/hooks/enforce-epic-worktree-removal-gate.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-worktree-removal-gate.ps1` (modify)
- `.claude/hooks/hook-planner-worktree-removal-parallel.ps1` (create)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/hook-planner-worktree-removal-parallel.ps1` (create)
- `.claude/hooks/hook-standalone-worktree-removal.ps1` (create)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/hook-standalone-worktree-removal.ps1` (create)
- `.claude/hooks/enforce-worktree-removal-gate-standalone.ps1` (create)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-worktree-removal-gate-standalone.ps1` (create)
- `.claude/lib/worktree-lock/AgentWorktreeLock.psm1` (create)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/worktree-lock/AgentWorktreeLock.psm1` (create)
- `.claude/lib/worktree-lock/Invoke-AgentWorktreeUnlock.ps1` (create)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/worktree-lock/Invoke-AgentWorktreeUnlock.ps1` (create)
- `.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_actions_lib.sh` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_actions_lib.sh` (modify)
- `.claude/skills/cleanup-merged-worktrees/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/cleanup-merged-worktrees/SKILL.md` (modify)
- `.claude/skills/parallel-plan/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-plan/SKILL.md` (modify)
- `.claude/skills/parallel-orchestrate/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md` (modify)
- `.claude/skills/orchestrate/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/orchestrate/SKILL.md` (modify)
- `.claude/skills/epic-plan/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/epic-plan/SKILL.md` (modify)
- `.claude/agents/parallel-planner.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-planner.md` (modify)
- `.claude/agents/parallel-orchestrator.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-orchestrator.md` (modify)
- `.claude/rules/parallel-orchestration.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/rules/parallel-orchestration.md` (modify)
- `scripts/harness-generation/sources/rules/parallel-orchestration.md` (modify)
- `scripts/harness-generation/sources/skills/epic-plan.substitutions.json` (modify)
- `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` (modify)
- `quality-tiers.yml` (modify)
- `tests/scripts/claude-hooks/hook-planner-worktree-removal-parallel.Tests.ps1` (create)
- `tests/scripts/claude-hooks/hook-planner-worktree-removal-parallel.PlainCommand.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-worktree-removal-gate-planner.Parallel.Tests.ps1` (create)
- `tests/scripts/claude-hooks/hook-standalone-worktree-removal.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-worktree-removal-gate-standalone.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.Standalone.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.Standalone.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.LongPaths.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.LongPaths.Tests.ps1` (create)
- `tests/scripts/claude-lib/worktree-lock/AgentWorktreeLock.Tests.ps1` (create)
- `tests/scripts/claude-lib/worktree-lock/Invoke-AgentWorktreeUnlock.Tests.ps1` (create)
- `tests/scripts/claude-lib/worktree-lock/WorktreeLock.Manifest.Tests.ps1` (create)
- `tests/shell/test_cleanup_worktrees_longpaths.bats` (create)
- `tests/scripts/claude-runtime/worktree-cleanup-skill-text-contract.Tests.ps1` (create)
- `tests/scripts/dev_tools/test_parallel_planner_state_planner_worktrees_tolerated.py` (create)
- `tests/scripts/claude-hooks/hook-planner-worktree-removal.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.PlannerWorktree.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.PlannerWorktree.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1` (modify)
- `tests/scripts/claude-hooks/CleanupWorktreeManifestGateMatrix.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/hook-command-parser.AcceptanceCases.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.RelativeRecord.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.TriggerScoping.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-epic-worktree-removal-gate.WorktreeResolution.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.EpicAuthorization.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.RelativeRecord.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.TriggerScoping.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-parallel-worktree-removal-gate.WorktreeResolution.Tests.ps1` (modify)
- `tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1` (modify)
