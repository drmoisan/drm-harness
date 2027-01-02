# Fail-before record, [P2-T4] (issue #1327, remediation cycle 3)

Timestamp: 2027-01-01T23-02
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1 tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1` (the launcher and both files named by absolute path in the item worktree)
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: the shard of the Codex `enforce-ux-write-boundary.Targets.Tests.ps1` reports 115 passed and 12 failed; the shard of `test-name-uniqueness.Tests.ps1` passed (5 tests). The 12 failing cases are the 12 new rows that expect a denial, in the Codex deny form of the suite. The 5 new rows that expect no output pass, and the 110 cases that the file held before the task pass. The rows are the 17 rows of the P2-T3 record, with the same texts. The counts are read from the shard logs of this run. Static checks of the file: format drift 0, analyzer findings 0, 455 lines.

Queue timeouts: one launcher call returned exit 75 (`TEST_EXECUTION_QUEUE_TIMEOUT`) before a suite started and was repeated unchanged.

## Failing cases by name (12)

- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies touch in a quoted substitution value on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies mkdir before cd in a quoted substitution on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies rm in a quoted argument on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies tee in a quoted backtick body on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies a redirection in a nested quoted substitution on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies touch in an expanded heredoc body on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies rm after a comment that holds an apostrophe on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies rm with an escaped space in the file name under a file-name pattern
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies the descriptor-join operator before a substitution
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies a relative operand after a cd inside a quoted substitution
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies rm on the line after an arithmetic shift
- enforce-ux-write-boundary.ps1 (Codex): receipt store, reason codes, and transport.AC-38 denies Bash with rm in a quoted substitution under the fixture store with no run
