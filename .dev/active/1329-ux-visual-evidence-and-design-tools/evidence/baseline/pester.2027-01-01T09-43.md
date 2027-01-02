# Phase 0 baseline: Pester

Timestamp: 2027-01-01T09-32
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` (full run, one `Invoke-PoshQCParallelTest`, coverage on; `.venv/bin` of this worktree appended to PATH)
EXIT_CODE: 0
Duration seconds: 581
Tier: CURRENT
Local-run reason: this item is a fast-mode, `child_ci` `integration_only` epic child, so no CI merge-base baseline is used.

Output Summary:

- `artifacts/pester/pester-junit.xml`: 36664 tests, 36645 passed, 0 failed, 19 skipped (4 workers).
- Repository-wide line coverage (`artifacts/pester/powershell-coverage.xml`): 53978 of 55543, 97.18%.
- Pre-existing failures: none. Queue timeouts: 0.
- The tree held no implementation change. The new `.claude/lib/ux-evidence/` files have no pre-change figure.
