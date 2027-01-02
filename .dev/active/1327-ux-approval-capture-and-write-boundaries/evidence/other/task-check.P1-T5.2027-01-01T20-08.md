# Task check: P1-T5 (remediation cycle 2)

Timestamp: 2027-01-01T20-08
Command: format check and `Invoke-ScriptAnalyzer` (repository settings) on the seven cycle files through `sh SCRATCH/issue-1327-r1-static.sh`; then `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <selection>` (launcher named by its absolute path in the item worktree, `.venv/bin` appended to `PATH`, no coverage) and the launcher `pytest` suite on the selected Python files
EXIT_CODE: 1
ExpectedExitCode: 1

Output Summary:

- Changed files: `.claude/hooks/ux-write-boundary-command.ps1` and its three byte copies (one SHA-256 for the four files; 431 to 461 lines)
- Selection and rule: `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1`, both `enforce-ux-write-boundary.Targets.Tests.ps1` suites, both `enforce-ux-write-boundary.Tests.ps1` suites, `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1`, `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1`, `tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1`; Python: `test_push_down_claude_resource_contracts.py` and `test_push_down_codex_and_agents_resource_contracts.py`. Rule: the mirrored suite of the changed file, plus every suite that dot-sources or names the file or its copies
- Static: 7 files, 0 with format drift, 0 analyzer findings.
- Pester run: started and ended 2027-01-01T20-08 UTC (7 seconds, scoped run without coverage); 961 passed, 16 failed, 0 skipped (read from the four shard logs of this run; a run with a failing test writes no merged JUnit file).
- Python run: 23 passed, launcher exit 0.
- Tree: the run is on the head after the integration sync (`evidence/other/integration-sync.2027-01-01T20-08.md`).
- Note: the cases of R-005 to R-012, R-017, R-018, and the remaining rows of R-022 and R-023 pass, every existing case passes unedited, and the parity suite passes. The 16 failing cases are only the rule D rows of R-019 (5) and R-020 (3) in each target suite; P1-T6 makes them pass. The exit code is therefore the expected one.

## Failing cases (16)

- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies mv with the target directory option on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies cp with an inline target directory on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies cp with an attached target directory on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies cp with a cluster that ends in the target directory option on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies cp with an abbreviated target directory option on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies sed with an inline long script option on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies sed with an attached script option on a production path
- enforce-ux-write-boundary.ps1 (Claude): Bash write commands.AC-35 denies sed with an abbreviated in-place option on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies mv with the target directory option on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies cp with an inline target directory on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies cp with an attached target directory on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies cp with a cluster that ends in the target directory option on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies cp with an abbreviated target directory option on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies sed with an inline long script option on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies sed with an attached script option on a production path
- enforce-ux-write-boundary.ps1 (Codex): shell write commands.AC-35 denies sed with an abbreviated in-place option on a production path
