<#
.SYNOPSIS
    Shared in-memory fixtures of the UX evidence tests (issue #1329).

.DESCRIPTION
    Dot-sourced in BeforeAll after UxEvidenceCapture.psm1 is imported. Files exist only in the
    table $script:File, keyed by repository-relative path, and every mock of a host seam reads or
    writes that table. No helper starts a process, waits, or touches the file system.
#>

# Both paths start at the root of this drive, so they are absolute on every host.
$script:DriveRoot = [System.IO.Path]::GetPathRoot($PSScriptRoot).Replace('\', '/')
$script:FixtureRoot = "$($script:DriveRoot)fixture-repo"
$script:FixtureProfile = "$($script:DriveRoot)fixture-temp/ux-evidence-chrome-$('a' * 32)"
$script:FixtureHtml = '<!doctype html><html><body>Fixture</body></html>'

function Get-FixturePng {
    <# .SYNOPSIS Return a synthetic PNG: signature, IHDR chunk, and, unless another tail is given, the IEND chunk. #>
    [OutputType([byte[]])]
    param([int] $Width = 1440, [int] $Height = 900, [byte[]] $Tail = @(0, 0, 0, 0, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82))

    $number = foreach ($value in $Width, $Height) { foreach ($shift in 24, 16, 8, 0) { ($value -shr $shift) -band 255 } }
    return , [byte[]](@(0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 13, 0x49, 0x48, 0x44, 0x52) + $number + @(8, 6, 0, 0, 0, 1, 2, 3, 4) + $Tail)
}

function Get-FixtureByte {
    <# .SYNOPSIS Return the UTF-8 bytes of a text. #>
    [OutputType([byte[]])]
    param([AllowEmptyString()] [string] $Text)

    return , [System.Text.UTF8Encoding]::new($false).GetBytes($Text)
}

function ConvertTo-FixtureKey {
    <# .SYNOPSIS Return the repository-relative form of an absolute fixture path. #>
    [OutputType([string])]
    param([string] $Path)

    return $Path.Substring($script:FixtureRoot.Length + 1)
}

function Initialize-CaptureFixture {
    <#
    .SYNOPSIS
        Reset the in-memory files and mock every host seam of the capture module.
    .DESCRIPTION
        The Chrome mock writes a valid PNG of the requested size. An entry of $script:Output,
        keyed by output path, replaces these bytes, and a null entry writes nothing.
    #>
    $script:File = @{ 'a/index.html' = (Get-FixtureByte $script:FixtureHtml) }
    $script:Output = @{}
    $script:ChromeExit = 0
    $script:ChromeTimedOut = $false
    $script:Event = [System.Collections.Generic.List[string]]::new()
    $script:ChromeCall = [System.Collections.Generic.List[object]]::new()

    Mock -ModuleName UxEvidenceCapture Resolve-UxChromePath { [pscustomobject]@{ Path = '/fixture/chrome'; Tried = @('/fixture/chrome'); Platform = 'Linux' } }
    Mock -ModuleName UxEvidenceCapture Read-UxEvidenceBytes { if ($script:File.ContainsKey((ConvertTo-FixtureKey $Path))) { return , $script:File[(ConvertTo-FixtureKey $Path)] } }
    Mock -ModuleName UxEvidenceCapture Test-UxEvidenceFile { $script:File.ContainsKey((ConvertTo-FixtureKey $Path)) }
    Mock -ModuleName UxEvidenceCapture New-UxEvidenceOutputDirectory { $script:Event.Add("output-directory $Path") }
    Mock -ModuleName UxEvidenceCapture New-UxChromeProfileDirectory { $script:Event.Add("create $Path") }
    Mock -ModuleName UxEvidenceCapture Remove-UxChromeProfileDirectory { $script:Event.Add("remove $Path $CreatedPath") }
    Mock -ModuleName UxEvidenceCapture Invoke-UxChromeExe {
        $script:Event.Add('chrome')
        $script:ChromeCall.Add($ChromeArgs)
        $key = ConvertTo-FixtureKey (Get-FixtureChromeValue -Argument $ChromeArgs -Name 'screenshot')
        if ($script:Output.ContainsKey($key)) {
            if ($null -ne $script:Output[$key]) { $script:File[$key] = $script:Output[$key] }
        } else {
            $size = (Get-FixtureChromeValue -Argument $ChromeArgs -Name 'window-size').Split(',')
            $scale = [decimal]::Parse((Get-FixtureChromeValue -Argument $ChromeArgs -Name 'force-device-scale-factor'), [cultureinfo]::InvariantCulture)
            $script:File[$key] = Get-FixturePng -Width ($scale * $size[0]) -Height ($scale * $size[1])
        }
        [pscustomobject]@{ ExitCode = $script:ChromeExit; Output = ''; TimedOut = $script:ChromeTimedOut }
    }
}

function Get-FixtureChromeValue {
    <# .SYNOPSIS Return the value of one --name=value Chrome argument. #>
    [OutputType([string])]
    param([string[]] $Argument, [string] $Name)

    return ($Argument | Where-Object { $_.StartsWith("--$Name=") }).Substring($Name.Length + 3)
}

function Invoke-FixtureCapture {
    <# .SYNOPSIS Run the capture with one source and one viewport; -Override replaces or, with a null value of a listed name, removes arguments. #>
    [OutputType([pscustomobject])]
    param([hashtable] $Override = @{}, [string[]] $Without = @())

    $arguments = @{
        WorkflowSlug             = 'demo'
        AlternativeId            = 'option-a'
        SourcePath               = @('a/index.html')
        Viewport                 = @(@{ name = 'desktop'; width = 1440; height = 900 })
        EnvironmentReader        = { $null }
        ProfileDirectoryProvider = { $script:FixtureProfile }
        RepositoryRoot           = $script:FixtureRoot
    }
    foreach ($name in $Override.Keys) { $arguments[$name] = $Override[$name] }
    foreach ($name in $Without) { $arguments.Remove($name) }
    return Invoke-UxEvidenceCaptureRun @arguments
}
