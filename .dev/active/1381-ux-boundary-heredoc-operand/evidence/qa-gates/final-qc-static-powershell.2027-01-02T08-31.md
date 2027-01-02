# Final QC: static checks, PowerShell, remediation cycle 1 (issue #1381)

Timestamp: 2027-01-02T08-31
Command: pwsh -NoProfile -File SCRATCH/issue-1381-final-static.ps1 (the PoshQC functions of the table over the 12 PowerShell files that the branch changes, which include the 7 of the Write Set of this cycle)
EXIT_CODE: 0
Output Summary: One pass. The format step changed no file, the analyzer reports 0 findings, and the leak scan reports 0 failures.
Head: dc7fbdac431b4f7e6c57bce834ac809cf0aaa243

| Step | Exit | Findings |
| --- | --- | --- |
| Invoke-PoshQCFormat (write mode) | 0 | 0 files changed: 12 reported as already formatted |
| Invoke-PoshQCAnalyze | 0 | 0 |
| Type checking | not applicable | PowerShell has no type checker |
| Invoke-PoshQCLeakScan -Root | 0 | 0 failures: 1135 files, 82 findings, 80 exempt, 2 allowlisted |

The SHA-256 of each of the 12 files and git status --porcelain (empty) are identical before and after the format step. The files of this cycle:

| File | SHA-256 |
| --- | --- |
| .claude/hooks/ux-write-boundary-command.ps1 | cc63e5627d1e5824b7b7cf6c40e133eda12a458776898e2e4795d0b02b2e3ec8 |
| .codex/hooks/ux-write-boundary-command.ps1 | cc63e5627d1e5824b7b7cf6c40e133eda12a458776898e2e4795d0b02b2e3ec8 |
| extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command.ps1 | cc63e5627d1e5824b7b7cf6c40e133eda12a458776898e2e4795d0b02b2e3ec8 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command.ps1 | cc63e5627d1e5824b7b7cf6c40e133eda12a458776898e2e4795d0b02b2e3ec8 |
| tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1 | 5591e8e60ec4d97e97233c8e845e4231d50718f3a6010b764eec35e35156b060 |
| tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1 | e872468ab2444b03d1352ce9a5ce85cea06d588b3a3e650e67ce1bd3e53d1df3 |
| tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1 | 4a5a16905841250d28a11466192d0c072a21e407b4f829d5e902961898b130ac |
