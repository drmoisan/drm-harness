<#
.SYNOPSIS
    Shared row logic of the planning fan-in route of the direct-merge leg (issue #1331).

.DESCRIPTION
    Dot-sourced by enforce-epic-merge-gate-direct-planner.Tests.ps1 of both runtimes, so each
    runtime copy runs the same rows of
    tests/fixtures/epic_merge_gate_direct_planner/decision-table.json. A row states only its
    differences from the fixture defaults. The readers and the git answers are in-memory fakes that
    record their calls. This file starts no process and writes no file; roots are synthetic
    forward-slash paths.

    Each completed evaluation of a row records one observation (issue #1307), which the aggregate cases
    read through Get-EpicMergeGateDirectPlannerRowObservation instead of evaluating the row again.
    Dot-sourcing this file starts with no observation.
#>

# Row observations by entry id. The key is case-sensitive, like the row lookup.
$script:PlannerRowObservation = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)

function Import-EpicMergeGateDirectPlannerTable {
    <#
    .SYNOPSIS
        Read the fixture into case-sensitive hashtables, so that a case-variant key stays distinct.
    .OUTPUTS
        System.Collections.IDictionary
    #>
    [CmdletBinding()]
    [OutputType([System.Collections.IDictionary])]
    param()

    $path = Join-Path $PSScriptRoot '../../fixtures/epic_merge_gate_direct_planner/decision-table.json'
    return (Get-Content -Raw -LiteralPath $path -ErrorAction Stop | ConvertFrom-Json -AsHashtable -ErrorAction Stop)
}

function Get-EpicMergeGateDirectPlannerTableDefect {
    <#
    .SYNOPSIS
        Return the defects of a fixture table: duplicate ids, unknown keys or codes, and unused reasons.
    .PARAMETER Table
        The parsed fixture.
    .OUTPUTS
        System.String[]
    #>
    [CmdletBinding()]
    [OutputType([string[]])]
    param([Parameter(Mandatory)][System.Collections.IDictionary] $Table)

    $known = @('id', 'requirement', 'expect', 'planner_reads', 'value', 'command', 'session_root', 'target', 'target_root', 'operand', 'base',
        'no_planner_reader', 'epic_texts', 'planner_texts', 'planner_edits', 'planner_text_edit', 'planner_extra_texts', 'planner_reader_error', 'epic_reader_error',
        'head_ref', 'merge_head', 'refs', 'merge_base', 'diff', 'changes', 'worktree_listing')
    $codes = @($Table.reasons.Keys) + @('ADMIT', 'NONE')
    $entries = @($Table.entries)
    return [string[]]@(
        $entries | Group-Object -Property { $_.id } -CaseSensitive | Where-Object { $_.Count -gt 1 } | ForEach-Object { "duplicate id $($_.Name)" }
        foreach ($entry in $entries) {
            foreach ($key in $entry.Keys) { if ($known -cnotcontains $key) { "$($entry.id) has the unused key $key" } }
            if ($codes -cnotcontains $entry.expect) { "$($entry.id) expects the unknown code $($entry.expect)" }
            if ([string]::IsNullOrWhiteSpace($entry.requirement)) { "$($entry.id) names no requirement" }
        }
        foreach ($code in $codes) { if (@($entries | Where-Object { $_.expect -ceq $code }).Count -eq 0) { "no entry expects $code" } }
    )
}

function Edit-EpicMergeGateDirectPlannerCheckpoint {
    <#
    .SYNOPSIS
        Apply one fixture edit to the in-memory planner checkpoint; a path that ends in .+ appends.
    .PARAMETER Checkpoint
        The checkpoint hashtable, changed in place.
    .PARAMETER Edit
        The edit, with path and either value or remove.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][System.Collections.IDictionary] $Checkpoint, [Parameter(Mandatory)][System.Collections.IDictionary] $Edit)

    $segments = @($Edit.path.Split('.'))
    $last = $segments[$segments.Count - 1]
    if ($last -ceq '+') { $Checkpoint[$segments[0]] = @($Checkpoint[$segments[0]]) + @(, $Edit.value); return }
    $node = $Checkpoint
    for ($index = 0; $index -lt $segments.Count - 1; $index++) {
        if ($segments[$index] -match '\A[0-9]+\z') { $node = $node[[int]$segments[$index]] } else { $node = $node[$segments[$index]] }
        if ($null -eq $node) { throw "The fixture edit path $($Edit.path) does not exist." }
    }
    if ($Edit.Contains('remove')) { $node.Remove($last); return }
    $node[$last] = $Edit.value
}

function Initialize-EpicMergeGateDirectPlannerCase {
    <#
    .SYNOPSIS
        Load one fixture row over the defaults into script scope and reset the call records.
    .PARAMETER Id
        The entry id.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][string] $Id)

    $table = Import-EpicMergeGateDirectPlannerTable
    $defaults = $table.defaults
    $entry = @($table.entries | Where-Object { $_.id -ceq $Id })[0]
    $pick = { param($Key) if ($entry.Contains($Key)) { $entry[$Key] } else { $defaults[$Key] } }
    $checkpoint = $defaults.planner
    foreach ($edit in @($entry.planner_edits | Where-Object { $null -ne $_ })) { Edit-EpicMergeGateDirectPlannerCheckpoint -Checkpoint $checkpoint -Edit $edit }
    $planners = @{}
    if ($entry.Contains('planner_texts')) { foreach ($item in @($entry.planner_texts)) { $planners[$item.root] = $item.text } }
    else { $planners[$defaults.planner_root] = ($checkpoint | ConvertTo-Json -Depth 10 -Compress) }
    if ($entry.Contains('planner_text_edit')) {
        $text, $find = $planners[$defaults.planner_root], $entry.planner_text_edit.find
        if ($text.IndexOf($find, [System.StringComparison]::Ordinal) -lt 0) { throw "The planner text of $Id does not contain $find." }
        $planners[$defaults.planner_root] = $text.Replace($find, $entry.planner_text_edit.replace, [System.StringComparison]::Ordinal)
    }
    foreach ($item in @($entry.planner_extra_texts | Where-Object { $null -ne $_ })) { $planners[$item.root] = $item.text }
    $epics = @{}
    foreach ($item in @($entry.epic_texts | Where-Object { $null -ne $_ })) { $epics[$item.root] = $item.text }
    $changes = -join @(foreach ($change in @(& $pick 'changes')) {
            $modes, $status = $change.header.Substring(0, 13), $change.header.Substring(14)
            ":$modes $($defaults.change_object_ids) $status" + [char]0 + $change.path + [char]0
        })
    $operand = & $pick 'operand'
    $base = & $pick 'base'
    $answers = [ordered]@{
        head_ref   = if ($entry.Contains('head_ref')) { $entry.head_ref } else { @{ exit = 0; output = "refs/heads/$(& $pick 'target')" } }
        merge_head = if ($entry.Contains('merge_head')) { $entry.merge_head } else { @{ exit = 1; output = '' } }
        refs       = if ($entry.Contains('refs')) { $entry.refs } else { @{ exit = 0; output = $defaults.refs_output } }
        merge_base = if ($entry.Contains('merge_base')) { $entry.merge_base } else { @{ exit = 0; output = $base } }
        diff       = if ($entry.Contains('diff')) { $entry.diff } else { @{ exit = 0; output = $changes } }
    }
    $reason = if (@('ADMIT', 'NONE') -ccontains $entry.expect) { $null } else {
        $table.reasons[$entry.expect].Replace('<target>', (& $pick 'target')).Replace('<branch>', $defaults.branch).Replace('<operand>', $operand).Replace('<value>', [string]$entry.value)
    }
    $root = & $pick 'target_root'
    $stageCalls = @(
        "$root|symbolic-ref|-q|HEAD"
        "$root|rev-parse|-q|--verify|MERGE_HEAD"
        "$root|for-each-ref|--points-at=$operand|--format=%(refname)|refs/remotes/origin/"
        "$root|merge-base|--all|HEAD|$operand"
        "$root|diff-tree|-r|--raw|-z|--no-renames|--ignore-submodules=none|$base|$operand"
    )
    $session = & $pick 'session_root'
    $script:PlannerCase = @{
        Id = $Id; Entry = $entry; Command = [string](& $pick 'command'); SessionRoot = $session; Listing = [string](& $pick 'worktree_listing')
        EpicTexts = $epics; PlannerTexts = $planners; Answers = $answers; Reason = $reason
        GitCalls = @("$session|worktree|list|--porcelain") + @($stageCalls | Select-Object -First ([int]$table.git_calls_after_listing[$entry.expect]))
    }
    $script:PlannerGitCalls = [System.Collections.Generic.List[string]]::new()
    $script:PlannerReads = [System.Collections.Generic.List[string]]::new()
    $script:PlannerGhCallCount = 0
}

function Invoke-EpicMergeGateDirectPlannerFakeReader {
    <#
    .SYNOPSIS
        Answer a checkpoint read from a row: its text, its error, or $null for an absent file.
    .PARAMETER Map
        The texts by worktree root.
    .PARAMETER Failure
        The recorded reader error, or $null.
    .PARAMETER Root
        The worktree root.
    .OUTPUTS
        System.String or $null
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)][hashtable] $Map, [AllowNull()][System.Collections.IDictionary] $Failure, [Parameter(Mandatory)][string] $Root)

    if ($null -ne $Failure -and $Failure.kind -ceq 'throw') { throw $Failure.message }
    if ($null -ne $Failure) { Write-Error -Message $Failure.message; return $null }
    if ($Map.ContainsKey($Root)) { return $Map[$Root] }
    return $null
}

function Register-EpicMergeGateDirectPlannerMock {
    <#
    .SYNOPSIS
        Mock the git seam from the loaded row, and count and fail any gh call.
    #>
    [CmdletBinding()]
    param()

    Mock Invoke-DocsOnlyGhExe { $script:PlannerGhCallCount++; throw 'The planning fan-in route makes no gh call.' }
    Mock Invoke-DocsOnlyGitExe {
        $script:PlannerGitCalls.Add((@($WorktreeRoot) + $GitArgs) -join '|')
        $answers = $script:PlannerCase.Answers
        $answer = switch -CaseSensitive ($GitArgs[0]) {
            'worktree' { @{ exit = 0; output = $script:PlannerCase.Listing } }
            'symbolic-ref' { $answers.head_ref }
            'rev-parse' { $answers.merge_head }
            'for-each-ref' { $answers.refs }
            'merge-base' { $answers.merge_base }
            'diff-tree' { $answers.diff }
            default { @{ exit = -1; output = '' } }
        }
        return [pscustomobject]@{ ExitCode = [int]$answer.exit; Output = [string]$answer.output }
    }
}

function Get-EpicMergeGateDirectPlannerReader {
    <#
    .SYNOPSIS
        Return the epic, child, and planner readers of the loaded row; the planner reader records its roots.
    .OUTPUTS
        System.Collections.Hashtable
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param()

    $readers = @{
        ReadEpicCheckpointText    = { param($Root) Invoke-EpicMergeGateDirectPlannerFakeReader -Map $script:PlannerCase.EpicTexts -Failure $script:PlannerCase.Entry.epic_reader_error -Root $Root }
        ReadChildCheckpointText   = { param($Root) throw "The planning fan-in route reads no child checkpoint ($Root)." }
        ReadPlannerCheckpointText = { param($Root) $script:PlannerReads.Add($Root); Invoke-EpicMergeGateDirectPlannerFakeReader -Map $script:PlannerCase.PlannerTexts -Failure $script:PlannerCase.Entry.planner_reader_error -Root $Root }
    }
    if ($script:PlannerCase.Entry.no_planner_reader) { $readers.Remove('ReadPlannerCheckpointText') }
    return $readers
}

function Invoke-EpicMergeGateDirectPlannerCase {
    <#
    .SYNOPSIS
        Run the direct-merge leg of the loaded runtime copy on one row and record its observation.
    .PARAMETER Id
        The entry id.
    .OUTPUTS
        System.Collections.Specialized.OrderedDictionary
    #>
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param([Parameter(Mandatory)][string] $Id)

    Initialize-EpicMergeGateDirectPlannerCase -Id $Id
    $readers = Get-EpicMergeGateDirectPlannerReader
    $decision = Get-EpicMergeGateDirectMergeDecision -CommandText $script:PlannerCase.Command -GetSessionRoot { $script:PlannerCase.SessionRoot } @readers
    # Copies, so that a later row does not change them; an evaluation that throws records nothing.
    $script:PlannerRowObservation[$Id] = [pscustomobject]@{ GitCalls = $script:PlannerGitCalls.ToArray(); ExpectedGitCalls = [string[]]@($script:PlannerCase.GitCalls); GhCallCount = $script:PlannerGhCallCount }
    return $decision
}

function Get-EpicMergeGateDirectPlannerRowObservation {
    <#
    .SYNOPSIS
        Return a copy of the observation of one row; a row that has none is evaluated first.
    .PARAMETER Id
        The entry id.
    .OUTPUTS
        System.Management.Automation.PSCustomObject with GitCalls, ExpectedGitCalls, and GhCallCount.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)][string] $Id)

    if (-not $script:PlannerRowObservation.ContainsKey($Id)) { $null = Invoke-EpicMergeGateDirectPlannerCase -Id $Id 2>$null }
    $stored = $script:PlannerRowObservation[$Id]
    return [pscustomobject]@{ GitCalls = [string[]]$stored.GitCalls.Clone(); ExpectedGitCalls = [string[]]$stored.ExpectedGitCalls.Clone(); GhCallCount = $stored.GhCallCount }
}

function Get-EpicMergeGateDirectPlannerGhCallFinding {
    <#
    .SYNOPSIS
        Return '<id>: gh calls' when the evaluation of a row called gh, and nothing otherwise.
    .PARAMETER Id
        The entry id.
    .OUTPUTS
        System.String
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)][string] $Id)

    if ((Get-EpicMergeGateDirectPlannerRowObservation -Id $Id).GhCallCount -ne 0) { "${Id}: gh calls" }
}

function Assert-EpicMergeGateDirectPlannerCase {
    <#
    .SYNOPSIS
        Run one row and assert its decision, exact reason, git calls, gh calls, and planner reads.
    .PARAMETER Id
        The entry id.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][string] $Id)

    $result = Invoke-EpicMergeGateDirectPlannerCase -Id $Id 2>$null
    $case = $script:PlannerCase
    $result.Applies | Should -Be ($case.Entry.expect -cne 'NONE') -Because "$Id expects $($case.Entry.expect)"
    $result.Allowed | Should -Be ($case.Entry.expect -ceq 'ADMIT') -Because "$Id expects $($case.Entry.expect), reason: $($result.Reason)"
    if ($null -eq $case.Reason) { $result.Reason | Should -BeNullOrEmpty } else { $result.Reason | Should -BeExactly $case.Reason }
    ($script:PlannerGitCalls -join "`n") | Should -BeExactly ($case.GitCalls -join "`n") -Because "$Id makes the git calls of the spec table in order"
    Should -Invoke Invoke-DocsOnlyGhExe -Exactly -Times 0 -Scope It
    $script:PlannerReads.Count | Should -Be ([int]$case.Entry.planner_reads) -Because "$Id records its planner reader calls"
}

function Remove-EpicMergeGateDirectPlannerCaseFunction {
    <#
    .SYNOPSIS
        Remove the functions this file defines, for the AfterAll of a suite.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param()

    foreach ($name in 'Import-EpicMergeGateDirectPlannerTable', 'Get-EpicMergeGateDirectPlannerTableDefect', 'Edit-EpicMergeGateDirectPlannerCheckpoint', 'Initialize-EpicMergeGateDirectPlannerCase',
        'Invoke-EpicMergeGateDirectPlannerFakeReader', 'Register-EpicMergeGateDirectPlannerMock', 'Get-EpicMergeGateDirectPlannerReader', 'Invoke-EpicMergeGateDirectPlannerCase', 'Get-EpicMergeGateDirectPlannerRowObservation', 'Get-EpicMergeGateDirectPlannerGhCallFinding',
        'Assert-EpicMergeGateDirectPlannerCase') {
        if ($PSCmdlet.ShouldProcess($name, 'Remove function')) { Remove-Item -LiteralPath "Function:\$name" -ErrorAction SilentlyContinue }
    }
}
