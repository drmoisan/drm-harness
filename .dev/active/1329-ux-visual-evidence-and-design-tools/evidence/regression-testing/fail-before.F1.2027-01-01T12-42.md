# Fail-before: finding F1

Timestamp: 2027-01-01T12-34
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-evidence/UxPenpotJournal.Tests.ps1`
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 76 passed, 7 failed, 0 skipped. The failures are exactly the new cases of finding F1, run against the production code before the fix. All observations are labeled synthetic fixtures.

Failing cases:

- UxPenpotJournal.resume.refuses a probe with file_id "fixture-file-0002" and accepts the correct probe afterwards
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.
- UxPenpotJournal.resume.refuses a probe with page_id "fixture-page-0002" and accepts the correct probe afterwards
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.
- UxPenpotJournal.resume.refuses a probe with board_id "fixture-board-0002" and accepts the correct probe afterwards
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.
- UxPenpotJournal.resume.refuses a probe with board_id "$null" and accepts the correct probe afterwards
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.
- UxPenpotJournal.resume.does not confirm a write from a marker on another board
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.
- UxPenpotJournal.resume without plugin data.refuses the read-back of another board for the fixture fallback-full-match and accepts the correct one afterwards
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.
- UxPenpotJournal.resume without plugin data.refuses the read-back of another board for the fixture fallback-no-match and accepts the correct one afterwards
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.

Queue timeouts (exit 75, same command repeated, other worktrees held the lock): 2027-01-01T12-27, 2027-01-01T12-28, 2027-01-01T12-30, 2027-01-01T12-31, 2027-01-01T12-33.
