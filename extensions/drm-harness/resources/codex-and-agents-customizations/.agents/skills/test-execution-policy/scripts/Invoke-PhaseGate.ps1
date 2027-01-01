<#
.SYNOPSIS
    Runs the unit stage of a phase gate on a fixed commit in a separate checkout, and checks the recorded
    results (issue #1334).

.DESCRIPTION
    Usage:
      pwsh -NoProfile -File <worktree>/.claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1 run <phase> <full sha> --suite <suite> [words] [--suite <suite> [words]]
      pwsh -NoProfile -File <worktree>/.claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1 check

    run executes each suite through the test-execution launcher of a detached shared clone at the commit.
    Exit codes: 0 passed; 1 failed; 2 invalid input, nothing started; 3 the checkout could not be prepared,
    so the gate runs inline; 75 the 60-minute limit was reached. check exits 0 when the newest result of
    every phase that has one is 'passed' for a commit in HEAD's history, and 1 otherwise.

    The clone is reused. It lies beneath the launcher's state directory in phase-gate/<key>/, where the key
    is a hash of the common git directory, beside its lock, clone-complete marker, and dependency record.

    Results are artifacts/phase-gates/phase-gate.P<N>.<stamp>.json beneath the item worktree. The script
    reads no seam from its caller's scope: tests dot-source it and pass scriptblock parameters.
#>

$script:PhaseGateItemRoot = Split-Path (Split-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) -Parent) -Parent
$script:PhaseGateLauncherPath = Join-Path $PSScriptRoot 'Invoke-TestSuite.ps1'
. $script:PhaseGateLauncherPath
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
        Start one process without a shell and return ExitCode, TimedOut, and, with -Capture, its Output; at the
        limit its process tree is stopped and TimedOut is true.
    .PARAMETER Environment
        Variables to set for the process; a $null value removes the variable.
    .PARAMETER StartFromInfo
        Seam that starts the process of a ProcessStartInfo and returns it.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][string] $FilePath,
        [AllowEmptyCollection()][AllowEmptyString()][string[]] $ArgumentList = @(),
        [Parameter(Mandatory)][string] $WorkingDirectory,
        [hashtable] $Environment = @{},
        [Parameter(Mandatory)][int] $TimeoutMilliseconds,
        [switch] $Capture,
        [scriptblock] $StartFromInfo = {
            param([System.Diagnostics.ProcessStartInfo] $StartInfo)
            [System.Diagnostics.Process]::Start($StartInfo)
        }
    )

    $info = New-TestSuiteProcessStartInfo -FilePath $FilePath -ArgumentList $ArgumentList -WorkingDirectory $WorkingDirectory
    $info.RedirectStandardOutput = [bool] $Capture
    foreach ($name in $Environment.Keys) {
        if ($null -eq $Environment[$name]) { $null = $info.Environment.Remove($name) } else { $info.Environment[$name] = $Environment[$name] }
    }
    $process = & $StartFromInfo $info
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

function Get-PhaseGateHash {
    <#
    .SYNOPSIS
        Return the lowercase hexadecimal SHA-256 of a text.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)][AllowEmptyString()][string] $Text)

    return [System.Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData([System.Text.Encoding]::UTF8.GetBytes($Text))).ToLowerInvariant()
}

function Get-PhaseGateRemainingMillisecond {
    <#
    .SYNOPSIS
        Return the milliseconds left before the run's limit, at least 0.
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param([Parameter(Mandatory)][hashtable] $Context)

    return [int] [math]::Max(0, [math]::Ceiling(($Context.DeadlineUtc - [datetime] (& $Context.Clock)).TotalMilliseconds))
}

function ConvertTo-PhaseGateRequest {
    <#
    .SYNOPSIS
        Read the words after 'run' into Phase, Commit, and Suites; throw a message for invalid input.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param([Parameter(Mandatory)][hashtable] $Context, [AllowEmptyCollection()][AllowEmptyString()][string[]] $Word = @())

    if ($Word.Count -lt 2 -or $Word[0] -cnotmatch '^[1-9][0-9]{0,8}$') { throw 'run takes a positive phase number, a full commit SHA, and at least one --suite.' }
    $configText = & $Context.ReadText (Join-Path $Context.ItemRoot 'config/test-execution-policy.json')
    $known = (Get-TestExecutionPolicy -ReadText { $configText } -PesterSuiteScript 'Invoke-PesterSuite.ps1')['suites']
    $suites = [System.Collections.Generic.List[hashtable]]::new()
    for ($index = 2; $index -lt $Word.Count; $index++) {
        if ($Word[$index] -ceq '--suite') {
            $index++
            if ($index -ge $Word.Count -or -not $known.Contains($Word[$index])) { throw "--suite needs a known suite; known suites: $(@($known.Keys) -join ', ')." }
            $suites.Add(@{ Name = $Word[$index]; Directory = [string] $known[$Word[$index]]['workingDirectory']; Words = [System.Collections.Generic.List[string]]::new() })
        } elseif ($suites.Count -eq 0) {
            throw "the word '$($Word[$index])' precedes the first --suite."
        } else {
            $suites[$suites.Count - 1].Words.Add($Word[$index])
        }
    }
    if ($suites.Count -eq 0) { throw 'at least one --suite is required.' }
    if (-not (Test-PhaseGateCommit -Context $Context -Commit $Word[1])) { throw "'$($Word[1])' is not the full SHA of HEAD or of one of its ancestors." }
    return @{ Phase = [int] $Word[0]; Commit = $Word[1]; Suites = $suites.ToArray() }
}

function Invoke-PhaseGateStep {
    <#
    .SYNOPSIS
        Run one preparation process within the limit; throw TimeoutException at the limit and a message on failure.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][hashtable] $Context, [Parameter(Mandatory)][string] $FilePath, [Parameter(Mandatory)][string[]] $Word, [Parameter(Mandatory)][string] $WorkingDirectory)

    $remaining = Get-PhaseGateRemainingMillisecond -Context $Context
    if ($remaining -eq 0) { throw [System.TimeoutException]::new('the limit was reached during preparation') }
    $result = & $Context.StartProcess -FilePath $FilePath -ArgumentList $Word -WorkingDirectory $WorkingDirectory -Environment @{ VIRTUAL_ENV = $null } -TimeoutMilliseconds $remaining
    if ($result.TimedOut) { throw [System.TimeoutException]::new('the limit was reached during preparation') }
    if ($result.ExitCode -ne 0) { throw "'$FilePath $($Word[0..([math]::Min(2, $Word.Count - 1))] -join ' ')' exited $($result.ExitCode)" }
}

function Get-PhaseGateStateDirectory {
    <#
    .SYNOPSIS
        Return the state directory of the item's repository, keyed by its absolute common git directory.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)][hashtable] $Context)

    $result = Invoke-PhaseGateGit -Context $Context -Directory $Context.ItemRoot -Word @('rev-parse', '--path-format=absolute', '--git-common-dir')
    $Context.CommonDirectory = ([string] $result.Output).Trim()
    if ($result.ExitCode -ne 0 -or $Context.CommonDirectory -eq '') { throw 'the common git directory could not be read' }
    return [System.IO.Path]::Join((& $Context.GetLockDirectory), 'phase-gate', (Get-PhaseGateHash -Text $Context.CommonDirectory).Substring(0, 16))
}

function Open-PhaseGateCheckoutLock {
    <#
    .SYNOPSIS
        Wait for the checkout's lock and return its stream; throw TimeoutException at the limit.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][hashtable] $Context)

    $seam = if ($null -ne $Context.OpenLockStream) { @{ OpenLockStream = $Context.OpenLockStream } } else { @{} }
    while ($true) {
        $opened = Open-TestExecutionLock -Directory $Context.StateDirectory @seam
        if ($opened.Result -eq 'Free') { return $opened.Stream }
        if ((Get-PhaseGateRemainingMillisecond -Context $Context) -eq 0) { throw [System.TimeoutException]::new('the checkout stayed busy') }
        & $Context.Sleep $Context.PollMilliseconds
    }
}

function Invoke-PhaseGateInstall {
    <#
    .SYNOPSIS
        Install the checkout's dependencies whose lockfile changed or whose last installation did not complete.
    .DESCRIPTION
        npm ci applies only in the working directory of a requested suite. The record is written before and
        after each installation, so an interrupted one is repeated.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][hashtable] $Context, [Parameter(Mandatory)][hashtable[]] $Suite)

    $npm = if ($Context.IsWindowsPlatform) { 'npm.cmd' } else { 'npm' }
    $install = [ordered]@{ 'poetry.lock' = @{ FilePath = 'poetry'; Word = @('install', '--no-interaction'); WorkingDirectory = $Context.Checkout } }
    foreach ($item in $Suite) {
        $folder = [System.IO.Path]::Join($Context.Checkout, $item.Directory)
        $install[([System.IO.Path]::Join($item.Directory, 'package-lock.json')).Replace('\', '/')] = @{ FilePath = $npm; Word = @('ci'); WorkingDirectory = $folder }
    }
    $recordPath = [System.IO.Path]::Join($Context.StateDirectory, 'dependencies.json')
    $recordText = & $Context.ReadText $recordPath
    $record = if ($recordText) { ConvertFrom-Json -InputObject $recordText -AsHashtable } else { @{} }
    foreach ($lockfile in $install.Keys) {
        $text = & $Context.ReadText ([System.IO.Path]::Join($Context.Checkout, $lockfile))
        if ($null -eq $text) { continue }
        $hash = Get-PhaseGateHash -Text $text
        $last = $record[$lockfile]
        if ($null -ne $last -and $last['sha256'] -ceq $hash -and $last['completed'] -eq $true) { continue }
        $step = $install[$lockfile]
        foreach ($completed in $false, $true) {
            if ($completed) { Invoke-PhaseGateStep -Context $Context @step }
            $record[$lockfile] = @{ sha256 = $hash; completed = $completed }
            & $Context.WriteText $recordPath ($record | ConvertTo-Json -Compress)
        }
    }
}

function Invoke-PhaseGateCheckout {
    <#
    .SYNOPSIS
        Create the shared clone when it is absent or incomplete, force it to the commit, and install dependencies.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][hashtable] $Context, [Parameter(Mandatory)][hashtable] $Request)

    $marker = [System.IO.Path]::Join($Context.StateDirectory, 'clone-complete')
    if ($null -eq (& $Context.ReadText $marker)) {
        & $Context.RemovePath $Context.Checkout
        & $Context.RemovePath ([System.IO.Path]::Join($Context.StateDirectory, 'dependencies.json'))
        Invoke-PhaseGateStep -Context $Context -FilePath 'git' -Word @('clone', '--quiet', '--shared', '--no-checkout', $Context.CommonDirectory, $Context.Checkout) -WorkingDirectory $Context.StateDirectory
        & $Context.WriteText $marker 'complete'
    }
    try {
        Invoke-PhaseGateStep -Context $Context -FilePath 'git' -Word @('-C', $Context.Checkout, 'checkout', '--quiet', '--force', '--detach', $Request.Commit) -WorkingDirectory $Context.StateDirectory
        Invoke-PhaseGateStep -Context $Context -FilePath 'git' -Word @('-C', $Context.Checkout, 'clean', '-ffdxq', '-e', '.venv', '-e', 'node_modules') -WorkingDirectory $Context.StateDirectory
    } catch {
        # A clone that cannot reach the commit is not reused; the next run creates it again.
        & $Context.RemovePath $marker
        throw
    }
    Invoke-PhaseGateInstall -Context $Context -Suite $Request.Suites
}

function Get-PhaseGateEnvironment {
    <#
    .SYNOPSIS
        Return the launcher's environment changes: the checkout's .venv first on PATH, and no VIRTUAL_ENV.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param([Parameter(Mandatory)][hashtable] $Context)

    $folder, $separator = if ($Context.IsWindowsPlatform) { 'Scripts', ';' } else { 'bin', ':' }
    return @{ PATH = [System.IO.Path]::Join($Context.Checkout, '.venv', $folder) + $separator + $Context.SearchPath; VIRTUAL_ENV = $null }
}

function Get-PhaseGateRunSecond {
    <#
    .SYNOPSIS
        Return the seconds the suite itself ran, from the launcher's run-scope record of the last attempt; without
        a record as new as the attempt, return the attempt's duration, or 0 after a queue timeout.
    #>
    [CmdletBinding()]
    [OutputType([double])]
    param([Parameter(Mandatory)][hashtable] $Context, [Parameter(Mandatory)][string] $Suite, [Parameter(Mandatory)][datetime] $AttemptUtc, [Parameter(Mandatory)][int] $ExitCode)

    if ($ExitCode -eq 75) { return [double] 0 }
    try {
        $record = ConvertFrom-Json -InputObject (& $Context.ReadText ([System.IO.Path]::Join($Context.Checkout, 'artifacts', 'test-execution', "run-scope.$Suite.json"))) -AsHashtable
        $begin = ([datetime] $record['started_utc']).ToUniversalTime()
        if ($begin -ge $AttemptUtc) { return (([datetime] $record['completed_utc']).ToUniversalTime() - $begin).TotalSeconds }
    } catch {
        Write-Debug "The run-scope record of $Suite is not usable: $($_.Exception.Message)"
    }
    return ([datetime] (& $Context.Clock) - $AttemptUtc).TotalSeconds
}

function Invoke-PhaseGateSuite {
    <#
    .SYNOPSIS
        Run one suite through the checkout's launcher, repeating a queue timeout; fill Entry and return true at the limit.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory)][hashtable] $Context, [Parameter(Mandatory)][System.Collections.IDictionary] $Entry)

    $words = @('-NoProfile', '-File', [System.IO.Path]::Join($Context.Checkout, $Context.LauncherPath), $Entry['suite']) + $Entry['arguments']
    $begin = [datetime] (& $Context.Clock)
    $timedOut = $false
    while ($true) {
        $remaining = Get-PhaseGateRemainingMillisecond -Context $Context
        if ($remaining -eq 0) { $timedOut = $true; break }
        $attemptUtc = [datetime] (& $Context.Clock)
        $Entry['attempts']++
        $result = & $Context.StartProcess -FilePath 'pwsh' -ArgumentList $words -WorkingDirectory $Context.Checkout -Environment (Get-PhaseGateEnvironment -Context $Context) -TimeoutMilliseconds $remaining
        $Entry['exit_code'] = [int] $result.ExitCode
        $Entry['run_seconds'] = [int] [math]::Round((Get-PhaseGateRunSecond -Context $Context -Suite $Entry['suite'] -AttemptUtc $attemptUtc -ExitCode $Entry['exit_code']))
        if ($result.TimedOut) { $timedOut = $true; break }
        if ($Entry['exit_code'] -ne 75) { break }
        & $Context.Sleep ([math]::Min($Context.PollMilliseconds, [math]::Max(1, (Get-PhaseGateRemainingMillisecond -Context $Context))))
    }
    $elapsed = [int] [math]::Round(([datetime] (& $Context.Clock) - $begin).TotalSeconds)
    $Entry['queue_seconds'] = [math]::Max(0, $elapsed - $Entry['run_seconds'])
    return $timedOut
}

function Write-PhaseGateResult {
    <#
    .SYNOPSIS
        Write the result file with its current status; End is $null while the run is in progress.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][hashtable] $Context, [Parameter(Mandatory)][System.Collections.IDictionary] $Record, [Parameter(Mandatory)][string] $Status, [AllowNull()] $End)

    $Record['status'] = $Status
    if ($null -ne $End) {
        $Record['ended_utc'] = ([datetime] $End).ToUniversalTime().ToString('o', [cultureinfo]::InvariantCulture)
        $Record['total_seconds'] = [int] [math]::Round(([datetime] $End - $Context.StartedUtc).TotalSeconds)
    }
    & $Context.WriteText $Context.ResultPath ($Record | ConvertTo-Json -Depth 5)
}

function Invoke-PhaseGateRun {
    <#
    .SYNOPSIS
        Run the requested suites on the commit in the gate checkout and record the result; return the exit code.
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param([Parameter(Mandatory)][hashtable] $Context, [AllowEmptyCollection()][AllowEmptyString()][string[]] $Word = @())

    try {
        $request = ConvertTo-PhaseGateRequest -Context $Context -Word $Word
    } catch {
        & $Context.WriteError "PHASE_GATE_INVALID_INPUT: $($_.Exception.Message)"
        return 2
    }
    $Context.StartedUtc = ([datetime] (& $Context.Clock)).ToUniversalTime()
    $Context.DeadlineUtc = $Context.StartedUtc.AddMinutes(60)
    $leaf = "phase-gate.P$($request.Phase).$($Context.StartedUtc.ToString('yyyy-MM-ddTHH-mm-ss-fff', [cultureinfo]::InvariantCulture)).json"
    $Context.ResultPath = [System.IO.Path]::Join($Context.ResultDirectory, $leaf)
    $record = [ordered]@{
        schema_version = 1; phase = $request.Phase; commit = $request.Commit; status = 'running'
        started_utc    = $Context.StartedUtc.ToString('o', [cultureinfo]::InvariantCulture); ended_utc = $null; total_seconds = $null
        suites = @($request.Suites | ForEach-Object { [ordered]@{ suite = $_.Name; arguments = [string[]] $_.Words.ToArray(); exit_code = $null; attempts = 0; run_seconds = 0; queue_seconds = 0 } })
    }
    Write-PhaseGateResult -Context $Context -Record $record -Status 'running' -End $null

    $stream = $null
    $timedOut = $false
    try {
        try {
            $Context.StateDirectory = Get-PhaseGateStateDirectory -Context $Context
            $Context.Checkout = [System.IO.Path]::Join($Context.StateDirectory, 'checkout')
            $stream = Open-PhaseGateCheckoutLock -Context $Context
            Invoke-PhaseGateCheckout -Context $Context -Request $request
        } catch [System.TimeoutException] {
            $timedOut = $true
        } catch {
            & $Context.RemovePath $Context.ResultPath
            & $Context.WriteError "PHASE_GATE_CHECKOUT_UNAVAILABLE: $($_.Exception.Message); run the gate inline."
            return 3
        }
        foreach ($entry in $record['suites']) {
            if (-not $timedOut) { $timedOut = Invoke-PhaseGateSuite -Context $Context -Entry $entry }
        }
    } finally {
        if ($null -ne $stream) { $stream.Dispose() }
    }

    $status, $exitCode = if ($timedOut) { 'timeout', 75 } elseif (@($record['suites'] | Where-Object { $_['exit_code'] -ne 0 }).Count -gt 0) { 'failed', 1 } else { 'passed', 0 }
    Write-PhaseGateResult -Context $Context -Record $record -Status $status -End (& $Context.Clock)
    & $Context.WriteLine "phase-gate run: P$($request.Phase) $status at $($request.Commit) (artifacts/phase-gates/$leaf)"
    return $exitCode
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
    .PARAMETER WriteText
        Seam that writes a file's text, creating its folder.
    .PARAMETER RemovePath
        Seam that removes a file or a folder when it exists.
    .PARAMETER GetLockDirectory
        Seam that returns the launcher's state directory.
    .PARAMETER OpenLockStream
        Optional seam of Open-TestExecutionLock for the checkout lock.
    .PARAMETER Clock
        Seam that returns the current UTC time.
    .PARAMETER Sleep
        Seam that waits a number of milliseconds.
    .PARAMETER SearchPath
        The PATH value that the launcher's environment extends.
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
        [scriptblock] $ListResult = { param([string] $Path) if (Test-Path -LiteralPath $Path -PathType Container) { Get-ChildItem -LiteralPath $Path -Filter '*.json' -File -Force -ErrorAction Stop | ForEach-Object { $_.Name } } },
        [scriptblock] $WriteText = { param([string] $Path, [string] $Text) $null = New-Item -ItemType Directory -Path ([System.IO.Path]::GetDirectoryName($Path)) -Force -ErrorAction Stop; Set-Content -LiteralPath $Path -Value $Text -NoNewline -Encoding utf8NoBOM -ErrorAction Stop },
        [scriptblock] $RemovePath = { param([string] $Path) if (Test-Path -LiteralPath $Path) { Remove-Item -LiteralPath $Path -Recurse -Force -ErrorAction Stop } },
        [scriptblock] $GetLockDirectory = { Get-TestExecutionCurrentLockDirectory },
        [scriptblock] $OpenLockStream,
        [scriptblock] $Clock = { Get-Date -AsUTC },
        [scriptblock] $Sleep = { param([int] $Milliseconds) Start-Sleep -Milliseconds $Milliseconds },
        [string] $SearchPath = $env:PATH,
        [bool] $IsWindowsPlatform = $IsWindows,
        [scriptblock] $WriteLine = { param([string] $Line) [Console]::Out.WriteLine($Line) },
        [scriptblock] $WriteStandardError = { param([string] $Line) [Console]::Error.WriteLine($Line) }
    )

    $ErrorActionPreference = 'Stop'
    $context = @{
        ItemRoot        = $ItemRoot
        ResultDirectory = [System.IO.Path]::Join($ItemRoot, 'artifacts', 'phase-gates')
        StartProcess    = $StartProcess; ReadText = $ReadText; ListResult = $ListResult
        WriteLine       = $WriteLine; WriteError = $WriteStandardError
        LauncherPath    = [System.IO.Path]::GetRelativePath($script:PhaseGateItemRoot, $script:PhaseGateLauncherPath)
        WriteText       = $WriteText; RemovePath = $RemovePath; GetLockDirectory = $GetLockDirectory; OpenLockStream = $OpenLockStream
        Clock           = $Clock; Sleep = $Sleep; PollMilliseconds = 2000
        SearchPath      = $SearchPath; IsWindowsPlatform = $IsWindowsPlatform
    }
    if ($ArgumentList.Count -eq 1 -and $ArgumentList[0] -ceq 'check') { return (Invoke-PhaseGateCheck -Context $context) }
    if ($ArgumentList.Count -gt 0 -and $ArgumentList[0] -ceq 'run') { return (Invoke-PhaseGateRun -Context $context -Word ([string[]] @($ArgumentList | Select-Object -Skip 1))) }
    & $WriteStandardError "PHASE_GATE_INVALID_INPUT: the action is 'run', or 'check', which takes no words."
    return 2
}

if ($MyInvocation.InvocationName -ne '.') {
    exit (Invoke-PhaseGate -ArgumentList (Get-TestSuiteScriptArgument -BoundArgument $args -CommandLineArgument ([Environment]::GetCommandLineArgs()) -ScriptLeaf ([System.IO.Path]::GetFileName($PSCommandPath))))
}
