# Phase 0 Baseline - pytest (P0-T3)

Timestamp: 2026-12-31T15-26
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term-missing:skip-covered --cov-report=json:SCRATCH/p0-pytest-cov.json --ignore=tests/scripts/dev_tools/test_blast_radius_speed_first.py (launcher pytest suite: poetry run pytest -n auto)
EXIT_CODE: 0
Output Summary:
- Pass type: full; Tier: CURRENT; 17147 passed, 0 failed, 6 skipped in 127.03 s
- Repo-wide (coverage source from pyproject [tool.coverage.run]): line 97.80% (35467/36263), branch 95.20% (13124/13786)
- scripts/dev_tools/_blast_radius_scheduling.py: line 100.00% (174/174), branch 100.00% (40/40)
- scripts/dev_tools/_parallel_drift_scheduling.py: line 100.00% (47/47), branch 100.00% (18/18)
- scripts/dev_tools/parallel_drift_detection.py: line 100.00% (80/80), branch 100.00% (26/26)
- scripts/dev_tools/_parallel_state_records.py: line 100.00% (191/191), branch 100.00% (96/96)
- scripts/dev_tools/parallel_manifest_contract.py: line 100.00% (168/168), branch 100.00% (82/82)

Notes:
- The run started after the P1-T1 work in progress was on disk (the new module scripts/dev_tools/_blast_radius_speed_first.py and the three-line speed_first admission in config_conflict_tolerance). The new P1-T1 test file was excluded with --ignore, so the counts are the pre-change test population; _blast_radius_speed_first.py is a new file with no pre-change run and is judged against the thresholds at P5-T6.
- The JSON report is kept as SCRATCH/baseline-pytest-cov.json for the P5-T6 comparison.
