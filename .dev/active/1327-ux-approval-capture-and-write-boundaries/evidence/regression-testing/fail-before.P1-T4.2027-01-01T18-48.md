# Fail-before evidence: P1-T4 (remediation cycle 1)

Timestamp: 2027-01-01T18-48
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selection>` (launcher named by its absolute path in the item worktree, `.venv/bin` appended to `PATH`)
EXIT_CODE: 1
ExpectedExitCode: 1

Output Summary: the selection (`tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1`) ran at the commit before the correction. 63 cases passed and 9 failed. Every failing case is a new case of this task that the plan names as expected to fail; every other case passed. The 9 failing rows are the rows that expect a denial in the Codex deny form (exit 2 with the reason on stderr): R-023 (5), R-025 (3), and R-026 (1). The 4 new rows of R-024 and PF-001 passed. P1-T5 and P1-T6 make the failing rows pass.

## Failing cases (9)

- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies the attached > redirection on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies the attached >> redirection on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies rm behind env with the unset option on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies rm behind sudo with the user option on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies rm behind time with the portability option on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies an attached redirection to a variable
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies an option of a prefix word that is not modelled
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-36 denies a relative operand behind env with the directory option
- enforce-ux-write-boundary.ps1 (Codex): receipt store, reason codes, and transport.AC-38 denies Bash with an attached redirection under the fixture store with no run
