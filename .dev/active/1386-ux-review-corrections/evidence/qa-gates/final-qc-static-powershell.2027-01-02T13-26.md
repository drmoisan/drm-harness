# Final QC: PowerShell static steps (issue #1386)

Timestamp: 2027-01-02T13-26
Head: 38ab9762c010a004174f2ed59c92c37df06bba44
Command: the steps below, run on a clean tree
EXIT_CODE: 0

| Step | EXIT_CODE | Findings |
| --- | --- | --- |
| `run_poshqc_format` (MCP) over the 11 folders that hold the changed files | 0 | no file rewritten |
| `run_poshqc_analyze` (MCP) over the same folders | 0 | 0 |
| `issue-1386-static.ps1` over the 23 changed PowerShell files (`Invoke-Formatter` comparison and `Invoke-ScriptAnalyzer` 1.25.0, PoshQC settings) | 0 | 0 files differ, 0 findings |
| `Invoke-PoshQCLeakScan` | 0 | 1165 files, 82 matches: 80 exempt, 2 allowlisted, 0 failures |
| `Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |
| Type check | not applicable for PowerShell | - |

Output Summary: 0 findings in every step.

Format step: the SHA-256 over the list of the 23 file hashes is c78b32b449d612751994f73d54de55eb5f6b5216000c8aca9c5d6a0fce637f02 before and after the step, and `git status --porcelain` was empty before and after it.

The Python and TypeScript static steps are not applicable: no file of these languages changes.

A first start of the leak scan ended with exit code 1, because the scratch helper imported one nested module without the PoshQC module that holds its dependency. It scanned nothing. The helper now imports `PoshQC.psm1`.
