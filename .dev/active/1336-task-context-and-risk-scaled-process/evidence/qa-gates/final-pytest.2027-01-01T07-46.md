Timestamp: 2027-01-01T07-46
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term --cov-report=json:artifacts/python/coverage-final.json -q
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Restart reason: the final QA loop was restarted on the tree that includes the merge of `origin/main` (`49c91879d`)
Trigger files: none
Duration seconds: 139
Output Summary:
- 17674 passed, 7 skipped, 0 failed in 137.21 s.
- Two earlier attempts ended with exit 75, a launcher queue timeout. No test ran in them.
- Repository: line 98.02% (35901/36625), branch 95.56% (13314/13932).
- `scripts/dev_tools/plan_gate_context.py`: line 100.00% (107/107), branch 100.00% (44/44).
- `scripts/dev_tools/_orchestrator_state_route_decision.py`: line 100.00% (46/46), branch 100.00% (22/22).
- `scripts/dev_tools/plan_gate_discrimination.py`: line 99.29% (139/140), branch 98.08% (51/52).
- `scripts/dev_tools/plan_gate_inventory.py`: line 100.00% (85/85), branch 100.00% (34/34).
- `scripts/dev_tools/validate_orchestrator_state.py`: line 99.53% (212/213), branch 99.00% (99/100).
