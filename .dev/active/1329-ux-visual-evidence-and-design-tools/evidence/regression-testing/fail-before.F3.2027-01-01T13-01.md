# Fail-before: finding F3

Timestamp: 2027-01-01T12-50
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-evidence/Invoke-UxPenpotAdapter.Tests.ps1`
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 47 passed, 2 failed, 0 skipped. The failures are exactly the new cases of finding F3, run against the production code before the fix. All observations are labeled synthetic fixtures.

Failing cases:

- Invoke-UxPenpotAdapter.write.keeps the write open for a failed record from the fixture tab-suspended
  - Expected exactly 'PENPOT_DISCONNECTED', but got $null.
- Invoke-UxPenpotAdapter.write.keeps the write open for a failed record from the fixture disconnected-no-session
  - Expected exactly 'PENPOT_DISCONNECTED', but got $null.

Queue timeouts: none.
