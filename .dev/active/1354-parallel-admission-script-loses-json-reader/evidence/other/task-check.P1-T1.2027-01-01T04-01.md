Timestamp: 2027-01-01T04-01
Command: mcp__drm-harness__run_poshqc_format and run_poshqc_analyze (scan folder tests/scripts/claude-lib/parallel-admission); sh SCRATCH/issue-1354-analyze.sh; launcher pester -TestPath (the new test file)
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- changed files: tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.FreshStart.Tests.ps1
- selection rule: the changed test file
- format: exit 0; the formatter re-indented one pipeline in the new file
- analyze (repository-wide): exit 0, finding count 0
- test selection: exit 1, 0 passed, 2 failed, both expected ([expect-fail]); see evidence/regression-testing/fail-before.*.md
