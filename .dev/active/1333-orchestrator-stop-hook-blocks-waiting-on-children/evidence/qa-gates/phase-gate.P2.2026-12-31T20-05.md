# Phase gate: Phase 2 (P2-T7)

Timestamp: 2026-12-31T19-50
Command: sh SCRATCH/issue-1333-static.sh gate2; run-test-suite.sh pytest <pytest contract selection>; run-test-suite.sh jest-extension <Jest contract selection>; run-test-suite.sh pester -TestPath <Pester selection>
EXIT_CODE: 0
Output Summary: one clean pass with zero failures. Pester: 5215 passed, 0 failed. pytest: 299 passed, 0 failed. Jest: 157 passed, 0 failed. Every RC and PH row passes.

The gate ran before `origin/main` was merged.

## Static stages

| Stage | Exit code | Result |
|---|---|---|
| Format (`Invoke-PoshQCFormat`) | 0 | 1140 files, 0 rewritten, tree unchanged |
| Lint (`Invoke-PoshQCAnalyze`) | 0 | 0 findings |
| Leak scan (`Invoke-PoshQCLeakScan`) | 0 | 989 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures |
| `Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |

## Unit stage

| Run | Started | Exit code | Passed | Failed |
|---|---|---|---|---|
| pytest contract selection, 16 files | 2026-12-31T19-53 | 0 | 299 | 0 |
| Jest contract selection, 7 files | 2026-12-31T19-55 | 0 | 157 | 0 |
| Pester selection, 104 files, 4 workers, 604.94 seconds | 2026-12-31T19-55 | 0 | 5215 | 0 |

Each run completed on its first attempt; no queue timeout occurred.

Union and rule: the three selections of the plan's `## Test Selections`. The Pester list was built from the worktree: the named suites and wildcards, every `*.RepoGate.Tests.ps1` file under `tests/`, and every `.Tests.ps1` file under `tests/` whose text contains `execution-environment`, `core.json`, or `pack-manifests`. It includes every test selection of P2-T1 to P2-T6.

A phase gate measures no coverage; the final gate records it.

## Correction of an earlier label

The Phase 1 gate artifact lists the stage with 989 files and 81 findings as "Push-down privacy scan". That stage is the leak scan, `Invoke-PoshQCLeakScan`. The figures in that artifact are correct.
