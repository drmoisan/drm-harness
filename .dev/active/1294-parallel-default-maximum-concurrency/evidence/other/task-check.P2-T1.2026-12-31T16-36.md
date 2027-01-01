# Task Check: [P2-T1]

Timestamp: 2026-12-31T16-36

## Static (PowerShell)

Command: PoshQC format (mcp__drm-harness__run_poshqc_format, scan folders .claude/lib/parallel-admission and tests/scripts/claude-lib/parallel-admission), then `pwsh -NoProfile -File SCRATCH/issue-1294-ps-static.ps1 -Root <worktree> -ListFile SCRATCH/ps-files-p2t1.txt`
EXIT_CODE: 0
Output Summary: FORMAT_FINDINGS=0, PSSA_FINDINGS=0, LEAKSCAN=PASS after one restart. The first pass reported 10 findings: PSUseOutputTypeCorrectly on two private helpers, and PSUseShouldProcessForStateChangingFunctions, PSUseSingularNouns and PSReviewUnusedParameter in test helpers. Fixed by renaming the helpers to Get- and correcting the OutputType declarations.

## Pester selection

Command: `PATH=<worktree>/.venv/bin:$PATH sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/parallel-admission/ParallelSchedulingInput.Tests.ps1 tests/scripts/claude-lib/parallel-admission/ParallelAdmission.Manifest.Tests.ps1`
EXIT_CODE: 0
Output Summary:
- 29 tests, 0 failures. ParallelSchedulingInput.psm1 line coverage is 112/112 (100%).
- An earlier run exited 75 (queue timeout, lock held by another worktree) and was re-run.
- A second earlier run failed 7 tests on a `[System.IO.Path]::GetFileName` argument parse. Fixed in the module and re-run clean.

## pytest selection (push-down)

Command: `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py`
EXIT_CODE: 0
Output Summary: 34 passed. One earlier exit 75 (queue timeout) was re-run.

## Acceptance

- The new module exports Resolve-ParallelSchedulingMode, Get-ParallelRecordedSchedulingMode, Get-ParallelPlanTaskCount, Get-ParallelStageMedian, Get-ParallelDurationEstimate, Select-ParallelStageTimingPath, Invoke-ParallelSchedulingModeCommand and Invoke-ParallelDurationEstimateCommand.
- The bundle copy is byte-identical (`cmp` exit 0). core.json lists `.claude/lib/parallel-admission/ParallelSchedulingInput.psm1` once.
- File sizes: module 394 lines; test 305 lines.
