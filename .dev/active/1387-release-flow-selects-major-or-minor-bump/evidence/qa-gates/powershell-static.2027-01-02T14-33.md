# Final PowerShell Static Checks (P2-T1)

Timestamp: 2027-01-02T14-33
Command: Invoke-PoshQCFormat -Root .; Invoke-PoshQCAnalyze -Root .; Invoke-PoshQCLeakScan -Root . (module scripts/powershell/PoshQC/PoshQC.psm1)
EXIT_CODE: 0
Output Summary: all three steps passed with zero findings and no file was rewritten. The commands ran at 2027-01-02T14-24, in the second pass of the final QA loop.

| Step | Command | Exit code | Findings |
|---|---|---|---|
| Format | Invoke-PoshQCFormat -Root . | 0 | 0 rewritten; 1253 files already formatted |
| Analyze | Invoke-PoshQCAnalyze -Root . | 0 | 0 |
| Leak scan | Invoke-PoshQCLeakScan -Root . | 0 | 0 failures (1090 files; 82 raw findings, 80 exempt, 2 allowlisted, as at the baseline) |

- `git status --porcelain` before: empty. After: empty. The two outputs are equal.
- The first pass had the same static results. The loop was restarted because of the two test-environment gaps that the pester and pytest artifacts describe. No repository file changed between the passes.
