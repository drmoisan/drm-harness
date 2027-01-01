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

    $script:Key = 'Microsoft.PowerShell.Core\Registry::HKEY_CURRENT_USER\Software\Pester'

    # Runs the function with a fake registry and returns its calls and its error text. Present holds the answers of the
    # successive existence checks. A non-empty CreateError makes the creation fail.
    $script:Run = {
        param([bool] $OnWindows, [bool[]] $Present, [string] $CreateError)
        $calls = New-Object 'System.Collections.Generic.List[string]'
        $failure = $CreateError
        $answers = New-Object 'System.Collections.Generic.Queue[bool]' (, $Present)
        $seams = @{
            OnWindows = $OnWindows
            TestKey   = { param([string] $Path) $calls.Add("test $Path"); $answers.Dequeue() }.GetNewClosure()
            NewKey    = { param([string] $Path) $calls.Add("new $Path"); if ($failure) { throw $failure } }.GetNewClosure()
        }
        $errorText = InModuleScope PoshQC -Parameters @{ Seams = $seams } {
            param($Seams)
            try { Initialize-PoshQCParallelTestRegistry @Seams } catch { $_.Exception.Message }
        }
        [pscustomobject]@{ Calls = $calls -join '|'; Error = "$errorText" }
    }
}

Describe 'Initialize-PoshQCParallelTestRegistry (issue #1370)' {
    It 'TR01-CREATED-WHEN-ABSENT creates the key of Pester once on Windows' {
        $result = & $script:Run $true @($false) ''
        $result.Calls | Should -BeExactly "test $script:Key|new $script:Key"
        $result.Error | Should -BeExactly ''
    }

    It 'TR02-PRESENT-LEFT-ALONE creates nothing when the key exists' {
        $result = & $script:Run $true @($true) ''
        $result.Calls | Should -BeExactly "test $script:Key"
        $result.Error | Should -BeExactly ''
    }

    It 'TR03-CREATED-IN-BETWEEN accepts a key that another process created after the check' {
        $result = & $script:Run $true @($false, $true) 'A key in this path already exists.'
        $result.Calls | Should -BeExactly "test $script:Key|new $script:Key|test $script:Key"
        $result.Error | Should -BeExactly ''
    }

    It 'TR04-CREATION-ERROR throws the creation error when the key is still absent' {
        $result = & $script:Run $true @($false, $false) 'Requested registry access is not allowed.'
        $result.Error | Should -BeExactly 'Requested registry access is not allowed.'
    }

    It 'TR05-OTHER-SYSTEM neither checks nor creates the key outside Windows' {
        $result = & $script:Run $false @($false) ''
        $result.Calls | Should -BeExactly ''
        $result.Error | Should -BeExactly ''
    }

    It 'TR06-NO-FORCE creates the key without -Force, which would delete the content of an existing key' {
        $definition = InModuleScope PoshQC { (Get-Command -Name Initialize-PoshQCParallelTestRegistry).ScriptBlock.Ast }
        $creation = @($definition.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.CommandAst] -and $Node.GetCommandName() -eq 'New-Item' }, $true))
        $creation.Count | Should -Be 1
        $creation[0].Extent.Text | Should -Not -Match '-Force'
    }
}
