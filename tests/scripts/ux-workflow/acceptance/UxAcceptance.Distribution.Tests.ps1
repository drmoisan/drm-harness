#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Acceptance scenario UX-16 of the gated UX workflow: workflows that do not use it (issue #1330).

.DESCRIPTION
    The Codex-only installation is tested in codex-only-ux-install.test.ts.
    Every approval, receipt, and Penpot response is a fixture, and every write goes to memory.
#>

BeforeDiscovery {
    $script:Runtime = 'claude', 'codex'
}

BeforeAll {
    . (Join-Path $PSScriptRoot 'UxAcceptanceFixture.ps1')
}

AfterAll { Restore-UxAcceptanceModule }

Describe 'UX acceptance: workflows without a UX run' {
    It 'UX-16 <_> approval hook emits nothing for a non-UX fixture prompt' -ForEach $script:Runtime {
        foreach ($run in $null, (Get-UxAcceptanceRun)) {
            # Arrange
            $store = @{}

            # Act
            $result = Invoke-UxAcceptanceCapture -Runtime $_ -Payload (Get-UxAcceptancePromptPayload -Runtime $_ -Command 'orchestrate' -Argument '1330') -Run $run -Store $store -At '2026-12-31T08:00:00Z'

            # Assert
            $result.ExitCode | Should -Be 0
            $result.Output | Should -BeNullOrEmpty
            $store.Count | Should -Be 0
        }
    }

    It 'UX-16 write-boundary hook emits no decision without fixture state on <_>' -ForEach $script:Runtime {
        foreach ($call in @{ Tool = 'File'; Target = 'src/main/index.ts' }, @{ Tool = 'File'; Target = 'previews/fixture.tsx' }, @{ Tool = 'Bash'; Target = 'cp docs/fixture.ts src/main/index.ts' }) {
            $result = Invoke-UxAcceptanceBoundary -Runtime $_ @call -Run $null

            $result.Silent | Should -BeTrue -Because "$($call.Target) is written without a UX run: $($result.Reason)"
        }
    }
}
