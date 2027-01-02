# Static baseline: PowerShell (issue #1330)

Timestamp: 2027-01-02T09-12
Head: 12cb815cc4ea7bd85cf765070849dc6dbef35305 (the later commits of Phase 0 add evidence files only)
Source: the static stages of the sync check, run once on this tree before any source file changed
Command: `pwsh -NoProfile -File SCRATCH/issue-1330-static-ps.ps1 -Root <worktree>`, which runs the steps below
EXIT_CODE: 0

| Step | Run at | EXIT_CODE | Findings |
| --- | --- | --- | --- |
| `Invoke-PoshQCFormat` with a non-writing `WriteFile` seam (check mode) | 2027-01-02T09-08 | 0 | 1311 files, 0 to change |
| `Invoke-ScriptAnalyzer` with `scripts/powershell/PoshQC/settings/pssa.settings.psd1` | 2027-01-02T09-08 | 0 | 1311 files, 0 |
| `Invoke-PoshQCLeakScan` | 2027-01-02T09-09 | 0 | 1137 files, 82 matches: 80 exempt, 2 allowlisted, 0 failures |
| `Invoke-Formatter` and `Invoke-ScriptAnalyzer` over the tracked PowerShell files outside the PoshQC scan | 2027-01-02T09-09 | 0 | 989 files, 0 to change, 0 findings |
| `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` | 2027-01-02T09-10 | 0 | no drift |

Output Summary: 0 findings in every step. The leak scan warns that the configured folder `tests/powershell` does not exist.
