# Phase 0 baseline: Pester

Timestamp: 2027-01-01T10-08
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` (full run, one `Invoke-PoshQCParallelTest`; `.venv/bin` of the worktree appended to PATH)
EXIT_CODE: 0
Duration seconds: 586
Tier: CURRENT
Local-run reason: this item is a fast-mode, `child_ci` `integration_only` epic child, so no CI merge-base baseline is used.

Output Summary:

- Run started 2027-01-01T10-08 UTC and ended 2027-01-01T10-18 UTC (586 s including admission; suite wall-clock 585.22 s, 4 workers).
- `artifacts/pester/pester-junit.xml`: 36668 tests, 36649 passed, 0 failed, 0 errors, 19 skipped.
- Repo-wide line coverage (`artifacts/pester/powershell-coverage.xml`): 53978 of 55543, 97.18%.
- `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1`: 178 of 184, 96.74%.
- `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1`: 189 of 189, 100.00%.
- Failing tests: none.
- Queue timeouts (launcher exit 75): 0.
- Copies of the JUnit and coverage files of this run are kept as SCRATCH/issue-1327-base-junit.xml and SCRATCH/issue-1327-base-cov.xml.
