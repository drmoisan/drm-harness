# Pytest, final QA (P3-T3)

Timestamp: 2026-12-31T23-12
Command: env -u VIRTUAL_ENV XDG_STATE_HOME=<worktree>/artifacts/test-state sh <worktree>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term-missing --cov-report=json:SCRATCH/final-pytest-cov.json
EXIT_CODE: 0
Output Summary: 17147 passed, 0 failed, 6 skipped in 230.66 s. Line coverage 98.00 percent and branch coverage 95.50 percent, both equal to the baseline.

- Pass type: full
- Tier: CURRENT
- Restart reason: phase 3 restarted after the first Pester pass; this suite ran once
- Trigger files: none for this suite (no Python file changed)
- Duration seconds: 233

| Metric | Baseline (`pytest.2026-12-31T19-27.md`) | Final |
|---|---|---|
| Passed / failed / skipped | 17147 / 0 / 6 | 17147 / 0 / 6 |
| Line | 98.00 (35416 of 36140) | 98.00 (35416 of 36140) |
| Branch | 95.50 (13122 of 13740) | 95.50 (13122 of 13740) |

No file has lower coverage than in the baseline JSON report, and there is no new failing test.
