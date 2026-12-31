# Pytest baseline (P0-T3)

Timestamp: 2026-12-31T19-27
Command: env -u VIRTUAL_ENV XDG_STATE_HOME=<worktree>/artifacts/test-state sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term-missing --cov-report=json:SCRATCH/base/pytest-cov.json
EXIT_CODE: 0
Output Summary: 17147 passed, 0 failed, 6 skipped in 204.51 s. Combined coverage 97.31 percent.

| Metric (JSON report totals) | Covered | Total | Percent |
|---|---|---|---|
| Line | 35416 | 36140 | 98.00 |
| Branch | 13122 | 13740 | 95.50 |

The terminal report's TOTAL row gives 36140 statements, 724 missed, 13740 branches, 526 partial, 97 percent.

Sampler: exactly one `SCRATCH/issue-1339-sampler.py` was running. `SCRATCH/samples.jsonl` has 40 rows of this run.
