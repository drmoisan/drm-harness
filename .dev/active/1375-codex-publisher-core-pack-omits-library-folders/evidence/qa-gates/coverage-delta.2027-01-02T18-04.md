# Coverage comparison

Timestamp: 2027-01-02T18-04
Command: env -u VIRTUAL_ENV poetry run python SCRATCH/issue-1375-cov.py SCRATCH/issue-1375-coverage.json
EXIT_CODE: 0
Output Summary:
- new module scripts/dev_tools/push_down_codex_virtual_resources.py: line 100.00% (48/48), branch 100.00% (12/12).
- main module scripts/dev_tools/push_down_codex_and_agents_customizations.py: line 98.68% (75/76), branch 90.00% (9/10).
- changed executable lines: all covered. The one uncovered line and branch of the main module is the empty-list return of _parse_packs_argument, which this branch does not change.
- baseline: CI merge-base evidence (evidence/baseline/ci-baseline.pytest.2027-01-02T17-55.md), main module line 98.25 / branch 88.89, repository line 98.04 / branch 95.6.
- post-change local figures: main module 98.68 / 90.00, repository 98.04 / 95.61. The baseline is from CI, so no drop is judged locally; the CI-to-CI comparison runs at S9.
