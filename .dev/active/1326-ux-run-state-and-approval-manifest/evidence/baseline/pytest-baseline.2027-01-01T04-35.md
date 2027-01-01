# Phase 0 baseline: pytest

Timestamp: 2027-01-01T04-35
Command: `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest -n auto --cov=scripts.dev_tools --cov-branch --cov-report=term-missing --cov-report=json:SCRATCH/issue-1326-pytest-baseline.json`
EXIT_CODE: 0
Duration seconds: 140
Tier: CURRENT
Local-run reason: this item is a fast-mode, `child_ci` `integration_only` epic child, so no CI merge-base baseline is used.

Output Summary:

- 17543 passed, 0 failed, 7 skipped in 124.94 s.
- Package `scripts.dev_tools` (JSON report): line 18092 of 18710, 96.70%; branch 6342 of 6838, 92.75%.
- `scripts/dev_tools/validate_orchestration_artifacts.py`: line 146 of 149, 97.99%; branch 52 of 56, 92.86%.
- `scripts/dev_tools/push_down_codex_and_agents_customizations.py`: line 109 of 111, 98.20%; branch 16 of 18, 88.89%.
- Pre-existing failures: none. Queue timeouts: 0.
