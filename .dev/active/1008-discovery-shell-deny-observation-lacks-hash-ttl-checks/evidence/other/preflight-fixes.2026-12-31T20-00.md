# Preflight Fixes

Timestamp: 2026-12-31T20-00
Plan: .dev/active/1008-discovery-shell-deny-observation-lacks-hash-ttl-checks/plan.2026-12-30T18-59.md

## Fix 1

- Location: `## Write Set`
- Defect class: write-set entry that no task writes
- Change: the entry `artifacts/python/**` was removed.
- Basis: P0-T3 and P3-T3 (and the P1-T7, P2-T2, and P2-T4 pytest selections) run the launcher `pytest` suite, whose built-in command is `poetry run pytest -n auto`. The `addopts` value in `pyproject.toml` supplies `--cov-report=lcov:artifacts/python/lcov.info` but no `--cov`, and pytest-cov registers its plugin only when `--cov` is present, so no report is written. No task passes `--cov` or `--junitxml`, and neither selected test file writes under `artifacts/`. The launcher writes only its run-scope record, which `artifacts/test-execution/**` covers.
