<#
.SYNOPSIS
    Approval record validation of the UX workflow library (issue #1326, schema S3).

.DESCRIPTION
    An approval record binds one gate, repository and workflow scope, option, and manifest hash to
    an owner receipt. It never transfers to another option, and a recommendation, a directive, a
    validator result, or a bare hash never stands in for a receipt. The receipt reference prevents
    agent fabrication of an approval and is not cryptographic authentication.

.NOTES
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot 'UxCommon.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot 'UxApprovalRecordShape.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot 'UxManifest.psm1') -ErrorAction Stop

function Get-UxReceiptMismatch {
    <#
    .SYNOPSIS
        Return the name of the first receipt field that differs from the record, or null.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [hashtable] $Record, [Parameter(Mandatory)] [object] $Receipt)

    $expected = [ordered]@{
        gate           = $Record['gate']
        option         = $Record['option']
        repository     = Get-UxField -InputObject $Record['scope'] -Name 'repository'
        workflow_slug  = Get-UxField -InputObject $Record['scope'] -Name 'workflow_slug'
        receipt_sha256 = Get-UxField -InputObject $Record['receipt'] -Name 'receipt_sha256'
        session        = Get-UxField -InputObject $Record['receipt'] -Name 'session'
    }
    foreach ($name in $expected.Keys) {
        $value = Get-UxField -InputObject $Receipt -Name $name
        if ($value -isnot [string] -or $value -cne $expected[$name]) { return $name }
    }
    # Times are compared as instants, so an equal time in another precision still matches.
    foreach ($name in 'recorded_at', 'expires_at') {
        $value = ConvertTo-UxInstant -Value (Get-UxField -InputObject $Receipt -Name $name)
        if ($value -ne (ConvertTo-UxInstant -Value (Get-UxField -InputObject $Record['receipt'] -Name $name))) { return $name }
    }
    return $null
}

function Get-UxReuseBindingDefect {
    <#
    .SYNOPSIS
        Return why a reuses entry is not bound to an approved record and a current manifest, or null.
    .DESCRIPTION
        Reads the referenced record, and compares its gate, workflow, and manifest hash with the
        entry. The record must then be well formed, must not be a fixture unless AllowFixture is
        set, and must have the source owner_receipt and a receipt reference; the referenced receipt
        itself is not looked up. The record file name must be <gate>-<positive integer>.json, and
        approved_at must be earlier than receipt.expires_at; the clock is not read. Last, the
        manifest and every file it lists must be current. The manifest path is the record path with
        .json replaced by .manifest.json.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [object] $Entry, [Parameter(Mandatory)] [scriptblock] $ByteReader, [switch] $AllowFixture)

    $recordPath = Get-UxField -InputObject $Entry -Name 'approval_record_path'
    $byte = Read-UxByte -Path $recordPath -ByteReader $ByteReader
    if ($null -eq $byte) { return "the reused record $recordPath is unreadable" }
    $record = ConvertFrom-UxJsonByte -Byte $byte
    if ($null -eq $record) { return "the reused record $recordPath is not a JSON object" }
    $sha256 = Get-UxField -InputObject $Entry -Name 'manifest_sha256'
    if ((Get-UxField -InputObject $record -Name 'gate') -cne (Get-UxField -InputObject $Entry -Name 'gate')) { return "the reused record $recordPath is for another gate" }
    if ((Get-UxField -InputObject (Get-UxField -InputObject $record -Name 'scope') -Name 'workflow_slug') -cne (Get-UxField -InputObject $Entry -Name 'workflow_slug')) { return "the reused record $recordPath is for another workflow" }
    if ((Get-UxField -InputObject $record -Name 'manifest_sha256') -cne $sha256) { return "the reused record $recordPath holds another manifest hash" }
    $defect = Get-UxApprovalRecordDefect -Record $record
    if ($defect) { return "the reused record $recordPath is malformed: $defect" }
    if ($record['fixture'] -and -not $AllowFixture) { return "the reused record $recordPath is a test fixture" }
    if ($record['source'] -cne 'owner_receipt') { return "the reused record $recordPath has the source '$($record['source'])', not owner_receipt" }
    if ($null -eq $record['receipt']) { return "the reused record $recordPath has no receipt reference" }
    $fileName = ($recordPath -split '[/\\]')[-1]
    if ($fileName -cnotmatch "^$($record['gate'])-[1-9][0-9]*\.json\z") { return "the file name of the reused record $recordPath is not $($record['gate'])-<positive integer>.json" }
    $expires = ConvertTo-UxInstant -Value (Get-UxField -InputObject $record['receipt'] -Name 'expires_at')
    if ((ConvertTo-UxInstant -Value $record['approved_at']) -ge $expires) { return "the reused record $recordPath is invalid: approved_at is not earlier than receipt.expires_at" }
    $manifestPath = ConvertTo-UxManifestPath -RecordPath $recordPath
    $current = Test-UxApprovalManifestCurrent -ManifestPath $manifestPath -ExpectedSha256 $sha256 -ByteReader $ByteReader
    if (-not $current.Current) { return "the reused manifest of $recordPath is unreadable or changed: $($current.ReasonCodes -join ', ') $(@($current.MissingPaths) + @($current.ChangedPaths) -join ', ')".TrimEnd() }
    return $null
}

function Resolve-UxApprovalRecordRejection {
    <#
    .SYNOPSIS
        Return the first S3 rejection of a record as a code and detail pair, or null when it is valid.
    .DESCRIPTION
        The checks run in the fixed S3 order, and the first rejection ends the evaluation.
    #>
    [CmdletBinding()]
    [OutputType([object[]])]
    param([Parameter(Mandatory)] [hashtable] $Check, [Parameter(Mandatory)] [scriptblock] $ReceiptLookup)

    $record = $Check.Record
    $defect = Get-UxApprovalRecordDefect -Record $record
    if ($defect) { return 'RECORD_MALFORMED', "$defect." }
    if ($record['fixture'] -and -not $Check.AllowFixture) { return 'FIXTURE_NOT_ALLOWED', 'The record is a test fixture.' }
    if ($record['source'] -cne 'owner_receipt') { return 'SOURCE_NOT_OWNER_RECEIPT', "The source '$($record['source'])' is not owner_receipt." }
    $repository = Get-UxField -InputObject $record['scope'] -Name 'repository'
    $slug = Get-UxField -InputObject $record['scope'] -Name 'workflow_slug'
    if ($repository -cne $Check.ExpectedRepository -or $slug -cne $Check.ExpectedWorkflowSlug) { return 'SCOPE_MISMATCH', "The record is for $repository, workflow $slug." }
    $gate = $record['gate']
    $fileName = ($Check.ManifestPath -split '[/\\]')[-1]
    if ($gate -cne $Check.ExpectedGate -or $fileName -cnotmatch "^$gate-[1-9][0-9]*\.manifest\.json\z") { return 'GATE_MISMATCH', "The record gate $gate must equal the expected gate and the gate of the manifest file name $fileName." }
    if ($record['option'] -cne $Check.ExpectedOption) { return 'OPTION_MISMATCH', "The approval is for option '$($record['option'])', not '$($Check.ExpectedOption)'." }

    $reference = $record['receipt']
    if ($null -eq $reference) { return 'RECEIPT_REFERENCE_MISSING', 'The record has no receipt reference.' }
    $receipt = & $ReceiptLookup (Get-UxField -InputObject $reference -Name 'receipt_sha256') (Get-UxField -InputObject $reference -Name 'session')
    if ($null -eq $receipt) { return 'RECEIPT_NOT_FOUND', 'The receipt lookup returned no receipt.' }
    $field = Get-UxReceiptMismatch -Record $record -Receipt $receipt
    if ($field) { return 'RECEIPT_MISMATCH', "The receipt field $field differs from the record." }
    $expires = ConvertTo-UxInstant -Value (Get-UxField -InputObject $reference -Name 'expires_at')
    if ((ConvertTo-UxInstant -Value $record['approved_at']) -ge $expires) { return 'RECEIPT_EXPIRED', 'approved_at is not earlier than receipt.expires_at.' }
    if ($Check.AtRecordTime -and (Get-UxClockInstant -Clock $Check.Clock) -ge $expires) { return 'RECEIPT_EXPIRED', 'The receipt has expired at record time.' }

    $sha256 = Get-UxApprovalManifestHash -ManifestPath $Check.ManifestPath -ByteReader $Check.ByteReader
    if ($null -eq $sha256) { return 'MANIFEST_MISSING', "The manifest $($Check.ManifestPath) is unreadable." }
    if ($sha256 -ne $record['manifest_sha256']) { return 'MANIFEST_HASH_MISMATCH', "The manifest $($Check.ManifestPath) has hash $sha256." }
    $current = Test-UxApprovalManifestCurrent -ManifestPath $Check.ManifestPath -ExpectedSha256 $record['manifest_sha256'] -ByteReader $Check.ByteReader
    if (-not $current.Current) { return 'MANIFEST_STALE', "The manifest is not current: $($current.ReasonCodes -join ', ') $(@($current.MissingPaths) + @($current.ChangedPaths) -join ', ')".TrimEnd() }
    foreach ($entry in $record['reuses']) {
        $defect = Get-UxReuseBindingDefect -Entry $entry -ByteReader $Check.ByteReader -AllowFixture:$Check.AllowFixture
        if ($defect) { return 'REUSE_INVALID', "$defect." }
    }
    return $null
}

function Test-UxApprovalRecord {
    <#
    .SYNOPSIS
        Validate one approval record against its expected scope, receipt, and manifest.
    .DESCRIPTION
        Applies the S3 rejection codes in this order and returns the first one: RECORD_MALFORMED,
        FIXTURE_NOT_ALLOWED, SOURCE_NOT_OWNER_RECEIPT, SCOPE_MISMATCH, GATE_MISMATCH,
        OPTION_MISMATCH, RECEIPT_REFERENCE_MISSING, RECEIPT_NOT_FOUND, RECEIPT_MISMATCH,
        RECEIPT_EXPIRED, MANIFEST_MISSING, MANIFEST_HASH_MISMATCH, MANIFEST_STALE, REUSE_INVALID.
        An approval consumed before its receipt expired stays valid afterwards.
    .PARAMETER Record
        The parsed approval record, or null for a file that is not a JSON object.
    .PARAMETER ExpectedRepository
        The repository the approval must be for.
    .PARAMETER ExpectedWorkflowSlug
        The workflow the approval must be for.
    .PARAMETER ExpectedGate
        The gate the approval must be for.
    .PARAMETER ExpectedOption
        The option identifier of the candidate under review. candidate_lineage never satisfies it.
    .PARAMETER ManifestPath
        The manifest path; its file name must be <gate>-<positive integer>.manifest.json.
    .PARAMETER ReceiptLookup
        Scriptblock that takes receipt_sha256 and session, by position, and returns the receipt or null.
    .PARAMETER ByteReader
        Scriptblock that takes a path and returns its raw bytes, or null when it is unreadable.
    .PARAMETER Clock
        Scriptblock that returns the current time; read only with -AtRecordTime.
    .PARAMETER AtRecordTime
        Also reject a receipt that has expired at the clock time. Used when the record is written.
    .PARAMETER AllowFixture
        Accept a record, and a reused record, marked fixture: true. Tests only.
    .OUTPUTS
        PSCustomObject with Valid, ReasonCode (null when valid), and Detail.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [AllowNull()] [hashtable] $Record,
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $ExpectedRepository,
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $ExpectedWorkflowSlug,
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $ExpectedGate,
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $ExpectedOption,
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $ManifestPath,
        [Parameter(Mandatory)] [scriptblock] $ReceiptLookup,
        [Parameter(Mandatory)] [scriptblock] $ByteReader,
        [Parameter(Mandatory)] [scriptblock] $Clock,
        [switch] $AtRecordTime,
        [switch] $AllowFixture
    )

    $code, $detail = Resolve-UxApprovalRecordRejection -ReceiptLookup $ReceiptLookup -Check @{
        Record = $Record; ExpectedRepository = $ExpectedRepository; ExpectedWorkflowSlug = $ExpectedWorkflowSlug
        ExpectedGate = $ExpectedGate; ExpectedOption = $ExpectedOption; ManifestPath = $ManifestPath
        ByteReader = $ByteReader; Clock = $Clock
        AtRecordTime = [bool] $AtRecordTime; AllowFixture = [bool] $AllowFixture
    }
    if ($null -eq $code) { return [pscustomobject]@{ Valid = $true; ReasonCode = $null; Detail = 'The approval record is valid.' } }
    return [pscustomobject]@{ Valid = $false; ReasonCode = $code; Detail = $detail }
}

Export-ModuleMember -Function @('Test-UxApprovalRecord')
