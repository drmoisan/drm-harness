# Coverage record of the remediation cycle (issue #1327, cycle 2, [P2-T1])

Timestamp: 2027-01-01T20-44
Command: read of `artifacts/pester/powershell-coverage.xml` written by the P1-T7 remediation gate run (`sh SCRATCH/issue-1327-r2-cov.sh`, which reads the LINE counters of the two source files), and a line count of four files (`sh SCRATCH/issue-1327-r1-static.sh`, which counts with `Get-Content`)
EXIT_CODE: 0
Output Summary: commit under test 569e0b95d. Line coverage of `.claude/hooks/ux-write-boundary-command.ps1`: 226 covered of 226 total (100.00%). Line coverage of `.codex/hooks/ux-write-boundary-command.ps1`: 226 covered of 226 total (100.00%). Both are at or above the 85% line threshold and show no drop against the figures before the cycle (195 of 195, 100.00%, each). The 31 added executable lines of each copy are all covered. Each of the four files counted is below the 500-line guidance tier.

## Line coverage of the changed production file

| File | Before the cycle (`baseline-citation` of P0-T2) | After the cycle (P1-T7 run) | Threshold | Result |
| --- | --- | --- | --- | --- |
| `.claude/hooks/ux-write-boundary-command.ps1` | 195 of 195, 100.00% | 226 of 226, 100.00% | 85% line | met; no drop |
| `.codex/hooks/ux-write-boundary-command.ps1` | 195 of 195, 100.00% | 226 of 226, 100.00% | 85% line | met; no drop |

PowerShell has no branch-coverage measurement (Pester), so only the line threshold applies. The two bundle copies are byte-identical to these files and are not loaded by a suite. The coverage file of a selection run covers the selection only, so no repo-wide figure is read from it; the repo-wide comparison is that of the final pass before the cycle and of integration CI.

## Logical line counts

| File | Lines before the cycle | Lines after the cycle | Guidance tier (500) |
| --- | --- | --- | --- |
| `.claude/hooks/ux-write-boundary-command.ps1` (`SOURCE`) | 415 | 479 | below |
| `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` (`CMD`) | 453 | 492 | below |
| `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` (`CT`) | 361 | 406 | below |
| `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` (`XT`) | 392 | 438 | below |

`SOURCE` has 21 lines and `CMD` has 8 lines below the tier. A later addition of that size would reach it; a split would be a part file outside the spec inventory.
