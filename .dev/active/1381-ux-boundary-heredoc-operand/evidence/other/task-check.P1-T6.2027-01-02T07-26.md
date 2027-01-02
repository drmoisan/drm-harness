# Task check P1-T6 (issue #1381)

Timestamp: 2027-01-02T07-26
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/ux-write-boundary-command-structure.Tests.ps1 tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1 tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1 tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1 tests/scripts/claude-hooks/ux-write-boundary-command-scan.Tests.ps1 tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1 tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1 tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1 tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1 tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1 tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1 tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 2877 tests, 2857 passed, 20 failed. Every failing case is an H1, H2, or H3 [expect-fail] case of P1-T2 or P1-T3, which P1-T7 makes pass.

- Changed files: ux-write-boundary-command.ps1 (four locations)
- Selection rule: the mirrored tests, every suite that loads the command file, and the parity, identity, and help contract tests
- Static: sh SCRATCH/issue-1381-static.sh, exit code 0, 8 files, 0 files differ from the formatter output, 0 analyzer findings. Type checking is not applicable.

## Failing cases

- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a live substitution attached to a redirection operand with a run with UX_BOUNDARY_TARGET_NOT_DERIVABLE
- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a live substitution with a store path as the operand of rm with a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a live substitution with a store path as the operand of rm without a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a store path after a prefix word with an option that is not modelled with a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Claude): hidden write operands.denies a store path after a prefix word with an option that is not modelled without a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a live substitution attached to a redirection operand with a run with UX_BOUNDARY_TARGET_NOT_DERIVABLE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a live substitution with a store path as the operand of rm with a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a live substitution with a store path as the operand of rm without a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a store path after a prefix word with an option that is not modelled with a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- enforce-ux-write-boundary.ps1 (Codex): hidden write operands.denies a store path after a prefix word with an option that is not modelled without a run with UX_BOUNDARY_RECEIPT_STORE_WRITE
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.gives a record and no target for a live substitution attached to a redirection operand
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for a live substitution as a redirection operand
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for a live substitution as the operand of rm
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for a live substitution before the operand of rm
- ux-write-boundary-command.ps1 plain forms in .claude/hooks.message heredoc and live substitution operands.returns the store path as a word for rm after a prefix word with an option that is not modelled
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.gives a record and no target for a live substitution attached to a redirection operand
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for a live substitution as a redirection operand
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for a live substitution as the operand of rm
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for a live substitution before the operand of rm
- ux-write-boundary-command.ps1 plain forms in .codex/hooks.message heredoc and live substitution operands.returns the store path as a word for rm after a prefix word with an option that is not modelled
