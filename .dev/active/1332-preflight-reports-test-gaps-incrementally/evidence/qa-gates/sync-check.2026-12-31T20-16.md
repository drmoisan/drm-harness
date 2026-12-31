Timestamp: 2026-12-31T20-06
Command: the commands of the table below
EXIT_CODE: 0
Output Summary:

| Stage | Command | Exit code | Result |
|---|---|---|---|
| 1 Format | `poetry run black --check .` | 0 | 1075 files would be left unchanged. |
| 1 Format | `npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs"` | 0 | no finding |
| 1 Format | `Invoke-PoshQCFormat -Root .` | 0 | files rewritten: False |
| 2 Lint | `poetry run ruff check` | 0 | All checks passed! |
| 2 Lint | `npm run lint` | 0 | no finding |
| 2 Lint | `Invoke-PoshQCAnalyze -Root .` | 0 | PSScriptAnalyzer passed: no findings under . |
| 2 Lint | `Invoke-PoshQCLeakScan -Root .` | 0 | Leak scan: 988 files, 81 findings, 79 exempt, 2 allowlisted, 0 failures. |
| 3 Type check | `poetry run pyright` | 0 | 0 errors, 0 warnings, 0 informations |
| 3 Type check | `npm run typecheck` | 0 | 0 errors |
| 4 Architecture | none | n/a | the repository defines no architecture-boundary tool |
| 5 Unit tests | launcher `pytest` over 73 files | 0 | 1529 passed in 5.77s |
| 5 Unit tests | launcher `jest-extension --runTestsByPath` over 39 files | 0 | 767 passed, 767 total |
| 5 Unit tests | launcher `pester -TestPath` over 69 files | 0 | 4599 passed, 0 failed, 0 skipped |
| 6 Contract | `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` | 0 | harness-generation: no drift |
| 6 Contract | `poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check` | 0 | 0 drift lines |

- Sync check after the merge of `origin/main` into the branch (#1341, #1338 for #1288, and #1342). One clean pass; no step changed a file. `npm ci` ran first in the repository root and in `extensions/drm-harness`.
- The merge had no conflict. Four paths changed on both sides: the four `atomic-plan-contract` copies. Git merged them automatically. Each copy holds the `## Write Set` text of #1288 and the inventory text of #1332, and each bundle is byte-identical to its source.
- Ledger number 0018 is unused on `origin/main`. The stored patch passed `git apply -R --check` on the merged tree before it was regenerated. It was then regenerated from the merged tree, as the plan requires; only hunk line numbers and blob identifiers changed.
- Selection rule: the test files that changed on either side since the merge base, or that name or import a file changed on either side, plus the generation, variant, push-down, and ledger tests. Integration and golden files are excluded.
- The root `package.json` and lockfile also changed. The one root Jest file that names them, `tests/unit/vscode-test-removal.test.ts`, passed through the launcher `jest` suite.

## Unit selection: pytest (73 files)

- `tests/discovery_runtime/analyzer/test_dependencies.py`
- `tests/discovery_runtime/analyzer/test_dependency_projection_limits.py`
- `tests/discovery_runtime/analyzer/test_repository.py`
- `tests/scripts/dev_tools/codex_native_converter/test_rewrites.py`
- `tests/scripts/dev_tools/test_blast_radius_config_parity.py`
- `tests/scripts/dev_tools/test_blast_radius_extraction.py`
- `tests/scripts/dev_tools/test_blast_radius_extraction_rules.py`
- `tests/scripts/dev_tools/test_blast_radius_normalization.py`
- `tests/scripts/dev_tools/test_blast_radius_token_shapes.py`
- `tests/scripts/dev_tools/test_check_quality_tiers.py`
- `tests/scripts/dev_tools/test_claude_planning_integrity_contracts.py`
- `tests/scripts/dev_tools/test_claude_rules_frontmatter.py`
- `tests/scripts/dev_tools/test_codex_agent_wrapper_contracts.py`
- `tests/scripts/dev_tools/test_codex_handoff_contract_parity.py`
- `tests/scripts/dev_tools/test_completion_gate_documentation_contracts.py`
- `tests/scripts/dev_tools/test_discovery_documentation_contracts.py`
- `tests/scripts/dev_tools/test_epic_bounded_child_return_contract.py`
- `tests/scripts/dev_tools/test_evidence_timestamp_contracts.py`
- `tests/scripts/dev_tools/test_execution_environment_brief_contracts.py`
- `tests/scripts/dev_tools/test_generate_codex_agent_variants.py`
- `tests/scripts/dev_tools/test_host_environment_contracts.py`
- `tests/scripts/dev_tools/test_minor_audit_acceptance_criteria_contracts.py`
- `tests/scripts/dev_tools/test_new_active_feature_folder.py`
- `tests/scripts/dev_tools/test_new_active_feature_folder_bug_template_preserved.py`
- `tests/scripts/dev_tools/test_new_active_feature_folder_part2.py`
- `tests/scripts/dev_tools/test_new_active_feature_folder_part3.py`
- `tests/scripts/dev_tools/test_new_active_feature_folder_part4.py`
- `tests/scripts/dev_tools/test_new_active_feature_folder_part5.py`
- `tests/scripts/dev_tools/test_orchestrator_state_remediation_docs.py`
- `tests/scripts/dev_tools/test_parallel_cohort_barrier_parity.py`
- `tests/scripts/dev_tools/test_parallel_complexity_routing_contracts.py`
- `tests/scripts/dev_tools/test_parallel_issue_adoption_skill_contracts.py`
- `tests/scripts/dev_tools/test_parallel_issue_combination_contracts.py`
- `tests/scripts/dev_tools/test_parallel_kickoff_template_seam.py`
- `tests/scripts/dev_tools/test_parallel_mutation_rejection_signal_contracts.py`
- `tests/scripts/dev_tools/test_parallel_planner_no_scratch_worktree_contracts.py`
- `tests/scripts/dev_tools/test_parallel_planner_surface_contracts.py`
- `tests/scripts/dev_tools/test_parallel_planner_surface_contracts_landed.py`
- `tests/scripts/dev_tools/test_plan_gate_commands.py`
- `tests/scripts/dev_tools/test_plan_gate_discrimination_context.py`
- `tests/scripts/dev_tools/test_plan_gate_discrimination_cov.py`
- `tests/scripts/dev_tools/test_plan_gate_discrimination_literals.py`
- `tests/scripts/dev_tools/test_plan_gate_document.py`
- `tests/scripts/dev_tools/test_plan_gate_document_docs.py`
- `tests/scripts/dev_tools/test_plan_gate_document_parity.py`
- `tests/scripts/dev_tools/test_plan_gate_guideline_cutoff.py`
- `tests/scripts/dev_tools/test_plan_gate_inventory.py`
- `tests/scripts/dev_tools/test_plan_gate_inventory_parity.py`
- `tests/scripts/dev_tools/test_plan_gate_observability.py`
- `tests/scripts/dev_tools/test_plan_gate_observability_boundaries.py`
- `tests/scripts/dev_tools/test_plan_gate_parity.py`
- `tests/scripts/dev_tools/test_plan_gate_scratch.py`
- `tests/scripts/dev_tools/test_plan_gate_scratch_docs.py`
- `tests/scripts/dev_tools/test_plan_gate_scratch_whitespace.py`
- `tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive.py`
- `tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive_core.py`
- `tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive_core_guard.py`
- `tests/scripts/dev_tools/test_push_down_claude_blast_radius_derive_manifests.py`
- `tests/scripts/dev_tools/test_push_down_claude_config_carriage.py`
- `tests/scripts/dev_tools/test_push_down_claude_destination_writes.py`
- `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`
- `tests/scripts/dev_tools/test_push_down_codex_and_agents_customizations.py`
- `tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py`
- `tests/scripts/dev_tools/test_push_down_issue_824_follow_ups.py`
- `tests/scripts/dev_tools/test_push_down_tier_rule_adoption_gate.py`
- `tests/scripts/dev_tools/test_quality_tiers_contract.py`
- `tests/scripts/dev_tools/test_scratch_location_contracts.py`
- `tests/scripts/dev_tools/test_single_pass_preflight_contracts.py`
- `tests/scripts/dev_tools/test_skill_bundle_contract_repo.py`
- `tests/scripts/dev_tools/test_typescript_toolchain_instruction_contracts.py`
- `tests/scripts/dev_tools/test_validate_orchestration_artifacts_parallel_dispatch.py`
- `tests/scripts/dev_tools/test_validate_orchestration_artifacts_plan_gates.py`
- `tests/scripts/dev_tools/test_validate_parallel_orchestrator_state_mergeable.py`

## Unit selection: jest (39 files)

- `extensions/drm-harness/test/additive-index-command-registration.test.ts`
- `extensions/drm-harness/test/development-docs-migration-coverage-contracts.test.ts`
- `extensions/drm-harness/test/discovery-coverage-contracts.test.ts`
- `extensions/drm-harness/test/jest-config-resolution.test.ts`
- `extensions/drm-harness/test/legacy-identity/legacy-identity-coverage.test.ts`
- `extensions/drm-harness/test/legacy-identity/legacy-identity-map.test.ts`
- `extensions/drm-harness/test/lib/codex-native-converter/inventory.test.ts`
- `extensions/drm-harness/test/lib/codex-native-converter/rewrites.test.ts`
- `extensions/drm-harness/test/lib/development-docs-migration/migration-plan.test.ts`
- `extensions/drm-harness/test/lib/push-down/blast-radius-derive-core.test.ts`
- `extensions/drm-harness/test/lib/push-down/blast-radius-derive-manifests.test.ts`
- `extensions/drm-harness/test/lib/push-down/blast-radius-derive.test.ts`
- `extensions/drm-harness/test/lib/push-down/claude-config-carriage.test.ts`
- `extensions/drm-harness/test/lib/push-down/claude-customizations-release-allowance.test.ts`
- `extensions/drm-harness/test/lib/push-down/claude-exclusion-filter.test.ts`
- `extensions/drm-harness/test/lib/push-down/claude-pack-manifest-completeness.test.ts`
- `extensions/drm-harness/test/lib/push-down/push-down-ci-harness-inputs.test.ts`
- `extensions/drm-harness/test/lib/push-down/push-down-harness.ci-workflows.test.ts`
- `extensions/drm-harness/test/lib/push-down/push-down-harness.test.ts`
- `extensions/drm-harness/test/lib/validate/orchestration-artifacts-parallel-dispatch.test.ts`
- `extensions/drm-harness/test/lib/validate/parallel-cohort-barrier-parity.test.ts`
- `extensions/drm-harness/test/lib/validate/parallel-kickoff-template-seam.test.ts`
- `extensions/drm-harness/test/lib/validate/parallel-orchestrator-state-core.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-commands.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-discrimination-cov.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-discrimination-literals.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-document.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-guideline-cutoff.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-inventory-parity.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-inventory.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-observability-boundaries.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-observability.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-parity.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-repository.test.ts`
- `extensions/drm-harness/test/lib/validate/plan-gate-scratch.test.ts`
- `extensions/drm-harness/test/package-sync-ci-workflows-script.test.ts`
- `extensions/drm-harness/test/package-typecheck-script.test.ts`
- `extensions/drm-harness/test/packaging/additive-index-scm-menus.test.ts`
- `extensions/drm-harness/test/packaging/discovery-resources.test.ts`

## Unit selection: pester (69 files)

- `tests/scripts/ci/HarnessSelfTest.Tests.ps1`
- `tests/scripts/ci/Invoke-HarnessSelfTest.Tests.ps1`
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-release.Ci.Tests.ps1`
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-release.Tests.ps1`
- `tests/scripts/claude-hooks/enforce-epic-merge-gate.Release.Tests.ps1`
- `tests/scripts/claude-hooks/enforce-model-routing-receipt.Release.Tests.ps1`
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-release-receipt.Tests.ps1`
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-release.Tests.ps1`
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.ReleaseAllowance.Tests.ps1`
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Tests.ps1`
- `tests/scripts/claude-hooks/enforce-pr-author-skill.Release.Tests.ps1`
- `tests/scripts/claude-hooks/hook-release-allowance-context.Tests.ps1`
- `tests/scripts/claude-hooks/hook-release-pull-request-context.Tests.ps1`
- `tests/scripts/claude-hooks/validate-executor-output.Preflight.Tests.ps1`
- `tests/scripts/claude-hooks/validate-human-exception-runbook-output.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output.MutationRejection.Tests.ps1`
- `tests/scripts/claude-lib/blast-radius/BlastRadius.Tests.ps1`
- `tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.Tests.ps1`
- `tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.WriteSetReproduction.Tests.ps1`
- `tests/scripts/claude-lib/blast-radius/BlastRadiusConfig.Tests.ps1`
- `tests/scripts/claude-lib/blast-radius/BlastRadiusExtraction.Path.Tests.ps1`
- `tests/scripts/claude-lib/blast-radius/BlastRadiusNormalization.Tests.ps1`
- `tests/scripts/claude-lib/blast-radius/BlastRadiusTokenShape.Tests.ps1`
- `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.PrecedenceGate.Tests.ps1`
- `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.Tests.ps1`
- `tests/scripts/claude-lib/review-verdict/ReviewVerdictEligibility.PullRequest.Tests.ps1`
- `tests/scripts/claude-lib/runbook/RunbookCommandVersion.Tests.ps1`
- `tests/scripts/claude-runtime/agent-memory-skill-contract.Tests.ps1`
- `tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1`
- `tests/scripts/claude-runtime/claude-architecture-doc.Tests.ps1`
- `tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1`
- `tests/scripts/claude-runtime/fable-policy-authority-wording.Tests.ps1`
- `tests/scripts/claude-runtime/less-evidence-contract.Tests.ps1`
- `tests/scripts/claude-runtime/light-remediation-skill-contract.Tests.ps1`
- `tests/scripts/claude-runtime/owner-directives-skill-contract.Tests.ps1`
- `tests/scripts/claude-runtime/parallel-gate-wording.Tests.ps1`
- `tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1`
- `tests/scripts/claude-runtime/planner-worktree-removal-contract.Tests.ps1`
- `tests/scripts/claude-runtime/planning-contract-wording.Tests.ps1`
- `tests/scripts/claude-runtime/push-down-privacy-wording.Tests.ps1`
- `tests/scripts/claude-runtime/runtime-tier-ledger.Tests.ps1`
- `tests/scripts/claude-runtime/runtime-tier-wording.Tests.ps1`
- `tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1`
- `tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1`
- `tests/scripts/codex-hooks/enforce-epic-merge-gate-release.Tests.ps1`
- `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-release-allowance.Tests.ps1`
- `tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1`
- `tests/scripts/dev-tools/Invoke-FullReleaseFlow.Tests.ps1`
- `tests/scripts/dev-tools/Invoke-MarketplacePublish.Tests.ps1`
- `tests/scripts/dev-tools/Invoke-ReleaseTagPush.Tests.ps1`
- `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1`
- `tests/scripts/dev-tools/ProcessReductionChain.Tests.ps1`
- `tests/scripts/dev-tools/ProcessReductionLedger.Index.Tests.ps1`
- `tests/scripts/dev-tools/ProcessReductionLedger.Replay.Tests.ps1`
- `tests/scripts/dev-tools/ProcessReductionLedger.Tests.ps1`
- `tests/scripts/dev-tools/SideloadedExtensionPublish.Invoke.Tests.ps1`
- `tests/scripts/dev-tools/SideloadedExtensionPublish.Tests.ps1`
- `tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1`
- `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`
- `tests/scripts/harness-generation/HarnessMcpConfig.Tests.ps1`
- `tests/scripts/powershell/PoshQC/PoshQC.VendoredCoverage.RepoGate.Tests.ps1`
- `tests/scripts/powershell/Publish-DrmHarnessExtension.Tests.ps1`
- `tests/scripts/product-rename/Invoke-ProductRename.Apply.Tests.ps1`
- `tests/scripts/product-rename/Invoke-ProductRename.Tests.ps1`
- `tests/scripts/product-rename/Invoke-ProductRenameGuard.Tests.ps1`
- `tests/scripts/product-rename/ProductRename.Mapping.Tests.ps1`
- `tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1`
- `tests/scripts/product-rename/ProductRename.Surface.Tests.ps1`
- `tests/scripts/workflows/VerifyPublishedReleasesWorkflow.Tests.ps1`
