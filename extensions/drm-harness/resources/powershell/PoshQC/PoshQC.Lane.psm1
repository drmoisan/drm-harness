<#
.SYNOPSIS
Selects the test files of an excluded lane (issue #1307).
.DESCRIPTION
Returns, in input order, the test files whose file name ends with one of the suffixes, compared ignoring
case, so that a lane job runs exactly the files that -ExcludeTestFileSuffix removes from the unit shards.
Throws when no file matches, so a lane run never passes without running a test.
.PARAMETER TestFile
Enumerated test files: FileInfo items, objects with FullName, or path strings.
.PARAMETER IncludeTestFileSuffix
File-name suffixes of the lane, for example '.integration.tests.ps1'.
#>
function Select-PoshQCLaneIncludedTestFile {
    [CmdletBinding()]
    [OutputType([object[]])]
    param(
        [Parameter(Mandatory)][AllowEmptyCollection()][object[]] $TestFile,
        [Parameter(Mandatory)][string[]] $IncludeTestFileSuffix
    )

    $selected = foreach ($file in $TestFile) {
        $name = [System.IO.Path]::GetFileName((ConvertTo-PoshQCLaneTestPath -TestFile $file))
        $matching = @($IncludeTestFileSuffix | Where-Object { $name.EndsWith($_, [System.StringComparison]::OrdinalIgnoreCase) })
        if ($matching.Count -gt 0) { $file }
    }
    if (@($selected).Count -eq 0) {
        throw "No test file name ends with a lane suffix ($($IncludeTestFileSuffix -join ', ')); $($TestFile.Count) test files were enumerated."
    }
    return [object[]]@($selected)
}

<#
.SYNOPSIS
Builds the manifest of a lane run (issue #1307).
.DESCRIPTION
Returns an in-memory object with all (the root-relative forward-slash path of every enumerated test file,
before the lane selection) and selected (the same form of the files that the lane runs).
.PARAMETER RootPath
Workspace root that the relative paths are computed against.
.PARAMETER TestFile
Full paths of every enumerated test file.
.PARAMETER SelectedTestFile
Full paths of the files that the lane runs.
#>
function New-PoshQCLaneManifest {
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Pure in-memory factory that changes no system state.')]
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][string] $RootPath,
        [Parameter(Mandatory)][AllowEmptyCollection()][string[]] $TestFile,
        [Parameter(Mandatory)][AllowEmptyCollection()][string[]] $SelectedTestFile
    )

    # One shard holds every file it is given, so the shard manifest supplies the relative form of each path.
    $allManifest = New-PoshQCShardManifest -RootPath $RootPath -TestFile $TestFile -ShardIndex 1 -ShardCount 1
    $selectedManifest = New-PoshQCShardManifest -RootPath $RootPath -TestFile $SelectedTestFile -ShardIndex 1 -ShardCount 1
    [pscustomobject]@{
        all      = [string[]]@($allManifest.all)
        selected = [string[]]@($selectedManifest.all)
    }
}

<#
.SYNOPSIS
Verifies that the shards and the lane job together run every test file exactly once (issue #1307).
.DESCRIPTION
Runs Test-PoshQCShardCompleteness over the shard manifests, then throws unless every file of the lane
manifest's all list is selected exactly once across the shard manifests and the lane manifest, and no other
file is selected. The shard manifests cannot supply that list, because the suffix exclusion removes the lane
files before the sharding. Returns $true otherwise.
.PARAMETER ShardManifest
The manifests of the unit shards, one per shard.
.PARAMETER LaneManifest
The manifest that Invoke-PoshQCTest -IncludeTestFileSuffix writes to -LaneFileListPath.
#>
function Test-PoshQCLaneCompleteness {
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)][object[]] $ShardManifest,
        [Parameter(Mandatory)][object] $LaneManifest
    )

    $null = Test-PoshQCShardCompleteness -ShardManifest $ShardManifest
    $seen = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
    foreach ($path in @(@($ShardManifest) + @($LaneManifest) | ForEach-Object { $_.selected } | ForEach-Object { [string] $_ })) {
        if (-not $seen.Add($path)) { throw "Test file '$path' is selected more than once across the unit shards and the integration lane." }
    }
    $expected = [System.Collections.Generic.HashSet[string]]::new([string[]]@($LaneManifest.all), [System.StringComparer]::Ordinal)
    $missing = @($expected | Where-Object { -not $seen.Contains($_) })
    $extra = @($seen | Where-Object { -not $expected.Contains($_) })
    if ($missing.Count -gt 0 -or $extra.Count -gt 0) {
        throw "The unit shards and the integration lane do not select every test file exactly once (missing: $($missing -join ', '); extra: $($extra -join ', '))."
    }
    $true
}
