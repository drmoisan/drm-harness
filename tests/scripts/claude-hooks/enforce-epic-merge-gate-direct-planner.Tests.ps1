#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Rows of the Claude copy of enforce-epic-merge-gate-direct-planner.ps1 (issue #1331).

.DESCRIPTION
    Every entry of tests/fixtures/epic_merge_gate_direct_planner/decision-table.json is one It that drives
    Get-EpicMergeGateDirectMergeDecision of the Claude gate. Row logic, readers, and git answers are in
    EpicMergeGateDirectPlanner.Cases.Helpers.ps1. No row starts a process or writes a file.

    The entries are divided into three parts (issue #1376). This file holds part 1 and the cases of the
    whole table. enforce-epic-merge-gate-direct-planner.RowsPart2.Tests.ps1 and
    enforce-epic-merge-gate-direct-planner.RowsPart3.Tests.ps1 hold parts 2 and 3, and each file runs both
    aggregate cases on its own rows.
#>

BeforeDiscovery {
    . (Join-Path $PSScriptRoot 'RowPartition.Helpers.ps1')
    $tablePath = Join-Path $PSScriptRoot '../../fixtures/epic_merge_gate_direct_planner/decision-table.json'
    $script:PlannerRows = @(Select-TestRowPartition -Part 1 -PartCount 3 -Row @((Get-Content -Raw -LiteralPath $tablePath | ConvertFrom-Json).entries | ForEach-Object { @{ Id = $_.id; Expect = $_.expect } }))
}

BeforeAll {
    . (Join-Path (Resolve-Path "$PSScriptRoot/../../..").Path '.claude/hooks/enforce-epic-merge-gate.ps1')
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
    Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' -Surface 'Claude'
    Register-EpicStateBaselineMock -Seam 'Get-ChildOrchestratorCheckpointContent', 'Get-EpicOrchestratorCheckpointContent', 'Get-ParallelOrchestratorCheckpointContent' -Surface 'Codex'
    . (Join-Path $PSScriptRoot 'EpicMergeGateDirectPlanner.Cases.Helpers.ps1')
    . (Join-Path $PSScriptRoot 'RowPartition.Helpers.ps1')
    Register-EpicMergeGateDirectPlannerMock
}

AfterAll {
    Remove-EpicMergeGateDirectPlannerCaseFunction
    Remove-Item -LiteralPath 'Function:\Remove-EpicMergeGateDirectPlannerCaseFunction' -ErrorAction SilentlyContinue
}

Describe 'Claude planning fan-in route of the direct-merge leg (issue #1331)' {
    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    It '<Id> decides <Expect> with its exact reason and git calls' -ForEach $script:PlannerRows {
        Assert-EpicMergeGateDirectPlannerCase -Id $Id
    }

    It 'uses the git calls of the spec table for every row' {
        # Arrange
        $entries = @(Select-TestRowPartition -Part 1 -PartCount 3 -Row @((Import-EpicMergeGateDirectPlannerTable).entries))

        # Act
        $wrong = @(foreach ($entry in $entries) {
                $observed = Get-EpicMergeGateDirectPlannerRowObservation -Id $entry.id
                if (($observed.GitCalls -join "`n") -cne ($observed.ExpectedGitCalls -join "`n")) { "$($entry.id): git calls" }
                if ($observed.GitCalls.Count -gt 6) { "$($entry.id): more than six git calls" }
                if ($entry.expect -ceq 'ADMIT' -and $observed.GitCalls.Count -ne 6) { "$($entry.id): an admitted merge makes six git calls" }
                if (@($observed.GitCalls | Where-Object { $_ -match '\|fetch(\||$)' }).Count -gt 0) { "$($entry.id): fetch" }
                # The gh assertion below sees only calls made in this case, so the recorded count is reported here.
                Get-EpicMergeGateDirectPlannerGhCallFinding -Id $entry.id
            })

        # Assert
        $wrong | Should -BeNullOrEmpty
        Should -Invoke Invoke-DocsOnlyGhExe -Exactly -Times 0 -Scope It
    }

    It 'makes no git call beyond the listing for orders 1 to 8' {
        # Arrange
        $early = @('T', 'F', 'K1-READ', 'K1-TWO', 'K2', 'K3')
        $entries = @(Select-TestRowPartition -Part 1 -PartCount 3 -Row @((Import-EpicMergeGateDirectPlannerTable).entries) | Where-Object { $early -ccontains $_.expect })
        $entries.Count | Should -BeGreaterThan 0

        # Act
        $wrong = @(foreach ($entry in $entries) {
                $observed = Get-EpicMergeGateDirectPlannerRowObservation -Id $entry.id
                if ($observed.GitCalls.Count -ne 1 -or -not $observed.GitCalls[0].EndsWith('|worktree|list|--porcelain', [System.StringComparison]::Ordinal)) { $entry.id }
            })

        # Assert
        $wrong | Should -BeNullOrEmpty
    }

    It 'holds every entry id in exactly one of the three row parts' {
        # Arrange
        $entries = @((Import-EpicMergeGateDirectPlannerTable).entries)

        # Act
        $held = @(foreach ($part in 1, 2, 3) { (Select-TestRowPartition -Row $entries -Part $part -PartCount 3).id })

        # Assert
        $held.Count | Should -Be $entries.Count
        @(Compare-Object -ReferenceObject @($entries.id) -DifferenceObject $held -CaseSensitive) | Should -BeNullOrEmpty
    }

    It 'keeps the fixture free of duplicate ids, unused keys, and unused reasons' {
        Get-EpicMergeGateDirectPlannerTableDefect -Table (Import-EpicMergeGateDirectPlannerTable) | Should -BeNullOrEmpty
    }

    It 'reports a duplicate id and an unused key in an in-memory table (negative case)' {
        # Arrange
        $table = Import-EpicMergeGateDirectPlannerTable
        $duplicate = @{ id = $table.entries[0].id; requirement = 'none'; expect = 'T'; planner_reads = 0; unread = $true }
        $table.entries = @($table.entries) + @(, $duplicate)

        # Act
        $defects = @(Get-EpicMergeGateDirectPlannerTableDefect -Table $table)

        # Assert
        $defects | Should -Contain "duplicate id $($duplicate.id)"
        $defects | Should -Contain "$($duplicate.id) has the unused key unread"
    }
}
