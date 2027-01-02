#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Loop part of the UX write boundary suites: the probe rows of the Claude copy with the governed path (issue #1376).

.DESCRIPTION
    Divided from ux-write-boundary-command.ProbeTable.Tests.ps1, which holds the description of
    the rows, the named cases, and the completeness case of the parts. This file evaluates the
    generated rows that ux-write-boundary-command.LoopPartition.Helpers.ps1 assigns to its file
    name. Every command text, path, and name is a synthetic fixture. The function under test is
    pure: no command is run and no file is created.
#>

BeforeDiscovery {
    . (Join-Path $PSScriptRoot 'ux-write-boundary-command.LoopPartition.Helpers.ps1')
    $script:LoopPart = @(Select-UxBoundaryLoopPart -File (Split-Path -Leaf $PSCommandPath))
}

Describe 'ux-write-boundary-command.ps1 probe table in <Copy>' -ForEach @($script:LoopPart.Copy | Select-Object -Unique | ForEach-Object { @{ Copy = $_ } }) {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
        . (Join-Path $script:RepoRoot "$Copy/hook-command-scanner.ps1")
        . (Join-Path $script:RepoRoot "$Copy/ux-write-boundary-command-scan.ps1")
        . (Join-Path $script:RepoRoot "$Copy/ux-write-boundary-command-structure.ps1")
        . (Join-Path $script:RepoRoot "$Copy/ux-write-boundary-command-words.ps1")
        . (Join-Path $script:RepoRoot "$Copy/ux-write-boundary-command.ps1")
        . (Join-Path $PSScriptRoot 'ux-write-boundary-command.ProbeTable.Cases.ps1')
        . (Join-Path $PSScriptRoot 'ux-write-boundary-command.LoopPartition.Helpers.ps1')

        $script:ProbeRow = @(Get-UxBoundaryProbeRow)
    }

    It 'has no differing row in the generated probe table with the path <Path>' -ForEach @($script:LoopPart | Where-Object { $_.Copy -ceq $Copy }) {
        $part = @(Select-UxBoundaryLoopRow -Row $script:ProbeRow -Part $_)

        $differing = Get-FixtureDifferingRow -Row $part -Table 'probe'

        $script:ProbeRow.Count | Should -Be 2448 -Because 'the table holds 72 wrappers, 17 commands, and 2 paths'
        @($script:ProbeRow.Id | Select-Object -Unique).Count | Should -Be 2448
        $part.Count | Should -Be $Count -Because 'the part holds the rows of one path'
        ($differing -join ', ') | Should -BeExactly '' -Because 'every row of the table gives its derived result'
    }
}
