# Task check, remediation cycle 2: task-check.R2-P1-T1 (issue #1381)

Timestamp: 2027-01-02T09-24
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 506 tests, 462 passed, 44 failed. The only failing cases are the 44 planned [expect-fail] cases, which P1-T3 makes pass. Selection rule: the changed test file; no production file changed. The run is the fail-before run.

- Changed files: tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1
- Static: sh SCRATCH/issue-1381-r1-static.sh, exit code 0, 5 files, 0 files differ from the formatter output, 0 analyzer findings. Type checking is not applicable.

## Failing cases

- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a double-quoted path with a blank
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a path with a backslash-blank pair
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a quoted path with a blank after 2>>
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a quoted path with a blank in a later command
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a quoted path with a blank in cp --target-directory=
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a quoted relative path with a blank and dot segments
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a quoted store folder with a blank before a span
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a quoted store folder with a blank before an attached substitution
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a quoted tilde path with a blank and a dot segment
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a single-quoted path with a semicolon
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a single-quoted path with parentheses
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a single-quoted path written with backslashes
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a store path after a cluster of cp whose letter stands in a span
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for a store path attached to cp -t after a redirection to a span
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for a store path attached to cp -t after a span
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for a store path attached to cp -t after a span behind env -C
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for a store path in a quoted cp --target-directory= after a span
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for a store path in cp --target-directory= after a live substitution
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for a store path in cp --target-directory= after a span
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for a store path in mv --target-directory= after a span
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for a store path in the abbreviated cp --target= after a span
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for a store path in the cluster mv -ft after a span
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a double-quoted path with a blank
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a path with a backslash-blank pair
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a quoted path with a blank after 2>>
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a quoted path with a blank in a later command
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a quoted path with a blank in cp --target-directory=
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a quoted relative path with a blank and dot segments
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a quoted store folder with a blank before a span
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a quoted store folder with a blank before an attached substitution
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a quoted tilde path with a blank and a dot segment
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a single-quoted path with a semicolon
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a single-quoted path with parentheses
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a single-quoted path written with backslashes
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the exact operand as a word for a store path after a cluster of cp whose letter stands in a span
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for a store path attached to cp -t after a redirection to a span
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for a store path attached to cp -t after a span
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for a store path attached to cp -t after a span behind env -C
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for a store path in a quoted cp --target-directory= after a span
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for a store path in cp --target-directory= after a live substitution
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for a store path in cp --target-directory= after a span
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for a store path in mv --target-directory= after a span
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for a store path in the abbreviated cp --target= after a span
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for a store path in the cluster mv -ft after a span
