<#
.SYNOPSIS
    Approval manifest generation, hashing, and staleness check of the UX workflow library.

.DESCRIPTION
    An approval manifest (issue #1326, schema S4) is .dev/ux/<slug>/approvals/<gate>-<n>.manifest.json:
    schema_version 1, gate, workflow_slug, entries of {path, sha256} sorted by ordinal path, and an
    optional penpot list of {file_id, page_id, board_id, export_path, export_sha256}. Its canonical
    bytes are UTF-8 without BOM, LF line endings, ordinal key order, two-space indentation, and one
    trailing LF. manifest_sha256 is the SHA-256 of the raw file bytes in lowercase hexadecimal.

    Every file is read through the mandatory -ByteReader scriptblock, which takes a path and returns
    the raw bytes, or null when the file is unreadable. No function writes a file.

.NOTES
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot 'UxCommon.psm1') -ErrorAction Stop

$script:PenpotIdField = [string[]]@('file_id', 'page_id', 'board_id', 'export_path')

function Get-UxApprovalManifestHash {
    <#
    .SYNOPSIS
        Return the lowercase SHA-256 of a manifest file's raw bytes, or null when it is unreadable.
    .PARAMETER ManifestPath
        The manifest path passed to the byte reader.
    .PARAMETER ByteReader
        Scriptblock that takes a path and returns its raw bytes, or null when it is unreadable.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $ManifestPath,
        [Parameter(Mandatory)] [scriptblock] $ByteReader
    )

    $byte = Read-UxByte -Path $ManifestPath -ByteReader $ByteReader
    if ($null -eq $byte) { return $null }
    return Get-UxByteSha256 -Byte $byte
}

function Get-UxReceiptHash {
    <#
    .SYNOPSIS
        Return the lowercase SHA-256 of a receipt file's raw bytes, or null when it is unreadable.
    .DESCRIPTION
        The value is the receipt.receipt_sha256 field of an approval record.
    .PARAMETER ReceiptPath
        The receipt path passed to the byte reader.
    .PARAMETER ByteReader
        Scriptblock that takes a path and returns its raw bytes, or null when it is unreadable.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $ReceiptPath,
        [Parameter(Mandatory)] [scriptblock] $ByteReader
    )

    $byte = Read-UxByte -Path $ReceiptPath -ByteReader $ByteReader
    if ($null -eq $byte) { return $null }
    return Get-UxByteSha256 -Byte $byte
}

function Get-UxManifestPathDefect {
    <#
    .SYNOPSIS
        Return why a path is not repository-relative with forward slashes, or null.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] [object] $Path)

    if (-not (Test-UxRepositoryPath -Value $Path)) { return 'is not a non-empty repository-relative path' }
    if ($Path.Contains([string][char]92)) { return 'contains a backslash' }
    return $null
}

function Get-UxManifestDefect {
    <#
    .SYNOPSIS
        Return the first S4 rule a parsed manifest breaks, or null for a well-formed manifest.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [hashtable] $Manifest)

    if (-not (Test-UxSchemaVersion -Value (Get-UxField -InputObject $Manifest -Name 'schema_version'))) { return 'schema_version must be 1' }
    if (-not (Test-UxPattern -Value (Get-UxField -InputObject $Manifest -Name 'gate') -Form Gate)) { return 'gate must be G1 to G4' }
    if (-not (Test-UxPattern -Value (Get-UxField -InputObject $Manifest -Name 'workflow_slug') -Form Slug)) { return 'workflow_slug must be kebab-case' }
    $entries = Get-UxField -InputObject $Manifest -Name 'entries'
    if (-not (Test-UxList -Value $entries) -or $entries.Count -eq 0) { return 'entries must be a non-empty list' }
    $previous = $null
    foreach ($entry in $entries) {
        $path = Get-UxField -InputObject $entry -Name 'path'
        $defect = Get-UxManifestPathDefect -Path $path
        if ($defect) { return "an entries path $defect" }
        if (-not (Test-UxPattern -Value (Get-UxField -InputObject $entry -Name 'sha256') -Form Sha256)) { return "the sha256 of $path must be 64 lowercase hexadecimal characters" }
        # Strict ordinal order also rejects a duplicate path.
        if ($null -ne $previous -and [string]::CompareOrdinal($previous, $path) -ge 0) { return "entries must be sorted by ordinal path without duplicates at $path" }
        $previous = $path
    }
    if (-not (Test-UxField -InputObject $Manifest -Name 'penpot')) { return $null }
    $penpot = Get-UxField -InputObject $Manifest -Name 'penpot'
    if (-not (Test-UxList -Value $penpot)) { return 'penpot must be a list' }
    foreach ($item in $penpot) {
        foreach ($name in $script:PenpotIdField) {
            if (-not (Test-UxNonEmptyString -Value (Get-UxField -InputObject $item -Name $name))) { return "a penpot $name must be a non-empty string" }
        }
        if (-not (Test-UxPattern -Value (Get-UxField -InputObject $item -Name 'export_sha256') -Form Sha256)) { return 'a penpot export_sha256 must be 64 lowercase hexadecimal characters' }
    }
    return $null
}

function Read-UxApprovalManifest {
    <#
    .SYNOPSIS
        Read one manifest once and return its hash, its parsed content, and its first defect.
    .DESCRIPTION
        Private to the library. Sha256 is null when the file is unreadable; Manifest is null when
        the content is malformed, and Defect then names the broken rule.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [AllowNull()] [AllowEmptyString()] [string] $ManifestPath,
        [Parameter(Mandatory)] [scriptblock] $ByteReader
    )

    $byte = Read-UxByte -Path $ManifestPath -ByteReader $ByteReader
    if ($null -eq $byte) { return [pscustomobject]@{ Sha256 = $null; Manifest = $null; Defect = 'the manifest is unreadable' } }
    $manifest = ConvertFrom-UxJsonByte -Byte $byte
    $defect = if ($null -eq $manifest) { 'the manifest is not a JSON object' } else { Get-UxManifestDefect -Manifest $manifest }
    if ($defect) { $manifest = $null }
    return [pscustomobject]@{ Sha256 = (Get-UxByteSha256 -Byte $byte); Manifest = $manifest; Defect = $defect }
}

function ConvertTo-UxManifestJsonObject {
    <#
    .SYNOPSIS
        Render one flat object of string fields with ordinal keys at the list-entry indentation.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [hashtable] $Field)

    $names = [string[]]@($Field.Keys)
    [array]::Sort($names, [System.StringComparer]::Ordinal)
    $encoder = [System.Text.Encodings.Web.JavaScriptEncoder]::UnsafeRelaxedJsonEscaping
    $lines = foreach ($name in $names) { "      `"$name`": `"$($encoder.Encode($Field[$name]))`"" }
    return "    {`n$($lines -join ",`n")`n    }"
}

function New-UxApprovalManifest {
    <#
    .SYNOPSIS
        Build the canonical text of an approval manifest and its SHA-256. Writes no file.
    .DESCRIPTION
        Hashes every evidence file and every Penpot export through the byte reader. Throws an error
        that names the input for an invalid gate or slug, an empty or duplicate path list, a path
        that is not repository-relative with forward slashes, an empty Penpot identifier, or an
        unreadable file.
    .PARAMETER Gate
        The gate, G1 to G4.
    .PARAMETER WorkflowSlug
        The kebab-case workflow slug.
    .PARAMETER EvidencePaths
        The repository-relative evidence paths, in any order.
    .PARAMETER Penpot
        Optional objects with file_id, page_id, board_id, and export_path. The export hash is computed.
    .PARAMETER ByteReader
        Scriptblock that takes a path and returns its raw bytes, or null when it is unreadable.
    .OUTPUTS
        PSCustomObject with Text, whose UTF-8 bytes without BOM are the file content, and Sha256.
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Pure in-memory factory that changes no system state; the name is fixed by the issue #1326 contract.')]
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $Gate,
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $WorkflowSlug,
        [Parameter(Mandatory)] [AllowEmptyCollection()] [AllowEmptyString()] [string[]] $EvidencePaths,
        [AllowNull()] [AllowEmptyCollection()] [object[]] $Penpot,
        [Parameter(Mandatory)] [scriptblock] $ByteReader
    )

    if (-not (Test-UxPattern -Value $Gate -Form Gate)) { throw "Gate must be G1 to G4; found '$Gate'." }
    if (-not (Test-UxPattern -Value $WorkflowSlug -Form Slug)) { throw "WorkflowSlug must be kebab-case; found '$WorkflowSlug'." }
    if ($EvidencePaths.Count -eq 0) { throw 'EvidencePaths must name at least one evidence file.' }
    $paths = [string[]]@($EvidencePaths)
    [array]::Sort($paths, [System.StringComparer]::Ordinal)
    $previous = $null
    $entries = foreach ($path in $paths) {
        $defect = Get-UxManifestPathDefect -Path $path
        if ($defect) { throw "EvidencePaths entry '$path' $defect." }
        if ($path -ceq $previous) { throw "EvidencePaths entry '$path' is listed more than once." }
        $previous = $path
        $byte = Read-UxByte -Path $path -ByteReader $ByteReader
        if ($null -eq $byte) { throw "EvidencePaths entry '$path' is unreadable." }
        ConvertTo-UxManifestJsonObject -Field @{ path = $path; sha256 = (Get-UxByteSha256 -Byte $byte) }
    }
    $exports = foreach ($item in @($Penpot | Where-Object { $null -ne $_ })) {
        $field = @{}
        foreach ($name in $script:PenpotIdField) {
            $field[$name] = Get-UxField -InputObject $item -Name $name
            if (-not (Test-UxNonEmptyString -Value $field[$name])) { throw "Penpot $name must be a non-empty string." }
        }
        $byte = Read-UxByte -Path $field.export_path -ByteReader $ByteReader
        if ($null -eq $byte) { throw "Penpot export_path '$($field.export_path)' is unreadable." }
        $field.export_sha256 = Get-UxByteSha256 -Byte $byte
        ConvertTo-UxManifestJsonObject -Field $field
    }

    # The top-level keys are written in ordinal order: entries, gate, penpot, schema_version, workflow_slug.
    $member = [System.Collections.Generic.List[string]]::new()
    $member.Add("  `"entries`": [`n$(@($entries) -join ",`n")`n  ]")
    $member.Add("  `"gate`": `"$Gate`"")
    if ($exports) { $member.Add("  `"penpot`": [`n$(@($exports) -join ",`n")`n  ]") }
    $member.Add('  "schema_version": 1')
    $member.Add("  `"workflow_slug`": `"$WorkflowSlug`"")
    $text = "{`n$($member -join ",`n")`n}`n"
    return [pscustomobject]@{ Text = $text; Sha256 = (Get-UxByteSha256 -Byte ([System.Text.UTF8Encoding]::new($false).GetBytes($text))) }
}

function Test-UxApprovalManifestCurrent {
    <#
    .SYNOPSIS
        Recompute a manifest and every file it lists, and report each missing and changed path.
    .DESCRIPTION
        MANIFEST_MISSING and MANIFEST_MALFORMED stop the check and are then the only code.
        MANIFEST_HASH_MISMATCH does not stop it, so the listed files are still checked. The other
        codes are ENTRY_MISSING, ENTRY_HASH_MISMATCH, PENPOT_EXPORT_MISSING, and
        PENPOT_EXPORT_HASH_MISMATCH. An unreadable manifest is listed in MissingPaths and a manifest
        with another hash in ChangedPaths, together with the evidence and Penpot export paths.
    .PARAMETER ManifestPath
        The manifest path passed to the byte reader.
    .PARAMETER ExpectedSha256
        The approved manifest hash, compared case-insensitively.
    .PARAMETER ByteReader
        Scriptblock that takes a path and returns its raw bytes, or null when it is unreadable.
    .OUTPUTS
        PSCustomObject with Current, ReasonCodes, MissingPaths, and ChangedPaths.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $ManifestPath,
        [Parameter(Mandatory)] [AllowNull()] [AllowEmptyString()] [string] $ExpectedSha256,
        [Parameter(Mandatory)] [scriptblock] $ByteReader
    )

    $codes = [System.Collections.Generic.List[string]]::new()
    $missing = [System.Collections.Generic.List[string]]::new()
    $changed = [System.Collections.Generic.List[string]]::new()
    $read = Read-UxApprovalManifest -ManifestPath $ManifestPath -ByteReader $ByteReader
    if ($null -eq $read.Sha256) {
        $codes.Add('MANIFEST_MISSING')
        $missing.Add($ManifestPath)
    } elseif ($null -eq $read.Manifest) {
        $codes.Add('MANIFEST_MALFORMED')
    } else {
        if ($read.Sha256 -ne $ExpectedSha256) {
            $codes.Add('MANIFEST_HASH_MISMATCH')
            $changed.Add($ManifestPath)
        }
        $listed = @(
            foreach ($entry in $read.Manifest['entries']) { [pscustomobject]@{ Kind = 'ENTRY'; Path = $entry['path']; Sha256 = $entry['sha256'] } }
            foreach ($item in $read.Manifest['penpot']) { [pscustomobject]@{ Kind = 'PENPOT_EXPORT'; Path = $item['export_path']; Sha256 = $item['export_sha256'] } }
        )
        foreach ($file in $listed) {
            $byte = Read-UxByte -Path $file.Path -ByteReader $ByteReader
            if ($null -eq $byte) { $code = "$($file.Kind)_MISSING"; $target = $missing }
            elseif ((Get-UxByteSha256 -Byte $byte) -cne $file.Sha256) { $code = "$($file.Kind)_HASH_MISMATCH"; $target = $changed }
            else { continue }
            if (-not $codes.Contains($code)) { $codes.Add($code) }
            if (-not $target.Contains($file.Path)) { $target.Add($file.Path) }
        }
    }
    return [pscustomobject]@{
        Current      = $codes.Count -eq 0
        ReasonCodes  = $codes.ToArray()
        MissingPaths = $missing.ToArray()
        ChangedPaths = $changed.ToArray()
    }
}

Export-ModuleMember -Function @(
    'Get-UxApprovalManifestHash', 'Get-UxReceiptHash', 'New-UxApprovalManifest', 'Test-UxApprovalManifestCurrent'
    'Read-UxApprovalManifest'
)
