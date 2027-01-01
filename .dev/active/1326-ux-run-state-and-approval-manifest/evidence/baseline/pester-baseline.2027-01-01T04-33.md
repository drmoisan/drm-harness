# Phase 0 baseline: Pester

Timestamp: 2027-01-01T04-33
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` (full run, one `Invoke-PoshQCParallelTest`; `.venv/bin` appended to PATH)
EXIT_CODE: 0
Duration seconds: 663
Tier: CURRENT
Local-run reason: this item is a fast-mode, `child_ci` `integration_only` epic child, so no CI merge-base baseline is used.

Output Summary:

- Passing run: started 2027-01-01T04-21 UTC, ended 2027-01-01T04-32 UTC (663 s including admission; suite wall-clock 602.42 s, 4 workers).
- `artifacts/pester/pester-junit.xml`: 36090 tests, 36071 passed, 0 failed, 0 errors, 19 skipped.
- Repo-wide line coverage (`artifacts/pester/powershell-coverage.xml`): 53401 of 54965, 97.15%.
- `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1`: 177 of 183, 96.72%.
- `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1`: 188 of 188, 100.00%.
- Pre-existing failures: none.
- Queue timeouts (launcher exit 75, suite not started, same command re-run): 5. Starts 2027-01-01T04-12, 04-14, 04-16, 04-18, and 04-19 UTC; the lock was held by a Pester run of another worktree (issue 1354).
