# PowerShell Static Baseline (P0-T1)

Timestamp: 2027-01-02T14-06
Command: Invoke-PoshQCFormat -Root .; Invoke-PoshQCAnalyze -Root .; Invoke-PoshQCLeakScan -Root . (module scripts/powershell/PoshQC/PoshQC.psm1)
EXIT_CODE: 0
Output Summary: all three steps passed with zero findings and no file was rewritten. The commands ran at 2027-01-02T14-04.

| Step | Command | Exit code | Findings |
|---|---|---|---|
| Format | Invoke-PoshQCFormat -Root . | 0 | 0 rewritten; 1250 files already formatted |
| Analyze | Invoke-PoshQCAnalyze -Root . | 0 | 0 |
| Leak scan | Invoke-PoshQCLeakScan -Root . | 0 | 0 failures (1087 files; 82 raw findings, 80 exempt, 2 allowlisted) |

- `git status --porcelain` before: empty. After: empty. The two outputs are equal.
- Python has no changed file, so no Python static baseline applies.
