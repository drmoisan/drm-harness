# Final QC: PowerShell static steps, second pass (issue #1386)

Timestamp: 2027-01-02T13-49
Head: eca95b1cc33c7ccb9bbb18a4171cc519c01e7ce7
Command: the steps below, run on a clean tree
EXIT_CODE: 0
Restart reason: correction of [P1-T4] and of the texts of [P1-T5] and [P1-T7] after the check before the review
Trigger files: both `enforce-ux-write-boundary.ps1` files and their bundle copies, both `enforce-ux-write-boundary.ApprovedGates.Tests.ps1` files, `ux-review-corrections-text-contract.Tests.ps1`, `docs/ux-gated-workflow.md`

| Step | EXIT_CODE | Findings |
| --- | --- | --- |
| `run_poshqc_format` (MCP) over the 11 folders that hold the changed files | 0 | no file rewritten |
| `run_poshqc_analyze` (MCP) over the same folders | 0 | 0 |
| `issue-1386-static.ps1` over the 23 changed PowerShell files (`Invoke-Formatter` comparison and `Invoke-ScriptAnalyzer` 1.25.0, PoshQC settings) | 0 | 0 files differ, 0 findings |
| `Invoke-PoshQCLeakScan` | 0 | 1165 files, 82 matches: 80 exempt, 2 allowlisted, 0 failures |
| `Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |
| Type check | not applicable for PowerShell | - |

Output Summary: 0 findings in every step. The MCP tools report success only and no exit code or count; the counts come from the direct run in the third row.

Format step: the SHA-256 over the list of the 23 file hashes is 23d7014aabc20a6c418452e3f4ca051fa1e809452255bbd1e6ec4a6ae93f8963 before and after the step, and `git status --porcelain` was empty before and after it.

The Python and TypeScript static steps are not applicable: no file of these languages changes.
