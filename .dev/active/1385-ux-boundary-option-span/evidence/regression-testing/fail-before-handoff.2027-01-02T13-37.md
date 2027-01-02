# Fail-before run of the handoff rows (issue #1385, P1-T6)

Timestamp: 2027-01-02T13-37
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <UxHandoffDocument, UxImplementationHandoff.Refusal, and Invoke-UxImplementationHandoff of tests/scripts/claude-lib/ux-workflow>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 161 tests: 151 passed, 10 failed. Each failed case is a new row; every earlier row passes, `accepts a mapping object with one filled member and an empty list (fixture)` included.

Named expected failures:

- `returns <Expected> for <Case>` (UxHandoffDocument, 4): a list that holds an empty list; a list that holds an empty object; an empty object in a list of a nested list; an empty list in an object of a list. The function returned null.
- `refuses an input whose member <Member> is <Case> (fixture)` (Refusal, 3): an object with a filled member and a list that holds an empty list, a list that holds an empty object, and an empty object in a nested list. The decision gave no refusal.
- `refusal of <Case> beside a filled member exits 1 with the named line and no write (fixture)` (command, 3): the same three shapes. The command ended with an exception in `ConvertTo-UxHandoffBlock`.

The two control rows of `returns <Expected> for <Case>` pass before the edit: an empty list that is a member of an object, and a filled object with a member named Count.
