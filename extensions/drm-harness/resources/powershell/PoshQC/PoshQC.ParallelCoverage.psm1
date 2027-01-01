<#
.SYNOPSIS
Prepares coverage once for all workers of a concurrent Pester run (issue #1364).
.DESCRIPTION
Calls Invoke-PoshQCTest up to the point where it would start Pester. This yields the coverage population, the
vendored-exemption report, and the test files without running a test. Pester then lists the commands of the population,
and their tracer points are written to one file that every worker reads.
The functions of Pester are internal, so a missing one fails the run by name.
Returns an object with TestFile (the test files of the run), Manifest (the JSON text of the shard manifest), and Command
(File, StartLine, and StartColumn of each measured command). The parsed scripts are not returned, so their memory can be
released.
.PARAMETER Root
Workspace root.
.PARAMETER PointPath
Path of the points file: one row per point with path, line, column, breakpoint line, and breakpoint column.
.PARAMETER TestPath
Test files of a scoped run. Empty means the configured scan folders.
.PARAMETER ShardIndex
One-based index of the shard whose files the run has (issue #1370).
.PARAMETER ShardCount
Number of shards. With the default of one shard the run has all files.
.PARAMETER ExcludeTag
Pester tags that the workers exclude.
.PARAMETER ExcludeTestFileSuffix
Test file-name suffixes that the workers exclude.
.PARAMETER InvokePoshQCTest
Seam that calls Invoke-PoshQCTest with a parameter table.
.PARAMETER GetPesterModule
Seam that returns the loaded Pester module.
.PARAMETER WriteLine
Seam that creates the directory of a file when it is absent and writes the lines.
.PARAMETER Logger
Seam that receives messages.
#>
function Initialize-PoshQCParallelCoverage {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string] $Root,
        [Parameter(Mandatory)][string] $PointPath,
        [string[]] $TestPath = @(),
        [int] $ShardIndex = 1,
        [int] $ShardCount = 1,
        [string[]] $ExcludeTag = @(),
        [string[]] $ExcludeTestFileSuffix = @(),
        [scriptblock] $InvokePoshQCTest = { param([hashtable] $Parameter) Invoke-PoshQCTest @Parameter },
        [scriptblock] $GetPesterModule = { Get-Module -Name Pester | Select-Object -First 1 },
        [scriptblock] $WriteLine = {
            param([string] $Path, [string[]] $Line)
            $null = New-Item -ItemType Directory -Path (Split-Path -Parent $Path) -Force
            Set-Content -LiteralPath $Path -Value $Line -Encoding utf8
        },
        [scriptblock] $Logger = { param([string] $Message) Write-Information $Message -InformationAction Continue }
    )

    $captured = @{ Configuration = $null; Manifest = $null }
    $parameters = @{
        Root                = $Root
        # The manifest of the shard lists the files of the run.
        ShardIndex          = $ShardIndex
        ShardCount          = $ShardCount
        ShardFileListPath   = $PointPath
        WriteShardFileList  = { param([string] $Path, [string] $Json) $null = $Path; $captured.Manifest = $Json }
        # The vendored-exemption report is written beside this file. The run writes the file itself later.
        CoverageOutputPath  = 'artifacts/pester/powershell-coverage.xml'
        DisableKoverageCopy = $true
        InvokePester        = { param($Config) $captured.Configuration = $Config }
        Logger              = $Logger
    }
    if (@($TestPath).Count -gt 0) { $parameters['ScanFolders'] = $TestPath }
    if (@($ExcludeTag).Count -gt 0) { $parameters['ExcludeTag'] = $ExcludeTag }
    if (@($ExcludeTestFileSuffix).Count -gt 0) { $parameters['ExcludeTestFileSuffix'] = $ExcludeTestFileSuffix }
    $null = & $InvokePoshQCTest $parameters

    $configuration = $captured.Configuration
    if ($null -eq $configuration) { throw 'No Pester test file was found.' }
    if (-not $configuration.CodeCoverage.Enabled.Value) { throw 'The coverage population is empty.' }

    $pester = & $GetPesterModule
    foreach ($name in @('Get-CoverageInfoFromUserInput', 'Get-CoverageBreakpoints', 'Get-TracerPoint', 'Start-TraceScript', 'Stop-TraceScript')) {
        if (-not (& $pester { param($Name) Get-Command -Name $Name -CommandType Function -ErrorAction Ignore } $name)) {
            throw "Pester $($pester.Version) has no internal function '$name', which the coverage of a concurrent run needs."
        }
    }
    $points = & $pester {
        param($PesterPreference)
        # The functions read the settings from the variable PesterPreference of their caller.
        $request = @{ Path = @($PesterPreference.CodeCoverage.Path.Value); RecursePaths = $PesterPreference.CodeCoverage.RecursePaths.Value }
        Get-TracerPoint -Breakpoints @(Get-CoverageBreakpoints -CoverageInfo @(Get-CoverageInfoFromUserInput -InputObject $request))
    } $configuration
    if (@($points).Count -eq 0) { throw 'The coverage population is empty.' }

    $rows = New-Object 'System.Collections.Generic.List[string]'
    $commands = @(foreach ($point in $points) {
            if ($point.Path -match '[\t\r\n]') { throw "The path '$($point.Path)' holds a tab or a line break, which the points file cannot store." }
            $rows.Add([string]::Join("`t", $point.Path, $point.Line, $point.Column, $point.BpLine, $point.BpColumn))
            [pscustomobject]@{ File = $point.Path; StartLine = $point.BpLine; StartColumn = $point.BpColumn }
        })
    & $WriteLine $PointPath $rows.ToArray()

    [pscustomobject]@{ TestFile = [string[]] @(($captured.Manifest | ConvertFrom-Json).selected); Manifest = $captured.Manifest; Command = $commands }
}

<#
.SYNOPSIS
Creates the registry key that the TestRegistry of Pester needs, once for all workers of a concurrent run (issue #1370).
.DESCRIPTION
On Windows, Pester tests for this key and then creates it. Workers that start together can both find it absent, and the
second creation fails its test file. Pester never removes the key, so creating it before the first worker starts
prevents this. Does nothing on other systems. A key that another process creates in the meantime is accepted; any
other error is thrown.
.PARAMETER OnWindows
Whether the run is on Windows.
.PARAMETER TestKey
Seam that returns whether the registry key exists.
.PARAMETER NewKey
Seam that creates the registry key.
#>
function Initialize-PoshQCParallelTestRegistry {
    [CmdletBinding()]
    param(
        [bool] $OnWindows = ([Environment]::OSVersion.Platform -eq [PlatformID]::Win32NT),
        [scriptblock] $TestKey = { param([string] $Path) Test-Path -LiteralPath $Path -PathType Container -ErrorAction Stop },
        # Without -Force, because -Force deletes the content of an existing key.
        [scriptblock] $NewKey = { param([string] $Path) $null = New-Item -Path $Path -ErrorAction Stop }
    )

    if (-not $OnWindows) { return }
    $key = 'Microsoft.PowerShell.Core\Registry::HKEY_CURRENT_USER\Software\Pester'
    if (& $TestKey $key) { return }
    try {
        & $NewKey $key
    } catch {
        if (-not (& $TestKey $key)) { throw }
    }
}

<#
.SYNOPSIS
Runs Pester in a worker with a tracer over prepared points and writes the hits (issue #1364).
.DESCRIPTION
Pester's own coverage is off in this call, so the worker neither parses the population nor writes a report.
Invoke-Pester ends the process when a test fails, so the tracer stops and the hits are written in finally.
.PARAMETER Config
The Pester configuration.
.PARAMETER PointPath
Path of the points file.
.PARAMETER HitPath
Path of the hits file: one row per executed command with path, breakpoint line, and breakpoint column.
.PARAMETER InvokePester
Scriptblock that runs Pester with the configuration.
.PARAMETER ReadPoint
Seam that returns the tracer points of the points file.
.PARAMETER GetPesterModule
Seam that returns the loaded Pester module.
.PARAMETER StartTracer
Seam that starts the tracer and returns whether it patched PowerShell, and the tracer.
.PARAMETER StopTracer
Seam that stops the tracer.
.PARAMETER WriteLine
Seam that writes lines to a file.
#>
function Invoke-PoshQCTracedPester {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] $Config,
        [Parameter(Mandatory)][string] $PointPath,
        [Parameter(Mandatory)][string] $HitPath,
        [Parameter(Mandatory)][scriptblock] $InvokePester,
        [scriptblock] $ReadPoint = {
            param([string] $Path)
            $points = New-Object 'System.Collections.Generic.List[Pester.Tracing.CodeCoveragePoint]'
            foreach ($row in (Get-Content -LiteralPath $Path -ReadCount 0 -Encoding utf8)) {
                $field = $row.Split("`t")
                $points.Add([Pester.Tracing.CodeCoveragePoint]::Create($field[0], $field[1], $field[2], $field[3], $field[4], ''))
            }
            , $points
        },
        [scriptblock] $GetPesterModule = { Get-Module -Name Pester | Select-Object -First 1 },
        [scriptblock] $StartTracer = { param($Module, $Point) & $Module { param($Point) Start-TraceScript -Points $Point } $Point },
        [scriptblock] $StopTracer = { param($Module, [bool] $Patched) & $Module { param($Patched) Stop-TraceScript -Patched $Patched } $Patched },
        [scriptblock] $WriteLine = { param([string] $Path, [string[]] $Line) Set-Content -LiteralPath $Path -Value $Line -Encoding utf8 }
    )

    # A test can remove the Pester module, so the module object is taken before the run.
    $pester = & $GetPesterModule
    $points = & $ReadPoint $PointPath
    $patched, $tracer = & $StartTracer $pester $points
    try {
        & $InvokePester $Config
    } finally {
        $null = & $StopTracer $pester $patched
        $rows = @(foreach ($path in $tracer.Hits.Keys) {
                foreach ($column in $tracer.Hits[$path].Values) {
                    foreach ($point in $column) {
                        if ($point.Hit) { [string]::Join("`t", $path, $point.BpLine, $point.BpColumn) }
                    }
                }
            })
        & $WriteLine $HitPath $rows
    }
}

<#
.SYNOPSIS
Builds the coverage report of a concurrent run from the hits of its workers (issue #1364).
.DESCRIPTION
A command is covered when any worker executed it. The report has the structure of Merge-PoshQCCoverageReport:
packages, source files, lines, and LINE and INSTRUCTION counters. Throws when a hits row names no measured command.
Returns the XML text.
.PARAMETER Command
The measured commands from Initialize-PoshQCParallelCoverage.
.PARAMETER HitText
The text of the hits file of each batch. An empty text means no hits; a $null entry, for a missing file, is an error.
.PARAMETER Root
Workspace root that the package names are relative to.
#>
function New-PoshQCParallelCoverageReport {
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Pure in-memory factory that changes no system state.')]
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][object[]] $Command,
        [Parameter(Mandatory)][AllowNull()][AllowEmptyString()][object[]] $HitText,
        [Parameter(Mandatory)][string] $Root
    )

    $known = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
    foreach ($item in $Command) { $null = $known.Add([string]::Join("`t", $item.File, $item.StartLine, $item.StartColumn)) }
    $hits = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
    for ($batch = 0; $batch -lt $HitText.Count; $batch++) {
        if ($null -eq $HitText[$batch]) { throw "Batch $($batch + 1) wrote no coverage hits." }
        foreach ($row in ([string] $HitText[$batch]).Split([char[]] "`r`n", [System.StringSplitOptions]::RemoveEmptyEntries)) {
            if ($hits.Add($row) -and -not $known.Contains($row)) { throw "The coverage hits row '$row' names no measured command." }
        }
    }

    # Group the commands by package, source file, and line. Each line holds its covered and its missed commands.
    $prefix = $Root.Replace('\', '/').TrimEnd('/') + '/'
    $packages = [ordered]@{}
    $lastFile = $null
    $lines = $null
    foreach ($item in $Command) {
        if ($item.File -cne $lastFile) {
            $lastFile = $item.File
            $path = $item.File.Replace('\', '/')
            if ($path.StartsWith($prefix, [System.StringComparison]::OrdinalIgnoreCase)) { $path = $path.Substring($prefix.Length) }
            $slash = $path.LastIndexOf('/')
            $packageName = if ($slash -lt 0) { '.' } else { $path.Substring(0, $slash) }
            if (-not $packages.Contains($packageName)) { $packages[$packageName] = [ordered]@{} }
            $fileName = $path.Substring($slash + 1)
            if (-not $packages[$packageName].Contains($fileName)) {
                $packages[$packageName][$fileName] = New-Object 'System.Collections.Generic.Dictionary[int,int[]]'
            }
            $lines = $packages[$packageName][$fileName]
        }
        if (-not $lines.ContainsKey($item.StartLine)) { $lines[$item.StartLine] = [int[]] @(0, 0) }
        $slot = if ($hits.Contains([string]::Join("`t", $item.File, $item.StartLine, $item.StartColumn))) { 0 } else { 1 }
        $lines[$item.StartLine][$slot]++
    }

    # Totals: 0 and 1 are covered and missed commands, 2 and 3 are covered and missed lines.
    $addCounter = {
        param([long[]] $Totals)
        $null = $xml.Append("<counter type=`"INSTRUCTION`" missed=`"$($Totals[1])`" covered=`"$($Totals[0])`" /><counter type=`"LINE`" missed=`"$($Totals[3])`" covered=`"$($Totals[2])`" />")
    }
    $xml = New-Object System.Text.StringBuilder
    $null = $xml.Append('<?xml version="1.0" encoding="utf-8" standalone="no"?><!DOCTYPE report PUBLIC "-//JACOCO//DTD Report 1.1//EN" "report.dtd"><report name="Pester">')
    $reportTotals = New-Object 'long[]' 4
    foreach ($package in $packages.GetEnumerator()) {
        $packageTotals = New-Object 'long[]' 4
        $null = $xml.Append("<package name=`"$([System.Security.SecurityElement]::Escape($package.Key))`">")
        foreach ($sourceFile in $package.Value.GetEnumerator()) {
            $fileTotals = New-Object 'long[]' 4
            $null = $xml.Append("<sourcefile name=`"$([System.Security.SecurityElement]::Escape($sourceFile.Key))`">")
            foreach ($line in $sourceFile.Value.GetEnumerator()) {
                $covered, $missed = $line.Value
                $null = $xml.Append("<line nr=`"$($line.Key)`" mi=`"$missed`" ci=`"$covered`" mb=`"0`" cb=`"0`" />`n")
                $fileTotals[0] += $covered
                $fileTotals[1] += $missed
                if ($covered -gt 0) { $fileTotals[2]++ } else { $fileTotals[3]++ }
            }
            & $addCounter $fileTotals
            $null = $xml.Append("</sourcefile>`n")
            for ($slot = 0; $slot -lt 4; $slot++) { $packageTotals[$slot] += $fileTotals[$slot] }
        }
        & $addCounter $packageTotals
        $null = $xml.Append("</package>`n")
        for ($slot = 0; $slot -lt 4; $slot++) { $reportTotals[$slot] += $packageTotals[$slot] }
    }
    & $addCounter $reportTotals
    $null = $xml.Append('</report>')
    $xml.ToString()
}
