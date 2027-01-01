# Fail-before run of the read-back tests

Timestamp: 2027-01-01T19-50
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-evidence/UxPenpotReadBack.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- 4 tests, 0 passed, 4 failed, before any module edit
- reads 120.0000048 as 120 for property-change: expected full, actual none
- reads 119.9999976 as 120 for property-change: expected full, actual none
- reads 120.0000048 as 120 for create: expected full, actual partial
- reads 119.9999976 as 120 for create: expected full, actual partial
