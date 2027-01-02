Timestamp: 2027-01-02T04-57
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --dist worksteal --cov --cov-branch --cov-report=term-missing --cov-report=json:artifacts/python/coverage.json
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 107
Output Summary:
- 17696 passed, 0 failed, 7 skipped (17703 tests), 8 workers, started after the Pester run had ended.
- Coverage from the JSON report (artifacts/python/coverage.json), compared with the CI merge-base baseline (run 53244560893, ubuntu-latest):

| Measure | CI baseline | This run (local Linux) |
|---|---|---|
| Line coverage | 98.02% | 98.02% (35901 of 36625) |
| Branch coverage | 95.56% | 95.56% (13314 of 13932) |
| Tests | 17713 (17706 passed, 7 skipped) | 17703 (17696 passed, 7 skipped) |

- Test difference, from a comparison of the test ids: one test is new (test_shard_pytest_step_distributes_with_worksteal), and 11 tests of the integration lane are not run locally (6 in test_unicode_integration.py, 5 in test_pr_context_integration.py). 17713 + 1 - 11 = 17703. There is no other difference.
- One unchanged file is lower than in the baseline: scripts/dev_tools/atomic_executor/qc_runner_process.py, 58.06% and 61.29%, one line. The excluded integration tests are the likely cause. Every other file is equal or higher in line coverage.
- The thresholds (85% line, 75% branch) are met. The run time is from a machine with 8 workers and proves no time saving in CI.
