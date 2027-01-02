Set-StrictMode -Version Latest

# Unit tests for the Invoke-PoshQCTest lane-run parameters -IncludeTestFileSuffix and -LaneFileListPath
# (issue #1307). Every seam is injected, so no workspace file is read, and no file is written.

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

    $script:TestPaths = @(
        '/lane-root/tests/a.Tests.ps1'
        '/lane-root/tests/b.Integration.Tests.ps1'
        '/lane-root/tests/c.Tests.ps1'
        '/lane-root/tests/d-integration.Tests.ps1'
    )
    $script:Suffixes = @('.golden.tests.ps1', 'integration.tests.ps1')

    # Returns the splat of every Invoke-PoshQCTest seam; InvokePester and WriteShardFileList record what they
    # receive in the supplied capture table. Coverage is enabled with a population of one file.
    function Get-LaneRunSeam {
        param([hashtable] $Capture, [object[]] $Enumerated = $script:TestPaths)
        $captureTable = $Capture
        $enumeratedItems = $Enumerated
        return @{
            Root                      = '/lane-root'
            SettingsPath              = '/lane-settings.psd1'
            EnsureModule              = { }
            TestPathExists            = { $true }
            LoadSettings              = { @{ Run = @{ Path = @('tests') } } }
            BuildConfiguration        = {
                param($Table)
                [pscustomobject]@{
                    Run          = @{ Path = @{ Value = $Table.Run.Path }; ExcludePath = @{ Value = @() }; PassThru = $true }
                    Filter       = @{ ExcludeTag = @{ Value = @() } }
                    TestResult   = @{ Enabled = @{ Value = $false }; OutputPath = @{ Value = $null } }
                    CodeCoverage = @{ Enabled = $true; Path = @{ Value = @() }; OutputPath = @{ Value = $null } }
                    Output       = @{ Verbosity = 'Normal' }
                }
            }
            ExpandRunPaths            = { param($Config) $Config }
            EnsureResultPath          = { param($Config) $Config }
            ExpandCoveragePaths       = { param($Config) $Config }
            ResolveScanConfig         = { @() }
            ResolveScanFolders        = { @() }
            EnumerateTests            = { $enumeratedItems }.GetNewClosure()
            InvokePester              = { param($Config) $captureTable['RunPath'] = $Config.Run.Path; $captureTable['Coverage'] = $Config.CodeCoverage; $null }.GetNewClosure()
            CopyCoverage              = { }
            ResolveCoveragePopulation = { [pscustomobject]@{ Source = 'config'; Paths = @('/lane-root/scripts/a.ps1') } }
            Logger                    = { }
            WriteShardFileList        = { param([string] $Path, [string] $Json) $captureTable['ListPath'] = $Path; $captureTable['ListJson'] = $Json }.GetNewClosure()
        }
    }
}

Describe 'Invoke-PoshQCTest lane inclusion (issue #1307)' {
    It 'TLI01-RUNS-LANE-FILES sets Run.Path to the files with a lane suffix' {
        # Arrange
        $capture = @{}
        $seams = Get-LaneRunSeam -Capture $capture

        # Act
        Invoke-PoshQCTest @seams -IncludeTestFileSuffix $script:Suffixes

        # Assert
        ($capture['RunPath'] -join ',') | Should -BeExactly '/lane-root/tests/b.Integration.Tests.ps1,/lane-root/tests/d-integration.Tests.ps1'
        $capture.ContainsKey('ListJson') | Should -BeFalse -Because 'no manifest path was given'
    }

    It 'TLI02-COVERAGE-AND-MANIFEST keeps coverage on and writes the lane manifest' {
        # Arrange
        $capture = @{}
        $seams = Get-LaneRunSeam -Capture $capture -Enumerated @($script:TestPaths | ForEach-Object { [pscustomobject]@{ FullName = $_ } })

        # Act
        Invoke-PoshQCTest @seams -IncludeTestFileSuffix $script:Suffixes -LaneFileListPath 'artifacts/pester/lane-files.json'

        # Assert
        $capture['Coverage'].Enabled | Should -BeTrue
        ($capture['Coverage'].Path -join ',') | Should -BeExactly '/lane-root/scripts/a.ps1'
        $capture['ListPath'] | Should -BeExactly 'artifacts/pester/lane-files.json'
        $manifest = $capture['ListJson'] | ConvertFrom-Json
        ($manifest.all -join ',') | Should -BeExactly 'tests/a.Tests.ps1,tests/b.Integration.Tests.ps1,tests/c.Tests.ps1,tests/d-integration.Tests.ps1'
        ($manifest.selected -join ',') | Should -BeExactly 'tests/b.Integration.Tests.ps1,tests/d-integration.Tests.ps1'
    }

    It 'TLI03-NO-LANE-FILE fails before Pester runs for <Case>' -ForEach @(
        @{ Case = 'files without a lane suffix'; Files = @('/lane-root/tests/a.Tests.ps1') }
        @{ Case = 'no enumerated file'; Files = @() }
    ) {
        # Arrange
        $capture = @{}
        $seams = Get-LaneRunSeam -Capture $capture -Enumerated $Files

        # Act and assert
        { Invoke-PoshQCTest @seams -IncludeTestFileSuffix $script:Suffixes -LaneFileListPath 'lane-files.json' } | Should -Throw 'No test file name ends with a lane suffix*'
        $capture.Count | Should -Be 0 -Because 'neither Pester nor the manifest writer was called'
    }

    It 'TLI04-MANIFEST-NEEDS-SUFFIX rejects a manifest path without a lane suffix' {
        # Arrange
        $capture = @{}
        $seams = Get-LaneRunSeam -Capture $capture

        # Act and assert
        { Invoke-PoshQCTest @seams -LaneFileListPath 'lane-files.json' } | Should -Throw 'LaneFileListPath requires IncludeTestFileSuffix.'
        $capture.Count | Should -Be 0
    }

    It 'TLI05-SHARDS-AND-LANE-COMPLETE divides the files between the shards and the lane, and detects shards that run the lane files' {
        # Arrange: the parameters that Initialize-PoshQCParallelCoverage gives for one outer shard.
        $files = @($script:TestPaths | ForEach-Object { [pscustomobject]@{ FullName = $_ } })
        $getShard = {
            param([string[]] $Suffix)
            foreach ($index in 1, 2) {
                $capture = @{}
                $seams = Get-LaneRunSeam -Capture $capture -Enumerated $files
                Invoke-PoshQCTest @seams -ShardIndex $index -ShardCount 2 -ShardFileListPath 'coverage-points.tsv' -CoverageOutputPath 'artifacts/pester/powershell-coverage.xml' -DisableKoverageCopy -ExcludeTestFileSuffix $Suffix
                $capture['ListJson'] | ConvertFrom-Json
            }
        }
        $laneCapture = @{}
        $laneSeams = Get-LaneRunSeam -Capture $laneCapture -Enumerated $files

        # Act
        $shard = @(& $getShard $script:Suffixes)
        $shardWithLaneFile = @(& $getShard @())
        Invoke-PoshQCTest @laneSeams -IncludeTestFileSuffix $script:Suffixes -LaneFileListPath 'lane-files.json'
        $lane = $laneCapture['ListJson'] | ConvertFrom-Json

        # Assert
        $shard.Count | Should -Be 2
        foreach ($manifest in $shard) {
            (@($manifest.all) -join ',') | Should -BeExactly 'tests/a.Tests.ps1,tests/c.Tests.ps1'
            @($manifest.selected).Count | Should -Be 1
            @($lane.selected) | Should -Not -Contain @($manifest.selected)[0]
        }
        Test-PoshQCLaneCompleteness -ShardManifest $shard -LaneManifest $lane | Should -BeTrue
        { Test-PoshQCLaneCompleteness -ShardManifest $shardWithLaneFile -LaneManifest $lane } | Should -Throw '*is selected more than once across the unit shards and the integration lane.'
    }
}
