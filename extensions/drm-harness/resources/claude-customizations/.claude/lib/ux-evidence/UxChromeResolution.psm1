<#
.SYNOPSIS
    Chrome executable resolution and argument list of the UX evidence library (issue #1329).

.DESCRIPTION
    Resolve-UxChromePath finds Chrome or Chromium on Windows, macOS, and Linux. The platform, the
    environment, the PATH lookup, and the file check are parameters with production defaults, so
    every result can be computed for another host. Get-UxChromeArgumentList is pure.

.NOTES
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-UxChromeDefaultPath {
    <#
    .SYNOPSIS
        Return the default installation paths of one platform, in the order in which they are tried.
    #>
    [CmdletBinding()]
    [OutputType([string], [object[]])]
    param([Parameter(Mandatory)] [string] $Platform, [Parameter(Mandatory)] [scriptblock] $EnvironmentReader)

    switch ($Platform) {
        'MacOS' { return '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', '/Applications/Chromium.app/Contents/MacOS/Chromium' }
        'Linux' { return '/usr/bin/google-chrome', '/usr/bin/chromium' }
        'Windows' {
            foreach ($name in 'ProgramFiles', 'ProgramFiles(x86)', 'LOCALAPPDATA') {
                $folder = & $EnvironmentReader $name
                if (-not [string]::IsNullOrWhiteSpace($folder)) { "$folder\Google\Chrome\Application\chrome.exe" }
            }
        }
    }
}

function Resolve-UxChromePath {
    <#
    .SYNOPSIS
        Return the Chrome executable and the locations tried, or throw UX_CHROME_NOT_FOUND.
    .DESCRIPTION
        Order: -ChromePath, UX_CHROME_PATH, CHROME_PATH, the PATH names, the platform defaults. A
        location that does not exist is recorded as tried, and the next one is used.
    .PARAMETER ChromePath
        Optional explicit executable path.
    .PARAMETER Platform
        Windows, MacOS, or Linux; the host platform by default.
    .PARAMETER EnvironmentReader
        Scriptblock that takes a variable name and returns its value or null.
    .PARAMETER PathLookup
        Scriptblock that takes a command name and returns its full path or null.
    .PARAMETER FileExists
        Scriptblock that takes a path and returns whether it is a file.
    .OUTPUTS
        PSCustomObject with Path, Tried (ordered, ending with the location found), and Platform.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [AllowNull()] [AllowEmptyString()] [string] $ChromePath,
        [ValidateSet('Windows', 'MacOS', 'Linux')] [string] $Platform = $(if ($IsWindows) { 'Windows' } elseif ($IsMacOS) { 'MacOS' } else { 'Linux' }),
        [scriptblock] $EnvironmentReader = { param($Name) [System.Environment]::GetEnvironmentVariable($Name) },
        [scriptblock] $PathLookup = { param($Name) Get-Command -Name $Name -CommandType Application -ErrorAction Ignore | Select-Object -First 1 -ExpandProperty Source },
        [scriptblock] $FileExists = { param($Path) Test-Path -LiteralPath $Path -PathType Leaf }
    )

    $tried = [System.Collections.Generic.List[string]]::new()
    $configured = @($ChromePath, (& $EnvironmentReader 'UX_CHROME_PATH'), (& $EnvironmentReader 'CHROME_PATH'))
    foreach ($path in $configured) {
        if ([string]::IsNullOrWhiteSpace($path)) { continue }
        $tried.Add($path)
        if (& $FileExists $path) { return [pscustomobject]@{ Path = $path; Tried = $tried.ToArray(); Platform = $Platform } }
    }

    $names = @('google-chrome', 'google-chrome-stable', 'chromium', 'chromium-browser', 'chrome')
    if ($Platform -eq 'Windows') { $names += 'chrome.exe' }
    foreach ($name in $names) {
        $tried.Add("PATH: $name")
        $path = & $PathLookup $name
        if (-not [string]::IsNullOrWhiteSpace($path)) { return [pscustomobject]@{ Path = $path; Tried = $tried.ToArray(); Platform = $Platform } }
    }

    foreach ($path in @(Get-UxChromeDefaultPath -Platform $Platform -EnvironmentReader $EnvironmentReader)) {
        $tried.Add($path)
        if (& $FileExists $path) { return [pscustomobject]@{ Path = $path; Tried = $tried.ToArray(); Platform = $Platform } }
    }
    throw "UX_CHROME_NOT_FOUND: no Chrome or Chromium executable was found. Install one, or set UX_CHROME_PATH. Locations tried: $($tried -join '; ')"
}

function ConvertTo-UxFileUrl {
    <#
    .SYNOPSIS
        Convert an absolute path to a file URL with percent-encoded segments.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [string] $Path)

    $segments = foreach ($segment in $Path.Replace('\', '/').TrimStart('/').Split('/')) {
        # The colon of a drive prefix must stay literal; every other segment is encoded.
        if ($segment -match '^[A-Za-z]:\z') { $segment } else { [System.Uri]::EscapeDataString($segment) }
    }
    return "file:///$($segments -join '/')"
}

function Get-UxChromeArgumentList {
    <#
    .SYNOPSIS
        Return the ordered Chrome arguments of one capture.
    .PARAMETER SourcePath
        Absolute path of the HTML source.
    .PARAMETER OutputPath
        Absolute path of the PNG that Chrome writes.
    .PARAMETER Viewport
        Object with width, height, and scale.
    .PARAMETER Platform
        Windows, MacOS, or Linux. Only Windows adds --disable-gpu.
    .PARAMETER UserDataDir
        Chrome profile directory of the run.
    .PARAMETER VirtualTimeBudgetMs
        Virtual time that Chrome runs before the capture, in milliseconds.
    .PARAMETER AllowNoSandbox
        Adds --no-sandbox, which turns off a security boundary of the browser.
    #>
    [CmdletBinding()]
    [OutputType([string[]])]
    param(
        [Parameter(Mandatory)] [string] $SourcePath,
        [Parameter(Mandatory)] [string] $OutputPath,
        [Parameter(Mandatory)] [object] $Viewport,
        [Parameter(Mandatory)] [ValidateSet('Windows', 'MacOS', 'Linux')] [string] $Platform,
        [Parameter(Mandatory)] [string] $UserDataDir,
        [ValidateRange(0, [int]::MaxValue)] [int] $VirtualTimeBudgetMs = 2000,
        [switch] $AllowNoSandbox
    )

    $scale = [System.Convert]::ToString($Viewport.scale, [cultureinfo]::InvariantCulture)
    return [string[]]@(
        '--headless'
        if ($Platform -eq 'Windows') { '--disable-gpu' }
        '--hide-scrollbars'
        "--force-device-scale-factor=$scale"
        "--window-size=$($Viewport.width),$($Viewport.height)"
        '--default-background-color=ffffffff'
        "--virtual-time-budget=$VirtualTimeBudgetMs"
        "--user-data-dir=$UserDataDir"
        '--no-first-run'
        "--screenshot=$OutputPath"
        if ($AllowNoSandbox) { '--no-sandbox' }
        ConvertTo-UxFileUrl -Path $SourcePath
    )
}

Export-ModuleMember -Function @('Resolve-UxChromePath', 'Get-UxChromeArgumentList')
