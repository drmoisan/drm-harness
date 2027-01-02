# Remediation Inputs: two outlier files above the limit (Issue #1307)

Timestamp: 2027-01-02T00-14
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: design
Issue: 1307
Base: main
Head: e5f524bec8c8c994fa8be3ff38353a0d4cd4d403
Source: `policy-audit.2027-01-02T00-14.md`, `code-review.2027-01-02T00-14.md`, and `feature-audit.2027-01-02T00-14.md` in this folder
Green workflow run for the changed `_poshqc.yml`: https://github.com/drmoisan/drm-harness/actions/runs/53218578094 (conclusion success, head SHA equal to the reviewed head)

The path is full because the first correction needs a file that is not in the branch diff (`tests/scripts/claude-hooks/EpicStateIsolation.HookReference.Helpers.ps1`) and needs a design decision. This review creates no plan file; `atomic-planner` writes it from these inputs.

## Finding CR-1

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the cause is repeated syntax-tree work in test helper files of this repository, and no external dependency is involved.
Finding-Scope: design

- Location: `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`, `Describe` `BeforeAll` and the AC-4 rows; `Get-EpicStateIsolationVariableBinding` and the other `FindAll` callers in `EpicStateIsolation.HookReference.Helpers.ps1`, `EpicStateIsolation.Helpers.ps1`, and `EpicStateIsolation.Compliance.Helpers.ps1`.
- Observed: 330.2 s in CI run 53218578094; 333.5 s in the baseline run. AC-17 requires less than 60 s.
- Distribution in CI: AC-4 rows 67.9 s, AC-5 rows 13.7 s, AC-6 rows 11.3 s, about 237 s outside the cases.
- Local work of the same functions, measured by the reviewer over 456 suites: variable-load report 26.5 s, compliance 7.7 s. With a prototype index of variable bindings per syntax tree: 14.1 s and 6.7 s, with identical output. The index is therefore necessary but not sufficient.
- Lead: `FindAll` calls a PowerShell predicate for every node. `HookGraphEdgeVisitor` in `tests/scripts/claude-runtime/HookDependencyGraph.Helpers.ps1`, added by this branch, replaced such walks; together with its memos it took `hook-imported-modules-no-stdout.Tests.ps1` from 255.0 s to 13.9 s in CI. Local times understate this cost.

Required result: the file is below 60 s in the PR-head CI run, with margin. The findings, report lines, scanned files, and `Should` lines are unchanged, and the `Memo` and `HookReference` suites pass without an assertion edit.

## Finding CR-2

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the cause is repeated evaluation in a module that this branch already changes, and the output can stay identical.
Finding-Scope: contained

- Location: `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1`; `Test-MergeablePath`, `Get-NonMergeablePathEntry`, and `Get-OverlappingPathPair` in `.claude/lib/blast-radius/BlastRadiusConflict.psm1`, and its bundle copy.
- Observed: 61.2 s in CI run 53218578094; 99.3 s in the baseline run. The case for the `speed_first` section of `harness-learnings-2026-11-09` takes 27.1 s.
- Cause: the memo of this branch builds a key over the complete pattern list on every call. For 8 items, one `speed_first` evaluation makes 11,283 calls of `Test-MergeablePath`, filters 112 lists although there are 8 items, and makes 224 calls of `Get-OverlappingPathPair`.

Required result: the file is below 60 s in the PR-head CI run, with margin. Verdicts, edges, overlap order, and the R17 key properties (ordinal, unambiguous, empty after a `-Force` import) are unchanged. New tests show that a second evaluation of an equal list does no new work.

## Verification

1. Launcher `pester` selection: the epic-state guard suites, the blast-radius suites, and the new tests.
2. Byte comparison of the guard report lines and of the conflict edges before and after the change.
3. `Invoke-TestCadence.ps1 diagnose -Suite pester -RunId <new PR-head run>` reports `LANES_OK` and `OUTLIERS_OK`. Record the output and the per-file times under `evidence/regression-testing/`; this also completes AC-16.

## Do Not Do

- Do not change `config/test-cadence.json`, the 60 s limit, the shard count, or a shard weight.
- Do not split, reorder, or re-lane either file.
- Do not remove a row, reword an assertion, or reduce the set of scanned files or replayed runs.
- Do not include CR-3 to CR-6 in this cycle, unless the planner needs the same file.
