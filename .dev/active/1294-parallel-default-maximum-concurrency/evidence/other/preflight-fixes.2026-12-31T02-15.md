# Preflight Fixes — Issue #1294 (round four)

Timestamp: 2026-12-31T02-15
Plan: .dev/active/1294-parallel-default-maximum-concurrency/plan.2026-12-30T19-37.md
Validator: `scripts/dev_tools/validate_orchestration_artifacts.py plan` (branch-current, Poetry), EXIT_CODE: 0 before and after the fix.

## Round-Three Defects Re-Checked

- [P2-T4] test-file placement: resolved. `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.Tests.ps1` measures 756 lines and receives only the edit of the case "defines the three seams"; every new case goes into the new `Invoke-ParallelAdmission.SchedulingMode.Tests.ps1`.
- [P2-T4]/[P5-T7] AC-13 path form: resolved. `Get-ParallelAdmissionStageTimingFile -Root` returns the `-Root` value as given joined with the relative path; `Get-ParallelAdmissionDocsRoot` returns the relative `Root` of `Resolve-DevelopmentDocsRoot` (`.dev` for this repository, `docs/features` by default). Case (e) over the committed `stage-timing-tree/` fixture fails for an absolute or `FullName` form, and P5-T7 requires `stage_sources.review` to be `measured` on the working tree.

## File-Size Headroom

Measured with `wc -l` on the worktree: `Invoke-ParallelAdmission.ps1` 711 (bundle copy 711), `Invoke-ParallelAdmission.Tests.ps1` 756, `_blast_radius_scheduling.py` 663, `jest.config.cjs` 699, `parallel-state-records.ts` 658, `parallel_manifest_contract.py` 600, `_parallel_state_records.py` 581, `BlastRadiusScheduling.psm1` 542, `ParallelAdmissionPrecedence.psm1` 513, `ParallelDrift.psm1` 476; every other extended code or test file is below 500 (largest: `test_parallel_manifest_contract.py` 497, `parallel_drift_detection.py` 475). JSON files such as `core.json` (544) are outside the file-size allowlist of `Test-FileSizeCoveredPath`.

## Fixes Applied In Place

1. [P5-T7] Factual correction of the supporting parenthetical. The text stated that attempt-1 `S7_feature_review` entries exist in object-root files carrying `issue` for seven distinct issues, including 1145 and 1153. A read of the `.dev/active/**/evidence/other/` and `.dev/completed/**/evidence/other/` stage-timing files (latest-stamped file per issue, attempt 1, ordered timestamps) shows 1145 and 1153 carry `issue-num`, and 29 distinct issues supply a sample across `issue` and `issue-num`. Change: the parenthetical now states that the entries are carried by `issue` or `issue-num` for more than five distinct issues and lists the seven issues as examples. The asserted outcome (`stage_sources.review` is `measured` in both runs) is unchanged.

## Substantive Defects Returned

None.
