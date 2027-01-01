#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Memo tests of the epic-state isolation guard: the block context and the suite state (issue #1307).

.DESCRIPTION
    Proves that the block context is computed once per AST instance, that a finding does not depend on
    how many requirements share the context, that the suite state is computed once per reader instance
    and path, and that dot-sourcing the helpers starts with empty memos. Every suite and hook text is
    in memory; no file other than the three helper files is read.
#>

BeforeAll {
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Discovery.Helpers.ps1')
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Helpers.ps1')
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Compliance.Helpers.ps1')

    function ConvertTo-FixtureAst {
        # A new AST instance for the text on every call; the guard's own parse memo is not used.
        param([Parameter(Mandatory)] [string] $Text)
        return [System.Management.Automation.Language.Parser]::ParseInput($Text, [ref] $null, [ref] $null)
    }

    function Get-CountingReader {
        # A reader over an in-memory table that records each path it is asked for in Record.
        param([Parameter(Mandatory)] [hashtable] $File, [Parameter(Mandatory)] [AllowEmptyCollection()] [System.Collections.Generic.List[string]] $Record)
        $table = $File
        $seen = $Record
        return {
            param([string] $RelativePath)
            $seen.Add($RelativePath)
            if ($table.ContainsKey($RelativePath)) { return $table[$RelativePath] }
            return $null
        }.GetNewClosure()
    }

    $script:SuitePath = 'tests/scripts/fixture/Sample.Tests.ps1'
    $script:OtherPath = 'tests/scripts/fixture/Other.Tests.ps1'
    $script:HookText = "function Get-FixtureCheckpointContent {`n    param([string] `$Path)`n    return (Get-Content -Raw -LiteralPath `$Path)`n}`n"
    $script:SuiteText = "BeforeAll {`n    . (Join-Path `$PSScriptRoot '../../../.claude/hooks/a.ps1')`n    Mock Get-First { `$null }`n    Mock Get-Second { 'text' }`n}`n"
    $script:File = @{ $script:SuitePath = $script:SuiteText; $script:OtherPath = $script:SuiteText; '.claude/hooks/a.ps1' = $script:HookText }
}

Describe 'Get-EpicStateIsolationBlockContext memo (issue #1307)' {
    It 'BC-SAME-AST computes the context once for one AST instance' {
        # Arrange
        $ast = ConvertTo-FixtureAst -Text $script:SuiteText

        # Act
        $first = Get-EpicStateIsolationBlockContext -Ast $ast
        $second = Get-EpicStateIsolationBlockContext -Ast $ast

        # Assert
        [object]::ReferenceEquals($first, $second) | Should -BeTrue
        $first.Block.Count | Should -Be 1
        @($first.Block[0].Command | Where-Object { $_.GetCommandName() -eq 'Mock' }).Count | Should -Be 2
        $first.Block[0].LoadMissing | Should -BeFalse
    }

    It 'BC-OTHER-AST computes a context for another AST instance of the same text' {
        # Arrange and act
        $first = Get-EpicStateIsolationBlockContext -Ast (ConvertTo-FixtureAst -Text $script:SuiteText)
        $second = Get-EpicStateIsolationBlockContext -Ast (ConvertTo-FixtureAst -Text $script:SuiteText)

        # Assert
        [object]::ReferenceEquals($first, $second) | Should -BeFalse
        $second.Block[0].Anchor.Extent.Text | Should -BeExactly $first.Block[0].Anchor.Extent.Text
    }

    It 'BC-FINDING-EQUAL returns for several requirements the findings of each one' {
        # Arrange: Get-First complies, Get-Second has a wrong body, and Get-Third has no Mock.
        $ast = ConvertTo-FixtureAst -Text $script:SuiteText
        $requirement = @(foreach ($seam in 'Get-First', 'Get-Second', 'Get-Third') { @{ Seam = $seam; ModuleName = $null; ModuleFile = $null } })

        # Act
        $together = @(Get-EpicStateIsolationFinding -Ast $ast -Requirement $requirement)
        $separate = @(foreach ($item in $requirement) { Get-EpicStateIsolationFinding -Ast $ast -Requirement @($item) })

        # Assert
        ($together -join "`n") | Should -BeExactly ($separate -join "`n")
        ($together -join "`n") | Should -BeExactly "Mock body is not exactly `$null`nMock of Get-Third missing from outermost BeforeAll"
    }

    It 'BC-FINDING-EQUAL reports a suite with no BeforeAll on every call' {
        # Arrange
        $ast = ConvertTo-FixtureAst -Text "Describe 'fixture' { It 'passes' { `$true | Should -BeTrue } }"

        # Act
        $findings = @(Get-EpicStateIsolationFinding -Ast $ast) + @(Get-EpicStateIsolationFinding -Ast $ast)

        # Assert
        ($findings -join "`n") | Should -BeExactly "no outermost BeforeAll`nno outermost BeforeAll"
    }

    It 'BC-RESET starts with empty memos after a dot-source' {
        # Arrange
        $ast = ConvertTo-FixtureAst -Text $script:SuiteText
        $reader = Get-CountingReader -File $script:File -Record ([System.Collections.Generic.List[string]]::new())
        $context = Get-EpicStateIsolationBlockContext -Ast $ast
        $state = Get-EpicStateSuiteState -RepoRoot '/synthetic-worktrees/fixture' -RelativePath $script:SuitePath -ReadSource $reader

        # Act
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Helpers.ps1')
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Compliance.Helpers.ps1')
        $nextContext = Get-EpicStateIsolationBlockContext -Ast $ast
        $nextState = Get-EpicStateSuiteState -RepoRoot '/synthetic-worktrees/fixture' -RelativePath $script:SuitePath -ReadSource $reader

        # Assert
        [object]::ReferenceEquals($context, $nextContext) | Should -BeFalse
        [object]::ReferenceEquals($state, $nextState) | Should -BeFalse
    }
}

Describe 'Get-EpicStateSuiteState memo (issue #1307)' {
    It 'SS-SAME-READER computes the state once for one reader and path' {
        # Arrange
        $record = [System.Collections.Generic.List[string]]::new()
        $reader = Get-CountingReader -File $script:File -Record $record

        # Act
        $first = Get-EpicStateSuiteState -RepoRoot '/synthetic-worktrees/fixture' -RelativePath $script:SuitePath -ReadSource $reader
        $second = Get-EpicStateSuiteState -RepoRoot '/synthetic-worktrees/fixture' -RelativePath $script:SuitePath -ReadSource $reader

        # Assert
        [object]::ReferenceEquals($first, $second) | Should -BeTrue
        @($record | Where-Object { $_ -ceq $script:SuitePath }).Count | Should -Be 1
        @($first.Requirement | ForEach-Object { $_.Seam }) | Should -Be @('Get-FixtureCheckpointContent')
    }

    It 'SS-OTHER-READER computes a state for another reader instance' {
        # Arrange: the second reader returns another hook, which holds no seam.
        $firstReader = Get-CountingReader -File $script:File -Record ([System.Collections.Generic.List[string]]::new())
        $otherFile = $script:File.Clone()
        $otherFile['.claude/hooks/a.ps1'] = "function Get-Thing { return 1 }`n"
        $secondReader = Get-CountingReader -File $otherFile -Record ([System.Collections.Generic.List[string]]::new())

        # Act
        $first = Get-EpicStateSuiteState -RepoRoot '/synthetic-worktrees/fixture' -RelativePath $script:SuitePath -ReadSource $firstReader
        $second = Get-EpicStateSuiteState -RepoRoot '/synthetic-worktrees/fixture' -RelativePath $script:SuitePath -ReadSource $secondReader

        # Assert
        @($first.Requirement).Count | Should -Be 1
        @($second.Requirement).Count | Should -Be 0
    }

    It 'SS-OTHER-PATH computes a state for another path of the same reader' {
        # Arrange
        $reader = Get-CountingReader -File $script:File -Record ([System.Collections.Generic.List[string]]::new())

        # Act
        $first = Get-EpicStateSuiteState -RepoRoot '/synthetic-worktrees/fixture' -RelativePath $script:SuitePath -ReadSource $reader
        $other = Get-EpicStateSuiteState -RepoRoot '/synthetic-worktrees/fixture' -RelativePath $script:OtherPath -ReadSource $reader
        $missing = Get-EpicStateSuiteState -RepoRoot '/synthetic-worktrees/fixture' -RelativePath 'tests/scripts/fixture/Missing.Tests.ps1' -ReadSource $reader

        # Assert
        [object]::ReferenceEquals($first, $other) | Should -BeFalse
        $missing.Error | Should -BeExactly 'tests/scripts/fixture/Missing.Tests.ps1: suite file not found'
    }
}
