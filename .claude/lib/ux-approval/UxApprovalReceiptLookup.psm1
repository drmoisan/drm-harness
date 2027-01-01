<#
.SYNOPSIS
    Approval receipt lookups of the gated UX workflow (issue #1327): by gate and option, and by hash.

.DESCRIPTION
    Find-UxApprovalReceipt is the lookup the coordinator calls before it records an approval (DD-7).
    The lookups read the receipt store only through the read and list seams. They never write the
    store and never mark a receipt consumed. No function takes a receipt by value, so a receipt can
    reach a caller only as a file of the store. The receipt lifetime, the supported schema_version,
    and the accepted capture events are read through Get-UxApprovalReceiptPolicy and are declared
    in UxApprovalReceipt.psm1 only.

    Limit statement (DD-12): the receipt prevents fabrication by assertion.
    It is not cryptographic authentication.
    A process that writes the store directly is not prevented.
    The controls are policy-level.

.NOTES
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot 'UxApprovalReceipt.psm1') -ErrorAction Stop

$script:StatusOrder = [string[]]@('Replayed', 'Expired', 'UnrelatedScope', 'Malformed')
$script:RequiredStringField = [string[]]@(
    'gate', 'option', 'repository_root', 'repository_sha256', 'workflow', 'prompt_sha256'
    'session_id', 'runtime', 'capture_event', 'created_at', 'expires_at'
)
$script:FieldPattern = @{
    gate              = '^G[1-4]\z'
    option            = '^[a-z0-9][a-z0-9-]{0,63}\z'
    repository_sha256 = '^[0-9a-f]{64}\z'
    workflow          = '^[a-z0-9]+(?:-[a-z0-9]+)*\z'
    prompt_sha256     = '^[0-9a-f]{64}\z'
}

function ConvertTo-UxApprovalLookupInstant {
    <#
    .SYNOPSIS
        Convert an ISO 8601 UTC date-time string ending in Z to a UTC DateTime, or return null.
    .DESCRIPTION
        Restates the string form that ConvertTo-UxInstant of the ux-workflow library accepts, which
        this module does not import: yyyy-MM-ddTHH:mm:ss, an optional fraction, and Z.
    #>
    [CmdletBinding()]
    [OutputType([datetime])]
    param([AllowNull()] [object] $Value)

    if ($Value -isnot [string] -or $Value -cnotmatch '^([0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2})(?:\.([0-9]+))?Z\z') { return $null }
    $fraction = if ($Matches.Count -gt 2) { $Matches[2] } else { '' }
    $instant = [datetime]::MinValue
    $style = [System.Globalization.DateTimeStyles]::AssumeUniversal -bor [System.Globalization.DateTimeStyles]::AdjustToUniversal
    if (-not [datetime]::TryParseExact($Matches[1], 'yyyy-MM-ddTHH:mm:ss', [cultureinfo]::InvariantCulture, $style, [ref] $instant)) { return $null }
    return $instant.AddTicks([long] $fraction.PadRight(7, '0').Substring(0, 7))
}

function ConvertTo-UxApprovalLookupUtc {
    <#
    .SYNOPSIS
        Return a DateTime as UTC: a local time is converted, and a time without a kind is read as UTC.
    #>
    [CmdletBinding()]
    [OutputType([datetime])]
    param([Parameter(Mandatory)] [datetime] $Value)

    if ($Value.Kind -eq [System.DateTimeKind]::Local) { return $Value.ToUniversalTime() }
    return [datetime]::SpecifyKind($Value, [System.DateTimeKind]::Utc)
}

function Get-UxApprovalLookupCanonicalRoot {
    <#
    .SYNOPSIS
        Return the canonical form of a repository root, as the stored repository_root holds it.
    .DESCRIPTION
        The same lexical rule as the builder: the full path without a trailing separator, in lower
        case on Windows. The repository key itself comes only from Get-UxApprovalRepositoryKey.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [string] $Path)

    $full = [System.IO.Path]::GetFullPath($Path).TrimEnd([System.IO.Path]::DirectorySeparatorChar, [System.IO.Path]::AltDirectorySeparatorChar)
    if ($IsWindows) { return $full.ToLowerInvariant() }
    return $full
}

function ConvertFrom-UxApprovalReceiptByte {
    <#
    .SYNOPSIS
        Parse receipt bytes whose root is a JSON object into a case-sensitive table, or return null.
    .DESCRIPTION
        A string stays a string, an integer becomes a long, and every other value is kept as its
        JSON kind name, so a wrongly typed field is never read as a string.
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseLiteralInitializerForHashtable', '', Justification = 'JSON object keys are case-sensitive; the @{} literal is case-insensitive, so an ordinal-comparer hashtable is required.')]
    [CmdletBinding()]
    [OutputType([hashtable])]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [byte[]] $Byte)

    $table = [hashtable]::new([System.StringComparer]::Ordinal)
    try {
        $document = [System.Text.Json.JsonDocument]::Parse([System.ReadOnlyMemory[byte]]::new($Byte))
        try {
            if ($document.RootElement.ValueKind -ne [System.Text.Json.JsonValueKind]::Object) { return $null }
            foreach ($property in $document.RootElement.EnumerateObject()) {
                $value = $property.Value
                $integer = [long] 0
                $table[$property.Name] = switch ($value.ValueKind) {
                    ([System.Text.Json.JsonValueKind]::String) { $value.GetString() }
                    ([System.Text.Json.JsonValueKind]::Number) { if ($value.TryGetInt64([ref] $integer)) { $integer } else { $value.GetDouble() } }
                    default { [System.Text.Json.JsonValueKind] $value.ValueKind }
                }
            }
        } finally { $document.Dispose() }
    } catch [System.Text.Json.JsonException], [System.InvalidOperationException] {
        # Invalid JSON, or a string that is not valid UTF-8: the caller reports the candidate as malformed.
        return $null
    }
    return $table
}

function Get-UxApprovalReceiptDefect {
    <#
    .SYNOPSIS
        Return the first Malformed condition of DD-7 that a parsed receipt meets, or null.
    .DESCRIPTION
        The one function both lookups use. The comparison of created_at with -Now is made only when
        a -Now value is passed, because the lookup by hash has no clock.
    .PARAMETER Receipt
        The parsed receipt, or null for bytes that are not a JSON object.
    .PARAMETER FileNameId
        The receipt id of the file name.
    .PARAMETER ByteSha256
        The SHA-256 of the file bytes as read.
    .PARAMETER Now
        The current time of the lookup by gate and option.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [AllowNull()] [hashtable] $Receipt,
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $FileNameId,
        [Parameter(Mandatory)] [string] $ByteSha256,
        [datetime] $Now
    )

    if ($null -eq $Receipt) { return 'the receipt text is not a JSON object' }
    $policy = Get-UxApprovalReceiptPolicy
    if (-not $Receipt.ContainsKey('schema_version')) { return 'the required field schema_version is missing' }
    $version = $Receipt['schema_version']
    if ($version -isnot [long] -and $version -isnot [double]) { return 'the field schema_version is not a number' }
    if ($version -ne $policy.SchemaVersion) { return "the schema_version $version is not supported" }
    foreach ($name in $script:RequiredStringField) {
        if (-not $Receipt.ContainsKey($name)) { return "the required field $name is missing" }
        $value = $Receipt[$name]
        if ($value -isnot [string] -or $value.Length -eq 0) { return "the field $name is not a non-empty string" }
        if ($script:FieldPattern.ContainsKey($name) -and $value -cnotmatch $script:FieldPattern[$name]) { return "the field $name has an invalid form" }
    }
    foreach ($name in 'prompt_id', 'turn_id') {
        if ($Receipt.ContainsKey($name) -and $Receipt[$name] -isnot [string]) { return "the field $name is not a string" }
    }
    if ($FileNameId -cne $ByteSha256) { return 'the receipt id of the file name differs from the SHA-256 of the file bytes' }
    $runtime = $Receipt['runtime']
    if (@($policy.AcceptedCaptureEvent.Keys) -cnotcontains $runtime) { return "the runtime $runtime is not claude or codex" }
    if ($Receipt['capture_event'] -cne $policy.AcceptedCaptureEvent[$runtime]) { return "the capture_event $($Receipt['capture_event']) is not the accepted event of the runtime $runtime" }
    $created = ConvertTo-UxApprovalLookupInstant -Value $Receipt['created_at']
    if ($null -eq $created) { return 'the field created_at is not an ISO 8601 UTC instant' }
    if ($null -eq (ConvertTo-UxApprovalLookupInstant -Value $Receipt['expires_at'])) { return 'the field expires_at is not an ISO 8601 UTC instant' }
    if ($PSBoundParameters.ContainsKey('Now') -and $created -gt (ConvertTo-UxApprovalLookupUtc -Value $Now)) { return 'the field created_at is later than the current time' }
    return $null
}

function Get-UxApprovalEffectiveExpiry {
    <#
    .SYNOPSIS
        Return the effective expiry: the earlier of expires_at and created_at plus the receipt lifetime.
    #>
    [CmdletBinding()]
    [OutputType([datetime])]
    param([Parameter(Mandatory)] [hashtable] $Receipt)

    $byLifetime = (ConvertTo-UxApprovalLookupInstant -Value $Receipt['created_at']).AddMinutes((Get-UxApprovalReceiptPolicy).LifetimeMinutes)
    $stored = ConvertTo-UxApprovalLookupInstant -Value $Receipt['expires_at']
    if ($stored -lt $byLifetime) { return $stored }
    return $byLifetime
}

function Resolve-UxApprovalLookupStoreRoot {
    <#
    .SYNOPSIS
        Return the store root of a lookup: the supplied root, or the one derived from the profile seam.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [string] $RepositoryRoot, [AllowNull()] [scriptblock] $ProfileResolver, [AllowNull()] [AllowEmptyString()] [string] $StoreRoot)

    if (-not [string]::IsNullOrEmpty($StoreRoot)) { return $StoreRoot.TrimEnd('/', '\') }
    $argument = @{ RepositoryRoot = $RepositoryRoot }
    if ($null -ne $ProfileResolver) { $argument.ProfileResolver = $ProfileResolver }
    return (Get-UxApprovalReceiptStoreRoot @argument).TrimEnd('/', '\')
}

function Get-UxApprovalCandidateStatus {
    <#
    .SYNOPSIS
        Classify one candidate of Find-UxApprovalReceipt and return its Status and Reason.
    .DESCRIPTION
        A candidate that meets more than one classification takes the first in the order Malformed,
        UnrelatedScope, Replayed, Expired. Ignored is returned for a candidate of another option.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [hashtable] $Candidate, [Parameter(Mandatory)] [hashtable] $Request)

    $receipt = $Candidate.Receipt
    if ($null -ne $receipt -and $receipt['option'] -is [string] -and $receipt['option'] -cne $Request.Option) { return [pscustomobject]@{ Status = 'Ignored'; Reason = $null } }
    $defect = Get-UxApprovalReceiptDefect -Receipt $receipt -FileNameId $Candidate.FileNameId -ByteSha256 $Candidate.Sha256 -Now $Request.Now
    if ($defect) { return [pscustomobject]@{ Status = 'Malformed'; Reason = "Malformed receipt $($Candidate.Name): $defect." } }
    $expected = [ordered]@{ gate = $Request.Gate; repository_sha256 = $Request.RepositoryKey; repository_root = $Request.CanonicalRoot; workflow = $Request.Workflow }
    foreach ($name in $expected.Keys) {
        if ($receipt[$name] -cne $expected[$name]) { return [pscustomobject]@{ Status = 'UnrelatedScope'; Reason = "The receipt field $name differs from the request." } }
    }
    $created = ConvertTo-UxApprovalLookupInstant -Value $receipt['created_at']
    if (@($Request.UsedReceiptSha256) -ccontains $Candidate.Sha256) { return [pscustomobject]@{ Status = 'Replayed'; Reason = 'The receipt_sha256 is already recorded in an approval.' } }
    if ($null -ne $Request.NotBefore -and $created -lt $Request.NotBefore) { return [pscustomobject]@{ Status = 'Replayed'; Reason = 'The receipt created_at is earlier than the not-before instant.' } }
    if ($Request.Now -ge (Get-UxApprovalEffectiveExpiry -Receipt $receipt)) { return [pscustomobject]@{ Status = 'Expired'; Reason = 'The receipt is at or after its effective expiry.' } }
    return [pscustomobject]@{ Status = 'Found'; Reason = $null }
}

function Find-UxApprovalReceipt {
    <#
    .SYNOPSIS
        Look up the receipt for one gate, option, repository, and workflow (DD-7).
    .DESCRIPTION
        Candidates are the files <gate>.*.json in <store root>/<repository key>/<workflow>; a
        candidate of another option is not a match and does not change the result. Each candidate is
        Malformed, UnrelatedScope, Replayed, Expired, or Found. The result is the Found candidate
        with the latest created_at, otherwise the first status in the order Replayed, Expired,
        UnrelatedScope, Malformed that any candidate has, otherwise Missing. The lookup reads only
        through the seams, writes nothing, and marks nothing consumed.
    .PARAMETER Now
        The current time.
    .PARAMETER NotBefore
        The instant the gate was last opened; a receipt created earlier is Replayed.
    .PARAMETER UsedReceiptSha256
        The receipt hashes already recorded in approvals; a listed receipt is Replayed.
    .PARAMETER ByteReader
        Scriptblock that takes a path and returns its raw bytes, or null when it is absent or unreadable.
    .PARAMETER DirectoryLister
        Scriptblock that takes a directory path and returns the file names in it, or nothing when it is absent.
    .PARAMETER StoreRoot
        The store root; by default it is derived from the profile seam.
    .PARAMETER ProfileResolver
        Scriptblock that returns the user profile path, for the default store root.
    .OUTPUTS
        PSCustomObject with Status (Found, Missing, Expired, UnrelatedScope, Malformed, or Replayed),
        Receipt (the parsed receipt with its receipt_sha256 when Found, otherwise null), and Reason
        (null when Found).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [string] $Gate,
        [Parameter(Mandatory)] [string] $Option,
        [Parameter(Mandatory)] [string] $RepositoryRoot,
        [Parameter(Mandatory)] [string] $Workflow,
        [Parameter(Mandatory)] [datetime] $Now,
        [datetime] $NotBefore,
        [AllowEmptyCollection()] [string[]] $UsedReceiptSha256 = @(),
        [Parameter(Mandatory)] [scriptblock] $ByteReader,
        [Parameter(Mandatory)] [scriptblock] $DirectoryLister,
        [string] $StoreRoot,
        [scriptblock] $ProfileResolver
    )

    $request = @{
        Gate = $Gate; Option = $Option; Workflow = $Workflow; Now = ConvertTo-UxApprovalLookupUtc -Value $Now
        RepositoryKey     = Get-UxApprovalRepositoryKey -RepositoryRoot $RepositoryRoot
        CanonicalRoot     = Get-UxApprovalLookupCanonicalRoot -Path $RepositoryRoot
        UsedReceiptSha256 = $UsedReceiptSha256
        NotBefore         = if ($PSBoundParameters.ContainsKey('NotBefore')) { ConvertTo-UxApprovalLookupUtc -Value $NotBefore } else { $null }
    }
    $directory = (Resolve-UxApprovalLookupStoreRoot -RepositoryRoot $RepositoryRoot -ProfileResolver $ProfileResolver -StoreRoot $StoreRoot) + '/' + $request.RepositoryKey + '/' + $Workflow
    $found = $null
    $other = @{}
    foreach ($name in @(& $DirectoryLister $directory)) {
        if ($name -isnot [string] -or $name -cnotmatch ('^' + [regex]::Escape($Gate) + '\.(.+)\.json\z')) { continue }
        $id = $Matches[1]
        $raw = & $ByteReader "$directory/$name"
        if ($null -eq $raw) { continue }
        $byte = [byte[]]@($raw)
        $candidate = @{ Name = $name; FileNameId = $id; Sha256 = Get-UxApprovalLookupSha256 -Byte $byte; Receipt = ConvertFrom-UxApprovalReceiptByte -Byte $byte }
        $status = Get-UxApprovalCandidateStatus -Candidate $candidate -Request $request
        if ($status.Status -ceq 'Found') {
            $created = ConvertTo-UxApprovalLookupInstant -Value $candidate.Receipt['created_at']
            if ($null -eq $found -or $created -gt $found.Created) { $found = @{ Created = $created; Candidate = $candidate } }
        } elseif ($status.Status -cne 'Ignored' -and -not $other.ContainsKey($status.Status)) { $other[$status.Status] = $status.Reason }
    }
    if ($null -ne $found) {
        $receipt = [ordered]@{}
        foreach ($key in @($found.Candidate.Receipt.Keys | Sort-Object)) { $receipt[$key] = $found.Candidate.Receipt[$key] }
        $receipt['receipt_sha256'] = $found.Candidate.Sha256
        return [pscustomobject]@{ Status = 'Found'; Receipt = $receipt; Reason = $null }
    }
    foreach ($status in $script:StatusOrder) {
        if ($other.ContainsKey($status)) { return [pscustomobject]@{ Status = $status; Receipt = $null; Reason = $other[$status] } }
    }
    return [pscustomobject]@{ Status = 'Missing'; Receipt = $null; Reason = "No receipt for gate $Gate and option $Option exists in the store for this repository and workflow." }
}

function Get-UxApprovalLookupSha256 {
    <#
    .SYNOPSIS
        Return the lowercase hexadecimal SHA-256 of a byte array.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [byte[]] $Byte)

    return [System.Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData($Byte)).ToLowerInvariant()
}

function Get-UxApprovalReceiptByHash {
    <#
    .SYNOPSIS
        Return the stored receipt with one hash and session as the S3-named object, or null (DD-14).
    .DESCRIPTION
        The request is refused with null when -ReceiptSha256 is not 64 lowercase hexadecimal
        characters, -Session is empty, -WorkflowSlug is not kebab-case, or -Repository differs from
        the repository key of -RepositoryRoot. The function then reads
        <store root>/<repository key>/<WorkflowSlug>/<gate>.<ReceiptSha256>.json for the gates G1 to
        G4, in that order, through -ByteReader, and returns the first candidate whose bytes have that
        hash, that is not malformed, and whose gate, repository, workflow, and session match. It
        reads no other path, lists no directory, writes nothing, and raises no terminating error.
        It has no clock: expiry at the current time and replay are checked by Test-UxApprovalRecord
        and Find-UxApprovalReceipt. A hash alone is not consent: a receipt is returned only when a
        receipt file with those bytes exists in the store.
    .PARAMETER Repository
        The repository value of the UX run, which is the repository key of -RepositoryRoot.
    .PARAMETER ByteReader
        Scriptblock that takes a path and returns its raw bytes, or null when it is absent or unreadable.
    .PARAMETER StoreRoot
        The store root; by default it is derived from the profile seam.
    .PARAMETER ProfileResolver
        Scriptblock that returns the user profile path, for the default store root.
    .OUTPUTS
        PSCustomObject with exactly the string properties gate, option, repository, workflow_slug,
        receipt_sha256, session, recorded_at, and expires_at (the effective expiry), or null.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [AllowNull()] [AllowEmptyString()] [string] $ReceiptSha256,
        [Parameter(Mandatory)] [AllowNull()] [AllowEmptyString()] [string] $Session,
        [Parameter(Mandatory)] [string] $RepositoryRoot,
        [Parameter(Mandatory)] [AllowNull()] [AllowEmptyString()] [string] $Repository,
        [Parameter(Mandatory)] [AllowNull()] [AllowEmptyString()] [string] $WorkflowSlug,
        [Parameter(Mandatory)] [scriptblock] $ByteReader,
        [string] $StoreRoot,
        [scriptblock] $ProfileResolver
    )

    try {
        if ($ReceiptSha256 -cnotmatch '^[0-9a-f]{64}\z' -or [string]::IsNullOrEmpty($Session)) { return $null }
        if ($WorkflowSlug -cnotmatch '^[a-z0-9]+(?:-[a-z0-9]+)*\z') { return $null }
        $key = Get-UxApprovalRepositoryKey -RepositoryRoot $RepositoryRoot
        if ($Repository -cne $key) { return $null }
        $canonical = Get-UxApprovalLookupCanonicalRoot -Path $RepositoryRoot
        $directory = (Resolve-UxApprovalLookupStoreRoot -RepositoryRoot $RepositoryRoot -ProfileResolver $ProfileResolver -StoreRoot $StoreRoot) + '/' + $key + '/' + $WorkflowSlug
        foreach ($gate in 'G1', 'G2', 'G3', 'G4') {
            $raw = & $ByteReader "$directory/$gate.$ReceiptSha256.json"
            if ($null -eq $raw) { continue }
            $byte = [byte[]]@($raw)
            $sha256 = Get-UxApprovalLookupSha256 -Byte $byte
            if ($sha256 -cne $ReceiptSha256) { continue }
            $receipt = ConvertFrom-UxApprovalReceiptByte -Byte $byte
            if (Get-UxApprovalReceiptDefect -Receipt $receipt -FileNameId $ReceiptSha256 -ByteSha256 $sha256) { continue }
            $expected = [ordered]@{ gate = $gate; repository_sha256 = $key; repository_root = $canonical; workflow = $WorkflowSlug; session_id = $Session }
            if (@($expected.Keys | Where-Object { $receipt[$_] -cne $expected[$_] }).Count -gt 0) { continue }
            return [pscustomobject]@{
                gate           = [string] $receipt['gate']
                option         = [string] $receipt['option']
                repository     = [string] $receipt['repository_sha256']
                workflow_slug  = [string] $receipt['workflow']
                receipt_sha256 = [string] $sha256
                session        = [string] $receipt['session_id']
                recorded_at    = [string] $receipt['created_at']
                expires_at     = (Get-UxApprovalEffectiveExpiry -Receipt $receipt).ToString('yyyy-MM-ddTHH:mm:ss.fffffffZ', [cultureinfo]::InvariantCulture)
            }
        }
        return $null
    } catch {
        # DD-14 rule 4: an error from the reader, the parser, or the store-root derivation gives null.
        Write-Debug "Get-UxApprovalReceiptByHash returned null after an error: $($_.Exception.Message)"
        return $null
    }
}

function Get-UxApprovalReceiptLookup {
    <#
    .SYNOPSIS
        Return the scriptblock that is passed as -ReceiptLookup to Test-UxApprovalRecord and Get-UxResumptionReport.
    .DESCRIPTION
        The scriptblock takes receipt_sha256 and session, by position, and returns the result of
        Get-UxApprovalReceiptByHash for those two values and the values bound here.
    .PARAMETER Repository
        The repository value of the UX run, which is the repository key of -RepositoryRoot.
    .PARAMETER ByteReader
        Scriptblock that takes a path and returns its raw bytes, or null when it is absent or unreadable.
    .PARAMETER StoreRoot
        The store root; by default it is derived from the profile seam.
    .PARAMETER ProfileResolver
        Scriptblock that returns the user profile path, for the default store root.
    .OUTPUTS
        Scriptblock with param($ReceiptSha256, $Session).
    #>
    [CmdletBinding()]
    [OutputType([scriptblock])]
    param(
        [Parameter(Mandatory)] [string] $RepositoryRoot,
        [Parameter(Mandatory)] [AllowNull()] [AllowEmptyString()] [string] $Repository,
        [Parameter(Mandatory)] [AllowNull()] [AllowEmptyString()] [string] $WorkflowSlug,
        [Parameter(Mandatory)] [scriptblock] $ByteReader,
        [string] $StoreRoot,
        [scriptblock] $ProfileResolver
    )

    $bound = @{ RepositoryRoot = $RepositoryRoot; Repository = $Repository; WorkflowSlug = $WorkflowSlug; ByteReader = $ByteReader }
    if ($PSBoundParameters.ContainsKey('StoreRoot')) { $bound.StoreRoot = $StoreRoot }
    if ($PSBoundParameters.ContainsKey('ProfileResolver')) { $bound.ProfileResolver = $ProfileResolver }
    # A closure does not resolve the commands of this module by name when the module is not imported
    # into the global scope, so the closure carries the function body and defines it under its own name.
    $byHash = ${function:Get-UxApprovalReceiptByHash}
    return {
        param($ReceiptSha256, $Session)
        ${function:Get-UxApprovalReceiptByHash} = $byHash
        Get-UxApprovalReceiptByHash -ReceiptSha256 ([string] $ReceiptSha256) -Session ([string] $Session) @bound
    }.GetNewClosure()
}

Export-ModuleMember -Function @('Find-UxApprovalReceipt', 'Get-UxApprovalReceiptByHash', 'Get-UxApprovalReceiptLookup')
