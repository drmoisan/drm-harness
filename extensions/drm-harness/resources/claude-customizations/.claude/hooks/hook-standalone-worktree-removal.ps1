<#
.SYNOPSIS
    Pure decision logic of the standalone allow branch of the Claude worktree-removal gates (issue #1298).

.DESCRIPTION
    Dot-sourced by enforce-worktree-removal-gate-standalone.ps1. Decides whether the worktree of a
    standalone feature run (neither an epic child nor a parallel item) may be removed after its
    pull request merged. The per-feature checkpoint beneath the target supplies the recorded pull
    request and merge commit; git facts prove that the worktree is clean, that the merge commit is
    on origin/main, and that the worktree's HEAD is part of that merge.

    The file holds only function definitions. It reads no file, starts no process, and changes no
    session state.

    The branch is a policy-level control, not a security control: a writer in the same session can
    author a checkpoint, and the git checks bound what a checkpoint can authorize.

.NOTES
    PowerShell 7+. Calls ConvertFrom-PlannerWorktreeJson (hook-planner-worktree-removal.ps1), which
    the planner adapter loads first. Claude only: Codex has no standalone branch.
#>

function Test-StandaloneWorktreeObjectId {
    <#
    .SYNOPSIS
        True when a value is a full lowercase hexadecimal object id of 40 or 64 characters.
    .DESCRIPTION
        Keeps the result of Test-EpicMergeGateGreenCiObjectId for every input, which a parity test
        proves. Like that predicate it accepts one trailing line feed; the removal decision
        rejects such a value by its length.
    .PARAMETER Value
        The candidate value; any non-string value returns $false.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] $Value)

    return ($Value -is [string]) -and ($Value -cmatch '^[0-9a-f]{40}([0-9a-f]{24})?$')
}

function Test-StandaloneWorktreeNotParallel {
    <#
    .SYNOPSIS
        True when a parsed per-feature checkpoint carries no epic or parallel marker.
    .DESCRIPTION
        Keeps the result of Test-EpicMergeGateGreenCiNotParallel for every input: epic_mode and
        parallel_mode must each be absent, JSON null, or JSON false, and parallel_slug must be
        absent or blank. Any other value, for example the string "false", counts as a marker.
    .PARAMETER Checkpoint
        The parsed checkpoint object.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory)] $Checkpoint)

    $names = @($Checkpoint.PSObject.Properties.Name)
    foreach ($marker in @('epic_mode', 'parallel_mode')) {
        if ($names -ccontains $marker -and $null -ne $Checkpoint.$marker -and
            -not (($Checkpoint.$marker -is [bool]) -and -not $Checkpoint.$marker)) {
            return $false
        }
    }
    return -not ($names -ccontains 'parallel_slug' -and -not [string]::IsNullOrWhiteSpace([string] $Checkpoint.parallel_slug))
}

function ConvertFrom-StandaloneWorktreeCheckpointText {
    <#
    .SYNOPSIS
        Parse per-feature checkpoint text into the facts of the standalone decision.
    .PARAMETER Text
        The checkpoint text.
    .OUTPUTS
        PSCustomObject with Parsed (the text is a JSON object), NotParallel, PrNumber (an int, or
        $null when pr_gate.pr_number is not a JSON integer), MergeCommitSha, and TargetBranch
        (each $null when it is absent or not a string).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([AllowNull()][AllowEmptyString()][string] $Text)

    $facts = [pscustomobject]@{ Parsed = $false; NotParallel = $false; PrNumber = $null; MergeCommitSha = $null; TargetBranch = $null }
    $state = ConvertFrom-PlannerWorktreeJson -Text $Text
    # A wrapped array also matches [pscustomobject], and member access would then read its elements.
    if ($state -is [array] -or $state -isnot [pscustomobject]) { return $facts }
    $facts.Parsed = $true
    $facts.NotParallel = Test-StandaloneWorktreeNotParallel -Checkpoint $state
    if ($state.pr_gate -isnot [array] -and $state.pr_gate -is [pscustomobject]) {
        $number = $state.pr_gate.pr_number
        if (($number -is [int] -or $number -is [long]) -and $number -ge [int]::MinValue -and $number -le [int]::MaxValue) { $facts.PrNumber = [int] $number }
    }
    if ($state.pr_merge -isnot [array] -and $state.pr_merge -is [pscustomobject]) {
        if ($state.pr_merge.merge_commit_sha -is [string]) { $facts.MergeCommitSha = $state.pr_merge.merge_commit_sha }
        if ($state.pr_merge.target_branch -is [string]) { $facts.TargetBranch = $state.pr_merge.target_branch }
    }
    return $facts
}

function Test-RemovalGateJsonObject {
    <#
    .SYNOPSIS
        True when checkpoint text parses as a JSON object.
    .DESCRIPTION
        Null, blank, truncated, and invalid text, an array, a scalar, and JSON null are not objects.
    .PARAMETER Text
        The checkpoint text, or $null.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] $Text)

    $value = ConvertFrom-PlannerWorktreeJson -Text $Text
    # The base object is tested, because -is [pscustomobject] also holds for a wrapped scalar or array.
    return ($null -ne $value -and $value.PSObject.BaseObject -is [System.Management.Automation.PSCustomObject])
}

function Get-RemovalGateNestedRoot {
    <#
    .SYNOPSIS
        Return the roots of registered worktrees that lie inside a removal target.
    .DESCRIPTION
        Reads every worktree line of the porcelain listing, including bare, locked, and prunable
        entries. The target itself is not returned. git worktree remove deletes the directory of an
        ignored inner worktree without a check, so the gates refuse a target for which this function
        returns a root.
    .PARAMETER Listing
        The text or lines of git worktree list --porcelain.
    .PARAMETER WorktreePath
        The removal target.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()][AllowEmptyCollection()][AllowEmptyString()][string[]] $Listing, [Parameter(Mandatory)][string] $WorktreePath)

    foreach ($line in ((@($Listing) -join "`n") -split '\r?\n')) {
        if (-not $line.StartsWith('worktree ', [StringComparison]::Ordinal)) { continue }
        $root = $line.Substring(9)
        if ((Test-PlannerWorktreePathEnclosure -Outer $WorktreePath -Inner $root) -and -not (Test-PlannerWorktreePathEqual -Left $WorktreePath -Right $root)) { $root }
    }
}

function Get-StandaloneWorktreeRemovalDecision {
    <#
    .SYNOPSIS
        Decide the standalone branch for one removal target from already-collected facts.
    .DESCRIPTION
        Evaluates the steps in their fixed order and returns the first outcome that applies. A git
        or run-record fact that is still $null yields Pending naming it, so the adapter collects
        each fact only when the decision needs it. An absent CommandPlain fact counts as not plain.
    .PARAMETER Facts
        Hashtable or object with CheckpointPresent, Parsed, NotParallel, CommandPlain, PrNumber,
        MergeCommitSha, TargetBranch, ListingExitCode, Registered, IsMain, InSession, NestedRoot,
        Locked, RunRecorded, RunRecordDetail, StatusExitCode, StatusOutput, MergeAncestorExitCode,
        and HeadAncestorExitCode. NestedRoot is a registered worktree inside the target, and
        RunRecordDetail states why the run checkpoints could not be evaluated; both are empty otherwise.
    .OUTPUTS
        PSCustomObject with Outcome (Allow, Refuse, NoRecord, or Pending), Code, Detail, and
        Pending (Listing, RunRecord, Status, MergeAncestor, or HeadAncestor).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] $Facts)

    $result = [pscustomobject]@{ Outcome = 'Refuse'; Code = ''; Detail = ''; Pending = '' }
    if (-not $Facts.CheckpointPresent) { $result.Outcome = 'NoRecord'; return $result }
    if (-not $Facts.Parsed) {
        $result.Code = 'CHECKPOINT_INVALID'; $result.Detail = 'the per-feature checkpoint of the worktree is not a JSON object'; return $result
    }
    if (-not $Facts.NotParallel) { $result.Outcome = 'NoRecord'; return $result }
    if (-not $Facts.CommandPlain) {
        $result.Code = 'COMMAND_NOT_PLAIN'; $result.Detail = 'the worktree is removed only by a plain git worktree remove command'; return $result
    }
    if ($Facts.PrNumber -isnot [int] -or $Facts.PrNumber -le 0) {
        $result.Code = 'PR_NUMBER_INVALID'; $result.Detail = 'the checkpoint records no pull request number above 0 in pr_gate.pr_number'; return $result
    }
    $sha = $Facts.MergeCommitSha
    if (-not (Test-StandaloneWorktreeObjectId -Value $sha) -or @(40, 64) -notcontains $sha.Length -or $Facts.TargetBranch -cne 'main') {
        $result.Code = 'NOT_MERGED'; $result.Detail = 'the checkpoint records no pr_merge with a full merge_commit_sha and target_branch main'; return $result
    }

    if ($null -eq $Facts.ListingExitCode) { $result.Outcome = 'Pending'; $result.Pending = 'Listing'; return $result }
    if ($Facts.ListingExitCode -ne 0) { $result.Code = 'GIT_FAILED'; $result.Detail = "git worktree list exited $($Facts.ListingExitCode)"; return $result }
    if (-not $Facts.Registered) { $result.Code = 'NOT_REGISTERED'; $result.Detail = 'the target is not a registered worktree of this repository'; return $result }
    if ($Facts.IsMain -or $Facts.InSession) {
        $result.Code = 'IN_USE'; $result.Detail = 'the target is the main checkout, or is or encloses the session root'; return $result
    }
    if ($Facts.NestedRoot) { $result.Code = 'IN_USE'; $result.Detail = "the worktree contains the registered worktree '$($Facts.NestedRoot)'"; return $result }
    if ($Facts.Locked) { $result.Code = 'LOCKED'; $result.Detail = 'the worktree is locked'; return $result }

    if ($null -eq $Facts.RunRecorded) { $result.Outcome = 'Pending'; $result.Pending = 'RunRecord'; return $result }
    if ($Facts.RunRecorded) {
        $result.Code = 'RUN_RECORDED'; $result.Detail = "an epic or parallel checkpoint records pull request $($Facts.PrNumber) or the worktree, or could not be resolved"; return $result
    }
    if ($Facts.RunRecordDetail) { $result.Code = 'RUN_RECORDED'; $result.Detail = $Facts.RunRecordDetail; return $result }

    if ($null -eq $Facts.StatusExitCode) { $result.Outcome = 'Pending'; $result.Pending = 'Status'; return $result }
    if ($Facts.StatusExitCode -ne 0) { $result.Code = 'GIT_FAILED'; $result.Detail = "git status exited $($Facts.StatusExitCode)"; return $result }
    if (-not [string]::IsNullOrEmpty([string] $Facts.StatusOutput)) {
        $result.Code = 'DIRTY'; $result.Detail = 'the worktree has uncommitted or untracked changes'; return $result
    }

    if ($null -eq $Facts.MergeAncestorExitCode) { $result.Outcome = 'Pending'; $result.Pending = 'MergeAncestor'; return $result }
    if ($Facts.MergeAncestorExitCode -eq 1) { $result.Code = 'MERGE_NOT_ON_MAIN'; $result.Detail = 'the recorded merge commit is not an ancestor of refs/remotes/origin/main'; return $result }
    if ($Facts.MergeAncestorExitCode -ne 0) { $result.Code = 'GIT_FAILED'; $result.Detail = "git merge-base --is-ancestor for the merge commit exited $($Facts.MergeAncestorExitCode)"; return $result }

    if ($null -eq $Facts.HeadAncestorExitCode) { $result.Outcome = 'Pending'; $result.Pending = 'HeadAncestor'; return $result }
    if ($Facts.HeadAncestorExitCode -eq 1) { $result.Code = 'HEAD_AFTER_MERGE'; $result.Detail = 'the worktree HEAD is not an ancestor of the recorded merge commit'; return $result }
    if ($Facts.HeadAncestorExitCode -ne 0) { $result.Code = 'GIT_FAILED'; $result.Detail = "git merge-base --is-ancestor for HEAD exited $($Facts.HeadAncestorExitCode)"; return $result }
    $result.Outcome = 'Allow'
    return $result
}

function Format-StandaloneWorktreeRefusalSentence {
    <#
    .SYNOPSIS
        Return the refusal sentence appended to a gate's final deny text.
    .PARAMETER Code
        The refusal code suffix (for example DIRTY).
    .PARAMETER Detail
        The refusal detail, without a closing period.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)][string] $Code, [Parameter(Mandatory)][string] $Detail)

    return "Standalone worktree: STANDALONE_WORKTREE_${Code}: $Detail."
}

function Get-StandaloneWorktreeDenySuffix {
    <#
    .SYNOPSIS
        Return ' ' plus the refusal sentence for a Refuse outcome, or '' for any other outcome.
    .PARAMETER Decision
        The standalone decision, or $null.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] $Decision)

    if ($null -eq $Decision -or $Decision.Outcome -ne 'Refuse') { return '' }
    return ' ' + (Format-StandaloneWorktreeRefusalSentence -Code $Decision.Code -Detail $Decision.Detail)
}
