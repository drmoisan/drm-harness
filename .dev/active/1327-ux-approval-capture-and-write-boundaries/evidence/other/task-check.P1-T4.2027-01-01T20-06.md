# Task check: P1-T4 (remediation cycle 2)

Timestamp: 2027-01-01T20-06
Command: format check and `Invoke-ScriptAnalyzer` (repository settings) on the seven cycle files through `sh SCRATCH/issue-1327-r1-static.sh`; then `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selection>` (launcher named by its absolute path in the item worktree, `.venv/bin` appended to `PATH`) and the launcher `pytest` suite on the selected Python files
EXIT_CODE: 1
ExpectedExitCode: 1

Output Summary:

- Changed files: `.claude/hooks/ux-write-boundary-command.ps1` and its three byte copies (one SHA-256 for the four files; 415 to 431 lines)
- Selection and rule: `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1`, both `enforce-ux-write-boundary.Targets.Tests.ps1` suites, both `enforce-ux-write-boundary.Tests.ps1` suites, `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1`, `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1`, `tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1`; Python: `test_push_down_claude_resource_contracts.py` and `test_push_down_codex_and_agents_resource_contracts.py`. Rule: the mirrored suite of the changed file, plus every suite that dot-sources or names the file or its copies
- Static: 7 files, 0 with format drift, 0 analyzer findings.
- Pester run: started 2027-01-01T19-56 UTC, ended 2027-01-01T19-58 UTC; 927 passed, 50 failed, 0 skipped (read from the four shard logs of this run; a run with a failing test writes no merged JUnit file).
- Python run: 23 passed, launcher exit 0. Two earlier attempts ended with launcher exit 75 (`TEST_EXECUTION_QUEUE_TIMEOUT`, the machine test-suite lock was held by a Pester run of another worktree); they are queue timeouts, not failures, and the run was repeated.
- Note: the cases of R-001 to R-004 and R-013 to R-016, the reserved-word rows of R-022 and R-023, every existing case, and the parity suite pass. The third row of R-009 (`&>` before a modelled command name) also passes already, because the leading redirection of its second record is now read. The 50 failing cases are only rule S, rule U, and rule D cases named in P1-T1 to P1-T3: 11 cases of the command suite on each copy (R-005, the first two rows of R-006, R-007, the variable row of R-008, the first two rows of R-009, and R-010) and 14 rows in each target suite (the deny row of R-017, R-018, R-019, R-020, and the descriptor-join rows of R-022 and R-023). P1-T5 and P1-T6 make them pass. The exit code is therefore the expected one.

## Failing cases (50)

- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies the descriptor-join operator before a file name on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies mv with the target directory option on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies cp with an inline target directory on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies cp with an attached target directory on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies cp with a cluster that ends in the target directory option on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies cp with an abbreviated target directory option on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies sed with an inline long script option on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies sed with an attached script option on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies sed with an abbreviated in-place option on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies a heredoc operator after the operand under a file-name pattern
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies an attached input redirection under a file-name pattern
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies an attached here-string beside tee under a file-name pattern
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-36 denies a variable after the descriptor-join operator
- enforce-ux-write-boundary.ps1 (Claude): receipt store and reason codes.AC-38 denies Bash with the descriptor-join operator under the fixture store with no run
- ux-write-boundary-command.ps1 in .claude/hooks.modelled write commands.returns exactly the targets of a heredoc operator after a redirection operand
- ux-write-boundary-command.ps1 in .claude/hooks.modelled write commands.returns exactly the targets of an attached input redirection
- ux-write-boundary-command.ps1 in .claude/hooks.modelled write commands.returns exactly the targets of an attached here-string beside tee
- ux-write-boundary-command.ps1 in .claude/hooks.modelled write commands.returns exactly the targets of a spaced here-string beside tee
- ux-write-boundary-command.ps1 in .claude/hooks.modelled write commands.returns exactly the targets of a spaced input redirection beside tee
- ux-write-boundary-command.ps1 in .claude/hooks.modelled write commands.returns exactly the targets of the descriptor-join operator before a file name
- ux-write-boundary-command.ps1 in .claude/hooks.modelled write commands.returns exactly the targets of the attached descriptor-join operator before a file name
- ux-write-boundary-command.ps1 in .claude/hooks.modelled write commands.returns exactly the targets of an operand after a descriptor duplication
- ux-write-boundary-command.ps1 in .claude/hooks.modelled write commands.returns exactly the targets of an operand after the appending both-streams operator
- ux-write-boundary-command.ps1 in .claude/hooks.modelled write commands.returns exactly the targets of the read-write operator with a descriptor
- ux-write-boundary-command.ps1 in .claude/hooks.operand resolution.marks an attached redirection as unresolvable when its operand is a variable after the descriptor-join operator
- ux-write-boundary-command.ps1 in .codex/hooks.modelled write commands.returns exactly the targets of a heredoc operator after a redirection operand
- ux-write-boundary-command.ps1 in .codex/hooks.modelled write commands.returns exactly the targets of an attached input redirection
- ux-write-boundary-command.ps1 in .codex/hooks.modelled write commands.returns exactly the targets of an attached here-string beside tee
- ux-write-boundary-command.ps1 in .codex/hooks.modelled write commands.returns exactly the targets of a spaced here-string beside tee
- ux-write-boundary-command.ps1 in .codex/hooks.modelled write commands.returns exactly the targets of a spaced input redirection beside tee
- ux-write-boundary-command.ps1 in .codex/hooks.modelled write commands.returns exactly the targets of the descriptor-join operator before a file name
- ux-write-boundary-command.ps1 in .codex/hooks.modelled write commands.returns exactly the targets of the attached descriptor-join operator before a file name
- ux-write-boundary-command.ps1 in .codex/hooks.modelled write commands.returns exactly the targets of an operand after a descriptor duplication
- ux-write-boundary-command.ps1 in .codex/hooks.modelled write commands.returns exactly the targets of an operand after the appending both-streams operator
- ux-write-boundary-command.ps1 in .codex/hooks.modelled write commands.returns exactly the targets of the read-write operator with a descriptor
- ux-write-boundary-command.ps1 in .codex/hooks.operand resolution.marks an attached redirection as unresolvable when its operand is a variable after the descriptor-join operator
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies the descriptor-join operator before a file name on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies mv with the target directory option on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies cp with an inline target directory on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies cp with an attached target directory on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies cp with a cluster that ends in the target directory option on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies cp with an abbreviated target directory option on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies sed with an inline long script option on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies sed with an attached script option on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies sed with an abbreviated in-place option on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies a heredoc operator after the operand under a file-name pattern
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies an attached input redirection under a file-name pattern
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies an attached here-string beside tee under a file-name pattern
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies a variable after the descriptor-join operator
- enforce-ux-write-boundary.ps1 (Codex): receipt store, reason codes, and transport.AC-38 denies Bash with the descriptor-join operator under the fixture store with no run
