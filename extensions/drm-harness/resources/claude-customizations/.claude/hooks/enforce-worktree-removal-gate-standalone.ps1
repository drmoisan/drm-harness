<#
.SYNOPSIS
    Standalone allow branch of the Claude worktree-removal gates (issue #1298).

.DESCRIPTION
    Dot-sourced by enforce-worktree-removal-gate-planner.ps1, which both gates load.
    Get-WorktreeRemovalRecordedBranchDecision is the one call each gate makes for its recorded
    branches: it runs the planner branch and then, unless the planner allows, the standalone
    branch. The standalone branch allows the removal of the worktree of a standalone feature run
    when its own checkpoint artifacts/orchestration/orchestrator-state.json records the merged
    pull request, no epic or parallel checkpoint records the pull request or the worktree, the
    worktree is registered, unlocked, not in use, and clean, the merge commit is on
    refs/remotes/origin/main, HEAD is an ancestor of the merge commit, and the command is one
    plain git worktree remove command.

    All I/O goes through three seams: Get-StandaloneWorktreeCheckpointText (the checkpoint text),
    Invoke-StandaloneWorktreeGitExe (git), and Resolve-StandaloneWorktreeRunRecord (one run
    checkpoint query). Git starts only for a standalone checkpoint that records a merge and only
    for a plain command. No network process is started.

    The branch is a policy-level control, not a security control: a writer in the same session can
    author a checkpoint, and the git checks bound what a checkpoint can authorize.

.NOTES
    PowerShell 7+. Uses functions of hook-planner-worktree-removal.ps1,
    hook-planner-worktree-removal-parallel.ps1, and WorktreeRunResolution.psm1, which the planner
    adapter and the gates load. Mirrored byte-identically under extensions/drm-harness/resources/.
#>

try { . (Join-Path $PSScriptRoot 'hook-standalone-worktree-removal.ps1') } catch { Add-HookDependencyFailure -Name 'hook-standalone-worktree-removal.ps1' -ErrorRecord $_ }

function Get-StandaloneWorktreeCheckpointText {
    <#
    .SYNOPSIS
        Return the text of a per-feature checkpoint file, or $null when it is absent or unreadable (seam).
    .PARAMETER Path
        The checkpoint path.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)][string] $Path)

    return Get-WorktreeRunCheckpointText -Path $Path
}

function Invoke-StandaloneWorktreeGitExe {
    <#
    .SYNOPSIS
        Run git with the given arguments (seam).
    .PARAMETER GitArgs
        The git arguments, including -C <directory>.
    .OUTPUTS
        PSCustomObject with ExitCode (-1 when git cannot start) and Output (the stdout lines).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)][string[]] $GitArgs)

    try {
        $output = @(& git @GitArgs 2>$null)
        return [pscustomobject]@{ ExitCode = $LASTEXITCODE; Output = [string[]] $output }
    } catch {
        return [pscustomobject]@{ ExitCode = -1; Output = [string[]] @() }
    }
}

function Resolve-StandaloneWorktreeRunRecord {
    <#
    .SYNOPSIS
        Ask whether one kind of run checkpoint records a pull request number or a worktree path (seam).
    .PARAMETER Kind
        epic or parallel.
    .PARAMETER RecordField
        pr_number or worktree_path.
    .PARAMETER Value
        The number or path to look for.
    .PARAMETER SessionRoot
        The session root the gate derived.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][ValidateSet('epic', 'parallel')][string] $Kind,
        [Parameter(Mandatory)][ValidateSet('pr_number', 'worktree_path')][string] $RecordField,
        [Parameter(Mandatory)][string] $Value,
        [Parameter(Mandatory)][string] $SessionRoot
    )

    return Resolve-WorktreeRunTargetByRecord -Kind $Kind -RecordField $RecordField -Value $Value -SessionRoot $SessionRoot
}

function Test-StandaloneWorktreeRunRecorded {
    <#
    .SYNOPSIS
        True unless all four run-record queries report NoTarget.
    .DESCRIPTION
        A status other than NoTarget, a $null result, and a thrown query each count as recorded, so
        an unreadable or ambiguous run state refuses the removal.
    .PARAMETER PrNumber
        The recorded pull request number.
    .PARAMETER WorktreePath
        The removal target.
    .PARAMETER SessionRoot
        The session root the gate derived.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory)][int] $PrNumber, [Parameter(Mandatory)][string] $WorktreePath, [Parameter(Mandatory)][string] $SessionRoot)

    foreach ($query in @(@('pr_number', [string] $PrNumber), @('worktree_path', $WorktreePath))) {
        foreach ($kind in @('epic', 'parallel')) {
            try { $target = Resolve-StandaloneWorktreeRunRecord -Kind $kind -RecordField $query[0] -Value $query[1] -SessionRoot $SessionRoot } catch { return $true }
            if ($null -eq $target -or $target.Status -ne 'NoTarget') { return $true }
        }
    }
    return $false
}

function Add-StandaloneWorktreeFact {
    <#
    .SYNOPSIS
        Collect the one fact the pure decision reports as pending.
    .PARAMETER Pending
        Listing, RunRecord, Status, MergeAncestor, or HeadAncestor.
    .PARAMETER Facts
        The facts hashtable, updated in place.
    .PARAMETER WorktreePath
        The removal target.
    .PARAMETER SessionRoot
        The session root the gate derived.
    #>
    [CmdletBinding()]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][ValidateSet('Listing', 'RunRecord', 'Status', 'MergeAncestor', 'HeadAncestor')][string] $Pending,
        [Parameter(Mandatory)][hashtable] $Facts,
        [Parameter(Mandatory)][string] $WorktreePath,
        [Parameter(Mandatory)][string] $SessionRoot
    )

    switch ($Pending) {
        'Listing' {
            $listing = Invoke-StandaloneWorktreeGitExe -GitArgs @('-C', $SessionRoot, 'worktree', 'list', '--porcelain')
            $Facts.ListingExitCode = [int] $listing.ExitCode
            $stanzas = @(ConvertFrom-PlannerWorktreePorcelain -Text $listing.Output | Where-Object { Test-PlannerWorktreePathEqual -Left $_.Root -Right $WorktreePath })
            $Facts.Registered = $stanzas.Count -gt 0
            $Facts.IsMain = @($stanzas | Where-Object { $_.IsMain }).Count -gt 0
            $Facts.InSession = Test-PlannerWorktreePathEnclosure -Outer $WorktreePath -Inner $SessionRoot
            $Facts.Locked = @($stanzas | Where-Object { $_.Locked }).Count -gt 0
        }
        'RunRecord' { $Facts.RunRecorded = Test-StandaloneWorktreeRunRecorded -PrNumber $Facts.PrNumber -WorktreePath $WorktreePath -SessionRoot $SessionRoot }
        'Status' {
            $status = Invoke-StandaloneWorktreeGitExe -GitArgs @('-C', $WorktreePath, 'status', '--porcelain=v1', '--untracked-files=all')
            $Facts.StatusExitCode = [int] $status.ExitCode
            $Facts.StatusOutput = @($status.Output) -join "`n"
        }
        'MergeAncestor' { $Facts.MergeAncestorExitCode = [int] (Invoke-StandaloneWorktreeGitExe -GitArgs @('-C', $WorktreePath, 'merge-base', '--is-ancestor', $Facts.MergeCommitSha, 'refs/remotes/origin/main')).ExitCode }
        default { $Facts.HeadAncestorExitCode = [int] (Invoke-StandaloneWorktreeGitExe -GitArgs @('-C', $WorktreePath, 'merge-base', '--is-ancestor', 'HEAD', $Facts.MergeCommitSha)).ExitCode }
    }
}

function Get-StandaloneWorktreeRemovalTargetDecision {
    <#
    .SYNOPSIS
        Decide the standalone branch for one removal target.
    .PARAMETER WorktreePath
        The removal target.
    .PARAMETER SessionRoot
        The session root the gate derived.
    .PARAMETER CommandText
        The command text of the payload. A missing or blank text is not plain.
    .OUTPUTS
        PSCustomObject with Outcome (Allow, Refuse, or NoRecord), Code, Detail, and Suffix.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)][string] $WorktreePath, [Parameter(Mandatory)][string] $SessionRoot, [AllowNull()][AllowEmptyString()][string] $CommandText)

    $text = Get-StandaloneWorktreeCheckpointText -Path ((($WorktreePath -replace '\\', '/').TrimEnd('/')) + '/artifacts/orchestration/orchestrator-state.json')
    $facts = @{ CheckpointPresent = ($null -ne $text) }
    if ($facts.CheckpointPresent) {
        $parsed = ConvertFrom-StandaloneWorktreeCheckpointText -Text $text
        foreach ($name in @('Parsed', 'NotParallel', 'PrNumber', 'MergeCommitSha', 'TargetBranch')) { $facts[$name] = $parsed.$name }
        $facts.CommandPlain = Test-PlainWorktreeRemovalCommand -CommandText $CommandText
    }
    # Each pass either settles the decision or collects exactly one more fact.
    $decision = Get-StandaloneWorktreeRemovalDecision -Facts $facts
    while ($decision.Outcome -eq 'Pending') {
        Add-StandaloneWorktreeFact -Pending $decision.Pending -Facts $facts -WorktreePath $WorktreePath -SessionRoot $SessionRoot
        $decision = Get-StandaloneWorktreeRemovalDecision -Facts $facts
    }
    return [pscustomobject]@{ Outcome = $decision.Outcome; Code = $decision.Code; Detail = $decision.Detail; Suffix = (Get-StandaloneWorktreeDenySuffix -Decision $decision) }
}

function Get-WorktreeRemovalRecordedBranchDecision {
    <#
    .SYNOPSIS
        Decide the recorded branches of a removal gate: the planner branch, then the standalone branch.
    .DESCRIPTION
        Returns the planner decision when it allows. Otherwise the standalone decision is taken: an
        allow is returned, and a refusal or a missing record is combined with the planner result,
        with the planner suffix before the standalone suffix.
    .PARAMETER WorktreePath
        The removal target.
    .PARAMETER SessionRoot
        The session root the gate derived.
    .PARAMETER CommandText
        The command text of the payload, passed unchanged to both branches.
    .OUTPUTS
        PSCustomObject with Outcome (Allow, Refuse, or NoRecord) and Suffix.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)][string] $WorktreePath, [Parameter(Mandatory)][string] $SessionRoot, [AllowNull()][AllowEmptyString()][string] $CommandText)

    $planner = Get-PlannerWorktreeRemovalTargetDecision -WorktreePath $WorktreePath -SessionRoot $SessionRoot -CommandText $CommandText
    if ($planner.Outcome -eq 'Allow') { return $planner }
    $standalone = Get-StandaloneWorktreeRemovalTargetDecision -WorktreePath $WorktreePath -SessionRoot $SessionRoot -CommandText $CommandText
    if ($standalone.Outcome -eq 'Allow') { return $standalone }
    $outcome = if ($planner.Outcome -eq 'Refuse' -or $standalone.Outcome -eq 'Refuse') { 'Refuse' } else { 'NoRecord' }
    return [pscustomobject]@{ Outcome = $outcome; Suffix = ([string] $planner.Suffix + [string] $standalone.Suffix) }
}
