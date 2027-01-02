# Phase 2 gate (P2-T3), inline

Timestamp: 2027-01-02T04-30
Command: mcp run_poshqc_format and run_poshqc_analyze (four scan folders with changed PowerShell files); launcher pester -TestPath <module and workflow Pester selections>; launcher pytest <three selected files> --no-cov; launcher jest-extension <push-down suites>
EXIT_CODE: 0
Output Summary:
- format: ok=true; git status --porcelain empty before and after; no file rewritten.
- analyze: ok=true; no finding count is printed (recorded deviation).
- type check: not applicable to PowerShell and YAML. Architecture-boundary stage: none applies.
- union (rule: module and workflow test selections of the plan).
- Pester: tests 1151, failures 0, errors 0, disabled 7. This includes the fifteen tests that failed in Phase 1.
- pytest: 116 passed. Jest: 9 suites, 128 tests passed.
