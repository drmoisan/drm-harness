<#
.SYNOPSIS
    Parallel planning-worktree records and the plain-command check of the Claude removal gates (issue #1298).

.DESCRIPTION
    Pure helpers dot-sourced by enforce-worktree-removal-gate-planner.ps1. They parse
    planner_worktrees[] of artifacts/orchestration/parallel-planner-state.json, validate the
    optional item_branch of a record, derive the U6 in-use fact from a parallel-orchestrator
    checkpoint, and decide whether a command text is one plain git worktree remove command.

    The file holds only function definitions. It reads no file, starts no process, and changes
    no session state.

    The branch these helpers serve is a policy-level control, not a security control: a writer in
    the same session can author a record, and the git checks bound what a record can authorize.

.NOTES
    PowerShell 7+. Calls ConvertFrom-PlannerWorktreeJson and Test-PlannerWorktreeRelativePathSafe
    (hook-planner-worktree-removal.ps1) and Test-WorktreeRunRecordedPathMatchesTarget
    (WorktreeRunRecordPath.psm1), which the adapter and the gates load first. Claude only: the
    Codex gate reads no parallel planner record.
#>

function Test-ParallelPlannerWorktreeItemBranch {
    <#
    .SYNOPSIS
        Report whether a recorded item_branch is a branch name the gate may put in a ref.
    .DESCRIPTION
        True only for a string that starts with a letter or digit, holds only letters, digits,
        '.', '_', '/', and '-', contains no '..', '//', or '@{', and does not end with '/',
        '.', or '.lock'. Matching is case-sensitive and covers the whole string.
    .PARAMETER Value
        The recorded value; any non-string value returns $false.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] $Value)

    if ($Value -isnot [string] -or $Value -cnotmatch '\A[A-Za-z0-9][A-Za-z0-9._/-]*\z') { return $false }
    foreach ($part in @('..', '//', '@{')) {
        if ($Value.Contains($part)) { return $false }
    }
    foreach ($ending in @('/', '.', '.lock')) {
        if ($Value.EndsWith($ending, [System.StringComparison]::Ordinal)) { return $false }
    }
    return $true
}

function Get-ParallelPlannerWorktreeCandidateRecord {
    <#
    .SYNOPSIS
        Parse parallel-planner checkpoint text tolerantly and return its candidate records.
    .DESCRIPTION
        A candidate is an object entry of planner_worktrees that is either a named record (branch
        is a non-empty string) or a detached record (branch is JSON null and path is a safe
        relative path). Every other entry, and text without a planner_worktrees list, yields
        nothing.
    .PARAMETER Text
        The checkpoint text, or $null when no checkpoint was read.
    .OUTPUTS
        PSCustomObject with Branch ($null when detached), Record, Detached, IntegrationBranch (the
        valid item_branch, or ''), ItemBranchValid ($false only for a present, invalid
        item_branch), and Source ('parallel').
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([AllowNull()][AllowEmptyString()][string] $Text)

    $state = ConvertFrom-PlannerWorktreeJson -Text $Text
    if ($state -isnot [pscustomobject] -or @($state.PSObject.Properties.Name) -cnotcontains 'planner_worktrees') { return }
    if ($state.planner_worktrees -isnot [array]) { return }
    # Keep each named entry and each detached entry that carries a safe path; every other entry is inert.
    foreach ($record in $state.planner_worktrees) {
        if ($record -isnot [pscustomobject]) { continue }
        $names = @($record.PSObject.Properties.Name)
        if ($names -cnotcontains 'branch') { continue }
        $detached = $null -eq $record.branch
        if ($detached) {
            if ($names -cnotcontains 'path' -or -not (Test-PlannerWorktreeRelativePathSafe -Path $record.path)) { continue }
        } elseif ($record.branch -isnot [string] -or $record.branch.Length -eq 0) {
            continue
        }
        $hasItemBranch = $names -ccontains 'item_branch'
        $itemBranchUsable = $hasItemBranch -and (Test-ParallelPlannerWorktreeItemBranch -Value $record.item_branch)
        [pscustomobject]@{
            Branch            = $record.branch
            Record            = $record
            Detached          = $detached
            IntegrationBranch = if ($itemBranchUsable) { $record.item_branch } else { '' }
            ItemBranchValid   = (-not $hasItemBranch) -or $itemBranchUsable
            Source            = 'parallel'
        }
    }
}

function Get-PlannerWorktreeParallelItemFact {
    <#
    .SYNOPSIS
        U6: report whether a parallel-orchestrator checkpoint records the worktree on an unfinished item.
    .DESCRIPTION
        Only a checkpoint object whose route_id is exactly parallel counts. An item is unfinished
        unless its merge_status is merged or worktree_removed, or its state is withdrawn; all
        comparisons are ordinal. An unfinished item records the worktree when its worktree_path
        names the target, or when its branch_name equals the branch of a named record. An
        unparseable checkpoint contributes $false, as it does for U5.
    .PARAMETER Checkpoint
        The parsed checkpoint, or $null.
    .PARAMETER Branch
        The matched record's branch; blank for a detached record, which no branch_name matches.
    .PARAMETER TargetPath
        The removal target.
    .PARAMETER BaseRoot
        The roots a relative worktree_path is joined to: the main checkout root and the root that
        holds the checkpoint.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [AllowNull()] $Checkpoint,
        [AllowNull()][AllowEmptyString()][string] $Branch,
        [AllowNull()][AllowEmptyString()][string] $TargetPath,
        [AllowNull()][AllowEmptyCollection()][string[]] $BaseRoot = @()
    )

    if ($Checkpoint -isnot [pscustomobject]) { return $false }
    $names = @($Checkpoint.PSObject.Properties.Name)
    if ($names -cnotcontains 'route_id' -or $Checkpoint.route_id -isnot [string] -or $Checkpoint.route_id -cne 'parallel' -or $names -cnotcontains 'items') { return $false }
    # The first unfinished item that records the worktree settles the fact.
    foreach ($item in @($Checkpoint.items)) {
        if ($item -isnot [pscustomobject]) { continue }
        $itemNames = @($item.PSObject.Properties.Name)
        if ($itemNames -ccontains 'merge_status' -and $item.merge_status -is [string] -and @('merged', 'worktree_removed') -ccontains $item.merge_status) { continue }
        if ($itemNames -ccontains 'state' -and $item.state -is [string] -and $item.state -ceq 'withdrawn') { continue }
        if (-not [string]::IsNullOrWhiteSpace($Branch) -and $itemNames -ccontains 'branch_name' -and $item.branch_name -is [string] -and $item.branch_name -ceq $Branch) { return $true }
        if ($itemNames -ccontains 'worktree_path' -and $item.worktree_path -is [string] -and
            (Test-WorktreeRunRecordedPathMatchesTarget -RecordedPath $item.worktree_path -TargetPath $TargetPath -BaseRoot $BaseRoot)) { return $true }
    }
    return $false
}

function Test-PlainWorktreeRemovalCommand {
    <#
    .SYNOPSIS
        Report whether a command text is exactly one plain git worktree remove command.
    .DESCRIPTION
        The accepted form is git, then any number of '-C <arg>' and '-c core.longpaths=true'
        options in any order, then 'worktree remove <arg>', with nothing before, after, or
        between them except spaces and tabs. <arg> is a double-quoted string without a double
        quote, '$', backtick, or line break; a single-quoted string without a single quote or
        line break; or an unquoted word without whitespace or a shell metacharacter. Its value is
        not empty and does not start with '-'. Matching is case-sensitive and covers the whole
        text, so a force flag, a second operand, a chained command, or a trailing line break is
        not plain. $null and blank text are not plain.
    .PARAMETER CommandText
        The command text of the payload, unmodified.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()][AllowEmptyString()][string] $CommandText)

    if ([string]::IsNullOrWhiteSpace($CommandText)) { return $false }
    $doubleQuoted = '"(?!-)[^"$`\r\n]+"'
    $singleQuoted = "'(?!-)[^'\r\n]+'"
    $word = '(?!-)[^\s"''$`\\;&|<>(){}\[\]*?~]+'
    $argument = "(?:$doubleQuoted|$singleQuoted|$word)"
    return $CommandText -cmatch "\Agit(?:[ \t]+(?:-C[ \t]+$argument|-c[ \t]+core\.longpaths=true))*[ \t]+worktree[ \t]+remove[ \t]+$argument\z"
}
