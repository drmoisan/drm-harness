Timestamp: 2026-12-31T18-02
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term --cov-report=json:SCRATCH/base-pytest.json
EXIT_CODE: 0
Output Summary:
- Full suite, one `pytest -n auto` run with coverage, 121.95 s. Earlier launcher starts that ended with exit 75 (queue timeout) ran no test.
- Tests: 17147 passed, 0 failed, 6 skipped.
- Repo-wide line coverage: 98.00% (35416 of 36140 statements). Repo-wide branch coverage: 95.50% (13122 of 13740 branches). Both are read from the JSON report totals.
- No Python production file is in scope.
