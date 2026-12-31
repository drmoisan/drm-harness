Timestamp: 2026-12-31T19-12
Command: black, ruff check, and pyright on plan_gate_discrimination.py; prettier on plan-gate-discrimination.ts and jest.config.cjs, eslint on plan-gate-discrimination.ts, and npm run typecheck; then the launcher with `pytest` over tests/scripts/dev_tools/test_plan_gate_*.py and test_validate_orchestration_artifacts_plan_gates.py, and with `jest-extension --runTestsByPath` over the plan-gate-*.test.ts and orchestration-artifacts*.test.ts files
EXIT_CODE: 1
Output Summary:
- Static steps: no finding in the project lint scope. `jest.config.cjs` is outside that scope (`eslint src test`); a direct eslint call on it reports the `require()` imports that were already there.
- pytest: 379 passed, 5 failed. Every wiring case passes. The 5 failures are documentation cases that P2-T3 and P2-T5 own: `test_plan_contract_copies_carry_design_level_section`, `test_atomic_plan_contract_states_shipped_set_through_g10`, `test_rule_file_states_g11_to_g14_sections`, `test_rule_file_states_g14_undetectable_omissions`, `test_rule_file_documents_g10`.
- Jest: 16 suites, 355 passed, 0 failed.
- The G1 to G13 suites pass with no edit to their expected findings.
