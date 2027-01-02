Timestamp: 2027-01-02T01-06
Command: SCRATCH scripts over the original helper and module copies: issue-1307-snap-epic.ps1 and issue-1307-snap-br.ps1 (two runs each), issue-1307-trace-epic.ps1 and issue-1307-trace-br.ps1 (two traced runs each, one profiled run), and `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the two files>` without coverage
EXIT_CODE: 0
Output Summary: both snapshots are equal over two runs; 456 suites; traced guard total 91.59 s (larger of two runs), traced speed_first case 11.63 s; the launcher run has 949 cases, 0 failed, 0 skipped.

Local times are ratios only. Other work was running on the host (load average 6 to 10).

## Snapshots

| Snapshot | Content | Run 1 SHA-256 | Run 2 |
|---|---|---|---|
| Epic guard | 456 suites of both surfaces, 20802 lines | `16cbb566462e592acb10c4ba895c0607ac8b3d5dc550e4ee43c43246c5ad750f` | equal |
| Blast radius | 1055 lines, 325 edges, 79 tolerated overlaps, 607 detections, both scheduling modes | `e8e434526f9875be5d7a814c956609848d3fdb5ae5db3a8bceaedca57509c4ff` | equal |

The saved suite list has SHA-256 `996f2978e1afb64f5a774813c501746157b3e914f9759822983381e4bad04878`.

Lines of the epic guard snapshot by kind: block 483, census 456, closure 12599, finding 8, finding-all 8, finding-default 1267, lib 25, literal 619, probe-seam 772, reference 581, requirement 1608, seam 1843, spawn 17, variable 60.

## Traced figures (DD-6), seconds

| Part | Run 1 | Run 2 | Before figure |
|---|---|---|---|
| BeforeAll | 68.57 | 69.18 | 69.18 |
| AC-4 rows | 16.11 | 16.07 | 16.11 |
| AC-6 rows | 2.04 | 2.12 | 2.12 |
| AC-5 rows | 4.26 | 4.21 | 4.26 |
| Sum | 90.98 | 91.59 | 91.59 |
| `speed_first` case, harness-learnings-2026-11-09 | 11.63 | 11.40 | 11.63 |
| `safety_first` case, same run | 6.14 | 4.77 | 6.14 |

## Attribution by function (one profiled run, inclusive seconds, total 96.33)

- Get-EpicStateIsolationHookReference s=72.62 calls=473
- Get-EpicStateIsolationVariableBinding s=61.85 calls=3945
- Get-EpicStateIsolationReferenceRecord s=32.91 calls=3430
- Get-EpicStateIsolationBlockContext s=7.46 calls=2449
- Get-EpicStateParsedSource s=5.05 calls=2453
- Get-EpicStateHookLiteral s=3.88 calls=946
- Get-EpicStateFileSeamCensus s=3.74 calls=12599
- Get-EpicStateLoadedSourceClosure s=3.69 calls=456
- Get-EpicStateClosureSuccessor s=2.72 calls=12599
- Get-EpicStateIsolationPairFinding s=1.29 calls=1002
- Get-EpicStateLibraryDirectory s=0.63 calls=456

The `speed_first` attribution is the preflight measurement: `Test-SpeedFirstModuleReadOnly` takes 9.1 s of a profiled 11.0 s in 120 calls.

## R13 figures (launcher, no coverage, 2 workers), seconds

| File | Cases | Seconds | In the cases | Outside the cases (Describe BeforeAll) | Slowest cases |
|---|---|---|---|---|---|
| enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1 | 937 | 35.393 | 10.85 (AC-4 8.03, AC-5 1.57, AC-6 1.15) | 24.54 | 1.20, AC-5 row of the Codex hooks |
| BlastRadius.HistoricalRuns.Tests.ps1 | 12 | 14.331 | 14.3 | - | 5.10, speed_first harness-learnings; 2.38, tolerance 0 followups |
