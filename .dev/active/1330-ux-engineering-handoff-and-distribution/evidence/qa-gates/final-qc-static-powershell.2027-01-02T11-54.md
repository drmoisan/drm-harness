# Final QC: PowerShell static steps of remediation cycle 1 (issue #1330)

Timestamp: 2027-01-02T11-54
Head: a4441980801bc785a15416338eae73a7bf64952a
Command: the steps below, run on a clean tree
EXIT_CODE: 0

| Step | Run at | EXIT_CODE | Findings |
| --- | --- | --- | --- |
| `Invoke-PoshQCFormat` with a non-writing `WriteFile` seam (check mode) | 2027-01-02T11-41 | 0 | 1343 files, 0 to change |
| `Invoke-ScriptAnalyzer` with `scripts/powershell/PoshQC/settings/pssa.settings.psd1` | 2027-01-02T11-42 | 0 | 1343 files, 0 |
| `Invoke-PoshQCLeakScan` | 2027-01-02T11-43 | 0 | 1160 files, 82 matches: 80 exempt, 2 allowlisted, 0 failures |
| `Invoke-Formatter` and `Invoke-ScriptAnalyzer` over the tracked PowerShell files outside the PoshQC scan | 2027-01-02T11-43 | 0 | 995 files, 0 to change, 0 findings |
| `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` | 2027-01-02T11-43 | 0 | no drift |

Output Summary: 0 findings in every step. `git status --porcelain` was empty after the steps.
