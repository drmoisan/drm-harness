# Final-QC static checks, PowerShell

Timestamp: 2027-01-02T18-36
Command: mcp__drm-harness__run_poshqc_format; sh SCRATCH/issue-1375-analyze.sh (Invoke-PoshQCAnalyze); sh SCRATCH/issue-1375-leak.sh (Invoke-PoshQCLeakScan)
EXIT_CODE: 0
Output Summary:
- taken from the clean pass of correction task P1-T2 on commit ed054d7a5.
- format: tool result ok, exit 0, 0 files rewritten (git status unchanged).
- analyze: exit 0, 0 findings over 1343 files.
- leak scan: exit 0, 1168 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures.
