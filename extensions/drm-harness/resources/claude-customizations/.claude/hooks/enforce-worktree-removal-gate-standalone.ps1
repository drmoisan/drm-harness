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
    plain git worktree remove command. It refuses a target that contains another registered
    worktree, and a target for which a run checkpoint exists that cannot be read as a JSON object.

    All I/O goes through five seams: Get-StandaloneWorktreeCheckpointText (the checkpoint text),
    Invoke-StandaloneWorktreeGitExe (git), Resolve-StandaloneWorktreeRunRecord (one run
    checkpoint query), Get-RemovalGateLiveRoot (the live worktree roots), and
    Get-RemovalGateStateRead (the presence and text of one state file). The planner adapter uses
    the last two through Get-RemovalGateStateDefect for a parallel record. Git starts only for a
    standalone checkpoint that records a merge and only for a plain command. No network process
    is started.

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
        an ambiguous run state refuses the removal. The queries treat a checkpoint they cannot read
        or parse as one without a record; Get-RemovalGateStateDefect covers that case.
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

function Get-RemovalGateStatePresence {
    <#
    .SYNOPSIS
        Report whether a state file is Absent, Present, or Unknown.
    .DESCRIPTION
        Only a missing file or directory is Absent. Any other failure, such as a denied or invalid
        path, is Unknown, which the callers treat as a refusal.
    .PARAMETER Path
        The absolute path of the state file.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)][string] $Path)

    try { $null = [System.IO.File]::GetAttributes($Path); return 'Present' }
    catch [System.IO.FileNotFoundException], [System.IO.DirectoryNotFoundException] { return 'Absent' }
    catch { return 'Unknown' }
}

function Get-RemovalGateStateRead {
    <#
    .SYNOPSIS
        Return the presence and the text of one state file (seam).
    .PARAMETER Path
        The absolute path of the state file.
    .OUTPUTS
        PSCustomObject with Presence and Text. Text is $null unless the file is present and readable.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)][string] $Path)

    $presence = Get-RemovalGateStatePresence -Path $Path
    $text = if ($presence -eq 'Present') { Get-WorktreeRunCheckpointText -Path $Path } else { $null }
    return [pscustomobject]@{ Presence = $presence; Text = $text }
}

function Get-RemovalGateLiveRoot {
    <#
    .SYNOPSIS
        Return each live worktree root that the record queries examine (seam).
    .PARAMETER SessionRoot
        The session root the gate derived.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)][string] $SessionRoot)

    # The module returns its roots as one array object; the assignment unwraps it.
    $roots = Get-WorktreeItemLiveRoot -SessionRoot $SessionRoot
    foreach ($root in @($roots)) { $root }
}

function Get-RemovalGateStateDefect {
    <#
    .SYNOPSIS
        Return why the state files of this repository cannot be evaluated, or $null when they can.
    .DESCRIPTION
        Below each live root a state file must be absent or hold a JSON object. Below a listed root
        that is not live the record queries read nothing, so a file that is not absent is a defect
        whatever it holds. A live-root listing that fails or is empty is a defect.
    .PARAMETER Listing
        The text or lines of git worktree list --porcelain.
    .PARAMETER SessionRoot
        The session root the gate derived.
    .PARAMETER RelativePath
        The repository-relative state files to examine below every root.
    .PARAMETER AdditionalPath
        One further absolute checkpoint path below artifacts/orchestration of a single worktree.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [AllowNull()][AllowEmptyCollection()][AllowEmptyString()][string[]] $Listing,
        [Parameter(Mandatory)][string] $SessionRoot,
        [Parameter(Mandatory)][string[]] $RelativePath,
        [string] $AdditionalPath
    )

    $unlisted = 'the live worktree roots could not be listed'
    try { $live = @(Get-RemovalGateLiveRoot -SessionRoot $SessionRoot | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }) } catch { return $unlisted }
    if ($live.Count -eq 0) { return $unlisted }

    $listed = @((@($Listing) -join "`n") -split '\r?\n' | Where-Object { $_.StartsWith('worktree ', [StringComparison]::Ordinal) } | ForEach-Object { $_.Substring(9) })
    $files = @(foreach ($root in @($live + $listed)) {
            foreach ($relative in $RelativePath) { [pscustomobject]@{ Root = $root; Path = ($root -replace '\\', '/').TrimEnd('/') + '/' + $relative } }
        })
    if ($AdditionalPath) { $files += [pscustomobject]@{ Root = ($AdditionalPath -replace '/artifacts/orchestration/[^/]+$', ''); Path = $AdditionalPath } }

    foreach ($file in $files) {
        $state = Get-RemovalGateStateRead -Path $file.Path
        if ($state.Presence -eq 'Absent') { continue }
        if (@($live | Where-Object { Test-PlannerWorktreePathEqual -Left $_ -Right $file.Root }).Count -eq 0) {
            return "the checkpoint '$($file.Path)' lies below a worktree root that the record queries did not examine"
        }
        if ($state.Presence -ne 'Present' -or -not (Test-RemovalGateJsonObject -Text $state.Text)) { return "the checkpoint '$($file.Path)' cannot be read as a JSON object" }
    }
    return $null
}

function Add-StandaloneWorktreeFact {
    <#
    .SYNOPSIS
        Collect the one fact the pure decision reports as pending.
    .DESCRIPTION
        Listing also keeps the raw listing and the first registered worktree inside the target.
        RunRecord examines the run checkpoints themselves only when no query found a record.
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
            $Facts.ListingText = $listing.Output
            $stanzas = @(ConvertFrom-PlannerWorktreePorcelain -Text $listing.Output | Where-Object { Test-PlannerWorktreePathEqual -Left $_.Root -Right $WorktreePath })
            $Facts.Registered = $stanzas.Count -gt 0
            $Facts.IsMain = @($stanzas | Where-Object { $_.IsMain }).Count -gt 0
            $Facts.InSession = Test-PlannerWorktreePathEnclosure -Outer $WorktreePath -Inner $SessionRoot
            $Facts.NestedRoot = Get-RemovalGateNestedRoot -Listing $listing.Output -WorktreePath $WorktreePath | Select-Object -First 1
            $Facts.Locked = @($stanzas | Where-Object { $_.Locked }).Count -gt 0
        }
        'RunRecord' {
            $Facts.RunRecorded = Test-StandaloneWorktreeRunRecorded -PrNumber $Facts.PrNumber -WorktreePath $WorktreePath -SessionRoot $SessionRoot
            if (-not $Facts.RunRecorded) {
                $Facts.RunRecordDetail = Get-RemovalGateStateDefect -Listing $Facts.ListingText -SessionRoot $SessionRoot -RelativePath 'artifacts/orchestration/epic-orchestrator-state.json', 'artifacts/orchestration/parallel-orchestrator-state.json'
            }
        }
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
