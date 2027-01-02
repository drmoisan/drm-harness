# Coverage and file size after the remediation gate (issue #1327, [P3-T1])

Timestamp: 2027-01-01T23-45
Command: read of `artifacts/pester/powershell-coverage.xml` written by the P2-T9 run (`sh SCRATCH/issue-1327-r3-read.sh ux-write-boundary-command enforce-ux-write-boundary`, which reads the LINE counters of the named source files), and a line count of each file with `Get-Content` (`sh SCRATCH/issue-1327-r3-static.sh -List SCRATCH/issue-1327-r3-all-files.txt`)
EXIT_CODE: 0
Output Summary: each changed production file is at or above the 85% line threshold in both hook trees, and no figure of the parser file or of an entry file is below its figure before the cycle (`remediation-baseline/baseline-citation.2027-01-01T22-19.md`). The scan file is new and is at 100.00%. PowerShell has no branch-coverage gate. Each of the eight counted files has fewer than 500 lines.

## Line coverage (P2-T9 run, commit 761d3d1fb)

| File | Before the cycle | After | Change | Threshold 85% |
| --- | --- | --- | --- | --- |
| `.claude/hooks/ux-write-boundary-command.ps1` | 226 / 226 = 100.00% | 223 / 223 = 100.00% | none | met |
| `.codex/hooks/ux-write-boundary-command.ps1` | 226 / 226 = 100.00% | 223 / 223 = 100.00% | none | met |
| `.claude/hooks/ux-write-boundary-command-scan.ps1` | new file | 148 / 148 = 100.00% | n/a | met |
| `.codex/hooks/ux-write-boundary-command-scan.ps1` | new file | 148 / 148 = 100.00% | n/a | met |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 116 / 122 = 95.08% | 117 / 123 = 95.12% | +0.04 points | met |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 118 / 127 = 92.91% | 119 / 128 = 92.97% | +0.06 points | met |

The count of uncovered lines of the two entry files is unchanged (6 and 9); the cycle added one covered line to each (the guarded dot-source of the scan file).

## Logical line counts

| File | Lines | Below 500 |
| --- | --- | --- |
| `.claude/hooks/ux-write-boundary-command.ps1` (`SOURCE`) | 493 | yes |
| `.claude/hooks/ux-write-boundary-command-scan.ps1` (`SCAN`) | 369 | yes |
| `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` (`CMD`) | 493 | yes |
| `tests/scripts/claude-hooks/ux-write-boundary-command-scan.Tests.ps1` (`ST`) | 291 | yes |
| `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1` (`PT`) | 119 | yes |
| `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Cases.ps1` (`PC`) | 229 | yes |
| `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` (`CT`) | 423 | yes |
| `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` (`XT`) | 455 | yes |

`SOURCE` and `CMD` are 7 lines below the bound that `ux-write-boundary.Parity.Tests.ps1` asserts for the twins; a later change to either needs a split first.
