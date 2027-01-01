<#
.SYNOPSIS
    Operation journal of the Penpot adapter for the gated UX workflow (issue #1329).

.DESCRIPTION
    Every Penpot write is journaled before the agent calls the tool, so an interrupted write can be
    resumed without a duplicate. The journal is one JSON object per line in
    artifacts/orchestration/ux-penpot/<workflow-slug>.journal.jsonl and is only appended.

    A write is open while its latest record is dispatched or unknown. That record is also the lock
    of the Penpot file: its session_id names the only session that may continue the write. A
    confirmed or failed record releases the lock, and resume is the only way to take it over.

    The payload of a write is { "shapes": [ { "name": "...", "properties": { ... } } ] }. The
    operation kinds are create and property-change.

.NOTES
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot 'UxPenpotObservation.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot '../ux-workflow/UxCommon.psm1') -ErrorAction Stop

# A write is dispatched once and, after a probe that finds nothing, once more.
$script:DispatchLimit = 2

# Penpot reads a number back with floating-point noise (120 as 120.0000048), so two numbers that
# differ by no more than this absolute amount are one value.
$script:ReadBackNumberTolerance = 0.001

function Read-UxPenpotJournalLine {
    <#
    .SYNOPSIS
        Return the lines of a journal file; an absent file gives an empty list.
    #>
    [CmdletBinding()]
    [OutputType([string[]], [object[]])]
    param([Parameter(Mandatory)] [string] $Path)

    $fullPath = [System.IO.Path]::GetFullPath($Path, (Get-Location).ProviderPath)
    if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) { return , [string[]]@() }
    return , [System.IO.File]::ReadAllLines($fullPath)
}

function Add-UxPenpotJournalLine {
    <#
    .SYNOPSIS
        Append one line when the journal still has the expected number of lines.
    .DESCRIPTION
        The file is opened without sharing and counted again before the append, so the lock check
        of the caller and the append are one step. Returns false, and appends nothing, when the
        count differs or another process has the file open.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory)] [string] $Path, [Parameter(Mandatory)] [string] $Line, [Parameter(Mandatory)] [int] $ExpectedCount)

    $fullPath = [System.IO.Path]::GetFullPath($Path, (Get-Location).ProviderPath)
    $null = New-Item -Path ([System.IO.Path]::GetDirectoryName($fullPath)) -ItemType Directory -Force
    try {
        $stream = [System.IO.FileStream]::new($fullPath, [System.IO.FileMode]::OpenOrCreate, [System.IO.FileAccess]::ReadWrite, [System.IO.FileShare]::None)
    } catch [System.IO.IOException] {
        return $false
    }
    try {
        $text = [System.IO.StreamReader]::new($stream).ReadToEnd()
        $count = [regex]::Matches($text, '[^\n]*\n|[^\n]+\z').Count
        if ($count -ne $ExpectedCount) { return $false }
        $separator = if ($text -and -not $text.EndsWith("`n")) { "`n" } else { '' }
        $bytes = [System.Text.UTF8Encoding]::new($false).GetBytes("$separator$Line`n")
        $stream.Write($bytes, 0, $bytes.Length)
        return $true
    } finally { $stream.Dispose() }
}

function Get-UxPenpotJournalPath {
    <#
    .SYNOPSIS
        Return the journal path of a workflow slug, or throw when the slug is not kebab-case.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowEmptyString()] [string] $WorkflowSlug)

    if (-not (Test-UxPattern -Value $WorkflowSlug -Form Slug)) { throw "WorkflowSlug must be kebab-case; found '$WorkflowSlug'." }
    return "artifacts/orchestration/ux-penpot/$WorkflowSlug.journal.jsonl"
}

function Read-UxPenpotJournal {
    <#
    .SYNOPSIS
        Return the parsed records of a workflow's journal, in order.
    .DESCRIPTION
        A line that is not a JSON object is an error that names its number. It is never skipped,
        because the skipped record could be the one that holds the lock.
    #>
    [CmdletBinding()]
    [OutputType([object[]])]
    param([Parameter(Mandatory)] [AllowEmptyString()] [string] $WorkflowSlug)

    $path = Get-UxPenpotJournalPath -WorkflowSlug $WorkflowSlug
    $records = [System.Collections.Generic.List[object]]::new()
    foreach ($line in (Read-UxPenpotJournalLine -Path $path)) {
        $record = ConvertFrom-UxJsonByte -Byte ([System.Text.Encoding]::UTF8.GetBytes($line))
        if ($null -eq $record) { throw "Line $($records.Count + 1) of $path is not a JSON object." }
        $records.Add($record)
    }
    return , $records.ToArray()
}

function ConvertTo-UxPenpotCanonicalJson {
    <#
    .SYNOPSIS
        Return compact JSON with ordinally sorted keys, so equal values give equal text.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] [AllowEmptyString()] [AllowEmptyCollection()] [object] $Value)

    if (Test-UxObject -Value $Value) {
        $names = [string[]]@(if ($Value -is [System.Collections.IDictionary]) { $Value.PSBase.Keys } else { $Value.PSObject.Properties | ForEach-Object { $_.Name } })
        [array]::Sort($names, [System.StringComparer]::Ordinal)
        $member = foreach ($name in $names) { "$(ConvertTo-Json -InputObject $name -Compress):$(ConvertTo-UxPenpotCanonicalJson -Value (Get-UxField -InputObject $Value -Name $name))" }
        return "{$($member -join ',')}"
    }
    if (Test-UxList -Value $Value) {
        $item = foreach ($entry in $Value) { ConvertTo-UxPenpotCanonicalJson -Value $entry }
        return "[$($item -join ',')]"
    }
    return ConvertTo-Json -InputObject $Value -Compress
}

function Get-UxPenpotOperationId {
    <#
    .SYNOPSIS
        Return the deterministic op_id of a write: SHA-256 of its slug, target, kind, and payload.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [string] $WorkflowSlug,
        [Parameter(Mandatory)] [object] $Target,
        [Parameter(Mandatory)] [string] $Kind,
        [Parameter(Mandatory)] [AllowNull()] [object] $Payload
    )

    $id = @{}
    foreach ($name in 'file_id', 'page_id', 'board_id') { $id[$name] = Get-UxField -InputObject $Target -Name $name }
    $text = ConvertTo-UxPenpotCanonicalJson -Value @{ workflow_slug = $WorkflowSlug; target = $id; kind = $Kind; payload = $Payload }
    return Get-UxByteSha256 -Byte ([System.Text.Encoding]::UTF8.GetBytes($text))
}

function Get-UxPenpotOpenOperation {
    <#
    .SYNOPSIS
        Return the record that holds the lock of a Penpot file, or null when no write is open.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param([AllowEmptyCollection()] [object[]] $Journal, [string] $FileId)

    # A planned record changes no lock, so it can neither open nor hide an open write.
    $last = $Journal | Where-Object { $_.state -cin 'dispatched', 'unknown', 'confirmed', 'failed' -and $_.target.file_id -ceq $FileId } | Select-Object -Last 1
    if ($null -ne $last -and $last.state -cin 'dispatched', 'unknown') { return $last }
    return $null
}

function Test-UxPenpotDispatchLimit {
    <#
    .SYNOPSIS
        Return true when a write was dispatched as often as allowed, counted over all sessions.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowEmptyCollection()] [object[]] $Journal, [string] $OperationId)

    return @($Journal | Where-Object { $_.op_id -ceq $OperationId -and $_.state -ceq 'dispatched' }).Count -ge $script:DispatchLimit
}

function New-UxPenpotStep {
    <#
    .SYNOPSIS
        Return one next step: an action, or a blocking code with its message.
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Pure in-memory factory that changes no system state.')]
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([string] $Action, [string] $Code, [string] $Message, [string] $OperationId, [AllowNull()] [object] $Record)

    return [pscustomobject]@{
        Action  = if ($Code) { $null } else { $Action }
        Code    = if ($Code) { $Code } else { $null }
        Message = if ($Message) { $Message } else { $null }
        OpId    = if ($OperationId) { $OperationId } else { $null }
        Marker  = if (-not $Code -and $Action -cin 'dispatch', 'probe') { "ux-op-id=$OperationId" } else { $null }
        Record  = $Record
    }
}

function Get-UxPenpotNextAction {
    <#
    .SYNOPSIS
        Return what the agent may do next for one write.
    .PARAMETER Journal
        Records of Read-UxPenpotJournal.
    .PARAMETER Operation
        Object with workflow_slug, kind, target, and payload.
    .PARAMETER SessionId
        Calling session.
    .OUTPUTS
        PSCustomObject with Action (verify_scope, dispatch, probe, or none) or Code, and Message,
        OpId, and Marker, the plugin data that the write must set on every shape.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]] $Journal,
        [Parameter(Mandatory)] [object] $Operation,
        [Parameter(Mandatory)] [string] $SessionId
    )

    if (-not (Test-UxPenpotWrite -Kind $Operation.kind -Target $Operation.target)) { return New-UxPenpotStep -Code 'PENPOT_UNSUPPORTED_OPERATION' -Message 'Only create and property-change are offered, on an explicit file_id, page_id, and board_id.' }
    $target = $Operation.target
    $id = Get-UxPenpotOperationId -WorkflowSlug $Operation.workflow_slug -Target $target -Kind $Operation.kind -Payload $Operation.payload

    $open = Get-UxPenpotOpenOperation -Journal $Journal -FileId (Get-UxField -InputObject $target -Name 'file_id')
    if ($open) {
        if ($open.session_id -cne $SessionId -or $open.op_id -cne $id) { return New-UxPenpotStep -OperationId $id -Code 'PENPOT_WRITE_LOCKED' -Message "The write $($open.op_id) of session $($open.session_id) is open on this file." }
        if ($open.state -ceq 'unknown' -and (Test-UxPenpotDispatchLimit -Journal $Journal -OperationId $id)) { return New-UxPenpotStep -OperationId $id -Code 'PENPOT_RESUME_BLOCKED' -Message 'The write is unknown after its re-dispatch; the owner decides.' }
        return New-UxPenpotStep -OperationId $id -Action 'probe'
    }
    if ($Journal | Where-Object { $_.op_id -ceq $id -and $_.state -ceq 'confirmed' }) { return New-UxPenpotStep -OperationId $id -Action 'none' -Message 'The write is already confirmed.' }

    $scope = $Journal | Where-Object { $_.state -ceq 'scope_verified' } | Select-Object -Last 1
    if ($null -eq $scope) { return New-UxPenpotStep -OperationId $id -Action 'verify_scope' }
    foreach ($name in 'file_id', 'page_id', 'board_id') {
        if ($scope.target[$name] -cne (Get-UxField -InputObject $target -Name $name)) { return New-UxPenpotStep -OperationId $id -Code 'PENPOT_SCOPE_MISMATCH' -Message "The last verified scope has another $name." }
    }
    return New-UxPenpotStep -OperationId $id -Action 'dispatch'
}

function Get-UxPenpotRecordRefusal {
    <#
    .SYNOPSIS
        Return the code that refuses a new record, or null when it may be appended.
    .DESCRIPTION
        Throws for a record that no correct caller sends: an unlisted state, an outcome without an open write, or a new
        dispatch of a confirmed one.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowEmptyCollection()] [object[]] $Journal, [hashtable] $Record)

    $state = $Record.state
    if ($state -cnotin 'scope_verified', 'export_verified', 'planned', 'dispatched', 'unknown', 'confirmed', 'failed') { throw "The record state '$state' is not a journal state." }
    if ($state -cin 'scope_verified', 'export_verified') { return $null }
    if (-not (Test-UxPenpotWrite -Kind $Record.kind -Target $Record.target)) { return 'PENPOT_UNSUPPORTED_OPERATION' }
    if ($state -ceq 'planned') { return $null }

    $open = Get-UxPenpotOpenOperation -Journal $Journal -FileId (Get-UxField -InputObject $Record.target -Name 'file_id')
    $isSameWrite = $open -and $open.op_id -ceq $Record.op_id
    $isHolder = $isSameWrite -and $open.session_id -ceq $Record.session_id
    if ($state -cne 'dispatched') {
        if (-not $isSameWrite) { throw "The write $($Record.op_id) is not open, so a $state record cannot be appended." }
        # Only an unknown record moves the lock to another session.
        if ($state -cne 'unknown' -and -not $isHolder) { return 'PENPOT_WRITE_LOCKED' }
        return $null
    }
    if (-not $open) {
        if ($Journal | Where-Object { $_.op_id -ceq $Record.op_id -and $_.state -ceq 'confirmed' }) { throw "The write $($Record.op_id) is already confirmed and is not dispatched again." }
        return $null
    }
    if (-not $isHolder) { return 'PENPOT_WRITE_LOCKED' }
    if (Test-UxPenpotDispatchLimit -Journal $Journal -OperationId $Record.op_id) { return 'PENPOT_RESUME_BLOCKED' }
    if ($open.state -cne 'unknown') { return 'PENPOT_WRITE_LOCKED' }
    return $null
}

function Add-UxPenpotJournalRecord {
    <#
    .SYNOPSIS
        Append one state transition, or return the code of the lock rule that refuses it.
    .PARAMETER WorkflowSlug
        Kebab-case workflow slug.
    .PARAMETER Record
        Table with state, target, session_id, and source, and for a write op_id, kind, and payload.
        An optional detail is a table. recorded_at is set here.
    .PARAMETER Clock
        Scriptblock that returns the current time.
    .OUTPUTS
        PSCustomObject with Appended and Code.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $WorkflowSlug,
        [Parameter(Mandatory)] [hashtable] $Record,
        [scriptblock] $Clock = { [datetime]::UtcNow }
    )

    $journal = Read-UxPenpotJournal -WorkflowSlug $WorkflowSlug
    $code = Get-UxPenpotRecordRefusal -Journal $journal -Record $Record
    if ($code) { return [pscustomobject]@{ Appended = $false; Code = $code } }

    $target = @{}
    foreach ($name in 'file_id', 'page_id', 'board_id') { $target[$name] = Get-UxField -InputObject $Record.target -Name $name }
    $full = @{ target = $target; detail = if ($Record['detail']) { $Record['detail'] } else { @{} }; recorded_at = (Get-UxClockInstant -Clock $Clock).ToString('yyyy-MM-ddTHH:mm:ssZ', [cultureinfo]::InvariantCulture) }
    foreach ($name in 'op_id', 'state', 'kind', 'session_id', 'source', 'payload') { $full[$name] = $Record[$name] }

    $path = Get-UxPenpotJournalPath -WorkflowSlug $WorkflowSlug
    if (-not $PSCmdlet.ShouldProcess($path, "Append $($Record.state)")) { return [pscustomobject]@{ Appended = $false; Code = $null } }
    $appended = Add-UxPenpotJournalLine -Path $path -Line (ConvertTo-UxPenpotCanonicalJson -Value $full) -ExpectedCount $journal.Count
    return [pscustomobject]@{ Appended = $appended; Code = if ($appended) { $null } else { 'PENPOT_WRITE_LOCKED' } }
}

function Get-UxPenpotRecordSource {
    <#
    .SYNOPSIS
        Return the source of a record that is made without an observation.
    .DESCRIPTION
        It is the source of the write's latest record, else of the latest verified scope, else fixture.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [object[]] $Journal, [Parameter(Mandatory)] [string] $OperationId)

    $last = $Journal | Where-Object { $_.op_id -ceq $OperationId } | Select-Object -Last 1
    if ($null -eq $last) { $last = $Journal | Where-Object { $_.state -ceq 'scope_verified' } | Select-Object -Last 1 }
    if ($null -eq $last) { return 'fixture' }
    return $last.source
}

function Test-UxPenpotValueMatch {
    <#
    .SYNOPSIS
        Return true when a value read back from Penpot is the journaled value.
    .DESCRIPTION
        Two numbers match within $script:ReadBackNumberTolerance, at any depth of a list or an
        object. Every other value is compared exactly.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] [object] $Expected, [AllowNull()] [object] $Actual)

    if ((ConvertTo-UxPenpotCanonicalJson -Value $Expected) -ceq (ConvertTo-UxPenpotCanonicalJson -Value $Actual)) { return $true }
    $numberTypes = [int], [long], [double], [decimal]
    if ($null -ne $Expected -and $null -ne $Actual -and $Expected.GetType() -in $numberTypes -and $Actual.GetType() -in $numberTypes) {
        return [math]::Abs([double] $Expected - [double] $Actual) -le $script:ReadBackNumberTolerance
    }
    if ((Test-UxList -Value $Expected) -and (Test-UxList -Value $Actual)) {
        if ($Expected.Count -ne $Actual.Count) { return $false }
        for ($index = 0; $index -lt $Expected.Count; $index++) {
            if (-not (Test-UxPenpotValueMatch -Expected $Expected[$index] -Actual $Actual[$index])) { return $false }
        }
        return $true
    }
    if ((Test-UxObject -Value $Expected) -and (Test-UxObject -Value $Actual)) {
        $names, $actualNames = foreach ($table in $Expected, $Actual) {
            , [string[]]@(if ($table -is [System.Collections.IDictionary]) { $table.PSBase.Keys } else { $table.PSObject.Properties | ForEach-Object { $_.Name } })
        }
        if ($names.Count -ne $actualNames.Count) { return $false }
        foreach ($name in $names) {
            if (-not (Test-UxField -InputObject $Actual -Name $name)) { return $false }
            if (-not (Test-UxPenpotValueMatch -Expected (Get-UxField -InputObject $Expected -Name $name) -Actual (Get-UxField -InputObject $Actual -Name $name))) { return $false }
        }
        return $true
    }
    return $false
}

function Compare-UxPenpotReadBack {
    <#
    .SYNOPSIS
        Compare board shapes with a journaled payload; return full, none, partial, or unreadable.
    .DESCRIPTION
        The compared items are each property value of a payload shape and, for a create, its name.
        Full needs one separate board shape per payload shape, so an older shape with the same
        name cannot stand in for a missing one.

        Two numbers that differ by 0.001 or less are equal, at any depth of a property, because
        Penpot reads numbers back with floating-point noise. A change of 0.001 or less therefore
        cannot be told apart from the old value. Every other value is compared exactly.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] [object] $ReadBack, [AllowNull()] [object] $Payload, [string] $Kind)

    $wanted = Get-UxField -InputObject $Payload -Name 'shapes'
    foreach ($list in $ReadBack, $wanted) {
        if (-not (Test-UxList -Value $list)) { return 'unreadable' }
        foreach ($shape in $list) {
            if (-not (Test-UxNonEmptyString -Value (Get-UxField -InputObject $shape -Name 'name')) -or -not (Test-UxObject -Value (Get-UxField -InputObject $shape -Name 'properties'))) { return 'unreadable' }
        }
    }

    $free = [System.Collections.Generic.List[object]]::new([object[]] $ReadBack)
    $itemCount = $foundCount = 0
    $isFull = $true
    foreach ($shape in $wanted) {
        $names = @($shape.properties.PSBase.Keys)
        $itemCount += $names.Count + [int] ($Kind -ceq 'create')
        $holder = $null
        foreach ($candidate in @($free | Where-Object { $_.name -ceq $shape.name })) {
            $held = @($names | Where-Object { (Test-UxField -InputObject $candidate.properties -Name $_) -and (Test-UxPenpotValueMatch -Expected $shape.properties[$_] -Actual $candidate.properties[$_]) })
            $foundCount += $held.Count + [int] ($Kind -ceq 'create')
            if ($held.Count -eq $names.Count) { $holder = $candidate }
        }
        if ($holder) { $null = $free.Remove($holder) } else { $isFull = $false }
    }
    # A payload without a comparable item proves nothing in either direction.
    if ($itemCount -eq 0) { return 'unreadable' }
    if ($isFull) { return 'full' }
    if ($foundCount -eq 0) { return 'none' }
    return 'partial'
}

function Resolve-UxPenpotResume {
    <#
    .SYNOPSIS
        Decide how the open write of a Penpot file continues, from any session.
    .DESCRIPTION
        The first call records unknown for the calling session, which takes the lock, and releases
        only a read-only probe. The next call of that session evaluates the probe observation: a
        found marker confirms the write, and a missing one releases the single re-dispatch. A marker
        list with a value that is not an op_id proves neither. When plugin data is unavailable, the
        board contents are compared with the payload instead. A probe of another file, page, or board
        is refused, because it says nothing about this write. A block returns no outcome record, so
        the write stays open until the owner decides.
    .PARAMETER Journal
        Records of Read-UxPenpotJournal.
    .PARAMETER FileId
        Penpot file whose open write is resumed.
    .PARAMETER SessionId
        Calling session.
    .PARAMETER ProbeObservation
        Optional observation with marker_op_ids or read_back.
    .OUTPUTS
        PSCustomObject with Action (probe, dispatch, or none) or Code, Message, OpId, Marker, and
        Record, the record that the caller must append, or null.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]] $Journal,
        [Parameter(Mandatory)] [string] $FileId,
        [Parameter(Mandatory)] [string] $SessionId,
        [AllowNull()] [object] $ProbeObservation
    )

    $open = Get-UxPenpotOpenOperation -Journal $Journal -FileId $FileId
    if ($null -eq $open) { return New-UxPenpotStep -Action 'none' -Message 'No write is open on this file.' }
    $id = $open.op_id
    $isFallback = @($Journal | Where-Object { $_.op_id -ceq $id -and $_.detail['tagging'] -ceq 'unavailable' }).Count -gt 0 -or (Get-UxField -InputObject $ProbeObservation -Name 'tagging') -ceq 'unavailable'
    $record = @{ op_id = $id; state = 'unknown'; kind = $open.kind; target = $open.target; payload = $open.payload; session_id = $SessionId; source = $open.source; detail = @{} }
    if ($isFallback) { $record.detail.digest_comparison = 'not_performed' }

    if (Test-UxPenpotDispatchLimit -Journal $Journal -OperationId $id) { return New-UxPenpotStep -OperationId $id -Record $record -Code 'PENPOT_RESUME_BLOCKED' -Message 'The write is unknown after its re-dispatch; the owner decides.' }
    if ($null -eq $ProbeObservation -or $open.state -cne 'unknown' -or $open.session_id -cne $SessionId) { return New-UxPenpotStep -OperationId $id -Record $record -Action 'probe' }

    $seen = ConvertTo-UxPenpotClassification -Observation $ProbeObservation
    if ($seen.Ok) {
        $scope = Test-UxPenpotScope -Observation $ProbeObservation -Target $open.target
        if (-not $scope.Ok) { return New-UxPenpotStep -OperationId $id -Code $scope.Code -Message $scope.Message }
    }
    $outcome = 'unreadable'
    if ($seen.Ok -and $isFallback) {
        $outcome = Compare-UxPenpotReadBack -ReadBack (Get-UxField -InputObject $ProbeObservation -Name 'read_back') -Payload $open.payload -Kind $open.kind
    } elseif ($seen.Ok) {
        $marker = Get-UxField -InputObject $ProbeObservation -Name 'marker_op_ids'
        $isMarkerList = (Test-UxList -Value $marker) -and @($marker | Where-Object { -not (Test-UxPattern -Value $_ -Form Sha256) }).Count -eq 0
        if ($isMarkerList) { $outcome = if ($marker -ccontains $id) { 'full' } else { 'none' } }
    }
    if ($outcome -ceq 'none') { return New-UxPenpotStep -OperationId $id -Action 'dispatch' }
    if ($outcome -cne 'full') { return New-UxPenpotStep -OperationId $id -Code 'PENPOT_RESUME_BLOCKED' -Message "The probe is $outcome, so it proves neither a finished nor a missing write; the owner decides." }
    $record.state = 'confirmed'
    $record.source = $seen.Source
    foreach ($name in $seen.Detail.Keys) { $record.detail[$name] = $seen.Detail[$name] }
    return New-UxPenpotStep -OperationId $id -Record $record -Action 'none' -Message 'The write is present on the board.'
}

Export-ModuleMember -Function @(
    'Read-UxPenpotJournalLine', 'Add-UxPenpotJournalLine', 'Read-UxPenpotJournal', 'Get-UxPenpotOperationId', 'Get-UxPenpotNextAction'
    'Add-UxPenpotJournalRecord', 'Get-UxPenpotRecordSource', 'Resolve-UxPenpotResume'
)
