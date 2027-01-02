#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Memo tests of Get-HookScriptEdge and the early return of Get-HookScopedImportFailureHandler
    (issue #1307).

.DESCRIPTION
    Proves that the edges of one pair of source path and script text are computed once, that another
    path or another text has its own edges, that dot-sourcing the helper starts with an empty memo, and
    that the handler search does not read a text without a handler variable. Every text is in memory.
#>

BeforeAll {
    . (Join-Path $PSScriptRoot 'HookDependencyGraph.Helpers.ps1')
    . (Join-Path $PSScriptRoot 'HookImportFailureExemptions.Helpers.ps1')
    $script:SamplePath = '.claude/hooks/sample-gate.ps1'
    $script:SampleText = "Import-Module (Join-Path `$PSScriptRoot '../lib/sample/First.psm1') -Force -ErrorAction Stop`n. (Join-Path `$PSScriptRoot 'sample-helpers.ps1')`n"
}

Describe 'Get-HookScriptEdge memo (issue #1307)' {
    It 'EDGE-SAME computes the edges once for one path and text' {
        # Act
        $first = @(Get-HookScriptEdge -ScriptText $script:SampleText -SourcePath $script:SamplePath)
        $second = @(Get-HookScriptEdge -ScriptText $script:SampleText -SourcePath $script:SamplePath)

        # Assert
        @($first | ForEach-Object { "$($_.Kind) $($_.Target)" }) | Should -Be @('Module .claude/lib/sample/First.psm1', 'DotSource .claude/hooks/sample-helpers.ps1')
        $second.Count | Should -Be 2
        foreach ($index in 0, 1) { [object]::ReferenceEquals($first[$index], $second[$index]) | Should -BeTrue -Because "edge $index comes from the memo" }
    }

    It 'EDGE-OTHER-PATH computes the edges of the same text for another path' {
        # Act
        $null = Get-HookScriptEdge -ScriptText $script:SampleText -SourcePath $script:SamplePath
        $other = @(Get-HookScriptEdge -ScriptText $script:SampleText -SourcePath '.codex/hooks/sample-gate.ps1')

        # Assert
        @($other | ForEach-Object { $_.Target }) | Should -Be @('.codex/lib/sample/First.psm1', '.codex/hooks/sample-helpers.ps1')
    }

    It 'EDGE-OTHER-TEXT computes the edges of another text for the same path' {
        # Act: the second text differs from the first one in case only.
        $null = Get-HookScriptEdge -ScriptText $script:SampleText -SourcePath $script:SamplePath
        $other = @(Get-HookScriptEdge -ScriptText $script:SampleText.Replace('First', 'FIRST') -SourcePath $script:SamplePath)

        # Assert
        $other[0].Target | Should -BeExactly '.claude/lib/sample/FIRST.psm1'
    }

    It 'EDGE-OTHER-TEXT returns no edge for an empty text on every call' {
        foreach ($call in 1..2) {
            @(Get-HookScriptEdge -ScriptText '' -SourcePath $script:SamplePath).Count | Should -Be 0 -Because "call $call reads an empty text"
        }
    }

    It 'EDGE-RESET starts with an empty memo after a dot-source' {
        # Arrange
        $first = @(Get-HookScriptEdge -ScriptText $script:SampleText -SourcePath $script:SamplePath)

        # Act
        . (Join-Path $PSScriptRoot 'HookDependencyGraph.Helpers.ps1')
        $script:HookScriptEdgeMemo.Count | Should -Be 0
        $next = @(Get-HookScriptEdge -ScriptText $script:SampleText -SourcePath $script:SamplePath)

        # Assert
        [object]::ReferenceEquals($first[0], $next[0]) | Should -BeFalse
        $next[0].Target | Should -BeExactly $first[0].Target
    }
}

Describe 'Get-HookScopedImportFailureHandler early return (issue #1307)' {
    It 'HANDLER-NO-TOKEN returns nothing and computes no edge for a text without a handler variable' {
        # Arrange: a try with an import and a catch that records into another variable.
        $text = "try { Import-Module (Join-Path `$PSScriptRoot 'no-token.psm1') } catch { `$script:SampleFailure = 'no-token.psm1' }`n"
        $memoCount = $script:HookScriptEdgeMemo.Count

        # Act
        $handlers = @(Get-HookScopedImportFailureHandler -ScriptText $text -SourcePath $script:SamplePath)

        # Assert
        $handlers.Count | Should -Be 0
        $script:HookScriptEdgeMemo.Count | Should -Be $memoCount
    }

    It 'HANDLER-NO-TOKEN still finds a handler whose variable is written in <Case>' -ForEach @(
        @{ Case = 'the declared case'; Name = '$script:SampleImportFailure' }
        @{ Case = 'another case'; Name = '$Script:sampleimportfailure' }
    ) {
        # Arrange
        $text = "try { Import-Module (Join-Path `$PSScriptRoot 'sample.psm1') } catch { $Name = 'sample.psm1' }`n"

        # Act
        $handlers = @(Get-HookScopedImportFailureHandler -ScriptText $text -SourcePath $script:SamplePath)

        # Assert
        $handlers.Count | Should -Be 1
        $handlers[0].Leaf | Should -BeExactly 'sample.psm1'
    }
}
