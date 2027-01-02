# Task check P1-T2 (issue #1381)

Timestamp: 2027-01-02T07-23
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 406 tests, 342 passed, 64 failed. The failures are the [expect-fail] cases of this task.

- Changed files: tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1
- Selection rule: the changed test file
- Static: sh SCRATCH/issue-1381-static.sh, exit code 0, 8 files, 0 files differ from the formatter output, 0 analyzer findings. Type checking is not applicable.

## Failing cases

- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a live substitution attached to a redirection operand
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span after &>
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span after &>>
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span after 2>>
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span after <>
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span after >
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span after >&
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span after a prefix word with an option that is not modelled
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span after cp -t
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span as a part of a store path
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span as a part of an operand of rm
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the destination of cp
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the file of sed -i
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the first part of the command word
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the last part of the command word
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the operand of mkdir
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the operand of rm
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the operand of rm after a commit
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the operand of tee
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the operand of touch
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the source of cp
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the source of mv
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span in cp --target-directory=
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span that holds ls as the command word
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span that holds rm as the command word
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a split command word after a prefix word with an option that is not modelled
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for a live substitution as a redirection operand
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for a live substitution as the operand of rm
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for a live substitution before the operand of rm
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for a span after >
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for a span as the operand of rm
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for rm after a prefix word with an option that is not modelled
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a live substitution attached to a redirection operand
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span after &>
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span after &>>
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span after 2>>
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span after <>
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span after >
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span after >&
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span after a prefix word with an option that is not modelled
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span after cp -t
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span as a part of a store path
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span as a part of an operand of rm
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the destination of cp
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the file of sed -i
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the first part of the command word
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the last part of the command word
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the operand of mkdir
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the operand of rm
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the operand of rm after a commit
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the operand of tee
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the operand of touch
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the source of cp
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the source of mv
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span in cp --target-directory=
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span that holds ls as the command word
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span that holds rm as the command word
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a split command word after a prefix word with an option that is not modelled
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for a live substitution as a redirection operand
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for a live substitution as the operand of rm
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for a live substitution before the operand of rm
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for a span after >
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for a span as the operand of rm
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for rm after a prefix word with an option that is not modelled
