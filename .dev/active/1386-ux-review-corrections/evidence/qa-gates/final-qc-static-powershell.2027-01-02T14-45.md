# Final QC: PowerShell static steps, remediation cycle 1 (issue #1386)

Timestamp: 2027-01-02T14-45
Head: 32fc29bd21a14e857334c73527b510d04be50983
Command: the steps below, run on a clean tree
EXIT_CODE: 0
Steps finished: 2027-01-02T14-35
Restart reason: none
Trigger files: none

| Step | EXIT_CODE | Findings |
| --- | --- | --- |
| `issue-1386-static.ps1` over the 7 changed PowerShell files, each named by path (`Invoke-Formatter` comparison, PoshQC settings) | 0 | 0 files differ |
| `issue-1386-static.ps1` over the same files (`Invoke-ScriptAnalyzer` 1.25.0, PoshQC settings) | 0 | 0 |
| `run_poshqc_format` (MCP) over the 7 folders that hold the changed files | 0 | no file rewritten |
| `run_poshqc_analyze` (MCP) over the same folders | 0 | tool reports success only |
| `Invoke-PoshQCLeakScan` | 0 | 1165 files, 82 matches: 80 exempt, 2 allowlisted, 0 failures |
| `Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |
| Type check | not applicable for PowerShell | - |

Output Summary: 0 findings in every step. The MCP tools report no exit code and no count; the counts come from the direct runs by path.

Format step: the SHA-256 of each of the 7 files is identical before and after the step, and `git status --porcelain` was empty before and after it.

The Python and TypeScript static steps and the type checks are not applicable: no file of these languages changes.
