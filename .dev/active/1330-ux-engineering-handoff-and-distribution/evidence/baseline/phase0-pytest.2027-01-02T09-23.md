# Phase 0 baseline: pytest (issue #1330)

Timestamp: 2027-01-02T09-23
Head: 33ce10e54 (no source file differs from the merged tree 71cd4d59a)
Command: `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov=src --cov=scripts.dev_tools --cov=packages/discovery-runtime/src --cov=.claude/lib/docs/python --cov-branch --cov-report=term-missing --cov-report=json:SCRATCH/issue-1330-pytest-base.json` (the suite adds `-n auto`)
EXIT_CODE: 0
Baseline source: local run. The child records `child_ci: integration_only`, so its `Phase 0 baseline` is a local run (`## Phase 0 Requirements` of `atomic-plan-contract`)
Pass type: full
Tier: CURRENT
Queue timeouts (launcher exit 75): 0
Failing tests: none, so no cause is recorded
Duration seconds: 129

Output Summary: 18118 passed, 0 failed, 7 skipped. Repository line coverage 98.04 percent and branch coverage 95.60 percent.

## Coverage

| Scope | Lines | Line coverage | Branches | Branch coverage |
| --- | --- | --- | --- | --- |
| Repository | 36156 / 36880 | 98.04% | 13440 / 14058 | 95.60% |
| `scripts/dev_tools/push_down_codex_and_agents_customizations.py` | 111 / 113 | 98.23% | 16 / 18 | 88.89% |

## Skipped tests

5 of `test_parallel_manifest_bash_parity.py` (the fixture declares no accessor expectation), 1 of `test_blast_radius_regression_452.py`, and 1 of `test_blast_radius_speed_first.py`.
