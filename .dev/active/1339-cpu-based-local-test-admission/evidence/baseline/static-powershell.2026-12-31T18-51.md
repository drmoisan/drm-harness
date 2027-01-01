# PowerShell static baseline (P0-T1)

Timestamp: 2026-12-31T18-51
Command: sh SCRATCH/issue-1339-static-ps.sh (Invoke-PoshQCFormat, Invoke-PoshQCAnalyze, Invoke-PoshQCLeakScan, Invoke-HarnessGeneration.ps1 -Check, each with the worktree root)
EXIT_CODE: 0
Output Summary: all four checks pass; no file was rewritten.

| Check | Exit code | Finding count | Result line |
|---|---|---|---|
| Invoke-PoshQCFormat | 0 | 0 of 2029 files rewritten (SHA-256 before and after) | every listed file: Already formatted |
| Invoke-PoshQCAnalyze | 0 | 0 | PSScriptAnalyzer passed: no findings |
| Invoke-PoshQCLeakScan | 0 | 0 failures | 987 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures |
| Invoke-HarnessGeneration.ps1 -Check | 0 | 0 | harness-generation: no drift |

No rewrite occurred, so nothing was reverted.
