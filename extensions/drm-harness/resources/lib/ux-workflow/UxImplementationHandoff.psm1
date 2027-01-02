<#
.SYNOPSIS
    Refusal decision and write of the UX implementation handoff (issue #1330).

.DESCRIPTION
    Before a handoff is written, eight checks run in a fixed order and the first failure ends the
    run: STATE_MISSING, G4_NOT_APPROVED, APPROVAL_RECORD_INVALID, UPSTREAM_GATE_NOT_CURRENT,
    MANIFEST_HASH_MISMATCH, BLOCKING_FINDING_OPEN, HANDOFF_INPUT_INCOMPLETE, and
    TARGET_EXISTS_DIFFERENT. A refusal is one line, UX_HANDOFF_REFUSED: <CODE>: <detail>, with
    repository-relative paths only.

    Each upstream contract is called through one adapter function. Every file is read through the
    ReadBytes seam, except handoff-input.json, which is read through ReadText. The time is read
    only through the Clock seam.

    When no check refuses, the writer writes the potential entry and the citation list that
    UxHandoffDocument.psm1 renders, or nothing when both exist with the same bytes.

    Limit statement: the hash and record checks are policy-level integrity checks. They are not a
    cryptographic control, and the writer consumes no receipt.

.NOTES
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot 'UxCommon.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot 'UxManifest.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot 'UxGateState.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot 'UxApprovalRecordShape.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot 'UxApprovalRecord.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot 'UxHandoffDocument.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot '../ux-approval/UxApprovalReceiptLookup.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot '../development-docs/DevelopmentDocsRoot.psm1') -ErrorAction Stop

$script:StatePath = 'artifacts/orchestration/ux-state.json'
$script:DeferredRecordCode = [string[]]@('MANIFEST_MISSING', 'MANIFEST_HASH_MISMATCH', 'MANIFEST_STALE')

function ConvertTo-UxHandoffRefusal {
    # Builds the one-line refusal; a quoted value keeps ASCII characters only.
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [string] $Code, [Parameter(Mandatory)] [string] $Detail)

    return "UX_HANDOFF_REFUSED: ${Code}: $(ConvertTo-UxHandoffAscii -Text $Detail -Inline)"
}

function Get-UxHandoffGateState {
    <#
    .SYNOPSIS
        Adapter of contract V-1: read the run state and return its content and gate states.
    .OUTPUTS
        PSCustomObject with State and Gates, both null for an unusable state, and Detail.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [hashtable] $Seam)

    $read = Read-UxStateDocument -StatePath $script:StatePath -ByteReader $Seam.ReadBytes
    $gates = if ($null -eq $read.State) { $null } else { (Get-UxGateState -State $read.State).Gates }
    return [pscustomobject]@{ State = $read.State; Gates = $gates; Detail = "$($read.ReasonCode): $($read.Detail)" }
}

function Invoke-UxHandoffManifestRecompute {
    <#
    .SYNOPSIS
        Adapter of contract V-2: recompute one manifest and every file it lists.
    .OUTPUTS
        PSCustomObject with Current, ReasonCodes, Path (the missing and changed paths, or the
        manifest path when none is named), and Manifest (null when it is malformed).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [hashtable] $Seam, [Parameter(Mandatory)] [string] $ManifestPath, [Parameter(Mandatory)] [string] $ExpectedSha256)

    $result = Test-UxApprovalManifestCurrent -ManifestPath $ManifestPath -ExpectedSha256 $ExpectedSha256 -ByteReader $Seam.ReadBytes
    $path = @(@($result.MissingPaths) + @($result.ChangedPaths) | Where-Object { $_ })
    if (-not $result.Current -and $path.Count -eq 0) { $path = @($ManifestPath) }
    $read = Read-UxApprovalManifest -ManifestPath $ManifestPath -ByteReader $Seam.ReadBytes
    return [pscustomobject]@{ Current = $result.Current; ReasonCodes = @($result.ReasonCodes); Path = $path; Manifest = $read.Manifest }
}

function Get-UxHandoffReceiptLookup {
    <#
    .SYNOPSIS
        Adapter of the receipt store: return the default lookup of the run's repository and workflow.
    .DESCRIPTION
        Used when the caller passes no ReceiptLookup. The lookup returns a receipt only when the
        repository of the state is the key of RepositoryRoot. Only this lookup passes paths outside
        the repository, those of the receipt store, to ReadBytes.
    #>
    [CmdletBinding()]
    [OutputType([scriptblock])]
    param([Parameter(Mandatory)] [hashtable] $Run)

    $repository = [string] (Get-UxField -InputObject $Run.State -Name 'repository')
    return Get-UxApprovalReceiptLookup -RepositoryRoot $Run.Seam.RepositoryRoot -Repository $repository -WorkflowSlug $Run.WorkflowSlug -ByteReader $Run.Seam.ReadBytes
}

function Get-UxHandoffDocsRoot {
    <#
    .SYNOPSIS
        Adapter of the development-docs root: return the repository-relative root, or throw its reason.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [hashtable] $Seam)

    $result = Resolve-DevelopmentDocsRoot -WorkspaceRoot '' -ReadText $Seam.DocsRootReadText -TestDirectory $Seam.DocsRootTestDirectory
    if (-not $result.Succeeded) { throw $result.Reason }
    return $result.Root
}

function Test-UxHandoffApprovalRecord {
    <#
    .SYNOPSIS
        Adapter of contract V-3: validate the G4 record against the run, its receipt, and its manifest.
    .DESCRIPTION
        The record's own option is the expected one, because the state holds no option. The receipt
        expiry is judged at the approval time. The lookup is called once by the validator.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [hashtable] $Run, [Parameter(Mandatory)] [hashtable] $Record, [Parameter(Mandatory)] [string] $ManifestPath)

    $argument = @{
        Record               = $Record
        ExpectedRepository   = [string] (Get-UxField -InputObject $Run.State -Name 'repository')
        ExpectedWorkflowSlug = $Run.WorkflowSlug
        ExpectedGate         = 'G4'
        ExpectedOption       = [string] (Get-UxField -InputObject $Record -Name 'option')
        ManifestPath         = $ManifestPath
        ReceiptLookup        = if ($null -ne $Run.Seam['ReceiptLookup']) { $Run.Seam.ReceiptLookup } else { Get-UxHandoffReceiptLookup -Run $Run }
        ByteReader           = $Run.Seam.ReadBytes
        Clock                = $Run.Seam.Clock
        AllowFixture         = $Run.AllowFixture
    }
    return Test-UxApprovalRecord @argument
}

function Get-UxHandoffInvalidation {
    <#
    .SYNOPSIS
        Adapter of decision D15: return the gates that a change of one input tag reopens.
    .PARAMETER Tag
        The tag without the input: prefix.
    #>
    [CmdletBinding()]
    [OutputType([string[]])]
    param([Parameter(Mandatory)] [hashtable] $Run, [Parameter(Mandatory)] [string] $Tag)

    $result = Get-UxInvalidatedGates -State $Run.State -ApprovalRecords @($Run.Record.Values) -ChangedInputTags @($Tag) -ChangedPaths @() -ByteReader $Run.Seam.ReadBytes
    return [string[]]@($result.ReopenedGates)
}

function Read-UxHandoffRecord {
    # Parses one approval record through ReadBytes; null for an unreadable or non-object file.
    [CmdletBinding()]
    [OutputType([hashtable])]
    param([Parameter(Mandatory)] [hashtable] $Seam, [Parameter(Mandatory)] [string] $Path)

    $byte = Read-UxByte -Path $Path -ByteReader $Seam.ReadBytes
    if ($null -eq $byte) { return $null }
    return ConvertFrom-UxJsonByte -Byte $byte
}

function Get-UxHandoffGateReference {
    # Returns the record path, manifest path, and manifest hash that the state holds for a gate. The record
    # path is null unless it is .dev/ux/<workflow-slug>/approvals/<gate>-<sequence>.json, so no other
    # location is read or named.
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [hashtable] $Run, [Parameter(Mandatory)] [string] $Gate)

    $entry = Get-UxField -InputObject (Get-UxField -InputObject $Run.State -Name 'gates') -Name $Gate
    $path = Get-UxField -InputObject $entry -Name 'approval_record_path'
    $pattern = "^\.dev/ux/$([regex]::Escape($Run.WorkflowSlug))/approvals/$Gate-[1-9][0-9]*\.json\z"
    if ($path -isnot [string] -or $path -cnotmatch $pattern) { $path = $null }
    return [pscustomobject]@{ RecordPath = $path; ManifestPath = (ConvertTo-UxManifestPath -RecordPath $path); Sha256 = (Get-UxField -InputObject $entry -Name 'manifest_sha256') }
}

function Get-UxHandoffReuseDefect {
    # Returns why a shared foundation that a record reuses is not a current approval, or null. Each reused
    # record is kept in Run.Foundation by its path, so that it can be cited with its own approval.
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [hashtable] $Run, [Parameter(Mandatory)] [hashtable] $Record)

    foreach ($entry in @($Record['reuses'] | Where-Object { $null -ne $_ })) {
        $path = $entry['approval_record_path']
        if (-not (Test-UxRepositoryPath -Value $path) -or $path -cmatch '\\|(?:^|/)\.\.(?:/|\z)') { return 'a reused approval record path is not repository-relative' }
        $reused = Read-UxHandoffRecord -Seam $Run.Seam -Path $path
        $defect = if ($null -eq $reused) { 'it is unreadable' } else { Get-UxApprovalRecordDefect -Record $reused }
        if ($defect) { return "the reused record $path is not usable: $defect" }
        if ($reused['gate'] -cne $entry['gate'] -or $reused['scope']['workflow_slug'] -cne $entry['workflow_slug'] -or $reused['manifest_sha256'] -cne $entry['manifest_sha256']) { return "the reused record $path does not match its reference" }
        if ($reused['source'] -cne 'owner_receipt' -or $null -eq $reused['receipt']) { return "the reused record $path names no owner receipt" }
        if ($reused['fixture'] -and -not $Run.AllowFixture) { return "the reused record $path is a test fixture" }
        $current = Invoke-UxHandoffManifestRecompute -Seam $Run.Seam -ManifestPath ([string] (ConvertTo-UxManifestPath -RecordPath $path)) -ExpectedSha256 $entry['manifest_sha256']
        if (-not $current.Current) { return "the reused approval $path is not current: $($current.ReasonCodes -join ', ')" }
        $Run.Foundation[$path] = $reused
    }
    return $null
}

function Get-UxHandoffStateRefusal {
    # Check 1: a readable and well-formed run state of the requested workflow.
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [hashtable] $Run)

    $result = Get-UxHandoffGateState -Seam $Run.Seam
    if ($null -eq $result.State) { return ConvertTo-UxHandoffRefusal 'STATE_MISSING' $result.Detail }
    $slug = Get-UxField -InputObject $result.State -Name 'workflow_slug'
    if (-not (Test-UxPattern -Value $Run.WorkflowSlug -Form Slug) -or $slug -isnot [string] -or $slug -cne $Run.WorkflowSlug) {
        return ConvertTo-UxHandoffRefusal 'STATE_MISSING' "$script:StatePath is not the run state of the requested workflow"
    }
    $Run.State = $result.State
    $Run.Gates = $result.Gates
    return $null
}

function Get-UxHandoffFinalGateRefusal {
    # Check 2: G4 is approved.
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [hashtable] $Run)

    if ($Run.Gates['G4'].Approved) { return $null }
    return ConvertTo-UxHandoffRefusal 'G4_NOT_APPROVED' "the status of G4 in $script:StatePath is $($Run.Gates['G4'].Status)"
}

function Get-UxHandoffApprovalRefusal {
    # Check 3: the G4 record is valid. The manifest codes of the validator are left to check 5.
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [hashtable] $Run)

    $reference = Get-UxHandoffGateReference -Run $Run -Gate 'G4'
    if (-not $reference.RecordPath) { return ConvertTo-UxHandoffRefusal 'APPROVAL_RECORD_INVALID' "$script:StatePath names no approval record of G4 in the approvals folder of the workflow" }
    $record = Read-UxHandoffRecord -Seam $Run.Seam -Path $reference.RecordPath
    if ($null -eq $record) { return ConvertTo-UxHandoffRefusal 'APPROVAL_RECORD_INVALID' "$($reference.RecordPath) is unreadable or is not a JSON object" }
    $result = Test-UxHandoffApprovalRecord -Run $Run -Record $record -ManifestPath $reference.ManifestPath
    if (-not $result.Valid -and $script:DeferredRecordCode -cnotcontains $result.ReasonCode) {
        # The text of a scope mismatch quotes the record's repository value, which can be an absolute path.
        $detail = if ($result.ReasonCode -ceq 'SCOPE_MISMATCH') { 'the record is for another repository or workflow' } else { $result.Detail }
        return ConvertTo-UxHandoffRefusal 'APPROVAL_RECORD_INVALID' "$($reference.RecordPath): $($result.ReasonCode): $detail"
    }
    $defect = Get-UxHandoffReuseDefect -Run $Run -Record $record
    if ($defect) { return ConvertTo-UxHandoffRefusal 'APPROVAL_RECORD_INVALID' "$($reference.RecordPath): $defect" }
    $Run.Record['G4'] = $record
    $Run.Reference['G4'] = $reference
    return $null
}

function Get-UxHandoffUpstreamDefect {
    # Returns why the approval of G1, G2, or G3 is not current, or null. No receipt is looked up; only the
    # G4 record is checked against one.
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [hashtable] $Run, [Parameter(Mandatory)] [string] $Gate)

    if (-not $Run.Gates[$Gate].Approved) { return "its status is $($Run.Gates[$Gate].Status)" }
    $reference = Get-UxHandoffGateReference -Run $Run -Gate $Gate
    if (-not $reference.RecordPath) { return 'the state names no approval record in the approvals folder of the workflow' }
    $record = Read-UxHandoffRecord -Seam $Run.Seam -Path $reference.RecordPath
    $defect = if ($null -eq $record) { 'it is unreadable or is not a JSON object' } else { Get-UxApprovalRecordDefect -Record $record }
    if ($defect) { return "$($reference.RecordPath) is not usable: $defect" }
    if ($record['gate'] -cne $Gate -or $record['manifest_sha256'] -cne $reference.Sha256) { return "$($reference.RecordPath) does not carry the gate and the manifest_sha256 of the state" }
    if ($record['scope']['workflow_slug'] -cne $Run.WorkflowSlug -or $record['scope']['repository'] -cne (Get-UxField -InputObject $Run.State -Name 'repository')) { return "$($reference.RecordPath) is for another repository or workflow" }
    if ($record['source'] -cne 'owner_receipt' -or $null -eq $record['receipt']) { return "$($reference.RecordPath) names no owner receipt" }
    if ($record['fixture'] -and -not $Run.AllowFixture) { return "$($reference.RecordPath) is a test fixture" }
    $defect = Get-UxHandoffReuseDefect -Run $Run -Record $record
    if ($defect) { return $defect }
    $Run.Record[$Gate] = $record
    $Run.Reference[$Gate] = $reference
    return $null
}

function Get-UxHandoffUpstreamRefusal {
    # Check 4: G1, G2, and G3 are approved and current.
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [hashtable] $Run)

    foreach ($gate in 'G1', 'G2', 'G3') {
        $defect = Get-UxHandoffUpstreamDefect -Run $Run -Gate $gate
        if ($defect) { return ConvertTo-UxHandoffRefusal 'UPSTREAM_GATE_NOT_CURRENT' "${gate}: $defect" }
    }
    return $null
}

function Get-UxHandoffManifestRefusal {
    # Check 5: every manifest of G1 to G4 and every listed file has the approved hash.
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [hashtable] $Run)

    $cause = @{}
    foreach ($gate in Get-UxGateName) {
        $reference = $Run.Reference[$gate]
        $sha256 = $Run.Record[$gate]['manifest_sha256']
        $result = Invoke-UxHandoffManifestRecompute -Seam $Run.Seam -ManifestPath $reference.ManifestPath -ExpectedSha256 $sha256
        foreach ($path in $result.Path) { $cause[$path] = "${gate}: $($result.ReasonCodes -join ', ')" }
        if ($sha256 -cne $reference.Sha256) { $cause[$reference.ManifestPath] = "${gate}: the state and the approval record hold different hashes" }
        $Run.Manifest[$gate] = $result.Manifest
    }
    if ($cause.PSBase.Count -eq 0) { return $null }
    $path = [string[]]@($cause.PSBase.Keys)
    [array]::Sort($path, [System.StringComparer]::Ordinal)
    return ConvertTo-UxHandoffRefusal 'MANIFEST_HASH_MISMATCH' "$($path[0]) differs from the approval ($($cause[$path[0]]))"
}

function Get-UxHandoffFindingRefusal {
    # Check 6: no blocking finding has the disposition open.
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [hashtable] $Run)

    $open = @($Run.State['blocking_findings'] | Where-Object { (Get-UxField -InputObject $_ -Name 'disposition') -ceq 'open' })
    if ($open.Count -eq 0) { return $null }
    $name = @($open | ForEach-Object { "$(Get-UxField -InputObject $_ -Name 'id') ($(Get-UxField -InputObject $_ -Name 'gate'))" }) -join ', '
    return ConvertTo-UxHandoffRefusal 'BLOCKING_FINDING_OPEN' "the open blocking findings are $name"
}

function Get-UxHandoffInputRefusal {
    # Check 7: the handoff input names every D16 element.
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [hashtable] $Run, [Parameter(Mandatory)] [scriptblock] $ReadText)

    $path = ".dev/ux/$($Run.WorkflowSlug)/handoff/handoff-input.json"
    $text = & $ReadText $path
    if ($null -eq $text) { return ConvertTo-UxHandoffRefusal 'HANDOFF_INPUT_INCOMPLETE' "$path is absent or unreadable" }
    $value = ConvertFrom-UxJsonByte -Byte ([System.Text.UTF8Encoding]::new($false).GetBytes([string] $text))
    if ($null -eq $value) { return ConvertTo-UxHandoffRefusal 'HANDOFF_INPUT_INCOMPLETE' "$path is not a JSON object" }
    $defect = Get-UxHandoffInputDefect -WorkflowSlug $Run.WorkflowSlug -SliceNumber $Run.SliceNumber -InputObject $value
    if ($defect) { return ConvertTo-UxHandoffRefusal 'HANDOFF_INPUT_INCOMPLETE' "${path}: $defect" }
    $Run.HandoffInput = $value
    return $null
}

function Get-UxHandoffTargetRefusal {
    # Check 8: each target is absent or holds exactly the rendered bytes.
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [hashtable] $Run, [Parameter(Mandatory)] [scriptblock] $TargetBuilder, [Parameter(Mandatory)] [scriptblock] $TestPath)

    foreach ($target in @(& $TargetBuilder $Run)) {
        $exists = [bool] (& $TestPath $target.Path)
        if ($exists) {
            $byte = Read-UxByte -Path $target.Path -ByteReader $Run.Seam.ReadBytes
            $expected = Get-UxByteSha256 -Byte ([System.Text.UTF8Encoding]::new($false).GetBytes($target.Text))
            if ($null -eq $byte -or (Get-UxByteSha256 -Byte $byte) -cne $expected) { return ConvertTo-UxHandoffRefusal 'TARGET_EXISTS_DIFFERENT' "$($target.Path) exists with different content" }
        }
        $Run.Target.Add([pscustomobject]@{ Path = $target.Path; Text = $target.Text; Exists = $exists })
    }
    return $null
}

function Get-UxHandoffRun {
    <#
    .SYNOPSIS
        Return the table that the checks of one handoff run read and fill.
    .PARAMETER Seam
        The script blocks of the run by name, as Invoke-UxImplementationHandoff takes them.
    .PARAMETER TargetBuilder
        Script block that takes the run table and returns one object with Path and Text per target,
        the potential entry first. It is called after every other check has passed.
    .PARAMETER AllowFixture
        Accept approval records marked as fixtures. Tests only.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param(
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $WorkflowSlug,
        [Parameter(Mandatory)] [int] $SliceNumber,
        [Parameter(Mandatory)] [hashtable] $Seam,
        [Parameter(Mandatory)] [scriptblock] $TargetBuilder,
        [switch] $AllowFixture
    )

    return @{
        WorkflowSlug = $WorkflowSlug; SliceNumber = $SliceNumber; Seam = $Seam; TargetBuilder = $TargetBuilder; AllowFixture = [bool] $AllowFixture
        State = $null; Gates = $null; HandoffInput = $null; Record = @{}; Reference = @{}; Manifest = @{}; Foundation = @{}
        Target = [System.Collections.Generic.List[object]]::new()
    }
}

function Get-UxHandoffRefusal {
    <#
    .SYNOPSIS
        Run the eight checks in order and return the first refusal line, or null.
    .PARAMETER Run
        The table of Get-UxHandoffRun. The checks store what they read in it: State, Record,
        Manifest, Foundation, HandoffInput, and Target.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [hashtable] $Run)

    $refusal = Get-UxHandoffStateRefusal -Run $Run
    if (-not $refusal) { $refusal = Get-UxHandoffFinalGateRefusal -Run $Run }
    if (-not $refusal) { $refusal = Get-UxHandoffApprovalRefusal -Run $Run }
    if (-not $refusal) { $refusal = Get-UxHandoffUpstreamRefusal -Run $Run }
    if (-not $refusal) { $refusal = Get-UxHandoffManifestRefusal -Run $Run }
    if (-not $refusal) { $refusal = Get-UxHandoffFindingRefusal -Run $Run }
    if (-not $refusal) { $refusal = Get-UxHandoffInputRefusal -Run $Run -ReadText $Run.Seam.ReadText }
    if (-not $refusal) { $refusal = Get-UxHandoffTargetRefusal -Run $Run -TargetBuilder $Run.TargetBuilder -TestPath $Run.Seam.TestPath }
    return $refusal
}

function Get-UxHandoffTarget {
    <#
    .SYNOPSIS
        Render the potential entry and the citation list of a run that passed the other checks.
    .OUTPUTS
        Two objects with Path and Text, the potential entry first.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [hashtable] $Run)

    $recordPath = @{}
    foreach ($gate in Get-UxGateName) { $recordPath[$gate] = $Run.Reference[$gate].RecordPath }
    $tag = [string[]]@($Run.Record.Values | ForEach-Object { $_['depends_on'] } | Where-Object { $_.StartsWith('input:', [System.StringComparison]::Ordinal) } | Select-Object -Unique)
    [array]::Sort($tag, [System.StringComparer]::Ordinal)
    $condition = @(foreach ($name in $tag) { [pscustomobject]@{ Tag = $name; Gates = @(Get-UxHandoffInvalidation -Run $Run -Tag $name.Substring(6)) } })
    $citation = New-UxHandoffCitationList -WorkflowSlug $Run.WorkflowSlug -Record $Run.Record -RecordPath $recordPath -Manifest $Run.Manifest -Foundation $Run.Foundation
    $date = (Get-UxClockInstant -Clock $Run.Seam.Clock).ToString('yyyy-MM-dd', [cultureinfo]::InvariantCulture)
    $argument = @{
        WorkflowSlug = $Run.WorkflowSlug; SliceNumber = $Run.SliceNumber; Date = $date; Citation = $citation
        Record = $Run.Record; RecordPath = $recordPath; HandoffInput = $Run.HandoffInput; Condition = $condition
    }
    $root = Get-UxHandoffDocsRoot -Seam $Run.Seam
    [pscustomobject]@{ Path = "$root/potential/$date-ux-$($Run.WorkflowSlug)-slice-$($Run.SliceNumber).md"; Text = (ConvertTo-UxHandoffPotentialMarkdown @argument) }
    [pscustomobject]@{ Path = ".dev/ux/$($Run.WorkflowSlug)/handoff/handoff-citations.json"; Text = $citation.Text }
}

function Invoke-UxImplementationHandoff {
    <#
    .SYNOPSIS
        Write the potential entry and the citation list of one slice, or return why it is refused.
    .DESCRIPTION
        Every path passed to a seam is repository-relative with forward slashes, except the
        receipt-store paths that the default lookup passes to ReadBytes. A target that exists with
        the same bytes is not written again. An invalid development-docs root throws its reason
        before any write.
    .PARAMETER ReadBytes
        Takes a path and returns the raw bytes, or null. ReadText takes the path of
        handoff-input.json and returns its text, or null. TestPath returns whether a file exists.
        WriteText takes a path and a text with LF line ends and writes UTF-8 without BOM. Clock
        returns the current time, whose UTC date is the capture date. DocsRootReadText and
        DocsRootTestDirectory are the seams of the development-docs root resolver.
    .PARAMETER RepositoryRoot
        The repository root of the default receipt lookup. No output depends on it.
    .PARAMETER ReceiptLookup
        Takes a receipt hash and a session and returns the receipt, or null. By default the receipt
        store of the owner is read.
    .PARAMETER AllowFixture
        Accept approval records marked as fixtures. In-process tests only.
    .OUTPUTS
        One line: 'Created: <entry path>', 'Unchanged: <entry path>', or the refusal.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $WorkflowSlug,
        [Parameter(Mandatory)] [ValidateRange(1, [int]::MaxValue)] [int] $SliceNumber,
        [Parameter(Mandatory)] [scriptblock] $ReadBytes,
        [Parameter(Mandatory)] [scriptblock] $ReadText,
        [Parameter(Mandatory)] [scriptblock] $WriteText,
        [Parameter(Mandatory)] [scriptblock] $TestPath,
        [Parameter(Mandatory)] [scriptblock] $Clock,
        [Parameter(Mandatory)] [scriptblock] $DocsRootReadText,
        [Parameter(Mandatory)] [scriptblock] $DocsRootTestDirectory,
        [Parameter(Mandatory)] [string] $RepositoryRoot,
        [AllowNull()] [scriptblock] $ReceiptLookup,
        [switch] $AllowFixture
    )

    $seam = @{
        ReadBytes = $ReadBytes; ReadText = $ReadText; TestPath = $TestPath; Clock = $Clock; ReceiptLookup = $ReceiptLookup
        DocsRootReadText = $DocsRootReadText; DocsRootTestDirectory = $DocsRootTestDirectory; RepositoryRoot = $RepositoryRoot.Replace('\', '/')
    }
    $run = Get-UxHandoffRun -WorkflowSlug $WorkflowSlug -SliceNumber $SliceNumber -Seam $seam -TargetBuilder { param($Run) Get-UxHandoffTarget -Run $Run } -AllowFixture:$AllowFixture
    $refusal = Get-UxHandoffRefusal -Run $run
    if ($refusal) { return $refusal }

    $entry, $citation = $run.Target
    $missing = @($citation, $entry | Where-Object { -not $_.Exists })
    # The entry is written last, so its presence means that the citation list was written.
    foreach ($target in $missing) { & $WriteText $target.Path $target.Text }
    if ($missing.Count -eq 0) { return "Unchanged: $($entry.Path)" }
    return "Created: $($entry.Path)"
}

Export-ModuleMember -Function @('Get-UxHandoffRun', 'Get-UxHandoffRefusal', 'Invoke-UxImplementationHandoff')
