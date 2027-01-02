#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Dependency-failure behaviour of the registered Claude hooks with leaf names from validate- (issues #786
    and #1376).

.DESCRIPTION
    Divided from hook-dependency-failure.Claude.Tests.ps1, which describes cases B1 to B4. The range
    selector and the case bodies are in HookDependencyFailure.Claude.Helpers.ps1. No test creates, renames,
    moves, or deletes a file.
#>

BeforeDiscovery {
    . (Join-Path $PSScriptRoot '../claude-runtime/HookDependencyGraph.Helpers.ps1')
    . (Join-Path $PSScriptRoot '../claude-runtime/HookImportFailureExemptions.Helpers.ps1')
    . (Join-Path $PSScriptRoot 'HookDependencyFailure.Claude.Helpers.ps1')
    $rows = Get-HookDependencyRow -RepoRoot ((Resolve-Path "$PSScriptRoot/../../..").Path -replace '\\', '/') -Range 'Validators'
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
            '.claude/hooks/validate-agent-memory-committed.ps1'  = 'validate-agent-memory-committed:'
            '.claude/hooks/validate-bash.ps1'                    = 'HOOK_DEPENDENCY_LOAD_FAILED:'
            '.claude/hooks/validate-discovery-artifact-gate.ps1' = 'DISCOVERY_ARTIFACT_GATE_BLOCKED:'
            '.claude/hooks/validate-docs-role-output.ps1'        = 'DOCS_ROLE_OUTPUT_BLOCKED:'
            '.claude/hooks/validate-feature-review-coverage.ps1' = 'validate-feature-review-coverage:'
            '.claude/hooks/validate-orchestrator-output.ps1'     = 'ORCHESTRATOR_CHECKPOINT_UNRESOLVED:'
            '.claude/hooks/validate-planner-output.ps1'          = 'validate-planner-output:'
            '.claude/hooks/validate-pr-author-output.ps1'        = 'PR_AUTHOR_OUTPUT_MISSING:'
            '.claude/hooks/validate-prd-feature-output.ps1'      = 'validate-prd-feature-output:'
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
        $discovered = @(Get-HookRegistration -ClaudeRoot $script:RepoRoot -CodexRoot $script:RepoRoot | Where-Object { $_.Surface -eq 'claude' -and $_.Hook -ne 'INLINE' -and (Test-HookDependencyRange -Hook $_.Hook -Range 'Validators') } | ForEach-Object Hook | Sort-Object -Unique)
        $discovered.Count | Should -BeGreaterThan 0
        @(Compare-Object -ReferenceObject $discovered -DifferenceObject @($script:ReasonPrefix.Keys | Sort-Object)) | Should -BeNullOrEmpty
    }
}
