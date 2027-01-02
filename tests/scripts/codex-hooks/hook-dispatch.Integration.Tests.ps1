#Requires -Version 7.0
<#
.SYNOPSIS
    Child-process test of the Codex dispatcher helpers in .codex/hooks/hook-dispatch.ps1 (issue #1159).

.DESCRIPTION
    Runs the committed fixture tests/fixtures/dev-tools/hook-process-cost/stdin-exit-hook.ps1 through
    the default child-process seam, so it starts one pwsh process. The name places it in the
    integration lane (issue #1307): the local test launcher refuses it, and the CI jobs
    'poshqc / PowerShell QC integration lane' and 'poshqc / PowerShell hook suites (Linux)' run it.
    The seam-driven cases are in hook-dispatch.Tests.ps1. No file is written.
#>

BeforeAll {
    . (Join-Path $PSScriptRoot '../../../.codex/hooks/hook-dispatch.ps1')
    $script:FixtureHook = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../../fixtures/dev-tools/hook-process-cost/stdin-exit-hook.ps1')).ProviderPath
}

Describe 'Invoke-CodexHookDispatchRunner' {
    It 'starts pwsh -NoProfile -File with the payload on stdin through the default process seam' -Tag 'Integration' {
        $result = Invoke-CodexHookDispatchChildProcess -Path $script:FixtureHook -PayloadText 'x'
        $result.ExitCode | Should -Be 0
        $result.Stdout.Trim() | Should -Be '1'
    }
}
