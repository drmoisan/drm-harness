<#
.SYNOPSIS
    Run one step of the Penpot adapter and write the result as JSON (issue #1329).

.DESCRIPTION
    The agent calls the Penpot tool itself. This script tells it what is allowed next and records
    what an observation proves. It never calls Penpot and never reads MCP configuration. The output
    always holds action, code, and message. The exit code is 1 when code is set and 0 otherwise.

.PARAMETER Action
    capability, verify-scope, next, record, resume, export, or live-status.

.PARAMETER WorkflowSlug
    Kebab-case workflow slug; it names the journal.

.PARAMETER SessionId
    Calling agent session. Required for next, record, and resume, which use the write lock.

.PARAMETER ObservationPath
    JSON observation of one Penpot tool call.
    The input-file form is a .json file that holds one JSON object, in a folder under the temporary
    folder of the operating system, outside every registered worktree. The scratch rule (#1026) of
    the preimplementation gate admits such a file with no checkpoint. The gate refuses it in three
    cases: with a registered worktree under the temporary folder, on Codex through apply_patch, and
    in an epic scope. In the first two cases the step then needs a ready checkpoint of the session's
    feature. In an epic scope, no checkpoint admits the file, so the step then needs a session in a
    feature worktree with a ready checkpoint.

.PARAMETER FileId
    Explicit Penpot file.

.PARAMETER PageId
    Explicit Penpot page.

.PARAMETER BoardId
    Explicit Penpot board.

.PARAMETER Kind
    Write kind for next and record: create or property-change.

.PARAMETER PayloadPath
    JSON payload of the write for next and record, in the input-file form of ObservationPath.

.PARAMETER State
    Record state: planned, dispatched, confirmed, or failed. Only resume records unknown.

.PARAMETER OwnerDecision
    The owner's text, as the basis of a confirmed or failed record without an observation.

.PARAMETER ExportPath
    Repository-relative path of the stored SVG export.

.PARAMETER PluginDigest
    Optional SHA-256 that the plugin computed over the export.

.EXAMPLE
    pwsh -File .claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1 -Action capability -WorkflowSlug settings-redesign -ObservationPath <temporary folder>/ux-penpot/observation.json
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [ValidateSet('capability', 'verify-scope', 'next', 'record', 'resume', 'export', 'live-status')] [string] $Action,
    [Parameter(Mandatory)] [string] $WorkflowSlug,
    [string] $SessionId,
    [string] $ObservationPath,
    [string] $FileId,
    [string] $PageId,
    [string] $BoardId,
    [string] $Kind,
    [string] $PayloadPath,
    [ValidateSet('planned', 'dispatched', 'confirmed', 'failed')] [string] $State,
    [string] $OwnerDecision,
    [string] $ExportPath,
    [string] $PluginDigest
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot 'UxEvidenceCapture.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot 'UxPenpotObservation.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot 'UxPenpotJournal.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot '../ux-workflow/UxCommon.psm1') -ErrorAction Stop

function Read-UxAdapterJson {
    <#
    .SYNOPSIS
        Return the JSON object of an input file, or throw an error that names the parameter.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param([string] $Path, [string] $Name)

    if (-not $Path) { throw "-$Name is required for the action $Action." }
    $bytes = Read-UxEvidenceBytes -Path ([System.IO.Path]::GetFullPath($Path, (Get-Location).ProviderPath))
    $value = if ($null -ne $bytes) { ConvertFrom-UxJsonByte -Byte $bytes }
    if ($null -eq $value) { throw "-$Name '$Path' is absent or not a JSON object." }
    return $value
}

function Get-UxObservationRefusal {
    <#
    .SYNOPSIS
        Return the code and message that refuse an observation as the basis of a record. Code is null when it is accepted.
    .DESCRIPTION
        An outcome or an export needs a successful observation of the whole target. A failed outcome also accepts an
        error that a call returned, whose observation may leave identifiers null but may not name another file, page, or
        board. A disconnect is never accepted, because the write may have been applied before it. Neither is an
        observation without a tool call or without an outcome of the call, because it says nothing about the write.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([hashtable] $Observation, [hashtable] $Target, [switch] $AllowFailure)

    $result = ConvertTo-UxPenpotClassification -Observation $Observation
    if ($result.Ok) { return Test-UxPenpotScope -Observation $Observation -Target $Target }
    $ok = Get-UxField -InputObject $Observation -Name 'ok'
    $isReported = $result.ErrorText -or ($ok -is [bool] -and -not $ok)
    if (-not $AllowFailure -or -not $isReported -or $result.Code -cin 'PENPOT_DISCONNECTED', 'PENPOT_NOT_CONFIGURED') { return [pscustomobject]@{ Code = $result.Code; Message = $result.ErrorText } }
    $different = @('file_id', 'page_id', 'board_id' | Where-Object { $null -ne $Observation[$_] -and ($Observation[$_] -isnot [string] -or $Observation[$_] -cne $Target[$_]) })
    if ($different) { return [pscustomobject]@{ Code = 'PENPOT_SCOPE_MISMATCH'; Message = "The observed $($different -join ', ') differs from the target." } }
    return [pscustomobject]@{ Code = $null; Message = $null }
}

$required = @{ 'verify-scope' = @('ObservationPath'); next = @('SessionId', 'Kind'); record = @('SessionId', 'Kind', 'State'); resume = @('SessionId', 'FileId'); export = @('ExportPath') }[$Action]
foreach ($name in $required) {
    if (-not $PSBoundParameters[$name]) { throw "-$name is required for the action $Action." }
}

$target = @{ file_id = $FileId; page_id = $PageId; board_id = $BoardId }
# ValidateSet ignores letter case, and the journal rules do not.
$recordState = "$State".ToLowerInvariant()
$session = if ($SessionId) { $SessionId } else { $null }
$observation = if ($ObservationPath) { Read-UxAdapterJson -Path $ObservationPath -Name 'ObservationPath' } else { $null }
$seen = ConvertTo-UxPenpotClassification -Observation $observation
$output = [ordered]@{ action = $Action; code = $null; message = $null }

switch ($Action) {
    'capability' {
        $report = Get-UxPenpotCapability -Observation $observation
        $output.code = $report.Code
        $output.message = $report.ErrorText
        $output.state = $report.State
        $output.reason = $report.Reason
        $output.source = $report.Source
    }
    'verify-scope' {
        $scope = Test-UxPenpotScope -Observation $observation -Target $target
        $output.code = $scope.Code
        $output.message = $scope.Message
        $output.recorded = $false
        if ($scope.Ok) {
            $added = Add-UxPenpotJournalRecord -WorkflowSlug $WorkflowSlug -Record @{ state = 'scope_verified'; target = $target; session_id = $session; source = $scope.Source; detail = $seen.Detail }
            $output.code = $added.Code
            $output.recorded = $added.Appended
        }
    }
    'next' {
        $operation = @{ workflow_slug = $WorkflowSlug; kind = $Kind; target = $target; payload = Read-UxAdapterJson -Path $PayloadPath -Name 'PayloadPath' }
        $step = Get-UxPenpotNextAction -Journal (Read-UxPenpotJournal -WorkflowSlug $WorkflowSlug) -Operation $operation -SessionId $SessionId
        $output.code = $step.Code
        $output.message = $step.Message
        $output.next_action = $step.Action
        $output.op_id = $step.OpId
        $output.marker = $step.Marker
    }
    'record' {
        $payload = Read-UxAdapterJson -Path $PayloadPath -Name 'PayloadPath'
        if ($recordState -cin 'confirmed', 'failed' -and $null -eq $observation -and -not (Test-UxNonEmptyString -Value $OwnerDecision)) { throw "A $State record needs -ObservationPath or -OwnerDecision." }
        $output.recorded = $false
        $output.op_id = Get-UxPenpotOperationId -WorkflowSlug $WorkflowSlug -Target $target -Kind $Kind -Payload $payload
        $refusal = if ($recordState -cin 'confirmed', 'failed' -and $null -ne $observation) { Get-UxObservationRefusal -Observation $observation -Target $target -AllowFailure:($recordState -ceq 'failed') }
        if ($refusal -and $refusal.Code) {
            $output.code = $refusal.Code
            $output.message = $refusal.Message
        } else {
            $source = if ($null -ne $observation) { $seen.Source } else { Get-UxPenpotRecordSource -Journal (Read-UxPenpotJournal -WorkflowSlug $WorkflowSlug) -OperationId $output.op_id }
            $detail = if ($null -ne $observation) { $seen.Detail } else { @{} }
            if ($OwnerDecision) { $detail.owner_decision = $OwnerDecision }
            $added = Add-UxPenpotJournalRecord -WorkflowSlug $WorkflowSlug -Record @{ op_id = $output.op_id; state = $recordState; kind = $Kind; target = $target; payload = $payload; session_id = $SessionId; source = $source; detail = $detail }
            $output.code = $added.Code
            $output.recorded = $added.Appended
        }
    }
    'resume' {
        $step = Resolve-UxPenpotResume -Journal (Read-UxPenpotJournal -WorkflowSlug $WorkflowSlug) -FileId $FileId -SessionId $SessionId -ProbeObservation $observation
        $added = if ($step.Record) { Add-UxPenpotJournalRecord -WorkflowSlug $WorkflowSlug -Record $step.Record } else { $null }
        $output.code = $step.Code
        $output.message = $step.Message
        $output.next_action = $step.Action
        $output.op_id = $step.OpId
        $output.marker = $step.Marker
        $output.recorded = $null -ne $added -and $added.Appended
        if ($null -ne $added -and $added.Code) {
            # The journal changed after the decision, so the decision is void and resume runs again.
            $output.code = $added.Code
            $output.next_action = $output.marker = $null
        }
    }
    'export' {
        $output.entries = @()
        $output.penpot = $null
        $output.recorded = $false
        $refusal = if ($null -ne $observation) { Get-UxObservationRefusal -Observation $observation -Target $target }
        if ($refusal -and $refusal.Code) {
            $output.code = $refusal.Code
            $output.message = $refusal.Message
            break
        }
        $export = New-UxPenpotExportEntry -ExportPath $ExportPath -Target $target -PluginDigest $PluginDigest
        if ($export.Failure) {
            $output.code = $export.Failure.code
            $output.message = $export.Failure.message
            break
        }
        if ($null -ne $observation) {
            $added = Add-UxPenpotJournalRecord -WorkflowSlug $WorkflowSlug -Record @{ state = 'export_verified'; target = $target; session_id = $session; source = $seen.Source; detail = $seen.Detail }
            $output.code = $added.Code
            $output.recorded = $added.Appended
            if ($added.Code) { break }
        }
        $output.entries = $export.Entries
        $output.penpot = $export.Penpot
    }
    'live-status' {
        $status = Get-UxPenpotLiveCheckStatus -Journal (Read-UxPenpotJournal -WorkflowSlug $WorkflowSlug)
        $output.status = $status.Status
        $output.missing_prerequisite = $status.MissingPrerequisite
    }
}

if (-not $output.message) { $output.message = $null }
ConvertTo-Json -Depth 6 -InputObject $output
if ($output.code) { exit 1 }
exit 0
