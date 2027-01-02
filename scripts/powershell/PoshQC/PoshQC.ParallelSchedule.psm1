<#
.SYNOPSIS
Returns the number of batches of a concurrent Pester run (issue #1364).
.DESCRIPTION
A process keeps the compiled code of every test file until it ends, so a batch holds about FilesPerBatch files. The count is a
multiple of the worker count, so that no worker is idle in the last round, and never exceeds the file count.
.PARAMETER FileCount
Number of test files in the run.
.PARAMETER WorkerCount
Number of concurrent workers.
.PARAMETER FilesPerBatch
Approximate number of files in one batch (issue #1370). A larger batch has fewer cold starts and needs more memory.
#>
function Get-PoshQCParallelBatchCount {
    [CmdletBinding()]
    [OutputType([int])]
    param(
        [Parameter(Mandatory)][ValidateRange(1, [int]::MaxValue)][int] $FileCount,
        [Parameter(Mandatory)][ValidateRange(1, [int]::MaxValue)][int] $WorkerCount,
        [ValidateRange(1, [int]::MaxValue)][int] $FilesPerBatch = 50
    )

    $workers = [math]::Min($WorkerCount, $FileCount)
    $rounds = [math]::Ceiling([math]::Ceiling($FileCount / $FilesPerBatch) / $workers)
    [int] [math]::Min($rounds * $workers, $FileCount)
}

<#
.SYNOPSIS
Returns the available memory of the machine in bytes, or $null when it is unknown (issue #1364).
.DESCRIPTION
Reads MemAvailable from /proc/meminfo where that file exists, and the memory information of the .NET garbage collector
elsewhere.
.PARAMETER ReadMemoryText
Seam that returns the text of /proc/meminfo, or $null when the file does not exist.
.PARAMETER ReadCollectorMemory
Seam that returns an object with TotalAvailableMemoryBytes and MemoryLoadBytes, or $null when it is not supported.
#>
function Get-PoshQCAvailableMemory {
    [CmdletBinding()]
    [OutputType([long])]
    param(
        [scriptblock] $ReadMemoryText = { if (Test-Path -LiteralPath '/proc/meminfo') { Get-Content -Raw -LiteralPath '/proc/meminfo' } },
        # Windows PowerShell 5.1 runs on a .NET version without GetGCMemoryInfo.
        [scriptblock] $ReadCollectorMemory = { if ([GC].GetMethod('GetGCMemoryInfo', [type[]] @())) { [GC]::GetGCMemoryInfo() } }
    )

    try {
        $text = [string] (& $ReadMemoryText)
        if ($text) {
            if ($text -match '(?m)^MemAvailable:\s+(\d+) kB') { return [long] $Matches[1] * 1KB }
            return $null
        }
        $collector = & $ReadCollectorMemory
        # The values are zero until the first garbage collection.
        if ($null -eq $collector -or $collector.TotalAvailableMemoryBytes -le 0) { return $null }
        [long] ($collector.TotalAvailableMemoryBytes - $collector.MemoryLoadBytes)
    } catch {
        Write-Verbose "The available memory could not be read: $($_.Exception.Message)"
        $null
    }
}

<#
.SYNOPSIS
Ends one worker process and its child processes (issue #1364).
.PARAMETER Process
The process. A process that has already exited is accepted.
.PARAMETER TimeoutMilliseconds
Longest wait for the exit. The wait has a limit because a surviving child can hold the output pipe open.
#>
function Stop-PoshQCParallelProcess {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)] $Process,
        [int] $TimeoutMilliseconds = 10000
    )

    if ($Process.HasExited -or -not $PSCmdlet.ShouldProcess("process $($Process.Id)", 'Stop')) { return }
    try {
        # Only newer .NET versions can end the child processes too.
        if ("$($Process.PSObject.Methods['Kill'].OverloadDefinitions)" -match 'bool') { $Process.Kill($true) } else { $Process.Kill() }
    } catch {
        # The process can exit between the check and the call.
        if (-not $Process.HasExited) { throw }
    }
    $null = $Process.WaitForExit($TimeoutMilliseconds)
}

<#
.SYNOPSIS
Runs the batches of a concurrent Pester run in index order, each in its own process (issue #1364).
.DESCRIPTION
Starts the next batch whenever a worker is free and enough memory is available. A failed batch does not stop the
others. A new process does not use its memory yet, so each running batch that started less than 30 seconds ago
counts as 1 GB of the available memory. At a limit it starts no further batch, ends the running workers, and logs one line. No worker remains when the
function returns or throws.
Returns an object with Completed ($false after a limit stop) and Shards, one record per started batch: ShardIndex,
Directory, LogPath, Process, ExitCode ($null for a stopped worker).
.PARAMETER BatchCount
Number of batches.
.PARAMETER WorkerCount
Largest number of batches that run at the same time.
.PARAMETER StartedSeconds
GetElapsedSeconds value at the start of the whole run. The duration limit counts from here.
.PARAMETER DurationLimitMinutes
The run stops when it has lasted this long.
.PARAMETER ProgressLimitMinutes
The run stops when for this long no worker log grew and no batch finished.
.PARAMETER StartBatch
Seam that takes a batch index, starts its process, and returns a record with ShardIndex, Directory, LogPath, Process,
and ExitCode.
.PARAMETER TestExited
Seam that returns whether a process has exited.
.PARAMETER WaitProcess
Seam that waits for an exited process and returns its exit code.
.PARAMETER StopProcess
Seam that ends a process and its child processes.
.PARAMETER GetLogLength
Seam that returns the length of a worker log.
.PARAMETER GetAvailableMemory
Seam that returns the available memory in bytes, or $null for no memory check.
.PARAMETER GetElapsedSeconds
Seam that returns monotonic time in seconds.
.PARAMETER Sleep
Seam that waits between two polls.
.PARAMETER Logger
Seam that receives messages.
#>
function Invoke-PoshQCParallelSchedule {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][int] $BatchCount,
        [Parameter(Mandatory)][int] $WorkerCount,
        [Parameter(Mandatory)][double] $StartedSeconds,
        [Parameter(Mandatory)][double] $DurationLimitMinutes,
        [Parameter(Mandatory)][double] $ProgressLimitMinutes,
        [Parameter(Mandatory)][scriptblock] $StartBatch,
        [Parameter(Mandatory)][scriptblock] $TestExited,
        [Parameter(Mandatory)][scriptblock] $WaitProcess,
        [Parameter(Mandatory)][scriptblock] $StopProcess,
        [Parameter(Mandatory)][scriptblock] $GetLogLength,
        [Parameter(Mandatory)][scriptblock] $GetAvailableMemory,
        [Parameter(Mandatory)][scriptblock] $GetElapsedSeconds,
        [Parameter(Mandatory)][scriptblock] $Sleep,
        [Parameter(Mandatory)][scriptblock] $Logger
    )

    $memoryReserve = 2GB
    $newBatchMemory = 1GB
    $newBatchSeconds = 30
    $started = New-Object 'System.Collections.Generic.List[object]'
    $running = New-Object 'System.Collections.Generic.List[object]'
    $logLength = @{}
    $startSeconds = @{}
    $completed = $true
    $progressSeconds = & $GetElapsedSeconds
    try {
        while ($true) {
            $now = & $GetElapsedSeconds
            foreach ($shard in $running.ToArray()) {
                $length = [long] (& $GetLogLength $shard.LogPath)
                if ($length -gt $logLength[$shard.ShardIndex]) {
                    $logLength[$shard.ShardIndex] = $length
                    $progressSeconds = $now
                }
                if (& $TestExited $shard.Process) {
                    $shard.ExitCode = [int] (& $WaitProcess $shard.Process)
                    $null = $running.Remove($shard)
                    $progressSeconds = $now
                    & $Logger "Shard $($shard.ShardIndex) exited with code $($shard.ExitCode); log: $($shard.LogPath)"
                }
            }
            if ($running.Count -eq 0 -and $started.Count -eq $BatchCount) { break }

            $limit = if ($now - $StartedSeconds -ge 60 * $DurationLimitMinutes) {
                "duration limit of $DurationLimitMinutes minutes (-DurationLimitMinutes)"
            } elseif ($now - $progressSeconds -ge 60 * $ProgressLimitMinutes) {
                "progress limit of $ProgressLimitMinutes minutes (-ProgressLimitMinutes)"
            }
            if ($limit) {
                $unfinished = @(1..$BatchCount | Where-Object { $_ -gt $started.Count -or @($running | ForEach-Object { $_.ShardIndex }) -contains $_ })
                & $Logger ('The run was stopped at the {0} after {1} s. Unfinished batches: {2}. No merged artifact was written.' -f $limit, [math]::Round($now - $StartedSeconds), ($unfinished -join ', '))
                $completed = $false
                break
            }

            while ($running.Count -lt $WorkerCount -and $started.Count -lt $BatchCount) {
                $available = & $GetAvailableMemory
                $newBatches = @($running | Where-Object { $now - $startSeconds[$_.ShardIndex] -lt $newBatchSeconds }).Count
                if ($null -ne $available -and $available - $newBatches * $newBatchMemory -lt $memoryReserve) {
                    if ($running.Count -gt 0) { break }
                    # Waiting with no running batch could last forever, because this run has no memory to release.
                    & $Logger ('Warning: only {0} MB of memory is available; batch {1} starts because no other batch is running.' -f [math]::Floor($available / 1MB), ($started.Count + 1))
                }
                $shard = & $StartBatch ($started.Count + 1)
                $started.Add($shard)
                $running.Add($shard)
                $logLength[$shard.ShardIndex] = 0
                $startSeconds[$shard.ShardIndex] = & $GetElapsedSeconds
            }
            & $Sleep
        }
    } finally {
        foreach ($shard in $running.ToArray()) {
            try {
                & $StopProcess $shard.Process
            } catch {
                # The other workers must still be stopped.
                & $Logger "Shard $($shard.ShardIndex) could not be stopped: $($_.Exception.Message)"
            }
        }
    }

    [pscustomobject]@{ Completed = $completed; Shards = $started.ToArray() }
}
