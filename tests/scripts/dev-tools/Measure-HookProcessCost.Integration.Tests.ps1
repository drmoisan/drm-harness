# Child-process tests of Invoke-HookCostProcessSet in scripts/dev-tools/Measure-HookProcessCost.ps1
# (issue #1159). The script is dot-sourced, which defines its functions and runs nothing. The cases run
# the committed fixture hook tests/fixtures/dev-tools/hook-process-cost/stdin-exit-hook.ps1. The name
# places the file in the integration lane (issue #1307): the local test launcher refuses it and the CI
# job 'poshqc / PowerShell QC integration lane' runs it. The seam-driven cases are in
# Measure-HookProcessCost.Tests.ps1; no test writes a file.

BeforeAll {
    $script:RepositoryRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../../..')).ProviderPath
    . (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../../../scripts/dev-tools/Measure-HookProcessCost.ps1')).ProviderPath
}

AfterAll {
    Remove-Module -Name HookProcessCost -Force -ErrorAction SilentlyContinue
}

Describe 'Invoke-HookCostProcessSet' -Tag 'Integration' {
    It 'starts every hook concurrently with the payload on stdin and reports count, CPU, wall and max exit code' {
        $hook = 'tests/fixtures/dev-tools/hook-process-cost/stdin-exit-hook.ps1'
        $allow = [pscustomobject]@{ Hooks = @($hook, $hook); PayloadTemplate = '{"cwd":"{{REPOSITORY_ROOT}}","note":"ok"}' }
        $deny = [pscustomobject]@{ Hooks = @($hook); PayloadTemplate = '{"note":"deny"}' }

        $allowResult = Invoke-HookCostProcessSet -Scenario $allow -RepositoryRoot $script:RepositoryRoot
        $denyResult = Invoke-HookCostProcessSet -Scenario $deny -RepositoryRoot $script:RepositoryRoot

        $allowResult.ProcessCount | Should -Be 2
        $allowResult.ExitCode | Should -Be 0
        $allowResult.CpuSeconds | Should -BeGreaterThan 0
        $allowResult.EndTicks | Should -BeGreaterThan $allowResult.StartTicks
        $denyResult.ProcessCount | Should -Be 1
        $denyResult.ExitCode | Should -Be 2
    }

    It 'returns zero processes for a scenario without hooks' {
        $result = Invoke-HookCostProcessSet -Scenario ([pscustomobject]@{ Hooks = @(); PayloadTemplate = '{}' }) -RepositoryRoot $script:RepositoryRoot

        $result.ProcessCount | Should -Be 0
        $result.CpuSeconds | Should -Be 0
    }
}
