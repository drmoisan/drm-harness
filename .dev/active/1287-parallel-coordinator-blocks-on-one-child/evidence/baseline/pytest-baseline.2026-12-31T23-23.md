# pytest Phase 0 Baseline ([P0-T3])

Timestamp: 2026-12-31T23-23
Command: env -u VIRTUAL_ENV XDG_STATE_HOME=artifacts/test-state (worktree-local) sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest --cov --cov-branch --cov-report=term-missing --cov-report=json:SCRATCH/pytest-base.json --junitxml=SCRATCH/pytest-base.xml (the launcher adds -n auto)
EXIT_CODE: 0
Output Summary: 17147 passed, 0 failed, 6 skipped. Repo-wide line coverage 98.00% (35416 of 36140 statements); branch coverage 95.50% (13122 of 13740 branches), both from the JSON report totals.

- Pass type: full
- Tier: CURRENT
- Restart reason: none
- Trigger files: none
- Duration seconds: 130

Pass state of the disposition-list files (`tests/scripts/dev_tools/`), including the unaffected epic-surface file:

| File | Passed | Failed | Skipped |
|---|---|---|---|
| test_parallel_orchestrator_surface_contracts.py | 38 | 0 | 0 |
| test_completion_gate_documentation_contracts.py | 44 | 0 | 0 |
| test_ci_gate_all_checks_contracts.py | 35 | 0 | 0 |
| test_parallel_orchestrator_permission_contracts.py | 3 | 0 | 0 |
| test_push_down_claude_resource_contracts.py | 14 | 0 | 0 |
| test_push_down_claude_pack_manifest_completeness.py | 2 | 0 | 0 |
| test_parallel_complexity_routing_contracts.py | 11 | 0 | 0 |
| test_parallel_issue_adoption_skill_contracts.py | 16 | 0 | 0 |
| test_parallel_issue_combination_contracts.py | 24 | 0 | 0 |
| test_parallel_mutation_rejection_signal_contracts.py | 28 | 0 | 0 |
| test_bash_command_shape_surfaces.py | 12 | 0 | 0 |
| test_skill_bundle_contract_repo.py | 10 | 0 | 0 |
| test_epic_bounded_child_return_contract.py | 7 | 0 | 0 |
| test_orchestrator_state_remediation_docs.py | 15 | 0 | 0 |
| test_claude_rules_frontmatter.py | 9 | 0 | 0 |
| test_push_down_issue_824_follow_ups.py | 58 | 0 | 0 |
| test_scratch_location_contracts.py | 26 | 0 | 0 |
| test_push_down_pack_manifest_dependency_closure.py | 18 | 0 | 0 |
| test_epic_orchestrate_main_sync_contract.py | 18 | 0 | 0 |
