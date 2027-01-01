<#
.SYNOPSIS
    Application profile reading of the UX workflow library (issue #1326, schemas S5 and S6).

.DESCRIPTION
    A consuming repository selects a shipped profile in .dev/ux/application-profile.json, which may
    replace production_paths and preview_paths. There is no default profile: an absent selection is
    a refusal. Both files are read only through the mandatory -ByteReader scriptblock.

.NOTES
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot 'UxCommon.psm1') -ErrorAction Stop

$script:BoundaryCheck = [string[]]@('http', 'ipc', 'sidecar_lifecycle')
$script:ViewportKey = [string[]]@('name', 'width', 'height')

function Get-UxPathListDefect {
    <#
    .SYNOPSIS
        Return why a pattern list is not a non-empty list of repository-relative patterns, or null.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] [object] $Value, [Parameter(Mandatory)] [string] $Name)

    if (-not (Test-UxList -Value $Value) -or $Value.Count -eq 0) { return "$Name must be a non-empty list" }
    foreach ($pattern in $Value) {
        if (-not (Test-UxRepositoryPath -Value $pattern)) { return "a $Name entry must be a non-empty repository-relative pattern" }
    }
    return $null
}

function Get-UxPathOverlap {
    <#
    .SYNOPSIS
        Return the first pattern that is in both lists, or null.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [object[]] $Production, [Parameter(Mandatory)] [object[]] $Preview)

    return $Production | Where-Object { $Preview -ccontains $_ } | Select-Object -First 1
}

function Get-UxSizeListDefect {
    <#
    .SYNOPSIS
        Return the first rule a named width and height list breaks, or null.
    .DESCRIPTION
        -Strict adds the evidence_viewports rules: a kebab-case name and no other key.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] [object] $Value, [Parameter(Mandatory)] [string] $Name, [switch] $Strict)

    if (-not (Test-UxList -Value $Value) -or $Value.Count -eq 0) { return "$Name must be a non-empty list" }
    $seen = [System.Collections.Generic.HashSet[string]]::new()
    foreach ($entry in $Value) {
        if (-not (Test-UxObject -Value $entry)) { return "a $Name entry must be an object" }
        $entryName = Get-UxField -InputObject $entry -Name 'name'
        if (-not (Test-UxNonEmptyString -Value $entryName)) { return "a $Name name must be a non-empty string" }
        if ($Strict -and -not (Test-UxPattern -Value $entryName -Form Slug)) { return "a $Name name must be kebab-case" }
        if (-not $seen.Add($entryName)) { return "the $Name name $entryName is repeated" }
        foreach ($dimension in 'width', 'height') {
            if (-not (Test-UxPositiveInteger -Value (Get-UxField -InputObject $entry -Name $dimension))) { return "the $Name $dimension of $entryName must be a positive integer" }
        }
        if ($Strict -and @($entry.PSBase.Keys | Where-Object { $script:ViewportKey -cnotcontains $_ }).Count -gt 0) { return "the $Name entry $entryName must hold only name, width, and height" }
    }
    return $null
}

function Get-UxProfileDefect {
    <#
    .SYNOPSIS
        Return the first S5 rule a parsed profile breaks, or null.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] [hashtable] $Content, [Parameter(Mandatory)] [string] $ProfileId)

    if ($null -eq $Content) { return 'the file is not a JSON object' }
    if (-not (Test-UxSchemaVersion -Value (Get-UxField -InputObject $Content -Name 'schema_version'))) { return 'schema_version must be 1' }
    $declaredId = Get-UxField -InputObject $Content -Name 'profile_id'
    # The selected id is kebab-case and names the file, so one ordinal comparison proves both rules.
    if ($declaredId -isnot [string] -or $declaredId -cne $ProfileId) { return "profile_id must be $ProfileId" }
    if (-not (Test-UxNonEmptyString -Value (Get-UxField -InputObject $Content -Name 'description'))) { return 'description must be a non-empty string' }
    foreach ($name in 'production_paths', 'preview_paths') {
        $defect = Get-UxPathListDefect -Value (Get-UxField -InputObject $Content -Name $name) -Name $name
        if ($defect) { return $defect }
    }
    $overlap = Get-UxPathOverlap -Production $Content['production_paths'] -Preview $Content['preview_paths']
    if ($overlap) { return "the pattern $overlap is in both path lists" }
    $checks = Get-UxField -InputObject $Content -Name 'boundary_checks'
    if (-not (Test-UxList -Value $checks)) { return 'boundary_checks must be a list' }
    foreach ($check in $checks) {
        if ($check -isnot [string] -or $script:BoundaryCheck -cnotcontains $check) { return "a boundary_checks entry must be one of $($script:BoundaryCheck -join ', ')" }
    }
    $defect = Get-UxSizeListDefect -Value (Get-UxField -InputObject $Content -Name 'capture_window_sizes') -Name 'capture_window_sizes'
    if (-not $defect -and (Test-UxField -InputObject $Content -Name 'evidence_viewports')) {
        $defect = Get-UxSizeListDefect -Value (Get-UxField -InputObject $Content -Name 'evidence_viewports') -Name 'evidence_viewports' -Strict
    }
    if ($defect) { return $defect }
    return $null
}

function Get-UxSelectionDefect {
    <#
    .SYNOPSIS
        Return the first S6 field rule a parsed selection breaks, or null.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] [hashtable] $Selection)

    if ($null -eq $Selection) { return 'the file is not a JSON object' }
    if (-not (Test-UxSchemaVersion -Value (Get-UxField -InputObject $Selection -Name 'schema_version'))) { return 'schema_version must be 1' }
    if (-not (Test-UxPattern -Value (Get-UxField -InputObject $Selection -Name 'profile_id') -Form Slug)) { return 'profile_id must be kebab-case' }
    foreach ($name in 'production_paths', 'preview_paths') {
        if (-not (Test-UxField -InputObject $Selection -Name $name)) { continue }
        $defect = Get-UxPathListDefect -Value (Get-UxField -InputObject $Selection -Name $name) -Name $name
        if ($defect) { return $defect }
    }
    return $null
}

function ConvertTo-UxProfileRefusal {
    <#
    .SYNOPSIS
        Return the result of a refused profile lookup.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [string] $Code, [Parameter(Mandatory)] [string] $NextAction)

    return [pscustomobject]@{ Found = $false; Profile = $null; ReasonCode = $Code; NextAction = $NextAction }
}

function Get-UxApplicationProfile {
    <#
    .SYNOPSIS
        Return the selected application profile with its path overrides applied.
    .DESCRIPTION
        Refuses with PROFILE_NOT_SELECTED (selection unreadable), SELECTION_MALFORMED,
        PROFILE_UNKNOWN (profile file unreadable), or PROFILE_MALFORMED. Never returns a default.
    .PARAMETER SelectionPath
        The selection file, normally .dev/ux/application-profile.json.
    .PARAMETER ProfileRoot
        The directory that holds <profile_id>.json files.
    .PARAMETER ByteReader
        Scriptblock that takes a path and returns its raw bytes, or null when it is unreadable.
    .OUTPUTS
        PSCustomObject with Found, Profile (an object with the S5 field names, or null), ReasonCode
        (null when found), and NextAction. An absent evidence_viewports is returned as null.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [string] $SelectionPath,
        [Parameter(Mandatory)] [string] $ProfileRoot,
        [Parameter(Mandatory)] [scriptblock] $ByteReader
    )

    $byte = Read-UxByte -Path $SelectionPath -ByteReader $ByteReader
    if ($null -eq $byte) { return ConvertTo-UxProfileRefusal 'PROFILE_NOT_SELECTED' "Ask the owner to select an application profile and record it in $SelectionPath." }
    $selection = ConvertFrom-UxJsonByte -Byte $byte
    $defect = Get-UxSelectionDefect -Selection $selection
    if ($defect) { return ConvertTo-UxProfileRefusal 'SELECTION_MALFORMED' "Correct ${SelectionPath}: $defect." }

    $profileId = $selection['profile_id']
    $profilePath = "$ProfileRoot/$profileId.json"
    $byte = Read-UxByte -Path $profilePath -ByteReader $ByteReader
    if ($null -eq $byte) { return ConvertTo-UxProfileRefusal 'PROFILE_UNKNOWN' "Select a shipped profile in ${SelectionPath}: $profilePath is unreadable." }
    $content = ConvertFrom-UxJsonByte -Byte $byte
    $defect = Get-UxProfileDefect -Content $content -ProfileId $profileId
    if ($defect) { return ConvertTo-UxProfileRefusal 'PROFILE_MALFORMED' "Correct ${profilePath}: $defect." }

    $production = if (Test-UxField -InputObject $selection -Name 'production_paths') { $selection['production_paths'] } else { $content['production_paths'] }
    $preview = if (Test-UxField -InputObject $selection -Name 'preview_paths') { $selection['preview_paths'] } else { $content['preview_paths'] }
    $overlap = Get-UxPathOverlap -Production $production -Preview $preview
    if ($overlap) { return ConvertTo-UxProfileRefusal 'SELECTION_MALFORMED' "Correct ${SelectionPath}: the pattern $overlap is both a production and a preview path." }
    return [pscustomobject]@{
        Found      = $true
        Profile    = [pscustomobject]@{
            schema_version       = 1
            profile_id           = $profileId
            description          = $content['description']
            production_paths     = [string[]] @($production)
            preview_paths        = [string[]] @($preview)
            boundary_checks      = [string[]] $content['boundary_checks']
            capture_window_sizes = [object[]] $content['capture_window_sizes']
            evidence_viewports   = $content['evidence_viewports']
        }
        ReasonCode = $null
        NextAction = "Use the application profile $profileId."
    }
}

Export-ModuleMember -Function @('Get-UxApplicationProfile')
