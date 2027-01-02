<#
.SYNOPSIS
    Capture HTML sources as UX evidence and write the result as JSON (issue #1329).

.DESCRIPTION
    Writes one JSON object with entries, failures, no_sandbox_used, and warnings. The exit code is 1
    when a failure is present and 0 otherwise. Warnings are a JSON field, because pwsh -File writes
    the warning stream to standard output, where it would break the JSON.

.PARAMETER WorkflowSlug
    Kebab-case workflow slug.

.PARAMETER AlternativeId
    Kebab-case identifier of the captured alternative.

.PARAMETER SourcePath
    Repository-relative HTML sources. One argument may hold several paths separated by a semicolon.

.PARAMETER Viewport
    Viewports as name:WIDTHxHEIGHT or name:WIDTHxHEIGHT@SCALE, separated by a semicolon. When it is
    omitted, the application profile or the default viewports are used.

.PARAMETER ChromePath
    Optional Chrome executable.

.PARAMETER AllowNoSandbox
    Run Chrome with --no-sandbox.

.EXAMPLE
    pwsh -File .claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1 -WorkflowSlug settings-redesign -AlternativeId g2-option-a -SourcePath .dev/ux/settings-redesign/alternatives/g2-option-a/index.html -Viewport 'desktop:1440x900;narrow:390x844@2'
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $WorkflowSlug,
    [Parameter(Mandatory)] [string] $AlternativeId,
    [Parameter(Mandatory)] [AllowEmptyString()] [string[]] $SourcePath,
    [AllowEmptyCollection()] [AllowEmptyString()] [string[]] $Viewport,
    [string] $ChromePath,
    [switch] $AllowNoSandbox
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot 'UxEvidenceCapture.psm1') -ErrorAction Stop

function ConvertFrom-UxViewportText {
    <#
    .SYNOPSIS
        Parse one viewport value in the invariant culture, or throw UX_CAPTURE_INVALID_VIEWPORT.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param([AllowEmptyString()] [string] $Text)

    $invariant = [cultureinfo]::InvariantCulture
    $width = $height = 0
    $scale = [decimal] 0
    $entry = $null
    if ($Text -cmatch '^(?<name>[^:]*):(?<width>[0-9]+)x(?<height>[0-9]+)(?:@(?<scale>[0-9.]+))?\z') {
        $part = $Matches
        $isNumber = [int]::TryParse($part['width'], 'None', $invariant, [ref] $width) -and [int]::TryParse($part['height'], 'None', $invariant, [ref] $height)
        if ($isNumber) { $entry = @{ name = $part['name']; width = $width; height = $height } }
        if ($isNumber -and $part.ContainsKey('scale')) {
            if ([decimal]::TryParse($part['scale'], 'AllowDecimalPoint', $invariant, [ref] $scale)) { $entry.scale = $scale } else { $entry = $null }
        }
    }
    if ($null -eq $entry) { throw "UX_CAPTURE_INVALID_VIEWPORT: a viewport value must be name:WIDTHxHEIGHT or name:WIDTHxHEIGHT@SCALE; found '$Text'." }
    return $entry
}

try {
    $arguments = @{
        WorkflowSlug   = $WorkflowSlug
        AlternativeId  = $AlternativeId
        SourcePath     = [string[]] @($SourcePath | ForEach-Object { $_.Split(';') })
        ChromePath     = $ChromePath
        AllowNoSandbox = $AllowNoSandbox
    }
    if ($PSBoundParameters.ContainsKey('Viewport')) { $arguments.Viewport = @($Viewport | ForEach-Object { $_.Split(';') } | ForEach-Object { ConvertFrom-UxViewportText -Text $_ }) }
    $run = Invoke-UxEvidenceCaptureRun @arguments
} catch {
    $message = $_.Exception.Message
    $code = 'UX_CHROME_NOT_FOUND', 'UX_CAPTURE_INVALID_VIEWPORT', 'UX_CAPTURE_NO_OUTPUT' | Where-Object { $message.StartsWith("${_}:", [System.StringComparison]::Ordinal) }
    if (-not $code) { throw }
    $run = [pscustomobject]@{ Entries = @(); Failures = @([pscustomobject]@{ code = $code; source = $null; viewport = $null; message = $message }); NoSandboxUsed = $false; Warnings = @() }
}

ConvertTo-Json -Depth 5 -InputObject ([ordered]@{
        entries         = @($run.Entries)
        failures        = @($run.Failures)
        no_sandbox_used = $run.NoSandboxUsed
        warnings        = @($run.Warnings)
    })
if (@($run.Failures).Count -gt 0) { exit 1 }
exit 0
