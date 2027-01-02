# Final QC, static stages: PowerShell

Timestamp: 2027-01-02T08-21
Command: sh SCRATCH/static-all.sh (PowerShell part)
EXIT_CODE: 0
Output Summary: every step exits 0, no file changed, and the working tree stayed clean.

Head: ed9410edc1401396c9a34c379453645b2b1a18fb

| Step | Command | Exit code | Findings |
| --- | --- | --- | --- |
| Format | `Invoke-PoshQCFormat` in check form | 0 | 1311 files, 0 need formatting |
| Analyze | `Invoke-ScriptAnalyzer` with `pssa.settings.psd1` | 0 | 1311 files, 0 findings |
| Leak scan | `Invoke-PoshQCLeakScan` | 0 | 1137 test files, 0 failures (82 findings: 80 exempt, 2 allowlisted) |
| Files outside the PoshQC scan | `Invoke-Formatter`, `Invoke-ScriptAnalyzer` | 0 | 989 files, 0 drift, 0 findings |
| Generation | `Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |

The same stages also ran on commit 6e807f5a8, before the test gate; only evidence files and the plan changed between the two runs.
