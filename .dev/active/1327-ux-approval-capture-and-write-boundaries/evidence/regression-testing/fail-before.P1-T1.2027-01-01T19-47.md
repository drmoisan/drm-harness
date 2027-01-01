# Fail-before evidence: P1-T1 (remediation cycle 2)

Timestamp: 2027-01-01T19-47
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` (launcher named by its absolute path in the item worktree, `.venv/bin` appended to `PATH`)
EXIT_CODE: 1
ExpectedExitCode: 1

Output Summary: the selection (`tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1`) ran at the commit before the correction, started 2027-01-01T19-44 UTC and ended 2027-01-01T19-47 UTC. 230 cases passed and 52 failed, 0 skipped (read from the one shard log of this run; a run with a failing test writes no merged JUnit file). The 52 failing cases are the 26 cases listed below, each on both copies (`ux-write-boundary-command.ps1 in .claude/hooks` and `ux-write-boundary-command.ps1 in .codex/hooks`). Every failing case is a new case of this task that the plan names as expected to fail: R-001 (9), the first row of R-002 (1), R-003 (2), R-004 (2), R-005 (3), the first two rows of R-006 (2), R-007 (2), the variable row of R-008 (1), R-009 (3), and R-010 (1). Every other case passed, including the new cases of the second row of R-002, the third row of R-006, the closed-descriptor row of R-008, R-011, and R-012. P1-T4 and P1-T5 make the failing cases pass.

## Failing cases (26, each on both copies)

- modelled write commands.returns exactly the targets of a leading redirection
- modelled write commands.returns exactly the targets of a redirection between env and the command
- modelled write commands.returns exactly the targets of a line continuation before the command word
- modelled write commands.returns exactly the targets of a heredoc operator after a redirection operand
- modelled write commands.returns exactly the targets of an attached input redirection
- modelled write commands.returns exactly the targets of an attached here-string beside tee
- modelled write commands.returns exactly the targets of a spaced here-string beside tee
- modelled write commands.returns exactly the targets of a spaced input redirection beside tee
- modelled write commands.returns exactly the targets of the descriptor-join operator before a file name
- modelled write commands.returns exactly the targets of the attached descriptor-join operator before a file name
- modelled write commands.returns exactly the targets of an operand after a descriptor duplication
- modelled write commands.returns exactly the targets of an operand after the appending both-streams operator
- modelled write commands.returns exactly the targets of a modelled command name after the both-streams operator
- modelled write commands.returns exactly the targets of the read-write operator with a descriptor
- operand resolution.marks an attached redirection as unresolvable when its operand is a variable after the descriptor-join operator
- prefix word options.reads the command behind the reserved word then
- prefix word options.reads the command behind the reserved word do
- prefix word options.reads the command behind the reserved word else
- prefix word options.reads the command behind the reserved word elif
- prefix word options.reads the command behind the reserved word while
- prefix word options.reads the command behind the reserved word until
- prefix word options.reads the command behind the negation word
- prefix word options.reads the command behind the reserved word if and the negation word
- prefix word options.reads the command behind the reserved word coproc
- prefix word options.reads the command behind a reserved word before env with the unset option
- prefix word options.reads the command behind a backslash before the command name
