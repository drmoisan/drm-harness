<#
.SYNOPSIS
    Runs the unit stage of a phase gate on a fixed commit in a separate checkout, and checks the recorded
    results (issue #1334).

.DESCRIPTION
    Usage:
      pwsh -NoProfile -File <worktree>/.claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1 run <phase> <full sha> --suite <suite> [words] [--suite <suite> [words]]
      pwsh -NoProfile -File <worktree>/.claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1 check

    check exits 0 when the newest result of every phase that has one is 'passed' for a commit in HEAD's
    history, and 1 otherwise. Any other action, or invalid input, exits 2 and starts nothing.

    Results are artifacts/phase-gates/phase-gate.P<N>.<stamp>.json beneath the item worktree. The script
    reads no seam from its caller's scope: tests dot-source it and pass scriptblock parameters.
#>

$script:PhaseGateItemRoot = Split-Path (Split-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) -Parent) -Parent
. (Join-Path $PSScriptRoot 'Invoke-TestSuite.ps1')
foreach ($phaseGateHelperFolder in @('.claude/hooks', '.codex/hooks')) {
    if (Test-Path -LiteralPath (Join-Path $script:PhaseGateItemRoot "$phaseGateHelperFolder/test-execution-policy.ps1") -PathType Leaf) {
        . (Join-Path $script:PhaseGateItemRoot "$phaseGateHelperFolder/test-execution-policy.ps1")
        . (Join-Path $script:PhaseGateItemRoot "$phaseGateHelperFolder/test-execution-lock.ps1")
        break
    }
}

function Invoke-PhaseGateProcess {
    <#
    .SYNOPSIS
        Start one process without a shell, wait for it up to a limit, and return ExitCode, TimedOut, and Output.
    .PARAMETER Environment
        Variables to set for the process; a $null value removes the variable.
    .PARAMETER TimeoutMilliseconds
        The wait limit; at the limit the process tree is stopped and TimedOut is true.
    .PARAMETER Capture
        Return standard output as Output instead of inheriting it.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][string] $FilePath,
        [AllowEmptyCollection()][AllowEmptyString()][string[]] $ArgumentList = @(),
        [Parameter(Mandatory)][string] $WorkingDirectory,
        [hashtable] $Environment = @{},
        [Parameter(Mandatory)][int] $TimeoutMilliseconds,
        [switch] $Capture
    )

    $info = New-TestSuiteProcessStartInfo -FilePath $FilePath -ArgumentList $ArgumentList -WorkingDirectory $WorkingDirectory
    $info.RedirectStandardOutput = [bool] $Capture
    foreach ($name in $Environment.Keys) {
        if ($null -eq $Environment[$name]) { $null = $info.Environment.Remove($name) } else { $info.Environment[$name] = $Environment[$name] }
    }
    $process = [System.Diagnostics.Process]::Start($info)
    try {
        $reader = if ($Capture) { $process.StandardOutput.ReadToEndAsync() } else { $null }
        $finished = $process.WaitForExit($TimeoutMilliseconds)
        if (-not $finished) { $process.Kill($true); $process.WaitForExit() }
        $text = if ($null -ne $reader -and $finished) { $reader.GetAwaiter().GetResult() } else { '' }
        return [pscustomobject]@{ ExitCode = $process.ExitCode; TimedOut = -not $finished; Output = $text }
    } finally {
        $process.Dispose()
    }
}

function Invoke-PhaseGateGit {
    <#
    .SYNOPSIS
        Run git with captured output through the process seam and return its result.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)][hashtable] $Context, [Parameter(Mandatory)][string] $Directory, [Parameter(Mandatory)][string[]] $Word, [int] $TimeoutMilliseconds = 60000)

    return (& $Context.StartProcess -FilePath 'git' -ArgumentList (@('-C', $Directory) + $Word) -WorkingDirectory $Context.ItemRoot -Environment @{} -TimeoutMilliseconds $TimeoutMilliseconds -Capture)
}

function Test-PhaseGateCommit {
    <#
    .SYNOPSIS
        Report whether Commit is a full SHA equal to, or an ancestor of, the item's HEAD.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory)][hashtable] $Context, [AllowEmptyString()][AllowNull()][string] $Commit)

    if ($Commit -cnotmatch '^([0-9a-f]{40}|[0-9a-f]{64})$') { return $false }
    $result = Invoke-PhaseGateGit -Context $Context -Directory $Context.ItemRoot -Word @('merge-base', '--is-ancestor', $Commit, 'HEAD')
    return ($result.ExitCode -eq 0 -and -not $result.TimedOut)
}

function Invoke-PhaseGateCheck {
    <#
    .SYNOPSIS
        Judge the newest result of each phase; return 0 when every one is clean, otherwise 1 (rule check).
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param([Parameter(Mandatory)][hashtable] $Context)

    $blocker = [System.Collections.Generic.List[string]]::new()
    $newest = @{}
    foreach ($name in @(& $Context.ListResult $Context.ResultDirectory)) {
        $match = [regex]::Match([string] $name, '^phase-gate\.P([1-9][0-9]*)\.(.+)\.json$')
        if (-not $match.Success) { $blocker.Add("$name names no phase"); continue }
        # The stamps have a fixed width, so ordinal order is chronological order.
        $phase = $match.Groups[1].Value
        if (-not $newest.ContainsKey($phase) -or [string]::CompareOrdinal([string] $name, $newest[$phase]) -gt 0) { $newest[$phase] = [string] $name }
    }
    foreach ($phase in @($newest.Keys | Sort-Object { [long] $_ })) {
        $name = $newest[$phase]
        try {
            $record = ConvertFrom-Json -InputObject (& $Context.ReadText (Join-Path $Context.ResultDirectory $name)) -AsHashtable -ErrorAction Stop
            if ($record -isnot [System.Collections.IDictionary] -or $record['status'] -isnot [string]) { throw 'the record has no status' }
        } catch {
            $blocker.Add("$name is unreadable")
            continue
        }
        if ($record['status'] -cne 'passed') { $blocker.Add("$name is '$($record['status'])'"); continue }
        if ([string] $record['phase'] -cne $phase) { $blocker.Add("$name records another phase"); continue }
        if (-not (Test-PhaseGateCommit -Context $Context -Commit ([string] $record['commit']))) { $blocker.Add("$name is for a commit outside HEAD's history"); continue }
        & $Context.WriteLine "phase-gate check: P$phase passed at $($record['commit']) ($name)"
    }
    foreach ($line in $blocker) { & $Context.WriteError "PHASE_GATE_NOT_CLEAN: $line" }
    if ($blocker.Count -gt 0) { return 1 }
    if ($newest.Count -eq 0) { & $Context.WriteLine 'phase-gate check: no results' }
    return 0
}

function Invoke-PhaseGate {
    <#
    .SYNOPSIS
        Run one action and return its exit code.
    .PARAMETER ArgumentList
        The action and its words.
    .PARAMETER ItemRoot
        The item worktree root.
    .PARAMETER StartProcess
        Seam with the parameters and the result of Invoke-PhaseGateProcess.
    .PARAMETER ReadText
        Seam that returns a file's text, or $null when it is absent.
    .PARAMETER ListResult
        Seam that returns the names of the JSON files in a folder.
    .PARAMETER WriteLine
        Seam that writes one line to standard output.
    .PARAMETER WriteStandardError
        Seam that writes one line to standard error.
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param(
        [AllowEmptyCollection()][AllowEmptyString()][string[]] $ArgumentList = @(),
        [string] $ItemRoot = $script:PhaseGateItemRoot,
        [scriptblock] $StartProcess = ${function:Invoke-PhaseGateProcess},
        [scriptblock] $ReadText = { param([string] $Path) if (Test-Path -LiteralPath $Path -PathType Leaf) { Get-Content -LiteralPath $Path -Raw -ErrorAction Stop } else { $null } },
        [scriptblock] $ListResult = { param([string] $Path) if (Test-Path -LiteralPath $Path -PathType Container) { (Get-ChildItem -LiteralPath $Path -Filter '*.json' -File -Force -ErrorAction Stop).Name } },
        [scriptblock] $WriteLine = { param([string] $Line) [Console]::Out.WriteLine($Line) },
        [scriptblock] $WriteStandardError = { param([string] $Line) [Console]::Error.WriteLine($Line) }
    )

    $ErrorActionPreference = 'Stop'
    $context = @{
        ItemRoot        = $ItemRoot
        ResultDirectory = [System.IO.Path]::Join($ItemRoot, 'artifacts', 'phase-gates')
        StartProcess    = $StartProcess; ReadText = $ReadText; ListResult = $ListResult
        WriteLine       = $WriteLine; WriteError = $WriteStandardError
    }
    if ($ArgumentList.Count -eq 1 -and $ArgumentList[0] -ceq 'check') { return (Invoke-PhaseGateCheck -Context $context) }
    & $WriteStandardError "PHASE_GATE_INVALID_INPUT: the action is 'check', which takes no words."
    return 2
}

if ($MyInvocation.InvocationName -ne '.') {
    exit (Invoke-PhaseGate -ArgumentList (Get-TestSuiteScriptArgument -BoundArgument $args -CommandLineArgument ([Environment]::GetCommandLineArgs()) -ScriptLeaf ([System.IO.Path]::GetFileName($PSCommandPath))))
}
