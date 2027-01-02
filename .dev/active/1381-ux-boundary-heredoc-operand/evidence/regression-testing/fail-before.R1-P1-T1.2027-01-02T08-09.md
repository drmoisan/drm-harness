# Fail-before run, remediation cycle 1: fail-before.R1-P1-T1 (issue #1381)

Timestamp: 2027-01-02T08-09
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 450 tests, 430 passed, 20 failed. Before the hook edit, exactly the 10 planned cases fail on each of the two copies: 7 store-word rows, 2 record rows, and the added-record case. Every other case passes, the guard rows included.


## Failing cases

- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.adds one record that names the message heredoc when the blind texts give none
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the file of sed before the in-place option
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the source of cp named by a quoted path with a blank
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for the file of sed after a quoted script that holds a separator
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for the file of sed before the in-place option
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for the file of sed before the in-place option after a commit
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for the file of sed before the in-place option after the limit sudo -s
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for the file of sed with the in-place option after a script span
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for the file of sed with the in-place option after a span of -e
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for the operand of rm named by a quoted path with a blank
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.adds one record that names the message heredoc when the blind texts give none
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the file of sed before the in-place option
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a span as the source of cp named by a quoted path with a blank
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for the file of sed after a quoted script that holds a separator
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for the file of sed before the in-place option
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for the file of sed before the in-place option after a commit
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for the file of sed before the in-place option after the limit sudo -s
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for the file of sed with the in-place option after a script span
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for the file of sed with the in-place option after a span of -e
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for the operand of rm named by a quoted path with a blank
