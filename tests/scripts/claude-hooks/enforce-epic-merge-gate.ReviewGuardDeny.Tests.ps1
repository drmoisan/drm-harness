#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Denial token rows and keyless rows of the review guard through the Claude merge gate (issues #1097 and
    #1376).

.DESCRIPTION
    Divided from enforce-epic-merge-gate.ReviewGuard.Tests.ps1. This file holds the token check of every
    denial row and the decision rows whose name starts with nokey-; the source file holds all other rows and
    cases. No row starts a process, runs git or gh, or writes a file.
#>

BeforeDiscovery {
    . (Join-Path $PSScriptRoot 'EpicMergeGateReview.Cases.Helpers.ps1')
    $allRow = @(Get-EpicMergeGateReviewCaseRow)
    $script:ReviewCaseRow = @($allRow | Where-Object { $_.Name -clike 'nokey-*' })
    $script:ReviewDenyRow = @($allRow | Where-Object { $_.Expected -clike 'REVIEW_GATE_*' })
}

Describe 'enforce-epic-merge-gate review guard (issue #1097)' {
    BeforeAll {
        $script:UnderTest = (Resolve-Path "$PSScriptRoot/../../../.claude/hooks/enforce-epic-merge-gate.ps1").Path
        . $script:UnderTest
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        . (Join-Path $PSScriptRoot 'EpicMergeGateReview.Cases.Helpers.ps1')
        . (Join-Path $PSScriptRoot 'EpicMergeGateReviewGuard.Helpers.ps1')
        Import-Module (Resolve-Path (Join-Path $PSScriptRoot '../../../.claude/lib/worktree-resolution/WorktreeItemResolution.psm1')).Path -ErrorAction Stop
        Import-Module (Resolve-Path (Join-Path $PSScriptRoot '../../../.claude/lib/worktree-resolution/WorktreeRunResolution.psm1')).Path -ErrorAction Stop
        Mock Get-ChildOrchestratorCheckpointContent { $null }
        Mock Get-EpicOrchestratorCheckpointContent { $null }
        Mock Get-ParallelOrchestratorCheckpointContent { $null }
        Mock Get-WorktreeItemCheckpointText -ModuleName WorktreeItemResolution { $null }
        Mock Get-WorktreeItemLiveRoot -ModuleName WorktreeItemResolution { $null }
        Mock Get-WorktreeRunCheckpointText -ModuleName WorktreeRunResolution { $null }
        Mock Invoke-DocsOnlyGhExe { [pscustomobject]@{ ExitCode = 1; Output = '' } }
        Mock Invoke-DocsOnlyGitExe { [pscustomobject]@{ ExitCode = 1; Output = '' } }

        $script:ItemRoot = Join-Path '/synthetic-worktrees' 'item-1097'
        $script:SessionRoot = Join-Path '/synthetic-worktrees' 'session-1097'
        $sessionRootValue = $script:SessionRoot
        $itemRootValue = $script:ItemRoot
        Mock Get-EpicMergeGateSessionWorktreeRoot -MockWith ({ $sessionRootValue }.GetNewClosure())
        Mock Resolve-EpicMergeGateItemTarget -MockWith ({ [pscustomobject]@{ Status = 'OtherWorktree'; WorktreeRoot = $itemRootValue; ReasonCode = $null; Detail = 'item OtherWorktree (issue #1097)' } }.GetNewClosure())
        Mock Resolve-EpicMergeGateRunTarget { [pscustomobject]@{ Status = 'NoTarget'; WorktreeRoot = $null; ReasonCode = 'TARGET_WORKTREE_NOT_DERIVABLE'; Detail = 'run NoTarget (issue #1097)' } }
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    It 'RG-<Name>' -ForEach $script:ReviewCaseRow {
        Assert-ReviewGuardRow -Row $_
    }

    It 'RG-GATE-TOKEN-LEADS-EVERY-DENY (<Name>)' -ForEach $script:ReviewDenyRow {
        # Act
        $result = Invoke-ReviewGuardRow -Row $_

        # Assert: the gate returns the guard's reason unchanged, with its token first.
        $result.Decision | Should -Be 'deny'
        $result.Reason.StartsWith('EPIC_MERGE_GATE_BLOCKED: REVIEW_GATE_', [System.StringComparison]::Ordinal) | Should -BeTrue -Because $result.Reason
    }
}
