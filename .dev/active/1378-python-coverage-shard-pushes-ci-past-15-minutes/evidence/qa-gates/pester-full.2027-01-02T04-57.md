Timestamp: 2027-01-02T04-57
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 362
Output Summary:
- 39145 tests: 39132 passed, 0 failed, 0 errors, 13 skipped (artifacts/pester/pester-junit.xml). Run-scope record: full.
- Coverage from artifacts/pester/powershell-coverage.xml, compared with the CI merge-base baseline (run 53244560893):

| Measure | CI baseline (windows-latest) | This run (local Linux) |
|---|---|---|
| Repository line coverage | 97.32% | 97.24% (55271 of 56840) |
| scripts/ci/Select-PythonTestShard.ps1 line coverage | 89.86% | 90.67% (68 of 75) |
| Passed / failed | 39249 / 0 | 39132 / 0 |

- Both coverage conditions are met: the script is above 85% and above 89.86%, and the repository is above 85%. All lines that this change adds to the script are covered; the seven uncovered lines are existing ones.
- PowerShell has no branch coverage figure.
- The platforms differ, so a drop in another file is not judged here; the CI comparison of the pull request judges it. Six unchanged files are lower than in the baseline:
  - HookDispatchRunner.psm1, Invoke-ParallelAdmission.ps1, .codex/hooks/hook-dispatch.ps1, and Measure-HookProcessCost.ps1: each has a suite in the integration lane, which a local run excludes. This is the likely cause.
  - new-claude-worktree-session.ps1: two of its tests run only on Windows and are skipped here.
  - PoshQC.ParallelCoverage.psm1: one line; the cause was not examined.
- The lower passed count has the same two causes as far as examined (integration lane excluded, tests for Windows skipped). The exact difference was not traced test by test.
