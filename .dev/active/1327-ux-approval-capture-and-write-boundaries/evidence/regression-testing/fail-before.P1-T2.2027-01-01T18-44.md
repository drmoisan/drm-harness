# Fail-before evidence: P1-T2 (remediation cycle 1)

Timestamp: 2027-01-01T18-44
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selection>` (launcher named by its absolute path in the item worktree, `.venv/bin` appended to `PATH`)
EXIT_CODE: 1
ExpectedExitCode: 1

Output Summary: the selection (`tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1`) ran at the commit before the correction. 144 cases passed and 74 failed. Every failing case is a new case of this task that the plan names as expected to fail; every other case passed. Of the 37 failing cases per copy, 25 are new cases of this task in the context named prefix word options: R-010 (5; the nohup row passes), R-011 (4), R-012 (3), R-013 (1), R-014 (4), R-015 (1), R-018 (4), R-019 (2), and R-020 (1). The other 12 per copy are the F1 cases recorded for P1-T1. The new cases of R-016, R-017, R-021, and R-022 passed on both copies. P1-T6 makes the 25 cases pass.

## Failing cases (74)

- ux-write-boundary-command.ps1 in .claude/hooks.modelled write commands.returns the target of an attached redirection: the > operator after a word
- ux-write-boundary-command.ps1 in .claude/hooks.modelled write commands.returns the target of an attached redirection: the >> operator after a word
- ux-write-boundary-command.ps1 in .claude/hooks.modelled write commands.returns the target of an attached redirection: a word that ends in a digit
- ux-write-boundary-command.ps1 in .claude/hooks.modelled write commands.returns the target of an attached redirection: two operators in one word
- ux-write-boundary-command.ps1 in .claude/hooks.modelled write commands.returns the target of an attached redirection: a quoted word before the operator
- ux-write-boundary-command.ps1 in .claude/hooks.modelled write commands.returns the target of an attached redirection: a quoted operand after the operator
- ux-write-boundary-command.ps1 in .claude/hooks.modelled write commands.returns the target of an attached redirection: an escaped backslash before the operator
- ux-write-boundary-command.ps1 in .claude/hooks.modelled write commands.keeps the operand of rm beside an attached redirection
- ux-write-boundary-command.ps1 in .claude/hooks.operand resolution.marks an attached redirection as unresolvable when its operand is a variable
- ux-write-boundary-command.ps1 in .claude/hooks.operand resolution.marks an attached redirection as unresolvable when its operand is a glob
- ux-write-boundary-command.ps1 in .claude/hooks.operand resolution.marks an attached redirection as unresolvable when its operand is absent
- ux-write-boundary-command.ps1 in .claude/hooks.operand resolution.fails closed for a record without scan text
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.reads the command behind env with the unset option
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.reads the command behind env with the long unset option
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.reads the command behind env with an inline long value
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.reads the command behind env with an attached short value
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.reads the command behind env with the ignore option and an assignment
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.reads the command behind sudo with the user option
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.reads the command behind sudo with a flag and the group option
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.reads the command behind sudo with a flag cluster
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.reads the command behind sudo with the end-of-options marker
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.reads the command behind time with the portability option
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.reads the command behind time with the format option
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.reads the command behind command with the default-path option
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.reads the command behind two prefix words with options
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.marks a relative operand behind a directory option of env in the short form as unresolvable
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.marks a relative operand behind a directory option of env in the long inline form as unresolvable
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.marks a relative operand behind a directory option of sudo in the short form as unresolvable
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.marks a relative operand behind a directory option of sudo in the long form as unresolvable
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.resolves an absolute operand behind a directory option
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.marks an unmodelled option behind a prefix word as unresolvable
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.marks a cluster with an unmodelled letter behind a prefix word as unresolvable
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.marks an option of nohup behind a prefix word as unresolvable
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.marks the chroot option behind a prefix word as unresolvable
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.marks the split-string option behind a prefix word as unresolvable
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.marks the long split-string option behind a prefix word as unresolvable
- ux-write-boundary-command.ps1 in .claude/hooks.prefix word options.reports an uncovered form behind a prefix option
- ux-write-boundary-command.ps1 in .codex/hooks.modelled write commands.returns the target of an attached redirection: the > operator after a word
- ux-write-boundary-command.ps1 in .codex/hooks.modelled write commands.returns the target of an attached redirection: the >> operator after a word
- ux-write-boundary-command.ps1 in .codex/hooks.modelled write commands.returns the target of an attached redirection: a word that ends in a digit
- ux-write-boundary-command.ps1 in .codex/hooks.modelled write commands.returns the target of an attached redirection: two operators in one word
- ux-write-boundary-command.ps1 in .codex/hooks.modelled write commands.returns the target of an attached redirection: a quoted word before the operator
- ux-write-boundary-command.ps1 in .codex/hooks.modelled write commands.returns the target of an attached redirection: a quoted operand after the operator
- ux-write-boundary-command.ps1 in .codex/hooks.modelled write commands.returns the target of an attached redirection: an escaped backslash before the operator
- ux-write-boundary-command.ps1 in .codex/hooks.modelled write commands.keeps the operand of rm beside an attached redirection
- ux-write-boundary-command.ps1 in .codex/hooks.operand resolution.marks an attached redirection as unresolvable when its operand is a variable
- ux-write-boundary-command.ps1 in .codex/hooks.operand resolution.marks an attached redirection as unresolvable when its operand is a glob
- ux-write-boundary-command.ps1 in .codex/hooks.operand resolution.marks an attached redirection as unresolvable when its operand is absent
- ux-write-boundary-command.ps1 in .codex/hooks.operand resolution.fails closed for a record without scan text
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.reads the command behind env with the unset option
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.reads the command behind env with the long unset option
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.reads the command behind env with an inline long value
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.reads the command behind env with an attached short value
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.reads the command behind env with the ignore option and an assignment
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.reads the command behind sudo with the user option
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.reads the command behind sudo with a flag and the group option
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.reads the command behind sudo with a flag cluster
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.reads the command behind sudo with the end-of-options marker
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.reads the command behind time with the portability option
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.reads the command behind time with the format option
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.reads the command behind command with the default-path option
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.reads the command behind two prefix words with options
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.marks a relative operand behind a directory option of env in the short form as unresolvable
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.marks a relative operand behind a directory option of env in the long inline form as unresolvable
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.marks a relative operand behind a directory option of sudo in the short form as unresolvable
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.marks a relative operand behind a directory option of sudo in the long form as unresolvable
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.resolves an absolute operand behind a directory option
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.marks an unmodelled option behind a prefix word as unresolvable
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.marks a cluster with an unmodelled letter behind a prefix word as unresolvable
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.marks an option of nohup behind a prefix word as unresolvable
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.marks the chroot option behind a prefix word as unresolvable
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.marks the split-string option behind a prefix word as unresolvable
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.marks the long split-string option behind a prefix word as unresolvable
- ux-write-boundary-command.ps1 in .codex/hooks.prefix word options.reports an uncovered form behind a prefix option
