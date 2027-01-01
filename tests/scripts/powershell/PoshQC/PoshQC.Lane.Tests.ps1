Set-StrictMode -Version Latest

# Unit tests for PoshQC.Lane.psm1 (issue #1307): the lane file selection, the lane manifest, and the check that
# the unit shards and the lane job together run every test file exactly once.
# Every path and manifest is in memory; no file is read or written.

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

    $script:AllFiles = @('tests/a.Tests.ps1', 'tests/b.Integration.Tests.ps1', 'tests/c.Tests.ps1')

    # Returns two shard manifests over the unit files; Second is the selection of shard 2.
    function Get-LaneFixtureShard {
        param([string[]] $Second = @('tests/c.Tests.ps1'))
        $unit = @('tests/a.Tests.ps1') + $Second
        return @(
            [pscustomobject]@{ shardIndex = 1; shardCount = 2; all = $unit; selected = @('tests/a.Tests.ps1') }
            [pscustomobject]@{ shardIndex = 2; shardCount = 2; all = $unit; selected = $Second }
        )
    }
}

Describe 'Select-PoshQCLaneIncludedTestFile (issue #1307)' {
    It 'LI01-SUFFIX-ONLY returns only the files with a listed suffix in input order, ignoring case' {
        # Arrange
        $files = @('/r/tests/z.INTEGRATION.Tests.ps1', '/r/tests/a.Tests.ps1', '/r/tests/m-integration.tests.ps1', '/r/tests/b.Integration.Helpers.ps1')

        # Act
        $selected = @(Select-PoshQCLaneIncludedTestFile -TestFile $files -IncludeTestFileSuffix @('.golden.tests.ps1', 'integration.tests.ps1'))

        # Assert
        ($selected -join ',') | Should -BeExactly '/r/tests/z.INTEGRATION.Tests.ps1,/r/tests/m-integration.tests.ps1'
    }

    It 'LI02-KEEPS-ITEM returns the enumerated item, and compares the file name, not the folder' {
        # Arrange
        $lane = [pscustomobject]@{ FullName = '/r/tests/b.Integration.Tests.ps1' }
        $unit = [pscustomobject]@{ FullName = '/r/b.Integration.Tests.ps1/a.Tests.ps1' }

        # Act
        $selected = @(Select-PoshQCLaneIncludedTestFile -TestFile @($unit, $lane) -IncludeTestFileSuffix @('.integration.tests.ps1'))

        # Assert
        $selected.Count | Should -Be 1
        [object]::ReferenceEquals($selected[0], $lane) | Should -BeTrue
    }

    It 'LI03-NO-MATCH throws for <Case>' -ForEach @(
        @{ Case = 'files without the suffix'; Files = @('/r/tests/a.Tests.ps1'); Count = 1 }
        @{ Case = 'no file'; Files = @(); Count = 0 }
    ) {
        { Select-PoshQCLaneIncludedTestFile -TestFile $Files -IncludeTestFileSuffix @('.integration.tests.ps1') } |
            Should -Throw "No test file name ends with a lane suffix (.integration.tests.ps1); $Count test files were enumerated."
    }
}

Describe 'New-PoshQCLaneManifest (issue #1307)' {
    It 'LM01-RELATIVE-PATHS lists every enumerated file and the selected files relative to the root' {
        # Arrange and act
        $manifest = New-PoshQCLaneManifest -RootPath 'D:\repo' -TestFile @('D:\repo\tests\a.Tests.ps1', 'D:\repo\tests\b.Integration.Tests.ps1') -SelectedTestFile @('D:\repo\tests\b.Integration.Tests.ps1')
        $read = $manifest | ConvertTo-Json -Depth 4 | ConvertFrom-Json

        # Assert: both lists stay arrays in the JSON form that the aggregator reads.
        (@($read.PSObject.Properties.Name) -join ',') | Should -BeExactly 'all,selected'
        ($read.all -join ',') | Should -BeExactly 'tests/a.Tests.ps1,tests/b.Integration.Tests.ps1'
        , $read.selected | Should -BeOfType ([array])
        ($read.selected -join ',') | Should -BeExactly 'tests/b.Integration.Tests.ps1'
    }
}

Describe 'Test-PoshQCLaneCompleteness (issue #1307)' {
    It 'LC01-EXACT returns true when every file is selected exactly once' {
        $lane = [pscustomobject]@{ all = $script:AllFiles; selected = @('tests/b.Integration.Tests.ps1') }
        Test-PoshQCLaneCompleteness -ShardManifest (Get-LaneFixtureShard) -LaneManifest $lane | Should -BeTrue
    }

    It 'LC02-MISSING throws when neither a shard nor the lane selects a file' {
        $lane = [pscustomobject]@{ all = $script:AllFiles + 'tests/d.Integration.Tests.ps1'; selected = @('tests/b.Integration.Tests.ps1') }
        { Test-PoshQCLaneCompleteness -ShardManifest (Get-LaneFixtureShard) -LaneManifest $lane } | Should -Throw '*missing: tests/d.Integration.Tests.ps1; extra: )*'
    }

    It 'LC03-DUPLICATE throws when a shard and the lane select the same file' {
        $lane = [pscustomobject]@{ all = $script:AllFiles; selected = @('tests/b.Integration.Tests.ps1', 'tests/c.Tests.ps1') }
        { Test-PoshQCLaneCompleteness -ShardManifest (Get-LaneFixtureShard) -LaneManifest $lane } | Should -Throw "Test file 'tests/c.Tests.ps1' is selected more than once*"
    }

    It 'LC04-EXTRA throws when a shard selects a file that the lane job did not enumerate' {
        $lane = [pscustomobject]@{ all = $script:AllFiles; selected = @('tests/b.Integration.Tests.ps1') }
        { Test-PoshQCLaneCompleteness -ShardManifest (Get-LaneFixtureShard -Second @('tests/c.Tests.ps1', 'tests/e.Tests.ps1')) -LaneManifest $lane } | Should -Throw '*missing: ; extra: tests/e.Tests.ps1)*'
    }

    It 'LC05-SHARD-DEFECT throws the shard completeness error for an incomplete shard set' {
        $lane = [pscustomobject]@{ all = $script:AllFiles; selected = @('tests/b.Integration.Tests.ps1') }
        { Test-PoshQCLaneCompleteness -ShardManifest @((Get-LaneFixtureShard)[0]) -LaneManifest $lane } | Should -Throw 'Shard 1 declares shardCount 2; 1 manifests were supplied.'
    }
}
