Timestamp: 2027-01-01T05-35
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-runtime; the same launcher with pytest and 32 contract files
EXIT_CODE: 1
Output Summary:
- Task: P4-T5.
- Changed files: scripts/harness-generation/sources/skills/feature-promotion-lifecycle.substitutions.json, scripts/harness-generation/sources/skills/python-change-budget-router.substitutions.json, scripts/harness-generation/sources/skills/powershell-change-budget-router.substitutions.json, scripts/harness-generation/sources/skills/csharp-change-budget-router.substitutions.json, .agents/skills/python-change-budget-router/references/standard.md, .agents/skills/powershell-change-budget-router/references/standard.md, .agents/skills/csharp-change-budget-router/references/standard.md.
- Selection rule: the contract tests that read the changed Markdown, JSON, and configuration paths.
- Selected tests: risk-scaled-route-contract.Tests.ps1, test_csharp_orchestration_contracts.py, test_minor_audit_acceptance_criteria_contracts.py.
- One run on the sources of P4-T2 to P4-T7 covered the six tasks, because the launcher queue was busy (five attempts ended with exit 75).
- Static checks: PoshQC format, analyze, and leak scan, and black, ruff, and pyright on the changed Python files: exit 0, 0 findings, no file rewritten.
- Pester, folder tests/scripts/claude-runtime: 4246 passed, 104 failed. pytest, 32 contract files: 628 passed, 13 failed.
- Pending until P4-T8: every failing RSR, TCC, and pytest row reads a generated file or a bundle copy. The four substitution files parse, and each `find` value occurs exactly once after the earlier entries are applied. The source rows of RSR-ROUTER-RISK-RULE, RSR-SMALL-COMBINED, RSR-BOOTSTRAP, and RSR-STANDARD-ROUTING pass.
