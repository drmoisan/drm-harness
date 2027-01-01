# Task Check: [P2-T4]

Timestamp: 2026-12-31T17-03

## Changed files

- `.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1` and its bundle copy (byte-identical after the final format pass, `cmp` exit 0).
- `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.Tests.ps1` (one edit only: "defines the three seams" became "defines the four seams" and lists `Get-ParallelAdmissionStageTimingFile`).
- New `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.SchedulingMode.Tests.ps1`.
- New fixture tree `tests/fixtures/parallel_admission/stage-timing-tree/` with one object-root file each under `active/sample-1/evidence/other/`, `completed/sample-2/evidence/other/`, and `parallel/sample-run/evidence/other/`.

## Behavior

- Guarded import of `ParallelSchedulingInput.psm1`; parameters `-Flag`, `-DirectiveMode`, `-PlanPath`, and `-Mode` on the script and on `Invoke-ParallelAdmissionCli`.
- `scheduling-mode` and `estimate-durations` in the option table (no required option) and dispatch. An invalid `-Flag` or `-DirectiveMode` exits 1 with the failure prefix and the thrown message. A `-Mode` outside `safety_first` and `speed_first`, or a `-PlanPath` token not of the form `<issue_num>=<path>`, exits 2.
- New listing seam `Get-ParallelAdmissionStageTimingFile -Root`. Each path it returns is the root as given (less a trailing separator), then `/`, then the path relative to the resolved root with `/` separators, in ordinal order. A missing root returns no path.
- The `estimate-durations` wrapper passes the docs root, the listing seam, the `-PlanPath` tokens, and a read seam over `Read-ParallelAdmissionJsonText` of `Resolve-ParallelAdmissionPath`.
- `test-precedence` passes `-Mode` (default `safety_first`) to `Test-ParallelPrecedenceJustified`, together with the parsed config as `-Config` (the P2-T3 optional parameter that the speed-first repricing reads). `reuse-edges` passes `-Mode` through `Get-ParallelAdmissionRecordedEdge` to `Get-ParallelSchedulingRecordReuse`.
- `record` passes the entry's top-level `scheduling_mode` to `New-ParallelSchedulingRecord -SchedulingMode` only when the entry carries the key.
- The `.DESCRIPTION` names the two new subcommands and the four seams.

## Selection and rule

The test files that dot-source the changed entry script (`Invoke-ParallelAdmission.Tests.ps1`, `Invoke-ParallelAdmission.SchedulingMode.Tests.ps1`, `Invoke-ParallelAdmission.PrecedenceGate.Tests.ps1`), the manifest test that discovers every file of the folder (`ParallelAdmission.Manifest.Tests.ps1`), the wording test that reads the helper `.DESCRIPTION` (`parallel-scheduling-rule-wording.Tests.ps1`), the file-size gate (`FileSizePolicy.RepoGate.Tests.ps1`), and the push-down contract tests for the changed bundle path. The CI-only `Invoke-ParallelAdmission.Integration.Tests.ps1` is excluded.

## Static (PowerShell)

Command: PoshQC format (mcp__drm-harness__run_poshqc_format, scan folders .claude/lib/parallel-admission and tests/scripts/claude-lib/parallel-admission), then `sh SCRATCH/issue-1294-psstatic.sh SCRATCH/ps-files-p2t4.txt`
EXIT_CODE: 0
Output Summary: The first pass reported FORMAT_FINDINGS=0, PSSA_FINDINGS=0, and LEAKSCAN=PASS, but the format run had realigned the `$script:AdmissionRequiredOption` table in the source, leaving the bundle copy different. The bundle was re-copied and the loop restarted. The second pass: FORMAT_FINDINGS=0, PSSA_FINDINGS=0, LEAKSCAN=PASS, bundle byte-identical.

## Pester selection

Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.Tests.ps1 tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.SchedulingMode.Tests.ps1 tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.PrecedenceGate.Tests.ps1 tests/scripts/claude-lib/parallel-admission/ParallelAdmission.Manifest.Tests.ps1 tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1 tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1`
EXIT_CODE: 0
Output Summary: 353 tests, 0 failures (Invoke-ParallelAdmission.Tests.ps1 90, SchedulingMode 20, PrecedenceGate 5, Manifest 5, wording 228, FileSizePolicy 5). Invoke-ParallelAdmission.ps1 line coverage 271/280 (96.79%) in this selection run (not gate evidence). The run was repeated after the format restart, with the same result.

## pytest selection (push-down)

Command: `env -u VIRTUAL_ENV sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py`
EXIT_CODE: 0
Output Summary: 34 passed.

## Acceptance

- Cases (a) to (h) of the task are in `Invoke-ParallelAdmission.SchedulingMode.Tests.ps1` and pass. Case (e) runs the unmocked listing seam over the committed tree with a relative root, an absolute root, and a missing root. In it, `estimate-durations` with only the docs-root and read seams mocked reads exactly the `active/` and `completed/` files.
- Post-change sizes: `Invoke-ParallelAdmission.ps1` 774 lines (711 before, +63), bundle copy 774, `Invoke-ParallelAdmission.Tests.ps1` 756, new test file 247; each is at or below 800.
