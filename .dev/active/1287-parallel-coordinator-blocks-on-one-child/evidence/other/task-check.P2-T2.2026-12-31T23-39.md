# Task check P2-T2

Timestamp: 2026-12-31T23-39
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <Pester selection below>; env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <pytest selection below>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: Pester exit 1, 1196 passed and 6 failed of 1202, all 6 in the new suite and expected at this point; T6, T9, and T13 pass, and the T3 failure message lists only the merge-conflict part, so the turn gap and step 3 parts pass. Python selection exit 0, 388 passed, including test_merge_on_green_always_rereads_every_check, test_parallel_orchestrator_surface_contracts.py, and test_completion_gate_documentation_contracts.py.

- Changed files: `.claude/skills/parallel-orchestrate/SKILL.md` and `extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md` (identical change).
- Format, lint, and type check: no tool applies to Markdown.
- Selection rule: the contract tests that read a changed path, which are the new suite plus the plan's disposition list.
- Still-expected failures: T2, T3 (merge-conflict part only), T7, T10, T11, T12 (agent copies).

Pester selection:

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

pytest selection:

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
