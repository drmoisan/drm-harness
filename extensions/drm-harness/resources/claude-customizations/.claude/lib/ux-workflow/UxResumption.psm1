<#
.SYNOPSIS
    Resumption report of the UX workflow library (issue #1326).

.NOTES
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot 'UxCommon.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot 'UxManifest.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot 'UxApprovalRecord.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot 'UxGateState.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot 'UxBlockedReason.psm1') -ErrorAction Stop

function Get-UxStateFieldDefect {
    <#
    .SYNOPSIS
        Return the first state field the report needs that is absent or malformed, or null.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [hashtable] $State)

    foreach ($name in 'stage', 'repository', 'workflow_slug', 'blocked_reason', 'next_action') {
        if (-not (Test-UxNonEmptyString -Value (Get-UxField -InputObject $State -Name $name))) { return $name }
    }
    foreach ($name in 'remaining_questions', 'target_refs') {
        if (-not (Test-UxNonEmptyStringList -Value (Get-UxField -InputObject $State -Name $name))) { return $name }
    }
    return $null
}

function Get-UxResumptionReport {
    <#
    .SYNOPSIS
        Reread a UX run and report its decisions, blocker, and missing or changed evidence.
    .DESCRIPTION
        Validates the record of every approved gate and recomputes its manifest against the hash in
        the state. A record file that is absent or is not a JSON object is a decision with Valid
        false and RECORD_MALFORMED; an absent file is also listed in MissingPaths. A missing or
        invalid state raises an error that names the state path.
    .PARAMETER StatePath
        The state path, normally artifacts/orchestration/ux-state.json.
    .PARAMETER ByteReader
        Scriptblock that takes a path and returns its raw bytes, or null when it is unreadable.
    .PARAMETER Clock
        Scriptblock that returns the current time; passed to Test-UxApprovalRecord.
    .PARAMETER ReceiptLookup
        Scriptblock that takes receipt_sha256 and session and returns the receipt or null.
    .PARAMETER AllowFixture
        Accept records marked fixture: true. Tests only.
    .OUTPUTS
        PSCustomObject with Stage, Decisions, RemainingQuestions, TargetRefs, PendingDecision,
        Blockers, MissingPaths, ChangedPaths, StaleGates, and NextAction. StaleGates names each gate
        whose status is stale or whose approval evidence is not current.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [string] $StatePath,
        [Parameter(Mandatory)] [scriptblock] $ByteReader,
        [Parameter(Mandatory)] [scriptblock] $Clock,
        [Parameter(Mandatory)] [scriptblock] $ReceiptLookup,
        [switch] $AllowFixture
    )

    $read = Read-UxStateDocument -StatePath $StatePath -ByteReader $ByteReader
    if ($null -eq $read.State) { throw "$($read.ReasonCode): $($read.Detail)." }
    $state = $read.State
    $defect = Get-UxStateFieldDefect -State $state
    if ($defect) { throw "STATE_MALFORMED: $defect of $StatePath is missing or malformed." }
    $classification = Get-UxBlockerClassification -BlockedReason $state['blocked_reason']

    $decisions = [System.Collections.Generic.List[object]]::new()
    $missing = [System.Collections.Generic.List[string]]::new()
    $changed = [System.Collections.Generic.List[string]]::new()
    $stale = [System.Collections.Generic.List[string]]::new()
    $gateState = (Get-UxGateState -State $state).Gates
    foreach ($gate in Get-UxGateName) {
        if ($gateState[$gate].Status -ceq 'stale') { $stale.Add($gate) }
        if (-not $gateState[$gate].Approved) { continue }
        $value = $state['gates'][$gate]
        $recordPath = Get-UxField -InputObject $value -Name 'approval_record_path'
        $manifestPath = ConvertTo-UxManifestPath -RecordPath $recordPath
        $byte = Read-UxByte -Path $recordPath -ByteReader $ByteReader
        $record = if ($null -ne $byte) { ConvertFrom-UxJsonByte -Byte $byte }
        $option = Get-UxField -InputObject $record -Name 'option'
        $check = Test-UxApprovalRecord -Record $record -ExpectedRepository $state['repository'] -ExpectedWorkflowSlug $state['workflow_slug'] -ExpectedGate $gate `
            -ExpectedOption "$option" -ManifestPath $manifestPath -ReceiptLookup $ReceiptLookup -ByteReader $ByteReader -Clock $Clock -AllowFixture:$AllowFixture
        $decisions.Add([pscustomobject]@{ Gate = $gate; RecordPath = $recordPath; Option = $option; Valid = $check.Valid; ReasonCode = $check.ReasonCode })

        $manifest = Test-UxApprovalManifestCurrent -ManifestPath $manifestPath -ExpectedSha256 (Get-UxField -InputObject $value -Name 'manifest_sha256') -ByteReader $ByteReader
        if (-not $manifest.Current) { $stale.Add($gate) }
        if ($null -eq $byte -and $recordPath) { $missing.Add($recordPath) }
        $missing.AddRange([string[]]@($manifest.MissingPaths))
        $changed.AddRange([string[]]@($manifest.ChangedPaths))
    }
    return [pscustomobject]@{
        Stage              = $state['stage']
        Decisions          = $decisions.ToArray()
        RemainingQuestions = [string[]] $state['remaining_questions']
        TargetRefs         = [string[]] $state['target_refs']
        PendingDecision    = Get-UxField -InputObject $state -Name 'pending_decision'
        Blockers           = @([pscustomobject]@{ BlockedReason = $state['blocked_reason']; Classification = $classification; Detail = (Get-UxField -InputObject $state -Name 'blocker_detail') })
        MissingPaths       = [string[]]@($missing | Where-Object { $_ } | Select-Object -Unique)
        ChangedPaths       = [string[]]@($changed | Where-Object { $_ } | Select-Object -Unique)
        StaleGates         = $stale.ToArray()
        NextAction         = $state['next_action']
    }
}

Export-ModuleMember -Function @('Get-UxResumptionReport')
