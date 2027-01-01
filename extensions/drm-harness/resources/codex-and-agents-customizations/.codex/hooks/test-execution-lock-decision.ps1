<#
.SYNOPSIS
    Pure machine test-suite lock decision, wait driver, and CPU-cost admission (issues #1158, #1339).

.DESCRIPTION
    Get-TestExecutionLockDecision maps the lock-decision state model of the specification to
    Skip, Acquire, AcquireReplacingStaleRecord, Wait, or Timeout. The holder description
    names the holder only when the process seam confirms the recorded start time.
    Invoke-TestExecutionLockWait drives the decision through Clock, Sleep, Probe,
    ReadHolder, and GetProcessStartUtc seams, so no test waits in real time.
    Get-TestExecutionCpuPercent gives the declared cost of a run, and
    Get-TestExecutionAdmissionDecision admits it beside the running suites or lets it wait.
    Nothing is written to any stream when the file is dot-sourced.

    Dot-sourced as: . (Join-Path $PSScriptRoot 'test-execution-lock-decision.ps1')
#>

# Queue timing of a waiting run (issue #1339). These are constants, not configuration.
$script:TestExecutionOverdueAfter = [timespan]::FromMinutes(5)
$script:TestExecutionReservationLifetime = [timespan]::FromSeconds(60)
$script:TestExecutionTicketLifetime = [timespan]::FromMinutes(30)

function ConvertTo-TestExecutionUtcTick {
    <#
    .SYNOPSIS
        Return the UTC ticks of a DateTime or a round-trip date string, or $null.
    #>
    [CmdletBinding()]
    [OutputType([long])]
    param([AllowNull()] $Value)

    if ($Value -is [datetime]) { return $Value.ToUniversalTime().Ticks }
    if ($Value -is [datetimeoffset]) { return $Value.UtcTicks }
    if ($Value -is [string] -and -not [string]::IsNullOrWhiteSpace($Value)) {
        $parsed = [datetime]::MinValue
        if ([datetime]::TryParse($Value, [System.Globalization.CultureInfo]::InvariantCulture, [System.Globalization.DateTimeStyles]::RoundtripKind, [ref] $parsed)) {
            return $parsed.ToUniversalTime().Ticks
        }
    }
    return $null
}

function ConvertFrom-TestExecutionHolderText {
    <#
    .SYNOPSIS
        Parse holder-record text into a record with State Absent, Unparseable, or Parsed.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([AllowNull()][string] $Text)

    if ([string]::IsNullOrWhiteSpace($Text)) { return [pscustomobject]@{ State = 'Absent'; Record = $null } }
    try {
        $record = ConvertFrom-Json -InputObject $Text -AsHashtable -ErrorAction Stop
    } catch {
        return [pscustomobject]@{ State = 'Unparseable'; Record = $null }
    }
    $pidValue = if ($record -is [System.Collections.IDictionary]) { $record['pid'] } else { $null }
    if ($pidValue -isnot [int] -and $pidValue -isnot [long]) { return [pscustomobject]@{ State = 'Unparseable'; Record = $null } }
    return [pscustomobject]@{ State = 'Parsed'; Record = $record }
}

function Get-TestExecutionLockHolderDescription {
    <#
    .SYNOPSIS
        Describe the lock holder for a busy-lock message.
    .DESCRIPTION
        Named holder (suite, pid, worktree) when ProcessStartUtc is less than one second from the
        recorded processStartUtc; "an unidentified process (stale record for pid N)" when the process
        is missing, its start time differs, or the record names the current process; and
        "an unidentified process" when no record is readable.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [AllowNull()] $HolderRecord,
        [AllowNull()] $ProcessStartUtc,
        [int] $CurrentProcessId = -1
    )

    if ($null -eq $HolderRecord -or $HolderRecord.State -ne 'Parsed') { return 'an unidentified process' }
    $record = $HolderRecord.Record
    $holderPid = [long] $record['pid']
    $stale = "an unidentified process (stale record for pid $holderPid)"
    if ($holderPid -eq $CurrentProcessId) { return $stale }
    $recorded = ConvertTo-TestExecutionUtcTick $record['processStartUtc']
    $observed = ConvertTo-TestExecutionUtcTick $ProcessStartUtc
    # The start time is read again by another process; Linux derives it from boot time and clock ticks, so two
    # reads of one process can differ by milliseconds. Times less than one second apart identify the same process.
    if ($null -eq $recorded -or $null -eq $observed -or [math]::Abs($recorded - $observed) -ge [timespan]::TicksPerSecond) { return $stale }
    return "suite $($record['suite']) (pid $holderPid, worktree $($record['worktreeRoot']))"
}

function Get-TestExecutionLockDecision {
    <#
    .SYNOPSIS
        Return the lock decision and holder description for one probe.
    .OUTPUTS
        PSCustomObject with Decision (Skip, Acquire, AcquireReplacingStaleRecord, Wait,
        Timeout) and HolderDescription.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][bool] $Enabled,
        [ValidateSet('Free', 'Busy')][string] $ProbeResult = 'Free',
        [AllowNull()] $HolderRecord,
        [AllowNull()] $ProcessStartUtc,
        [datetime] $StartedAtUtc = [datetime]::MinValue,
        [datetime] $NowUtc = [datetime]::MinValue,
        [int] $WaitMilliseconds = 90000,
        [int] $CurrentProcessId = -1
    )

    if (-not $Enabled) { return [pscustomobject]@{ Decision = 'Skip'; HolderDescription = '' } }
    $hasRecord = $null -ne $HolderRecord -and $HolderRecord.State -ne 'Absent'
    if ($ProbeResult -eq 'Free') {
        $decision = 'Acquire'
        if ($hasRecord) { $decision = 'AcquireReplacingStaleRecord' }
        return [pscustomobject]@{ Decision = $decision; HolderDescription = '' }
    }
    $description = Get-TestExecutionLockHolderDescription -HolderRecord $HolderRecord -ProcessStartUtc $ProcessStartUtc -CurrentProcessId $CurrentProcessId
    $elapsed = ($NowUtc - $StartedAtUtc).TotalMilliseconds
    $decision = 'Wait'
    if ($elapsed -ge $WaitMilliseconds) { $decision = 'Timeout' }
    return [pscustomobject]@{ Decision = $decision; HolderDescription = $description }
}

function Get-TestExecutionQueueTimeoutMessage {
    <#
    .SYNOPSIS
        Return the queue-timeout stderr line of launcher step 5.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([string] $HolderDescription, [int] $WaitedMilliseconds)

    return "TEST_EXECUTION_QUEUE_TIMEOUT: the machine test-suite lock had no room for this run; held by $HolderDescription; waited $WaitedMilliseconds ms; retry later."
}

function Invoke-TestExecutionLockWait {
    <#
    .SYNOPSIS
        Probe the lock until it is acquired or the bounded wait elapses.
    .DESCRIPTION
        Probe returns Free or Busy; ReadHolder returns the holder text or $null;
        GetProcessStartUtc receives a pid and returns its start time or $null; Clock returns
        the current UTC time; Sleep receives the poll interval in milliseconds. Returns the
        final decision object (Skip, Acquire, AcquireReplacingStaleRecord, or Timeout).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][scriptblock] $Probe,
        [Parameter(Mandatory)][scriptblock] $ReadHolder,
        [Parameter(Mandatory)][scriptblock] $GetProcessStartUtc,
        [Parameter(Mandatory)][scriptblock] $Clock,
        [Parameter(Mandatory)][scriptblock] $Sleep,
        [bool] $Enabled = $true,
        [int] $WaitMilliseconds = 90000,
        [int] $PollMilliseconds = 2000,
        [int] $CurrentProcessId = -1
    )

    if (-not $Enabled) { return (Get-TestExecutionLockDecision -Enabled $false) }
    $started = [datetime] (& $Clock)
    while ($true) {
        $probeResult = [string] (& $Probe)
        $holder = ConvertFrom-TestExecutionHolderText -Text (& $ReadHolder)
        $processStart = $null
        if ($probeResult -eq 'Busy' -and $holder.State -eq 'Parsed') { $processStart = & $GetProcessStartUtc ([int] $holder.Record['pid']) }
        $result = Get-TestExecutionLockDecision -Enabled $true -ProbeResult $probeResult -HolderRecord $holder -ProcessStartUtc $processStart -StartedAtUtc $started -NowUtc ([datetime] (& $Clock)) -WaitMilliseconds $WaitMilliseconds -CurrentProcessId $CurrentProcessId
        if ($result.Decision -ne 'Wait') { return $result }
        & $Sleep $PollMilliseconds
    }
}

function Get-TestExecutionOutputKey {
    <#
    .SYNOPSIS
        Return the output key of a run: its runner and its normalized worktree root (issue #1339).
    .DESCRIPTION
        Two runs with the same key write the same report files and must not overlap. The root becomes a full
        path with no trailing separator, in lower case on Windows only.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][string] $WorktreeRoot,
        [Parameter(Mandatory)][AllowEmptyString()][string] $Runner,
        [Parameter(Mandatory)][bool] $IsWindowsPlatform
    )

    $root = [System.IO.Path]::TrimEndingDirectorySeparator([System.IO.Path]::GetFullPath($WorktreeRoot))
    if ($IsWindowsPlatform) { $root = $root.ToLowerInvariant() }
    return "$Runner|$root"
}

function Get-TestExecutionTicketHash {
    <#
    .SYNOPSIS
        Return the lowercase SHA-256 identity of a waiting command (issue #1339).
    .DESCRIPTION
        The input is a JSON array of the normalized root, the suite, and each argument word, so argument
        boundaries are part of the identity. A retry of the same command has the same hash.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][string] $WorktreeRoot,
        [Parameter(Mandatory)][string] $Suite,
        [AllowEmptyCollection()][AllowEmptyString()][string[]] $ArgumentList = @(),
        [Parameter(Mandatory)][bool] $IsWindowsPlatform
    )

    $root = Get-TestExecutionOutputKey -WorktreeRoot $WorktreeRoot -Runner '' -IsWindowsPlatform $IsWindowsPlatform
    $text = ConvertTo-Json -InputObject ([string[]] (@($root, $Suite) + @($ArgumentList))) -Compress
    $digest = [System.Security.Cryptography.SHA256]::HashData([System.Text.Encoding]::UTF8.GetBytes($text))
    return [System.Convert]::ToHexString($digest).ToLowerInvariant()
}

function Get-TestExecutionPesterFileCount {
    <#
    .SYNOPSIS
        Return the number of distinct -TestPath test files in a pester run's words, or 0 for a full run.
    .DESCRIPTION
        Follows the argument reading of Invoke-PesterSuite.ps1: a parameter word starts a key, and the words
        after it are its values. The result is 0 when -TestPath is absent or empty, or when one of its values
        is a folder or holds a wildcard character.
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param([AllowEmptyCollection()][AllowEmptyString()][string[]] $ArgumentList = @())

    $files = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
    $inTestPath = $false
    foreach ($word in @($ArgumentList)) {
        if ($word -match '^-[A-Za-z]\w*$') { $inTestPath = $word -ieq '-TestPath'; continue }
        if (-not $inTestPath) { continue }
        if ($word -notmatch '\.Tests\.ps1$' -or $word -match '[*?\[]') { return 0 }
        [void] $files.Add($word.Replace('\', '/'))
    }
    return $files.Count
}

function Test-TestExecutionSmallSelection {
    <#
    .SYNOPSIS
        Return true when a pytest or jest run names at most four distinct test files and nothing wider.
    .DESCRIPTION
        An operand is a word that does not start with '-', so an option value written as a separate word
        counts as an operand and can only make the run count as a full run. A jest operand that holds a
        pattern character can match many files and is not a file operand.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)][string] $Runner,
        [AllowEmptyCollection()][AllowEmptyString()][string[]] $ArgumentList = @()
    )

    $wideOption = '^(-t|-o|--onlyChanged|--changedSince|--findRelatedTests|--testPathPattern\w*|--testNamePattern\w*)(=|$)'
    $fileOperand = '^[^*?\[\](){}|+^$]*\.(test|spec)\.[cm]?[jt]sx?$'
    if ($Runner -ceq 'pytest') {
        $wideOption = '^(--deselect|--ignore|--ignore-glob)(=|$)'
        $fileOperand = '\.py$|::'
    }
    $files = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
    foreach ($word in @($ArgumentList)) {
        if ($word.StartsWith('-', [System.StringComparison]::Ordinal)) {
            if ($word -cmatch $wideOption) { return $false }
            continue
        }
        if ($word -cnotmatch $fileOperand) { return $false }
        [void] $files.Add(($word -split '::', 2)[0].Replace('\', '/'))
    }
    return ($files.Count -ge 1 -and $files.Count -le 4)
}

function Get-TestExecutionCpuPercent {
    <#
    .SYNOPSIS
        Return the declared cost of one run as an integer percent of the machine's logical CPUs (issue #1339).
    .DESCRIPTION
        A suite without cpuPercent.full costs 100, and a missing cpuPercent.selection takes the value of
        full. A pester selection of fewer files than workers costs selection per file, at most full, because
        a scoped run starts one shard per file. A pytest or jest selection of at most four files costs
        selection. Every other run costs full.
    .PARAMETER ArgumentList
        The caller's extra words, without the lane-exclusion words.
    .PARAMETER CpuPercent
        The suite's cpuPercent table, or $null when the suite declares no cost.
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param(
        [Parameter(Mandatory)][string] $Runner,
        [AllowEmptyCollection()][AllowEmptyString()][string[]] $ArgumentList = @(),
        [AllowNull()][System.Collections.IDictionary] $CpuPercent,
        [Parameter(Mandatory)][int] $LogicalProcessorCount
    )

    if ($null -eq $CpuPercent -or $null -eq $CpuPercent['full']) { return 100 }
    $full = [int] $CpuPercent['full']
    $selection = if ($null -eq $CpuPercent['selection']) { $full } else { [int] $CpuPercent['selection'] }
    if ($Runner -ceq 'pester') {
        # The worker count of Get-PoshQCParallelWorkerCount; a destination may not have the PoshQC module.
        $workers = [math]::Max(1, [math]::Min(8, [math]::Floor($LogicalProcessorCount / 2)))
        $fileCount = Get-TestExecutionPesterFileCount -ArgumentList $ArgumentList
        if ($fileCount -ge 1 -and $fileCount -lt $workers) { return [int] [math]::Min($full, $selection * $fileCount) }
        return $full
    }
    if (@('pytest', 'jest') -ccontains $Runner -and (Test-TestExecutionSmallSelection -Runner $Runner -ArgumentList $ArgumentList)) { return $selection }
    return $full
}

function Get-TestExecutionTicketState {
    <#
    .SYNOPSIS
        Return the Expired, Overdue, and Reserved flags of a ticket at NowUtc (issue #1339).
    .DESCRIPTION
        A ticket is overdue from 5 minutes after its first attempt, reserves room until 60 seconds after its
        last attempt, and expires 30 minutes after its last attempt. A time later than now means expired.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][datetime] $FirstSeenUtc,
        [Parameter(Mandatory)][datetime] $LastSeenUtc,
        [Parameter(Mandatory)][datetime] $NowUtc
    )

    $sinceLast = $NowUtc - $LastSeenUtc
    return [pscustomobject]@{
        Expired  = $FirstSeenUtc -gt $NowUtc -or $LastSeenUtc -gt $NowUtc -or $sinceLast -ge $script:TestExecutionTicketLifetime
        Overdue  = ($NowUtc - $FirstSeenUtc) -ge $script:TestExecutionOverdueAfter
        Reserved = $sinceLast -le $script:TestExecutionReservationLifetime
    }
}

function Get-TestExecutionAdmissionDecision {
    <#
    .SYNOPSIS
        Decide whether one run may start now: Admit, or Wait with a reason (issue #1339).
    .DESCRIPTION
        Rules, in order: a running suite with the same output key (OutputKey) or an unreadable live record
        (UnreadableRecord) waits; a run that would delay an overdue earlier ticket whose reservation is
        active waits (Reservation); an empty machine admits; a summed cost within the budget admits;
        anything else waits (Budget). The budget is the smallest one among the running suites and the run.
    .PARAMETER Run
        The run: OutputKey, CpuPercent, BudgetPercent, FirstSeenUtc, and Hash.
    .PARAMETER RunningSuite
        The live run records: Readable, and the same fields without Hash.
    .PARAMETER Ticket
        The waiting tickets: the fields of Run, and LastSeenUtc. The run's own ticket is ignored.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][pscustomobject] $Run,
        [AllowEmptyCollection()][object[]] $RunningSuite = @(),
        [AllowEmptyCollection()][object[]] $Ticket = @(),
        [Parameter(Mandatory)][datetime] $NowUtc
    )

    $readable = @($RunningSuite | Where-Object { $_.Readable })
    if (@($readable | Where-Object { $_.OutputKey -ceq $Run.OutputKey }).Count -gt 0) { return [pscustomobject]@{ Decision = 'Wait'; Reason = 'OutputKey' } }
    if ($readable.Count -lt $RunningSuite.Count) { return [pscustomobject]@{ Decision = 'Wait'; Reason = 'UnreadableRecord' } }

    $budget = [int] $Run.BudgetPercent
    $runningCost = 0
    foreach ($suite in $readable) {
        $budget = [math]::Min($budget, [int] $suite.BudgetPercent)
        $runningCost += [int] $suite.CpuPercent
    }
    foreach ($waiter in $Ticket) {
        if ($waiter.Hash -ceq $Run.Hash) { continue }
        $order = $waiter.FirstSeenUtc.CompareTo($Run.FirstSeenUtc)
        if ($order -eq 0) { $order = [string]::CompareOrdinal($waiter.Hash, $Run.Hash) }
        if ($order -gt 0) { continue }
        $state = Get-TestExecutionTicketState -FirstSeenUtc $waiter.FirstSeenUtc -LastSeenUtc $waiter.LastSeenUtc -NowUtc $NowUtc
        if ($state.Expired -or -not $state.Overdue -or -not $state.Reserved) { continue }
        # Suites that started before the waiter end on their own; only later ones, and this run, can delay it.
        $laterCost = 0
        foreach ($suite in $readable) { if ($suite.FirstSeenUtc -gt $waiter.FirstSeenUtc) { $laterCost += [int] $suite.CpuPercent } }
        $needed = [int] $waiter.CpuPercent + [int] $Run.CpuPercent + $laterCost
        if ($waiter.OutputKey -ceq $Run.OutputKey -or $needed -gt [math]::Min($budget, [int] $waiter.BudgetPercent)) { return [pscustomobject]@{ Decision = 'Wait'; Reason = 'Reservation' } }
    }
    if ($readable.Count -eq 0 -or $runningCost + [int] $Run.CpuPercent -le $budget) { return [pscustomobject]@{ Decision = 'Admit'; Reason = '' } }
    return [pscustomobject]@{ Decision = 'Wait'; Reason = 'Budget' }
}

function ConvertFrom-TestExecutionStateText {
    <#
    .SYNOPSIS
        Parse run-record or ticket text; Readable is false when a required field is missing or invalid.
    .PARAMETER Ticket
        Also require lastSeenUtc.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([AllowNull()][AllowEmptyString()][string] $Text, [switch] $Ticket)

    $unreadable = [pscustomobject]@{ Readable = $false }
    $holder = ConvertFrom-TestExecutionHolderText -Text $Text
    if ($holder.State -ne 'Parsed') { return $unreadable }
    $record = $holder.Record
    if ($record['outputKey'] -isnot [string] -or [string]::IsNullOrWhiteSpace($record['outputKey'])) { return $unreadable }
    foreach ($field in @(@('cpuPercent', 1), @('budgetPercent', 0))) {
        $value = $record[$field[0]]
        if (($value -isnot [int] -and $value -isnot [long]) -or $value -lt $field[1] -or $value -gt 100) { return $unreadable }
    }
    $firstSeen = ConvertTo-TestExecutionUtcTick $record['firstSeenUtc']
    $lastSeen = ConvertTo-TestExecutionUtcTick $record['lastSeenUtc']
    if ($null -eq $firstSeen -or ($Ticket -and $null -eq $lastSeen)) { return $unreadable }
    return [pscustomobject]@{
        Readable      = $true
        Hash          = ''
        OutputKey     = $record['outputKey']
        CpuPercent    = [int] $record['cpuPercent']
        BudgetPercent = [int] $record['budgetPercent']
        FirstSeenUtc  = [datetime]::new($firstSeen, [System.DateTimeKind]::Utc)
        LastSeenUtc   = if ($null -ne $lastSeen) { [datetime]::new($lastSeen, [System.DateTimeKind]::Utc) } else { $null }
    }
}
