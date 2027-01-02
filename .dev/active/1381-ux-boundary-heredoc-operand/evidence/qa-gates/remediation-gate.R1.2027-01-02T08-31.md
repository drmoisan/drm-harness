# Remediation gate R1 (issue #1381)

Timestamp: 2027-01-02T08-31
Command: static stages: the steps of the table, run from SCRATCH/issue-1381-repo-static.sh and SCRATCH/issue-1381-r1-gate-static.sh; unit stage: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh with pester -TestPath ... -Coverage, pytest, and jest-extension over the union below
EXIT_CODE: 0
Output Summary: One clean pass. Static stages: each step exit 0 with 0 findings. Unit stage: Pester 4293 passed and 0 failed, pytest 51 passed and 0 failed, Jest 6 passed and 0 failed. Line coverage of STRUCT 202 of 202 and CMD 236 of 236, 100.00 percent, in .claude/hooks and in .codex/hooks.
Head: bf9f8ac427cac417ae69e472b1774a8845e772e7

## Static stages and stage 6 (repository-wide)

| Step | Exit | Result |
| --- | --- | --- |
| Invoke-Formatter comparison without a write, 2296 tracked PowerShell files | 0 | 0 files differ |
| Invoke-ScriptAnalyzer with the repository settings, 2296 files | 0 | 0 findings |
| poetry run black --check . | 0 | 1096 files unchanged |
| poetry run ruff check | 0 | 0 |
| poetry run pyright | 0 | 0 errors |
| prettier --check (extension) | 0 | 0 |
| npm run lint (extension) | 0 | 0 |
| npm run typecheck (extension) | 0 | 0 |
| python -m scripts.dev_tools.check_quality_tiers | 0 | 45 entries, 45 projects |
| python -m scripts.dev_tools.generate_codex_agent_variants --check | 0 | no drift |
| Invoke-HarnessGeneration.ps1 -Check | 0 | no drift |
| Invoke-PoshQCLeakScan | 0 | 1135 files, 0 failures |

The analyzer threw one null-reference error for one file in part 1 of the 4 parallel parts, so that file had no result. Part 1 (574 files) was run again alone and ended with exit 0, no error, and 0 findings. The tree did not change between the steps.

## Union and selection rule

Rule: the lists of [P1-T9] of plan.2027-01-02T01-49.md, unchanged: the mirrored test files of each changed hook file, each test file that loads or names a changed file, the parity, identity, and bundle contract tests that read the four copies, and the two hook hygiene suites.

- Pester, tests/scripts/claude-hooks: ux-write-boundary-command-structure.Tests.ps1, ux-write-boundary-command.PlainForms.Tests.ps1, ux-write-boundary-command.ProbeTable.Tests.ps1, ux-write-boundary-command.Tests.ps1, ux-write-boundary-command-scan.Tests.ps1, ux-write-boundary.Parity.Tests.ps1, enforce-ux-write-boundary.Tests.ps1, enforce-ux-write-boundary.Targets.Tests.ps1, hook-dependency-failure.Claude.Tests.ps1, PreToolUseDispatch.Parity.Tests.ps1
- Pester, tests/scripts/codex-hooks: enforce-ux-write-boundary.Tests.ps1, enforce-ux-write-boundary.Targets.Tests.ps1, cross-tree-helper-identity.Tests.ps1, hook-dependency-failure.Codex.Tests.ps1
- Pester, tests/scripts/claude-runtime: ux-approve-skill-contract.Tests.ps1, hook-dependency-guard-completeness.Tests.ps1, enforcement-hooks-no-python-invocation.Tests.ps1, test-name-uniqueness.Tests.ps1
- pytest (6 files in tests/scripts/dev_tools): test_push_down_claude_resource_contracts.py, test_push_down_codex_and_agents_resource_contracts.py, test_push_down_claude_pack_manifest_completeness.py, test_push_down_codex_and_agents_pack_manifest_completeness.py, test_push_down_pack_manifest_dependency_closure.py, test_codex_core_manifest_closure.py
- Jest (jest-extension): extensions/drm-harness/test/lib/push-down/push-down-bundle-manifest-completeness.test.ts

## Coverage

| File | Covered / total | Line coverage |
| --- | --- | --- |
| .claude/hooks/ux-write-boundary-command-structure.ps1 | 202 / 202 | 100.00% |
| .codex/hooks/ux-write-boundary-command-structure.ps1 | 202 / 202 | 100.00% |
| .claude/hooks/ux-write-boundary-command.ps1 | 236 / 236 | 100.00% |
| .codex/hooks/ux-write-boundary-command.ps1 | 236 / 236 | 100.00% |

Both executable lines that [P1-T3] changed are covered in both trees. The repo-wide figure of a selection run is not evidence and is not stated.

No case failed. Queue timeouts: 1 (exit 75 on the first Pester attempt, which ran no test).
