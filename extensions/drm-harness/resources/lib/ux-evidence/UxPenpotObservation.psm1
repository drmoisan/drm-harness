<#
.SYNOPSIS
    Classification of Penpot tool observations for the gated UX workflow (issue #1329).

.DESCRIPTION
    PowerShell cannot call the Penpot MCP server, so the agent calls the tool and writes one JSON
    observation per call: tool, ok, error_text, session_id, file_id, page_id, board_id,
    returned_kind, source, and fixture. The functions here decide what an observation proves. Only
    ok: true with a session is a success; every unrecognized result keeps its text and is an error.

    An observation counts as live only when it says so exactly and is not marked as a fixture, so a
    test response can never appear as a live result.

.NOTES
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot 'UxEvidenceCapture.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot '../ux-workflow/UxCommon.psm1') -ErrorAction Stop

$script:TargetField = [string[]]@('file_id', 'page_id', 'board_id')
$script:ImplicitTarget = [string[]]@('selection', 'page-focus', 'browser-focus')

function ConvertTo-UxPenpotClassification {
    <#
    .SYNOPSIS
        Classify one observation as a success or as a failure with its code.
    .DESCRIPTION
        A value of the wrong type is never read as the documented one: an error_text that is not text is an error and
        is kept as JSON text, a source counts as live only when it is the text live, and a tagging value other than
        null and the text unavailable is an unknown error.
    .PARAMETER Observation
        Parsed observation. Null means that no penpot tool was observed.
    .OUTPUTS
        PSCustomObject with Ok, Code, Reason, ErrorText, Source, and Detail. Detail holds the same
        facts in the form of the detail field of a journal record.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [AllowNull()] [AllowEmptyString()] [object] $Observation)

    $code = $reason = $null
    $errorValue = Get-UxField -InputObject $Observation -Name 'error_text'
    $errorText = if ($null -eq $errorValue) { '' } elseif ($errorValue -is [string]) { $errorValue } else { ConvertTo-Json -InputObject $errorValue -Depth 100 -Compress }
    if ($null -ne $Observation -and -not (Test-UxObject -Value $Observation)) {
        $code = 'PENPOT_UNKNOWN_ERROR'
        $errorText = [string] $Observation
    } elseif (-not (Test-UxNonEmptyString -Value (Get-UxField -InputObject $Observation -Name 'tool'))) {
        $code = 'PENPOT_NOT_CONFIGURED'
    } elseif ($errorText.Contains('File system access is not enabled on the MCP server!', [System.StringComparison]::Ordinal)) {
        $code = 'PENPOT_UNSUPPORTED_OPERATION'
    } elseif ($errorText.Contains('appears to be suspended', [System.StringComparison]::Ordinal)) {
        $code = 'PENPOT_DISCONNECTED'
        $reason = 'tab_suspended'
    } elseif (-not (Test-UxNonEmptyString -Value (Get-UxField -InputObject $Observation -Name 'session_id'))) {
        $code = 'PENPOT_DISCONNECTED'
        $reason = 'no_session'
    } else {
        # The type is checked, because the text "false" is true in a PowerShell condition.
        $ok = Get-UxField -InputObject $Observation -Name 'ok'
        $tagging = Get-UxField -InputObject $Observation -Name 'tagging'
        $isTaggingKnown = $null -eq $tagging -or ($tagging -is [string] -and $tagging -ceq 'unavailable')
        if (-not ($ok -is [bool] -and $ok) -or $errorText -or -not $isTaggingKnown) { $code = 'PENPOT_UNKNOWN_ERROR' }
    }

    $isFixture = Test-UxField -InputObject $Observation -Name 'fixture'
    if ($isFixture) {
        $flag = Get-UxField -InputObject $Observation -Name 'fixture'
        $isFixture = -not ($flag -is [bool] -and -not $flag)
    }
    $source = Get-UxField -InputObject $Observation -Name 'source'
    $source = if (-not $isFixture -and $source -is [string] -and $source -ceq 'live') { 'live' } else { 'fixture' }

    $detail = @{}
    if ($code) { $detail.code = $code }
    if ($reason) { $detail.reason = $reason }
    if ($errorText) { $detail.error_text = $errorText }
    if ((Get-UxField -InputObject $Observation -Name 'tagging') -ceq 'unavailable') { $detail.tagging = 'unavailable' }
    return [pscustomobject]@{ Ok = -not $code; Code = $code; Reason = $reason; ErrorText = $errorText; Source = $source; Detail = $detail }
}

function Get-UxPenpotCapability {
    <#
    .SYNOPSIS
        Report the Penpot capability state that one observation proves.
    .DESCRIPTION
        State is not_configured, configured_unauthenticated, connected, disconnected, or unverified.
        An observation that proves none of the other states is unverified.
    .OUTPUTS
        PSCustomObject with State, Code, Reason, ErrorText, and Source.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [AllowNull()] [AllowEmptyString()] [object] $Observation)

    $result = ConvertTo-UxPenpotClassification -Observation $Observation
    $report = [pscustomobject]@{ State = 'unverified'; Code = $result.Code; Reason = $result.Reason; ErrorText = $result.ErrorText; Source = $result.Source }
    if ($result.Code -ceq 'PENPOT_NOT_CONFIGURED') {
        $report.State = 'not_configured'
    } elseif ((Get-UxField -InputObject $Observation -Name 'returned_kind') -ceq 'auth_required') {
        $report.State = 'configured_unauthenticated'
        $report.Code = $null
        $report.Reason = 'auth_required'
    } elseif ($null -eq (Get-UxField -InputObject $Observation -Name 'ok')) {
        # A tool was seen but not called, so its missing session says nothing about the connection.
        $report.Code = $report.Reason = $null
    } elseif ($result.Code -ceq 'PENPOT_DISCONNECTED') {
        $report.State = 'disconnected'
    } elseif ($result.Ok -and (Test-UxNonEmptyString -Value (Get-UxField -InputObject $Observation -Name 'file_id')) -and (Test-UxNonEmptyString -Value (Get-UxField -InputObject $Observation -Name 'page_id'))) {
        $report.State = 'connected'
    }
    return $report
}

function Test-UxPenpotTarget {
    <#
    .SYNOPSIS
        Return true for a target with explicit file_id, page_id, and board_id values.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] [object] $Target)

    foreach ($name in $script:TargetField) {
        $value = Get-UxField -InputObject $Target -Name $name
        if (-not (Test-UxNonEmptyString -Value $value) -or $script:ImplicitTarget -contains $value) { return $false }
    }
    return $true
}

function Test-UxPenpotWrite {
    <#
    .SYNOPSIS
        Return true for a write that the adapter offers: create or property-change on an explicit target.
    .DESCRIPTION
        Delete, replace, and every other kind are refused, so no adapter step can remove owner content.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] [object] $Kind, [AllowNull()] [object] $Target)

    return ('create', 'property-change' -ccontains $Kind) -and (Test-UxPenpotTarget -Target $Target)
}

function Test-UxPenpotScope {
    <#
    .SYNOPSIS
        Compare the observed file, page, and board with an explicit target.
    .DESCRIPTION
        An observed identifier that is absent or is not a non-empty text differs from every target.
    .OUTPUTS
        PSCustomObject with Ok, Code, Message, and Source.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [AllowNull()] [object] $Observation,
        [Parameter(Mandatory)] [AllowNull()] [object] $Target
    )

    $seen = ConvertTo-UxPenpotClassification -Observation $Observation
    $result = [pscustomobject]@{ Ok = $false; Code = $seen.Code; Message = $seen.ErrorText; Source = $seen.Source }
    if (-not (Test-UxPenpotTarget -Target $Target)) {
        $result.Code = 'PENPOT_UNSUPPORTED_OPERATION'
        $result.Message = 'A target must name file_id, page_id, and board_id explicitly.'
    } elseif ($seen.Ok) {
        # The type is checked first, because -cne filters a list instead of comparing it.
        $different = @($script:TargetField | Where-Object {
                $value = Get-UxField -InputObject $Observation -Name $_
                -not (Test-UxNonEmptyString -Value $value) -or $value -cne (Get-UxField -InputObject $Target -Name $_)
            })
        $result.Ok = $different.Count -eq 0
        if (-not $result.Ok) {
            $result.Code = 'PENPOT_SCOPE_MISMATCH'
            $result.Message = "The observed $($different -join ', ') differs from the target."
        }
    }
    return $result
}

function Test-UxSvgDocument {
    <#
    .SYNOPSIS
        Return true for bytes that are a complete XML document with the root element svg.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [byte[]] $Bytes)

    $settings = [System.Xml.XmlReaderSettings]::new()
    $settings.DtdProcessing = [System.Xml.DtdProcessing]::Ignore
    $settings.XmlResolver = $null
    $reader = [System.Xml.XmlReader]::Create([System.IO.MemoryStream]::new($Bytes), $settings)
    try {
        $null = $reader.MoveToContent()
        $isSvg = $reader.LocalName -ceq 'svg'
        # Reading to the end is what finds a document that was cut off.
        while ($reader.Read()) { continue }
        return $isSvg
    } catch [System.Xml.XmlException] {
        return $false
    } finally { $reader.Dispose() }
}

function New-UxPenpotExportEntry {
    <#
    .SYNOPSIS
        Return the evidence entries of a stored SVG export, or the failure that refuses it.
    .PARAMETER ExportPath
        Repository-relative path of the stored export, read below the current location.
    .PARAMETER Target
        Object with file_id, page_id, and board_id.
    .PARAMETER PluginDigest
        Optional SHA-256 that the plugin computed over the same SVG text.
    .OUTPUTS
        PSCustomObject with Entries, Penpot (the object that New-UxApprovalManifest -Penpot takes),
        and Failure. On a failure Entries is empty and Penpot is null.
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Reads one file and changes no system state; the name is fixed by the specification of issue #1329.')]
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $ExportPath,
        [Parameter(Mandatory)] [AllowNull()] [object] $Target,
        [AllowNull()] [AllowEmptyString()] [string] $PluginDigest
    )

    $path = $ExportPath.Replace('\', '/')
    $code = 'PENPOT_EXPORT_MISSING'
    $message = $null
    if (-not (Test-UxPenpotTarget -Target $Target)) {
        $code = 'PENPOT_UNSUPPORTED_OPERATION'
        $message = 'A target must name file_id, page_id, and board_id explicitly.'
    } elseif (-not (Test-UxRepositoryPath -Value $path) -or $path.Split('/') -ccontains '..') {
        $message = "The export path '$path' is not repository-relative."
    } else {
        $bytes = Read-UxEvidenceBytes -Path "$((Get-Location).ProviderPath)/$path"
        if ($null -eq $bytes) {
            $message = "The export '$path' is absent or unreadable."
        } elseif (-not (Test-UxSvgDocument -Bytes $bytes)) {
            $message = "The export '$path' is not a complete SVG document."
        } else {
            $sha256 = Get-UxEvidenceSha256 -Bytes $bytes
            if ($PluginDigest -and $PluginDigest -ne $sha256) {
                $code = 'PENPOT_EXPORT_DIGEST_MISMATCH'
                $message = "The stored export has the SHA-256 $sha256; the plugin reported $PluginDigest."
            }
        }
    }
    if ($message) { return [pscustomobject]@{ Entries = @(); Penpot = $null; Failure = [pscustomobject]@{ code = $code; source = $path; message = $message } } }

    $entry = [ordered]@{ kind = 'penpot-target' }
    $penpot = [ordered]@{}
    foreach ($name in $script:TargetField) { $entry[$name] = $penpot[$name] = Get-UxField -InputObject $Target -Name $name }
    $penpot.export_path = $path
    return [pscustomobject]@{
        Entries = @((New-UxEvidenceManifestEntry -Path $path -Sha256 $sha256 -Kind 'penpot-export'), [pscustomobject] $entry)
        Penpot  = [pscustomobject] $penpot
        Failure = $null
    }
}

function Get-UxPenpotLiveCheckStatus {
    <#
    .SYNOPSIS
        Report whether live journal records prove every step of the live check.
    .DESCRIPTION
        The steps are a verified scope, a confirmed property change, and a verified export. A
        confirmation by owner decision is not an observation and does not count.
    .OUTPUTS
        PSCustomObject with Status and MissingPrerequisite.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [AllowNull()] [AllowEmptyCollection()] [object[]] $Journal)

    $step = foreach ($record in @($Journal | Where-Object { (Get-UxField -InputObject $_ -Name 'source') -ceq 'live' })) {
        $state = Get-UxField -InputObject $record -Name 'state'
        $isChange = $state -ceq 'confirmed' -and (Get-UxField -InputObject $record -Name 'kind') -ceq 'property-change'
        if ($state -cin 'scope_verified', 'export_verified') { $state }
        elseif ($isChange -and -not (Test-UxField -InputObject (Get-UxField -InputObject $record -Name 'detail') -Name 'owner_decision')) { 'change' }
    }
    $isVerified = @($step | Select-Object -Unique).Count -eq 3
    return [pscustomobject]@{
        Status              = if ($isVerified) { 'verified' } else { 'unverified' }
        MissingPrerequisite = if ($isVerified) { $null } else { 'owner_authentication' }
    }
}

Export-ModuleMember -Function @(
    'ConvertTo-UxPenpotClassification', 'Get-UxPenpotCapability', 'Test-UxPenpotWrite', 'Test-UxPenpotScope'
    'New-UxPenpotExportEntry', 'Get-UxPenpotLiveCheckStatus'
)
