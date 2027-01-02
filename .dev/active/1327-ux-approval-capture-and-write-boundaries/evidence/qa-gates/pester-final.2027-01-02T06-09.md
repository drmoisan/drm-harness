# pester-final (remediation cycle 4, issue #1327)

Timestamp: 2027-01-02T06-09
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester` (full run, one `Invoke-PoshQCParallelTest` in coverage mode; the launcher named by its absolute path in the item worktree; `.venv/bin` of the worktree appended to `PATH`)
EXIT_CODE: 0
Output Summary: Full Pester run of the final QA pass: 43379 tests, 0 failed, 0 errors, 19 skipped. Repo-wide line coverage 97.3016 percent. The changed hook files are at 100.00 percent (parser, scan, structure) and at 95.86 and 94.00 percent (entry files).

Head: 1fa1f566587b823bc54120cccf0f1e0c6c8d7802
Pass type: full
Tier: CURRENT
Restart reason: none. This is the one full run of the cycle, on the tree after the last change outside evidence (commit 1fa1f5665; the one later commit changes evidence and the checkbox state of the plan).
Trigger files: none
Duration seconds: 675

- Run started 2027-01-02T05-57 UTC and ended 2027-01-02T06-09 UTC (suite wall-clock 675.3 s, 25 shards, 4 workers). Every shard exited 0.
- `artifacts/pester/pester-junit.xml`: 43379 tests, 43360 passed, 0 failed, 0 errors, 19 skipped (existing skips), in 1066 test files.
- Failing tests: none.
- Repo-wide line coverage (`artifacts/pester/powershell-coverage.xml`): 58452 of 60073, 97.3016% (97.30%).
- Queue timeouts (launcher exit 75): 0.
- Integration tests (stage 7) run in CI and were not run locally.
- `git status --short` was empty after the run.
- Copies of the JUnit and coverage files of this run are kept as SCRATCH/issue-1327-r4-final-junit.xml and SCRATCH/issue-1327-r4-final-cov.xml.

## Line coverage of the changed production files

| File | Covered / total | Line coverage | Threshold 85% |
| --- | --- | --- | --- |
| `.claude/hooks/ux-write-boundary-command.ps1` | 233 / 233 | 100.00% | met |
| `.codex/hooks/ux-write-boundary-command.ps1` | 233 / 233 | 100.00% | met |
| `.claude/hooks/ux-write-boundary-command-scan.ps1` | 148 / 148 | 100.00% | met |
| `.codex/hooks/ux-write-boundary-command-scan.ps1` | 148 / 148 | 100.00% | met |
| `.claude/hooks/ux-write-boundary-command-structure.ps1` | 175 / 175 | 100.00% | met |
| `.codex/hooks/ux-write-boundary-command-structure.ps1` | 175 / 175 | 100.00% | met |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 139 / 145 | 95.86% | met |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 141 / 150 | 94.00% | met |

PowerShell has no branch measurement.

## Refused wrapper

A first call that started this run through a script under SCRATCH was refused by the test-execution policy hook before any suite started (`TEST_EXECUTION_POLICY_BLOCKED: hidden wrapper suite launch`). The script was deleted and the launcher was called directly, which is the form the refusal names.
