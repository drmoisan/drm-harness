Timestamp: 2027-01-01T08-00
Command: read artifacts/pester/powershell-coverage.xml and artifacts/python/coverage.json of the final gate runs
EXIT_CODE: 0
Output Summary: every local coverage condition is met. The no-drop part of AC-20 is decided in CI.

| Suite | Baseline source | Baseline | Final local run | Threshold |
|---|---|---|---|---|
| pester, repository line | CI merge base, run 53097571034 | 97.23% | 97.15% | 85%: met |
| pester, hook file line | CI merge base, run 53097571034 | 94.7% | 94.81% (128 of 135) | 85%: met |
| pytest, repository line | CI merge base, run 53097571034 | 98.01% | 98.01% | 85%: met |
| pytest, repository branch | CI merge base, run 53097571034 | 95.54% | 95.54% | 75%: met |

- Applied branch, both suites: CI baseline. Local drop comparison: N/A - CI baseline; judged CI against CI at S9. The baseline figures above are for information, so the difference in the repository-wide Pester line figure is not a verdict.
- Hook file: `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1`.
- Warning writer: line 243 covered. Parent branch: lines 286 and 287 covered. Item branch: lines 384 and 385 covered. All executable changed lines are covered.
- Lines not covered: 172 to 176, 179, and 180. This change did not modify them.
- New failing tests: none in either suite.
