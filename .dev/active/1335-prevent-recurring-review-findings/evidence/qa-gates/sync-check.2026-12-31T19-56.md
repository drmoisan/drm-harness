Timestamp: 2026-12-31T19-43
Command: static stages and contract checks across the repository (scripts under SCRATCH); sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh with pytest, jest-extension, jest, and pester -TestPath, each over the selection below
EXIT_CODE: 0
Output Summary:
- Reason: origin/main was merged into the branch (merge commit 3a4879c10). It brought #1341, #1338, and #1342. Pre-merge base: e263b6165.
- One clean pass; no step failed or rewrote a tracked file.

Static stages, whole repository:

| Step | Exit | Result |
|---|---|---|
| Black | 0 | 0 files rewritten |
| Ruff | 0 | 0 findings |
| Pyright | 0 | 0 errors, 0 warnings |
| PowerShell format | 0 | 0 files rewritten, by hash before and after |
| PSScriptAnalyzer | 0 | 0 findings |
| Leak scan | 0 | 991 files, 0 failures |
| Root Prettier check, ESLint, tsc | 0, 0, 0 | 0 findings |
| Extension Prettier check, ESLint, tsc (source and test) | 0, 0, 0 | 0 findings |
| Tier check | 0 | 41 entries, 41 projects |
| Codex variant check | 0 | no drift |

Unit stage, no coverage gate:

| Suite | Files | Passed | Failed | Skipped |
|---|---|---|---|---|
| pytest | 96 | 2079 | 0 | 0 |
| Jest, extension | 70 | 1320 | 0 | 0 |
| Jest, root | 1 | 2 | 0 | 0 |
| Pester | 116 | 6846 | 0 | 0 |

Selection rule:
- Changed paths: the union of the paths changed from e263b6165 to the branch tip before the merge (148b6bca4) and from e263b6165 to origin/main (9aec8aca0). 40 paths remain after the feature records below .dev/active and .dev/potential are left out; those are evidence and planning text, and the selection does not cover them.
- Selected: each changed test file; each test file that names a changed module, script, skill, agent, rule, plan template, or package manifest; and each test file that uses a test helper or data file which names one of them.
- The rule is broad. package.json, package-lock.json, and the plan template name also match tests that only use the name as fixture text.
- Not selected: two integration-lane files, tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.Integration.Tests.ps1 and extensions/drm-harness/test/extension.integration.test.ts. CI runs that lane.

Final checks repeated on the merged tree:
- Static checks of P3-T1: repeated above, because main changed PowerShell files, and because the phase-gate form requires them across the repository.
- P2-T5 byte evidence: repeated in skill-byte-change.2026-12-31T19-44.md, because the merge base and two of the four skills changed.
- P3-T3 to P3-T5: run once, on the merged tree.

Final checks not repeated:
- P3-T2, the full Pester suite, ran on the tree before the merge (final-pester.2026-12-31T19-25.md). The sync-check rule asks for a selection, not a full run. The Pester files of both sides are in the selection above, including the three files of this branch and the blast-radius files of #1338. Its per-file coverage stays valid for the two new PowerShell files, because the merge changed neither them nor their tests. The full suite on the merged tree is the CI run on the PR head. The repo-wide PowerShell coverage of the merged tree was not measured locally.
- P2-T1 to P2-T3 are not repeated, because ReviewFinding.psm1 did not change.

Pester files:
- tests/scripts/ci/CiDocsOnlyPathsConfig.Tests.ps1
- tests/scripts/ci/HarnessSelfTest.Tests.ps1
- tests/scripts/ci/Invoke-HarnessSelfTest.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-invocation-origin.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate-release.Ci.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate-release.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.Release.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-wave-barrier.FolderResolution.Tests.ps1
- tests/scripts/claude-hooks/enforce-model-routing-receipt.Release.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-absolute-paths.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-mode-resolution.TargetFolder.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-release-receipt.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-release.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.DevRoot.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.ReleaseAllowance.Tests.ps1
- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-cohort-barrier.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-cohort-barrier.WorktreeResolution.Tests.ps1
- tests/scripts/claude-hooks/enforce-parallel-drift-gate.Tests.ps1
- tests/scripts/claude-hooks/enforce-pr-author-skill.Release.Tests.ps1
- tests/scripts/claude-hooks/epic-invocation-nesting-depth.Tests.ps1
- tests/scripts/claude-hooks/hook-records-only-context.Tests.ps1
- tests/scripts/claude-hooks/hook-release-allowance-context.Parity.Tests.ps1
- tests/scripts/claude-hooks/hook-release-allowance-context.Tests.ps1
- tests/scripts/claude-hooks/hook-release-pull-request-context.Tests.ps1
- tests/scripts/claude-hooks/validate-agent-memory-committed.Tests.ps1
- tests/scripts/claude-hooks/validate-human-exception-runbook-output.Tests.ps1
- tests/scripts/claude-hooks/validate-orchestrator-output.MutationRejection.Tests.ps1
- tests/scripts/claude-hooks/validate-task-researcher-output.Coverage.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadius.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.WriteSetReproduction.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusConfig.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusExtraction.Path.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadiusNormalization.Tests.ps1
- tests/scripts/claude-lib/development-docs/DevelopmentDocsRoot.Tests.ps1
- tests/scripts/claude-lib/docs/DocsPageMetadata.ReviewDate.Tests.ps1
- tests/scripts/claude-lib/docs/DocumentationEstateEpicTemplate.Tests.ps1
- tests/scripts/claude-lib/docs/DocumentationEstateOnboarding.Tests.ps1
- tests/scripts/claude-lib/orchestrator-state/OrchestratorStateCompletion.Tests.ps1
- tests/scripts/claude-lib/orchestrator-state/OrchestratorStateIssueAdoption.Tests.ps1
- tests/scripts/claude-lib/orchestrator-state/OrchestratorStateRoutingContract.Tests.ps1
- tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.PrecedenceGate.Tests.ps1
- tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.Tests.ps1
- tests/scripts/claude-lib/review-verdict/ReviewVerdictEligibility.PullRequest.Tests.ps1
- tests/scripts/claude-lib/runbook/RunbookCommandVersion.Tests.ps1
- tests/scripts/claude-runtime/NestingDepthContract.Tests.ps1
- tests/scripts/claude-runtime/agent-memory-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/checkpoint-hygiene-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/child-ci-opt-out-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/claude-runtime-structure.Tests.ps1
- tests/scripts/claude-runtime/concurrent-review-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1
- tests/scripts/claude-runtime/cross-epic-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/early-start-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/fable-policy-authority-wording.Tests.ps1
- tests/scripts/claude-runtime/fast-mode-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/less-evidence-contract.Tests.ps1
- tests/scripts/claude-runtime/light-remediation-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/owner-directives-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/parallel-gate-wording.Tests.ps1
- tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1
- tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1
- tests/scripts/claude-runtime/planner-worktree-removal-contract.Tests.ps1
- tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1
- tests/scripts/claude-runtime/policy-toolchain-naming.Tests.ps1
- tests/scripts/claude-runtime/pr-author-coordinator-topology-contract.Tests.ps1
- tests/scripts/claude-runtime/pr-author-issue-link-contract.Tests.ps1
- tests/scripts/claude-runtime/push-down-privacy-wording.Tests.ps1
- tests/scripts/claude-runtime/records-only-route-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/regeneration-path-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/review-verdict-skill-contract.Tests.ps1
- tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1
- tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1
- tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1
- tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1
- tests/scripts/codex-hooks/codex-epic-runtime-contracts.Tests.ps1
- tests/scripts/codex-hooks/codex-preimplementation-gate-absolute-paths.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-merge-gate-release.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-dev-root.Tests.ps1
- tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-release-allowance.Tests.ps1
- tests/scripts/codex-hooks/epic-child-launch-contract.Tests.ps1
- tests/scripts/codex-hooks/epic-child-worktree-launcher.Tests.ps1
- tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1
- tests/scripts/dev-tools/Get-ReviewFindingReport.Tests.ps1
- tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1
- tests/scripts/dev-tools/Invoke-FullReleaseFlow.Tests.ps1
- tests/scripts/dev-tools/Invoke-MarketplacePublish.Tests.ps1
- tests/scripts/dev-tools/Invoke-ReleaseTagPush.Tests.ps1
- tests/scripts/dev-tools/ProcessReductionChain.Tests.ps1
- tests/scripts/dev-tools/ReviewFinding.Report.Tests.ps1
- tests/scripts/dev-tools/ReviewFinding.Tests.ps1
- tests/scripts/dev-tools/SideloadedExtensionPublish.Invoke.Tests.ps1
- tests/scripts/dev-tools/SideloadedExtensionPublish.Tests.ps1
- tests/scripts/dev-tools/StageTimingDocumentation.Tests.ps1
- tests/scripts/dev-tools/new-potential-entry.TemplateRoot.Tests.ps1
- tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1
- tests/scripts/harness-generation/HarnessMcpConfig.Tests.ps1
- tests/scripts/harness/HarnessInventory.Tests.ps1
- tests/scripts/harness/HarnessParityMatrix.Tests.ps1
- tests/scripts/harness/HarnessSkillContract.Tests.ps1
- tests/scripts/powershell/Publish-DrmHarnessExtension.Tests.ps1
- tests/scripts/product-rename/Invoke-ProductRename.Apply.Tests.ps1
- tests/scripts/product-rename/Invoke-ProductRename.Tests.ps1
- tests/scripts/product-rename/Invoke-ProductRenameGuard.Tests.ps1
- tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1
- tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1
- tests/scripts/product-rename/ProductRename.Surface.Tests.ps1
- tests/scripts/workflows/VerifyPublishedReleasesWorkflow.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.Regeneration.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewGuard.Tests.ps1
- tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewPaths.Tests.ps1
- tests/scripts/claude-lib/blast-radius/BlastRadius.KeyPartition.Tests.ps1
- tests/scripts/codex-hooks/enforce-epic-merge-gate-review.Tests.ps1
- tests/scripts/product-rename/ProductRename.Report.Tests.ps1

Python files:
- tests/discovery_runtime/analyzer/test_dependencies.py
- tests/discovery_runtime/analyzer/test_dependency_projection_limits.py
- tests/discovery_runtime/analyzer/test_repository.py
- tests/scripts/dev_tools/codex_native_converter/test_rewrites.py
- tests/scripts/dev_tools/discovery/test_domain_neutrality.py
- tests/scripts/dev_tools/discovery/test_init_models.py
- tests/scripts/dev_tools/test_bash_command_shape_surfaces.py
- tests/scripts/dev_tools/test_blast_radius_config_parity.py
- tests/scripts/dev_tools/test_blast_radius_extraction.py
- tests/scripts/dev_tools/test_blast_radius_normalization.py
- tests/scripts/dev_tools/test_build_discovery_runtime_io.py
- tests/scripts/dev_tools/test_check_quality_tiers.py
- tests/scripts/dev_tools/test_ci_gate_all_checks_contracts.py
- tests/scripts/dev_tools/test_ci_gate_epic_child_contracts.py
- tests/scripts/dev_tools/test_claude_planning_integrity_contracts.py
- tests/scripts/dev_tools/test_claude_rules_frontmatter.py
- tests/scripts/dev_tools/test_codex_agent_wrapper_contracts.py
- tests/scripts/dev_tools/test_codex_handoff_contract_parity.py
- tests/scripts/dev_tools/test_completion_gate_documentation_contracts.py
- tests/scripts/dev_tools/test_discovery_documentation_contracts.py
- tests/scripts/dev_tools/test_epic_bounded_child_return_contract.py
- tests/scripts/dev_tools/test_epic_orchestrate_main_sync_contract.py
- tests/scripts/dev_tools/test_epic_orchestrator_permission_contracts.py
- tests/scripts/dev_tools/test_epic_skill_script_citations_shipped.py
- tests/scripts/dev_tools/test_evidence_timestamp_contracts.py
- tests/scripts/dev_tools/test_execution_environment_brief_contracts.py
- tests/scripts/dev_tools/test_host_environment_contracts.py
- tests/scripts/dev_tools/test_json_config.py
- tests/scripts/dev_tools/test_minor_audit_acceptance_criteria_contracts.py
- tests/scripts/dev_tools/test_new_active_feature_folder.py
- tests/scripts/dev_tools/test_new_active_feature_folder_bug_template_preserved.py
- tests/scripts/dev_tools/test_new_active_feature_folder_part2.py
- tests/scripts/dev_tools/test_new_active_feature_folder_part3.py
- tests/scripts/dev_tools/test_new_active_feature_folder_part4.py
- tests/scripts/dev_tools/test_new_active_feature_folder_part5.py
- tests/scripts/dev_tools/test_new_potential_bug_entry.py
- tests/scripts/dev_tools/test_orchestrator_state_remediation_docs.py
- tests/scripts/dev_tools/test_orchestrator_state_required_keys_docs.py
- tests/scripts/dev_tools/test_parallel_cohort_barrier_parity.py
- tests/scripts/dev_tools/test_parallel_complexity_routing_contracts.py
- tests/scripts/dev_tools/test_parallel_issue_adoption_skill_contracts.py
- tests/scripts/dev_tools/test_parallel_issue_combination_contracts.py
- tests/scripts/dev_tools/test_parallel_kickoff_template_seam.py
- tests/scripts/dev_tools/test_parallel_mutation_admission.py
- tests/scripts/dev_tools/test_parallel_mutation_rejection_signal_contracts.py
- tests/scripts/dev_tools/test_parallel_orchestrator_surface_contracts.py
- tests/scripts/dev_tools/test_parallel_planner_no_scratch_worktree_contracts.py
- tests/scripts/dev_tools/test_parallel_planner_surface_contracts.py
- tests/scripts/dev_tools/test_parallel_planner_surface_contracts_landed.py
- tests/scripts/dev_tools/test_parallel_state_scheduling_parity.py
- tests/scripts/dev_tools/test_plan_gate_commands.py
- tests/scripts/dev_tools/test_plan_gate_document_docs.py
- tests/scripts/dev_tools/test_plan_gate_guideline_cutoff.py
- tests/scripts/dev_tools/test_plan_gate_scratch_docs.py
- tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive.py
- tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive_core.py
- tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive_core_guard.py
- tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive_manifests.py
- tests/scripts/dev_tools/test_push_down_claude_config_carriage.py
- tests/scripts/dev_tools/test_push_down_claude_destination_writes.py
- tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py
- tests/scripts/dev_tools/test_push_down_codex_and_agents_customizations.py
- tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py
- tests/scripts/dev_tools/test_quality_tiers_contract.py
- tests/scripts/dev_tools/test_single_pass_preflight_contracts.py
- tests/scripts/dev_tools/test_skill_bundle_contract_repo.py
- tests/scripts/dev_tools/test_typescript_toolchain_instruction_contracts.py
- tests/scripts/dev_tools/test_validate_orchestration_artifacts_parallel_dispatch.py
- tests/scripts/dev_tools/test_validate_orchestrator_state_codex_model_routing.py
- tests/scripts/dev_tools/test_validate_orchestrator_state_codex_topology.py
- tests/scripts/dev_tools/test_validate_orchestrator_state_issue_adoption.py
- tests/scripts/dev_tools/test_validate_orchestrator_state_preparation_route.py
- tests/scripts/dev_tools/test_validate_orchestrator_state_routing_contract.py
- tests/scripts/dev_tools/test_validate_orchestrator_state_step_status_extras.py
- tests/scripts/dev_tools/test_validate_parallel_orchestrator_state_mergeable.py
- tests/scripts/dev_tools/test_validate_parallel_planner_state.py
- tests/scripts/dev_tools/test_validate_parallel_planner_state_bounds.py
- tests/scripts/dev_tools/test_validate_parallel_planner_state_routing.py
- tests/scripts/dev_tools/test_blast_radius_config_tolerance_keys.py
- tests/scripts/dev_tools/test_blast_radius_generic_contracts.py
- tests/scripts/dev_tools/test_orchestration_handoff_adapters.py
- tests/scripts/dev_tools/test_orchestrator_state_remediation_accounting.py
- tests/scripts/dev_tools/test_parallel_orchestrator_permission_contracts.py
- tests/scripts/dev_tools/test_plan_gate_scratch.py
- tests/scripts/dev_tools/test_validate_discovery_artifacts_dispatch.py
- tests/scripts/dev_tools/test_validate_epic_orchestrator_state.py
- tests/scripts/dev_tools/test_validate_epic_orchestrator_state_merge_status.py
- tests/scripts/dev_tools/test_validate_orchestration_artifacts.py
- tests/scripts/dev_tools/test_validate_orchestration_artifacts_dispatch.py
- tests/scripts/dev_tools/test_validate_orchestration_artifacts_plan_gates.py
- tests/scripts/dev_tools/test_validate_orchestration_artifacts_pr_creation_readiness.py
- tests/scripts/dev_tools/test_validate_orchestration_artifacts_state_shape.py
- tests/scripts/dev_tools/test_validate_orchestrator_state.py
- tests/scripts/dev_tools/test_validate_orchestrator_state_blocked_reason.py
- tests/scripts/dev_tools/test_validate_orchestrator_state_cli.py
- tests/scripts/dev_tools/test_validate_orchestrator_state_completion.py

Extension TypeScript (below extensions/drm-harness) files:
- test/additive-index-command-registration.test.ts
- test/extension.new-active-feature-folder-inprocess.test.ts
- test/extension.new-potential-bug-entry-inprocess.test.ts
- test/extension.workflow-commands.test.ts
- test/legacy-identity/legacy-identity-map.test.ts
- test/lib/codex-native-converter/rewrites.test.ts
- test/lib/development-docs-migration/layout-map.test.ts
- test/lib/development-docs-migration/migration-apply.test.ts
- test/lib/development-docs-migration/migration-plan.test.ts
- test/lib/development-docs/root.test.ts
- test/lib/development-docs/write-scopes.test.ts
- test/lib/new-potential-bug-entry-service-call.test.ts
- test/lib/new-potential-bug-entry.test.ts
- test/lib/push-down-integration/integration-ecosystems.test.ts
- test/lib/push-down/blast-radius-derive-core.test.ts
- test/lib/push-down/blast-radius-derive-manifests.test.ts
- test/lib/push-down/blast-radius-derive.test.ts
- test/lib/push-down/claude-config-carriage.test.ts
- test/lib/push-down/claude-customizations-release-allowance.test.ts
- test/lib/push-down/claude-exclusion-filter.test.ts
- test/lib/push-down/claude-pack-manifest-completeness.test.ts
- test/lib/push-down/push-down-ci-harness-inputs.test.ts
- test/lib/push-down/push-down-harness.ci-workflows.test.ts
- test/lib/push-down/push-down-harness.test.ts
- test/lib/validate/orchestration-artifacts-parallel-dispatch.test.ts
- test/lib/validate/orchestration-artifacts.test.ts
- test/lib/validate/orchestrator-state-codex-model-routing.test.ts
- test/lib/validate/orchestrator-state-codex-topology.test.ts
- test/lib/validate/orchestrator-state-issue-adoption.test.ts
- test/lib/validate/orchestrator-state-preparation-route.test.ts
- test/lib/validate/orchestrator-state-routing.test.ts
- test/lib/validate/parallel-cohort-barrier-parity.test.ts
- test/lib/validate/parallel-kickoff-template-seam.test.ts
- test/lib/validate/parallel-orchestrator-state-core.test.ts
- test/lib/validate/parallel-planner-state-core.test.ts
- test/lib/validate/parallel-planner-state-routing.test.ts
- test/lib/validate/parallel-state-scheduling-parity.test.ts
- test/lib/validate/parallel-state-tolerated-edge-fields.test.ts
- test/lib/validate/plan-gate-commands.test.ts
- test/lib/validate/plan-gate-guideline-cutoff.test.ts
- test/mcp-parallel-validation-definitions.test.ts
- test/mcp-server-parallel-validation.test.ts
- test/mcp-tool-inputs-parallel-validation.test.ts
- test/package-sync-ci-workflows-script.test.ts
- test/package-typecheck-script.test.ts
- test/packaging/additive-index-scm-menus.test.ts
- test/packaging/additive-index-wiring.test.ts
- test/packaging/discovery-resources.test.ts
- test/repo-automation-dispatch.test.ts
- test/repo-automation-service.new-potential-entry-root.test.ts
- test/extension.new-active-feature-folder.test.ts
- test/lib/push-down-integration/integration-end-to-end.test.ts
- test/lib/push-down/claude-blast-radius-overlay-demote.test.ts
- test/lib/push-down/claude-blast-radius-overlay.test.ts
- test/lib/push-down/claude-gitignore-delivery.test.ts
- test/lib/push-down/claude-gitignore-merge-parity.test.ts
- test/lib/push-down/claude-routing-merge-parity.test.ts
- test/lib/push-down/push-down-apply-hash-invariant.test.ts
- test/lib/push-down/push-down-apply.test.ts
- test/lib/push-down/push-down-ci-layer.test.ts
- test/lib/push-down/push-down-ecosystem-registry.test.ts
- test/lib/push-down/push-down-integration-needed.test.ts
- test/lib/push-down/push-down-legacy-conversion.test.ts
- test/lib/push-down/push-down-pipeline.test.ts
- test/lib/push-down/push-down-service-call.test.ts
- test/lib/validate/epic-orchestrator-state-core.test.ts
- test/mcp-tool-inputs.push-down-ci-workflows.test.ts
- test/push-down-wrapper-compatibility.test.ts
- test/repo-automation-service.push-down-claude.test.ts
- test/repo-automation-service.push-down-codex.test.ts

Root TypeScript files:
- tests/unit/vscode-test-removal.test.ts
