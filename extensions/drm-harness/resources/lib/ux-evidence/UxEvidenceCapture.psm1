<#
.SYNOPSIS
    Visual evidence capture of the gated UX workflow (issue #1329).

.DESCRIPTION
    Captures self-contained HTML sources to PNG with headless Chrome, one capture per source and
    viewport, and returns an entry only for an output that is a complete PNG of the expected size.
    A failure is returned as a record and never as an entry, so the gate that needs it stays open.

    All host access goes through one function or parameter each: Invoke-UxChromeExe starts the
    process, Read-UxEvidenceBytes reads files, and the directory functions create and remove
    directories. Entry paths are repository-relative with forward slashes.

.NOTES
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot 'UxChromeResolution.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot '../ux-workflow/UxWorkflow.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot '../ux-workflow/UxCommon.psm1') -ErrorAction Stop

$script:StreamWaitMilliseconds = 5000

function Invoke-UxChromeExe {
    <#
    .SYNOPSIS
        Run Chrome with a time limit and return ExitCode, Output, and TimedOut.
    .DESCRIPTION
        At the time limit the process tree is ended, TimedOut is true, and ExitCode is -1. The
        caller decides from the written file, not from the exit code, whether the capture succeeded.
    .PARAMETER ChromePath
        Chrome executable.
    .PARAMETER ChromeArgs
        Arguments, passed unchanged and without a shell.
    .PARAMETER TimeoutSeconds
        Time limit from 1 to 3600 seconds.
    .PARAMETER ProcessStarter
        Scriptblock that takes the ProcessStartInfo and returns the started process.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [string] $ChromePath,
        [Parameter(Mandatory)] [string[]] $ChromeArgs,
        [ValidateRange(1, 3600)] [int] $TimeoutSeconds = 60,
        [scriptblock] $ProcessStarter = { param($StartInfo) [System.Diagnostics.Process]::Start($StartInfo) }
    )

    $startInfo = [System.Diagnostics.ProcessStartInfo]::new($ChromePath)
    $startInfo.UseShellExecute = $false
    $startInfo.RedirectStandardOutput = $true
    $startInfo.RedirectStandardError = $true
    foreach ($argument in $ChromeArgs) { $startInfo.ArgumentList.Add($argument) }

    $output = [System.Collections.Generic.List[string]]::new()
    $exitCode = -1
    $process = & $ProcessStarter $startInfo
    try {
        # Both reads start before the wait, because Chrome blocks when a redirected pipe is full.
        $reads = @($process.StandardOutput.ReadToEndAsync(), $process.StandardError.ReadToEndAsync())
        $exited = $process.WaitForExit($TimeoutSeconds * 1000)
        if ($exited) {
            $exitCode = $process.ExitCode
        } else {
            try { $process.Kill($true) } catch { $output.Add("Chrome could not be ended: $($_.Exception.Message)") }
            $null = $process.WaitForExit($script:StreamWaitMilliseconds)
        }
        foreach ($read in $reads) {
            try {
                if ($read.Wait($script:StreamWaitMilliseconds) -and $read.Result) { $output.Add($read.Result) }
            } catch { $output.Add("A Chrome output stream could not be read: $($_.Exception.Message)") }
        }
    } finally { $process.Dispose() }
    return [pscustomobject]@{ ExitCode = $exitCode; Output = ($output -join "`n"); TimedOut = -not $exited }
}

function Read-UxEvidenceBytes {
    <#
    .SYNOPSIS
        Return the raw bytes of a file, or null when it is absent or unreadable.
    .DESCRIPTION
        An empty file gives an empty array, which is the byte-reader contract of the UX workflow library.
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseSingularNouns', '', Justification = 'The name is fixed by the specification of issue #1329.')]
    [CmdletBinding()]
    [OutputType([byte[]], [object[]])]
    param([Parameter(Mandatory)] [string] $Path)

    try {
        return , [System.IO.File]::ReadAllBytes($Path)
    } catch [System.IO.IOException], [System.UnauthorizedAccessException] {
        return $null
    }
}

function Test-UxEvidenceFile {
    <#
    .SYNOPSIS
        Return true when a file exists at the path.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory)] [string] $Path)

    return Test-Path -LiteralPath $Path -PathType Leaf
}

function New-UxEvidenceOutputDirectory {
    <#
    .SYNOPSIS
        Create the output directory with its parents; an existing directory is kept.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([void])]
    param([Parameter(Mandatory)] [string] $Path)

    if ($PSCmdlet.ShouldProcess($Path, 'Create evidence directory')) { $null = New-Item -Path $Path -ItemType Directory -Force }
}

function New-UxChromeProfileDirectory {
    <#
    .SYNOPSIS
        Create the Chrome profile directory; an existing directory is an error.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([void])]
    param([Parameter(Mandatory)] [string] $Path)

    # Without -Force, New-Item fails for an existing directory, so a run never adopts one.
    if ($PSCmdlet.ShouldProcess($Path, 'Create Chrome profile directory')) { $null = New-Item -Path $Path -ItemType Directory }
}

function Remove-UxChromeProfileDirectory {
    <#
    .SYNOPSIS
        Remove the Chrome profile directory that this run created.
    .DESCRIPTION
        Throws and removes nothing unless -Path equals -CreatedPath and its last segment has the
        default form, so an injected path can never make the run delete another directory.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([void])]
    param([Parameter(Mandatory)] [string] $Path, [Parameter(Mandatory)] [string] $CreatedPath)

    if ($Path -cne $CreatedPath) { throw "The directory '$Path' was not created by this run and is not removed." }
    if ([System.IO.Path]::GetFileName($Path) -cnotmatch '^ux-evidence-chrome-[0-9a-f]{32}\z') { throw "The directory '$Path' does not have the name of a Chrome profile directory and is not removed." }
    if ($PSCmdlet.ShouldProcess($Path, 'Remove Chrome profile directory')) { Remove-Item -LiteralPath $Path -Recurse -Force }
}

function Get-UxEvidenceSha256 {
    <#
    .SYNOPSIS
        Return the SHA-256 of bytes as 64 lowercase hexadecimal characters.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [byte[]] $Bytes)

    return Get-UxByteSha256 -Byte $Bytes
}

function Get-UxPngDimension {
    <#
    .SYNOPSIS
        Return Width, Height, and Code of PNG bytes; Code is null or UX_CAPTURE_NOT_PNG.
    .DESCRIPTION
        Checks the signature, the leading IHDR chunk, and the complete IEND chunk at the end. The
        end is checked because a file that was cut off still has a valid header.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [byte[]] $Bytes)

    # 45 bytes are the signature (8), the IHDR chunk (25), and the IEND chunk (12).
    $isPng = $Bytes.Length -ge 45 -and
    [System.BitConverter]::ToString($Bytes, 0, 16) -ceq '89-50-4E-47-0D-0A-1A-0A-00-00-00-0D-49-48-44-52' -and
    [System.BitConverter]::ToString($Bytes, $Bytes.Length - 12) -ceq '00-00-00-00-49-45-4E-44-AE-42-60-82'
    if (-not $isPng) { return [pscustomobject]@{ Width = $null; Height = $null; Code = 'UX_CAPTURE_NOT_PNG' } }
    $size = foreach ($offset in 16, 20) { [System.Convert]::ToInt64([System.BitConverter]::ToString($Bytes, $offset, 4).Replace('-', ''), 16) }
    return [pscustomobject]@{ Width = $size[0]; Height = $size[1]; Code = $null }
}

function Get-UxScaledSize {
    <#
    .SYNOPSIS
        Return the exact decimal product of a dimension and a scale.
    .DESCRIPTION
        The scale is converted through its text, because a direct conversion of 1.1 keeps the binary
        rounding error, and 1440 at scale 1.1 would then not be the whole number 1584.
    #>
    [CmdletBinding()]
    [OutputType([decimal])]
    param([Parameter(Mandatory)] [int] $Value, [Parameter(Mandatory)] [object] $Scale)

    $invariant = [cultureinfo]::InvariantCulture
    return $Value * [decimal]::Parse([System.Convert]::ToString($Scale, $invariant), [System.Globalization.NumberStyles]::Float, $invariant)
}

function ConvertTo-UxEvidenceViewport {
    <#
    .SYNOPSIS
        Validate one viewport entry and return it with its scale, or throw UX_CAPTURE_INVALID_VIEWPORT.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([AllowNull()] [object] $Entry, [switch] $IgnoreScale)

    $name = Get-UxField -InputObject $Entry -Name 'name'
    if (-not (Test-UxPattern -Value $name -Form Slug)) { throw "UX_CAPTURE_INVALID_VIEWPORT: a viewport name must be kebab-case; found '$name'." }
    $width = Get-UxField -InputObject $Entry -Name 'width'
    $height = Get-UxField -InputObject $Entry -Name 'height'
    if (-not (Test-UxPositiveInteger -Value $width) -or -not (Test-UxPositiveInteger -Value $height)) { throw "UX_CAPTURE_INVALID_VIEWPORT: the width and height of $name must be positive integers; found '$width' and '$height'." }
    $scale = if (-not $IgnoreScale -and (Test-UxField -InputObject $Entry -Name 'scale')) { Get-UxField -InputObject $Entry -Name 'scale' } else { 1 }
    $isNumber = $scale -is [int] -or $scale -is [long] -or $scale -is [double] -or $scale -is [decimal]
    if (-not $isNumber -or -not ($scale -gt 0 -and $scale -le [int]::MaxValue)) { throw "UX_CAPTURE_INVALID_VIEWPORT: the scale of $name must be a positive number; found '$scale'." }
    foreach ($size in (Get-UxScaledSize -Value $width -Scale $scale), (Get-UxScaledSize -Value $height -Scale $scale)) {
        if ($size -lt 1 -or $size -ne [decimal]::Truncate($size)) { throw "UX_CAPTURE_INVALID_VIEWPORT: the scaled size of $name must be whole; ${width}x$height at scale $scale gives $size." }
    }
    return [pscustomobject]@{ name = $name; width = [int] $width; height = [int] $height; scale = $scale }
}

function Resolve-UxEvidenceViewport {
    <#
    .SYNOPSIS
        Return the validated viewports of a run, or throw UX_CAPTURE_INVALID_VIEWPORT.
    .DESCRIPTION
        Order: the explicit list, the evidence_viewports of the selected profile, and its
        capture_window_sizes, or the built-in defaults when no profile is selected. Only an explicit
        entry may set a scale. Any other profile refusal is an error and never gives the defaults.
    .PARAMETER Viewport
        Explicit entries with name, width, height, and optional scale. A supplied empty list is an error.
    .PARAMETER ProfileLookup
        Result object of Get-UxApplicationProfile; also available as -Profile.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject[]])]
    param(
        [AllowNull()] [AllowEmptyCollection()] [object[]] $Viewport,
        [Alias('Profile')] [AllowNull()] [object] $ProfileLookup
    )

    $isExplicit = $PSBoundParameters.ContainsKey('Viewport')
    if ($isExplicit) {
        $entries = @($Viewport)
        if ($entries.Count -eq 0) { throw 'UX_CAPTURE_INVALID_VIEWPORT: the viewport list is empty.' }
    } elseif ($null -ne $ProfileLookup -and $ProfileLookup.Found) {
        $entries = if ($null -ne $ProfileLookup.Profile.evidence_viewports) { $ProfileLookup.Profile.evidence_viewports } else { $ProfileLookup.Profile.capture_window_sizes }
    } elseif ($null -eq $ProfileLookup -or $ProfileLookup.ReasonCode -ceq 'PROFILE_NOT_SELECTED') {
        $entries = @(@{ name = 'desktop'; width = 1440; height = 900 }, @{ name = 'narrow'; width = 390; height = 844 })
    } else {
        throw "UX_CAPTURE_INVALID_VIEWPORT: the application profile was refused with $($ProfileLookup.ReasonCode). $($ProfileLookup.NextAction)"
    }

    $seen = [System.Collections.Generic.HashSet[string]]::new()
    foreach ($entry in $entries) {
        $resolved = ConvertTo-UxEvidenceViewport -Entry $entry -IgnoreScale:(-not $isExplicit)
        if (-not $seen.Add($resolved.name)) { throw "UX_CAPTURE_INVALID_VIEWPORT: the viewport name $($resolved.name) is repeated." }
        $resolved
    }
}

function New-UxEvidenceManifestEntry {
    <#
    .SYNOPSIS
        Return one evidence entry. The viewport field exists only on a png-capture entry.
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Pure in-memory factory that changes no system state; the name is fixed by the specification of issue #1329.')]
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [string] $Path,
        [Parameter(Mandatory)] [string] $Sha256,
        [Parameter(Mandatory)] [ValidateSet('html-source', 'png-capture', 'penpot-export')] [string] $Kind,
        [AllowNull()] [object] $Viewport
    )

    $entry = [ordered]@{ path = $Path; sha256 = $Sha256; kind = $Kind }
    if ($Kind -ceq 'png-capture') { $entry.viewport = $Viewport }
    return [pscustomobject] $entry
}

function ConvertTo-UxEvidenceFailure {
    <#
    .SYNOPSIS
        Return one failure record.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [string] $Code, [AllowEmptyString()] [string] $Source, [AllowNull()] [object] $Viewport, [Parameter(Mandatory)] [string] $Message)

    return [pscustomobject]@{ code = $Code; source = $Source; viewport = $Viewport; message = $Message }
}

function Test-UxEvidenceSourcePath {
    <#
    .SYNOPSIS
        Return true for a repository-relative source path without a parent segment.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowEmptyString()] [string] $Path)

    return (Test-UxRepositoryPath -Value $Path) -and ($Path.Split('/') -cnotcontains '..')
}

function Read-UxEvidenceSource {
    <#
    .SYNOPSIS
        Read and check one HTML source; return its Bytes, or the Code and Message of its refusal.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([AllowEmptyString()] [string] $Path, [Parameter(Mandatory)] [AllowEmptyString()] [string] $Root)

    $result = [pscustomobject]@{ Bytes = $null; Code = 'UX_CAPTURE_SOURCE_MISSING'; Message = $null }
    if (-not (Test-UxEvidenceSourcePath -Path $Path)) { $result.Message = "The source path '$Path' is not repository-relative."; return $result }
    if ($Path -notmatch '\.html?\z') { $result.Message = "The source '$Path' is not an HTML file."; return $result }
    $bytes = Read-UxEvidenceBytes -Path "$Root/$Path"
    if ($null -eq $bytes) { $result.Message = "The source '$Path' is absent or unreadable."; return $result }
    $text = [System.Text.Encoding]::UTF8.GetString($bytes)
    if ($text -notmatch '<html[\s>]') { $result.Message = "The source '$Path' holds no html element."; return $result }
    if ($text -match 'https?://') {
        $result.Code = 'UX_CAPTURE_REMOTE_REFERENCE'
        $result.Message = "The source '$Path' references http:// or https:// content; evidence must be self-contained."
        return $result
    }
    return [pscustomobject]@{ Bytes = $bytes; Code = $null; Message = $null }
}

function Get-UxEvidenceOutputDefect {
    <#
    .SYNOPSIS
        Return the Code and Message of an unusable capture output, or null for a usable one.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([AllowNull()] [AllowEmptyCollection()] [byte[]] $Bytes, [Parameter(Mandatory)] [object] $Viewport)

    if ($null -eq $Bytes) { return [pscustomobject]@{ Code = 'UX_CAPTURE_NO_OUTPUT'; Message = 'Chrome wrote no output file.' } }
    $size = Get-UxPngDimension -Bytes $Bytes
    if ($size.Code) { return [pscustomobject]@{ Code = $size.Code; Message = 'The output is not a complete PNG file.' } }
    $width = Get-UxScaledSize -Value $Viewport.width -Scale $Viewport.scale
    $height = Get-UxScaledSize -Value $Viewport.height -Scale $Viewport.scale
    if ($size.Width -ne $width -or $size.Height -ne $height) { return [pscustomobject]@{ Code = 'UX_CAPTURE_SIZE_MISMATCH'; Message = "The output is $($size.Width)x$($size.Height); expected ${width}x$height." } }
    return $null
}

function Resolve-UxChromeProfilePath {
    <#
    .SYNOPSIS
        Return the Chrome profile path, or throw when it is not an absolute path outside the repository.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] [AllowEmptyString()] [string] $Path, [Parameter(Mandatory)] [AllowEmptyString()] [string] $Root)

    if ([string]::IsNullOrWhiteSpace($Path) -or -not [System.IO.Path]::IsPathFullyQualified($Path)) { throw "-ProfileDirectoryProvider must return an absolute path; found '$Path'." }
    # A trailing slash on both sides keeps a sibling such as <root>-other outside the repository.
    $full = [System.IO.Path]::GetFullPath("$Path/")
    if ($full.StartsWith([System.IO.Path]::GetFullPath("$Root/"), [System.StringComparison]::OrdinalIgnoreCase)) { throw "-ProfileDirectoryProvider must return a path outside the repository; found '$Path'." }
    return $Path
}

function Invoke-UxEvidenceCaptureRun {
    <#
    .SYNOPSIS
        Capture every source at every viewport and return entries, failures, and warnings.
    .DESCRIPTION
        An invalid name, viewport, output collision, missing browser, or profile path ends the run
        before anything is created or started. Any other failure is a record, and the run continues.
        An existing output is refused and never overwritten, because it may be approved evidence.
    .PARAMETER WorkflowSlug
        Kebab-case workflow slug.
    .PARAMETER AlternativeId
        Kebab-case identifier of the captured alternative; it names the output folder.
    .PARAMETER SourcePath
        Repository-relative HTML sources.
    .PARAMETER Viewport
        Optional explicit viewports; the application profile is read only when this is omitted.
    .PARAMETER ChromePath
        Optional explicit Chrome executable.
    .PARAMETER AllowNoSandbox
        Run Chrome with --no-sandbox; UX_CHROME_NO_SANDBOX=1 has the same effect.
    .PARAMETER EnvironmentReader
        Scriptblock that takes a variable name and returns its value or null.
    .PARAMETER ProfileDirectoryProvider
        Scriptblock that returns the absolute Chrome profile path; called once per run.
    .PARAMETER RepositoryRoot
        Root that repository-relative paths are joined to; the current location by default.
    .OUTPUTS
        PSCustomObject with Entries, Failures, NoSandboxUsed, and Warnings.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $WorkflowSlug,
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $AlternativeId,
        [Parameter(Mandatory)] [AllowEmptyString()] [string[]] $SourcePath,
        [AllowNull()] [AllowEmptyCollection()] [object[]] $Viewport,
        [AllowNull()] [AllowEmptyString()] [string] $ChromePath,
        [switch] $AllowNoSandbox,
        [scriptblock] $EnvironmentReader = { param($Name) [System.Environment]::GetEnvironmentVariable($Name) },
        [scriptblock] $ProfileDirectoryProvider = { [System.IO.Path]::Combine([System.IO.Path]::GetTempPath(), "ux-evidence-chrome-$([guid]::NewGuid().ToString('N'))") },
        [string] $RepositoryRoot = (Get-Location).ProviderPath
    )

    foreach ($name in 'WorkflowSlug', 'AlternativeId') {
        if (-not (Test-UxPattern -Value $PSBoundParameters[$name] -Form Slug)) { throw "$name must be kebab-case; found '$($PSBoundParameters[$name])'." }
    }
    $root = [System.IO.Path]::GetFullPath($RepositoryRoot, (Get-Location).ProviderPath).Replace([System.IO.Path]::DirectorySeparatorChar, [char]'/').TrimEnd('/')

    $viewportArgument = if ($PSBoundParameters.ContainsKey('Viewport')) { @{ Viewport = $Viewport } } else {
        # A Codex-only installation has the library and its profiles below .codex/ only.
        $codexOnly = -not (Test-UxEvidenceFile -Path "$root/.claude/lib/ux-workflow/UxWorkflow.psm1") -and (Test-UxEvidenceFile -Path "$root/.codex/lib/ux-workflow/UxWorkflow.psm1")
        $profileRoot = if ($codexOnly) { '.codex/lib/ux-workflow/profiles' } else { '.claude/lib/ux-workflow/profiles' }
        @{ Profile = Get-UxApplicationProfile -SelectionPath '.dev/ux/application-profile.json' -ProfileRoot $profileRoot -ByteReader { param($Path) Read-UxEvidenceBytes -Path "$root/$Path" } }
    }
    $viewports = @(Resolve-UxEvidenceViewport @viewportArgument)

    $outputFolder = ".dev/ux/$WorkflowSlug/evidence/$AlternativeId"
    $sources = @($SourcePath | ForEach-Object { $_.Replace('\', '/') })
    $seen = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($source in $sources) {
        if ((Test-UxEvidenceSourcePath -Path $source) -and -not $seen.Add([System.IO.Path]::GetFileNameWithoutExtension($source))) { throw "UX_CAPTURE_NO_OUTPUT: two sources would write the same output in ${outputFolder}; the second is '$source'." }
    }

    $chrome = Resolve-UxChromePath -ChromePath $ChromePath -EnvironmentReader $EnvironmentReader
    $profilePath = Resolve-UxChromeProfilePath -Path (& $ProfileDirectoryProvider) -Root $root
    $noSandbox = $AllowNoSandbox -or (& $EnvironmentReader 'UX_CHROME_NO_SANDBOX') -ceq '1'

    $entries = [System.Collections.Generic.List[object]]::new()
    $failures = [System.Collections.Generic.List[object]]::new()
    $warnings = [System.Collections.Generic.List[string]]::new()
    $createdPath = $null
    try {
        foreach ($source in $sources) {
            $html = Read-UxEvidenceSource -Path $source -Root $root
            if ($html.Code) {
                $failures.Add((ConvertTo-UxEvidenceFailure -Code $html.Code -Source $source -Message $html.Message))
                continue
            }
            $captures = [System.Collections.Generic.List[object]]::new()
            foreach ($item in $viewports) {
                $outputPath = "$outputFolder/$([System.IO.Path]::GetFileNameWithoutExtension($source)).$($item.name).png"
                if (Test-UxEvidenceFile -Path "$root/$outputPath") {
                    $failures.Add((ConvertTo-UxEvidenceFailure -Code 'UX_CAPTURE_NO_OUTPUT' -Source $source -Viewport $item.name -Message "An output from an earlier run exists at $outputPath. Remove it, or use a new alternative identifier."))
                    continue
                }
                if (-not $PSCmdlet.ShouldProcess($outputPath, 'Capture with Chrome')) { continue }
                if ($null -eq $createdPath) {
                    New-UxChromeProfileDirectory -Path $profilePath
                    $createdPath = $profilePath
                    New-UxEvidenceOutputDirectory -Path "$root/$outputFolder"
                }
                $chromeArgs = Get-UxChromeArgumentList -SourcePath "$root/$source" -OutputPath "$root/$outputPath" -Viewport $item -Platform $chrome.Platform -UserDataDir $profilePath -AllowNoSandbox:$noSandbox
                $run = Invoke-UxChromeExe -ChromePath $chrome.Path -ChromeArgs $chromeArgs
                $bytes = Read-UxEvidenceBytes -Path "$root/$outputPath"
                $defect = Get-UxEvidenceOutputDefect -Bytes $bytes -Viewport $item
                if ($defect) {
                    $message = if ($run.TimedOut) { "$($defect.Message) Chrome was ended at the time limit." } else { $defect.Message }
                    $failures.Add((ConvertTo-UxEvidenceFailure -Code $defect.Code -Source $source -Viewport $item.name -Message $message))
                    continue
                }
                $captures.Add((New-UxEvidenceManifestEntry -Path $outputPath -Sha256 (Get-UxEvidenceSha256 -Bytes $bytes) -Kind 'png-capture' -Viewport $item))
            }
            if ($captures.Count -gt 0) {
                $entries.Add((New-UxEvidenceManifestEntry -Path $source -Sha256 (Get-UxEvidenceSha256 -Bytes $html.Bytes) -Kind 'html-source'))
                $entries.AddRange($captures)
            }
        }
    } finally {
        if ($null -ne $createdPath) {
            # The captures are already decided, so a directory that stays behind is only a warning.
            try { Remove-UxChromeProfileDirectory -Path $profilePath -CreatedPath $createdPath } catch { $warnings.Add("The Chrome profile directory was not removed: $($_.Exception.Message)") }
        }
    }
    return [pscustomobject]@{ Entries = $entries.ToArray(); Failures = $failures.ToArray(); NoSandboxUsed = [bool] $noSandbox; Warnings = $warnings.ToArray() }
}

Export-ModuleMember -Function @(
    'Invoke-UxChromeExe', 'Read-UxEvidenceBytes', 'Test-UxEvidenceFile', 'New-UxEvidenceOutputDirectory'
    'New-UxChromeProfileDirectory', 'Remove-UxChromeProfileDirectory', 'Get-UxEvidenceSha256', 'Get-UxPngDimension'
    'Resolve-UxEvidenceViewport', 'New-UxEvidenceManifestEntry', 'Invoke-UxEvidenceCaptureRun'
)
