# Final QA: PowerShell static checks (P3-T1)

Timestamp: 2026-12-31T20-09
Command: sh SCRATCH/issue-1333-static.sh final
EXIT_CODE: 0
Output Summary: all four repository-wide steps passed on the merged tree; 0 findings; no file rewritten; 152 seconds.

| Step | Command | Exit code | Findings |
|---|---|---|---|
| Format check | `Invoke-PoshQCFormat -Root <worktree>`, with `git status --porcelain` before and after | 0 | 1141 files read, 0 rewritten, tree unchanged |
| Lint | `Invoke-PoshQCAnalyze -Root <worktree>` (repository PSScriptAnalyzer settings) | 0 | 0 |
| Leak scan | `Invoke-PoshQCLeakScan -Root <worktree>` | 0 | 0 failures (990 files; 81 findings, of which 79 exempt and 2 allowlisted) |
| Generator check | `Invoke-HarnessGeneration.ps1 -Check` | 0 | no drift |

The lint step reported a transient PSScriptAnalyzer engine error twice on the bundled `PoshQC.psm1`, a file this change does not touch. The module's built-in retry then completed without findings.

## Merge of origin/main

`origin/main` (pull requests 1341, 1338, and 1342) was merged before this run, with no conflict. `npm ci` completed with exit 0 at the root and in `extensions/drm-harness`, reported 0 vulnerabilities, and changed no tracked file. After the merge the four copies of the execution-environment brief have the same SHA-256, and every `.claude` and `.agents` file changed by this branch or by main equals its bundle copy.
