Timestamp: 2027-01-01T05-08
Command: mcp__drm-harness__run_poshqc_format (scan_folders = tests/scripts/dev-tools); Invoke-ScriptAnalyzer on TARGET with repository settings; launcher pester -TestPath tests/scripts/dev-tools/Get-ReviewFindingReport.Tests.ps1
EXIT_CODE: 0
Output Summary:
- changed file: tests/scripts/dev-tools/Get-ReviewFindingReport.Tests.ps1
- selection and rule: TARGET itself (the only changed file is a test file; no test imports or names it)
- format: tool ok true; TARGET sha256 761e4d9cd4acc093c216043c2733a8b60fabe2b0e707713ef4bbf49087a565f0 identical before and after
- analyze: exit 0, finding count 0; type check not applicable to PowerShell
- test: exit code 0; 19 passed, 0 failed, 0 skipped (test count unchanged)
- TARGET holds no -ParameterFilter { $Path } and no -ParameterFilter { $Root }; RE-SAMPLE holds the unfiltered exactly-once assertion and the $Root -ceq 'given' exactly-once assertion; no other assertion changed
