# Final QC: pester

Timestamp: 2027-01-02T08-21
Command: run-test-suite.sh pester (one full coverage run; launcher named by its absolute path in the item worktree; .venv/bin of the worktree appended to PATH)
EXIT_CODE: 0
Output Summary: 44337 tests: 44324 passed, 0 failed, 0 errors, 13 skipped (the same count as the baseline). Each of the 1084 tracked test files outside the integration and golden lanes has a result.

Head: ed9410edc1401396c9a34c379453645b2b1a18fb
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 451
Queue timeouts (launcher exit 75): 0
Failing tests: none

| File | Covered / total | Line coverage |
| --- | --- | --- |
| Repository | 58670 / 60289 | 97.31% |
| `.claude/hooks/enforce-ux-agent-write-scope.ps1` | 84 / 84 | 100.00% |
| `.claude/lib/codex-routing/CodexDeployment.psm1` | 68 / 68 | 100.00% |

PowerShell has no branch measurement.
