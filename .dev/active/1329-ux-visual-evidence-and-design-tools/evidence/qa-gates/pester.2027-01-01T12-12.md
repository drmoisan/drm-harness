# Final gate: Pester

Timestamp: 2027-01-01T11-56
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` (full run, one `Invoke-PoshQCParallelTest`, coverage on; `.venv/bin` of this worktree appended to PATH)
EXIT_CODE: 0
Head: ad09b6c6340b17af09c75744afc4ea02f20a2c7a
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 620

Output Summary:

- `artifacts/pester/pester-junit.xml`: 37148 tests, 37129 passed, 0 failed, 19 skipped (4 workers, 585 s).
- Baseline (`baseline/pester.2027-01-01T09-43.md`): 36664 tests, 36645 passed, 0 failed, 19 skipped. The 484 added tests are the 13 files under `tests/scripts/claude-lib/ux-evidence/`. No new failing test; the number of skipped tests is unchanged.
- `GUARDS` in the same report: `enforcement-hooks-no-python-invocation.Tests.ps1` 46 tests, 0 failures; `test-name-uniqueness.Tests.ps1` 5 tests, 0 failures.
- `FileSizePolicy.RepoGate.Tests.ps1` 5 tests, 0 failures; `HarnessGeneration.RepoGate.Tests.ps1` 3 tests, 0 failures.
- Queue timeouts (exit 75, same command repeated, other worktrees held the lock): 2027-01-01T11-54.
- Coverage: `coverage-comparison` artifact of the same run.
