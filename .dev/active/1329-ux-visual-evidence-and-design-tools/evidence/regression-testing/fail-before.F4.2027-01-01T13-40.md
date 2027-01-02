# Fail-before: F4

Timestamp: 2027-01-01T13-28
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-evidence/UxPenpotObservation.Tests.ps1 tests/scripts/claude-lib/ux-evidence/UxPenpotJournal.Tests.ps1 tests/scripts/claude-lib/ux-evidence/Invoke-UxPenpotAdapter.Tests.ps1`
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 204 passed, 18 failed, 0 skipped, run against the production code before the fix. Every failure is a new case of this task. All observations are labeled synthetic fixtures.

Failing cases:

- Invoke-UxPenpotAdapter.write.records nothing for verify-scope with an empty list as the board_id
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.
- Invoke-UxPenpotAdapter.write.records nothing for a confirmed record with an empty list as the board_id
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.
- Invoke-UxPenpotAdapter.write.records nothing for export with an empty list as the board_id
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.
- UxPenpotJournal.resume.refuses a probe with an empty list as the board and accepts the correct probe afterwards
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.
- UxPenpotJournal.resume without plugin data.refuses the read-back of an empty list as the board for the fixture fallback-full-match and accepts the correct one afterwards
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.
- UxPenpotJournal.resume without plugin data.refuses the read-back of an empty list as the board for the fixture fallback-no-match and accepts the correct one afterwards
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.
- Test-UxPenpotScope.refuses a file_id that is an empty list and names it
  - Expected $false, but got $true.
- Test-UxPenpotScope.refuses a file_id that is a list with null and names it
  - Expected $false, but got $true.
- Test-UxPenpotScope.refuses a file_id that is a list with the correct text and names it
  - Expected $false, but got $true.
- Test-UxPenpotScope.refuses a file_id that is true and names it
  - Expected $false, but got $true.
- Test-UxPenpotScope.refuses a page_id that is an empty list and names it
  - Expected $false, but got $true.
- Test-UxPenpotScope.refuses a page_id that is a list with null and names it
  - Expected $false, but got $true.
- Test-UxPenpotScope.refuses a page_id that is a list with the correct text and names it
  - Expected $false, but got $true.
- Test-UxPenpotScope.refuses a page_id that is true and names it
  - Expected $false, but got $true.
- Test-UxPenpotScope.refuses a board_id that is an empty list and names it
  - Expected $false, but got $true.
- Test-UxPenpotScope.refuses a board_id that is a list with null and names it
  - Expected $false, but got $true.
- Test-UxPenpotScope.refuses a board_id that is a list with the correct text and names it
  - Expected $false, but got $true.
- Test-UxPenpotScope.refuses a board_id that is true and names it
  - Expected $false, but got $true.

Pinned behavior (new cases that pass before the fix): none; all 18 new cases fail.

Queue timeouts (exit 75, same command repeated, other worktrees held the lock): 2027-01-01T13-24, 2027-01-01T13-25, 2027-01-01T13-27.
