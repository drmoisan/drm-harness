<#
.SYNOPSIS
    Checks, slices, settles, and reports the task trials of a standalone large run (issue #1337).

.DESCRIPTION
    Both trials are off unless the item checkpoint sets task_trials.parallel_tasks or
    task_trials.routine_model to JSON true. Check and Slice write slice plans below
    artifacts/orchestration/task-trials/ of the worktree that holds the checkpoint, and only when
    they accept the tasks. Settle and Report write nothing. Settle runs only read commands of git.

    Check, Slice, and Settle print one JSON object. Its next field lists the steps that the
    orchestrator performs, in order. Report prints Markdown.

    Exit codes: 0 proceed; 1 a process failed or Report could not read its input; 2 invalid
    arguments; 3 the trial is off or refused, or Settle cannot use the record.

    Refusal codes: TRIAL_OFF, TRIAL_FLAG_INVALID, TRIAL_RUN_NOT_SUPPORTED, TRIAL_INPUT_INVALID,
    TRIAL_TASK_NOT_ELIGIBLE, TRIAL_SHARED_FILE, TRIAL_SHARED_OUTPUT, TRIAL_DEPENDENCY,
    TRIAL_FILE_LIMIT, TRIAL_SIGNALS_INVALID, TRIAL_FLOOR_SIGNAL, TRIAL_NOT_ROUTINE. Fallback codes:
    TRIAL_EXECUTOR_FAILED, TRIAL_UNDECLARED_WRITE, TRIAL_INTERRUPTED, and TRIAL_MERGE_CONFLICT,
    which the orchestrator records after a failed merge.

    The checkpoint object task_trials has parallel_tasks, routine_model, trial_branches (a list of
    branch names), and task_signals (for each task ID, one boolean for each signal of model_policy
    in config/orchestration-routing.json).

    The record <feature folder>/evidence/other/task-trial.<timestamp>.json has:
      schema_version (1), issue-num, trials (the two flags)
      groups[]: trial (parallel or routine), base, started_at, ended_at (null while open), tasks[]
      groups[].tasks[]: task_id, branch (null for a routine task), head, write_set, setup_seconds,
        outcome (succeeded, failed, or null), merged, fallback_code
      refusals[]: trial, task_ids, code, detail
      delegations[]: task_ids, trial (parallel, routine, both, or none), model, band, tokens,
        tool_calls, duration_seconds; the sequential S5 delegations are included
      suite_runs[]: task_id or phase, suite, queue_seconds, run_seconds
    A missing figure is null, never 0.

.PARAMETER Action
    Check, Slice, Settle, or Report.
.PARAMETER Trial
    With Check: parallel or routine.
.PARAMETER PlanPath
    With Check and Slice: the absolute path of the master plan.
.PARAMETER CheckpointPath
    With Check and Slice: the absolute path of artifacts/orchestration/orchestrator-state.json.
.PARAMETER TaskId
    With Check and Slice: task IDs such as P2-T3, separated by commas.
.PARAMETER RecordPath
    With Settle: the absolute path of the trial record.
.PARAMETER Resume
    With Settle: an interrupted run is being resumed. Nothing is merged.
.PARAMETER FeatureFolder
    With Report: the absolute path of the feature folder.
.PARAMETER Rest
    Collects unknown arguments, which are refused.

.EXAMPLE
    pwsh -NoProfile -File scripts/dev-tools/Invoke-TaskTrial.ps1 -Action Check -Trial parallel -PlanPath /w/plan.md -CheckpointPath /w/artifacts/orchestration/orchestrator-state.json -TaskId P2-T3,P2-T4
#>
[CmdletBinding(PositionalBinding = $false)]
param(
    [Parameter()][string] $Action,
    [Parameter()][string] $Trial,
    [Parameter()][string] $PlanPath,
    [Parameter()][string] $CheckpointPath,
    [Parameter()][string[]] $TaskId,
    [Parameter()][string] $RecordPath,
    [Parameter()][switch] $Resume,
    [Parameter()][string] $FeatureFolder,
    [Parameter(ValueFromRemainingArguments = $true)][object[]] $Rest
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
foreach ($taskTrialModule in 'TaskTrialPlan', 'TaskTrial', 'TaskTrialRecord', 'StageTiming', 'ReviewFinding') {
    Import-Module (Join-Path -Path $PSScriptRoot -ChildPath "$taskTrialModule.psm1") -ErrorAction Stop
}

$script:TaskTrialCheckpointSuffix = '/artifacts/orchestration/orchestrator-state.json'
$script:TaskTrialArguments = @{
    Check  = @('Trial', 'PlanPath', 'CheckpointPath', 'TaskId')
    Slice  = @('PlanPath', 'CheckpointPath', 'TaskId')
    Settle = @('RecordPath')
    Report = @('FeatureFolder')
}

function Get-TaskTrialArgumentProblem {
    <# .SYNOPSIS Returns why the arguments are invalid, or $null. Paths are expected with forward slashes. #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory = $true)][hashtable] $Argument)
    $action = [string]$Argument['Action']
    if (@($script:TaskTrialArguments.Keys) -cnotcontains $action) { return 'Action must be Check, Slice, Settle, or Report.' }
    $required = $script:TaskTrialArguments[$action]
    $allowed = @('Action') + $required + $(if ($action -ceq 'Settle') { 'Resume' })
    $unknown = @($Argument.Keys | Where-Object { $allowed -cnotcontains $_ } | Sort-Object)
    if ($unknown.Count -gt 0) { return "$action does not take: $($unknown -join ', ')." }
    foreach ($name in $required) {
        $value = $Argument[$name]
        if (@($value | Where-Object { $_ }).Count -eq 0) { return "$action needs $name." }
        if ($name -cin @('PlanPath', 'CheckpointPath', 'RecordPath', 'FeatureFolder') -and $value -cnotmatch '^(?:/|[A-Za-z]:/)') { return "$name must be an absolute path." }
    }
    if ($action -ceq 'Check' -and $Argument['Trial'] -cnotin @('parallel', 'routine')) { return 'Trial must be parallel or routine.' }
    if ($required -ccontains 'TaskId' -and @($Argument['TaskId'] | Where-Object { $_ -cnotmatch '^P[0-9]+-T[0-9]+$' }).Count -gt 0) { return 'TaskId must list IDs such as P2-T3.' }
    if ($required -ccontains 'CheckpointPath' -and -not $Argument['CheckpointPath'].EndsWith($script:TaskTrialCheckpointSuffix, [System.StringComparison]::Ordinal)) { return "CheckpointPath must end with $($script:TaskTrialCheckpointSuffix)." }
    return $null
}

function Read-TaskTrialJson {
    <# .SYNOPSIS Reads a JSON file whose root is an object through the reader seam; anything else throws. #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory = $true)][string] $Path, [Parameter(Mandatory = $true)][scriptblock] $ReadText)
    $value = ConvertFrom-Json -InputObject ([string](& $ReadText $Path)) -NoEnumerate -DateKind String -ErrorAction Stop
    if ($value -isnot [System.Management.Automation.PSCustomObject]) { throw 'The JSON root is not an object.' }
    return $value
}

function Invoke-TaskTrialPlanAction {
    <#
    .SYNOPSIS
        Runs Check or Slice: flag, run, input, and rule, in this order, and then the slice files.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory = $true)][hashtable] $Argument, [Parameter(Mandatory = $true)][scriptblock] $ReadText, [Parameter(Mandatory = $true)][scriptblock] $WriteText)
    $isSlice = $Argument['Action'] -ceq 'Slice'
    $ids = [string[]]@($Argument['TaskId'])
    $item = $Argument['CheckpointPath'].Substring(0, $Argument['CheckpointPath'].Length - $script:TaskTrialCheckpointSuffix.Length)
    $decision = $null
    $reading = 'checkpoint'
    try {
        $checkpoint = Read-TaskTrialJson -Path $Argument['CheckpointPath'] -ReadText $ReadText
        $decision = Get-TaskTrialFlagDecision -Checkpoint $checkpoint -Trial $(if ($isSlice) { 'any' } else { $Argument['Trial'] })
        if ($decision.allowed) { $decision = Get-TaskTrialRunDecision -Checkpoint $checkpoint -Item $item -PlanPath $Argument['PlanPath'] }
        if ($decision.allowed) {
            $reading = 'plan'
            $plan = ConvertFrom-TaskTrialPlan -Text ([string](& $ReadText $Argument['PlanPath']))
            $planPath = $Argument['PlanPath'].Substring($item.Length + 1)
            if ($isSlice) {
                $decision = Get-TaskTrialSliceDecision -Plan $plan -TaskId $ids
            } else {
                $reading = 'configuration'
                $rule = @{ Plan = $plan; TaskId = $ids; Checkpoint = $checkpoint; FeatureFolder = $planPath.Substring(0, [Math]::Max(0, $planPath.LastIndexOf('/'))) }
                $rule['Matrix'] = Read-TaskTrialJson -Path "$item/config/harness-parity-matrix.json" -ReadText $ReadText
                $rule['BlastRadiusConfig'] = Read-TaskTrialJson -Path "$item/config/blast-radius.json" -ReadText $ReadText
                if ($Argument['Trial'] -ceq 'routine') {
                    $rule['Routing'] = Read-TaskTrialJson -Path "$item/config/orchestration-routing.json" -ReadText $ReadText
                    $decision = Get-TaskTrialRoutineDecision @rule
                } else {
                    $decision = Get-TaskTrialParallelDecision @rule
                }
            }
        }
    } catch {
        $decision = [pscustomobject]@{ allowed = $false; code = 'TRIAL_INPUT_INVALID'; detail = "The $reading cannot be used: $($_.Exception.Message)" }
    }

    $result = [ordered]@{ allowed = $decision.allowed; code = $decision.code; detail = $decision.detail; next = @() }
    if ($isSlice) { $result['slice_path'] = $null; $result['task_ids'] = @() } else { $result['tasks'] = @() }
    if (-not $decision.allowed) {
        $result['next'] = @(Get-TaskTrialNextStep -Result refused -Task @($ids | ForEach-Object { [pscustomobject]@{ task_id = $_ } }))
        return [pscustomobject]@{ ExitCode = 3; Json = $result }
    }

    $folder = "$item/artifacts/orchestration/task-trials"
    $step = @{ Item = $item; PlanPath = $planPath }
    if ($isSlice) {
        $path = "$folder/slice.$($ids[0]).$($ids[-1]).md"
        & $WriteText $path (Format-TaskTrialSlice -Kind normal -PlanPath $planPath -Task @($plan.Tasks | Where-Object { $ids -ccontains $_.TaskId }))
        $result['slice_path'] = $path
        $result['task_ids'] = $ids
        $result['next'] = @(Get-TaskTrialNextStep -Result slice @step -Task ([pscustomobject]@{ task_id = $ids -join ', '; slice_path = $path }))
        return [pscustomobject]@{ ExitCode = 0; Json = $result }
    }
    $normal = Get-TaskTrialReceipt -Checkpoint $checkpoint
    $result['tasks'] = @(foreach ($entry in $decision.tasks) {
            $path = "$folder/slice.$($entry.task_id).md"
            & $WriteText $path (Format-TaskTrialSlice -Kind trial -PlanPath $planPath -Task @($plan.Tasks | Where-Object { $_.TaskId -ceq $entry.task_id }))
            # A Trial A task without an accepted Trial B check runs on the normal model and band.
            $source = if ($Argument['Trial'] -ceq 'routine') { $entry } else { [pscustomobject]@{ model = Get-TaskTrialValue $normal 'model'; band = Get-TaskTrialValue $normal 'complexity_band' } }
            [pscustomobject][ordered]@{ task_id = $entry.task_id; branch = $entry.branch; write_set = @($entry.write_set); slice_path = $path; model = $source.model; band = $source.band }
        })
    $routine = (Get-TaskTrialFlagDecision -Checkpoint $checkpoint -Trial routine).allowed
    $result['next'] = @(Get-TaskTrialNextStep -Result $Argument['Trial'] @step -Task $result['tasks'] -RoutineEnabled:$routine)
    return [pscustomobject]@{ ExitCode = 0; Json = $result }
}

function Invoke-TaskTrialGit {
    <# .SYNOPSIS Runs git through the process seam and returns its result; an exit code that is not an answer throws. #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][scriptblock] $RunProcess, [Parameter(Mandatory = $true)][string] $Root,
        [Parameter(Mandatory = $true)][string[]] $Word, [Parameter()][int[]] $Answer = @(0)
    )
    $result = & $RunProcess ([string[]](@('-C', $Root) + $Word))
    if ($Answer -notcontains $result.ExitCode) { throw "git $($Word -join ' ') exited with $($result.ExitCode): $($result.Output)" }
    return $result
}

function Get-TaskTrialWorktree {
    <# .SYNOPSIS Parses 'git worktree list --porcelain' text into Root and Branch; prunable entries are left out. #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory = $true)][AllowEmptyString()][string] $Text)
    foreach ($block in ($Text.Replace("`r`n", "`n") -split "`n[ \t]*`n")) {
        if ($block -cmatch '(?m)^prunable' -or $block -cnotmatch '(?m)^worktree (.+)$') { continue }
        $root = $Matches[1].Replace('\', '/')
        [pscustomobject]@{ Root = $root; Branch = $(if ($block -cmatch '(?m)^branch refs/heads/(.+)$') { $Matches[1] } else { $null }) }
    }
}

function Get-TaskTrialBranchFact {
    <#
    .SYNOPSIS
        Reads the Git facts of one trial branch. A missing branch gets no further command.
    .PARAMETER Resume
        Leaves out the status and the changed paths, which a resumed settlement does not use.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][scriptblock] $RunProcess, [Parameter(Mandatory = $true)][string] $Item, [Parameter(Mandatory = $true)][string] $Base,
        [Parameter(Mandatory = $true)][string] $Branch, [Parameter(Mandatory = $true)][AllowEmptyCollection()][object[]] $Worktree, [Parameter()][switch] $Resume
    )
    $fact = [pscustomobject]@{ Branch = $Branch; Exists = $false; IsAncestor = $false; CommitCount = 0; StatusText = $null; ChangedPath = @() }
    $git = @{ RunProcess = $RunProcess; Root = $Item }
    # Without -q a missing name exits 128, which cannot be told from a failure.
    if ((Invoke-TaskTrialGit @git -Word 'rev-parse', '-q', '--verify', "refs/heads/$Branch" -Answer 0, 1).ExitCode -ne 0) { return $fact }
    $fact.Exists = $true
    $fact.CommitCount = [int](Invoke-TaskTrialGit @git -Word 'rev-list', '--count', "$Base..$Branch").Output.Trim()
    $fact.IsAncestor = (Invoke-TaskTrialGit @git -Word 'merge-base', '--is-ancestor', $Branch, 'HEAD' -Answer 0, 1).ExitCode -eq 0
    $place = $Worktree | Where-Object { $_.Branch -ceq $Branch } | Select-Object -First 1
    if ($Resume -or $null -eq $place) { return $fact }
    $fact.StatusText = [string](Invoke-TaskTrialGit -RunProcess $RunProcess -Root $place.Root -Word 'status', '--porcelain').Output
    $fact.ChangedPath = @((Invoke-TaskTrialGit @git -Word 'diff', '--name-only', '--no-renames', "$Base..$Branch").Output -split '\r?\n' | Where-Object { $_ })
    return $fact
}

function Invoke-TaskTrialSettleAction {
    <# .SYNOPSIS Runs Settle: reads the record and the Git facts and returns the merges and fallbacks. #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory = $true)][hashtable] $Argument, [Parameter(Mandatory = $true)][scriptblock] $ReadText, [Parameter(Mandatory = $true)][scriptblock] $RunProcess)
    $path = $Argument['RecordPath']
    $unusable = {
        param([string] $Detail)
        $json = [ordered]@{ allowed = $false; code = 'TRIAL_INPUT_INVALID'; detail = $Detail; merged = @(); merge = @(); fallback = @(); merge_in_progress = $false; next = @(Get-TaskTrialNextStep -Result unusable -Item '<item worktree>') }
        [pscustomobject]@{ ExitCode = 3; Json = $json }
    }
    try {
        $record = ConvertFrom-TaskTrialRecord -Text ([string](& $ReadText $path))
        $group = Get-TaskTrialOpenGroup -Record $record
    } catch {
        return (& $unusable $_.Exception.Message)
    }

    $listing = Invoke-TaskTrialGit -RunProcess $RunProcess -Root $path.Substring(0, $path.LastIndexOf('/')) -Word 'worktree', 'list', '--porcelain'
    $worktrees = @(Get-TaskTrialWorktree -Text $listing.Output)
    $comparison = if ($path -cmatch '^/') { [System.StringComparison]::Ordinal } else { [System.StringComparison]::OrdinalIgnoreCase }
    $item = $worktrees | Where-Object { $path.StartsWith("$($_.Root)/", $comparison) } | Sort-Object -Property { $_.Root.Length } -Descending | Select-Object -First 1
    if ($null -eq $item -or $path.Substring($item.Root.Length) -cnotmatch '^/(.+/evidence)/other/[^/]+$') { return (& $unusable 'The record is not below evidence/other/ of a feature folder in a registered worktree.') }
    $evidence = $Matches[1]

    $resume = [bool]$Argument['Resume']
    $inProgress = (Invoke-TaskTrialGit -RunProcess $RunProcess -Root $item.Root -Word 'rev-parse', '-q', '--verify', 'MERGE_HEAD' -Answer 0, 1).ExitCode -eq 0
    $facts = @(foreach ($task in $group.tasks) { Get-TaskTrialBranchFact -RunProcess $RunProcess -Item $item.Root -Base $group.base -Branch $task.branch -Worktree $worktrees -Resume:$resume })
    $settled = Get-TaskTrialSettlement -Record $record -Fact $facts -EvidenceRoot $evidence -Resume:$resume
    $json = [ordered]@{
        allowed = $true; code = $null; detail = ''
        merged = @($settled.merged); merge = @($settled.merge | ForEach-Object { $_.branch })
        fallback = @($settled.fallback | Select-Object -Property task_id, code, detail); merge_in_progress = $inProgress
        next = @(Get-TaskTrialNextStep -Result settled -Item $item.Root -Merged @($settled.merged) -Merge @($settled.merge) -Fallback @($settled.fallback) -MergeInProgress:$inProgress)
    }
    return [pscustomobject]@{ ExitCode = 0; Json = $json }
}

function Get-TaskTrialReportText {
    <# .SYNOPSIS Reads the newest record, the stage timing, and the review findings of a feature folder and returns the report. #>
    [CmdletBinding()]
    [OutputType([string[]])]
    param([Parameter(Mandatory = $true)][string] $FeatureFolder, [Parameter(Mandatory = $true)][scriptblock] $ReadText, [Parameter(Mandatory = $true)][scriptblock] $ListFile)
    $files = [string[]]@(& $ListFile $FeatureFolder | ForEach-Object { ([string]$_).Replace('\', '/') })
    [array]::Sort($files, [System.StringComparer]::Ordinal)
    $records = @($files | Where-Object { $_ -cmatch '/evidence/other/task-trial\.[^/]+\.json$' })
    if ($records.Count -eq 0) { throw "No trial record was found below $FeatureFolder." }
    $record = ConvertFrom-TaskTrialRecord -Text ([string](& $ReadText $records[-1]))
    $relative = { param([string] $Path) $Path.Substring($FeatureFolder.TrimEnd('/').Length + 1) }
    $timing = @($files | Where-Object { $_ -cmatch '/stage-timing\.[^/]+\.json$' } | ForEach-Object { [pscustomobject]@{ Name = & $relative $_; Text = [string](& $ReadText $_) } })
    $findings = @($files | Where-Object { $_ -cmatch '/remediation-inputs[^/]*\.md$' } | ForEach-Object { [pscustomobject]@{ RelativePath = & $relative $_; Text = [string](& $ReadText $_) } })
    return (Format-TaskTrialReport -Record $record -StageTiming (Get-StageTimingSummary -Evidence $timing) -FindingSet (Get-ReviewFindingSet -Source $findings))
}

function Invoke-TaskTrialEntry {
    <#
    .SYNOPSIS
        Runs one action and returns ExitCode, Output (the text for standard output), and Message (the
        text for the error stream).
    .PARAMETER Argument
        The arguments of the script by name.
    .PARAMETER ReadText
        Reads the file of a path and returns its text.
    .PARAMETER ListFile
        Returns the full path of every file below a folder.
    .PARAMETER WriteText
        Writes a text to a path and creates the folder when it is missing.
    .PARAMETER RunProcess
        Runs git with the given words and returns ExitCode and Output.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][hashtable] $Argument,
        [Parameter()][scriptblock] $ReadText = { param([string] $Path) Get-Content -LiteralPath $Path -Raw -Encoding utf8 },
        [Parameter()][scriptblock] $ListFile = { param([string] $Folder) Get-ChildItem -LiteralPath $Folder -Recurse -File -Force | ForEach-Object { $_.FullName } },
        [Parameter()][scriptblock] $WriteText = {
            param([string] $Path, [string] $Text)
            $null = New-Item -ItemType Directory -Force -Path (Split-Path -Path $Path -Parent)
            Set-Content -LiteralPath $Path -Value $Text -NoNewline -Encoding utf8NoBOM
        },
        [Parameter()][scriptblock] $RunProcess = {
            param([string[]] $Word)
            $output = & git @Word 2>&1
            [pscustomobject]@{ ExitCode = $LASTEXITCODE; Output = @($output | ForEach-Object { [string]$_ }) -join "`n" }
        }
    )
    $clean = @{}
    foreach ($key in $Argument.Keys) {
        # pwsh -File passes a comma-separated list as one string, and Windows paths have backslashes.
        $clean[$key] = if ($key -ceq 'TaskId') { @($Argument[$key] | ForEach-Object { ([string]$_).Split(',') } | ForEach-Object { $_.Trim() }) } elseif ($key -clike '*Path' -or $key -ceq 'FeatureFolder') { ([string]$Argument[$key]).Replace('\', '/') } else { $Argument[$key] }
    }
    $problem = Get-TaskTrialArgumentProblem -Argument $clean
    if ($problem) { return [pscustomobject]@{ ExitCode = 2; Output = ''; Message = $problem } }
    try {
        if ($clean['Action'] -ceq 'Report') {
            return [pscustomobject]@{ ExitCode = 0; Output = @(Get-TaskTrialReportText -FeatureFolder $clean['FeatureFolder'] -ReadText $ReadText -ListFile $ListFile) -join "`n"; Message = '' }
        }
        $result = if ($clean['Action'] -ceq 'Settle') {
            Invoke-TaskTrialSettleAction -Argument $clean -ReadText $ReadText -RunProcess $RunProcess
        } else {
            Invoke-TaskTrialPlanAction -Argument $clean -ReadText $ReadText -WriteText $WriteText
        }
        return [pscustomobject]@{ ExitCode = $result.ExitCode; Output = ConvertTo-Json -InputObject $result.Json -Depth 6; Message = '' }
    } catch {
        return [pscustomobject]@{ ExitCode = 1; Output = ''; Message = $_.Exception.Message }
    }
}

# Guard allows dot-sourcing in tests without running an action.
if ($MyInvocation.InvocationName -eq '.') { return }

$taskTrialResult = Invoke-TaskTrialEntry -Argument ([hashtable]$PSBoundParameters)
if ($taskTrialResult.Output) { $taskTrialResult.Output }
if ($taskTrialResult.Message) { Write-Error -Message $taskTrialResult.Message -ErrorAction Continue }
exit $taskTrialResult.ExitCode
