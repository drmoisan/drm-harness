# Coverage record of the remediation cycle (issue #1327, cycle 1, [P2-T1])

Timestamp: 2027-01-01T19-04
Command: read of `artifacts/pester/powershell-coverage.xml` written by the P1-T7 remediation gate run (`python3 SCRATCH/issue-1327-pester-read.py` on the LINE counters of the two source files), and a line count of four files (`sh SCRATCH/issue-1327-r1-static.sh`, which counts with `Get-Content`, and `wc -l`, which agree)
EXIT_CODE: 0
Output Summary: commit under test 52834a996. Line coverage of `.claude/hooks/ux-write-boundary-command.ps1`: 195 covered of 195 total (100.00%). Line coverage of `.codex/hooks/ux-write-boundary-command.ps1`: 195 covered of 195 total (100.00%). Both are at or above the 85% line threshold and show no drop against the figures before the cycle (138 of 138, 100.00%, each). The 57 added executable lines of each copy are all covered. Each of the four files counted is below the 500-line guidance tier.

## Line coverage of the changed production file

| File | Before the cycle (`baseline-citation` of P0-T2) | After the cycle (P1-T7 run) | Threshold | Result |
| --- | --- | --- | --- | --- |
| `.claude/hooks/ux-write-boundary-command.ps1` | 138 of 138, 100.00% | 195 of 195, 100.00% | 85% line | met; no drop |
| `.codex/hooks/ux-write-boundary-command.ps1` | 138 of 138, 100.00% | 195 of 195, 100.00% | 85% line | met; no drop |

PowerShell has no branch-coverage measurement (Pester), so only the line threshold applies. The two bundle copies are byte-identical to these files and are not loaded by a suite. The coverage file of a selection run covers the selection only, so no repo-wide figure is read from it; the repo-wide comparison is that of the final pass before the cycle.

## Logical line counts

| File | Lines before the cycle | Lines after the cycle | Guidance tier (500) |
| --- | --- | --- | --- |
| `.claude/hooks/ux-write-boundary-command.ps1` | 312 | 415 | below |
| `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` | 286 | 453 | below |
| `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` | 348 | 361 | below |
| `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` | 379 | 392 | below |
