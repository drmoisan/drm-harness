#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Label and content tests of the synthetic Penpot fixtures (issue #1329).

.DESCRIPTION
    Each file of tests/fixtures/ux-penpot is one observation, as an agent writes it after a Penpot
    tool call, with an optional journal list. The files are read only.
#>

BeforeDiscovery {
    $script:FixtureName = @(
        'configured-unauthenticated', 'concurrent-write', 'connected', 'digest-mismatch', 'disconnected-no-session', 'export-absent', 'export-empty'
        'fallback-absent', 'fallback-full-match', 'fallback-no-match', 'fallback-partial-match', 'fallback-unreadable', 'fixture-guard'
        'interrupted-write-with-marker', 'interrupted-write-without-marker', 'not-configured', 'scope-mismatch', 'tab-suspended'
        'unknown-error', 'unsupported-operation', 'unverified'
    )
}

Describe 'Penpot fixtures' {
    BeforeAll {
        $script:Folder = (Resolve-Path "$PSScriptRoot/../../../fixtures/ux-penpot").Path
    }

    It 'holds exactly the listed files' -ForEach @{ Expected = $script:FixtureName } {
        $actual = @(Get-ChildItem -LiteralPath $script:Folder -File | ForEach-Object { $_.Name } | Sort-Object)
        $actual | Should -BeExactly @($Expected | ForEach-Object { "$_.json" } | Sort-Object)
    }

    It 'labels <_> as a fixture' -ForEach $script:FixtureName {
        # Act
        $text = Get-Content -LiteralPath (Join-Path $script:Folder "$_.json") -Raw
        $fixture = ConvertFrom-Json -InputObject $text -AsHashtable

        # Assert
        $fixture.fixture | Should -BeTrue
        $fixture.label | Should -BeExactly 'FIXTURE: synthetic Penpot MCP response; not a live result'
        $text | Should -Not -Match 'userToken'
        foreach ($name in 'session_id', 'file_id', 'page_id', 'board_id') { $fixture[$name] | Should -Match '^(fixture-|\z)' }
        if ($fixture.ContainsKey('journal')) { @($fixture.journal.source | Select-Object -Unique) | Should -BeExactly @('fixture') }
    }
}
