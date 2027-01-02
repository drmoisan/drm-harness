# Final QC: static checks, PowerShell, after the integration sync (issue #1381)

Timestamp: 2027-01-02T08-46
Command: pwsh -NoProfile -File SCRATCH/issue-1381-final-static.ps1 (the PoshQC functions of the table over the 12 PowerShell files that the branch changes, which include the 7 of the Write Set of this cycle); SCRATCH/issue-1381-repo-static.sh (non-writing format comparison and analyzer over all tracked PowerShell files)
EXIT_CODE: 0
Output Summary: One pass. The format step changed no file, the analyzer reports 0 findings, and the leak scan reports 0 failures. The 13 PowerShell files of the merge have 0 format differences and 0 findings.
Head: b3830421eea62f6bae9df9f08e45b0bd92c684f5

| Step | Exit | Findings |
| --- | --- | --- |
| Invoke-PoshQCFormat (write mode, 12 files of this branch) | 0 | 0 files changed: 12 reported as already formatted |
| Invoke-PoshQCAnalyze (12 files of this branch) | 0 | 0 |
| Invoke-Formatter comparison without a write, 2300 tracked files | 0 | 0 files differ |
| Invoke-ScriptAnalyzer with the repository settings, 2300 tracked files | 0 | 0 |
| Type checking | not applicable | PowerShell has no type checker |
| Invoke-PoshQCLeakScan -Root | 0 | 0 failures: 1137 files, 82 findings, 80 exempt, 2 allowlisted |

The SHA-256 of each of the 12 files and git status --porcelain (empty) are identical before and after the format step. The files of this cycle have the hashes of final-qc-static-powershell.2027-01-02T08-31.md:

| File | SHA-256 |
| --- | --- |
| ux-write-boundary-command.ps1, each of the four locations | cc63e5627d1e5824b7b7cf6c40e133eda12a458776898e2e4795d0b02b2e3ec8 |
| tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1 | 5591e8e60ec4d97e97233c8e845e4231d50718f3a6010b764eec35e35156b060 |
| tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1 | e872468ab2444b03d1352ce9a5ce85cea06d588b3a3e650e67ce1bd3e53d1df3 |
| tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1 | 4a5a16905841250d28a11466192d0c072a21e407b4f829d5e902961898b130ac |

## Merged PowerShell files (read only, part of the 2300)

- .claude/hooks/enforce-ux-agent-write-scope.ps1 and its copy in the Claude bundle
- .claude/lib/codex-routing/CodexDeployment.psm1, its copy in the Claude bundle, and extensions/drm-harness/resources/lib/codex-routing/CodexDeployment.psm1
- tests/scripts/claude-hooks: PreToolUseDispatch.ParityCorpus.Claude.ps1, cleanup-merged-worktrees-workflow.EndToEnd.Tests.ps1, enforce-ux-agent-write-scope.Tests.ps1, hook-dependency-failure.Claude.Tests.ps1, ux-hooks.Registration.Tests.ps1
- tests/scripts/claude-lib/codex-routing/CodexDeployment.Parity.Tests.ps1
- tests/scripts/claude-lib/model-routing/Resolve-DelegationModel.Tests.ps1
- tests/scripts/claude-runtime/ux-skills-and-agents-contract.Tests.ps1
