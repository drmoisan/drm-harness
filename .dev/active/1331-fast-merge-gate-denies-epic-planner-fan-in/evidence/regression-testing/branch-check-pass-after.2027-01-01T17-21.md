# Pass-after results for finding N1

Timestamp: 2027-01-01T17-21
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <both helper suites, the Seam and Parity suites, both gate suites, both direct-leg suites, and the direct parity suite>
EXIT_CODE: 0
Output Summary:
- 1018 tests, 0 failures, 0 skipped. Three queue timeouts (exit 75) came before the run.
- Every one of the 123 tests per runtime that failed before the correction passes: 15 of 15 new rows, 107 of 107 existing rows with a changed call list, and the aggregate test.
- The direct-leg suites and their decision table pass without an edit.
- The four helper copies are identical.
- `Invoke-Formatter` and `Invoke-ScriptAnalyzer` on the 11 PowerShell files of this cycle: 0 changes, 0 findings.
