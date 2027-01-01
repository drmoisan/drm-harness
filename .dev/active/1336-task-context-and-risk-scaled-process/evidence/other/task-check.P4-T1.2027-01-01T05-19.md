Timestamp: 2027-01-01T05-19
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <3 files>; the same launcher with pester -TestPath <3 files>; black, ruff, and pyright on the two doc tests; PoshQC format, analyze, and leak scan
EXIT_CODE: 1
Output Summary:
- Task: P4-T1.
- Changed files: .claude/skills/atomic-plan-contract/SKILL.md, .agents/skills/atomic-plan-contract/SKILL.md, scripts/harness-generation/sources/rules/plan-acceptance-gates.md, scripts/harness-generation/sources/rules/plan-acceptance-gates.json, tests/scripts/dev_tools/test_plan_gate_document_docs.py, tests/scripts/dev_tools/test_plan_gate_scratch_docs.py, tests/scripts/claude-runtime/task-context-contract.Tests.ps1.
- Selection rule: the contract tests that read the changed Markdown paths, plus the changed test files.
- Selected tests: test_plan_gate_document_docs.py, test_plan_gate_scratch_docs.py, test_single_pass_preflight_contracts.py, task-context-contract.Tests.ps1, planning-contract-wording.Tests.ps1, test-cadence-wording.Tests.ps1.
- Static checks: exit 0, 0 findings, no file rewritten.
- pytest: 64 passed, 4 failed. Pester: 487 passed, 14 failed. Every failure reads a generated file or a bundle copy.
- Pending until P4-T8 (pytest): test_rule_file_states_g11_to_g14_sections, test_rule_file_documents_g10, test_plan_contract_copies_carry_design_level_section, test_atomic_plan_contract_states_shipped_set_through_g10.
- Pending until P4-T8 (Pester): the -CLAUDE-BUNDLE and -AGENTS-BUNDLE rows of TCC-BLOCK-FORM, TCC-TEST-ROW-REQUIRED, TCC-TASK-LINE, TCC-START-FROM-BLOCK, TCC-MATCH-LANGUAGE, TCC-LIMITS, and TCC-TRIVIAL-DEFECT.
- Queue timeouts (exit 75): one pytest attempt and one Pester attempt, run again.
