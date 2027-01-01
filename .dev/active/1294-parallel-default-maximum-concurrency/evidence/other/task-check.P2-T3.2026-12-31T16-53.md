# Task Check: [P2-T3]

Timestamp: 2026-12-31T16-53

## Changed files

- `.claude/lib/parallel-admission/ParallelAdmissionPrecedenceGate.psm1` and its bundle copy (byte-identical, `cmp` exit 0).
- `tests/scripts/claude-lib/parallel-admission/ParallelAdmissionPrecedenceGate.Tests.ps1`.

## Behavior

`Test-ParallelPrecedenceJustified` gains `-Mode` (ValidateSet `safety_first`, `speed_first`; default `safety_first`, behavior unchanged) and an optional `-Config`. Under `speed_first`, a recorded edge counts unless it is a hard edge whose recorded estimates do not meet the rule (no class is hard under `speed_first`). A non-edge pair with radii and a config is repriced by `Get-BlastRadiusSpeedFirstPairDecision`, using the item bands, `estimated_minutes`, access lists, and `duration_estimates.remediation_minutes`. A repriced edge is accepted, and otherwise the `precedence_not_justified` message reports the speed-first cost and gain. Without radii or a config, the recorded estimates apply. A pair that is not a detected conflict, or a record without a benefit, reports the shorter remaining time (`estimated_minutes`, else the band duration). The module now imports `BlastRadiusSpeedFirst.psm1` (already in `core.json`) without `-Force`, after the scheduling module loads it.

## Selection and rule

The mirrored test file of the changed module (`ParallelAdmissionPrecedenceGate.Tests.ps1`), the test file that drives the module through the entry script (`Invoke-ParallelAdmission.PrecedenceGate.Tests.ps1`), and the push-down contract tests that read the changed bundle path and its `$PSScriptRoot` imports (`test_push_down_pack_manifest_dependency_closure.py`, `test_push_down_claude_resource_contracts.py`).

## Static (PowerShell)

Command: PoshQC format (mcp__drm-harness__run_poshqc_format, scan folders .claude/lib/parallel-admission and tests/scripts/claude-lib/parallel-admission), then `sh SCRATCH/issue-1294-psstatic.sh SCRATCH/ps-files-p2t3.txt`
EXIT_CODE: 0
Output Summary: FORMAT_FINDINGS=0, PSSA_FINDINGS=0, LEAKSCAN=PASS. The bundle copy stayed byte-identical after the format run.

## Pester selection

Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/parallel-admission/ParallelAdmissionPrecedenceGate.Tests.ps1 tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.PrecedenceGate.Tests.ps1`
EXIT_CODE: 0
Output Summary: 26 tests, 0 failures (the existing cases unchanged plus 11 new speed_first cases). ParallelAdmissionPrecedenceGate.psm1 line coverage 82/82 (100%) in this selection run (not gate evidence).

## pytest selection (push-down)

Command: `env -u VIRTUAL_ENV sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`
EXIT_CODE: 0
Output Summary: 32 passed.

## Acceptance

- AC-14 rejection: under `-Mode speed_first`, a `kind: "cost"` entry for the read-only shared-surface tolerated pair is rejected with `precedence_not_justified`, and the message reports the speed-first estimates (merge time 0, gain 20 from `estimated_minutes`). The CLI `test-precedence -Mode` pass-through is P2-T4.
- Existing cases in both Pester files pass unchanged (default mode).
- File sizes: module 314 lines; test file 248 lines.
