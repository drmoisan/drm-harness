<#
.SYNOPSIS
    Field-shape rules of an approval record (issue #1326, schema S3).

.DESCRIPTION
    Returns the first field rule a record breaks, which Test-UxApprovalRecord reports as
    RECORD_MALFORMED. Two conditions are left to the caller because they have their own codes: an
    absent or null receipt, and an approved_at that is not earlier than receipt.expires_at.

.NOTES
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot 'UxCommon.psm1') -ErrorAction Stop

$script:PermittedScope = @{ G1 = 'none'; G2 = 'none'; G3 = 'preview'; G4 = 'production' }

function Get-UxReceiptReferenceDefect {
    <#
    .SYNOPSIS
        Return the first rule that a present receipt reference breaks, or null.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [object] $Receipt, [AllowNull()] [object] $ApprovedAt)

    if (-not (Test-UxObject -Value $Receipt)) { return 'receipt must be an object' }
    if (-not (Test-UxPattern -Value (Get-UxField -InputObject $Receipt -Name 'receipt_sha256') -Form Sha256)) { return 'receipt.receipt_sha256 must be 64 lowercase hexadecimal characters' }
    if (-not (Test-UxNonEmptyString -Value (Get-UxField -InputObject $Receipt -Name 'session'))) { return 'receipt.session must be a non-empty string' }
    $recorded = ConvertTo-UxInstant -Value (Get-UxField -InputObject $Receipt -Name 'recorded_at')
    if ($null -eq $recorded) { return 'receipt.recorded_at must be an ISO 8601 UTC date-time' }
    $expires = ConvertTo-UxInstant -Value (Get-UxField -InputObject $Receipt -Name 'expires_at')
    if ($null -eq $expires) { return 'receipt.expires_at must be an ISO 8601 UTC date-time' }
    if ($expires -le $recorded) { return 'receipt.expires_at must be later than receipt.recorded_at' }
    if ($ApprovedAt -lt $recorded) { return 'approved_at must not be earlier than receipt.recorded_at' }
    return $null
}

function Get-UxDependencyDefect {
    <#
    .SYNOPSIS
        Return the first rule that the depends_on list breaks, or null.
    .DESCRIPTION
        G2, G3, and G4 must name the immediately preceding gate, so the closure over gate tags
        reaches every downstream gate.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] [object] $DependsOn, [Parameter(Mandatory)] [string] $Gate)

    if (-not (Test-UxList -Value $DependsOn)) { return 'depends_on must be a list' }
    foreach ($tag in $DependsOn) {
        if (-not (Test-UxDependencyTag -Value $tag)) { return 'a depends_on entry must be gate:G1 to gate:G4 or input:<tag>' }
    }
    $number = [int] $Gate.Substring(1)
    if ($number -gt 1 -and @($DependsOn) -cnotcontains "gate:G$($number - 1)") { return "depends_on of $Gate must contain gate:G$($number - 1)" }
    return $null
}

function Get-UxReuseDefect {
    <#
    .SYNOPSIS
        Return the first field rule that the optional reuses list breaks, or null.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] [object] $Reuses)

    if (-not (Test-UxList -Value $Reuses)) { return 'reuses must be a list' }
    foreach ($entry in $Reuses) {
        if (-not (Test-UxObject -Value $entry)) { return 'a reuses entry must be an object' }
        if (-not (Test-UxPattern -Value (Get-UxField -InputObject $entry -Name 'workflow_slug') -Form Slug)) { return 'a reuses workflow_slug must be kebab-case' }
        if (-not (Test-UxPattern -Value (Get-UxField -InputObject $entry -Name 'gate') -Form Gate)) { return 'a reuses gate must be G1 to G4' }
        if (-not (Test-UxNonEmptyString -Value (Get-UxField -InputObject $entry -Name 'approval_record_path'))) { return 'a reuses approval_record_path must be a non-empty string' }
        if (-not (Test-UxPattern -Value (Get-UxField -InputObject $entry -Name 'manifest_sha256') -Form Sha256)) { return 'a reuses manifest_sha256 must be 64 lowercase hexadecimal characters' }
    }
    return $null
}

function Get-UxApprovalRecordDefect {
    <#
    .SYNOPSIS
        Return the first S3 field rule that an approval record breaks, or null.
    .PARAMETER Record
        The parsed record; null is a defect.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [AllowNull()] [hashtable] $Record)

    if ($null -eq $Record) { return 'the record is not a JSON object' }
    if (-not (Test-UxSchemaVersion -Value (Get-UxField -InputObject $Record -Name 'schema_version'))) { return 'schema_version must be 1' }
    $gate = Get-UxField -InputObject $Record -Name 'gate'
    if (-not (Test-UxPattern -Value $gate -Form Gate)) { return 'gate must be G1 to G4' }
    $scope = Get-UxField -InputObject $Record -Name 'scope'
    if (-not (Test-UxObject -Value $scope)) { return 'scope must be an object' }
    if (-not (Test-UxNonEmptyString -Value (Get-UxField -InputObject $scope -Name 'repository'))) { return 'scope.repository must be a non-empty string' }
    if (-not (Test-UxPattern -Value (Get-UxField -InputObject $scope -Name 'workflow_slug') -Form Slug)) { return 'scope.workflow_slug must be kebab-case' }
    if (-not (Test-UxNonEmptyString -Value (Get-UxField -InputObject $Record -Name 'option'))) { return 'option must be a non-empty string' }
    if ((Test-UxField -InputObject $Record -Name 'candidate_lineage') -and -not (Test-UxNonEmptyStringList -Value (Get-UxField -InputObject $Record -Name 'candidate_lineage'))) { return 'candidate_lineage must be a list of non-empty strings' }
    if (-not (Test-UxPattern -Value (Get-UxField -InputObject $Record -Name 'manifest_sha256') -Form Sha256)) { return 'manifest_sha256 must be 64 lowercase hexadecimal characters' }
    $approvedAt = ConvertTo-UxInstant -Value (Get-UxField -InputObject $Record -Name 'approved_at')
    if ($null -eq $approvedAt) { return 'approved_at must be an ISO 8601 UTC date-time' }
    if (-not (Test-UxNonEmptyStringList -Value (Get-UxField -InputObject $Record -Name 'accepted_uncertainties'))) { return 'accepted_uncertainties must be a list of non-empty strings' }
    if ((Get-UxField -InputObject $Record -Name 'next_permitted_scope') -isnot [string] -or $Record['next_permitted_scope'] -cne $script:PermittedScope[$gate]) { return "next_permitted_scope of $gate must be $($script:PermittedScope[$gate])" }
    if ((Get-UxField -InputObject $Record -Name 'source') -isnot [string]) { return 'source must be a string' }
    if ((Test-UxField -InputObject $Record -Name 'fixture') -and (Get-UxField -InputObject $Record -Name 'fixture') -isnot [bool]) { return 'fixture must be a boolean' }
    $defect = Get-UxDependencyDefect -DependsOn (Get-UxField -InputObject $Record -Name 'depends_on') -Gate $gate
    if (-not $defect -and (Test-UxField -InputObject $Record -Name 'reuses')) { $defect = Get-UxReuseDefect -Reuses (Get-UxField -InputObject $Record -Name 'reuses') }
    $receipt = Get-UxField -InputObject $Record -Name 'receipt'
    if (-not $defect -and $null -ne $receipt) { $defect = Get-UxReceiptReferenceDefect -Receipt $receipt -ApprovedAt $approvedAt }
    if ($defect) { return $defect }
    return $null
}

Export-ModuleMember -Function @('Get-UxApprovalRecordDefect')
