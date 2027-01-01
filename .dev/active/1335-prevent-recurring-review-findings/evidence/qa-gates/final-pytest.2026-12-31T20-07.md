Timestamp: 2026-12-31T20-04
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term --cov-report=json:SCRATCH/issue-1335-full-py.json
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 192
Output Summary:
- Full suite, one pytest -n auto run with coverage, on the tree after the merge of origin/main.

| Figure | Baseline | Final |
|---|---|---|
| Passed | 17147 | 17189 |
| Failed | 0 | 0 |
| Skipped | 6 | 6 |
| Line coverage | 98.00% (35416 of 36140) | 98.00% (35416 of 36140) |
| Branch coverage | 95.50% (13122 of 13740) | 95.50% (13122 of 13740) |

- New failing tests: none. Repo-wide drop: none. No Python file has a different line or branch figure.
- Count difference: 42 more tests, all from this branch. Two are in test_check_quality_tiers.py; 40 are the parametrized cases of the seven new functions in test_single_pass_preflight_contracts.py (4, 16, 4, 4, 4, 4, and 4). The merge changed no pytest file, so main adds none.
- An earlier run on the tree before the merge was stopped before it ended. It gave no result and is neither a pass nor a failure.
