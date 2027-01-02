# Phase gate P1 (issue #1381)

Timestamp: 2027-01-02T07-43
Command: static stages: the steps of the table, run from SCRATCH/issue-1381-gate-static.sh and SCRATCH/issue-1381-repo-static.sh; unit stage: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh with pester -TestPath, pytest, and jest-extension over the union below
EXIT_CODE: 0
Output Summary: One clean pass. Static stages: each step exit 0 with 0 findings. Unit stage: Pester 4237 passed and 0 failed, pytest 51 passed and 0 failed, Jest 6 passed and 0 failed.
Head: bd97c267393a47c07a1bdd9f2e280cadb442b8f7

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

The first form of the PowerShell step used PowerShell runspaces. The analyzer does not support that use and did not finish, so that helper process was ended and the step was run in four processes. The tree did not change between the steps.

## Union and selection rule

Rule: the mirrored test files of each changed hook file, each test file that loads or names a changed file, the parity, identity, and bundle contract tests that read the four copies, and the two hook hygiene suites, as [P1-T9] lists them.

- Pester (18 files): tests/scripts/claude-hooks/ux-write-boundary-command-structure.Tests.ps1, tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1, tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1, tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1, tests/scripts/claude-hooks/ux-write-boundary-command-scan.Tests.ps1, tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1, tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1, tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1, tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1, tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1, tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1, tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1,  tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1, tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1, tests/scripts/codex-hooks/hook-dependency-failure.Codex.Tests.ps1, tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1, tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1, tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1
- pytest (6 files in tests/scripts/dev_tools): test_push_down_claude_resource_contracts.py, test_push_down_codex_and_agents_resource_contracts.py, test_push_down_claude_pack_manifest_completeness.py, test_push_down_codex_and_agents_pack_manifest_completeness.py, test_push_down_pack_manifest_dependency_closure.py, test_codex_core_manifest_closure.py
- Jest (jest-extension): extensions/drm-harness/test/lib/push-down/push-down-bundle-manifest-completeness.test.ts

No case failed. Queue timeouts: 0.
