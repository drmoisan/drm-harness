# Regression: relative names in the agent write scope, before the fix (issue #1330, MS-7)

Timestamp: 2027-01-02T09-23
Head: d0b87ebc0 with the new tests and the unchanged hook
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/enforce-ux-agent-write-scope.Tests.ps1`
EXIT_CODE: 1
Expected result: fail ([expect-fail])

Output Summary: 117 tests: 92 passed, 25 failed.

Failing tests, each because the unchanged hook emits no decision or lacks the help text:

- `denies <Agent> a Bash command with a relative protected name: <Case> (U4)` for `ux-brief-facilitator` and `ux-designer`, with each of the 12 cases: a record after a directory change, the run state after a directory change, a record operand of git -C, a bare folder operand of a recursive removal, quotes inside the name, a backslash before a character of the name, backslash separators, a line continuation inside the name, the name directly after a one-letter option, an upper-case folder name, a mixed-case state name, and a path that leaves the segment again.
- `help names the forms outside U4`.
