# Fail-before evidence: P1-T3 (remediation cycle 2)

Timestamp: 2027-01-01T19-54
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` (launcher named by its absolute path in the item worktree, `.venv/bin` appended to `PATH`)
EXIT_CODE: 1
ExpectedExitCode: 1

Output Summary: the selection (`tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1`) ran at the commit before the correction, started 2027-01-01T19-52 UTC and ended 2027-01-01T19-54 UTC. 79 cases passed and 27 failed, 0 skipped (read from the one shard log of this run; a run with a failing test writes no merged JUnit file). Every failing case is a new row of this task that expects a denial in the Codex deny form (exit 2 with the reason on stderr): R-013 (3), R-015 (4), R-016 (4), R-017 (1), R-018 (3), R-019 (5), R-020 (3), R-022 (2), and R-023 (2). Every other case passed, including the new rows that expect no output: R-014 (3), R-021 (2), the `exec ls` row of R-016, and the other-path row of R-017. P1-T4 to P1-T6 make the failing rows pass.

## Failing cases (27)

- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies rm after the reserved word then on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies touch after the reserved word do on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies rm after a leading redirection with a descriptor on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies rm after an appending assignment on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies rm after a subscript assignment on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies rm behind sudo with backslashes before both names on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies rm after a line continuation on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies rm behind exec on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies rm behind exec with the name option on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies rm behind nice with the adjustment option on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies rm behind builtin on a production path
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
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies a variable operand after the reserved word then
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies a variable after the descriptor-join operator
- enforce-ux-write-boundary.ps1 (Codex): receipt store, reason codes, and transport.AC-38 denies Bash with rm after a reserved word under the fixture store with no run
- enforce-ux-write-boundary.ps1 (Codex): receipt store, reason codes, and transport.AC-38 denies Bash with the descriptor-join operator under the fixture store with no run
