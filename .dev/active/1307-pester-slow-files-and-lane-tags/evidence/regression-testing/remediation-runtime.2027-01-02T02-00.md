Timestamp: 2027-01-02T02-00
Command: compiled from remediation-before, remediation-after-epic-guard, remediation-after-blast-radius, and the JUnit figures of CI runs 53187705660 and 53218578094 in remediation-inputs.2027-01-02T00-14.md
EXIT_CODE: 0
Output Summary: both traced targets are met (guard 10.6-fold, speed_first case 5.2-fold). The CI figures of the changed state are pending. No cell is an estimate.

CI columns are testsuite seconds with coverage. Local columns are valid as ratios only, because the host is shared and the local host is not the CI host.

| File | CI run 53187705660 (baseline) | CI run 53218578094 (before this cycle) | R13 before | R13 after | R13 ratio | New PR-head CI run |
|---|---|---|---|---|---|---|
| `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` | 333.5 | 330.2 | 35.393 | 6.988 | 5.1 | pending CI |
| `BlastRadius.HistoricalRuns.Tests.ps1` | 99.3 | 61.2 | 14.331 | 10.975 | 1.3 | pending CI |

| Traced part, seconds, both states at the same host load | Before | After | Ratio | Target |
|---|---|---|---|---|
| Guard, sum of BeforeAll, AC-4, AC-5, and AC-6 | 78.68 | 7.40 | 10.6 | 8 |
| Guard, BeforeAll | 59.74 | 3.63 | 16.5 | - |
| Guard, AC-4 rows | 13.77 | 3.89 | 3.5 | - |
| speed_first case of harness-learnings-2026-11-09 | 9.32 | 1.78 | 5.2 | 3 |

## DD-6 decisions

- Guard: target met. The R1 decision input stayed at or above 60 after the implementation, so the one further pass was made in the same helper files. The input remained above 60, so the residual below is recorded and no further pass is made.
- Blast radius: target met and the R1 decision input is below 60. No further pass, no residual.

## Residual

The guard is not shown to be below 60 s in CI by the local rule. The measured remaining time and its attribution by function are in remediation-after-epic-guard: 7.40 s traced and 6.988 s in the launcher. The largest parts are the hook references (2.94 s of a profiled 7.79 s), the suite states with their closures (1.74 s), and the first parse of the sources (1.37 s). The new PR-head run decides AC-17.
