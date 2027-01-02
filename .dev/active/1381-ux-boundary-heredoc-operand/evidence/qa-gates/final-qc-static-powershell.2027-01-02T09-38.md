# Final QC: static checks, PowerShell, remediation cycle 2 (issue #1381)

Timestamp: 2027-01-02T09-38
Command: pwsh -NoProfile -File SCRATCH/issue-1381-final-static.ps1 (the PoshQC functions of the table over the 12 PowerShell files that the branch changes, which include the 7 of the Write Set of this cycle)
EXIT_CODE: 0
Output Summary: One pass. The format step changed no file, the analyzer reports 0 findings, and the leak scan reports 0 failures.
Head: 56adb703eade7ee71fa9bf3446586b9a351f5132

| Step | Exit | Findings |
| --- | --- | --- |
| Invoke-PoshQCFormat (write mode, 12 files) | 0 | 0 files changed: 12 reported as already formatted |
| Invoke-PoshQCAnalyze (12 files) | 0 | 0 |
| Type checking | not applicable | PowerShell has no type checker |
| Invoke-PoshQCLeakScan -Root | 0 | 0 failures: 1137 files, 82 findings, 80 exempt, 2 allowlisted |

The SHA-256 of each of the 12 files and git status --porcelain (empty) are identical before and after the format step.

| File | SHA-256 |
| --- | --- |
| ux-write-boundary-command.ps1, each of the four locations | 102f206f6cb16fb49a759c5ef7ec50e875b886d05b086f2ca176a93d2d9e2c90 |
| tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1 | 973b2aaa659932ce807d6f5ae3b1fdac4d4abad3bebe5d75428ec3b56d42aef4 |
| tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1 | 2de8c4d69dbad023bc296dfbc753c137003f87f67b6a74cc1ed2c46af808284a |
| tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1 | 4ccae4f9aaa9cdd76413e612249ed3c26b32eae6bcc32534b3b418a5fd71a91d |
