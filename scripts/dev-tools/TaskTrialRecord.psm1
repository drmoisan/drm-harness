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

Export-ModuleMember -Function ConvertFrom-TaskTrialRecord, Get-TaskTrialOpenGroup, Get-TaskTrialSettlement
