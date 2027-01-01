# Task check P2-T1

Timestamp: 2026-12-31T23-34
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <Pester selection below>; env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest <pytest selection below>
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: Pester exit 1, 1193 passed and 9 failed of 1202, all 9 in the new suite and expected at this point; T1, T4, T5, T8, and T14 pass. Python selection exit 0, 388 passed, including test_orchestrate_skill_first_thirteen_headings_match_required_layout and test_every_prescribed_parent_write_target_has_a_persona_write_grant.

- Changed files: `.claude/skills/parallel-orchestrate/SKILL.md` and `extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md` (identical change).
- Format, lint, and type check: no tool applies to Markdown.
- Selection rule: the contract tests that read a changed path, which are the new suite plus the plan's disposition list.
- Still-expected failures: T2 (agent section absent), T3 (turn gap, step 3, and merge-conflict parts), T6 (merge section part), T7, T9 (turn gap and step 3 parts), T13; and T10, T11, and T12, whose failure messages list only the two agent copies.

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
