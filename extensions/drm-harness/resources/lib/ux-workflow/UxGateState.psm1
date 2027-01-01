<#
.SYNOPSIS
    Gate-state queries, invalidation, and readiness of the UX workflow library (issue #1326).

.DESCRIPTION
    Reads ux-state (schema S1) content. Only the status approved counts as approved; stale and
    reopened do not. The permitted scope is production when G4 is approved, preview when G3 is
    approved and G4 is not, and none otherwise. No function changes the state or writes a file.

.NOTES
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot 'UxCommon.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot 'UxManifest.psm1') -ErrorAction Stop

$script:GateStatus = [string[]]@('not_started', 'in_review', 'approved', 'stale', 'reopened')
$script:MaterialCode = @{
    MANIFEST_MISSING            = 'REVIEW_MATERIAL_MISSING'
    MANIFEST_MALFORMED          = 'REVIEW_MATERIAL_MISSING'
    ENTRY_MISSING               = 'REVIEW_MATERIAL_MISSING'
    PENPOT_EXPORT_MISSING       = 'REVIEW_MATERIAL_MISSING'
    MANIFEST_HASH_MISMATCH      = 'REVIEW_MATERIAL_CHANGED'
    ENTRY_HASH_MISMATCH         = 'REVIEW_MATERIAL_CHANGED'
    PENPOT_EXPORT_HASH_MISMATCH = 'REVIEW_MATERIAL_CHANGED'
}

function Get-UxGateField {
    <#
    .SYNOPSIS
        Return one field of one gate of a state, or null when it is absent.
    #>
    [CmdletBinding()]
    [OutputType([object])]
    param([Parameter(Mandatory)] [hashtable] $State, [Parameter(Mandatory)] [string] $Gate, [Parameter(Mandatory)] [string] $Name)

    $gates = Get-UxField -InputObject $State -Name 'gates'
    return Get-UxField -InputObject (Get-UxField -InputObject $gates -Name $Gate) -Name $Name
}

function Get-UxGateState {
    <#
    .SYNOPSIS
        Return the status and approval of each gate and the run-level permitted scope.
    .PARAMETER State
        The parsed ux-state content.
    .PARAMETER Gate
        Return only this gate, G1 to G4. The permitted scope stays run-level.
    .OUTPUTS
        PSCustomObject with Gates, an ordered dictionary of gate name to Status and Approved, and
        PermittedScope: none, preview, or production.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [hashtable] $State,
        [ValidatePattern('^G[1-4]\z', Options = 'None')] [string] $Gate
    )

    $gates = [ordered]@{}
    foreach ($name in Get-UxGateName) {
        $status = Get-UxGateField -State $State -Gate $name -Name 'status'
        $gates[$name] = [pscustomobject]@{ Status = $status; Approved = ($status -is [string] -and $status -ceq 'approved') }
    }
    $scope = if ($gates['G4'].Approved) { 'production' } elseif ($gates['G3'].Approved) { 'preview' } else { 'none' }
    if ($PSBoundParameters.ContainsKey('Gate')) { $gates = [ordered]@{ $Gate = $gates[$Gate] } }
    return [pscustomobject]@{ Gates = $gates; PermittedScope = $scope }
}

function ConvertTo-UxStateRefusal {
    <#
    .SYNOPSIS
        Return the result of an unusable state file.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [string] $Code, [Parameter(Mandatory)] [string] $Detail)

    return [pscustomobject]@{ State = $null; ReasonCode = $Code; Detail = $Detail }
}

function Read-UxStateDocument {
    <#
    .SYNOPSIS
        Read ux-state.json once and return its content, or the reason it is unusable.
    .DESCRIPTION
        Private to the library. ReasonCode is STATE_MISSING, STATE_MALFORMED, or null.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [string] $StatePath, [Parameter(Mandatory)] [scriptblock] $ByteReader)

    $byte = Read-UxByte -Path $StatePath -ByteReader $ByteReader
    if ($null -eq $byte) { return ConvertTo-UxStateRefusal 'STATE_MISSING' "$StatePath is unreadable" }
    $state = ConvertFrom-UxJsonByte -Byte $byte
    if ($null -eq $state) { return ConvertTo-UxStateRefusal 'STATE_MALFORMED' "$StatePath is not a JSON object" }
    $type = Get-UxField -InputObject $state -Name 'artifact_type'
    if ($type -isnot [string] -or $type -cne 'ux-state') { return ConvertTo-UxStateRefusal 'STATE_MALFORMED' "the artifact_type of $StatePath is not ux-state" }
    $gates = Get-UxField -InputObject $state -Name 'gates'
    if ($gates -isnot [hashtable] -or $gates.PSBase.Count -ne 4) { return ConvertTo-UxStateRefusal 'STATE_MALFORMED' "the gates of $StatePath must be exactly G1 to G4" }
    foreach ($name in Get-UxGateName) {
        $status = Get-UxGateField -State $state -Gate $name -Name 'status'
        if ($status -isnot [string] -or $script:GateStatus -cnotcontains $status) { return ConvertTo-UxStateRefusal 'STATE_MALFORMED' "gate $name of $StatePath is missing or has an invalid status" }
    }
    return [pscustomobject]@{ State = $state; ReasonCode = $null; Detail = $null }
}

function Read-UxGateState {
    <#
    .SYNOPSIS
        Read ux-state.json through the byte reader and return its gate state.
    .DESCRIPTION
        Refuses with STATE_MISSING (unreadable) or STATE_MALFORMED (not a JSON object, another
        artifact type, or gates that are not exactly G1 to G4 with a valid status).
    .PARAMETER StatePath
        The state path, normally artifacts/orchestration/ux-state.json.
    .PARAMETER ByteReader
        Scriptblock that takes a path and returns its raw bytes, or null when it is unreadable.
    .PARAMETER Gate
        Return only this gate, G1 to G4.
    .OUTPUTS
        PSCustomObject with Found, ReasonCode (null when found), Gates (null when refused),
        PermittedScope (none when refused), and NextAction, which is the state's own next_action
        when the state is found.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [string] $StatePath,
        [Parameter(Mandatory)] [scriptblock] $ByteReader,
        [ValidatePattern('^G[1-4]\z', Options = 'None')] [string] $Gate
    )

    $read = Read-UxStateDocument -StatePath $StatePath -ByteReader $ByteReader
    if ($null -eq $read.State) {
        return [pscustomobject]@{ Found = $false; ReasonCode = $read.ReasonCode; Gates = $null; PermittedScope = 'none'; NextAction = "Restore or correct the UX run state: $($read.Detail)." }
    }
    $filter = @{}
    if ($PSBoundParameters.ContainsKey('Gate')) { $filter.Gate = $Gate }
    $result = Get-UxGateState -State $read.State @filter
    return [pscustomobject]@{ Found = $true; ReasonCode = $null; Gates = $result.Gates; PermittedScope = $result.PermittedScope; NextAction = (Get-UxField -InputObject $read.State -Name 'next_action') }
}

function Get-UxCurrentApproval {
    <#
    .SYNOPSIS
        Return the current approval of each gate with its tags, paths, and manifest content.
    .DESCRIPTION
        The current record of a gate is the supplied record with that gate and with the manifest
        hash the state holds for it; every other record is ignored. Stale is true when the manifest
        is unreadable, is malformed, or has another hash.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [hashtable] $State,
        [Parameter(Mandatory)] [AllowEmptyCollection()] [hashtable[]] $ApprovalRecords,
        [Parameter(Mandatory)] [scriptblock] $ByteReader
    )

    foreach ($gate in Get-UxGateName) {
        $sha256 = Get-UxGateField -State $State -Gate $gate -Name 'manifest_sha256'
        if ($null -eq $sha256) { continue }
        $record = $ApprovalRecords | Where-Object {
            (Get-UxField -InputObject $_ -Name 'gate') -ceq $gate -and (Get-UxField -InputObject $_ -Name 'manifest_sha256') -ceq $sha256
        } | Select-Object -First 1
        if ($null -eq $record) { continue }
        $recordPath = Get-UxGateField -State $State -Gate $gate -Name 'approval_record_path'
        $manifestPath = ConvertTo-UxManifestPath -RecordPath $recordPath
        $read = Read-UxApprovalManifest -ManifestPath $manifestPath -ByteReader $ByteReader
        $listed = @(
            if ($null -ne $read.Manifest) {
                foreach ($entry in $read.Manifest['entries']) { $entry['path'] }
                foreach ($item in $read.Manifest['penpot']) { $item['export_path'] }
            }
        )
        [pscustomobject]@{
            Gate         = $gate
            RecordPath   = $recordPath
            ManifestPath = $manifestPath
            DependsOn    = [object[]] (Get-UxField -InputObject $record -Name 'depends_on')
            ListedPaths  = $listed
            Stale        = ($null -eq $read.Manifest -or $read.Sha256 -ne $sha256)
        }
    }
}

function Get-UxInvalidatedGates {
    <#
    .SYNOPSIS
        Return the gates, approvals, and corrections that a set of changed inputs and paths causes.
    .DESCRIPTION
        A gate is reopened when its current record depends on a changed input tag, when its approval
        is stale, or when it depends on a reopened gate. An approval is stale when its manifest
        lists a changed path, is unreadable or malformed, or has another hash. A changed tag or path
        that no current record or manifest names is returned as a correction and reopens nothing.
    .PARAMETER State
        The parsed ux-state content. It is not modified.
    .PARAMETER ApprovalRecords
        The parsed approval records, in any order; superseded records are ignored.
    .PARAMETER ChangedInputTags
        The changed input tags, without the input: prefix.
    .PARAMETER ChangedPaths
        The changed repository-relative paths.
    .PARAMETER ByteReader
        Scriptblock that takes a path and returns its raw bytes, or null when it is unreadable.
    .OUTPUTS
        PSCustomObject with ReopenedGates (gate names in order), StaleApprovals (Gate,
        ApprovalRecordPath, ManifestPath), and Corrections (Kind input or path, Value, and
        Materiality pending_review).
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseSingularNouns', '', Justification = 'The function name is fixed by the issue #1326 interface contract.')]
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [hashtable] $State,
        [Parameter(Mandatory)] [AllowNull()] [AllowEmptyCollection()] [hashtable[]] $ApprovalRecords,
        [Parameter(Mandatory)] [AllowNull()] [AllowEmptyCollection()] [string[]] $ChangedInputTags,
        [Parameter(Mandatory)] [AllowNull()] [AllowEmptyCollection()] [string[]] $ChangedPaths,
        [Parameter(Mandatory)] [scriptblock] $ByteReader
    )

    $approvals = @(Get-UxCurrentApproval -State $State -ApprovalRecords @($ApprovalRecords | Where-Object { $null -ne $_ }) -ByteReader $ByteReader)
    $tags = @($ChangedInputTags | Where-Object { $_ } | Select-Object -Unique)
    $paths = @($ChangedPaths | Where-Object { $_ } | Select-Object -Unique)
    $dependencies = @($approvals | ForEach-Object { $_.DependsOn })
    $listed = @($approvals | ForEach-Object { $_.ListedPaths })
    $stale = @($approvals | Where-Object { $approval = $_; $approval.Stale -or @($paths | Where-Object { $approval.ListedPaths -ccontains $_ }).Count -gt 0 })

    $reopened = [System.Collections.Generic.HashSet[string]]::new([string[]]@($stale | ForEach-Object { $_.Gate }))
    foreach ($approval in $approvals) {
        if (@($tags | Where-Object { $approval.DependsOn -ccontains "input:$_" }).Count -gt 0) { $null = $reopened.Add($approval.Gate) }
    }
    # Repeat until one pass adds no gate, because a reopened gate can reopen a later one.
    do {
        $before = $reopened.Count
        foreach ($approval in $approvals) {
            if (@($approval.DependsOn | Where-Object { $_ -is [string] -and $_.StartsWith('gate:') -and $reopened.Contains($_.Substring(5)) }).Count -gt 0) { $null = $reopened.Add($approval.Gate) }
        }
    } while ($reopened.Count -gt $before)

    $corrections = @(
        foreach ($tag in $tags) { if ($dependencies -cnotcontains "input:$tag") { [pscustomobject]@{ Kind = 'input'; Value = $tag; Materiality = 'pending_review' } } }
        foreach ($path in $paths) { if ($listed -cnotcontains $path) { [pscustomobject]@{ Kind = 'path'; Value = $path; Materiality = 'pending_review' } } }
    )
    return [pscustomobject]@{
        ReopenedGates  = [string[]]@(Get-UxGateName | Where-Object { $reopened.Contains($_) })
        StaleApprovals = @($stale | ForEach-Object { [pscustomobject]@{ Gate = $_.Gate; ApprovalRecordPath = $_.RecordPath; ManifestPath = $_.ManifestPath } })
        Corrections    = $corrections
    }
}

function Test-UxGateReadiness {
    <#
    .SYNOPSIS
        Report whether a gate can be put to the owner for a decision.
    .DESCRIPTION
        Every applicable code is returned: UPSTREAM_NOT_APPROVED, REVIEW_MATERIAL_MISSING,
        REVIEW_MATERIAL_CHANGED, BLOCKING_FINDING_OPEN, and, for G3 and G4, PROFILE_NOT_SELECTED.
        The expected manifest hash is the gate's manifest_sha256 when it is set, otherwise the
        recomputed hash of the manifest.
    .PARAMETER State
        The parsed ux-state content.
    .PARAMETER Gate
        The gate, G1 to G4.
    .PARAMETER ManifestPath
        The manifest of the review material.
    .PARAMETER ByteReader
        Scriptblock that takes a path and returns its raw bytes, or null when it is unreadable.
    .PARAMETER Profile
        The Profile value that Get-UxApplicationProfile returned; required for G3 and G4.
    .OUTPUTS
        PSCustomObject with Ready, ReasonCodes, and a non-empty NextAction.
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidAssignmentToAutomaticVariable', 'Profile', Justification = 'The parameter name is fixed by the issue #1326 interface contract.')]
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [hashtable] $State,
        [Parameter(Mandatory)] [ValidatePattern('^G[1-4]\z', Options = 'None')] [string] $Gate,
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $ManifestPath,
        [Parameter(Mandatory)] [scriptblock] $ByteReader,
        [AllowNull()] [object] $Profile
    )

    $action = [ordered]@{}
    $gateState = (Get-UxGateState -State $State).Gates
    $open = @(Get-UxGateName | Where-Object { [string]::CompareOrdinal($_, $Gate) -lt 0 -and -not $gateState[$_].Approved })
    if ($open) { $action['UPSTREAM_NOT_APPROVED'] = "Obtain the owner's approval of $($open -join ', ')." }

    $expected = Get-UxGateField -State $State -Gate $Gate -Name 'manifest_sha256'
    if ($null -eq $expected) { $expected = Get-UxApprovalManifestHash -ManifestPath $ManifestPath -ByteReader $ByteReader }
    $material = Test-UxApprovalManifestCurrent -ManifestPath $ManifestPath -ExpectedSha256 $expected -ByteReader $ByteReader
    $codes = @($material.ReasonCodes | ForEach-Object { $script:MaterialCode[$_] })
    if ($codes -ccontains 'REVIEW_MATERIAL_MISSING') { $action['REVIEW_MATERIAL_MISSING'] = "Provide the review material: $(if ($material.MissingPaths) { $material.MissingPaths -join ', ' } else { "$ManifestPath lists no valid material" })." }
    if ($codes -ccontains 'REVIEW_MATERIAL_CHANGED') { $action['REVIEW_MATERIAL_CHANGED'] = "Regenerate the manifest for the changed material: $($material.ChangedPaths -join ', ')." }

    $findings = Get-UxField -InputObject $State -Name 'blocking_findings'
    $finding = @($findings | Where-Object {
            (Get-UxField -InputObject $_ -Name 'gate') -ceq $Gate -and (Get-UxField -InputObject $_ -Name 'disposition') -ceq 'open'
        } | ForEach-Object { Get-UxField -InputObject $_ -Name 'id' })
    if ($finding) { $action['BLOCKING_FINDING_OPEN'] = "Resolve the blocking findings: $($finding -join ', ')." }
    if ($Gate -cin 'G3', 'G4' -and -not (Test-UxNonEmptyString -Value (Get-UxField -InputObject $Profile -Name 'profile_id'))) {
        $action['PROFILE_NOT_SELECTED'] = 'Ask the owner to select an application profile in .dev/ux/application-profile.json.'
    }
    $ready = $action.Count -eq 0
    return [pscustomobject]@{
        Ready       = $ready
        ReasonCodes = [string[]]@($action.Keys)
        NextAction  = if ($ready) { "Ask the owner to decide gate $Gate." } else { @($action.Values) -join ' ' }
    }
}

Export-ModuleMember -Function @('Get-UxGateState', 'Read-UxGateState', 'Get-UxInvalidatedGates', 'Test-UxGateReadiness', 'Read-UxStateDocument')
