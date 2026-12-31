---
parallel: open-bugs-20261230
mode: closed
max_concurrency: 4
created_at: "2026-12-31T15:46:48Z"
items:
  - issue_num: 1007
    feature_folder: ".dev/active/1007-discovery-malformed-root-grant-refuses-all-root-calls"
    kind: bug
    state: prepared
    blast_radius:
      paths:
        - ".claude/lib/discovery-validation/DiscoveryAuthorization.psm1"
        - ".claude/lib/discovery-validation/DiscoveryRootGrant.psm1"
        - ".dev/active/1007-discovery-malformed-root-grant-refuses-all-root-calls/research/research.2026-12-31T00-05.md"
        - ".dev/active/1007-discovery-malformed-root-grant-refuses-all-root-calls/spec.md"
        - ".dev/engineering/legacy-discovery-and-parity/architecture.md"
        - "extensions/drm-harness/jest.discovery-coverage.json"
        - "extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryAuthorization.psm1"
        - "extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryRootGrant.psm1"
        - "extensions/drm-harness/resources/lib/discovery-validation/DiscoveryAuthorization.psm1"
        - "extensions/drm-harness/resources/lib/discovery-validation/DiscoveryRootGrant.psm1"
        - "extensions/drm-harness/src/discovery-authorization.ts"
        - "extensions/drm-harness/src/discovery-root-grant.ts"
        - "extensions/drm-harness/src/repo-automation-service-discovery-agent.ts"
        - "extensions/drm-harness/src/repo-automation-service-discovery.ts"
        - "extensions/drm-harness/test/discovery-root-grant.scan.test.ts"
        - "extensions/drm-harness/test/discovery-root-grant.test.ts"
        - "extensions/drm-harness/test/discovery-store-test-helpers.ts"
        - "extensions/drm-harness/test/packaging/discovery-resources.test.ts"
        - "extensions/drm-harness/test/repo-automation-service-discovery.doctor.test.ts"
        - "scripts/powershell/PoshQC/settings/pssa.settings.psd1"
        - "src/discovery-root-grant.ts"
        - "src/repo-automation-service-discovery-agent.ts"
        - "tests/scripts/claude-lib/discovery-validation/DiscoveryAuthorization.Tests.ps1"
        - "tests/scripts/claude-lib/discovery-validation/DiscoveryRootGrant.Tests.ps1"
        - "tests/scripts/claude-lib/discovery-validation/DiscoveryValidation.Manifest.Tests.ps1"
        - "tests/scripts/dev_tools/test_discovery_publication_contracts.py"
        - "tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py"
        - "tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py"
        - "tests/scripts/dev_tools/test_push_down_codex_and_agents_pack_manifest_completeness.py"
        - "tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py"
        - "tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py"
      modules:
        - "poshqc"
      shared_surfaces: []
      contracts:
        - "DISCOVERY_ROOT_GRANT_SKIPPED"
        - "pruned"
        - "skipped"
      source: declared
      computed_at: "2026-12-31T01:23:06Z"
  - issue_num: 1008
    feature_folder: ".dev/active/1008-discovery-shell-deny-observation-lacks-hash-ttl-checks"
    kind: bug
    state: prepared
    blast_radius:
      paths:
        - ".claude/lib/discovery-validation/DiscoveryCapability.psm1"
        - "extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryCapability.psm1"
        - "extensions/drm-harness/resources/lib/discovery-validation/DiscoveryCapability.psm1"
        - "schemas/discovery/v2/host-observation.schema.json"
        - "scripts/powershell/PoshQC/settings/pssa.settings.psd1"
        - "tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1"
        - "tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1"
        - "tests/scripts/dev-tools/Test-DiscoveryHostCapability.Entry.Tests.ps1"
        - "tests/scripts/dev_tools/test_discovery_publication_contracts.py"
        - "tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py"
      modules:
        - "poshqc"
        - "schemas"
      shared_surfaces: []
      contracts:
        - "SHELL"
        - "forbidden_tools_denied"
      source: declared
      computed_at: "2026-12-31T01:23:06Z"
  - issue_num: 1230
    feature_folder: ".dev/active/1230-docs-findings-limit-envelope-schema"
    kind: bug
    state: prepared
    blast_radius:
      paths:
        - ".claude/lib/docs/DocsFinding.psm1"
        - ".claude/lib/docs/schemas/v1/docs-command-envelope.schema.json"
        - ".dev/active/1230-docs-findings-limit-envelope-schema/research/2026-12-30T19-00-docs-findings-limit-envelope-schema-research.md"
        - ".dev/active/1230-docs-findings-limit-envelope-schema/spec.md"
        - "extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsFinding.psm1"
        - "scripts/powershell/PoshQC/settings/pssa.settings.psd1"
        - "tests/scripts/claude-lib/docs/DocsFinding.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1"
        - "tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py"
        - "tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py"
        - "tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py"
      modules:
        - "poshqc"
      shared_surfaces: []
      contracts:
        - "FINDINGS_LIMIT"
        - "error"
        - "surface-delta"
        - "validate-profile"
        - "warning"
      source: declared
      computed_at: "2026-12-31T01:23:06Z"
  - issue_num: 1287
    feature_folder: ".dev/active/1287-parallel-coordinator-blocks-on-one-child"
    kind: bug
    state: prepared
    blast_radius:
      paths:
        - ".claude/agents/epic-orchestrator.md"
        - ".claude/agents/parallel-orchestrator.md"
        - ".claude/skills/epic-orchestrate/SKILL.md"
        - ".claude/skills/parallel-orchestrate/SKILL.md"
        - ".claude/skills/parallel-run/SKILL.md"
        - "extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-orchestrator.md"
        - "extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md"
        - "scripts/powershell/PoshQC/settings/pssa.settings.psd1"
        - "tests/scripts/claude-runtime/parallel-coordinator-event-loop-skill-contract.Tests.ps1"
        - "tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1"
        - "tests/scripts/dev_tools/merge_queue_documentation_expectations.py"
        - "tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py"
        - "tests/scripts/dev_tools/test_ci_gate_all_checks_contracts.py"
        - "tests/scripts/dev_tools/test_epic_orchestrate_main_sync_contract.py"
        - "tests/scripts/dev_tools/test_parallel_orchestrator_surface_contracts.py"
      modules:
        - "poshqc"
      shared_surfaces: []
      contracts: []
      source: declared
      computed_at: "2026-12-31T01:23:06Z"
  - issue_num: 1288
    feature_folder: ".dev/active/1288-blast-radius-counts-read-only-citations"
    kind: bug
    state: prepared
    blast_radius:
      paths:
        - ".agents/skills/atomic-plan-contract/SKILL.md"
        - ".claude/agents/atomic-planner.md"
        - ".claude/agents/parallel-planner.md"
        - ".claude/lib/alpha/Alpha.psm1"
        - ".claude/lib/bash/compute-cohorts.sh"
        - ".claude/lib/blast-radius/BlastRadius.psm1"
        - ".claude/lib/blast-radius/BlastRadiusAccess.psm1"
        - ".claude/lib/blast-radius/BlastRadiusConflict.psm1"
        - ".claude/lib/blast-radius/BlastRadiusScheduling.psm1"
        - ".claude/lib/blast-radius/BlastRadiusWriteIntent.psm1"
        - ".claude/lib/docs/Invoke-DocsCommand.ps1"
        - ".claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1"
        - ".claude/rules/parallel-orchestration.md"
        - ".claude/skills/atomic-plan-contract/SKILL.md"
        - ".claude/skills/parallel-add/SKILL.md"
        - ".claude/skills/parallel-plan/SKILL.md"
        - ".dev/active/1288-blast-radius-counts-read-only-citations/research/research.2026-12-31T00-34.md"
        - ".dev/active/1288-blast-radius-counts-read-only-citations/spec.md"
        - ".dev/potential/gamma.md"
        - ".dev/templates/bug/plan.yyyy-MM-ddTHH-mm.md"
        - ".dev/templates/feature/plan.yyyy-MM-ddTHH-mm.md"
        - ".dev/templates/refactor/plan.yyyy-MM-ddTHH-mm.md"
        - ".github/workflows/beta.yml"
        - "config/blast-radius.json"
        - "config/ci-docs-only-paths.json"
        - "config/poshqc-coverage.json"
        - "extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-planner.md"
        - "extensions/drm-harness/resources/claude-customizations/.claude/lib/blast-radius/BlastRadiusAccess.psm1"
        - "extensions/drm-harness/resources/claude-customizations/.claude/rules/parallel-orchestration.md"
        - "extensions/drm-harness/resources/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md"
        - "extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-add/SKILL.md"
        - "extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-plan/SKILL.md"
        - "extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/atomic-plan-contract/SKILL.md"
        - "extensions/drm-harness/resources/feature-templates/bug/plan.yyyy-MM-ddTHH-mm.md"
        - "extensions/drm-harness/resources/feature-templates/feature/plan.yyyy-MM-ddTHH-mm.md"
        - "extensions/drm-harness/resources/feature-templates/refactor/plan.yyyy-MM-ddTHH-mm.md"
        - "scripts/dev_tools/_blast_radius_scheduling.py"
        - "scripts/harness-generation/Invoke-HarnessGeneration.ps1"
        - "scripts/harness-generation/sources/rules/parallel-orchestration.md"
        - "scripts/powershell/PoshQC/settings/pssa.settings.psd1"
        - "tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.Tests.ps1"
        - "tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.WriteSetReproduction.Tests.ps1"
        - "tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.PrecedenceGate.Tests.ps1"
        - "tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1"
        - "tests/scripts/claude-runtime/test-cadence-wording.Tests.ps1"
        - "tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1"
      modules:
        - "config"
        - "poshqc"
      shared_surfaces:
        - "config/blast-radius.json"
      contracts:
        - ".DESCRIPTION"
        - "Invoke-ParallelAdmission.ps1"
        - "access-paths"
        - "precedence_not_justified"
        - "test-precedence"
      source: declared
      computed_at: "2026-12-31T01:23:06Z"
  - issue_num: 1291
    feature_folder: ".dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line"
    kind: bug
    state: prepared
    blast_radius:
      paths:
        - ".agents/skills/execution-environment/SKILL.md"
        - ".agents/skills/orchestrator-state/SKILL.md"
        - ".agents/skills/owner-directives/SKILL.md"
        - ".claude/hooks/enforce-owner-directive-pass-down.ps1"
        - ".claude/hooks/validate-orchestrator-output-owner-pass-down.ps1"
        - ".claude/hooks/validate-orchestrator-output-target.ps1"
        - ".claude/hooks/validate-orchestrator-output.ps1"
        - ".claude/lib/orchestrator-state/OrchestratorStateOwnerDirectiveDecision.psm1"
        - ".claude/rules/orchestrator-state.md"
        - ".claude/skills/execution-environment/SKILL.md"
        - ".claude/skills/owner-directives/SKILL.md"
        - "extensions/drm-harness/resources/claude-customizations/.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1"
        - "extensions/drm-harness/resources/claude-customizations/.claude/rules/orchestrator-state.md"
        - "extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md"
        - "extensions/drm-harness/resources/claude-customizations/.claude/skills/owner-directives/SKILL.md"
        - "extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md"
        - "extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/orchestrator-state/SKILL.md"
        - "extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/owner-directives/SKILL.md"
        - "scripts/harness-generation/Invoke-HarnessGeneration.ps1"
        - "scripts/harness-generation/sources/rules/orchestrator-state.md"
        - "scripts/powershell/PoshQC/settings/pssa.settings.psd1"
        - "tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1"
        - "tests/scripts/claude-hooks/enforce-owner-directive-pass-down.NonAscii.Tests.ps1"
        - "tests/scripts/claude-hooks/enforce-owner-directive-pass-down.Tests.ps1"
        - "tests/scripts/claude-hooks/hook-import-failure-exemptions.FailClosed.Tests.ps1"
        - "tests/scripts/claude-hooks/interrupted-child-scenario.Tests.ps1"
        - "tests/scripts/claude-hooks/validate-orchestrator-output-target.Tests.ps1"
        - "tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectiveLedgerWarning.Tests.ps1"
        - "tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1"
        - "tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectives.Tests.ps1"
        - "tests/scripts/claude-hooks/validate-orchestrator-output.TargetWorktree.Tests.ps1"
        - "tests/scripts/claude-lib/orchestrator-state/OrchestratorStateOwnerDirectiveDecision.Tests.ps1"
        - "tests/scripts/claude-runtime/owner-directive-pass-down.Registration.Tests.ps1"
        - "tests/scripts/claude-runtime/owner-directives-skill-contract.Tests.ps1"
        - "tests/scripts/dev_tools/test_claude_rules_frontmatter.py"
        - "tests/scripts/dev_tools/test_execution_environment_brief_contracts.py"
        - "tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py"
        - "tests/scripts/dev_tools/test_push_down_codex_and_agents_resource_contracts.py"
        - "tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1"
      modules:
        - "poshqc"
      shared_surfaces: []
      contracts:
        - "OWNER_DIRECTIVE_LEDGER_INVALID:"
        - "id"
      source: declared
      computed_at: "2026-12-31T01:23:06Z"
  - issue_num: 1292
    feature_folder: ".dev/active/1292-preimplementation-gate-fires-on-other-repositories"
    kind: bug
    state: prepared
    blast_radius:
      paths:
        - ".agents/skills/execution-environment/SKILL.md"
        - ".claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1"
        - ".claude/hooks/enforce-orchestration-preimplementation-gate-foreign.ps1"
        - ".claude/hooks/enforce-orchestration-preimplementation-gate.ps1"
        - ".claude/skills/execution-environment/SKILL.md"
        - ".codex/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1"
        - ".codex/hooks/enforce-orchestration-preimplementation-gate-foreign.ps1"
        - ".codex/hooks/enforce-orchestration-preimplementation-gate.ps1"
        - ".codex/hooks/hook-target-worktree.ps1"
        - ".dev/active/1292-preimplementation-gate-fires-on-other-repositories/research/research.2026-12-31T00-35.md"
        - "extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate.ps1"
        - "extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md"
        - "extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json"
        - "extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md"
        - "extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate.ps1"
        - "extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json"
        - "scripts/dev_tools/generate_codex_agent_variants.py"
        - "scripts/harness-generation/Invoke-HarnessGeneration.ps1"
        - "scripts/powershell/PoshQC/settings/pssa.settings.psd1"
        - "tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1"
        - "tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1"
        - "tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-foreign.Parity.Tests.ps1"
        - "tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-foreign.Tests.ps1"
        - "tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.ForeignRepository.Tests.ps1"
        - "tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1"
        - "tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-scope.Tests.ps1"
        - "tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-foreign-repository.Tests.ps1"
        - "tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-foreign.Tests.ps1"
        - "tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1"
        - "tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py"
      modules:
        - "codex-runtime"
        - "poshqc"
      shared_surfaces: []
      contracts:
        - "execution-environment"
      source: declared
      computed_at: "2026-12-31T01:23:06Z"
  - issue_num: 1293
    feature_folder: ".dev/active/1293-coordinator-cannot-adopt-external-child"
    kind: bug
    state: prepared
    blast_radius:
      paths:
        - ".claude/agents/parallel-orchestrator.md"
        - ".claude/hooks/enforce-epic-merge-gate-resolution.ps1"
        - ".claude/hooks/enforce-epic-merge-gate.ps1"
        - ".claude/rules/parallel-orchestration.md"
        - ".claude/skills/parallel-orchestrate/SKILL.md"
        - ".dev/active/1293-coordinator-cannot-adopt-external-child/research/research.2026-12-31T01-26.md"
        - ".dev/active/1293-coordinator-cannot-adopt-external-child/spec.md"
        - "extensions/drm-harness/resources/claude-customizations/.claude/agents/parallel-orchestrator.md"
        - "extensions/drm-harness/resources/claude-customizations/.claude/rules/parallel-orchestration.md"
        - "extensions/drm-harness/resources/claude-customizations/.claude/skills/parallel-orchestrate/SKILL.md"
        - "scripts/dev_tools/validate_parallel_orchestrator_state.py"
        - "scripts/harness-generation/Invoke-HarnessGeneration.ps1"
        - "scripts/harness-generation/sources/rules/parallel-orchestration.md"
        - "scripts/powershell/PoshQC/settings/pssa.settings.psd1"
        - "tests/scripts/claude-hooks/enforce-epic-merge-gate.ParallelExternalLaunch.Tests.ps1"
        - "tests/scripts/claude-hooks/enforce-epic-merge-gate.Tests.ps1"
        - "tests/scripts/claude-runtime/child-worktree-resume-recovery-skill-contract.Tests.ps1"
        - "tests/scripts/claude-runtime/parallel-external-launch-skill-contract.Tests.ps1"
        - "tests/scripts/claude-runtime/parallel-gate-wording.Tests.ps1"
        - "tests/scripts/claude-runtime/parallel-orchestrate-run-closing.Tests.ps1"
        - "tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1"
        - "tests/scripts/dev_tools/test_parallel_issue_adoption_skill_contracts.py"
        - "tests/scripts/dev_tools/test_parallel_orchestrator_permission_contracts.py"
        - "tests/scripts/dev_tools/test_parallel_orchestrator_surface_contracts.py"
        - "tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py"
        - "tests/scripts/dev_tools/test_skill_bundle_contract_repo.py"
        - "tests/scripts/dev_tools/test_validate_parallel_state_tolerated_edge_fields.py"
        - "tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1"
      modules:
        - "poshqc"
      shared_surfaces:
        - "scripts/dev_tools/validate_parallel_orchestrator_state.py"
      contracts:
        - "issue_num"
      source: declared
      computed_at: "2026-12-31T02:13:48Z"
  - issue_num: 1301
    feature_folder: ".dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent"
    kind: bug
    state: prepared
    blast_radius:
      paths:
        - ".claude/hooks/enforce-completion-consistency.ps1"
        - ".claude/hooks/enforce-model-routing-receipt-records.ps1"
        - ".claude/hooks/enforce-model-routing-receipt.ps1"
        - ".dev/active/1296-records-only-changes-blocked-by-gates/spec.md"
        - "config/poshqc-coverage.json"
        - "extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-model-routing-receipt-records.ps1"
        - "scripts/powershell/PoshQC/settings/pssa.settings.psd1"
        - "tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1"
        - "tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-records.Parity.Tests.ps1"
        - "tests/scripts/claude-runtime/records-only-route-skill-contract.Tests.ps1"
        - "tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py"
        - "tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py"
        - "tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py"
      modules:
        - "config"
        - "poshqc"
      shared_surfaces: []
      contracts: []
      source: declared
      computed_at: "2026-12-31T02:13:48Z"
  - issue_num: 1307
    feature_folder: ".dev/active/1307-pester-slow-files-and-lane-tags"
    kind: bug
    state: prepared
    blast_radius:
      paths:
        - ".agents/skills/execution-environment/SKILL.md"
        - ".agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1"
        - ".claude/hooks/test-execution-policy.ps1"
        - ".claude/lib/docs/DocsAnalyzerRegistry.psm1"
        - ".claude/lib/docs/DocsSchema.psm1"
        - ".claude/skills/execution-environment/SKILL.md"
        - ".claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1"
        - ".github/workflows/README.md"
        - ".github/workflows/_poshqc.yml"
        - "config/poshqc-leak-allowlist.json"
        - "config/poshqc-shard-weights.json"
        - "config/test-cadence.json"
        - "config/test-execution-policy.json"
        - "extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerRegistry.psm1"
        - "extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsSchema.psm1"
        - "extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md"
        - "extensions/drm-harness/resources/claude-customizations/.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1"
        - "extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md"
        - "extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1"
        - "extensions/drm-harness/resources/powershell/PoshQC/PoshQC.Lane.psm1"
        - "extensions/drm-harness/resources/powershell/PoshQC/PoshQC.Testing.psm1"
        - "extensions/drm-harness/resources/powershell/PoshQC/PoshQC.psd1"
        - "extensions/drm-harness/resources/powershell/PoshQC/PoshQC.psm1"
        - "extensions/drm-harness/resources/powershell/PoshQC/README.md"
        - "scripts/harness-generation/Invoke-HarnessGeneration.ps1"
        - "scripts/powershell/PoshQC/PoshQC.Lane.psm1"
        - "scripts/powershell/PoshQC/PoshQC.Testing.psm1"
        - "scripts/powershell/PoshQC/PoshQC.psd1"
        - "scripts/powershell/PoshQC/PoshQC.psm1"
        - "scripts/powershell/PoshQC/README.md"
        - "scripts/powershell/PoshQC/settings/pssa.settings.psd1"
        - "tests/fixtures/dev-tools/hook-process-cost/stdin-exit-hook.ps1"
        - "tests/scripts/claude-hooks/EpicStateIsolation.BlockContext.Helpers.ps1"
        - "tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Integration.Tests.ps1"
        - "tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1"
        - "tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1"
        - "tests/scripts/claude-hooks/hook-dependency-failure.SpecialCases.Tests.ps1"
        - "tests/scripts/claude-hooks/test-execution-policy.RepoConfig.Tests.ps1"
        - "tests/scripts/claude-hooks/test-execution-policy.Tests.ps1"
        - "tests/scripts/claude-hooks/validate-task-researcher-output.Coverage.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsAnalyzerRegistry.Import.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsReferenceWriter.Split.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsSchema.Cache.Tests.ps1"
        - "tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Tests.ps1"
        - "tests/scripts/claude-runtime/HookDependencyGraph.Helpers.ps1"
        - "tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1"
        - "tests/scripts/codex-hooks/hook-dependency-failure.Codex.Tests.ps1"
        - "tests/scripts/codex-hooks/hook-dispatch.Tests.ps1"
        - "tests/scripts/dev-tools/Measure-HookProcessCost.Tests.ps1"
        - "tests/scripts/dev_tools/test_execution_environment_brief_contracts.py"
        - "tests/scripts/dev_tools/test_poshqc_bundled_parity.py"
        - "tests/scripts/powershell/PoshQC/PoshQC.Lane.Tests.ps1"
        - "tests/scripts/powershell/PoshQC/PoshQC.TestingLaneInclusion.Tests.ps1"
        - "tests/scripts/workflows/PoshQcWorkflow.Tests.ps1"
      modules:
        - "config"
        - "poshqc"
      shared_surfaces: []
      contracts:
        - "DocsSchema.psm1"
      source: declared
      computed_at: "2026-12-31T02:13:48Z"
pair_decisions:
  - a: 1007
    b: 1008
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 280
    benefit: 90
    verdict: edge
  - a: 1007
    b: 1230
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 370
    benefit: 90
    verdict: edge
  - a: 1007
    b: 1287
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 100
    benefit: 90
    verdict: edge
  - a: 1007
    b: 1288
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 100
    benefit: 90
    verdict: edge
  - a: 1007
    b: 1291
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 280
    benefit: 90
    verdict: edge
  - a: 1007
    b: 1292
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 190
    benefit: 90
    verdict: edge
  - a: 1007
    b: 1293
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 190
    benefit: 90
    verdict: edge
  - a: 1007
    b: 1301
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 100
    benefit: 45
    verdict: edge
  - a: 1007
    b: 1307
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 100
    benefit: 90
    verdict: edge
  - a: 1008
    b: 1230
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 190
    benefit: 90
    verdict: edge
  - a: 1008
    b: 1287
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 100
    benefit: 90
    verdict: edge
  - a: 1008
    b: 1288
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 100
    benefit: 90
    verdict: edge
  - a: 1008
    b: 1291
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 190
    benefit: 90
    verdict: edge
  - a: 1008
    b: 1292
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 190
    benefit: 90
    verdict: edge
  - a: 1008
    b: 1293
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 190
    benefit: 90
    verdict: edge
  - a: 1008
    b: 1301
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 100
    benefit: 45
    verdict: edge
  - a: 1008
    b: 1307
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 100
    benefit: 90
    verdict: edge
  - a: 1230
    b: 1287
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 100
    benefit: 90
    verdict: edge
  - a: 1230
    b: 1288
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 100
    benefit: 90
    verdict: edge
  - a: 1230
    b: 1291
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 190
    benefit: 90
    verdict: edge
  - a: 1230
    b: 1292
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 190
    benefit: 90
    verdict: edge
  - a: 1230
    b: 1293
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 190
    benefit: 90
    verdict: edge
  - a: 1230
    b: 1301
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 100
    benefit: 45
    verdict: edge
  - a: 1230
    b: 1307
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 100
    benefit: 90
    verdict: edge
  - a: 1287
    b: 1288
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 100
    benefit: 90
    verdict: edge
  - a: 1287
    b: 1291
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 100
    benefit: 90
    verdict: edge
  - a: 1287
    b: 1292
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 100
    benefit: 90
    verdict: edge
  - a: 1287
    b: 1293
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 480
    benefit: 90
    verdict: edge
  - a: 1287
    b: 1301
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 100
    benefit: 45
    verdict: edge
  - a: 1287
    b: 1307
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 100
    benefit: 90
    verdict: edge
  - a: 1288
    b: 1291
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 280
    benefit: 90
    verdict: edge
  - a: 1288
    b: 1292
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 190
    benefit: 90
    verdict: edge
  - a: 1288
    b: 1293
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 560
    benefit: 90
    verdict: edge
  - a: 1288
    b: 1301
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 200
    benefit: 45
    verdict: edge
  - a: 1288
    b: 1307
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 200
    benefit: 90
    verdict: edge
  - a: 1291
    b: 1292
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 480
    benefit: 90
    verdict: edge
  - a: 1291
    b: 1293
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 370
    benefit: 90
    verdict: edge
  - a: 1291
    b: 1301
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 100
    benefit: 45
    verdict: edge
  - a: 1291
    b: 1307
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 480
    benefit: 90
    verdict: edge
  - a: 1292
    b: 1293
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 280
    benefit: 90
    verdict: edge
  - a: 1292
    b: 1301
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 100
    benefit: 45
    verdict: edge
  - a: 1292
    b: 1307
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 390
    benefit: 90
    verdict: edge
  - a: 1293
    b: 1301
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 100
    benefit: 45
    verdict: edge
  - a: 1293
    b: 1307
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 190
    benefit: 90
    verdict: edge
  - a: 1301
    b: 1307
    reasons:
      - path_overlap
      - module_overlap
    hard: false
    cost: 110
    benefit: 45
    verdict: edge
---

# Parallel Run: open-bugs-20261230

Objective: fix every open GitHub issue labeled bug. Ten items are prepared. #1082 was dropped (already fixed by PR #1083) and #1298 is deferred until its preparation clears preflight; it may be admitted later with /parallel-add.
