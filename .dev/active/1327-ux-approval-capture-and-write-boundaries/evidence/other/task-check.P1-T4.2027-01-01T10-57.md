# Task check: P1-T4

Timestamp: 2027-01-01T10-57
Command: PoshQC format and `Invoke-ScriptAnalyzer` (repository settings) on the changed PowerShell files; then `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selection>` (and the launcher `pytest` suite on the selected Python tests when listed)
EXIT_CODE: 0

Output Summary:

- Changed files: `tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.Lookup.Tests.ps1` (new; its fixture helpers are defined in the file, because the file inventory of the spec lists no separate fixture file).
- Selection and rule: the new suite (tests of `Find-UxApprovalReceipt`), plus the test-name-uniqueness suite and the no-Python-invocation suite.
- Note: A first pass failed one case, `AC-21 Replayed: a used fixture hash`, on a test defect (the used-hash list was written without parentheses around the repeated string); the test line was corrected and every step was run again.
- Result lines of the run (START and END are UTC clock and epoch seconds; EXIT is the launcher exit code; exit 75 is a queue timeout that was retried):

```text
CLOCK 2027-01-01T10-56
== static
files 1; formatted 0; analyzer findings 0
STATIC_EXIT 0
== selected ps tests
START 2027-01-01T10-56 1798800964
Invoke-PoshQCParallelTest: workers=3; wall-clock=99.34s; exit code=0
END 2027-01-01T10-57 1798801064 EXIT 0
QUEUE_TIMEOUTS 0
tests=125 failures=0 errors=0 skipped=0 passed=125
repo line 159/55723 = 0.29%
CLOCK 2027-01-01T10-57
```
