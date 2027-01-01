Timestamp: 2027-01-01T06-38
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectiveLedgerWarning.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Changed file: `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectiveLedgerWarning.Tests.ps1` (created).
- Selection: that file; rule: a created test file is its own selection, and the plan names it as an expected-failure run.
- Invoke-Formatter check on the changed file: exit 0, no change. Invoke-ScriptAnalyzer: exit 0, 0 findings (one PSReviewUnusedParameter warning of the first draft was fixed first). Type check: N/A for PowerShell.
- Pester selection: exit 1; 24 expected failures and 7 passes, listed in the fail-before artifact.
