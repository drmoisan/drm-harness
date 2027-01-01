# Task check: P1-T5 (remediation cycle 1)

Timestamp: 2027-01-01T18-52
Command: format check and `Invoke-ScriptAnalyzer` (repository settings) on the seven cycle files through `sh SCRATCH/issue-1327-r1-static.sh`; then `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selection>` (launcher named by its absolute path in the item worktree, `.venv/bin` appended to `PATH`) and the launcher `pytest` suite on the selected Python files
EXIT_CODE: 1
ExpectedExitCode: 1

Output Summary:

- Changed files: `.claude/hooks/ux-write-boundary-command.ps1` and its three byte copies (one SHA-256 for the four files)
- Selection and rule: `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1`, both `enforce-ux-write-boundary.Targets.Tests.ps1` suites, both `enforce-ux-write-boundary.Tests.ps1` suites, `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1`, `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1`, `tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1`; Python: `test_push_down_claude_resource_contracts.py` and `test_push_down_codex_and_agents_resource_contracts.py`. Rule: the mirrored suite of the changed file, plus every suite that dot-sources or names the file or its copies
- Static: 7 files, 0 with format drift, 0 analyzer findings.
- Pester run: started 2027-01-01T18-50 UTC, ended 2027-01-01T18-52 UTC; 785 passed, 60 failed, 0 skipped (read from the shard logs; a run with a failing test writes no merged JUnit file).
- Python run: 23 passed, launcher exit 0.
- Note: Every case of R-001 to R-009 and every F1 row of R-023 to R-026 passes on both runtimes, and the parity suite passes. The 60 failing cases are only the F2 cases named in P1-T2 to P1-T4 (50 in the context named prefix word options, 5 rows in each target suite); P1-T6 makes them pass. The exit code is therefore the expected one.

## Failing cases (60)

- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies rm behind env with the unset option on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies rm behind sudo with the user option on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies rm behind time with the portability option on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-36 denies an option of a prefix word that is not modelled
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-36 denies a relative operand behind env with the directory option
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
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies rm behind env with the unset option on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies rm behind sudo with the user option on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies rm behind time with the portability option on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies an option of a prefix word that is not modelled
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies a relative operand behind env with the directory option
