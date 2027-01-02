# Fail-before: finding F2

Timestamp: 2027-01-01T12-43
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-evidence/Invoke-UxPenpotAdapter.Tests.ps1`
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 36 passed, 9 failed, 0 skipped. The failures are exactly the new cases of finding F2, run against the production code before the fix. All observations are labeled synthetic fixtures.

Failing cases:

- Invoke-UxPenpotAdapter.write.refuses a confirmed record from the fixture connected with file_id "fixture-file-0002" and keeps the write open
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.
- Invoke-UxPenpotAdapter.write.refuses a confirmed record from the fixture connected with board_id "fixture-board-0002" and keeps the write open
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.
- Invoke-UxPenpotAdapter.write.refuses a confirmed record from the fixture connected with board_id "$null" and keeps the write open
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.
- Invoke-UxPenpotAdapter.write.refuses a failed record from the fixture unknown-error with file_id "fixture-file-0002" and keeps the write open
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.
- Invoke-UxPenpotAdapter.write.refuses a failed record from the fixture unknown-error with page_id "fixture-page-0002" and keeps the write open
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.
- Invoke-UxPenpotAdapter.write.refuses a failed record from the fixture unknown-error with board_id "fixture-board-0002" and keeps the write open
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.
- Invoke-UxPenpotAdapter.export.refuses an observation with file_id "fixture-file-0002"
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.
- Invoke-UxPenpotAdapter.export.refuses an observation with board_id "fixture-board-0002"
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.
- Invoke-UxPenpotAdapter.export.refuses an observation with board_id "$null"
  - Expected exactly 'PENPOT_SCOPE_MISMATCH', but got $null.

Queue timeouts: none.
