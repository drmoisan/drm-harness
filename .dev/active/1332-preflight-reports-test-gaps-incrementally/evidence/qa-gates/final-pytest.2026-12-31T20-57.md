Timestamp: 2026-12-31T20-22
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term-missing --cov-report=json:artifacts/python/coverage.json --junitxml=artifacts/python/junit.xml
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: none
Trigger files: none
Duration seconds: 369
Output Summary:
- 17284 passed, 6 skipped in 362.76s (0:06:02).
- Repository-wide: line 98.00% (35503/36227), branch 95.51% (13156/13774).
- `scripts/dev_tools/plan_gate_discrimination.py`: line 99.28% (137/138), branch 98.08% (51/52).
- `scripts/dev_tools/plan_gate_inventory.py`: line 100.00% (85/85), branch 100.00% (34/34).
