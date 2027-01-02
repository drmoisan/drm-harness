#Requires -Version 7.0
<#
.SYNOPSIS
    Child-process test of .claude/lib/hook-dispatch/HookDispatchRunner.psm1 (issue #1159).

.DESCRIPTION
    Runs the committed fixture hook tests/fixtures/dev-tools/hook-process-cost/stdin-exit-hook.ps1
    through the default child-process seam, so it starts one pwsh process. The name places it in the
    integration lane (issue #1307): the local test launcher refuses it and the CI job
    'poshqc / PowerShell QC integration lane' runs it. The seam-driven cases are in
    HookDispatchRunner.Tests.ps1. No test writes a file.
#>

BeforeAll {
    $libRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../../../../.claude/lib/hook-dispatch')).ProviderPath
    $script:FixtureHook = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../../../fixtures/dev-tools/hook-process-cost/stdin-exit-hook.ps1')).ProviderPath
    Import-Module -Name (Join-Path $libRoot 'HookDispatchRunner.psm1') -Force
}

AfterAll {
    Remove-Module -Name HookDispatchRunner, HookDispatch -Force -ErrorAction SilentlyContinue
}

Describe 'Invoke-HookDispatchRunner (per-process)' {
    It 'starts pwsh -NoProfile -File with the payload on stdin through the default process seam' -Tag 'Integration' {
        $result = Invoke-HookDispatchChildProcess -Path $script:FixtureHook -PayloadText '{"note":"deny"}'
        $result.ExitCode | Should -Be 2
        $result.Stdout.Trim() | Should -Be '15'
    }
}
