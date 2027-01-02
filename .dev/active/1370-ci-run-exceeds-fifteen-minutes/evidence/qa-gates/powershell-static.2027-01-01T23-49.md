# Final PowerShell static checks

Timestamp: 2027-01-01T23-49
Command: sh SCRATCH/issue-1370-static.sh (Invoke-PoshQCFormat, Invoke-PoshQCAnalyze, Invoke-PoshQCLeakScan with -Root .)
EXIT_CODE: 0
Output Summary: zero reformatted files and zero findings.

| Step | Exit code | Result |
|---|---|---|
| Format | 0 | 0 files reformatted |
| Analyzer | 0 | 0 findings |
| Leak scan | 0 | 1047 files, 82 findings: 80 exempt, 2 allowlisted, 0 failures |
