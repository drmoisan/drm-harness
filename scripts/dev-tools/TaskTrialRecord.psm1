<#
.SYNOPSIS
    Trial record functions of the task trials (issue #1337): record reader, settlement, and report.

.DESCRIPTION
    Pure functions. The record is <FEATURE>/evidence/other/task-trial.<timestamp>.json. Settlement
    decides from Git facts that the caller supplies which trial branches are merged, can be merged,
    or fall back to sequential execution. The command is scripts/dev-tools/Invoke-TaskTrial.ps1.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path -Path $PSScriptRoot -ChildPath '../../.claude/lib/blast-radius/BlastRadiusGlob.psm1') -ErrorAction Stop

$script:RecordKeys = @('schema_version', 'issue-num', 'trials', 'groups', 'refusals', 'delegations', 'suite_runs')
$script:GroupKeys = @('trial', 'base', 'started_at', 'ended_at', 'tasks')
$script:TaskKeys = @('task_id', 'branch', 'head', 'write_set', 'setup_seconds', 'outcome', 'merged', 'fallback_code')
$script:NotRecorded = 'not recorded'

function Assert-TaskTrialKey {
    <# .SYNOPSIS Throws when a parsed JSON value is not an object that has every named key. #>
    [CmdletBinding()]
    param(
        [Parameter()][AllowNull()][object] $InputObject,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]] $Name,
        [Parameter(Mandatory = $true)][string] $What
    )
    if ($InputObject -isnot [System.Management.Automation.PSCustomObject]) { throw "$What is not a JSON object." }
    $present = @($InputObject.PSObject.Properties | ForEach-Object { $_.Name })
    foreach ($key in $Name) { if ($present -cnotcontains $key) { throw "$What has no key '$key'." } }
}

function ConvertFrom-TaskTrialRecord {
    <#
    .SYNOPSIS
        Parses and checks the text of a trial record. An invalid record throws.
    .PARAMETER Text
        The JSON text.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory = $true)][AllowEmptyString()][string] $Text)
    $record = ConvertFrom-Json -InputObject $Text -NoEnumerate -DateKind String -ErrorAction Stop
    Assert-TaskTrialKey -InputObject $record -Name $script:RecordKeys -What 'The record'
    if ($record.schema_version -isnot [long] -or $record.schema_version -ne 1) { throw 'The record schema_version is not 1.' }
    foreach ($key in 'groups', 'refusals', 'delegations', 'suite_runs') {
        if ($record.$key -isnot [System.Array]) { throw "The record key '$key' is not a list." }
    }
    Assert-TaskTrialKey -InputObject $record.trials -Name @() -What 'The record key trials'
    foreach ($group in $record.groups) {
        Assert-TaskTrialKey -InputObject $group -Name $script:GroupKeys -What 'A group'
        if ($group.trial -cnotin @('parallel', 'routine') -or $group.tasks -isnot [System.Array] -or $group.tasks.Count -eq 0) { throw 'A group has an invalid trial or no task list.' }
        $parallel = $group.trial -ceq 'parallel'
        if ($parallel -and $group.base -cnotmatch '^(?:[0-9a-f]{40}|[0-9a-f]{64})$') { throw 'A parallel group has no full base commit.' }
        foreach ($task in $group.tasks) {
            Assert-TaskTrialKey -InputObject $task -Name $script:TaskKeys -What 'A group task'
            if ($task.task_id -cnotmatch '^P[0-9]+-T[0-9]+$' -or $task.write_set -isnot [System.Array]) { throw 'A group task has an invalid task_id or write_set.' }
            if ($parallel -and ($task.branch -isnot [string] -or $task.branch -cnotmatch '^[A-Za-z0-9][A-Za-z0-9._/-]*$')) { throw "The task $($task.task_id) has no valid branch." }
        }
    }
    return $record
}

function Get-TaskTrialOpenGroup {
    <#
    .SYNOPSIS
        Returns the last parallel group of a record whose ended_at is null, or throws when there is none.
    .PARAMETER Record
        The result of ConvertFrom-TaskTrialRecord.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory = $true)][pscustomobject] $Record)
    $open = @($Record.groups | Where-Object { $_.trial -ceq 'parallel' -and $null -eq $_.ended_at })
    if ($open.Count -eq 0) { throw 'The record has no open parallel group.' }
    return $open[-1]
}

function Test-TaskTrialDeclaredPath {
    <#
    .SYNOPSIS
        Returns whether a changed path is a declared write: an equal path, a path below a declared
        folder, or a glob match.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory = $true)][string] $Path, [Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]] $WriteSet)
    foreach ($entry in $WriteSet) {
        if ($Path -ceq $entry) { return $true }
        if ($entry.EndsWith('/') -and $Path.StartsWith($entry, [System.StringComparison]::Ordinal)) { return $true }
        if ($entry.Contains('*') -and (Test-GlobMatch -Pattern $entry -Candidate $Path)) { return $true }
    }
    return $false
}

function Get-TaskTrialSettlement {
    <#
    .SYNOPSIS
        Decides which tasks of the last open parallel group are merged, can be merged, or fall back.
    .DESCRIPTION
        Returns allowed, code, detail, merged (task IDs), merge (task_id and branch, in plan order),
        and fallback (task_id, code, detail, branch). Only the Git facts decide 'merged': the branch
        head is an ancestor of the item HEAD and the branch has a commit after the base.
    .PARAMETER Record
        The result of ConvertFrom-TaskTrialRecord.
    .PARAMETER Fact
        One object for each branch: Branch, Exists, IsAncestor, CommitCount, StatusText ($null when
        the branch has no usable worktree), and ChangedPath.
    .PARAMETER EvidenceRoot
        The repository-relative evidence folder, whose paths need no declaration.
    .PARAMETER Resume
        Set after an interruption: nothing is merged, and every other task falls back.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][pscustomobject] $Record,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][object[]] $Fact,
        [Parameter(Mandatory = $true)][string] $EvidenceRoot,
        [Parameter()][switch] $Resume
    )
    $result = [pscustomobject]@{ allowed = $true; code = $null; detail = ''; merged = @(); merge = @(); fallback = @() }
    try {
        $group = Get-TaskTrialOpenGroup -Record $Record
    } catch {
        $result.allowed = $false
        $result.code = 'TRIAL_INPUT_INVALID'
        $result.detail = $_.Exception.Message
        return $result
    }
    $evidence = $EvidenceRoot.TrimEnd('/') + '/'
    $byPlan = @( { [int]($_.task_id -creplace '^P([0-9]+)-T[0-9]+$', '$1') }, { [int]($_.task_id -creplace '^P[0-9]+-T', '') })
    foreach ($task in @($group.tasks | Sort-Object -Property $byPlan)) {
        $git = $Fact | Where-Object { $_.Branch -ceq $task.branch } | Select-Object -First 1
        $exists = $null -ne $git -and $git.Exists
        if ($exists -and $git.IsAncestor -and $git.CommitCount -gt 0) {
            $result.merged += $task.task_id
            continue
        }
        $code = 'TRIAL_EXECUTOR_FAILED'
        $detail = ''
        if ($Resume) {
            $code = 'TRIAL_INTERRUPTED'
            $detail = 'The run was interrupted before this branch was merged.'
        } elseif ($task.outcome -cne 'succeeded') {
            $detail = 'The recorded outcome is not succeeded.'
        } elseif (-not $exists) {
            $detail = 'The branch does not exist.'
        } elseif ($null -eq $git.StatusText) {
            $detail = 'The branch has no usable worktree, so its state is unknown.'
        } elseif ($git.StatusText.Trim()) {
            $detail = 'The trial worktree has uncommitted changes.'
        } elseif ($git.CommitCount -le 0) {
            $detail = 'The branch has no commit after the base.'
        } else {
            $declared = [string[]]@($task.write_set)
            $undeclared = @($git.ChangedPath | Where-Object { -not $_.StartsWith($evidence, [System.StringComparison]::Ordinal) -and -not (Test-TaskTrialDeclaredPath -Path $_ -WriteSet $declared) })
            if ($undeclared.Count -gt 0) {
                $code = 'TRIAL_UNDECLARED_WRITE'
                $detail = "The branch changed $($undeclared -join ', '), which the task does not declare."
            }
        }
        if ($detail) {
            $result.fallback += [pscustomobject]@{ task_id = $task.task_id; code = $code; detail = $detail; branch = $task.branch }
        } else {
            $result.merge += [pscustomobject]@{ task_id = $task.task_id; branch = $task.branch }
        }
    }
    return $result
}

function Get-TaskTrialField {
    <# .SYNOPSIS Returns a field of a record entry, or $null when the entry has no such key. #>
    [CmdletBinding()]
    [OutputType([object])]
    param([Parameter(Mandatory = $true)][AllowNull()][object] $InputObject, [Parameter(Mandatory = $true)][string] $Name)
    if ($InputObject -isnot [System.Management.Automation.PSCustomObject]) { return $null }
    return ($InputObject.PSObject.Properties | Where-Object { $_.Name -ceq $Name } | ForEach-Object { $_.Value })
}

function Format-TaskTrialCell {
    <# .SYNOPSIS Returns a table cell: 'not recorded' for a missing value, otherwise culture-independent text. #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter()][AllowNull()][object] $Value)
    if ($null -eq $Value -or ($Value -is [string] -and -not $Value.Trim())) { return $script:NotRecorded }
    if ($Value -is [double] -or $Value -is [decimal]) { $Value = [math]::Round([double]$Value, 1) }
    return [string]::Format([System.Globalization.CultureInfo]::InvariantCulture, '{0}', $Value).Replace('|', '\|').Replace("`n", ' ')
}

function Get-TaskTrialTotal {
    <# .SYNOPSIS Returns the sum of a field, or $null when there is no entry or an entry has no number for it. #>
    [CmdletBinding()]
    [OutputType([double])]
    param([Parameter(Mandatory = $true)][AllowEmptyCollection()][object[]] $Entry, [Parameter(Mandatory = $true)][string] $Name)
    if ($Entry.Count -eq 0) { return $null }
    $sum = [double]0
    foreach ($item in $Entry) {
        $value = Get-TaskTrialField -InputObject $item -Name $Name
        if ($value -isnot [long] -and $value -isnot [double]) { return $null }
        $sum += [double]$value
    }
    return $sum
}

function Get-TaskTrialElapsed {
    <# .SYNOPSIS Returns the seconds between the start and the end of a group, or $null when one is missing or invalid. #>
    [CmdletBinding()]
    [OutputType([double])]
    param([Parameter(Mandatory = $true)][pscustomobject] $Group)
    $culture = [System.Globalization.CultureInfo]::InvariantCulture
    $instant = @(foreach ($value in $Group.started_at, $Group.ended_at) {
            $parsed = [System.DateTimeOffset]::MinValue
            if ($value -is [string] -and [System.DateTimeOffset]::TryParse($value, $culture, [System.Globalization.DateTimeStyles]::AssumeUniversal, [ref]$parsed)) { $parsed }
        })
    if ($instant.Count -ne 2) { return $null }
    return ($instant[1] - $instant[0]).TotalSeconds
}

function Get-TaskTrialGroupDelegation {
    <# .SYNOPSIS Returns the trial delegations of a group, or nothing when a task of the group has none. #>
    [CmdletBinding()]
    [OutputType([object[]])]
    param([Parameter(Mandatory = $true)][pscustomobject] $Record, [Parameter(Mandatory = $true)][pscustomobject] $Group)
    $ids = @($Group.tasks | ForEach-Object { $_.task_id })
    $own = @($Record.delegations | Where-Object {
            $named = @(Get-TaskTrialField -InputObject $_ -Name 'task_ids')
            (Get-TaskTrialField -InputObject $_ -Name 'trial') -cin @($Group.trial, 'both') -and @($named | Where-Object { $ids -cnotcontains $_ }).Count -eq 0
        })
    $covered = @($own | ForEach-Object { Get-TaskTrialField -InputObject $_ -Name 'task_ids' })
    if (@($ids | Where-Object { $covered -cnotcontains $_ }).Count -eq 0) { $own }
}

function Format-TaskTrialReport {
    <#
    .SYNOPSIS
        Returns the lines of the Markdown report of one trial record.
    .DESCRIPTION
        The six sections follow the spec: result, time, usage, conflicts and fallbacks, rework, and
        limits. A missing figure, and a total that includes one, is 'not recorded', never 0.
    .PARAMETER Record
        The result of ConvertFrom-TaskTrialRecord.
    .PARAMETER StageTiming
        The result of Get-StageTimingSummary for the feature folder.
    .PARAMETER FindingSet
        The result of Get-ReviewFindingSet for the feature folder.
    #>
    [CmdletBinding()]
    [OutputType([string[]])]
    param(
        [Parameter(Mandatory = $true)][pscustomobject] $Record,
        [Parameter(Mandatory = $true)][pscustomobject] $StageTiming,
        [Parameter(Mandatory = $true)][pscustomobject] $FindingSet
    )
    $lines = [System.Collections.Generic.List[string]]::new()
    $row = { param([object[]] $Cell) $lines.Add('| ' + (@($Cell | ForEach-Object { Format-TaskTrialCell -Value $_ }) -join ' | ') + ' |') }
    $table = { param([string[]] $Name) $lines.Add('| ' + ($Name -join ' | ') + ' |'); $lines.Add('|' + ('---|' * $Name.Count)) }
    $section = { param([string] $Title) $lines.AddRange([string[]]@('', "## $Title", '')) }
    $field = { param([object] $Entry, [string[]] $Name) foreach ($key in $Name) { , (Get-TaskTrialField -InputObject $Entry -Name $key) } }
    $idsOf = { param([object] $Entry, [string] $Separator) @(Get-TaskTrialField -InputObject $Entry -Name 'task_ids') -join $Separator }
    $groups = @($Record.groups)
    $issue = [string]$Record.'issue-num'

    $lines.Add("# Task trial report: issue #$issue")
    & $section '1. Result'
    & $table @('Trial', 'Enabled', 'Tasks run in the trial')
    foreach ($trial in @(@('parallel', 'parallel_tasks'), @('routine', 'routine_model'))) {
        $ran = @($groups | Where-Object { $_.trial -ceq $trial[0] } | ForEach-Object { $_.tasks } | ForEach-Object { $_.task_id })
        $flag = Get-TaskTrialField -InputObject $Record.trials -Name $trial[1]
        & $row @($trial[0], $(if ($flag -is [bool] -and $flag) { 'yes' } else { 'no' }), $(if ($ran.Count -gt 0) { $ran -join ', ' } else { 'none' }))
    }
    $lines.Add('')
    if ($Record.refusals.Count -eq 0) {
        $lines.Add('Refusals: none.')
    } else {
        & $table @('Refusal code', 'Count', 'Tasks')
        foreach ($code in @($Record.refusals | Group-Object -Property { [string](Get-TaskTrialField -InputObject $_ -Name 'code') } | Sort-Object -Property Name)) {
            & $row @($code.Name, $code.Count, (@($code.Group | ForEach-Object { & $idsOf $_ '+' }) -join ', '))
        }
    }

    & $section '2. Time'
    & $table @('Figure', 'Seconds')
    $stage = @($StageTiming.Issues | Where-Object { $_.Issue -ceq $issue -and $_.Stage -ceq 'S5_atomic_execution' })
    # An open attempt is a missing figure, so the total is not recorded either.
    & $row @('S5, from the stage timing evidence', $(if ($stage.Count -eq 1 -and $stage[0].OpenCount -eq 0) { $stage[0].TotalSeconds } else { $null }))
    for ($i = 0; $i -lt $groups.Count; $i++) {
        $name = "Group $($i + 1), $($groups[$i].trial), $(@($groups[$i].tasks | ForEach-Object { $_.task_id }) -join ' and ')"
        & $row @("${name}: elapsed", (Get-TaskTrialElapsed -Group $groups[$i]))
        & $row @("${name}: sum of executor times", (Get-TaskTrialTotal -Entry @(Get-TaskTrialGroupDelegation -Record $Record -Group $groups[$i]) -Name 'duration_seconds'))
        & $row @("${name}: worktree setup", (Get-TaskTrialTotal -Entry @($groups[$i].tasks) -Name 'setup_seconds'))
    }
    & $row @('Queue time of all suite runs', (Get-TaskTrialTotal -Entry @($Record.suite_runs) -Name 'queue_seconds'))
    & $row @('Run time of all suite runs', (Get-TaskTrialTotal -Entry @($Record.suite_runs) -Name 'run_seconds'))
    if ($Record.suite_runs.Count -gt 0) {
        $lines.Add('')
        & $table @('Task or phase', 'Suite', 'Queue seconds', 'Run seconds')
        foreach ($run in $Record.suite_runs) {
            $owner = @(& $field $run @('task_id', 'phase') | Where-Object { $null -ne $_ }) | Select-Object -First 1
            & $row (@(, $owner) + @(& $field $run @('suite', 'queue_seconds', 'run_seconds')))
        }
    }

    & $section '3. Usage'
    if ($Record.delegations.Count -eq 0) {
        $lines.Add("Delegations: $($script:NotRecorded).")
    } else {
        & $table @('Tasks', 'Trial', 'Model', 'Band', 'Tokens', 'Tool calls', 'Duration seconds')
        foreach ($item in $Record.delegations) { & $row (@(& $idsOf $item ', ') + @(& $field $item @('trial', 'model', 'band', 'tokens', 'tool_calls', 'duration_seconds'))) }
    }

    & $section '4. Conflicts and fallbacks'
    $fallback = @($groups | ForEach-Object { $_.tasks } | Where-Object { $null -ne $_.fallback_code })
    if ($fallback.Count -eq 0) {
        $lines.Add('None.')
    } else {
        & $table @('Task', 'Code', 'Branch', 'Head')
        foreach ($task in $fallback) { & $row @($task.task_id, $task.fallback_code, $task.branch, $task.head) }
    }

    & $section '5. Rework'
    $again = @($fallback | ForEach-Object { $_.task_id } | Select-Object -Unique)
    $lines.Add("- Tasks completed in sequence after a fallback: $(if ($again.Count -gt 0) { $again -join ', ' } else { 'none' }).")
    # A run without a remediation-inputs file may not have been reviewed yet, so no count is stated.
    if ($FindingSet.FilesRead -eq 0) {
        $lines.Add("- Blocking review findings of the run: $($script:NotRecorded). The feature folder has no remediation-inputs file.")
    } else {
        $lines.Add("- Blocking review findings of the run: $(@($FindingSet.Findings).Count), from $($FindingSet.FilesRead) remediation-inputs file(s).")
        foreach ($finding in $FindingSet.Findings) { $lines.Add("  - $($finding.Title) (cause: $($finding.Cause))") }
    }

    & $section '6. Limits'
    $lines.AddRange([string[]]@(
            '- The machine lock can remove the gain of parallel tasks, because all executors use the same test launcher. Queue time is therefore shown separately.'
            '- The report does not prove cause. Trial and non-trial tasks differ in size and content, and blocking findings are counted for the run, not for each task.'
            '- One run is a small sample. Few tasks may qualify, because tasks that touch shared surfaces, generated files, or manifests are refused.'
        ))
    return $lines.ToArray()
}

Export-ModuleMember -Function ConvertFrom-TaskTrialRecord, Get-TaskTrialOpenGroup, Get-TaskTrialSettlement, Format-TaskTrialReport
