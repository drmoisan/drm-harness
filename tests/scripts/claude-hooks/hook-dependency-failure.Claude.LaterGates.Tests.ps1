#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Dependency-failure behaviour of the registered Claude hooks with leaf names from enforce-orchestration
    to below validate- (issues #786 and #1376).

.DESCRIPTION
    Divided from hook-dependency-failure.Claude.Tests.ps1, which describes cases B1 to B4. The range
    selector and the case bodies are in HookDependencyFailure.Claude.Helpers.ps1. No test creates, renames,
    moves, or deletes a file.
#>

BeforeDiscovery {
    . (Join-Path $PSScriptRoot '../claude-runtime/HookDependencyGraph.Helpers.ps1')
    . (Join-Path $PSScriptRoot '../claude-runtime/HookImportFailureExemptions.Helpers.ps1')
    . (Join-Path $PSScriptRoot 'HookDependencyFailure.Claude.Helpers.ps1')
    $rows = Get-HookDependencyRow -RepoRoot ((Resolve-Path "$PSScriptRoot/../../..").Path -replace '\\', '/') -Range 'Later'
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
            '.claude/hooks/enforce-orchestration-preimplementation-gate.ps1' = 'PREIMPLEMENTATION_GATE_BLOCKED:'
            '.claude/hooks/enforce-owner-directive-pass-down.ps1'            = 'OWNER_DIRECTIVE_PASS_DOWN_BLOCKED:'
            '.claude/hooks/enforce-parallel-abandon-gate.ps1'                = 'enforce-parallel-abandon-gate:'
            '.claude/hooks/enforce-parallel-cohort-barrier.ps1'              = 'PARALLEL_COHORT_BARRIER_BLOCKED:'
            '.claude/hooks/enforce-parallel-drift-gate.ps1'                  = 'PARALLEL_DRIFT_GATE_BLOCKED:'
            '.claude/hooks/enforce-parallel-worktree-removal-gate.ps1'       = 'PARALLEL_WORKTREE_REMOVAL_BLOCKED:'
            '.claude/hooks/enforce-powershell-batch-budget.ps1'              = 'POWERSHELL_LARGE_PATH_REQUIRED:'
            '.claude/hooks/enforce-pr-author-skill.ps1'                      = 'PR_AUTHOR_SKILL_BLOCKED:'
            '.claude/hooks/enforce-prd-feature-before-planner.ps1'           = 'PRD_FEATURE_BLOCKED:'
            '.claude/hooks/enforce-promotion-mcp-only.ps1'                   = 'PROMOTION_MCP_ONLY_BLOCKED:'
            '.claude/hooks/enforce-python-batch-budget.ps1'                  = 'PYTHON_LARGE_PATH_REQUIRED:'
            '.claude/hooks/enforce-ux-approve-typed-invocation.ps1'          = 'UX_APPROVE_MODEL_INVOCATION_BLOCKED:'
            '.claude/hooks/enforce-ux-write-boundary.ps1'                    = 'UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_INTERNAL_ERROR:'
            '.claude/hooks/enforce-ux-agent-write-scope.ps1'                 = 'UX_AGENT_WRITE_SCOPE_BLOCKED: rule U6 -'
            '.claude/hooks/enforce-worktree-poetry-venv.ps1'                 = 'WORKTREE_VENV_BLOCKED:'
            '.claude/hooks/enforce-test-execution-policy.ps1'                = 'TEST_EXECUTION_POLICY_BLOCKED:'
            '.claude/hooks/invoke-pretooluse-dispatch.ps1'                   = 'HOOK_DISPATCH_BLOCKED:'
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
        $discovered = @(Get-HookRegistration -ClaudeRoot $script:RepoRoot -CodexRoot $script:RepoRoot | Where-Object { $_.Surface -eq 'claude' -and $_.Hook -ne 'INLINE' -and (Test-HookDependencyRange -Hook $_.Hook -Range 'Later') } | ForEach-Object Hook | Sort-Object -Unique)
        $discovered.Count | Should -BeGreaterThan 0
        @(Compare-Object -ReferenceObject $discovered -DifferenceObject @($script:ReasonPrefix.Keys | Sort-Object)) | Should -BeNullOrEmpty
    }
}
