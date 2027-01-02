#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Loop part of the UX write boundary suites: the plain form rows of the Claude copy with the governed and the other path (issue #1376).

.DESCRIPTION
    Divided from ux-write-boundary-command.PlainForms.Tests.ps1, which holds the description of
    the rows, the named cases, and the completeness case of the parts. This file evaluates the
    generated rows that ux-write-boundary-command.LoopPartition.Helpers.ps1 assigns to its file
    name. Every command text, path, and name is a synthetic fixture. The function under test is
    pure: no command is run and no file is created.
#>

BeforeDiscovery {
    . (Join-Path $PSScriptRoot 'ux-write-boundary-command.LoopPartition.Helpers.ps1')
    $script:LoopPart = @(Select-UxBoundaryLoopPart -File (Split-Path -Leaf $PSCommandPath))
}

Describe 'ux-write-boundary-command.ps1 plain forms in <Copy>' -ForEach @($script:LoopPart.Copy | Select-Object -Unique | ForEach-Object { @{ Copy = $_ } }) {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
        . (Join-Path $script:RepoRoot "$Copy/hook-command-scanner.ps1")
        . (Join-Path $script:RepoRoot "$Copy/ux-write-boundary-command-scan.ps1")
        . (Join-Path $script:RepoRoot "$Copy/ux-write-boundary-command-structure.ps1")
        . (Join-Path $script:RepoRoot "$Copy/ux-write-boundary-command-words.ps1")
        . (Join-Path $script:RepoRoot "$Copy/ux-write-boundary-command.ps1")
        . (Join-Path $PSScriptRoot 'ux-write-boundary-command.ProbeTable.Cases.ps1')
        . (Join-Path $PSScriptRoot 'ux-write-boundary-command.LoopPartition.Helpers.ps1')

        $script:FormRow = @(Get-UxBoundaryProbeFormRow)
    }

    Context 'generated form rows' {
        It 'has no differing row among the plain rows with the path <Path>' -ForEach @($script:LoopPart | Where-Object { $_.Copy -ceq $Copy -and $_.Set -ceq 'plain' }) {
            $part = @(Select-UxBoundaryLoopRow -Row $script:FormRow -Part $_)

            $differing = Get-FixtureDifferingRow -Row $part -Table 'form'

            @($script:FormRow | Where-Object { $_.Set -ceq 'plain' }).Count | Should -Be 2592 -Because 'the plain rows hold 48 wrappers, 18 commands, and 3 paths'
            @($script:FormRow.Id | Select-Object -Unique).Count | Should -Be $script:FormRow.Count
            $part.Count | Should -Be $Count -Because 'the part holds the rows of one path'
            ($differing -join ', ') | Should -BeExactly '' -Because 'a text of plain forms gives the exact result of its wrapper'
        }
    }
}
