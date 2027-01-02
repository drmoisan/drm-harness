#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Data-driven rows of the Claude copy of enforce-epic-merge-gate-direct.ps1, part 2 of 2 (issues #1246 and
    #1376).

.DESCRIPTION
    Divided from enforce-epic-merge-gate-direct.Tests.ps1, which holds part 1, all other cases, and the case
    that checks the partition. Table, functions, reader fakes, and git mocks are in
    EpicMergeGateDirect.Cases.Helpers.ps1. No row writes a file, starts a process, or reads a clock.
#>

BeforeDiscovery {
    . (Join-Path $PSScriptRoot 'RowPartition.Helpers.ps1')
    $tablePath = Join-Path $PSScriptRoot '../../fixtures/epic_merge_gate_direct/decision-table.json'
    $discoveryTable = Get-Content -Raw -LiteralPath $tablePath | ConvertFrom-Json
    $script:DirectCases = @(Select-TestRowPartition -Part 2 -PartCount 2 -Row @($discoveryTable.entries | ForEach-Object { @{ Id = $_.id; AlternativeId = $_.alternative_id } }))
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
    . (Join-Path $script:RepoRoot '.claude/hooks/enforce-epic-merge-gate.ps1')
    $legPath = Join-Path $script:RepoRoot '.claude/hooks/enforce-epic-merge-gate-direct.ps1'
    if (Test-Path -LiteralPath $legPath) { . $legPath }
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
    Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' -Surface 'Claude'
    if (Get-Command Get-ChildOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-ChildOrchestratorCheckpointContent' -Surface 'Codex' }
    if (Get-Command Get-EpicOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-EpicOrchestratorCheckpointContent' -Surface 'Codex' }
    if (Get-Command Get-ParallelOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-ParallelOrchestratorCheckpointContent' -Surface 'Codex' }

    . (Join-Path $PSScriptRoot 'EpicMergeGateDirect.Cases.Helpers.ps1')
    Initialize-DirectTable -RepoRoot $script:RepoRoot
    Register-DirectLegMock
}

AfterAll {
    if ($script:TableDocument) { $script:TableDocument.Dispose() }
    foreach ($name in 'Initialize-DirectEntry', 'Get-DirectExpectedReason', 'Invoke-DirectLeg', 'Get-DirectGateText', 'Invoke-DirectGate', 'Initialize-DirectTable', 'Register-DirectLegMock', 'Assert-DirectEntryDecision') { Remove-Item -LiteralPath "Function:\$name" -ErrorAction SilentlyContinue }
}

Describe 'Claude direct-merge leg of the epic merge gate (issue #1246)' {
    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    Context 'shared row set entries' {
        It '<AlternativeId> decides as its entry records (AC-4, AC-6 to AC-9)' -ForEach $script:DirectCases {
            Assert-DirectEntryDecision -Id $Id -AlternativeId $AlternativeId
        }
    }
}
