# Final QC: pytest (issue #1330)

Timestamp: 2027-01-02T11-06
Head: 39b9cd202ff5d7965ae517e0393d277e987fc4aa
Command: `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov=src --cov=scripts.dev_tools --cov=packages/discovery-runtime/src --cov=.claude/lib/docs/python --cov-branch --cov-report=term-missing --cov-report=json:artifacts/python/coverage.json` (the suite adds `-n auto`)
EXIT_CODE: 0
Pass type: full
Duration seconds: 114

Output Summary: 18126 passed, 0 failed, 7 skipped. Repository line coverage 98.04 percent and branch coverage 95.60 percent.

| Scope (`artifacts/python/coverage.json`) | Lines | Line coverage | Branches | Branch coverage |
| --- | --- | --- | --- | --- |
| Repository | 36157 / 36881 | 98.04% | 13440 / 14058 | 95.60% |
| `scripts/dev_tools/push_down_codex_and_agents_customizations.py` (changed) | 112 / 114 | 98.25% | 16 / 18 | 88.89% |

Skipped tests: the same 7 as in the baseline. `artifacts/python/lcov.info` was written by the same run.
