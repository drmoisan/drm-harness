Set-StrictMode -Version Latest

# Unit tests for Initialize-PoshQCParallelTestRegistry in scripts/powershell/PoshQC/PoshQC.ParallelCoverage.psm1
# (issue #1370). The platform and the registry access are injected, so the tests run on every system and change no key.

BeforeAll {
    # Module-collision guard: keep exactly one PoshQC instance, loaded from the repo-root module.
    $modulePath = Join-Path $PSScriptRoot '../../../../scripts/powershell/PoshQC/PoshQC.psm1'
    $resolvedModulePath = (Resolve-Path -Path $modulePath).Path
    foreach ($module in Get-Module -Name PoshQC) {
        $loadedPath = if ($module.Path) { (Resolve-Path -Path $module.Path).Path } else { $null }
        if ($loadedPath -ne $resolvedModulePath) {
            Remove-Module -ModuleInfo $module -Force
        }
    }

    Import-Module -Name $resolvedModulePath -Force

    # Runs the function with a fake registry and returns its calls and its error text. A non-empty OpenError makes the
    # call fail.
    $script:Run = {
        param([bool] $OnWindows, [string] $OpenError)
        $calls = New-Object 'System.Collections.Generic.List[string]'
        $failure = $OpenError
        $key = [pscustomobject]@{}
        $key | Add-Member -MemberType ScriptMethod -Name Dispose -Value { $calls.Add('dispose') }.GetNewClosure()
        $seams = @{
            OnWindows = $OnWindows
            OpenKey   = { param([string] $SubKey) $calls.Add("open $SubKey"); if ($failure) { throw $failure }; $key }.GetNewClosure()
        }
        $errorText = InModuleScope PoshQC -Parameters @{ Seams = $seams } {
            param($Seams)
            try { Initialize-PoshQCParallelTestRegistry @Seams } catch { $_.Exception.Message }
        }
        [pscustomobject]@{ Calls = $calls -join '|'; Error = "$errorText" }
    }
}

Describe 'Initialize-PoshQCParallelTestRegistry (issue #1370)' {
    It 'TR01-CREATED opens or creates the key of Pester once on Windows and disposes it' {
        $result = & $script:Run $true ''
        $result.Calls | Should -BeExactly 'open Software\Pester|dispose'
        $result.Error | Should -BeExactly ''
    }

    It 'TR02-ERROR throws the error of the registry call' {
        $result = & $script:Run $true 'Requested registry access is not allowed.'
        $result.Calls | Should -BeExactly 'open Software\Pester'
        $result.Error | Should -BeExactly 'Requested registry access is not allowed.'
    }

    It 'TR03-OTHER-SYSTEM does not touch the registry outside Windows' {
        $result = & $script:Run $false ''
        $result.Calls | Should -BeExactly ''
        $result.Error | Should -BeExactly ''
    }

    It 'TR04-DEFAULT-SEAM uses CreateSubKey and no command, so a mock of Test-Path or New-Item has no effect' {
        $definition = InModuleScope PoshQC { (Get-Command -Name Initialize-PoshQCParallelTestRegistry).ScriptBlock.Ast }
        $methods = @($definition.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.InvokeMemberExpressionAst] }, $true).Member.Value)
        $commands = @($definition.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.CommandAst] }, $true) | ForEach-Object { $_.GetCommandName() } | Where-Object { $_ })
        $methods | Should -Contain 'CreateSubKey'
        $commands | Should -BeNullOrEmpty
    }
}
