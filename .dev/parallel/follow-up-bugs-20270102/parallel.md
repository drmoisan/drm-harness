---
parallel: follow-up-bugs-20270102
mode: closed
max_concurrency: 32
scheduling_mode: speed_first
created_at: "2027-01-02T17:46:09Z"
items:
  - issue_num: 1375
    feature_folder: ".dev/active/1375-codex-publisher-core-pack-omits-library-folders"
    kind: bug
    state: prepared
    blast_radius:
      paths:
        - ".codex/config.toml"
        - ".dev/active/1375-codex-publisher-core-pack-omits-library-folders/**"
        - "docs/features/active/1375-codex-publisher-core-pack-omits-library-folders/**"
        - "scripts/dev_tools/push_down_codex_and_agents_customizations.py"
        - "scripts/dev_tools/push_down_codex_filesystem.py"
        - "scripts/dev_tools/push_down_codex_pack_selection.py"
        - "scripts/dev_tools/push_down_codex_virtual_resources.py"
        - "scripts/dev_tools/push_down_copilot_customizations_filesystem.py"
        - "tests/scripts/dev_tools/push_down_customizations_test_support.py"
        - "tests/scripts/dev_tools/test_push_down_codex_and_agents_virtual_paths.py"
        - "tests/scripts/dev_tools/test_push_down_codex_pack_publication.py"
      modules:
        - "codex-runtime"
      shared_surfaces: []
      contracts:
        - "--packs"
      source: declared
      computed_at: "2027-01-02T17:45:34Z"
  - issue_num: 1376
    feature_folder: ".dev/active/1376-pester-files-exceed-60s-with-concurrent-workers"
    kind: bug
    state: prepared
    blast_radius:
      paths:
        - ".dev/active/1376-pester-files-exceed-60s-with-concurrent-workers/**"
        - "config/poshqc-shard-weights.json"
        - "config/test-cadence.json"
        - "docs/features/active/1376-pester-files-exceed-60s-with-concurrent-workers/**"
        - "scripts/powershell/PoshQC/README.md"
        - "tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1"
        - "tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.RowsPart2.Tests.ps1"
        - "tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.RowsPart3.Tests.ps1"
        - "tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1"
        - "tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.RowsPart2.Tests.ps1"
        - "tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1"
        - "tests/scripts/claude-hooks/enforce-epic-merge-gate.MultipleMerge.Tests.ps1"
        - "tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewGuard.Tests.ps1"
        - "tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewGuardDeny.Tests.ps1"
        - "tests/scripts/claude-hooks/enforce-epic-merge-gate.SingleMerge.Tests.ps1"
        - "tests/scripts/claude-hooks/EpicMergeGateDirect.Cases.Helpers.ps1"
        - "tests/scripts/claude-hooks/EpicMergeGateMultipleMerge.Helpers.ps1"
        - "tests/scripts/claude-hooks/EpicMergeGateReviewGuard.Helpers.ps1"
        - "tests/scripts/claude-hooks/hook-dependency-failure.Claude.LaterGates.Tests.ps1"
        - "tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1"
        - "tests/scripts/claude-hooks/hook-dependency-failure.Claude.Validators.Tests.ps1"
        - "tests/scripts/claude-hooks/HookDependencyFailure.Claude.Helpers.ps1"
        - "tests/scripts/claude-hooks/RowPartition.Helpers.ps1"
        - "tests/scripts/claude-hooks/ux-write-boundary-command.LoopPartition.Helpers.ps1"
        - "tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.ClaudeExcludedGoverned.Tests.ps1"
        - "tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.ClaudeExcludedOther.Tests.ps1"
        - "tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.ClaudeExcludedStore.Tests.ps1"
        - "tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.ClaudePlain.Tests.ps1"
        - "tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.CodexGoverned.Tests.ps1"
        - "tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.CodexOther.Tests.ps1"
        - "tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.CodexStore.Tests.ps1"
        - "tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1"
        - "tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Cases.ps1"
        - "tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.ClaudeGoverned.Tests.ps1"
        - "tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.ClaudeOther.Tests.ps1"
        - "tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.CodexGoverned.Tests.ps1"
        - "tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.CodexOther.Tests.ps1"
        - "tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1"
        - "tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Helpers.ps1"
        - "tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1"
        - "tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.ToleranceZero.Tests.ps1"
        - "tests/scripts/claude-lib/blast-radius/BlastRadiusScheduling.Helpers.ps1"
        - "tests/scripts/claude-lib/blast-radius/BlastRadiusScheduling.HistoricalIdentity.Tests.ps1"
        - "tests/scripts/claude-lib/blast-radius/BlastRadiusScheduling.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsInventoryProperties.Helpers.ps1"
        - "tests/scripts/claude-lib/docs/DocsInventoryProperties.InputVariants.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsInventoryProperties.PermutationFirst.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsInventoryProperties.PermutationSecond.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsInventoryProperties.RepeatedBuild.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Helpers.ps1"
        - "tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.PinsAndDimensions.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.RemoveEntry.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.WriteCommit.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsPythonTokens.LimitAccepted.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsPythonTokens.LimitExceeded.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsScannerContract.Helpers.ps1"
        - "tests/scripts/claude-lib/docs/DocsScannerContract.OversizeInput.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsScannerContract.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsValidation.Helpers.ps1"
        - "tests/scripts/claude-lib/docs/DocsValidation.MatrixAndComplete.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsValidation.Tests.ps1"
        - "tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1"
        - "tests/scripts/codex-hooks/codex-pretooluse-transport.PayloadShape.Tests.ps1"
        - "tests/scripts/codex-hooks/codex-pretooluse-transport.SafePayload.Tests.ps1"
        - "tests/scripts/codex-hooks/codex-pretooluse-transport.Tests.ps1"
        - "tests/scripts/codex-hooks/CodexPreToolUseTransport.Helpers.ps1"
        - "tests/scripts/codex-scripts/CodexRoutingParity.Helpers.ps1"
        - "tests/scripts/codex-scripts/Resolve-CodexRouting.Parity.Deployment.Tests.ps1"
        - "tests/scripts/codex-scripts/Resolve-CodexRouting.Parity.Tests.ps1"
        - "tests/scripts/powershell/PoshQC/PoshQC.ShardWeights.Tests.ps1"
      modules:
        - "config"
        - "poshqc"
      shared_surfaces: []
      contracts: []
      source: declared
      computed_at: "2027-01-02T17:45:34Z"
  - issue_num: 1377
    feature_folder: ".dev/active/1377-docs-analyzers-leave-inputs-unsorted"
    kind: bug
    state: prepared
    blast_radius:
      paths:
        - ".claude/lib/docs/DocsAnalyzerArchitecture.psm1"
        - ".claude/lib/docs/DocsAnalyzerConfigFiles.psm1"
        - ".claude/lib/docs/DocsAnalyzerPythonApi.psm1"
        - ".claude/lib/docs/DocsAnalyzerPythonCli.psm1"
        - ".claude/lib/docs/DocsAnalyzerPythonHttp.psm1"
        - ".claude/lib/docs/DocsAnalyzerRegistry.psm1"
        - ".claude/lib/docs/DocsScannerCommon.psm1"
        - ".claude/lib/docs/DocsSurface.psm1"
        - ".claude/lib/ux-workflow/UxHandoffDocument.psm1"
        - ".dev/active/1377-docs-analyzers-leave-inputs-unsorted/**"
        - ".dev/active/1377-docs-analyzers-leave-inputs-unsorted/spec.md"
        - "docs/features/active/1377-docs-analyzers-leave-inputs-unsorted/**"
        - "extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerArchitecture.psm1"
        - "extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerConfigFiles.psm1"
        - "extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerPythonApi.psm1"
        - "extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerPythonCli.psm1"
        - "extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerPythonHttp.psm1"
        - "extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsAnalyzerRegistry.psm1"
        - "extensions/drm-harness/resources/claude-customizations/.claude/lib/docs/DocsSurface.psm1"
        - "extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/UxHandoffDocument.psm1"
        - "extensions/drm-harness/resources/lib/ux-workflow/UxHandoffDocument.psm1"
        - "tests/scripts/claude-lib/docs/Docs.Manifest.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsAnalyzerArchitecture.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsAnalyzerConfigFiles.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsAnalyzerPythonApi.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsAnalyzerPythonCli.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsAnalyzerPythonHttp.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsAnalyzerRegistry.Tests.ps1"
        - "tests/scripts/claude-lib/docs/DocsSurface.Tests.ps1"
        - "tests/scripts/claude-lib/ux-workflow/UxHandoffDocument.Tests.ps1"
        - "tests/scripts/dev_tools/test_push_down_codex_ux_workflow_virtual_directory.py"
        - "tests/scripts/ux-workflow/acceptance/UxAcceptance.Handoff.Tests.ps1"
      modules: []
      shared_surfaces: []
      contracts: []
      source: declared
      computed_at: "2027-01-02T17:45:34Z"
  - issue_num: 1382
    feature_folder: ".dev/active/1382-hook-reader-still-joins-lines-after-even-backslashes"
    kind: bug
    state: prepared
    combined_issue_nums:
      - 1391
    blast_radius:
      paths:
        - ".agents/skills/execution-environment/SKILL.md"
        - ".agents/skills/ux-implementation-handoff/SKILL.md"
        - ".agents/skills/ux-orchestrate/SKILL.md"
        - ".claude/agents/pr-author.md"
        - ".claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1"
        - ".claude/hooks/enforce-pr-author-command-allowlist.ps1"
        - ".claude/hooks/hook-command-payload.ps1"
        - ".claude/hooks/hook-command-shell-reading.ps1"
        - ".claude/hooks/invoke-pretooluse-dispatch.ps1"
        - ".claude/lib/hook-dispatch/HookDispatch.psm1"
        - ".claude/lib/hook-dispatch/HookDispatchRunner.psm1"
        - ".claude/lib/hook-payload/HookPayload.psm1"
        - ".claude/skills/execution-environment/SKILL.md"
        - ".claude/skills/ux-implementation-handoff/SKILL.md"
        - ".claude/skills/ux-orchestrate/SKILL.md"
        - ".codex/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1"
        - ".codex/hooks/enforce-orchestration-preimplementation-gate.ps1"
        - ".codex/hooks/hook-command-shell-reading.ps1"
        - ".codex/hooks/hook-dispatch.ps1"
        - ".codex/hooks/invoke-pretooluse-dispatch.ps1"
        - ".dev/active/1382-hook-reader-still-joins-lines-after-even-backslashes/**"
        - ".dev/active/1382-hook-reader-still-joins-lines-after-even-backslashes/evidence/**"
        - ".dev/active/1382-hook-reader-still-joins-lines-after-even-backslashes/plan.2027-01-02T12-36.md"
        - ".dev/active/1382-hook-reader-still-joins-lines-after-even-backslashes/spec.md"
        - ".dev/active/1391-ux-handoff-input-needs-orchestration-checkpoint/**"
        - ".dev/active/1391-ux-handoff-input-needs-orchestration-checkpoint/spec.md"
        - ".dev/engineering/claude-code-architecture.md"
        - "docs/features/active/1382-hook-reader-still-joins-lines-after-even-backslashes/**"
        - "docs/ux-gated-workflow.md"
        - "extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1"
        - "extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-pr-author-command-allowlist.ps1"
        - "extensions/drm-harness/resources/claude-customizations/.claude/hooks/hook-command-shell-reading.ps1"
        - "extensions/drm-harness/resources/claude-customizations/.claude/hooks/invoke-pretooluse-dispatch.ps1"
        - "extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md"
        - "extensions/drm-harness/resources/claude-customizations/.claude/skills/ux-implementation-handoff/SKILL.md"
        - "extensions/drm-harness/resources/claude-customizations/.claude/skills/ux-orchestrate/SKILL.md"
        - "extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json"
        - "extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md"
        - "extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-implementation-handoff/SKILL.md"
        - "extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-orchestrate/SKILL.md"
        - "extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1"
        - "extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/hook-command-shell-reading.ps1"
        - "extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/invoke-pretooluse-dispatch.ps1"
        - "extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json"
        - "tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1"
        - "tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1"
        - "tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Parity.Cases.ps1"
        - "tests/scripts/claude-hooks/enforce-pr-author-command-allowlist.ShellReading.Tests.ps1"
        - "tests/scripts/claude-hooks/hook-command-shell-reading.Tests.ps1"
        - "tests/scripts/claude-hooks/invoke-pretooluse-dispatch.ShellReading.Tests.ps1"
        - "tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1"
        - "tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1"
        - "tests/scripts/codex-hooks/invoke-pretooluse-dispatch.ShellReading.Tests.ps1"
        - "tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1"
        - "tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py"
      modules:
        - "codex-runtime"
      shared_surfaces: []
      contracts: []
      source: declared
      computed_at: "2027-01-02T17:45:34Z"
pair_decisions:
  - a: 1375
    b: 1382
    reasons:
      - module_overlap
    hard: false
    cost: 0
    benefit: 134
    cost_class: read_only
    verdict: tolerated
---

# Parallel Run: follow-up-bugs-20270102

Five GitHub issues of kind bug in four items. Item 1382 also delivers #1391 (issue combination): both wrote the same
execution-environment brief copies. All items are in cohort 0 and have no conflict edge.

Execution starts only after the main session reports that release 3.0.0 is published.
