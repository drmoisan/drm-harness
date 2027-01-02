# Phase 0 baseline: pytest

Timestamp: 2027-01-01T10-05
Command: `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest -n auto --cov=scripts.dev_tools --cov-branch --cov-report=term-missing --cov-report=json:SCRATCH/issue-1327-pytest-baseline.json`
EXIT_CODE: 0
Duration seconds: 171
Tier: CURRENT
Local-run reason: this item is a fast-mode, `child_ci` `integration_only` epic child, so no CI merge-base baseline is used.

Output Summary:

- 17814 passed, 0 failed, 7 skipped (pytest session 124.45 s; 171 s including admission).
- Package `scripts.dev_tools` (JSON report totals): line 18346 of 18964, 96.74%; branch 6468 of 6964, 92.88%.
- `scripts/dev_tools/push_down_codex_and_agents_customizations.py`: line 110 of 112, 98.21%; branch 16 of 18, 88.89%.
- Pre-existing failures: none.
- Queue timeouts (launcher exit 75): 0.
