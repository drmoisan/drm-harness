# Final QC: static checks, PowerShell (issue #1381)

Timestamp: 2027-01-02T07-44
Command: pwsh -NoProfile -File SCRATCH/issue-1381-final-static.ps1 (the PoshQC functions of the table over the 12 changed PowerShell files)
EXIT_CODE: 0
Output Summary: One pass. The format step changed no file, the analyzer reports 0 findings, and the leak scan reports 0 failures.
Head: 879c1c7fb44bc2d37530e41b6088a36c12919f95

| Step | Exit | Findings |
| --- | --- | --- |
| Invoke-PoshQCFormat (write mode) | 0 | 0 files changed: 12 reported as already formatted |
| Invoke-PoshQCAnalyze | 0 | 0 |
| Type checking | not applicable | PowerShell has no type checker |
| Invoke-PoshQCLeakScan -Root | 0 | 0 failures: 1135 files, 82 findings, 80 exempt, 2 allowlisted |

The SHA-256 of each of the 12 files and git status --porcelain (empty) are identical before and after the format step. The hashes:

| File | SHA-256 |
| --- | --- |
| .claude/hooks/ux-write-boundary-command-structure.ps1 | c17a8ae7e8744e02059b9957181de03802b8fc9b74020f794d625c64f53fb074 |
| .claude/hooks/ux-write-boundary-command.ps1 | cd6914084a1a084e819468464528b7c17c448e10ec4b51dea9627b4074028948 |
| .codex/hooks/ux-write-boundary-command-structure.ps1 | c17a8ae7e8744e02059b9957181de03802b8fc9b74020f794d625c64f53fb074 |
| .codex/hooks/ux-write-boundary-command.ps1 | cd6914084a1a084e819468464528b7c17c448e10ec4b51dea9627b4074028948 |
| extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command-structure.ps1 | c17a8ae7e8744e02059b9957181de03802b8fc9b74020f794d625c64f53fb074 |
| extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command.ps1 | cd6914084a1a084e819468464528b7c17c448e10ec4b51dea9627b4074028948 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command-structure.ps1 | c17a8ae7e8744e02059b9957181de03802b8fc9b74020f794d625c64f53fb074 |
| extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command.ps1 | cd6914084a1a084e819468464528b7c17c448e10ec4b51dea9627b4074028948 |
| tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1 | 2089982e4bb815982c25af64c0973c125aa6f93d65392bef3ac65f6a36d75766 |
| tests/scripts/claude-hooks/ux-write-boundary-command-structure.Tests.ps1 | c9ff48a140866def9922136fde06429a139d6fbc5541eb4456f072d4b0dcabf4 |
| tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1 | d24dc311166b71780fce6e00b00f3640dbbe81a144959241c04483bb01220092 |
| tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1 | 7515846d015d979535994e3f60763e9750cc7ea3b2f4cc30681914a9c5889bda |
