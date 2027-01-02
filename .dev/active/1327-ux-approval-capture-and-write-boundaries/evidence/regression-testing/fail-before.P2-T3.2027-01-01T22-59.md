# Fail-before record, [P2-T3] (issue #1327, remediation cycle 3)

Timestamp: 2027-01-01T22-59
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1 tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1` (the launcher and both files named by absolute path in the item worktree)
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: the shard of `enforce-ux-write-boundary.Targets.Tests.ps1` reports 114 passed and 12 failed; the shard of `test-name-uniqueness.Tests.ps1` passed (5 tests). The 12 failing cases are the 12 new rows that expect a denial. The 5 new rows that expect no output pass, and the 109 cases that the file held before the task pass. The counts are read from the shard logs of this run; the launcher writes no merged JUnit file for a failing selection. Static checks of the file: format drift 0, analyzer findings 0, 423 lines.

Queue timeouts: four launcher calls for this task returned exit 75 (`TEST_EXECUTION_QUEUE_TIMEOUT`, the machine lock held by suites of other worktrees) before a suite started; each was repeated unchanged.

Row text note: the first run of the new rows used `echo "$(echo "$(echo fixture > src/main/fixture.ts)")"` for the row `a redirection in a nested quoted substitution`, and that row passed before any correction, because the scanner's quote state inverts at the inner double quote and the inner body is then read as a record. The row text was changed before the commit to `echo "$(echo $(echo fixture > src/main/fixture.ts))"`, which the present code does not deny, so that the row fails before the correction as the task requires. The double-quoted nested form stays covered by the probe table wrapper `nested-quoted`.

## New rows

| Table | Row | Expected | Result before the correction |
| --- | --- | --- | --- |
| AC-35 | touch in a quoted substitution value | denies | fails |
| AC-35 | mkdir before cd in a quoted substitution | denies | fails |
| AC-35 | rm in a quoted argument | denies | fails |
| AC-35 | tee in a quoted backtick body | denies | fails |
| AC-35 | a redirection in a nested quoted substitution | denies | fails |
| AC-35 | touch in an expanded heredoc body | denies | fails |
| AC-35 | rm after a comment that holds an apostrophe | denies | fails |
| AC-35 | touch in a quoted substitution (other path) | no output | passes |
| AC-35 | cat in a quoted substitution | no output | passes |
| AC-35 | a message heredoc that names rm | no output | passes |
| AC-35 | single-quoted text that holds a substitution | no output | passes |
| AC-35 | a comment that names rm | no output | passes |
| AC-35 file-name pattern | rm with an escaped space in the file name | denies | fails |
| AC-36 | the descriptor-join operator before a substitution | denies | fails |
| AC-36 | a relative operand after a cd inside a quoted substitution | denies | fails |
| AC-36 | rm on the line after an arithmetic shift | denies | fails |
| AC-38 | Bash with rm in a quoted substitution, with no run | denies | fails |

## Failing cases by name (12)

- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies touch in a quoted substitution value on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies mkdir before cd in a quoted substitution on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies rm in a quoted argument on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies tee in a quoted backtick body on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies a redirection in a nested quoted substitution on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies touch in an expanded heredoc body on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies rm after a comment that holds an apostrophe on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies rm with an escaped space in the file name under a file-name pattern
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-36 denies the descriptor-join operator before a substitution
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-36 denies a relative operand after a cd inside a quoted substitution
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-36 denies rm on the line after an arithmetic shift
- enforce-ux-write-boundary.ps1 (Claude): receipt store and reason codes.AC-38 denies Bash with rm in a quoted substitution under the fixture store with no run
