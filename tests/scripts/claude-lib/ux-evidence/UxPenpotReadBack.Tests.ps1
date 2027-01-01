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

Describe 'Penpot read-back at the tolerance limit' {
    It 'is full for <Actual>, within the tolerance' -ForEach @(
        @{ Actual = 120.0009 }
        @{ Actual = 119.9991 }
    ) {
        Get-ReadBackResult -Expected 120 -Actual $Actual | Should -BeExactly 'full'
    }

    It 'is none for <Actual>, above the tolerance' -ForEach @(
        @{ Actual = 120.0011 }
        @{ Actual = 119.9989 }
    ) {
        Get-ReadBackResult -Expected 120 -Actual $Actual | Should -BeExactly 'none'
    }

    It 'is full at the exact limit' {
        Get-ReadBackResult -Expected 0 -Actual 0.001 | Should -BeExactly 'full'
    }

    It 'names the tolerance 0.001 and documents it' {
        InModuleScope UxPenpotJournal {
            $script:ReadBackNumberTolerance | Should -Be 0.001
            (Get-Command -Name Compare-UxPenpotReadBack).ScriptBlock.Ast.GetHelpContent().Description | Should -Match ([regex]::Escape('0.001'))
        }
    }
}

Describe 'Penpot read-back of values that are compared exactly' {
    It 'compares a <Type> exactly' -ForEach @(
        @{ Type = 'string'; Expected = 'Fixture'; Other = 'fixture' }
        @{ Type = 'boolean against 1'; Expected = $true; Other = 1 }
        @{ Type = 'null against 0'; Expected = $null; Other = 0 }
        @{ Type = 'number against a numeric string'; Expected = 120; Other = '120' }
    ) {
        Get-ReadBackResult -Expected $Expected -Actual $Expected | Should -BeExactly 'full'
        Get-ReadBackResult -Expected $Expected -Actual $Other | Should -BeExactly 'none'
    }
}

Describe 'Penpot read-back of nested values' {
    It 'applies the tolerance to a number nested in an array and an object' {
        $expected = @{ points = @(120, @{ x = 10 }); size = @{ width = 120 } }
        $actual = @{ points = @(120.0000048, @{ x = 9.9999976 }); size = @{ width = 119.9999976 } }

        Get-ReadBackResult -Expected $expected -Actual $actual | Should -BeExactly 'full'
    }

    It 'keeps a nested <Difference> as a mismatch' -ForEach @(
        @{ Difference = 'number above the tolerance'; Expected = @{ width = 120 }; Actual = @{ width = 120.0011 } }
        @{ Difference = 'array length'; Expected = @(1, 2); Actual = @(1, 2, 3) }
        @{ Difference = 'array order'; Expected = @(1, 2); Actual = @(2, 1) }
        @{ Difference = 'extra key'; Expected = @{ width = 1 }; Actual = @{ width = 1; height = 1 } }
        @{ Difference = 'key in another letter case'; Expected = @{ width = 1 }; Actual = @{ Width = 1 } }
    ) {
        Get-ReadBackResult -Expected $Expected -Actual $Actual | Should -BeExactly 'none'
    }
}
