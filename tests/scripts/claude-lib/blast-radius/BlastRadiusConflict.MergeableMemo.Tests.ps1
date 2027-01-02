#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Verdict memo tests of Test-MergeablePath in .claude/lib/blast-radius/BlastRadiusConflict.psm1 (issue #1307).

.DESCRIPTION
    Proves that each distinct combination of pattern list and entry is evaluated once per module
    instance, that different lists and case variants never share a verdict, and that a -Force import
    starts with an empty memo. Evaluation is observed through a module-scoped mock of
    Test-MandateRead. All values are in memory; no file is written.
#>

BeforeAll {
    $script:ModulePath = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/blast-radius/BlastRadiusConflict.psm1").Path
    Import-Module -Name $script:ModulePath -Force -ErrorAction Stop
}

AfterAll {
    Remove-Module -Name BlastRadiusConflict -Force -ErrorAction SilentlyContinue
}

Describe 'Test-MergeablePath verdict memo (issue #1307)' {
    It 'MPM-SECOND-CALL evaluates equal content once for a <Verdict> verdict' -ForEach @(@{ Verdict = $true }, @{ Verdict = $false }) {
        # Arrange: a new array on every call, so a hit can come only from equal content.
        $result = $Verdict
        Mock -CommandName Test-MandateRead -ModuleName BlastRadiusConflict -MockWith { return $result }.GetNewClosure()
        $entry = "src/second-call-$Verdict.txt"

        # Act
        $first = Test-MergeablePath -Entry $entry -MergeablePath @('docs/a.md', 'docs/b.md')
        $second = Test-MergeablePath -Entry $entry -MergeablePath @('docs/a.md', 'docs/b.md')

        # Assert
        $first | Should -Be $Verdict
        $second | Should -Be $Verdict
        Should -Invoke -CommandName Test-MandateRead -ModuleName BlastRadiusConflict -Times 1 -Exactly
    }

    It 'MPM-JOINED-EQUAL keeps a two-entry list and its text joined with <Name> distinct' -ForEach @(
        @{ Name = 'nothing'; Separator = '' }
        @{ Name = 'a line feed'; Separator = "`n" }
        @{ Name = 'U+0000'; Separator = "$([char]0)" }
        @{ Name = 'a colon'; Separator = ':' }
        @{ Name = 'a length prefix'; Separator = '1:' }
    ) {
        # Act: the two-entry list holds the entry, and the joined single entry does not.
        $list = Test-MergeablePath -Entry 'a' -MergeablePath @('a', 'b')
        $joined = Test-MergeablePath -Entry 'a' -MergeablePath @("a${Separator}b")
        $listAgain = Test-MergeablePath -Entry 'a' -MergeablePath @('a', 'b')

        # Assert
        $list | Should -BeTrue
        $joined | Should -BeFalse
        $listAgain | Should -BeTrue
    }

    It 'MPM-EMPTY-LIST keeps an empty list and a list that holds an empty string distinct' {
        # Act
        $empty = Test-MergeablePath -Entry '' -MergeablePath @()
        $blank = Test-MergeablePath -Entry '' -MergeablePath @('')
        $emptyAgain = Test-MergeablePath -Entry '' -MergeablePath @()

        # Assert
        $empty | Should -BeFalse
        $blank | Should -BeTrue
        $emptyAgain | Should -BeFalse
    }

    It 'MPM-CASE keeps case variants of the entry and of a pattern distinct' {
        # Act
        $same = Test-MergeablePath -Entry 'src/App.cs' -MergeablePath @('src/App.cs')
        $entryVariant = Test-MergeablePath -Entry 'src/app.cs' -MergeablePath @('src/App.cs')
        $patternVariant = Test-MergeablePath -Entry 'src/App.cs' -MergeablePath @('src/app.cs')

        # Assert
        $same | Should -BeTrue
        $entryVariant | Should -BeFalse
        $patternVariant | Should -BeFalse
    }
}

Describe 'BlastRadiusConflict memo lifetime (issue #1307)' {
    It 'MPM-FORCE-RESET starts with an empty memo after a -Force import' {
        # Arrange: the first module instance evaluates the entry, and a new instance is then imported.
        $null = Test-MergeablePath -Entry 'src/reset.txt' -MergeablePath @('docs/a.md')
        Import-Module -Name $script:ModulePath -Force -ErrorAction Stop
        Mock -CommandName Test-MandateRead -ModuleName BlastRadiusConflict -MockWith { return $true }

        # Act
        $verdict = Test-MergeablePath -Entry 'src/reset.txt' -MergeablePath @('docs/a.md')

        # Assert
        $verdict | Should -BeTrue
        Should -Invoke -CommandName Test-MandateRead -ModuleName BlastRadiusConflict -Times 1 -Exactly
    }
}
