<#
.SYNOPSIS
    Plan reader of the task trials (issue #1337): tasks, write sets, slices, and next steps.

.DESCRIPTION
    Pure functions over plan text. The command scripts/dev-tools/Invoke-TaskTrial.ps1 reads and
    writes the files. The task and Context: patterns follow rules G13 and G15 of the plan validator
    (scripts/dev_tools/plan_gate_document.py and plan_gate_context.py). Fenced text is kept in the
    verbatim task text but is not read for tasks or paths.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path -Path $PSScriptRoot -ChildPath '../harness-generation/HarnessGeneration.psm1') -ErrorAction Stop
# The blast-radius modules re-import each other with -Force, which removes an earlier import of
# BlastRadiusExtraction.psm1. The two that TaskTrial.psm1 uses are therefore loaded before it here.
foreach ($name in 'BlastRadiusConflict', 'BlastRadiusConfig', 'BlastRadiusExtraction') {
    Import-Module (Join-Path -Path $PSScriptRoot -ChildPath "../../.claude/lib/blast-radius/$name.psm1") -ErrorAction Stop
}

$script:TaskPattern = [regex]::new('^- \[(?<state>[ xX])\] \[(?<id>P(?<phase>[0-9]+)-T[0-9]+)\] (?<rest>.*)$')
$script:RowPattern = [regex]::new('^    - (?<kind>Edit|Match|Test): `(?<path>[^`\s]+)` \| `(?<symbol>[^`]+)`[ \t]*$')
$script:RowLimit = 6
$script:FeatureToken = '<FEATURE>/'

function ConvertTo-TaskTrialPath {
    <#
    .SYNOPSIS
        Normalizes a cited path: forward slashes, no leading './', and no trailing line number.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory = $true)][string] $Path)
    return (($Path.Replace('\', '/') -creplace '^(?:\./)+', '') -creplace ':[0-9]+$', '')
}

function Get-TaskTrialContext {
    <#
    .SYNOPSIS
        Reads the Context: block of one task and returns State (ok, missing, or malformed), Edit, Match, Test, and RowCount.
    .PARAMETER Line
        The lines of the task window, without the task line. A fenced line is $null and ends the block.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory = $true)][AllowEmptyCollection()][AllowNull()][object[]] $Line)
    $paths = @{ Edit = @(); Match = @(); Test = @() }
    $result = [pscustomobject]@{ State = 'missing'; Edit = @(); Match = @(); Test = @(); Start = -1; RowCount = 0 }
    $headers = @(for ($i = 0; $i -lt $Line.Count; $i++) { if ($Line[$i] -cmatch '^  - Context:[ \t]*$') { $i } })
    if ($headers.Count -eq 0) { return $result }

    $result.Start = $headers[0]
    $valid = $headers.Count -eq 1
    for ($i = $headers[0] + 1; $i -lt $Line.Count; $i++) {
        if ($null -eq $Line[$i] -or $Line[$i] -cnotmatch '^    \s*\S') { break }
        $result.RowCount++
        $row = $script:RowPattern.Match($Line[$i])
        $path = if ($row.Success) { ConvertTo-TaskTrialPath -Path $row.Groups['path'].Value } else { '' }
        # A placeholder names no file, so the write set could not be known. The feature folder is exempt.
        $readable = $row.Success -and -not [string]::IsNullOrWhiteSpace($row.Groups['symbol'].Value) -and
        ($path.StartsWith($script:FeatureToken, [System.StringComparison]::Ordinal) -or -not (Test-PlaceholderMarker -Token $path))
        if ($readable) { $paths[$row.Groups['kind'].Value] += $path } else { $valid = $false }
    }
    $result.Edit = @($paths.Edit)
    $result.Match = @($paths.Match)
    $result.Test = @($paths.Test)
    $valid = $valid -and $result.Edit.Count -gt 0 -and $result.RowCount -le $script:RowLimit
    $result.State = if ($valid) { 'ok' } else { 'malformed' }
    return $result
}

function ConvertFrom-TaskTrialPlan {
    <#
    .SYNOPSIS
        Parses plan text into its tasks, in plan order, and its final phase number.
    .DESCRIPTION
        Each task has TaskId, Phase, PhaseHeading, Checked, Tags (the bracketed tags that directly
        follow the ID), Text (verbatim, LF line endings), ProseLines (unfenced lines without the
        Context: block), and Context. Text without a task line, or with a repeated task ID, throws.
    .PARAMETER Text
        The plan text.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory = $true)][AllowEmptyString()][string] $Text)
    $tasks = [System.Collections.Generic.List[object]]::new()
    $current = $null
    $heading = ''
    $inFence = $false
    foreach ($line in @(ConvertTo-NormalizedLine -Text $Text)) {
        $isFence = $line -cmatch '^\s*```'
        if (-not $isFence -and -not $inFence) {
            $match = $script:TaskPattern.Match($line)
            if ($match.Success) {
                $current = [pscustomobject]@{
                    TaskId = $match.Groups['id'].Value; Phase = [int]$match.Groups['phase'].Value; PhaseHeading = $heading
                    Checked = $match.Groups['state'].Value -cne ' '; Rest = $match.Groups['rest'].Value
                    Raw = [System.Collections.Generic.List[string]]::new(); Plain = [System.Collections.Generic.List[object]]::new()
                }
                $current.Raw.Add($line)
                $tasks.Add($current)
                continue
            }
            if ($line -cmatch '^#{1,6}(?:[ \t]|$)') {
                $current = $null
                if ($line -cmatch '^### Phase [0-9]+') { $heading = $line.TrimEnd() }
                continue
            }
        }
        if ($isFence) { $inFence = -not $inFence }
        if ($null -eq $current) { continue }
        $current.Raw.Add($line)
        $current.Plain.Add($(if ($isFence -or $inFence) { $null } else { $line }))
    }
    if ($tasks.Count -eq 0) { throw 'The plan has no task line.' }

    $seen = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
    $read = @(foreach ($task in $tasks) {
            if (-not $seen.Add($task.TaskId)) { throw "The plan repeats task $($task.TaskId)." }
            $tags = @()
            $rest = $task.Rest
            while ($rest -cmatch '^[ \t]*(\[[^\[\]]*\])') { $tags += $Matches[1]; $rest = $rest.Substring($Matches[0].Length) }
            $context = Get-TaskTrialContext -Line $task.Plain.ToArray()
            $last = $context.Start + $context.RowCount
            $prose = @($task.Rest) + @(for ($i = 0; $i -lt $task.Plain.Count; $i++) {
                    if ($null -ne $task.Plain[$i] -and ($i -lt $context.Start -or $i -gt $last -or $context.Start -lt 0)) { $task.Plain[$i] }
                })
            [pscustomobject]@{
                TaskId = $task.TaskId; Phase = $task.Phase; PhaseHeading = $task.PhaseHeading; Checked = $task.Checked; Tags = $tags
                Text = ($task.Raw -join "`n").TrimEnd(); ProseLines = $prose; Context = $context
            }
        })
    return [pscustomobject]@{ Tasks = $read; FinalPhase = [int]($read | Measure-Object -Property Phase -Maximum).Maximum }
}

function Get-TaskTrialWriteSet {
    <#
    .SYNOPSIS
        Returns the declared writes and reads of one task as sorted repository paths.
    .DESCRIPTION
        WriteSet holds the Edit and Test paths, every other path in the task text that no Match row
        names, and the bundle copies of those paths. ReadSet holds the Match paths that are not
        written. CoreSet is WriteSet without the paths that only a Test row names, and their copies.
        Paths below the feature folder are left out.
    .PARAMETER Task
        A task of ConvertFrom-TaskTrialPlan.
    .PARAMETER FeatureFolder
        The repository-relative feature folder.
    .PARAMETER RootSurface
        The configured root-level shared surfaces, which are the only root-level files read from prose.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][pscustomobject] $Task,
        [Parameter(Mandatory = $true)][string] $FeatureFolder,
        [Parameter()][AllowEmptyCollection()][string[]] $RootSurface = @()
    )
    $feature = $FeatureFolder.TrimEnd('/') + '/'
    $keep = { param([string] $Path) -not ($Path + '/').StartsWith($feature, [System.StringComparison]::Ordinal) -and -not $Path.StartsWith($script:FeatureToken, [System.StringComparison]::Ordinal) }
    $withCopies = {
        param([string[]] $Path)
        $all = @(foreach ($item in $Path) { if (& $keep $item) { $item; Get-HarnessBundlePath -Path $item } })
        @(Get-OrdinalSortedEntry -Entry ([string[]]@($all | Where-Object { $_ })))
    }
    $line = [string[]]@($Task.ProseLines)
    $cited = @(Get-PathFromLine -Line $line -RootSurface $RootSurface | ForEach-Object { ConvertTo-TaskTrialPath -Path $_ })
    # The shared reader drops folder paths, so a token that ends in '/' is added here.
    $cited += @(foreach ($single in $line) {
            foreach ($token in @(Get-InlineCodeToken -Line $single)) {
                $path = ConvertTo-TaskTrialPath -Path $token
                if ($path -cmatch '^[^/:][^:]*/$' -and -not (Test-PlaceholderMarker -Token $path)) { $path }
            }
        })
    $match = [string[]]@($Task.Context.Match)
    $core = [string[]]@(@($Task.Context.Edit) + @($cited | Where-Object { $match -cnotcontains $_ }))
    $writes = @(& $withCopies ([string[]]@($core + @($Task.Context.Test))))
    return [pscustomobject]@{
        WriteSet = $writes
        ReadSet  = @(Get-OrdinalSortedEntry -Entry ([string[]]@($match | Where-Object { (& $keep $_) -and $writes -cnotcontains $_ })))
        CoreSet  = @(& $withCopies $core)
    }
}

function Get-TaskTrialBranchName {
    <#
    .SYNOPSIS
        Returns the trial branch name of a task.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory = $true)][string] $ItemBranch, [Parameter(Mandatory = $true)][string] $TaskId)
    return "$ItemBranch-trial-$TaskId"
}

function Format-TaskTrialSlice {
    <#
    .SYNOPSIS
        Returns the text of a trial slice or a normal slice: preamble, phase headings, and verbatim tasks.
    .PARAMETER Kind
        'trial' for one trial task, 'normal' for the tasks before or between trials.
    .PARAMETER PlanPath
        The repository-relative path of the master plan.
    .PARAMETER Task
        The tasks, in plan order.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)][ValidateSet('trial', 'normal')][string] $Kind,
        [Parameter(Mandatory = $true)][string] $PlanPath,
        [Parameter(Mandatory = $true)][pscustomobject[]] $Task
    )
    $scope = if ($Kind -ceq 'trial') {
        "- Phase 0 and the phase gates are not part of this run. The task's own check is."
    } else {
        '- Each listed task is carried out in full, including Phase 0 and phase-gate tasks. A phase gate covers all tasks of its phase in the master plan, including tasks that ran outside this slice. Each phase gate, including a concurrent one, is closed before the run ends.'
    }
    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.AddRange([string[]]@(
            "# Plan slice ($Kind): $(@($Task.TaskId) -join ', ')"
            ''
            "- This slice is an extract of the master plan ``$PlanPath``, which has passed preflight. This is an execution run, not a preflight run."
            '- Before the first task, read the master plan for its rules for every task, its definitions, and the inventory rows of the listed tasks. They apply to this run.'
            '- Stop after the tasks of this slice. Check them off in this slice. Do not edit the master plan or any acceptance criterion. Write evidence to the master plan''s feature folder in the worktree where this run works.'
            '- Final QA and the acceptance-criteria check-off belong to the master plan and are not part of this run.'
            $scope
            '- The final report carries this slice as `plan-path`, the commands with PASS or FAIL for each language, and an `AC Status Summary` that reports every criterion as unchanged.'
        ))
    $heading = $null
    foreach ($item in $Task) {
        if ($item.PhaseHeading -cne $heading) {
            $heading = $item.PhaseHeading
            $lines.AddRange([string[]]@('', $heading, ''))
        }
        $lines.Add($item.Text)
    }
    return ($lines -join "`n") + "`n"
}

function Get-TaskTrialNextStep {
    <#
    .SYNOPSIS
        Returns the ordered steps that the orchestrator performs after one command result.
    .PARAMETER Result
        parallel, routine, slice, refused, settled, or unusable (a record that Settle cannot use).
    .PARAMETER Item
        The absolute path of the item worktree.
    .PARAMETER PlanPath
        The repository-relative path of the master plan.
    .PARAMETER Task
        Objects with task_id, and with branch, slice_path, and model where the result has them.
    .PARAMETER Merged
        The task IDs that are merged already.
    .PARAMETER Merge
        The objects with task_id and branch that are to be merged, in plan order.
    .PARAMETER Fallback
        The objects with task_id, code, and branch that fall back.
    .PARAMETER MergeInProgress
        Set when MERGE_HEAD exists in the item worktree.
    .PARAMETER RoutineEnabled
        Set when the routine trial is on as well.
    #>
    [CmdletBinding()]
    [OutputType([string[]])]
    param(
        [Parameter(Mandatory = $true)][ValidateSet('parallel', 'routine', 'slice', 'refused', 'settled', 'unusable')][string] $Result,
        [Parameter()][string] $Item = '', [Parameter()][string] $PlanPath = '',
        [Parameter()][AllowEmptyCollection()][object[]] $Task = @(),
        [Parameter()][AllowEmptyCollection()][string[]] $Merged = @(),
        [Parameter()][AllowEmptyCollection()][object[]] $Merge = @(),
        [Parameter()][AllowEmptyCollection()][object[]] $Fallback = @(),
        [Parameter()][switch] $MergeInProgress, [Parameter()][switch] $RoutineEnabled
    )
    $ids = @($Task | ForEach-Object { $_.task_id }) -join ', '
    $normal = 'Include the tasks that are not done in the next normal slice, or delegate the master plan when no trial candidate is left. They run in sequence on the normal model.'
    $abort = "git -C $Item merge --abort"
    $steps = switch ($Result) {
        'refused' { "Treat the tasks $ids as normal tasks. Record the refusal code in the trial record when one exists."; $normal }
        'slice' {
            "Delegate $($Task[0].slice_path) as plan-path to the normal atomic-executor in $Item."
            "After a successful run, mark $ids as [x] in $PlanPath and commit it. After an unsuccessful run, mark only the tasks that are [x] in the slice and committed."
            'Run the next trial candidate, or delegate the master plan when none is left.'
        }
        'routine' {
            "Add a routine group for $ids to the trial record with ended_at null, and commit the record."
            if ($Task[0].branch) {
                # The task is also in a Trial A group, so its work counts only after the merge.
                "Add the complexity_assessments and model_routing_receipts entries with phase S5_atomic_execution:$ids and model $($Task[0].model)."
                "Use $($Task[0].slice_path) as plan-path and atomic-executor with model $($Task[0].model) in the trial worktree of branch $($Task[0].branch), together with the other task of its group, for the one Trial A delegation of the task. This is not a second delegation. Record it with trial both."
                'After the executor has finished, write its outcome and ended_at to the routine group. Leave fallback_code null there, because the parallel group records a fallback.'
                "Settle and the merge decide the check-off of $ids and any fallback. Mark nothing in $PlanPath before them."
            } else {
                "Add the complexity_assessments and model_routing_receipts entries with phase S5_atomic_execution:$ids."
                "Delegate $($Task[0].slice_path) as plan-path to atomic-executor with model $($Task[0].model) in $Item."
                "Write the outcome, usage, and suite times to the record. After a successful run, mark $ids as [x] in $PlanPath. After a failed run, the normal atomic-executor finishes the task, and the record counts it as a fallback with TRIAL_EXECUTOR_FAILED."
                'Set ended_at of the group and commit the record and the plan.'
            }
        }
        'parallel' {
            "Read the base commit: git -C $Item rev-parse HEAD. Write the trial record with this base, the branches $(@($Task.branch) -join ' and '), and null outcomes, and commit it before anything is created or delegated."
            "Write both branch names to task_trials.trial_branches in the item checkpoint, and the complexity_assessments and model_routing_receipts entries with the phases $(@($Task | ForEach-Object { 'S5_atomic_execution:' + $_.task_id }) -join ' and ')."
            if ($RoutineEnabled) { "For each of $ids that has recorded task_signals, run Check with -Trial routine. Use the returned model when it is accepted, and the normal model otherwise." }
            foreach ($entry in $Task) { "Create the worktree of $($entry.task_id): git -C $Item worktree add -b $($entry.branch) $Item-trial-$($entry.task_id) <base>" }
            'If a worktree cannot be created, delegate neither task, record both with TRIAL_EXECUTOR_FAILED, and complete the group as Settle describes, with no merge.'
            "Delegate both tasks at the same time, each in its own worktree with its slice ($(@($Task.slice_path) -join ' and ')) as plan-path. Each prompt has the item branch as its only branch label."
            'Wait for both executors. Write each outcome and head to the record, commit it, and run Settle with the record path. On a non-zero exit, merge nothing and let both tasks fall back.'
        }
        'unusable' {
            "Merge nothing. If git -C $Item rev-parse -q --verify MERGE_HEAD succeeds, run $abort."
            'Correct the record from the plan and the trial branches, set its open group to ended, and commit it. Set task_trials.trial_branches to [].'
            $normal
        }
        'settled' {
            if ($MergeInProgress) { "Before any other work, end the merge in progress: $abort" }
            foreach ($entry in $Merge) {
                "Merge $($entry.task_id): git -C $Item merge --no-ff --no-edit $($entry.branch)"
                "If that merge exits non-zero, run $abort only when git -C $Item rev-parse -q --verify MERGE_HEAD succeeds. Merge no further branch. $($entry.task_id) and every later task fall back with TRIAL_MERGE_CONFLICT. An earlier merge stays."
            }
            $done = @($Merged) + @($Merge | ForEach-Object { $_.task_id }) -join ', '
            if ($done) { "Mark each merged task, and no other, as [x] in the master plan: $done, unless its merge failed." }
            foreach ($entry in $Fallback) { "$($entry.task_id) falls back with $($entry.code). Its commits stay on branch $($entry.branch)." }
            'Complete the group in the record with merged, fallback_code, head, and ended_at. Commit the record and the master plan.'
            'Set task_trials.trial_branches to [] in the item checkpoint.'
            $normal
        }
    }
    return [string[]]@($steps)
}

Export-ModuleMember -Function ConvertFrom-TaskTrialPlan, Get-TaskTrialWriteSet, Format-TaskTrialSlice, Get-TaskTrialNextStep, Get-TaskTrialBranchName, ConvertTo-TaskTrialPath
