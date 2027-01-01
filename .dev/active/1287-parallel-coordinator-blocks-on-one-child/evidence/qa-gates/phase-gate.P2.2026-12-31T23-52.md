# Phase gate P2

Timestamp: 2026-12-31T23-52
Command: sh SCRATCH/issue-1287-static.sh -All; pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check; pwsh -NoProfile -File SCRATCH/issue-1287-leak.ps1 (Invoke-PoshQCLeakScan); then the launcher .claude/skills/test-execution-policy/scripts/run-test-suite.sh with pytest <union>, jest-extension <union>, and pester -TestPath <union>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Stage 1 format (repository, 2031 PowerShell files): exit 0, 0 files with drift. No tool applies to Markdown.
- Stage 2 lint (repository, PSScriptAnalyzer): exit 0, 0 findings.
- Stage 3 type check: not applicable (no Python or TypeScript file changed).
- Stage 4 architecture-boundary: Invoke-PoshQCLeakScan exit 0, 0 failures; no other architecture suite applies to the changed files.
- Stage 6 contract: harness-generation check exit 0, "harness-generation: no drift"; the contract suites are part of the unit union.
- Stage 5 pytest union: exit 0, 388 passed, 0 failed.
- Stage 5 Jest union: exit 0, 2 suites and 36 tests passed, 0 failed.
- Stage 5 Pester union: exit 1, 1198 passed, 4 failed of 1202 (shard JUnit files).
- Failures: only the expect-fail tests of [P1-T1] that read AGENT copies, each confirmed failing: T2, T10, T11, T12. Every other test passed.
- Restart: the first pass was discarded because one Invoke-ScriptAnalyzer call ended with an internal error (no finding, no PowerShell file changed in this phase); the whole gate was run again from stage 1 and this record is that clean pass.
- Selection rule: the plan's phase-gate selection rule, which is the new suite plus every file of the plan's disposition list, because each one reads a path the phase changed.

Pester union:

- tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1
- tests/scripts/harness/HarnessParityMatrix.RepoGate.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-drift-gate.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output-resolution.Tests.ps1
- tests/scripts/claude-hooks/subagentstop-envelope-orchestrator-family.Registration.Tests.ps1
- tests/scripts/claude-hooks/mcp-tool-name-matchers.Tests.ps1
- tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1
- tests/scripts/claude-runtime/agent-memory-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/checkpoint-hygiene-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/concurrent-review-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/owner-directives-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1
- tests/scripts/claude-runtime/planner-worktree-removal-contract.Tests.ps1
- tests/scripts/claude-runtime/regeneration-path-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/parallel-gate-wording.Tests.ps1
- tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1
- tests/scripts/claude-runtime/policy-toolchain-naming.Tests.ps1
- tests/scripts/claude-runtime/NestingDepthContract.Tests.ps1
- tests/scripts/claude-runtime/fable-policy-authority-wording.Tests.ps1

pytest union:

- tests/scripts/dev_tools/test_parallel_orchestrator_surface_contracts.py
- tests/scripts/dev_tools/test_completion_gate_documentation_contracts.py
- tests/scripts/dev_tools/test_ci_gate_all_checks_contracts.py
- tests/scripts/dev_tools/test_parallel_orchestrator_permission_contracts.py
- tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py
- tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py
- tests/scripts/dev_tools/test_parallel_complexity_routing_contracts.py
- tests/scripts/dev_tools/test_parallel_issue_adoption_skill_contracts.py
- tests/scripts/dev_tools/test_parallel_issue_combination_contracts.py
- tests/scripts/dev_tools/test_parallel_mutation_rejection_signal_contracts.py
- tests/scripts/dev_tools/test_bash_command_shape_surfaces.py
- tests/scripts/dev_tools/test_skill_bundle_contract_repo.py
- tests/scripts/dev_tools/test_epic_bounded_child_return_contract.py
- tests/scripts/dev_tools/test_orchestrator_state_remediation_docs.py
- tests/scripts/dev_tools/test_claude_rules_frontmatter.py
- tests/scripts/dev_tools/test_push_down_issue_824_follow_ups.py
- tests/scripts/dev_tools/test_scratch_location_contracts.py
- tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py
- tests/scripts/dev_tools/test_epic_orchestrate_main_sync_contract.py

Jest union:

- extensions/drm-harness/test/packaging/additive-index-wiring.test.ts
- extensions/drm-harness/test/lib/development-docs/write-scopes.contract.test.ts
