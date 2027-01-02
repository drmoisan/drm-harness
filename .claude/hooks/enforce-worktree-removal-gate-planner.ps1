<#
.SYNOPSIS
    Planner allow branch of the Claude worktree-removal gates (issues #1161 and #1298).

.DESCRIPTION
    Dot-sourced by enforce-epic-worktree-removal-gate.ps1 and
    enforce-parallel-worktree-removal-gate.ps1. Get-PlannerWorktreeRemovalTargetDecision
    collects the facts for one removal target and hands them to the pure decision in
    hook-planner-worktree-removal.ps1. All I/O goes through two seams:
    Get-PlannerWorktreeCheckpointText (file text beneath every live root) and
    Invoke-PlannerWorktreeGitExe (git).

    The records of two planner checkpoints form one candidate set:
    artifacts/orchestration/epic-planner-state.json and
    artifacts/orchestration/parallel-planner-state.json. An epic record names its worktree by
    branch. A parallel record names it by branch, or by path when its worktree has a detached
    HEAD. Git runs only after a checkpoint holds a candidate record, and the target is examined
    only after a record names it.

    A removal is refused while the worktree is in use:
    U1 the target is or encloses the session root, or holds the planner checkpoint;
    U2 the target is the main checkout;
    U3 the target is locked;
    U4 the target's own orchestrator checkpoint is unparseable or not at S5_atomic_execution;
    U5 an epic-orchestrator checkpoint records the worktree;
    U6 a parallel-orchestrator checkpoint records the worktree on an unfinished item.

    A parallel record is refused with the same code in two further cases, which are evaluated only
    when no earlier step refuses and before git runs on the target:
    - another registered worktree lies inside the target, because git worktree remove deletes an
      ignored inner worktree without a check;
    - an epic or parallel run checkpoint, a planner checkpoint, or the target's own checkpoint
      exists and cannot be read as a JSON object, or lies below a root the reads did not examine.
    Both checks use functions of the standalone adapter. They do not apply to an epic record.

    A parallel record authorizes only one plain git worktree remove command
    (Test-PlainWorktreeRemovalCommand). For an epic record the command text is not evaluated.
    The adapter never writes a checkpoint and never reads the working directory: the
    gate passes its session root.

    The branch is a policy-level control, not a security control.

.NOTES
    PowerShell 7+. Path comparisons use Test-WorktreeRunPathEqual and
    Test-WorktreeRunRecordedPathMatchesTarget from WorktreeRunRecordPath.psm1, which both
    gates import. Both gates reach the standalone allow branch through this file. Mirrored
    byte-identically under extensions/drm-harness/resources/.
#>

try { . (Join-Path $PSScriptRoot 'hook-planner-worktree-removal.ps1') } catch { Add-HookDependencyFailure -Name 'hook-planner-worktree-removal.ps1' -ErrorRecord $_ }
try { . (Join-Path $PSScriptRoot 'hook-planner-worktree-removal-parallel.ps1') } catch { Add-HookDependencyFailure -Name 'hook-planner-worktree-removal-parallel.ps1' -ErrorRecord $_ }
try { . (Join-Path $PSScriptRoot 'enforce-worktree-removal-gate-standalone.ps1') } catch { Add-HookDependencyFailure -Name 'enforce-worktree-removal-gate-standalone.ps1' -ErrorRecord $_ }
try { Import-Module (Join-Path $PSScriptRoot '../lib/worktree-resolution/WorktreeItemResolution.psm1') -ErrorAction Stop } catch { Add-HookDependencyFailure -Name 'WorktreeItemResolution.psm1' -ErrorRecord $_ }

function Get-PlannerWorktreeCheckpointText {
    <#
    .SYNOPSIS
        Read repository-relative files beneath every live worktree root (seam).
    .PARAMETER SessionRoot
        The session root the gate derived, used only to find the repository.
    .PARAMETER RelativePath
        The repository-relative file to read.
    .PARAMETER AdditionalRelativePath
        Further repository-relative files to read beneath the same roots.
    .OUTPUTS
        PSCustomObject with Root, Text, and RelativePath, one per live root and file found.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)][AllowEmptyString()][string] $SessionRoot, [Parameter(Mandatory)][string] $RelativePath, [AllowEmptyCollection()][string[]] $AdditionalRelativePath = @())

    # The live-root seam returns its roots as one array object; the assignment unwraps it.
    $roots = Get-WorktreeItemLiveRoot -SessionRoot $SessionRoot
    # Read each file beneath each live root; a root without the file contributes nothing.
    foreach ($root in @($roots)) {
        if ([string]::IsNullOrWhiteSpace($root)) { continue }
        foreach ($relative in @(@($RelativePath) + $AdditionalRelativePath)) {
            $text = Get-WorktreeRunCheckpointText -Path ((($root -replace '\\', '/').TrimEnd('/')) + '/' + $relative)
            if ($null -ne $text) { [pscustomobject]@{ Root = $root; Text = $text; RelativePath = $relative } }
        }
    }
}

function Invoke-PlannerWorktreeGitExe {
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

function Get-PlannerWorktreeRemovalTargetDecision {
    <#
    .SYNOPSIS
        Decide the planner branch for one removal target on the Claude surface.
    .DESCRIPTION
        Reads both planner checkpoints beneath every live root and returns NoRecord before any
        git call when no candidate record exists. Otherwise it lists the worktrees once and
        matches each candidate to the target. When exactly one record names the target, a
        parallel record is refused unless the command is plain and its item_branch is valid;
        then U1 to U6 and the target git checks that the pure decision asks for are collected.
        For a parallel record that no earlier step refuses, a registered worktree inside the target
        and a state file that cannot be evaluated refuse before the target git checks.
    .PARAMETER WorktreePath
        The removal target.
    .PARAMETER SessionRoot
        The session root the gate derived.
    .PARAMETER CommandText
        The command text of the payload. A missing or blank text is not plain.
    .OUTPUTS
        PSCustomObject with Outcome (Allow, Refuse, or NoRecord), Code, Detail, and Suffix
        (the text the gate appends to its final deny; '' unless refused).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)][AllowEmptyString()][string] $WorktreePath, [Parameter(Mandatory)][AllowEmptyString()][string] $SessionRoot, [AllowNull()][AllowEmptyString()][string] $CommandText)

    $candidates = @(Get-PlannerWorktreeCandidateSet -SessionRoot $SessionRoot)
    if ($candidates.Count -eq 0) { return Complete-PlannerWorktreeDecision -Decision (Get-PlannerWorktreeOutcome -Outcome NoRecord) }

    $listing = Invoke-PlannerWorktreeGitExe -GitArgs @('-C', $SessionRoot, 'worktree', 'list', '--porcelain')
    # A detached candidate has no branch, so the listing failure names its recorded path instead.
    $named = @($candidates | ForEach-Object { if ($_.Detached) { $_.Candidate.Record.path } else { $_.Candidate.Branch } })
    $facts = @{ Branch = ($named -join "', '"); ListingExitCode = $listing.ExitCode; MatchCount = 0 }
    if ($listing.ExitCode -ne 0) { return Complete-PlannerWorktreeDecision -Decision (Get-PlannerWorktreeRemovalDecision -Facts $facts) }

    $stanzas = @(ConvertFrom-PlannerWorktreePorcelain -Text $listing.Output)
    $mainRoot = [string] (@($stanzas | Where-Object { $_.IsMain }) | ForEach-Object { $_.Root } | Select-Object -First 1)
    $matched = @($candidates | ForEach-Object { Get-PlannerWorktreeTargetMatch -Entry $_ -Stanza $stanzas -WorktreePath $WorktreePath -MainRoot $mainRoot })
    if ($matched.Count -eq 0) { return Complete-PlannerWorktreeDecision -Decision (Get-PlannerWorktreeOutcome -Outcome NoRecord) }

    $match = $matched[0]
    $candidate = $match.Entry.Candidate
    $facts.Branch = [string] $candidate.Branch
    $facts.MatchCount = $matched.Count
    $facts.BranchRootCount = $match.RootCount
    $facts.Record = $candidate.Record
    $facts.IntegrationBranch = $candidate.IntegrationBranch
    if ($match.Entry.Detached) {
        $facts.Label = "detached worktree '$($candidate.Record.path)'"
        $facts.BranchRef = 'main'
    }
    $single = $facts.MatchCount -eq 1 -and $facts.BranchRootCount -eq 1
    if ($single -and $match.Entry.IsParallel) {
        $label = if ($facts.Label) { $facts.Label } else { "branch '$($facts.Branch)'" }
        if (-not (Test-PlainWorktreeRemovalCommand -CommandText $CommandText)) {
            return Complete-PlannerWorktreeDecision -Decision (Get-PlannerWorktreeOutcome -Outcome Refuse -Code COMMAND_NOT_PLAIN -Detail "$label is removed only by a plain git worktree remove command")
        }
        if (-not $candidate.ItemBranchValid) {
            return Complete-PlannerWorktreeDecision -Decision (Get-PlannerWorktreeOutcome -Outcome Refuse -Code NOT_ELIGIBLE -Detail "$label has an invalid item_branch")
        }
    }
    $facts.U1 = (Test-PlannerWorktreePathEnclosure -Outer $WorktreePath -Inner $SessionRoot) -or (Test-WorktreeRunPathEqual -Left $WorktreePath -Right $match.Entry.Root)
    $facts.U2 = Test-WorktreeRunPathEqual -Left $WorktreePath -Right $mainRoot
    $facts.U3 = [bool] $match.Stanza.Locked
    # The in-use reads run only after one record names the target and only while no earlier condition holds.
    if ($single -and -not ($facts.U1 -or $facts.U2 -or $facts.U3)) {
        Add-PlannerWorktreeInUseFact -Facts $facts -WorktreePath $WorktreePath -SessionRoot $SessionRoot -MainRoot $mainRoot
    }
    if ($single -and $match.Entry.IsParallel -and (Get-PlannerWorktreeRemovalDecision -Facts $facts).Outcome -eq 'Pending') {
        $nested = Get-RemovalGateNestedRoot -Listing $listing.Output -WorktreePath $WorktreePath | Select-Object -First 1
        $detail = if ($nested) { "the worktree contains the registered worktree '$nested'" } else {
            $stateFiles = @('epic-orchestrator-state.json', 'parallel-orchestrator-state.json', 'epic-planner-state.json', 'parallel-planner-state.json' | ForEach-Object { "artifacts/orchestration/$_" })
            Get-RemovalGateStateDefect -Listing $listing.Output -SessionRoot $SessionRoot -RelativePath $stateFiles -AdditionalPath (($WorktreePath -replace '\\', '/').TrimEnd('/') + '/artifacts/orchestration/orchestrator-state.json')
        }
        if ($detail) { return Complete-PlannerWorktreeDecision -Decision (Get-PlannerWorktreeOutcome -Outcome Refuse -Code IN_USE -Detail $detail) }
    }
    return Complete-PlannerWorktreeDecision -Decision (Invoke-PlannerWorktreeTargetGitCheck -Facts $facts -WorktreePath $WorktreePath)
}

function Get-PlannerWorktreeCandidateSet {
    <#
    .SYNOPSIS
        Read both planner checkpoints beneath every live root and return one candidate set.
    .PARAMETER SessionRoot
        The session root the gate derived.
    .OUTPUTS
        PSCustomObject with Root (the root that holds the checkpoint), Candidate, IsParallel, and Detached.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)][AllowEmptyString()][string] $SessionRoot)

    $parallelPath = 'artifacts/orchestration/parallel-planner-state.json'
    $reads = @(Get-PlannerWorktreeCheckpointText -SessionRoot $SessionRoot -RelativePath 'artifacts/orchestration/epic-planner-state.json' -AdditionalRelativePath @($parallelPath))
    # A read without RelativePath belongs to the epic planner checkpoint.
    foreach ($read in @($reads | Where-Object { $null -ne $_ })) {
        $isParallel = $read.RelativePath -ceq $parallelPath
        $parsed = if ($isParallel) { Get-ParallelPlannerWorktreeCandidateRecord -Text $read.Text } else { Get-PlannerWorktreeCandidateRecord -Text $read.Text }
        foreach ($candidate in @($parsed | Where-Object { $null -ne $_ })) {
            [pscustomobject]@{ Root = $read.Root; Candidate = $candidate; IsParallel = $isParallel; Detached = ($isParallel -and $candidate.Detached) }
        }
    }
}

function Get-PlannerWorktreeTargetMatch {
    <#
    .SYNOPSIS
        Return the match of one candidate with the removal target, or nothing.
    .DESCRIPTION
        A named record matches when its branch is checked out at the target and its optional path
        agrees. A detached record matches when the main checkout root joined with its path is the
        target and the target's stanza has no branch.
    .PARAMETER Entry
        One entry of Get-PlannerWorktreeCandidateSet.
    .PARAMETER Stanza
        The parsed worktree listing.
    .PARAMETER WorktreePath
        The removal target.
    .PARAMETER MainRoot
        The main checkout root from the listing, or ''.
    .OUTPUTS
        PSCustomObject with Entry, RootCount (the listed roots the record could mean), and Stanza.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] $Entry,
        [Parameter(Mandatory)][AllowEmptyCollection()][object[]] $Stanza,
        [Parameter(Mandatory)][AllowEmptyString()][string] $WorktreePath,
        [Parameter(Mandatory)][AllowEmptyString()][string] $MainRoot
    )

    $record = $Entry.Candidate.Record
    if ($Entry.Detached) {
        $roots = @($Stanza | Where-Object { Test-WorktreeRunPathEqual -Left $_.Root -Right $WorktreePath })
        $atTarget = @($roots | Where-Object { $null -eq $_.Branch })
    } else {
        $roots = @($Stanza | Where-Object { $null -ne $_.Branch -and $_.Branch -ceq $Entry.Candidate.Branch })
        $atTarget = @($roots | Where-Object { Test-WorktreeRunPathEqual -Left $_.Root -Right $WorktreePath })
    }
    $pathAgrees = (@($record.PSObject.Properties.Name) -cnotcontains 'path') -or ((Test-PlannerWorktreeRelativePathSafe -Path $record.path) -and (Test-WorktreeRunRecordedPathMatchesTarget -RecordedPath $record.path -TargetPath $WorktreePath -BaseRoot @($MainRoot)))
    if ($atTarget.Count -gt 0 -and $pathAgrees) { [pscustomobject]@{ Entry = $Entry; RootCount = $roots.Count; Stanza = $atTarget[0] } }
}

function Add-PlannerWorktreeInUseFact {
    <#
    .SYNOPSIS
        Collect U4, U5, and U6 from the orchestrator checkpoints beneath every live root.
    .DESCRIPTION
        For a detached record the facts carry a blank Branch, and U5 and U6 then compare the
        target path only.
    .PARAMETER Facts
        The facts hashtable, updated in place.
    .PARAMETER WorktreePath
        The removal target.
    .PARAMETER SessionRoot
        The session root the gate derived.
    .PARAMETER MainRoot
        The main checkout root from the listing, or ''.
    #>
    [CmdletBinding()]
    [OutputType([void])]
    param([Parameter(Mandatory)][hashtable] $Facts, [Parameter(Mandatory)][string] $WorktreePath, [Parameter(Mandatory)][AllowEmptyString()][string] $SessionRoot, [Parameter(Mandatory)][AllowEmptyString()][string] $MainRoot)

    $Facts.U4 = $false
    $Facts.U5 = $false
    $Facts.U6 = $false
    foreach ($read in @(Get-PlannerWorktreeCheckpointText -SessionRoot $SessionRoot -RelativePath 'artifacts/orchestration/orchestrator-state.json' | Where-Object { $null -ne $_ })) {
        if (Test-WorktreeRunPathEqual -Left $read.Root -Right $WorktreePath) { $Facts.U4 = Test-PlannerWorktreeTargetCheckpointInUse -Text $read.Text }
    }
    foreach ($read in @(Get-PlannerWorktreeCheckpointText -SessionRoot $SessionRoot -RelativePath 'artifacts/orchestration/epic-orchestrator-state.json' | Where-Object { $null -ne $_ })) {
        $epic = Get-PlannerWorktreeEpicRecordFact -Checkpoint (ConvertFrom-PlannerWorktreeJson -Text $read.Text) -Branch $Facts.Branch
        $baseRoot = @(@($MainRoot, $read.Root) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
        $branchNamed = $epic.BranchNamed -and $Facts.Branch -ne ''
        if ($branchNamed -or @($epic.WorktreePath | Where-Object { Test-WorktreeRunRecordedPathMatchesTarget -RecordedPath $_ -TargetPath $WorktreePath -BaseRoot $baseRoot }).Count -gt 0) { $Facts.U5 = $true }
    }
    foreach ($read in @(Get-PlannerWorktreeCheckpointText -SessionRoot $SessionRoot -RelativePath 'artifacts/orchestration/parallel-orchestrator-state.json' | Where-Object { $null -ne $_ })) {
        $baseRoot = @(@($MainRoot, $read.Root) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
        if (Get-PlannerWorktreeParallelItemFact -Checkpoint (ConvertFrom-PlannerWorktreeJson -Text $read.Text) -Branch $Facts.Branch -TargetPath $WorktreePath -BaseRoot $baseRoot) { $Facts.U6 = $true }
    }
}

function Invoke-PlannerWorktreeTargetGitCheck {
    <#
    .SYNOPSIS
        Run the pure decision, collecting each git fact it reports as Pending, until it settles.
    .PARAMETER Facts
        The facts hashtable; this function adds the git facts to it.
    .PARAMETER WorktreePath
        The removal target, passed to git as -C.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)][hashtable] $Facts, [Parameter(Mandatory)][string] $WorktreePath)

    # Each pass either settles the decision or collects exactly one more git fact.
    while ($true) {
        $decision = Get-PlannerWorktreeRemovalDecision -Facts $Facts
        if ($decision.Outcome -ne 'Pending') { return $decision }
        $result = Invoke-PlannerWorktreeGitExe -GitArgs (Get-PlannerWorktreeGitFactArgument -Pending $decision.Pending -WorktreePath $WorktreePath -Facts $Facts)
        Add-PlannerWorktreeGitFact -Pending $decision.Pending -Result $result -Facts $Facts
    }
}
