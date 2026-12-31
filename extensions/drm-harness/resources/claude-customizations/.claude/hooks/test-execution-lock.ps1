<#
.SYNOPSIS
    Thin I/O adapter for the machine test-suite lock and its admission state (issues #1158, #1339).

.DESCRIPTION
    Resolves the per-user lock directory. Invoke-TestExecutionAdmissionAttempt holds
    test-suite.lock shared and a run record for each admitted run, and writes a ticket for a
    waiting one, all under the gate admission.lock. Open-TestExecutionLock keeps the exclusive
    lock (FileShare.None) with the holder record test-suite.holder.json for the hook probe, the
    MCP templates, and older launchers, which run alone. Every filesystem and process call
    goes through a scriptblock seam whose default performs the real operation. Starts no
    process. Nothing is written to any stream when the file is dot-sourced.

    Dot-sourced as: . (Join-Path $PSScriptRoot 'test-execution-lock.ps1')
#>

$script:TestExecutionLockFileName = 'test-suite.lock'
$script:TestExecutionHolderFileName = 'test-suite.holder.json'
$script:TestExecutionStateSeamName = @('OpenStream', 'ListFile', 'ReadText', 'WriteText', 'DeleteFile')

function Get-TestExecutionLockDirectory {
    <#
    .SYNOPSIS
        Return the lock directory from injected platform values (pure).
    .DESCRIPTION
        Windows: LocalApplicationData joined with drm-copilot/test-execution. Other
        platforms: XDG_STATE_HOME, or HOME/.local/state when it is unset or blank, joined
        with drm-copilot/test-execution. XDG_RUNTIME_DIR is not used.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][bool] $IsWindowsPlatform,
        [AllowEmptyString()][string] $LocalApplicationData = '',
        [AllowEmptyString()][string] $XdgStateHome = '',
        [AllowEmptyString()][string] $HomeDirectory = ''
    )

    $base = $LocalApplicationData
    if (-not $IsWindowsPlatform) {
        $base = $XdgStateHome
        if ([string]::IsNullOrWhiteSpace($base)) { $base = [System.IO.Path]::Join($HomeDirectory, '.local', 'state') }
    }
    if ([string]::IsNullOrWhiteSpace($base)) { throw 'TEST_EXECUTION_POLICY_BLOCKED: the machine test-suite lock directory cannot be resolved (test-execution policy).' }
    return [System.IO.Path]::Join($base, 'drm-copilot', 'test-execution')
}

function Get-TestExecutionCurrentLockDirectory {
    <#
    .SYNOPSIS
        Return the per-user lock directory of the current host.
    .DESCRIPTION
        XDG_STATE_HOME is not read: the state describes the machine, so an environment override must not
        split it (issue #1339).
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param()

    return (Get-TestExecutionLockDirectory -IsWindowsPlatform $IsWindows -LocalApplicationData ([Environment]::GetFolderPath('LocalApplicationData')) -HomeDirectory ([string] $env:HOME))
}

function Get-TestExecutionLockPath {
    <#
    .SYNOPSIS
        Return the lock file path or the holder record path in Directory.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][string] $Directory,
        [ValidateSet('Lock', 'Holder')][string] $Kind = 'Lock'
    )

    $leaf = $script:TestExecutionLockFileName
    if ($Kind -eq 'Holder') { $leaf = $script:TestExecutionHolderFileName }
    return [System.IO.Path]::Join($Directory, $leaf)
}

function Get-TestExecutionStateFileSeam {
    <#
    .SYNOPSIS
        Return the default file operations of the lock directory, one operation per entry (issue #1339).
    .DESCRIPTION
        OpenStream (path, FileMode name, FileShare name) creates the directory first, because a missing
        directory raises an IOException and would read as a busy lock. ListFile (directory, pattern) returns
        full paths of files directly in the directory.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param()

    return @{
        OpenStream = { param([string] $Path, [string] $Mode, [string] $Share) $null = [System.IO.Directory]::CreateDirectory([System.IO.Path]::GetDirectoryName($Path)); [System.IO.FileStream]::new($Path, [System.IO.FileMode] $Mode, [System.IO.FileAccess]::ReadWrite, [System.IO.FileShare] $Share) }
        ListFile   = { param([string] $Directory, [string] $Pattern) if ([System.IO.Directory]::Exists($Directory)) { [System.IO.Directory]::GetFiles($Directory, $Pattern) } }
        ReadText   = { param([string] $Path) if (-not [System.IO.File]::Exists($Path)) { return $null }; $s = [System.IO.FileStream]::new($Path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite -bor [System.IO.FileShare]::Delete); try { [System.IO.StreamReader]::new($s).ReadToEnd() } finally { $s.Dispose() } }
        WriteText  = { param([string] $Path, [string] $Content) $s = [System.IO.FileStream]::new($Path, [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write, [System.IO.FileShare]::Read); try { $w = [System.IO.StreamWriter]::new($s); $w.Write($Content); $w.Flush() } finally { $s.Dispose() } }
        DeleteFile = { param([string] $Path) if ([System.IO.File]::Exists($Path)) { [System.IO.File]::Delete($Path) } }
    }
}

function Invoke-TestExecutionStateOperation {
    <#
    .SYNOPSIS
        Run one entry of the state-file table with its arguments, and return its output.
    .DESCRIPTION
        The entry is passed as a scriptblock parameter, so the scan of the enforcement hooks can verify
        that it is not a program name.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][scriptblock] $Operation, [Parameter(Mandatory)][string[]] $ArgumentList)

    & $Operation @ArgumentList
}

function Test-TestExecutionStateError {
    <#
    .SYNOPSIS
        Return true when an error, or the error it wraps, is an IOException or an additional listed type.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)][System.Management.Automation.ErrorRecord] $ErrorRecord,
        [switch] $IncludeAccessDenied
    )

    foreach ($exception in @($ErrorRecord.Exception, $ErrorRecord.Exception.InnerException)) {
        if ($exception -is [System.IO.IOException]) { return $true }
        if ($IncludeAccessDenied -and $exception -is [System.UnauthorizedAccessException]) { return $true }
    }
    return $false
}

function Read-TestExecutionStateText {
    <#
    .SYNOPSIS
        Return the text of a state file, or $null when it cannot be read.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)][string] $Path, [Parameter(Mandatory)][scriptblock] $ReadText)

    try {
        return (& $ReadText $Path)
    } catch {
        if (Test-TestExecutionStateError -ErrorRecord $_ -IncludeAccessDenied) { return $null }
        throw
    }
}

function Open-TestExecutionLock {
    <#
    .SYNOPSIS
        Probe and hold the lock: return Free with the held stream, or Busy with no stream.
    .DESCRIPTION
        OpenLockStream receives the lock path and returns an open exclusive stream; an
        IOException from it means another process holds the lock.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][string] $Directory,
        [scriptblock] $OpenLockStream = { param([string] $Path) $null = [System.IO.Directory]::CreateDirectory([System.IO.Path]::GetDirectoryName($Path)); [System.IO.FileStream]::new($Path, [System.IO.FileMode]::OpenOrCreate, [System.IO.FileAccess]::ReadWrite, [System.IO.FileShare]::None) }
    )

    $path = Get-TestExecutionLockPath -Directory $Directory -Kind 'Lock'
    if (-not $PSCmdlet.ShouldProcess($path, 'Open the machine test-suite lock')) { return [pscustomobject]@{ Result = 'Busy'; Stream = $null } }
    try {
        $stream = & $OpenLockStream $path
    } catch {
        if (Test-TestExecutionStateError -ErrorRecord $_) { return [pscustomobject]@{ Result = 'Busy'; Stream = $null } }
        throw
    }
    return [pscustomobject]@{ Result = 'Free'; Stream = $stream }
}

function Read-TestExecutionHolderText {
    <#
    .SYNOPSIS
        Return the holder record text, or $null when no record is readable.
    .DESCRIPTION
        When test-suite.holder.json is absent, returns the text of the first readable run record.
        ListRunRecord receives the lock directory and returns the run record paths.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][string] $Directory,
        [scriptblock] $ReadHolderText = (Get-TestExecutionStateFileSeam)['ReadText'],
        [scriptblock] $ListRunRecord = { param([string] $LockDirectory) Invoke-TestExecutionStateOperation -Operation (Get-TestExecutionStateFileSeam)['ListFile'] -ArgumentList $LockDirectory, 'run.*.json' }
    )

    $path = Get-TestExecutionLockPath -Directory $Directory -Kind 'Holder'
    try {
        $text = & $ReadHolderText $path
    } catch {
        if (Test-TestExecutionStateError -ErrorRecord $_) { return $null }
        throw
    }
    if (-not [string]::IsNullOrWhiteSpace($text)) { return $text }
    foreach ($runPath in @(& $ListRunRecord $Directory)) {
        $runText = Read-TestExecutionStateText -Path $runPath -ReadText $ReadHolderText
        if ((ConvertFrom-TestExecutionHolderText -Text $runText).State -eq 'Parsed') { return $runText }
    }
    return $null
}

function New-TestExecutionHolderRecord {
    <#
    .SYNOPSIS
        Return the holder record text: its seven fields, followed by the entries of AdditionalField.
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Pure in-memory builder that returns record text and changes no system state.')]
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][int] $ProcessId,
        [Parameter(Mandatory)][datetime] $ProcessStartUtc,
        [Parameter(Mandatory)][string] $Suite,
        [AllowEmptyCollection()][string[]] $CommandLine = @(),
        [AllowEmptyString()][string] $WorktreeRoot = '',
        [Parameter(Mandatory)][datetime] $AcquiredAtUtc,
        [int] $PolicyVersion = 1,
        [System.Collections.IDictionary] $AdditionalField = @{}
    )

    $record = [ordered]@{
        pid             = $ProcessId
        processStartUtc = $ProcessStartUtc.ToUniversalTime().ToString('o', [System.Globalization.CultureInfo]::InvariantCulture)
        suite           = $Suite
        commandLine     = @($CommandLine)
        worktreeRoot    = $WorktreeRoot
        acquiredAtUtc   = $AcquiredAtUtc.ToUniversalTime().ToString('o', [System.Globalization.CultureInfo]::InvariantCulture)
        policyVersion   = $PolicyVersion
    }
    foreach ($name in $AdditionalField.Keys) {
        $value = $AdditionalField[$name]
        if ($value -is [datetime]) { $value = $value.ToUniversalTime().ToString('o', [System.Globalization.CultureInfo]::InvariantCulture) }
        $record[$name] = $value
    }
    return (ConvertTo-Json -InputObject $record -Depth 4 -Compress)
}

function Write-TestExecutionHolderRecord {
    <#
    .SYNOPSIS
        Write the holder record text, shared for reading by waiters (FileShare.Read).
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][string] $Directory,
        [Parameter(Mandatory)][string] $Text,
        [scriptblock] $WriteHolderText = (Get-TestExecutionStateFileSeam)['WriteText']
    )

    $path = Get-TestExecutionLockPath -Directory $Directory -Kind 'Holder'
    if ($PSCmdlet.ShouldProcess($path, 'Write the test-suite holder record')) { & $WriteHolderText $path $Text }
}

function Remove-TestExecutionHolderRecord {
    <#
    .SYNOPSIS
        Remove the holder record.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][string] $Directory,
        [scriptblock] $RemoveHolderFile = (Get-TestExecutionStateFileSeam)['DeleteFile']
    )

    $path = Get-TestExecutionLockPath -Directory $Directory -Kind 'Holder'
    if ($PSCmdlet.ShouldProcess($path, 'Remove the test-suite holder record')) { & $RemoveHolderFile $path }
}

function Get-TestExecutionProcessStartTime {
    <#
    .SYNOPSIS
        Return the UTC start time of ProcessId, or $null when the process does not exist.
    #>
    [CmdletBinding()]
    [OutputType([datetime])]
    param(
        [Parameter(Mandatory)][int] $ProcessId,
        [scriptblock] $GetProcessStartUtc = { param([int] $Id) $p = Get-Process -Id $Id -ErrorAction Ignore; if ($null -ne $p) { $p.StartTime.ToUniversalTime() } }
    )

    try {
        $start = & $GetProcessStartUtc $ProcessId
    } catch [System.ComponentModel.Win32Exception], [System.InvalidOperationException] {
        # The process exited or its start time is not readable; treat the record as stale.
        return $null
    }
    if ($start -is [datetime]) { return $start.ToUniversalTime() }
    return $null
}

function Get-TestExecutionLiveRun {
    <#
    .SYNOPSIS
        Return the live run records, and delete each record whose owner is gone (issue #1339).
    .DESCRIPTION
        An exclusive open succeeds only when no launcher holds the record. A record that is held, that
        vanished after the listing, or that is pending deletion counts as live for this attempt.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)][string] $Directory, [Parameter(Mandatory)][hashtable] $StateFileSeam)

    foreach ($path in @(Invoke-TestExecutionStateOperation -Operation $StateFileSeam['ListFile'] -ArgumentList $Directory, 'run.*.json')) {
        $abandoned = $null
        try {
            $abandoned = Invoke-TestExecutionStateOperation -Operation $StateFileSeam['OpenStream'] -ArgumentList $path, 'Open', 'None'
        } catch {
            if (-not (Test-TestExecutionStateError -ErrorRecord $_ -IncludeAccessDenied)) { throw }
        }
        if ($null -eq $abandoned) {
            ConvertFrom-TestExecutionStateText -Text (Read-TestExecutionStateText -Path $path -ReadText $StateFileSeam['ReadText'])
            continue
        }
        $abandoned.Dispose()
        Remove-TestExecutionStateFile -Path $path -DeleteFile $StateFileSeam['DeleteFile']
    }
}

function Get-TestExecutionWaitingTicket {
    <#
    .SYNOPSIS
        Return the waiting tickets, and delete each unreadable or expired one (issue #1339).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][string] $Directory,
        [Parameter(Mandatory)][hashtable] $StateFileSeam,
        [Parameter(Mandatory)][datetime] $NowUtc
    )

    foreach ($path in @(Invoke-TestExecutionStateOperation -Operation $StateFileSeam['ListFile'] -ArgumentList $Directory, 'wait.*.json')) {
        $ticket = ConvertFrom-TestExecutionStateText -Text (Read-TestExecutionStateText -Path $path -ReadText $StateFileSeam['ReadText']) -Ticket
        if ($ticket.Readable -and -not (Get-TestExecutionTicketState -FirstSeenUtc $ticket.FirstSeenUtc -LastSeenUtc $ticket.LastSeenUtc -NowUtc $NowUtc).Expired) {
            $ticket.Hash = ([System.IO.Path]::GetFileName($path) -split '\.')[1]
            $ticket
            continue
        }
        Remove-TestExecutionStateFile -Path $path -DeleteFile $StateFileSeam['DeleteFile']
    }
}

function Remove-TestExecutionStateFile {
    <#
    .SYNOPSIS
        Delete a state file; a file that cannot be deleted now is left for the next attempt.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([void])]
    param([Parameter(Mandatory)][string] $Path, [Parameter(Mandatory)][scriptblock] $DeleteFile)

    if (-not $PSCmdlet.ShouldProcess($Path, 'Delete the test-suite state file')) { return }
    try {
        & $DeleteFile $Path
    } catch {
        if (-not (Test-TestExecutionStateError -ErrorRecord $_ -IncludeAccessDenied)) { throw }
    }
}

function Invoke-TestExecutionAdmissionAttempt {
    <#
    .SYNOPSIS
        Try once to be admitted: return Free with a lease, or Busy with the wait reason (issue #1339).
    .DESCRIPTION
        Holds admission.lock for the whole attempt, so reading the state, deciding, and writing are one
        step. Opens test-suite.lock shared, which an older launcher or an MCP template holds exclusively.
        An admitted run keeps that shared lock and its open run record until
        Complete-TestExecutionAdmission. A waiting run writes its ticket. A throw releases every handle.
    .PARAMETER Run
        ProcessId, ProcessStartUtc, Suite, CommandLine, WorktreeRoot, PolicyVersion, OutputKey, Hash,
        CpuPercent, BudgetPercent, and FirstAttemptUtc.
    .PARAMETER Clock
        Seam that returns the current UTC time; it is read inside the gate.
    .PARAMETER StateFileSeam
        The file operations; every entry of Get-TestExecutionStateFileSeam is required.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][string] $Directory,
        [Parameter(Mandatory)][hashtable] $Run,
        [Parameter(Mandatory)][scriptblock] $Clock,
        [hashtable] $StateFileSeam = (Get-TestExecutionStateFileSeam)
    )

    foreach ($name in $script:TestExecutionStateSeamName) { if ($StateFileSeam[$name] -isnot [scriptblock]) { throw "The state-file seam '$name' is missing." } }
    $gate = $null; $shared = $null; $record = $null; $lease = $null
    try {
        try {
            $gate = Invoke-TestExecutionStateOperation -Operation $StateFileSeam['OpenStream'] -ArgumentList ([System.IO.Path]::Join($Directory, 'admission.lock')), 'OpenOrCreate', 'None'
        } catch {
            if (Test-TestExecutionStateError -ErrorRecord $_) { return [pscustomobject]@{ Result = 'Busy'; Reason = 'Gate'; Lease = $null } }
            throw
        }
        $now = [datetime] (& $Clock)
        $decision = [pscustomobject]@{ Decision = 'Wait'; Reason = 'SharedLock' }
        try {
            $shared = Invoke-TestExecutionStateOperation -Operation $StateFileSeam['OpenStream'] -ArgumentList (Get-TestExecutionLockPath -Directory $Directory), 'OpenOrCreate', 'ReadWrite'
        } catch {
            if (-not (Test-TestExecutionStateError -ErrorRecord $_)) { throw }
        }
        $running = @(if ($null -ne $shared) { Get-TestExecutionLiveRun -Directory $Directory -StateFileSeam $StateFileSeam })
        $tickets = @(Get-TestExecutionWaitingTicket -Directory $Directory -StateFileSeam $StateFileSeam -NowUtc $now)
        $firstSeen = [datetime] $Run['FirstAttemptUtc']
        foreach ($ticket in $tickets) { if ($ticket.Hash -ceq $Run['Hash']) { $firstSeen = $ticket.FirstSeenUtc } }
        if ($null -ne $shared) {
            $request = [pscustomobject]@{ OutputKey = $Run['OutputKey']; CpuPercent = $Run['CpuPercent']; BudgetPercent = $Run['BudgetPercent']; FirstSeenUtc = $firstSeen; Hash = $Run['Hash'] }
            $decision = Get-TestExecutionAdmissionDecision -Run $request -RunningSuite $running -Ticket $tickets -NowUtc $now
        }

        $fields = [ordered]@{ outputKey = $Run['OutputKey']; cpuPercent = $Run['CpuPercent']; budgetPercent = $Run['BudgetPercent']; firstSeenUtc = $firstSeen }
        $holder = @{ ProcessId = $Run['ProcessId']; ProcessStartUtc = $Run['ProcessStartUtc']; Suite = $Run['Suite']; CommandLine = $Run['CommandLine']; WorktreeRoot = $Run['WorktreeRoot']; PolicyVersion = $Run['PolicyVersion']; AcquiredAtUtc = $now }
        $ticketPath = [System.IO.Path]::Join($Directory, "wait.$($Run['Hash']).json")
        if ($decision.Decision -ne 'Admit') {
            $fields['lastSeenUtc'] = $now
            Invoke-TestExecutionStateOperation -Operation $StateFileSeam['WriteText'] -ArgumentList $ticketPath, (New-TestExecutionHolderRecord @holder -AdditionalField $fields)
            return [pscustomobject]@{ Result = 'Busy'; Reason = $decision.Reason; Lease = $null }
        }
        $recordPath = [System.IO.Path]::Join($Directory, "run.$([guid]::NewGuid().ToString('N')).json")
        $record = Invoke-TestExecutionStateOperation -Operation $StateFileSeam['OpenStream'] -ArgumentList $recordPath, 'CreateNew', 'Read'
        $bytes = [System.Text.Encoding]::UTF8.GetBytes((New-TestExecutionHolderRecord @holder -AdditionalField $fields))
        $record.Write($bytes, 0, $bytes.Length)
        $record.Flush()
        Remove-TestExecutionStateFile -Path $ticketPath -DeleteFile $StateFileSeam['DeleteFile']
        Remove-TestExecutionStateFile -Path (Get-TestExecutionLockPath -Directory $Directory -Kind 'Holder') -DeleteFile $StateFileSeam['DeleteFile']
        $lease = [pscustomobject]@{ SharedStream = $shared; RecordStream = $record; RecordPath = $recordPath }
        return [pscustomobject]@{ Result = 'Free'; Reason = ''; Lease = $lease }
    } finally {
        if ($null -eq $lease) { foreach ($stream in @($record, $shared)) { if ($null -ne $stream) { $stream.Dispose() } } }
        if ($null -ne $gate) { $gate.Dispose() }
    }
}

function Complete-TestExecutionAdmission {
    <#
    .SYNOPSIS
        Release a lease: close the run record, delete it, and close the shared lock (issue #1339).
    .DESCRIPTION
        Does not open the gate, so release cannot block. A record that cannot be deleted is removed by the
        next admission attempt.
    #>
    [CmdletBinding()]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][pscustomobject] $Lease,
        [hashtable] $StateFileSeam = (Get-TestExecutionStateFileSeam)
    )

    try {
        $Lease.RecordStream.Dispose()
        Remove-TestExecutionStateFile -Path $Lease.RecordPath -DeleteFile $StateFileSeam['DeleteFile']
    } finally {
        $Lease.SharedStream.Dispose()
    }
}
