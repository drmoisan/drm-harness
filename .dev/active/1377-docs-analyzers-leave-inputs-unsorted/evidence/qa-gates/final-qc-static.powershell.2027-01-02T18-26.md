# Final QC, static stages for PowerShell (issue #1377)

Timestamp: 2027-01-02T18-24
Head: 183f0226b
Command: `pwsh -NoProfile -File SCRATCH/issue-1377-static.ps1` (imports `PoshQC` and runs `Invoke-PoshQCFormat`, `Invoke-PoshQCAnalyze`, and `Invoke-PoshQCLeakScan` over the repository)
EXIT_CODE: 0

| Step | EXIT_CODE | Files | Result |
| --- | --- | --- | --- |
| `Invoke-PoshQCFormat` (write mode) | 0 | 1351 | 0 rewritten; `git status --porcelain` is equal before and after |
| `Invoke-PoshQCAnalyze` | 0 | 1343 | 0 findings |
| `Invoke-PoshQCLeakScan` | 0 | 1168 | 0 failures (82 findings: 80 exempt, 2 allowlisted, as in the baseline) |
| `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` | 0 | n/a | no drift |

Output Summary: PASS. No finding and no file change. The nine copies need no refresh.

This is the second pass of the loop. The first pass (18:14 UTC) had the same results. The loop restarted because one test in the first full Pester run failed for a host reason; `final-qc-pester` states it. No file changed between the two passes.
