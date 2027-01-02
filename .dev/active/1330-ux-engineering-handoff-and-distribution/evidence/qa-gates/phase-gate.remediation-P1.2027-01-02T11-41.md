# Phase gate P1 of remediation cycle 1 (issue #1330)

Timestamp: 2027-01-02T11-41
Command: static stages (1 to 4 and the contract checks of 6) for Python, TypeScript, and PowerShell; then `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh` with `pester -TestPath`, `pytest --no-cov`, and `jest-extension` over the union below
EXIT_CODE: 0
Output Summary: clean pass, run inline on commit 2992137049995287dc2c99d6243406081ea0a8a5 with a clean tree, which stayed clean. Pester 1758 passed, pytest 43 passed, Jest 18 passed; 0 failed.

| Stage | Result |
| --- | --- |
| Python: `black --check`, `ruff check`, `pyright`, Codex variant generator `--check`, quality-tier check | exit 0 each |
| TypeScript: Prettier check, ESLint, TSC | exit 0 each |
| PowerShell: format check and analyzer over 1343 scanned and 995 further tracked files | 0 to format, 0 findings |
| PowerShell: leak scan; `Invoke-HarnessGeneration.ps1 -Check` | exit 0 each |
| Pester | 1758 passed, 0 failed |
| pytest | 43 passed, 0 failed |
| Jest | 3 suites, 18 passed, 0 failed |

Union, by the list of [P1-T4] and the standing selection:

- Pester: `tests/scripts/claude-lib/ux-workflow/`, `tests/scripts/ux-workflow/acceptance/`, `ClaudeLibModuleConvention.Tests.ps1`, `enforce-ux-agent-write-scope.Tests.ps1`, `ux-hooks.Registration.Tests.ps1`, `hook-dependency-failure.Claude.Tests.ps1`, `PreToolUseDispatch.Parity.Tests.ps1`, `invoke-pretooluse-dispatch.Tests.ps1`, `cleanup-merged-worktrees-workflow.EndToEnd.Tests.ps1`, `ux-skills-and-agents-contract.Tests.ps1`, `ux-implementation-handoff-skill-contract.Tests.ps1`, `enforcement-hooks-no-python-invocation.Tests.ps1`, and `test-name-uniqueness.Tests.ps1`.
- pytest: `test_push_down_codex_ux_workflow_virtual_directory.py`, `test_ux_epic_pack_manifest_placement.py`, `test_push_down_claude_resource_contracts.py`, `test_push_down_pack_manifest_dependency_closure.py`, and `test_ux_handoff_potential_consumability.py`.
- Jest: `codex-agents-ux-workflow-directory.test.ts`, `codex-only-ux-install.test.ts`, and `push-down-bundle-manifest-completeness.test.ts`.

Coverage of the changed files is read in the final gates, as the plan states.
