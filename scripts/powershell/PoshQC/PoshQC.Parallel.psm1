<#
.SYNOPSIS
Returns the default worker count of the local concurrent Pester runner (issue #1048).
.DESCRIPTION
Returns the floor of half the logical processor count, at least 1 and at most 8. Each worker is a pwsh
process that runs coverage instrumentation and, in some suites, starts further processes, so half the
logical processors leaves capacity for those children.
.PARAMETER LogicalProcessorCount
The logical processor count of the machine, for example [Environment]::ProcessorCount.
#>
function Get-PoshQCParallelWorkerCount {
    [CmdletBinding()]
    [OutputType([int])]
    param(
        [Parameter(Mandatory)][int] $LogicalProcessorCount
    )

    [int] [math]::Max(1, [math]::Min(8, [math]::Floor($LogicalProcessorCount / 2)))
}

<#
.SYNOPSIS
Loads one JUnit XML text into an XmlDocument for the merge and weight functions (issue #1048).
.DESCRIPTION
Disables external resolution and throws a message that names the report position when the text is not
well-formed XML or its root element is not testsuites.
.PARAMETER JunitText
The XML text of one JUnit report.
.PARAMETER Position
The one-based position of the report, used in error messages.
#>
function ConvertFrom-PoshQCJunitXml {
    [CmdletBinding()]
    [OutputType([System.Xml.XmlDocument])]
    param(
        [Parameter(Mandatory)][AllowEmptyString()][string] $JunitText,
        [Parameter(Mandatory)][int] $Position
    )

    $document = New-Object System.Xml.XmlDocument
    $document.XmlResolver = $null
    try {
        $document.LoadXml($JunitText)
    } catch {
        throw "JUnit report $Position is not well-formed XML: $($_.Exception.Message)"
    }
    if ($document.DocumentElement.LocalName -ne 'testsuites') {
        throw "JUnit report $Position has the root element '$($document.DocumentElement.LocalName)'; expected 'testsuites'."
    }
    $document
}

<#
.SYNOPSIS
Merges the JUnit reports written by the shards of one test run into one report (issue #1048).
.DESCRIPTION
Takes XML text only (no file I/O). The merged root keeps the attributes of the first report, carries every
testsuite element of every report in input order with id renumbered from 0, and sets tests, errors,
failures, and disabled to the sums over the reports. The root time is the largest root time of any report:
the shards run at the same time, so the longest shard is the wall-clock time of the run. Throws when no
report is supplied or a report is not well-formed JUnit XML. Returns the merged XML text.
.PARAMETER JunitText
The XML text of each shard's JUnit report; at least one is required.
#>
function Merge-PoshQCJunitReport {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][AllowEmptyCollection()][string[]] $JunitText
    )

    if ($JunitText.Count -lt 1) {
        throw 'Merge-PoshQCJunitReport requires at least one JUnit report.'
    }

    $documents = @(for ($position = 0; $position -lt $JunitText.Count; $position++) {
            ConvertFrom-PoshQCJunitXml -JunitText $JunitText[$position] -Position ($position + 1)
        })
    # Capture every report's suites first, because the merged document is the first report and its suites are
    # removed from the root before all suites are appended again in input order.
    $suiteLists = @(foreach ($document in $documents) { , @($document.DocumentElement.SelectNodes('testsuite')) })
    $merged = $documents[0]
    $root = $merged.DocumentElement
    foreach ($suite in $suiteLists[0]) {
        [void] $root.RemoveChild($suite)
    }

    # Sum the root counters and keep the original text of the largest root time over all reports.
    $totals = [ordered]@{ tests = [long] 0; errors = [long] 0; failures = [long] 0; disabled = [long] 0 }
    $longestTime = [double] 0
    $longestTimeText = '0'
    $nextId = 0
    for ($position = 0; $position -lt $documents.Count; $position++) {
        $shardRoot = $documents[$position].DocumentElement
        foreach ($name in @($totals.Keys)) {
            $totals[$name] += [long] ('0' + $shardRoot.GetAttribute($name))
        }
        $timeText = $shardRoot.GetAttribute('time')
        $time = [double] 0
        if ([double]::TryParse($timeText, [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref] $time) -and $time -gt $longestTime) {
            $longestTime = $time
            $longestTimeText = $timeText
        }
        foreach ($suite in $suiteLists[$position]) {
            $imported = $merged.ImportNode($suite, $true)
            $imported.SetAttribute('id', [string] $nextId)
            $nextId++
            [void] $root.AppendChild($imported)
        }
    }

    foreach ($name in $totals.Keys) {
        $root.SetAttribute($name, [string] $totals[$name])
    }
    $root.SetAttribute('time', $longestTimeText)
    $merged.OuterXml
}

<#
.SYNOPSIS
Converts shard JUnit reports into the measured shard-weights document (issue #1048).
.DESCRIPTION
Maps the name of each testsuite element, an absolute path on the machine that ran it, to a
repository-relative forward-slash path that starts at its first 'tests' or 'scripts' segment; a name with
neither segment is skipped. Sums the seconds of each file over every report and returns an ordered
dictionary with version 1, unit 'ms', and files keyed in ordinal order with values rounded to integer
milliseconds. Takes XML text only (no file I/O).
.PARAMETER JunitText
The XML text of each JUnit report to read.
#>
function ConvertTo-PoshQCShardWeight {
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param(
        [Parameter(Mandatory)][AllowEmptyCollection()][string[]] $JunitText
    )

    $seconds = New-Object 'System.Collections.Generic.Dictionary[string,double]' ([System.StringComparer]::Ordinal)
    for ($position = 0; $position -lt $JunitText.Count; $position++) {
        $document = ConvertFrom-PoshQCJunitXml -JunitText $JunitText[$position] -Position ($position + 1)
        foreach ($suite in @($document.DocumentElement.SelectNodes('testsuite'))) {
            $segments = @(($suite.GetAttribute('name') -replace '\\', '/') -split '/' | Where-Object { $_ -ne '' })
            # The repository-relative path starts at the first 'tests' or 'scripts' segment, the scan-folder roots.
            $anchor = -1
            for ($index = 0; $index -lt $segments.Count; $index++) {
                if ($segments[$index] -ceq 'tests' -or $segments[$index] -ceq 'scripts') {
                    $anchor = $index
                    break
                }
            }
            if ($anchor -lt 0) {
                continue
            }
            $relativePath = $segments[$anchor..($segments.Count - 1)] -join '/'
            $time = [double] 0
            [void] [double]::TryParse($suite.GetAttribute('time'), [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref] $time)
            $current = [double] 0
            [void] $seconds.TryGetValue($relativePath, [ref] $current)
            $seconds[$relativePath] = $current + $time
        }
    }

    [string[]] $keys = @($seconds.Keys)
    [System.Array]::Sort($keys, [System.StringComparer]::Ordinal)
    $files = [ordered]@{}
    foreach ($key in $keys) {
        $files[$key] = [long] [math]::Round($seconds[$key] * 1000, [System.MidpointRounding]::AwayFromZero)
    }
    [ordered]@{ version = 1; unit = 'ms'; files = $files }
}

<#
.SYNOPSIS
Writes config/poshqc-shard-weights.json from JUnit report files (issue #1048).
.DESCRIPTION
Reads each JUnit file through ReadText, converts the reports with ConvertTo-PoshQCShardWeight, and writes the
JSON document through WriteText. Use the shard JUnit files of a full CI run, because local durations differ
from the CI runner's.
.PARAMETER JunitPath
Paths of the JUnit report files to read.
.PARAMETER OutputPath
Path of the weights file to write.
.PARAMETER ReadText
Seam that returns the text of a file from its path. Defaults to Get-Content -Raw.
.PARAMETER WriteText
Seam that writes text to a path. Defaults to Set-Content with UTF-8 encoding.
#>
function Export-PoshQCShardWeight {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string[]] $JunitPath,
        [Parameter(Mandatory)][string] $OutputPath,
        [scriptblock] $ReadText = { param([string] $Path) Get-Content -Raw -LiteralPath $Path },
        [scriptblock] $WriteText = { param([string] $Path, [string] $Text) Set-Content -LiteralPath $Path -Value $Text -Encoding utf8 }
    )

    $texts = [string[]] @($JunitPath | ForEach-Object { [string] (& $ReadText $_) })
    $document = ConvertTo-PoshQCShardWeight -JunitText $texts
    & $WriteText $OutputPath ($document | ConvertTo-Json -Depth 4)
}

<#
.SYNOPSIS
Returns the pwsh argument list that runs one shard of Invoke-PoshQCTest (issue #1048).
.DESCRIPTION
The command imports the PoshQC manifest and runs Invoke-PoshQCTest with the shard index and count and
the per-shard JUnit, coverage, and manifest paths, without the Koverage copy. Paths are single-quoted.
.PARAMETER ModuleManifestPath
Path of PoshQC.psd1.
.PARAMETER Root
Workspace root.
.PARAMETER ShardIndex
One-based shard index.
.PARAMETER ShardCount
Number of shards.
.PARAMETER ShardDirectory
Directory that receives the shard's JUnit, manifest, and coverage hits files.
.PARAMETER ExcludeTag
Pester tags passed to the shard's Invoke-PoshQCTest (issue #1158). Appended to the command text only when non-empty,
as an @(...) array literal of single-quoted values.
.PARAMETER ExcludeTestFileSuffix
Test file-name suffixes passed to the shard's Invoke-PoshQCTest (issue #1158), appended the same way as ExcludeTag.
.PARAMETER TestListPath
Path of a file with one test file per line (issue #1370). The shard reads it and passes the lines as -ScanFolders, so it
enumerates only those files. The command has no file names, because PowerShell and Pester process the command text again
and again while tests run. Empty keeps the command text unchanged.
.PARAMETER CoveragePointPath
Prepared points file of a run with coverage (issue #1364). The shard traces these points and writes its hits to
coverage-hits.tsv in ShardDirectory. Empty means no coverage.
#>
function Get-PoshQCParallelShardArgument {
    [CmdletBinding()]
    [OutputType([string[]])]
    param(
        [Parameter(Mandatory)][string] $ModuleManifestPath,
        [Parameter(Mandatory)][string] $Root,
        [Parameter(Mandatory)][int] $ShardIndex,
        [Parameter(Mandatory)][int] $ShardCount,
        [Parameter(Mandatory)][string] $ShardDirectory,
        [string[]] $ExcludeTag = @(),
        [string[]] $ExcludeTestFileSuffix = @(),
        [string] $TestListPath,
        [string] $CoveragePointPath
    )

    $quote = { param([string] $Text) "'" + $Text.Replace("'", "''") + "'" }
    $values = @(
        (& $quote $ModuleManifestPath),
        (& $quote $Root),
        $ShardIndex,
        $ShardCount,
        (& $quote (Join-Path $ShardDirectory 'shard-files.json')),
        (& $quote (Join-Path $ShardDirectory 'pester-junit.xml'))
    )
    $command = 'Import-Module {0}; Invoke-PoshQCTest -Root {1} -ShardIndex {2} -ShardCount {3} -ShardFileListPath {4} -TestResultPath {5} -DisableCoverage' -f $values
    if ($CoveragePointPath) { $command += ' -CoveragePointPath {0} -CoverageHitPath {1}' -f (& $quote $CoveragePointPath), (& $quote (Join-Path $ShardDirectory 'coverage-hits.tsv')) }
    # Issue #1158 (spec D27): each lane value is one single-quoted element, so a value such as '-integration.test.ts'
    # binds as a value and not as a parameter name.
    if (@($ExcludeTag).Count -gt 0) { $command += ' -ExcludeTag @(' + (@($ExcludeTag | ForEach-Object { & $quote $_ }) -join ', ') + ')' }
    if (@($ExcludeTestFileSuffix).Count -gt 0) { $command += ' -ExcludeTestFileSuffix @(' + (@($ExcludeTestFileSuffix | ForEach-Object { & $quote $_ }) -join ', ') + ')' }
    if ($TestListPath) { $command += ' -ScanFolders ([IO.File]::ReadAllLines({0}))' -f (& $quote $TestListPath) }
    [string[]] @('-NoLogo', '-NoProfile', '-NonInteractive', '-Command', $command)
}

<#
.SYNOPSIS
Resolves the test paths of a scoped concurrent run into one sorted list of test files (issue #1158).
.DESCRIPTION
Each path is resolved against Root. A *.Tests.ps1 file counts as itself, a folder yields its *.Tests.ps1 files
recursively, and any other or absent path yields none. Files whose name ends with an ExcludeTestFileSuffix value are
dropped by Select-PoshQCLaneTestFile. Returns root-relative forward-slash paths, sorted ordinally and unique, so a
folder and a file inside it yield that file once.
.PARAMETER Root
Workspace root.
.PARAMETER TestPath
Test files and folders, relative to Root or absolute.
.PARAMETER ExcludeTestFileSuffix
Lane file-name suffixes to drop.
#>
function Resolve-PoshQCParallelTestFile {
    [CmdletBinding()]
    [OutputType([string[]])]
    param(
        [Parameter(Mandatory)][string] $Root,
        [Parameter(Mandatory)][AllowEmptyCollection()][string[]] $TestPath,
        [AllowEmptyCollection()][string[]] $ExcludeTestFileSuffix = @()
    )

    $rootPath = [IO.Path]::GetFullPath($Root)
    $isTestFile = { param([string] $Path) $Path.EndsWith('.Tests.ps1', [StringComparison]::OrdinalIgnoreCase) }
    [string[]] $found = @(foreach ($path in $TestPath) {
            if ([string]::IsNullOrWhiteSpace($path)) { continue }
            $fullPath = [IO.Path]::GetFullPath([IO.Path]::Combine($rootPath, $path))
            if (Test-Path -LiteralPath $fullPath -PathType Container) {
                Get-ChildItem -LiteralPath $fullPath -Recurse -File -Filter '*.Tests.ps1' | ForEach-Object { [string] $_.FullName } | Where-Object { & $isTestFile $_ }
            } elseif ((Test-Path -LiteralPath $fullPath -PathType Leaf) -and (& $isTestFile $fullPath)) {
                $fullPath
            }
        })
    $kept = @(Select-PoshQCLaneTestFile -TestFile $found -ExcludeTestFileSuffix @($ExcludeTestFileSuffix))
    $unique = New-Object 'System.Collections.Generic.SortedSet[string]' ([System.StringComparer]::Ordinal)
    foreach ($file in $kept) {
        [void] $unique.Add([IO.Path]::GetRelativePath($rootPath, [string] $file).Replace([IO.Path]::DirectorySeparatorChar, '/'))
    }
    [string[]] @($unique)
}

<#
.SYNOPSIS
Starts one pwsh child process with its output redirected to a log file (issue #1048).
.DESCRIPTION
Wrapper seam around the pwsh executable, so tests mock this function instead of the process cmdlet.
Start-Process joins the arguments with spaces, so an argument that contains whitespace is double-quoted.
Standard output goes to LogPath and standard error to LogPath with '.err' appended. Returns the process.
.PARAMETER PwshArgs
Arguments passed to pwsh.
.PARAMETER LogPath
Path of the standard-output log file.
#>
function Invoke-PoshQCPwshExe {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string[]] $PwshArgs,
        [Parameter(Mandatory)][string] $LogPath
    )

    $quoted = @($PwshArgs | ForEach-Object { if ($_ -match '\s') { '"' + ($_ -replace '"', '\"') + '"' } else { $_ } })
    $process = Start-Process -FilePath 'pwsh' -ArgumentList $quoted -RedirectStandardOutput $LogPath -RedirectStandardError ($LogPath + '.err') -NoNewWindow -PassThru
    # Reading Handle keeps the exit code available after the process has exited.
    $null = $process.Handle
    $process
}

<#
.SYNOPSIS
Checks and merges the outputs of the finished shards of a concurrent run (issue #1048).
.DESCRIPTION
Returns 1 without writing a merged artifact when a shard exited non-zero, when a shard wrote no JUnit or manifest
file, or no hits file in a run with coverage, when the manifests fail Test-PoshQCShardCompleteness, or when a merge
fails, so a partial result never replaces a full one. Otherwise writes artifacts/pester/pester-junit.xml and, in a run
with coverage, artifacts/pester/powershell-coverage.xml and its Koverage copy, and returns 0.
.PARAMETER Root
Workspace root.
.PARAMETER Shard
The shard records (ShardIndex, Directory, ExitCode) of the run.
.PARAMETER CoverageCommand
The measured commands of a run with coverage (issue #1364). Empty means that no coverage report is written.
.PARAMETER ReadText
Seam that returns the text of a file, or $null when it does not exist.
.PARAMETER WriteText
Seam that writes text to a path.
.PARAMETER Logger
Seam that receives progress and failure messages.
#>
function Invoke-PoshQCParallelMerge {
    [CmdletBinding()]
    [OutputType([int])]
    param(
        [Parameter(Mandatory)][string] $Root,
        [Parameter(Mandatory)][object[]] $Shard,
        [object[]] $CoverageCommand = @(),
        [Parameter(Mandatory)][scriptblock] $ReadText,
        [Parameter(Mandatory)][scriptblock] $WriteText,
        [Parameter(Mandatory)][scriptblock] $Logger
    )

    $failed = @($Shard | Where-Object { $_.ExitCode -ne 0 })
    if ($failed.Count -gt 0) {
        & $Logger ("Shards {0} exited non-zero; see their logs. No merged artifact was written." -f (@($failed | ForEach-Object { $_.ShardIndex }) -join ', '))
        return 1
    }

    # Read the outputs of every shard; a missing output stops the merge before anything is written.
    $outputs = @(foreach ($record in $Shard) {
            [pscustomobject]@{
                ShardIndex = $record.ShardIndex
                Junit      = & $ReadText (Join-Path $record.Directory 'pester-junit.xml')
                Manifest   = & $ReadText (Join-Path $record.Directory 'shard-files.json')
                Hits       = if ($CoverageCommand.Count -gt 0) { & $ReadText (Join-Path $record.Directory 'coverage-hits.tsv') }
            }
        })
    foreach ($output in $outputs) {
        # A hits file can be empty, when the shard executed no measured command. It must exist all the same.
        $missing = @(foreach ($name in @('Junit', 'Manifest')) { if ([string]::IsNullOrWhiteSpace($output.$name)) { $name } })
        if ($CoverageCommand.Count -gt 0 -and $null -eq $output.Hits) { $missing += 'Hits' }
        if ($missing.Count -gt 0) {
            & $Logger "Shard $($output.ShardIndex) wrote no $($missing[0]) output. No merged artifact was written."
            return 1
        }
    }

    try {
        $null = Test-PoshQCShardCompleteness -ShardManifest @($outputs | ForEach-Object { $_.Manifest | ConvertFrom-Json })
    } catch {
        & $Logger "Shard completeness check failed: $($_.Exception.Message) No merged artifact was written."
        return 1
    }

    try {
        $junit = Merge-PoshQCJunitReport -JunitText @($outputs | ForEach-Object { [string] $_.Junit })
        if ($CoverageCommand.Count -gt 0) {
            $coverage = New-PoshQCParallelCoverageReport -Command $CoverageCommand -HitText @($outputs | ForEach-Object { $_.Hits }) -Root $Root
            $koverage = Convert-PoshQCCoverageToRelative -InputContent $coverage -RepoRoot $Root -PassThru
        }
    } catch {
        & $Logger "Merging the shard outputs failed: $($_.Exception.Message) No merged artifact was written."
        return 1
    }

    $outputDirectory = Join-Path $Root 'artifacts/pester'
    & $WriteText (Join-Path $outputDirectory 'pester-junit.xml') $junit
    if ($CoverageCommand.Count -gt 0) {
        & $WriteText (Join-Path $outputDirectory 'powershell-coverage.xml') $coverage
        & $WriteText (Join-Path $outputDirectory 'powershell-coverage.koverage.xml') ([string] $koverage)
    }
    & $Logger ('Wrote the merged {0} under {1}.' -f $(if ($CoverageCommand.Count -gt 0) { 'JUnit and coverage reports' } else { 'JUnit report' }), $outputDirectory)
    0
}

<#
.SYNOPSIS
Runs the Pester suite as concurrent shard processes on one machine and merges the results (issue #1048).
.DESCRIPTION
Divides the test files into batches and runs each batch in one pwsh child, so that the memory of a finished batch is
released (issue #1364). A batch is one shard of the run. At most WorkerCount children run at the same time.
Each child imports the PoshQC module and runs Invoke-PoshQCTest with -ShardIndex, -ShardCount, and per-shard output
paths under artifacts/pester/parallel/shard-<i>/, writing its console output to shard.log in that directory. After
every child has exited, Invoke-PoshQCParallelMerge verifies completeness and writes the merged
artifacts/pester/pester-junit.xml and, in a run with coverage, artifacts/pester/powershell-coverage.xml and the
Koverage copy, but only when every child exited 0 and wrote all of its outputs. Never calls exit.
A full run always collects coverage; a scoped run only with -Coverage (issue #1364). Coverage is prepared once here,
and every child traces the prepared points.
With -ShardIndex, -ShardCount, and -ShardFileListPath the run has only the files of one outer shard, for example of one CI
job (issue #1370). The outer manifest is written before the first child starts.
A scoped run and an outer shard write their files once, before the first child starts, to
artifacts/pester/parallel/test-files.txt, and every child reads its list from that file (issue #1370).
At the duration or the progress limit the run ends its children and returns ExitCode 1 without a merged artifact.
Returns an object with ExitCode (0 only on full success), WorkerCount (concurrent children), WallClockSeconds, and
Shards (ShardIndex, ExitCode, LogPath), one record per started batch.
.PARAMETER Root
Workspace root. Defaults to the current location.
.PARAMETER WorkerCount
Largest number of concurrent shard processes; never more than the run has test files. Defaults to Get-PoshQCParallelWorkerCount over [Environment]::ProcessorCount.
.PARAMETER FilesPerBatch
Approximate number of test files in one batch (issue #1370). A larger batch has fewer cold starts and needs more memory.
.PARAMETER ExcludeTag
Pester tags excluded in every shard (issue #1158). Empty keeps today's shard command text.
.PARAMETER ExcludeTestFileSuffix
Test file-name suffixes excluded in every shard (issue #1158). Empty keeps today's shard command text.
.PARAMETER TestPath
Test files and folders of a scoped run (issue #1158). When non-empty, ResolveTestFile is called once: no resolved file
logs the given paths and returns ExitCode 1 without starting a shard; otherwise every shard reads the resolved files from the list file as -ScanFolders. The merged
files then cover the selection only. Empty keeps today's behavior and never calls ResolveTestFile.
A scoped run deletes the merged coverage files of earlier runs, so that they cannot be read as its result.
.PARAMETER Coverage
Collect coverage in a scoped run (issue #1364). It changes nothing in a full run or in an outer shard.
.PARAMETER ShardIndex
One-based index of the outer shard (issue #1370). The three outer-shard parameters are given together and never with
TestPath; any other combination throws before any work.
.PARAMETER ShardCount
Number of outer shards.
.PARAMETER ShardFileListPath
Path that receives the unchanged manifest of the outer shard. A relative path is resolved against Root.
.PARAMETER DurationLimitMinutes
Longest duration of the run, including the preparation of coverage. A machine with fewer workers may need a higher
value for a full run.
.PARAMETER ProgressLimitMinutes
Longest time in which no child log grows and no batch finishes.
.PARAMETER ResolveTestFile
Seam that takes the root, the test paths, and the lane suffixes and returns the sorted, unique, root-relative test
files. Defaults to Resolve-PoshQCParallelTestFile.
.PARAMETER RemoveFile
Seam that deletes a file when it exists.
.PARAMETER InitializeCoverage
Seam that takes a parameter table, prepares coverage, and returns the result of Initialize-PoshQCParallelCoverage.
.PARAMETER InitializeTestRegistry
Seam that prepares the registry key of Pester before the first child starts. It does nothing outside Windows.
.PARAMETER ResetShardDirectory
Seam that empties or creates one shard directory.
.PARAMETER StartShardProcess
Seam that starts pwsh with an argument list and a log path and returns the process.
.PARAMETER WaitShardProcess
Seam that waits for an exited process and returns its exit code.
.PARAMETER TestShardExited
Seam that returns whether a process has exited.
.PARAMETER StopShardProcess
Seam that ends a process and its child processes.
.PARAMETER GetLogLength
Seam that returns the length of a log file, or 0 when it does not exist.
.PARAMETER GetAvailableMemory
Seam that returns the available memory in bytes, or $null when it is unknown.
.PARAMETER GetElapsedSeconds
Seam that returns monotonic time in seconds for the two limits.
.PARAMETER Sleep
Seam that waits between two checks of the running children.
.PARAMETER ReadText
Seam that returns the text of a file, or $null when it does not exist.
.PARAMETER WriteText
Seam that writes text to a path.
.PARAMETER Clock
Seam that returns the current UTC time.
.PARAMETER Logger
Seam that receives progress and summary messages.
#>
function Invoke-PoshQCParallelTest {
    [CmdletBinding()]
    param(
        [string] $Root,
        [ValidateRange(1, [int]::MaxValue)][int] $WorkerCount,
        [ValidateRange(1, [int]::MaxValue)][int] $FilesPerBatch = 50,
        [string[]] $ExcludeTag = @(),
        [string[]] $ExcludeTestFileSuffix = @(),
        [string[]] $TestPath = @(),
        [switch] $Coverage,
        [int] $ShardIndex,
        [int] $ShardCount,
        [string] $ShardFileListPath,
        [ValidateScript({ $_ -gt 0 })][double] $DurationLimitMinutes = 20,
        [ValidateScript({ $_ -gt 0 })][double] $ProgressLimitMinutes = 10,
        [scriptblock] $ResolveTestFile = {
            param([string] $RootPath, [string[]] $Paths, [string[]] $Suffixes)
            Resolve-PoshQCParallelTestFile -Root $RootPath -TestPath $Paths -ExcludeTestFileSuffix $Suffixes
        },
        [scriptblock] $RemoveFile = { param([string] $Path) if (Test-Path -LiteralPath $Path) { Remove-Item -LiteralPath $Path -Force } },
        [scriptblock] $InitializeCoverage = { param([hashtable] $Parameter) Initialize-PoshQCParallelCoverage @Parameter },
        [scriptblock] $InitializeTestRegistry = { Initialize-PoshQCParallelTestRegistry },
        [scriptblock] $ResetShardDirectory = {
            param([string] $Path)
            if (Test-Path -LiteralPath $Path) { Remove-Item -LiteralPath $Path -Recurse -Force }
            $null = New-Item -ItemType Directory -Path $Path -Force
        },
        [scriptblock] $StartShardProcess = { param([string[]] $ArgumentList, [string] $LogPath) Invoke-PoshQCPwshExe -PwshArgs $ArgumentList -LogPath $LogPath },
        [scriptblock] $WaitShardProcess = {
            param($Process)
            # Wait on the held process object: a lookup by id fails once a fast shard has already exited. The wait
            # completes the log. It has a limit, because a process that a test left behind can hold the log open.
            $limitMilliseconds = 10000
            if ($Process.PSObject.Methods['WaitForExitAsync']) { $null = $Process.WaitForExitAsync().Wait($limitMilliseconds) } else { $null = $Process.WaitForExit($limitMilliseconds) }
            [int] $Process.ExitCode
        },
        [scriptblock] $TestShardExited = { param($Process) $Process.HasExited },
        [scriptblock] $StopShardProcess = { param($Process) Stop-PoshQCParallelProcess -Process $Process },
        [scriptblock] $GetLogLength = { param([string] $Path) $file = New-Object IO.FileInfo $Path; if ($file.Exists) { $file.Length } else { 0 } },
        [scriptblock] $GetAvailableMemory = { Get-PoshQCAvailableMemory },
        [scriptblock] $GetElapsedSeconds = { [Diagnostics.Stopwatch]::GetTimestamp() / [Diagnostics.Stopwatch]::Frequency },
        [scriptblock] $Sleep = { Start-Sleep -Milliseconds 200 },
        [scriptblock] $ReadText = {
            param([string] $Path)
            # Get-Content returns no text for an empty file. The quotes turn that into an empty text.
            if (Test-Path -LiteralPath $Path) { "$(Get-Content -Raw -LiteralPath $Path)" } else { $null }
        },
        [scriptblock] $WriteText = { param([string] $Path, [string] $Text) Set-Content -LiteralPath $Path -Value $Text -Encoding utf8 },
        [scriptblock] $Clock = { [DateTime]::UtcNow },
        [scriptblock] $Logger = { param([string] $Message) Write-Information $Message -InformationAction Continue }
    )

    $ErrorActionPreference = 'Stop'
    $outerShard = @{}
    foreach ($name in 'ShardIndex', 'ShardCount', 'ShardFileListPath') {
        if ($PSBoundParameters.ContainsKey($name)) { $outerShard[$name] = $PSBoundParameters[$name] }
    }
    if ($outerShard.Count -gt 0) {
        if ($outerShard.Count -ne 3) { throw 'ShardIndex, ShardCount, and ShardFileListPath must be given together.' }
        if (@($TestPath).Count -gt 0) { throw 'ShardIndex, ShardCount, and ShardFileListPath cannot be combined with TestPath.' }
        if ([string]::IsNullOrWhiteSpace($ShardFileListPath)) { throw 'ShardFileListPath must not be blank.' }
        if ($ShardIndex -lt 1 -or $ShardIndex -gt $ShardCount) { throw "ShardIndex $ShardIndex is outside the range 1 to $ShardCount." }
    }
    $startedSeconds = & $GetElapsedSeconds

    if (-not $Root) {
        $Root = $PWD.ProviderPath
    }
    if (-not [IO.Path]::IsPathRooted($Root)) {
        $Root = [IO.Path]::GetFullPath([IO.Path]::Combine($PWD.ProviderPath, $Root))
    }
    if (-not $PSBoundParameters.ContainsKey('WorkerCount')) {
        $WorkerCount = Get-PoshQCParallelWorkerCount -LogicalProcessorCount ([Environment]::ProcessorCount)
    }

    # Issue #1158 (C1): a scoped run hands every shard the resolved file list, never the raw paths, because a folder
    # plus a file inside it would make each shard enumerate that file twice and fail the completeness check.
    [string[]] $scopedFile = @()
    if (@($TestPath).Count -gt 0) {
        $scopedFile = @(& $ResolveTestFile $Root ([string[]] $TestPath) ([string[]] $ExcludeTestFileSuffix))
        if ($scopedFile.Count -eq 0) {
            & $Logger ('Invoke-PoshQCParallelTest: no Pester test file was found under the test paths {0}; no shard was started.' -f (@($TestPath) -join ', '))
            return [pscustomobject]@{ ExitCode = 1; WorkerCount = 0; WallClockSeconds = 0; Shards = @() }
        }
        if ($scopedFile.Count -gt 200) {
            & $Logger "Invoke-PoshQCParallelTest: the selection has $($scopedFile.Count) test files. Name only the test files that the change affects."
        }
        foreach ($name in 'powershell-coverage.xml', 'powershell-coverage.koverage.xml') { & $RemoveFile (Join-Path $Root "artifacts/pester/$name") }
    }

    $started = & $Clock
    $manifestPath = Join-Path $script:ModuleRoot 'PoshQC.psd1'
    $parallelDirectory = Join-Path $Root 'artifacts/pester/parallel'

    $pointPath = ''
    $coverageCommand = @()
    $fileCount = $scopedFile.Count
    if ($Coverage -or $scopedFile.Count -eq 0) {
        $pointPath = Join-Path $parallelDirectory 'coverage-points.tsv'
        try {
            $preparation = @{ Root = $Root; PointPath = $pointPath; TestPath = $scopedFile; ExcludeTag = $ExcludeTag; ExcludeTestFileSuffix = $ExcludeTestFileSuffix; Logger = $Logger }
            foreach ($name in 'ShardIndex', 'ShardCount') { if ($outerShard.ContainsKey($name)) { $preparation[$name] = $outerShard[$name] } }
            $prepared = & $InitializeCoverage $preparation
        } catch {
            & $Logger "Invoke-PoshQCParallelTest: preparing coverage failed: $($_.Exception.Message) No shard was started."
            return [pscustomobject]@{ ExitCode = 1; WorkerCount = 0; WallClockSeconds = 0; Shards = @() }
        }
        $coverageCommand = @($prepared.Command)
        $fileCount = @($prepared.TestFile).Count
        if ($outerShard.Count -gt 0) {
            # The children divide the files of the outer shard, so these files become their explicit list.
            $scopedFile = @($prepared.TestFile)
            & $WriteText ([IO.Path]::GetFullPath([IO.Path]::Combine($Root, $ShardFileListPath))) $prepared.Manifest
        }
    }
    # Select-PoshQCShardTestFile throws on an empty shard, so neither workers nor batches may outnumber the files.
    $WorkerCount = [math]::Min($WorkerCount, $fileCount)
    $batchCount = Get-PoshQCParallelBatchCount -FileCount $fileCount -WorkerCount $WorkerCount -FilesPerBatch $FilesPerBatch

    $listPath = if ($scopedFile.Count -gt 0) { Join-Path $parallelDirectory 'test-files.txt' } else { '' }

    & $InitializeTestRegistry
    & $Logger "Running $batchCount batches with $WorkerCount workers; logs are under $parallelDirectory."
    $startBatch = {
        param([int] $Index)
        $directory = Join-Path $parallelDirectory "shard-$Index"
        & $ResetShardDirectory $directory
        # Batch 1 starts first. Its folder is inside the folder of the list file, which therefore exists now.
        if ($listPath -and $Index -eq 1) { & $WriteText $listPath ($scopedFile -join "`n") }
        $logPath = Join-Path $directory 'shard.log'
        $arguments = Get-PoshQCParallelShardArgument -ModuleManifestPath $manifestPath -Root $Root -ShardIndex $Index -ShardCount $batchCount -ShardDirectory $directory -ExcludeTag $ExcludeTag -ExcludeTestFileSuffix $ExcludeTestFileSuffix -TestListPath $listPath -CoveragePointPath $pointPath
        [pscustomobject]@{
            ShardIndex = $Index
            Directory  = $directory
            LogPath    = $logPath
            Process    = & $StartShardProcess $arguments $logPath
            ExitCode   = $null
        }
    }
    $schedule = @{
        BatchCount           = $batchCount
        WorkerCount          = $WorkerCount
        StartedSeconds       = $startedSeconds
        DurationLimitMinutes = $DurationLimitMinutes
        ProgressLimitMinutes = $ProgressLimitMinutes
        StartBatch           = $startBatch
        TestExited           = $TestShardExited
        WaitProcess          = $WaitShardProcess
        StopProcess          = $StopShardProcess
        GetLogLength         = $GetLogLength
        GetAvailableMemory   = $GetAvailableMemory
        GetElapsedSeconds    = $GetElapsedSeconds
        Sleep                = $Sleep
        Logger               = $Logger
    }
    $run = Invoke-PoshQCParallelSchedule @schedule
    $shards = $run.Shards

    $exitCode = 1
    if ($run.Completed) {
        $exitCode = Invoke-PoshQCParallelMerge -Root $Root -Shard $shards -CoverageCommand $coverageCommand -ReadText $ReadText -WriteText $WriteText -Logger $Logger
    }
    $wallClockSeconds = [math]::Round(((& $Clock) - $started).TotalSeconds, 2)
    & $Logger ('Invoke-PoshQCParallelTest: workers={0}; wall-clock={1}s; exit code={2}' -f $WorkerCount, $wallClockSeconds.ToString([System.Globalization.CultureInfo]::InvariantCulture), $exitCode)

    [pscustomobject]@{
        ExitCode         = [int] $exitCode
        WorkerCount      = $WorkerCount
        WallClockSeconds = $wallClockSeconds
        Shards           = @($shards | ForEach-Object { [pscustomobject]@{ ShardIndex = $_.ShardIndex; ExitCode = $_.ExitCode; LogPath = $_.LogPath } })
    }
}
