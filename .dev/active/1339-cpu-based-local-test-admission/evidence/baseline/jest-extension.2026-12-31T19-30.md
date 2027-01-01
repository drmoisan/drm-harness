# Jest extension baseline (P0-T4)

Timestamp: 2026-12-31T19-30
Command: env XDG_STATE_HOME=<worktree>/artifacts/test-state sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary --coverageReporters=lcov
EXIT_CODE: 0
Output Summary: 450 suites passed; 7375 tests passed, 0 failed, 1 skipped in 66.956 s.

| Metric | Covered | Total | Percent |
|---|---|---|---|
| Line | 79193 | 81028 | 97.73 |
| Branch | 12722 | 13355 | 95.26 |

Sampler: exactly one `SCRATCH/issue-1339-sampler.py` was running. `SCRATCH/samples.jsonl` has 13 rows of this run.
