#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Dependency-failure behaviour of every registered Claude PreToolUse and SubagentStop hook (issue #786).

.DESCRIPTION
    Hooks come from .claude/settings.json and their direct edges from the AST at discovery time, so a
    new hook or a new import is covered without editing a list. B1 fails one direct edge at a time
    with a Pester mock (Import-Module for a module, Join-Path for a dot-source) and drives the hook
    through the & route: a PreToolUse hook must emit the deny JSON at exit 0 with its leading token,
    name the dependency, and call no HookPayload function; a SubagentStop hook must exit 2 with the
    reason on stderr. B2 and B3 fail the helper bootstrap. B4 keeps the reason-prefix table complete.
    Edges listed by a Handler entry of the exemption list are judged by their fail-closed proofs.
    No test creates, renames, moves, or deletes a file.

    The hooks are divided into three ranges by the ordinal order of their leaf names (issue #1376). This
    file has the names below enforce-orchestration. hook-dependency-failure.Claude.LaterGates.Tests.ps1 has
    the names from there to below validate-, and hook-dependency-failure.Claude.Validators.Tests.ps1 has the
    names from validate-. The range selector and the case bodies are in
    HookDependencyFailure.Claude.Helpers.ps1.
#>

BeforeDiscovery {
    . (Join-Path $PSScriptRoot '../claude-runtime/HookDependencyGraph.Helpers.ps1')
    . (Join-Path $PSScriptRoot '../claude-runtime/HookImportFailureExemptions.Helpers.ps1')
    . (Join-Path $PSScriptRoot 'HookDependencyFailure.Claude.Helpers.ps1')
    $rows = Get-HookDependencyRow -RepoRoot ((Resolve-Path "$PSScriptRoot/../../..").Path -replace '\\', '/') -Range 'First'
    $script:HookRows = $rows.Hook
    $script:EdgeRows = $rows.Edge
}

Describe 'Claude hook dependency-failure behaviour (issue #786)' {
    # The rows run validate-orchestrator-output.ps1 in-process, which force-imports the run module;
    # discard only the stale fixture-owned scope binding after the last row.
    AfterAll { Reset-EpicStateProbeModuleBinding }

    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path -replace '\\', '/'
        . (Join-Path $PSScriptRoot '../claude-runtime/HookDependencyGraph.Helpers.ps1')
        . (Join-Path $PSScriptRoot 'HookDependencyFailure.Claude.Helpers.ps1')
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        Reset-EpicStateProbeModuleBinding
        Register-EpicStateBaselineMock -Seam 'Get-CleanupWorktreeManifestContent', 'Get-EpicScopeCheckpointText', 'Get-OrchestratorStateCheckpoint', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' -Surface 'Claude'
        if (Get-Command Get-ArtifactFileContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-ArtifactFileContent' -Surface 'Codex' }
        if (Get-Command Get-ChangedLanguageSet -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-ChangedLanguageSet' -Surface 'Codex' }
        if (Get-Command Get-CheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-CheckpointContent' -Surface 'Codex' }
        if (Get-Command Get-CheckpointFileContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-CheckpointFileContent' -Surface 'Codex' }
        if (Get-Command Read-OwnerDirectiveFileText -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Read-OwnerDirectiveFileText' -Surface 'Codex' }
        if (Get-Command Get-ChildOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-ChildOrchestratorCheckpointContent' -Surface 'Codex' }
        if (Get-Command Get-EpicCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-EpicCheckpointContent' -Surface 'Codex' }
        if (Get-Command Get-EpicOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-EpicOrchestratorCheckpointContent' -Surface 'Codex' }
        if (Get-Command Get-EpicScopeCheckpointText -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-EpicScopeCheckpointText' -Surface 'Codex' }
        if (Get-Command Get-EpicWaveBarrierCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-EpicWaveBarrierCheckpointContent' -Surface 'Codex' }
        if (Get-Command Get-EpicWorktreeGateCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-EpicWorktreeGateCheckpointContent' -Surface 'Codex' }
        if (Get-Command Get-EpicWorktreeGateParallelCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-EpicWorktreeGateParallelCheckpointContent' -Surface 'Codex' }
        if (Get-Command Get-JacocoRepoCoverage -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-JacocoRepoCoverage' -Surface 'Codex' }
        if (Get-Command Get-LcovRepoCoverage -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-LcovRepoCoverage' -Surface 'Codex' }
        if (Get-Command Get-ModelRoutingCheckpoint -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-ModelRoutingCheckpoint' -Surface 'Codex' }
        if (Get-Command Get-ParallelCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-ParallelCheckpointContent' -Surface 'Codex' }
        if (Get-Command Get-ParallelCohortBarrierCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-ParallelCohortBarrierCheckpointContent' -Surface 'Codex' }
        if (Get-Command Get-ParallelDriftGateCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-ParallelDriftGateCheckpointContent' -Surface 'Codex' }
        if (Get-Command Get-ParallelOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-ParallelOrchestratorCheckpointContent' -Surface 'Codex' }
        if (Get-Command Get-ParallelWorktreeRemovalGateCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-ParallelWorktreeRemovalGateCheckpointContent' -Surface 'Codex' }
        if (Get-Command Get-ParallelWorktreeRemovalGateEpicCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-ParallelWorktreeRemovalGateEpicCheckpointContent' -Surface 'Codex' }
        if (Get-Command Get-PrAuthorCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-PrAuthorCheckpointContent' -Surface 'Codex' }
        if (Get-Command Get-PrAuthorReceiptContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-PrAuthorReceiptContent' -Surface 'Codex' }
        if (Get-Command Get-PrdFeatureCheckpointFolder -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-PrdFeatureCheckpointFolder' -Surface 'Codex' }
        if (Get-Command Get-WorktreeResolutionGitFileText -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-WorktreeResolutionGitFileText' -Surface 'Codex' }
        if (Get-Command Invoke-PowerShellBatchBudgetHook -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Invoke-PowerShellBatchBudgetHook' -Surface 'Codex' }
        if (Get-Command Invoke-PythonBatchBudgetHook -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Invoke-PythonBatchBudgetHook' -Surface 'Codex' }
        if (Get-Command Test-CodexEpicChildRoutingLaunchAuthority -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Test-CodexEpicChildRoutingLaunchAuthority' -Surface 'Codex' }
        Import-Module (Join-Path $script:RepoRoot '.claude/lib/hook-payload/HookPayload.psm1') -ErrorAction Stop

        # The R-PREFIX value of every registered Claude hook of this range (hook-guard-worklist.md, W-HOOKS).
        $script:ReasonPrefix = @{
            '.claude/hooks/check-powershell-test-purity.ps1'       = 'PowerShell unit test purity hook:'
            '.claude/hooks/check-python-test-purity.ps1'           = 'Python unit test purity hook:'
            '.claude/hooks/enforce-checkpoint-monotonic.ps1'       = 'CHECKPOINT_MONOTONIC_BLOCKED:'
            '.claude/hooks/enforce-completion-consistency.ps1'     = 'COMPLETION_CONSISTENCY_BLOCKED:'
            '.claude/hooks/enforce-discovery-artifact-gate.ps1'    = 'DISCOVERY_ARTIFACT_GATE_BLOCKED:'
            '.claude/hooks/enforce-discovery-planning-gate.ps1'    = 'DISCOVERY_PLANNING_GATE_BLOCKED:'
            '.claude/hooks/enforce-docs-complete-gate.ps1'         = 'DOCS_COMPLETE_GATE_BLOCKED:'
            '.claude/hooks/enforce-docs-role-write-scope.ps1'      = 'DOCS_ROLE_WRITE_SCOPE_BLOCKED:'
            '.claude/hooks/enforce-epic-invocation-origin.ps1'     = 'EPIC_INVOCATION_ORIGIN_BLOCKED:'
            '.claude/hooks/enforce-epic-merge-gate.ps1'            = 'EPIC_MERGE_GATE_BLOCKED:'
            '.claude/hooks/enforce-epic-wave-barrier.ps1'          = 'EPIC_WAVE_BARRIER_BLOCKED:'
            '.claude/hooks/enforce-epic-worktree-removal-gate.ps1' = 'EPIC_WORKTREE_REMOVAL_BLOCKED:'
            '.claude/hooks/enforce-evidence-locations.ps1'         = 'EVIDENCE_LOCATION_BLOCKED:'
            '.claude/hooks/enforce-feature-folder-order.ps1'       = 'FEATURE_FOLDER_ORDER_BLOCKED:'
            '.claude/hooks/enforce-file-size-limit.ps1'            = 'FILE_SIZE_LIMIT_BLOCKED:'
            '.claude/hooks/enforce-mermaid-validation.ps1'         = 'MERMAID_VALIDATION_BLOCKED:'
            '.claude/hooks/enforce-model-routing-receipt.ps1'      = 'MODEL_ROUTING_RECEIPT_BLOCKED:'
        }
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeRunCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot' }

    It 'B1: <Event> <Hook> blocks naming <Dependency> when that direct edge fails' -ForEach $script:EdgeRows {
        Assert-HookEdgeFailure -HookEvent $Event -Hook $Hook -Dependency $Dependency -Kind $Kind -ChildPath $ChildPath -ReasonPrefix $script:ReasonPrefix[$Hook]
    }

    It 'B2: <Event> <Hook> sets the bootstrap flag without a function call when hook-dependency-guard.ps1 fails to load' -ForEach $script:HookRows {
        Assert-HookBootstrapFlag -Hook $Hook
    }

    It 'B3: <Event> <Hook> exits 2 with the bootstrap reason when hook-dependency-guard.ps1 fails to load' -ForEach $script:HookRows {
        Assert-HookBootstrapExit -HookEvent $Event -Hook $Hook -ReasonPrefix $script:ReasonPrefix[$Hook]
    }

    # The discovered hooks and the table of this file are those of its range.
    It 'B4: has a reason-prefix entry for every discovered Claude hook and no other' {
        $discovered = @(Get-HookRegistration -ClaudeRoot $script:RepoRoot -CodexRoot $script:RepoRoot | Where-Object { $_.Surface -eq 'claude' -and $_.Hook -ne 'INLINE' -and (Test-HookDependencyRange -Hook $_.Hook -Range 'First') } | ForEach-Object Hook | Sort-Object -Unique)
        $discovered.Count | Should -BeGreaterThan 0
        @(Compare-Object -ReferenceObject $discovered -DifferenceObject @($script:ReasonPrefix.Keys | Sort-Object)) | Should -BeNullOrEmpty
    }
}
