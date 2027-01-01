# Fail-before: F5

Timestamp: 2027-01-01T13-56
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-evidence/Invoke-UxPenpotAdapter.Tests.ps1`
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 52 passed, 2 failed, 0 skipped, run against the production code before the fix. Every failure is a new case of this task. All observations are labeled synthetic fixtures.

Failing cases:

- Invoke-UxPenpotAdapter.write.keeps the write open for a failed record from the fixture not-configured, which shows no tool call
  - Expected exactly 'PENPOT_NOT_CONFIGURED', but got $null.
- Invoke-UxPenpotAdapter.write.keeps the write open for a failed record from an empty object, which shows no tool call
  - Expected exactly 'PENPOT_NOT_CONFIGURED', but got $null.

Pinned behavior (new cases that pass before the fix): none; both new cases fail. The existing cases that accept a failed record pass unchanged before and after the fix.

Queue timeouts: none.
