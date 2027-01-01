Set-StrictMode -Version Latest

# Unit tests for the coverage switch and the traced run of Invoke-PoshQCTest in
# scripts/powershell/PoshQC/PoshQC.Testing.psm1 (issue #1364). Every seam is injected, so no test runs Pester, parses
# the coverage population, or writes a file.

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

    # Returns a recording state and the seams of one Invoke-PoshQCTest call over one test file. The coverage population
    # carries an exemption, so a run with coverage also writes the vendored report.
    $script:NewRun = {
        $state = @{ Enabled = $null; Calls = New-Object 'System.Collections.Generic.List[string]' }
        $seams = @{
            Root                        = $PSScriptRoot
            EnsureModule                = { param($Name, $ErrorMessage, $MinimumVersion, $MaximumVersion) $null = $Name, $ErrorMessage, $MinimumVersion, $MaximumVersion }
            LoadSettings                = { param([string] $Path) $null = $Path; @{ CodeCoverage = @{ Enabled = $true; OutputPath = 'coverage.xml' } } }
            ResolveScanConfig           = { param([string] $RootPath) $null = $RootPath; @() }
            ExpandCoveragePaths         = { param($Config, [string] $RootPath) $null = $RootPath; $Config }
            EnsureResultPath            = { param($Config, [string] $RootPath) $null = $RootPath; $Config }
            EnumerateTests              = { param([string[]] $Paths, [string[]] $Excluded, [scriptblock] $TestPathFn) $null = $Paths, $Excluded, $TestPathFn; @('a.Tests.ps1') }
            ResolveCoveragePopulation   = { $state.Calls.Add('population'); [pscustomobject]@{ Source = 'config'; Paths = @('a.ps1'); Exemptions = @('exempt') } }.GetNewClosure()
            WriteVendoredCoverageReport = { $state.Calls.Add('vendored report') }.GetNewClosure()
            CopyCoverage                = { $state.Calls.Add('koverage copy') }.GetNewClosure()
            InvokePester                = { param($Config) $state.Enabled = $Config.CodeCoverage.Enabled.Value; $state.Calls.Add('pester') }.GetNewClosure()
            Logger                      = { param([string] $Message) $null = $Message }
        }
        [pscustomobject]@{ State = $state; Seams = $seams }
    }
}

Describe 'Invoke-PoshQCTest coverage switch (issue #1364)' {
    It 'TD01-DEFAULT-ON collects coverage when no new parameter is given' {
        $run = & $script:NewRun
        $seams = $run.Seams
        Invoke-PoshQCTest @seams
        $run.State.Enabled | Should -BeTrue
        ($run.State.Calls -join ',') | Should -BeExactly 'population,vendored report,pester,koverage copy'
    }

    It 'TD02-DISABLED runs Pester without coverage, population, vendored report, or Koverage copy' {
        $run = & $script:NewRun
        $seams = $run.Seams
        Invoke-PoshQCTest @seams -DisableCoverage
        $run.State.Enabled | Should -BeFalse
        ($run.State.Calls -join ',') | Should -BeExactly 'pester'
    }

    It 'TD03-TRACED-CALL runs Pester inside the prepared trace, with its own coverage off' {
        $run = & $script:NewRun
        $outcome = InModuleScope PoshQC -Parameters @{ Seams = $run.Seams } {
            param($Seams)
            Mock -CommandName Invoke-PoshQCTracedPester -MockWith { & $InvokePester $Config }
            Invoke-PoshQCTest @Seams -CoveragePointPath 'points.tsv' -CoverageHitPath 'hits.tsv'
            Should -Invoke -CommandName Invoke-PoshQCTracedPester -Times 1 -Exactly -ParameterFilter { $PointPath -eq 'points.tsv' -and $HitPath -eq 'hits.tsv' }
        }
        $outcome | Should -BeNullOrEmpty
        $run.State.Enabled | Should -BeFalse -Because 'two tracers would measure the same run'
        ($run.State.Calls -join ',') | Should -BeExactly 'pester'
    }

    It 'TD04-PARAMETER-PAIR rejects <Name> without the other trace parameter' -ForEach @(
        @{ Name = 'CoveragePointPath' }
        @{ Name = 'CoverageHitPath' }
    ) {
        $run = & $script:NewRun
        $seams = $run.Seams
        $seams[$Name] = 'file.tsv'
        { Invoke-PoshQCTest @seams } | Should -Throw '*must be used together*'
        $run.State.Calls.Count | Should -Be 0
    }
}
