# Phase 0 baseline: pytest (#1328)

Timestamp: 2027-01-02T07-06
Command: `env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term-missing --cov-report=json:SCRATCH/pytest-base.json` (`-n auto` comes from the suite; the launcher named by its absolute path in the item worktree)
EXIT_CODE: 0
Output Summary: 17964 passed, 7 skipped, 0 failed. Repo-wide line coverage 98.04 percent (36156 of 36880) and branch coverage 95.60 percent (13440 of 14058). Each in-scope file is at or above 95.28 percent line and 90.91 percent branch coverage.

Head: 3f7ae43372aa0bdf828dfde2b0c746ccdf7ee579
Baseline source: local run. The child records `child_ci: integration_only`, so its `Phase 0 baseline` is a local run (`## Phase 0 Requirements` of `atomic-plan-contract`).
Pass type: full
Tier: CURRENT
Duration seconds: 139
Queue timeouts (launcher exit 75): 0
Failing tests: none, so no cause or disposition is recorded.
Scope: this is the first full run on the tree that combines #1327 with #1370, #1307, #1368, and #1378.

## Coverage

| Scope | Lines | Line coverage | Branches | Branch coverage |
| --- | --- | --- | --- | --- |
| Repository (the `source` list of `pyproject.toml`) | 36156 / 36880 | 98.04% | 13440 / 14058 | 95.60% |
| `scripts/dev_tools` only | 18504 / 19122 | 96.77% | 6534 / 7030 | 92.94% |
| `scripts/dev_tools/resolve_codex_deployment.py` | 83 / 83 | 100.00% | 18 / 18 | 100.00% |
| `scripts/dev_tools/generate_codex_agent_variants.py` | 121 / 127 | 95.28% | 40 / 44 | 90.91% |

The `scripts/dev_tools` row allows a comparison with earlier runs of this epic, which used `--cov=scripts.dev_tools`. The final gate uses the command above.

## Skipped tests

`test_parallel_manifest_bash_parity.py` 5 (the fixture declares no accessor expectation), `test_blast_radius_speed_first.py` 1, and `test_blast_radius_regression_452.py` 1. Each gives its reason in the run output, and none is a UX test.

The working tree was clean after the run.
