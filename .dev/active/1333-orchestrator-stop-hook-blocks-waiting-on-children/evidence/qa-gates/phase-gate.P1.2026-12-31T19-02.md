# Phase gate: Phase 1 (P1-T3)

Timestamp: 2026-12-31T18-50
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <union of the P1 selections, 9 files>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 840 passed, 96 failed. All 96 failures are the expected failures of P1-T1 (62) and P1-T2 (34); no other test failed.

Union: the test selections of P1-T1 and P1-T2 (the two new suites) plus the seven `enforce-gate-suites.EpicStateIsolation*.Tests.ps1` files that read the test tree. Workers: 4; wall clock 649.59 seconds. The pytest and Jest unions are empty: no selected tests.

## Static stages (before the test run)

| Stage | Exit code | Result |
|---|---|---|
| Format (PoshQC formatter) | 0 | 1140 files, 0 rewritten |
| PSScriptAnalyzer | 0 | 0 findings |
| Push-down privacy scan | 0 | 989 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures |
| `Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |

## Failures by name

- `subagentstop-running-child.Tests.ps1`: all 62 cases of RC-1 (3), RC-2 (3), RC-3 (1), RC-4 (8), RC-5 (5), RC-6 (17), RC-7 (5), RC-8 (7), RC-9 (7), RC-10 (1), RC-11 (1), RC-12 (3), RC-13 (1), as named in `evidence/regression-testing/fail-before-running-child.2026-12-31T18-41.md`.
- `validate-orchestrator-output.PauseAndHalt.Tests.ps1`: PH-1 (4), PH-2 (1), PH-3 when the metadata reader throws (1), PH-7 (2), PH-8 (1), PH-9 (1), PH-11 (7), PH-12 (2), PH-13 (1), PH-15 (8), PH-16 (1), PH-17 (1), PH-18 (4), as named in `evidence/regression-testing/fail-before-pause-and-halt.2026-12-31T18-49.md`.

## Conditions

From 2026-12-31T18-36 the suites run with `XDG_STATE_HOME` set to the worktree's `artifacts/test-state` folder, on the coordinator's direction (owner directive OD-2), so the suite lock is per worktree. Other worktrees run suites at the same time, so durations are longer than at baseline.
