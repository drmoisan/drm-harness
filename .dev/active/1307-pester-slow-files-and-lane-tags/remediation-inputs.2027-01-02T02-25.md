# Remediation Inputs: merge conflict, lost sort order, and missing CI run (Issue #1307)

Timestamp: 2027-01-02T02-25
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: proportionate
Issue: 1307
Base: main
Head: ec8bbb1368c9d2566300ac4c6ff856f028f50883
Source: `policy-audit.2027-01-02T02-25.md`, `code-review.2027-01-02T02-25.md`, and `feature-audit.2027-01-02T02-25.md` in this folder
Green workflow run for the changed `_poshqc.yml`: none for this head

The path is full because CR-7 needs a design decision about the merged workflow. This review creates no plan file.

## Finding CR-7

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: both sides of the conflict are in this repository, and the runner on main already accepts the lane suffixes, so the merge needs no external dependency.
Finding-Scope: design

- Observed: `git merge-tree --write-tree --name-only HEAD origin/main` with `origin/main` at `5435fdaaa661a1fcdec4ca673a41a649bc59a252` reports content conflicts in eight files:
  - `.github/workflows/_poshqc.yml`
  - `tests/scripts/workflows/PoshQcWorkflow.Tests.ps1`
  - `config/poshqc-shard-weights.json`
  - `.dev/engineering/process-reductions/0016-runtime-tiered-test-cadence.md`
  - the four `execution-environment/SKILL.md` copies (`.agents`, `.claude`, and the two bundle copies)
- Three more files changed on both sides and merge without a conflict: `.github/workflows/README.md` and the two copies of `PoshQC/README.md`. Read the merged text.
- Runner facts on `main`: `Invoke-PoshQCParallelTest` has `-ExcludeTestFileSuffix` and passes it to `Initialize-PoshQCParallelCoverage` and to each child process. The shard step does not pass it. The runner has no option that selects only lane files.

Required result:

1. The shard step calls `Invoke-PoshQCParallelTest` with the parameters of `main` plus `-ExcludeTestFileSuffix $laneSuffixes`, and `$laneSuffixes` still comes from the repository policy. The child-log output and `exit $result.ExitCode` stay.
2. The lane job stays and runs `Invoke-PoshQCTest -IncludeTestFileSuffix`, unless the planner decides to extend the concurrent runner. It has `timeout-minutes: 15`, because `CiJobTimeLimit.Tests.ps1` on `main` requires a limit for every job.
3. The aggregator keeps the lane requirement, the completeness check, the test count, and the coverage merge of this branch, and the time limits and log artifacts of #1370.
4. `PoshQcWorkflow.Tests.ps1` keeps every assertion of both sides that still applies. The shard assertion names `Invoke-PoshQCParallelTest`, the job list has five jobs, and the case names `WF07` to `WF09`, which exist on both sides, are distinct.
5. The weights file is that of `main` without the four lane files that this branch removes: `DocsCompleteIntegration`, `DocsReferenceIntegration`, `Invoke-ParallelAdmission.Integration`, and `codex-pretooluse-integration`.
6. The brief copies stay byte-identical and describe both changes. Ledger entry 0016 quotes the merged text.

## Finding CR-8

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the cause is one call in a test helper of this branch, and a scratch correction gives the merge-base output for every compared input.
Finding-Scope: contained

- Location: `tests/scripts/claude-hooks/EpicStateIsolation.Helpers.ps1`, `Get-EpicStateIsolationOrderedCommand`, line 350. Callers: `Get-EpicStateIsolationOutermostBlock` and `Get-EpicStateIsolationBlockContext`.
- Observed: for commands given in the order C, A, B the function returns C, A, B. PowerShell selects the generic overload of `[System.Array]::Sort` and passes a converted copy of the second array, so only the keys are sorted.
- Effect: `Get-EpicStateIsolationPairFinding` takes the first entry as the first `Mock`. In a `BeforeAll` that writes `end` before `begin`, a `Mock` before the hook dot-source is no longer reported. The merge-base guard reports `hook dot-source, Import-Module, Mock order violated`; the present guard reports nothing. With an outermost `BeforeAll` inside a `trap`, the order of the findings also differs.
- No committed suite has either form, so the committed snapshots are equal.

Required result: the function returns the commands by start offset. The form `[System.Array]::Sort([System.Array] <keys>, [System.Array] $ordered)` gave this result in the reviewer's scratch copy. New cases fail before the correction and pass after it: the function with commands out of order, the `end` before `begin` suite with its finding, and the `trap` suite with its block order.

## Finding CR-9

Severity: Blocking
Remediability: awaiting_ci
Remediability-Evidence: the workflow CI with the changed _poshqc.yml must finish with success on the corrected head; GitHub lists no run for the present head, and a pull request with conflicts starts none.
Finding-Scope: contained

- Rule: `modified-workflow-needs-green-run`. Run 53218578094 is green, but 10 files outside the feature folder changed after its head `e5f524bec8c8c994fa8be3ff38353a0d4cd4d403`.
- The caller reported a dispatched run on this head. The GitHub API returned 0 runs for the head SHA at 2027-01-02 02:20 UTC. Orchestrator correction: the dispatch was refused with HTTP 403 (`Resource not accessible by personal access token`), so no run was created.
- The same run decides AC-9, AC-16, AC-17, and AC-20.

## Optional correction CR-10 (Minor)

- Location: `Get-EpicStateIsolationLoadExpression` in `tests/scripts/claude-hooks/EpicStateIsolation.HookReference.Helpers.ps1`, last statement.
- Observed: a suite with `<object>.ArgumentList.Add()` and a hook reference makes `Get-EpicStateIsolationHookReference` throw `Value cannot be null. (Parameter 'key')`. The merge-base code skipped the null argument. The guard fails, so no finding is lost.
- Recommended in the same cycle: return the arguments only when they are not null, and add one case.

## Verification

1. Launcher `pester` selection: the epic-state guard suites, `PoshQcWorkflow`, `CiJobTimeLimit`, `test-name-uniqueness`, the `PoshQC.Parallel*` and `PoshQC.Lane` suites, and the contract tests for the brief and the bundles.
2. Repeat the guard snapshot comparison with the merge base, and add inputs whose tree order differs from the source order.
3. CI on the new head, then `Invoke-TestCadence.ps1 diagnose -Suite pester -RunId <run>`. Record the output and the per-file times under `evidence/regression-testing/`. The concurrent runner can raise the time of a single file.

## Do Not Do

- Do not change `config/test-cadence.json`, the 60 s limit, or the shard count.
- Do not drop a test, an assertion, or a time limit of #1370 to resolve a conflict.
- Do not rewrite pushed history; merge `main` into the branch.
