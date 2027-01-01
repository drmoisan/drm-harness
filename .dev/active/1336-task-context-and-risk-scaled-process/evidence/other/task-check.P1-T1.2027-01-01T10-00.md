Timestamp: 2027-01-01T10-00
Command: sh SCRATCH/issue-1336-analyze-hooks.sh; sh SCRATCH/issue-1336-direct-task.sh; launcher suite pester -TestPath with the two RouteDecision suites
EXIT_CODE: 0
Output Summary:
- Changed files: the four copies of `enforce-batch-budget-route.ps1`, `tests/scripts/claude-hooks/enforce-batch-budget.RouteDecision.Tests.ps1`, and `tests/scripts/codex-hooks/codex-batch-budget.RouteDecision.Tests.ps1`.
- Selection rule: the two `RouteDecision` suites, as the acceptance of P1-T1 names them. The other tests that read the hooks run in the gate of P1-T3.
- Before the hook edit, with the six new rows: exit 0, 120 cases, 0 failures. The rows `BUD-NAME-CASE record`, `route`, and `signals` of both suites passed, each for Python and PowerShell (12 cases).
- After the hook edit: exit 0, 120 cases, 0 failures.
- Direct analyzer run, PSScriptAnalyzer 1.25.0: 0 findings in the four copies (12 before) and in the two suites. Direct formatter comparison: no difference in the six files.
- The four copies are byte-identical (one SHA-256 digest).
- No suppression and no `@{}` was added. The variable `$ordinalNames` had no remaining use and was removed.

Queue timeouts (exit 75), each run again: one before the hook edit and two after it; 90 s each. The holders were Pester runs of other worktrees.
