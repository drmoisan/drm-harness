#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Acceptance scenario UX-14 and the handoff side of UX-05 of the gated UX workflow (issue #1330).

.DESCRIPTION
    The handoff command line runs in process through its seams over the synthetic fixture application.
    Every approval, receipt, and Penpot response is a fixture, and every write goes to memory.
#>

BeforeAll {
    . (Join-Path $PSScriptRoot 'UxAcceptanceFixture.ps1')
    $script:GoldenPath = Join-Path $script:AcceptanceFixtureRoot 'expected/ux-sample-slice-1.md'
}

AfterAll { Restore-UxAcceptanceModule }

Describe 'UX acceptance: engineering handoff' {
    It 'UX-14 handoff output equals the golden fixture entry' {
        # Act
        $result = Invoke-UxAcceptanceHandoff -Run (Get-UxAcceptanceRun)

        # Assert: the text comparison comes first, because its message shows the difference.
        $result.ErrorText | Should -BeExactly ''
        $result.ExitCode | Should -Be 0
        $result.Output | Should -BeExactly "Created: $($script:HandoffEntryPath)`n"
        [System.Text.Encoding]::UTF8.GetString($result.EntryByte) | Should -BeExactly ([System.IO.File]::ReadAllText($script:GoldenPath))
        [System.Convert]::ToHexString($result.EntryByte) | Should -BeExactly ([System.Convert]::ToHexString([System.IO.File]::ReadAllBytes($script:GoldenPath)))
    }

    It 'UX-14 handoff rerun over the fixture reports Unchanged' {
        # Arrange
        $run = Get-UxAcceptanceRun
        $first = Invoke-UxAcceptanceHandoff -Run $run
        $written = $first.Io.Log.WriteText.Count

        # Act
        $second = Invoke-UxAcceptanceHandoff -Run $run -Io $first.Io

        # Assert
        $second.ExitCode | Should -Be 0
        $second.Output | Should -BeExactly "Unchanged: $($script:HandoffEntryPath)`n"
        $written | Should -Be 2
        $second.Io.Log.WriteText.Count | Should -Be $written
    }

    It 'UX-05 handoff refuses a state without G4 (fixture)' {
        # Act
        $result = Invoke-UxAcceptanceHandoff -Run (Get-UxAcceptanceRun -Through 'G3')

        # Assert
        $result.ExitCode | Should -Be 1
        $result.Output | Should -BeExactly ''
        $result.ErrorText.StartsWith('UX_HANDOFF_REFUSED: G4_NOT_APPROVED: ', [System.StringComparison]::Ordinal) | Should -BeTrue -Because $result.ErrorText
        $result.Io.Log.WriteText.Count | Should -Be 0
    }

    It 'golden fixture entry is ASCII with six section headings' {
        # Act
        $byte = [System.IO.File]::ReadAllBytes($script:GoldenPath)

        # Assert
        $byte.Count | Should -BeGreaterThan 0
        @($byte | Where-Object { $_ -ge 0x80 -or $_ -eq 13 }).Count | Should -Be 0
        @([System.Text.Encoding]::ASCII.GetString($byte).Split("`n") | Where-Object { $_.StartsWith('## ', [System.StringComparison]::Ordinal) }).Count | Should -Be 6
    }
}
