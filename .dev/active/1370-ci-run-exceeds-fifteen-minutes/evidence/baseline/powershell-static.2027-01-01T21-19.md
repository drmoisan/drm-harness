# PowerShell static baseline

Timestamp: 2027-01-01T21-19
Command: sh SCRATCH/issue-1370-static.sh (Invoke-PoshQCFormat -Root .; Invoke-PoshQCAnalyze -Root .; Invoke-PoshQCLeakScan -Root .)
EXIT_CODE: 0
Output Summary: all three steps passed on the unchanged tree.

| Step | Exit code | Result |
|---|---|---|
| Invoke-PoshQCFormat | 0 | 0 files reformatted |
| Invoke-PoshQCAnalyze | 0 | 0 findings |
| Invoke-PoshQCLeakScan | 0 | 0 failures (1044 files, 82 findings: 80 exempt, 2 allowlisted) |

The local format and analyzer tools skip .claude/ and .codex/.
