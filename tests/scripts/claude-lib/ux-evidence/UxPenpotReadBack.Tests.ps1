#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the read-back comparison in UxPenpotJournal.psm1 (issue #1369).

.DESCRIPTION
    Compare-UxPenpotReadBack is module-private and is called in module scope with in-memory tables.
    Every value is a synthetic fixture. No case is a live Penpot result; 120.0000048 and 119.9999976
    copy the noise that the live check of issue #1329 reported for a width of 120.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-evidence/UxPenpotJournal.psm1') -Force -ErrorAction Stop

    function Get-ReadBackResult {
        # Compare one fixture shape, whose only property is width, with its journaled payload.
        param([AllowNull()] [object] $Expected, [AllowNull()] [object] $Actual, [string] $Kind = 'property-change')
        InModuleScope UxPenpotJournal -Parameters @{ Expected = $Expected; Actual = $Actual; Kind = $Kind } {
            $payload = @{ shapes = @(@{ name = 'fixture-shape'; properties = @{ width = $Expected } }) }
            $readBack = @(@{ name = 'fixture-shape'; properties = @{ width = $Actual } })
            Compare-UxPenpotReadBack -ReadBack $readBack -Payload $payload -Kind $Kind
        }
    }
}

AfterAll {
    Remove-Module -Name UxPenpotJournal, UxPenpotObservation, UxEvidenceCapture, UxCommon -Force -ErrorAction SilentlyContinue
}

Describe 'Penpot read-back of a width with floating-point noise' {
    It 'reads <Actual> as 120 for <Kind>' -ForEach @(
        @{ Actual = 120.0000048; Kind = 'property-change' }
        @{ Actual = 119.9999976; Kind = 'property-change' }
        @{ Actual = 120.0000048; Kind = 'create' }
        @{ Actual = 119.9999976; Kind = 'create' }
    ) {
        Get-ReadBackResult -Expected 120 -Actual $Actual -Kind $Kind | Should -BeExactly 'full'
    }
}
