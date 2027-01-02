<#
.SYNOPSIS
    Write the implementation handoff of one approved UX slice (issue #1330).

.DESCRIPTION
    Checks the run state, the approvals, the manifests, and the handoff input of a workflow, and then
    writes the potential entry and the citation list, or refuses and writes nothing.

    Exit codes:
      0  written or unchanged; standard output holds one line, 'Created: <path>' or 'Unchanged: <path>'
      1  refused; standard error holds one line, 'UX_HANDOFF_REFUSED: <CODE>: <detail>'
      2  a missing, unknown, or invalid argument; standard error holds the reason and the usage

    Each output line ends with one LF on every platform. The script starts no program, calls no MCP
    tool, and reads no environment variable. An approval record marked as a fixture is refused.

    The repository root is the directory three levels above this script, which is the worktree root in
    the .claude/lib/ and the .codex/lib/ tree.

.PARAMETER WorkflowSlug
    Kebab-case workflow slug of the approved run.

.PARAMETER SliceNumber
    Positive number of the bounded slice.

.EXAMPLE
    pwsh -NoProfile -File .claude/lib/ux-workflow/Invoke-UxImplementationHandoff.ps1 -WorkflowSlug settings-redesign -SliceNumber 1
#>
param(
    [AllowEmptyString()] [string] $WorkflowSlug,
    [AllowEmptyString()] [string] $SliceNumber
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot 'UxImplementationHandoff.psm1') -ErrorAction Stop

function Write-UxHandoffFile {
    # Writes a text as UTF-8 without a byte order mark and creates its folder.
    [CmdletBinding()]
    param([Parameter(Mandatory)] [string] $Path, [Parameter(Mandatory)] [string] $Text)

    $null = New-Item -ItemType Directory -Path (Split-Path -Path $Path -Parent) -Force
    Set-Content -LiteralPath $Path -Value $Text -NoNewline -Encoding utf8NoBOM
}

function Get-UxHandoffCommandSeam {
    <#
    .SYNOPSIS
        Return the default seams of the command line over one repository root.
    .DESCRIPTION
        A relative path is taken below the root. A rooted path, which only the receipt lookup uses, is
        taken as it is.
    .PARAMETER FileWriter
        Writes one text to one full path; the default is Write-UxHandoffFile. It is a parameter,
        because a closure does not see the functions of this script.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param([Parameter(Mandatory)] [string] $RepositoryRoot, [scriptblock] $FileWriter)

    if ($null -eq $FileWriter) { $FileWriter = ${function:Write-UxHandoffFile} }
    $readBytes = {
        param($Path)
        # Null means absent or unreadable; the writer then refuses with the code of the file.
        try { return , [System.IO.File]::ReadAllBytes([System.IO.Path]::GetFullPath($Path, $RepositoryRoot)) } catch [System.IO.IOException], [System.UnauthorizedAccessException] { return $null }
    }.GetNewClosure()
    $readText = {
        param($Path)
        $full = [System.IO.Path]::GetFullPath($Path, $RepositoryRoot)
        if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { return $null }
        return Get-Content -LiteralPath $full -Raw -Encoding utf8
    }.GetNewClosure()
    return @{
        ReadBytes             = $readBytes
        ReadText              = $readText
        WriteText             = { param($Path, $Text) & $FileWriter ([System.IO.Path]::GetFullPath($Path, $RepositoryRoot)) $Text }.GetNewClosure()
        TestPath              = { param($Path) Test-Path -LiteralPath ([System.IO.Path]::GetFullPath($Path, $RepositoryRoot)) }.GetNewClosure()
        Clock                 = { [datetime]::UtcNow }
        DocsRootReadText      = $readText
        DocsRootTestDirectory = { param($Path) Test-Path -LiteralPath ([System.IO.Path]::GetFullPath($Path, $RepositoryRoot)) -PathType Container }.GetNewClosure()
        RepositoryRoot        = $RepositoryRoot
    }
}

function Get-UxHandoffArgumentDefect {
    # Returns why the command line is invalid, or null.
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] [AllowEmptyString()] [string] $WorkflowSlug, [AllowNull()] [AllowEmptyString()] [string] $SliceNumber, [AllowNull()] [AllowEmptyCollection()] [object[]] $Unknown)

    if (@($Unknown).Count -gt 0) { return "unknown argument '$(@($Unknown)[0])'" }
    if ([string]::IsNullOrWhiteSpace($WorkflowSlug)) { return 'the argument -WorkflowSlug is missing' }
    if ([string]::IsNullOrWhiteSpace($SliceNumber)) { return 'the argument -SliceNumber is missing' }
    $number = 0
    if (-not [int]::TryParse($SliceNumber, [System.Globalization.NumberStyles]::None, [cultureinfo]::InvariantCulture, [ref] $number) -or $number -lt 1) { return 'the argument -SliceNumber is not a positive integer' }
    return $null
}

function Invoke-UxHandoffCommand {
    <#
    .SYNOPSIS
        Run the command line once and return its exit code.
    .PARAMETER Unknown
        The arguments that no parameter of the script takes.
    .PARAMETER StandardOutput
        Writer of the result line.
    .PARAMETER StandardError
        Writer of the refusal or usage line.
    .PARAMETER Seam
        Replaces the default seams. In-process tests only.
    .PARAMETER AllowFixture
        Accept fixture approval records; valid only together with -Seam.
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param(
        [AllowNull()] [AllowEmptyString()] [string] $WorkflowSlug,
        [AllowNull()] [AllowEmptyString()] [string] $SliceNumber,
        [AllowNull()] [AllowEmptyCollection()] [object[]] $Unknown = @(),
        [Parameter(Mandatory)] [System.IO.TextWriter] $StandardOutput,
        [Parameter(Mandatory)] [System.IO.TextWriter] $StandardError,
        [hashtable] $Seam,
        [switch] $AllowFixture
    )

    if ($AllowFixture -and $null -eq $Seam) { throw 'AllowFixture is valid only together with injected seams.' }
    $defect = Get-UxHandoffArgumentDefect -WorkflowSlug $WorkflowSlug -SliceNumber $SliceNumber -Unknown $Unknown
    if ($defect) {
        $StandardError.Write("Invoke-UxImplementationHandoff: $defect. Usage: -WorkflowSlug <slug> -SliceNumber <positive integer>`n")
        return 2
    }
    if ($null -eq $Seam) { $Seam = Get-UxHandoffCommandSeam -RepositoryRoot (Split-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) -Parent).Replace('\', '/') }
    $line = Invoke-UxImplementationHandoff -WorkflowSlug $WorkflowSlug -SliceNumber ([int] $SliceNumber) -AllowFixture:$AllowFixture @Seam
    if ($line.StartsWith('UX_HANDOFF_REFUSED: ', [System.StringComparison]::Ordinal)) {
        $StandardError.Write("$line`n")
        return 1
    }
    $StandardOutput.Write("$line`n")
    return 0
}

# Guard allows dot-sourcing in tests without executing the entrypoint.
if ($MyInvocation.InvocationName -eq '.') { return }
exit (Invoke-UxHandoffCommand -WorkflowSlug $WorkflowSlug -SliceNumber $SliceNumber -Unknown $args -StandardOutput ([Console]::Out) -StandardError ([Console]::Error))
