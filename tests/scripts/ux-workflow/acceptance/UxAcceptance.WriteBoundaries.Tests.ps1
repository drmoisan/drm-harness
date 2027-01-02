#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Acceptance scenarios UX-05 and UX-06 of the gated UX workflow (issue #1330).

.DESCRIPTION
    The write-boundary hook of each runtime runs in process on file-tool and plain Bash payloads.
    Every approval, receipt, and Penpot response is a fixture, and every write goes to memory.
#>

BeforeDiscovery {
    $script:Runtime = 'claude', 'codex'
}

BeforeAll {
    . (Join-Path $PSScriptRoot 'UxAcceptanceFixture.ps1')

    function Get-FixtureDecision {
        # Returns the reason code of a denial, or silent when the hook emitted nothing.
        param([string] $Runtime, [string] $Through, [string] $Tool, [string] $Target)
        $result = Invoke-UxAcceptanceBoundary -Runtime $Runtime -Tool $Tool -Target $Target -Run (Get-UxAcceptanceRun -Through $Through)
        if ($result.Silent) { return 'silent' }
        $prefix = 'UX_WRITE_BOUNDARY_BLOCKED: '
        $result.Reason.StartsWith($prefix, [System.StringComparison]::Ordinal) | Should -BeTrue -Because "a denial starts with the prefix: $($result.Reason)"
        return $result.Reason.Substring($prefix.Length).Split(':')[0]
    }
}

AfterAll { Restore-UxAcceptanceModule }

Describe 'UX acceptance: write boundaries on <_>' -ForEach $script:Runtime {
    It 'UX-05 write boundary denies production writes before G4 (fixture)' {
        # Arrange
        $production = @(
            @{ Tool = 'File'; Target = 'src/main/index.ts' }
            @{ Tool = 'File'; Target = 'src/renderer/ImportPanel.tsx' }
            @{ Tool = 'File'; Target = 'sidecar/server.ts' }
            @{ Tool = 'Bash'; Target = 'cp docs/fixture.ts src/main/index.ts' }
        )

        # Act and assert
        foreach ($call in $production) {
            foreach ($gate in '', 'G1', 'G2', 'G3') { Get-FixtureDecision -Runtime $_ -Through $gate @call | Should -BeExactly 'UX_BOUNDARY_PRODUCTION_BEFORE_G4' -Because "$($call.Target) is written after '$gate'" }
            Get-FixtureDecision -Runtime $_ -Through 'G4' @call | Should -BeExactly 'silent' -Because "G4 permits $($call.Target)"
        }
    }

    It 'UX-05 write boundary denies a preview before G3 and permits it afterward (fixture)' {
        foreach ($call in @{ Tool = 'File'; Target = 'mocks/import-mocks.ts' }, @{ Tool = 'Bash'; Target = 'cp docs/fixture.ts previews/fixture.ts' }) {
            Get-FixtureDecision -Runtime $_ -Through 'G2' @call | Should -BeExactly 'UX_BOUNDARY_PREVIEW_BEFORE_G3' -Because $call.Target
            Get-FixtureDecision -Runtime $_ -Through 'G3' @call | Should -BeExactly 'silent' -Because $call.Target
        }
    }

    It 'UX-06 preview expansion is routed to approval (fixture)' {
        # Arrange: G3 permits preview work, and the preview is then moved into production files.
        $run = Get-UxAcceptanceRun -Through 'G3'
        $target = 'src/renderer/ImportPanel.tsx'

        # Act
        $preview = Invoke-UxAcceptanceBoundary -Runtime $_ -Tool 'File' -Target 'previews/import-panel.tsx' -Run $run
        $expansion = Invoke-UxAcceptanceBoundary -Runtime $_ -Tool 'Bash' -Target "cp previews/import-panel.tsx $target" -Run $run
        Add-UxAcceptanceApproval -Run $run -Gate 'G4'
        $approved = Invoke-UxAcceptanceBoundary -Runtime $_ -Tool 'Bash' -Target "cp previews/import-panel.tsx $target" -Run $run

        # Assert: the reason names the target and the gate that permits it.
        $preview.Silent | Should -BeTrue -Because $preview.Reason
        $expansion.Reason.StartsWith('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_PRODUCTION_BEFORE_G4: ', [System.StringComparison]::Ordinal) | Should -BeTrue -Because $expansion.Reason
        $expansion.Reason.Contains($target) | Should -BeTrue
        $expansion.Reason | Should -MatchExactly 'before gate G4 is approved'
        $approved.Silent | Should -BeTrue -Because $approved.Reason
    }
}

Describe 'UX acceptance: shipped application profiles' {
    It 'V-8 neither profile lists a dev potential or ux path' {
        # Act
        $profileFile = @(Get-ChildItem -LiteralPath (Join-Path $script:AcceptanceRepoRoot '.claude/lib/ux-workflow/profiles') -Filter '*.json')
        $pattern = foreach ($item in $profileFile) {
            $content = ConvertFrom-Json -AsHashtable -InputObject ([System.IO.File]::ReadAllText($item.FullName))
            $content.production_paths + $content.preview_paths
        }

        # Assert: the writer and the run records stay writable under each profile.
        @($profileFile.Name | Sort-Object) | Should -BeExactly @('electron-react-sidecar.json', 'web-react.json')
        $pattern.Count | Should -BeGreaterThan 0
        @($pattern | Where-Object { $_ -match '^(\*|\.dev(/|$))' }) | Should -BeNullOrEmpty
    }
}
