<#
    Table, functions, reader fakes, and git mocks of the enforce-epic-merge-gate-direct suites (issue
    #1376), moved from enforce-epic-merge-gate-direct.Tests.ps1. Functions only: the file sets no variable
    and runs no command when it is dot-sourced in BeforeAll. Each suite dot-sources the gate and its leg,
    registers its baseline mocks, and then calls Initialize-DirectTable and Register-DirectLegMock.
#>

function Initialize-DirectTable {
    # Load the shared row set and reset the counters. The caller disposes the script variable TableDocument.
    param([Parameter(Mandatory)] [string] $RepoRoot)
    $script:TableText = Get-Content -Raw -LiteralPath (Join-Path $RepoRoot 'tests/fixtures/epic_merge_gate_direct/decision-table.json')
    $script:Table = $script:TableText | ConvertFrom-Json
    $script:TableDocument = [System.Text.Json.JsonDocument]::Parse($script:TableText)
    $script:StageOrder = @('listing', 'T', 'X', 'A', 'F', 'S', 'O', 'M', 'P', 'C', 'R', 'L1', 'L2', 'L3')
    $script:Prefix = 'EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: '
    $script:Row = $null
    $script:EpicTexts = @{}
    $script:ChildTexts = @{}
    $script:GitCalls = [System.Collections.Generic.List[object]]::new()
    $script:SessionCalls = 0
    $script:ReaderCalls = 0
}

function Initialize-DirectEntry {
    # Select one entry and load its reader texts, read from the raw JSON so no value is converted.
    param([Parameter(Mandatory)] [string] $Id)
    $script:Row = @($script:Table.entries | Where-Object { $_.id -ceq $Id })[0]
    $element = @($script:TableDocument.RootElement.GetProperty('entries').EnumerateArray() | Where-Object { $_.GetProperty('id').GetString() -ceq $Id })[0]
    $script:EpicTexts = @{}
    $script:ChildTexts = @{}
    foreach ($pair in @(@{ Name = 'epic_checkpoints'; Map = $script:EpicTexts }, @{ Name = 'child_checkpoints'; Map = $script:ChildTexts })) {
        foreach ($item in $element.GetProperty($pair.Name).EnumerateArray()) {
            $names = @($item.EnumerateObject() | ForEach-Object { $_.Name })
            if ($names -ccontains 'text') { $pair.Map[$item.GetProperty('root').GetString()] = $item.GetProperty('text').GetString() }
            else { $pair.Map[$item.GetProperty('root').GetString()] = $item.GetProperty('checkpoint').GetRawText() }
        }
    }
    $script:GitCalls = [System.Collections.Generic.List[object]]::new()
    $script:SessionCalls = 0
    $script:ReaderCalls = 0
}

function Get-DirectExpectedReason {
    # Substitute the entry's placeholder values into its reason template.
    param([Parameter(Mandatory)] $Row)
    $template = $Row.expected.reason_template
    if ($null -eq $template) { return $null }
    foreach ($property in $Row.expected.placeholders.PSObject.Properties) { $template = $template.Replace("<$($property.Name)>", [string]$property.Value) }
    return $template
}

function Invoke-DirectLeg {
    # Run the leg on the selected entry with the counting fakes.
    return Get-EpicMergeGateDirectMergeDecision -CommandText ([string]$script:Row.command) -GetSessionRoot $script:GetSessionRoot -ReadEpicCheckpointText $script:ReadEpic -ReadChildCheckpointText $script:ReadChild
}

function Get-DirectGateText {
    # Return the text whose root prefixes a composed checkpoint path, or $null.
    param([hashtable] $Map, [string] $Path)
    $normalized = ([string]$Path).Replace([char]92, '/')
    foreach ($root in $Map.Keys) { if ($normalized.StartsWith("$root/", [System.StringComparison]::Ordinal)) { return $Map[$root] } }
    return $null
}

function Invoke-DirectGate {
    # Run the gate on the selected entry's command.
    return Invoke-EpicMergeGateDecision -ToolInputRaw (@{ tool_input = @{ command = [string]$script:Row.command } } | ConvertTo-Json -Compress)
}

function Assert-DirectEntryDecision {
    # Run the leg on one entry, and check its decision, its reason, and its recorded calls.
    param([Parameter(Mandatory)] [string] $Id, [Parameter(Mandatory)] [string] $AlternativeId)
    Initialize-DirectEntry -Id $Id
    $row = $script:Row
    $expectedReason = Get-DirectExpectedReason -Row $row

    # Act
    $result = Invoke-DirectLeg

    # Assert
    $result.Applies | Should -Be ([bool]$row.expected.applies) -Because "$AlternativeId records Applies $($row.expected.applies)"
    $result.Allowed | Should -Be ([bool]$row.expected.allowed) -Because "$AlternativeId records Allowed $($row.expected.allowed)"
    if ($null -eq $expectedReason) { $result.Reason | Should -BeNullOrEmpty } else { $result.Reason | Should -BeExactly $expectedReason }
    Should -Invoke Invoke-DocsOnlyGitExe -Exactly -Times ([int]$row.git_calls) -Scope It
    Should -Invoke Invoke-DocsOnlyGhExe -Exactly -Times 0 -Scope It
    $script:SessionCalls | Should -Be ([int]$row.session_root_calls) -Because 'the -GetSessionRoot fake count is recorded per entry'
    $reached = @($row.stages_reached)
    $joined = @($script:GitCalls | ForEach-Object { $_ -join ' ' })
    @($joined | Where-Object { $_ -match '(^| )fetch( |$)' }).Count | Should -Be 0 -Because 'the leg never fetches'
    if ($reached -ccontains 'listing') { @($joined | Where-Object { $_ -ceq 'worktree list --porcelain' }).Count | Should -Be 1 }
    if ($reached -ccontains 'M') { @($joined | Where-Object { $_ -ceq 'rev-parse -q --verify MERGE_HEAD' }).Count | Should -Be 1 }
    if ($reached -ccontains 'P') { @($joined | Where-Object { $_.StartsWith('rev-parse --verify refs/remotes/origin/') }).Count | Should -Be 1 }
    if ($reached -ccontains 'L3') { @($joined | Where-Object { $_.StartsWith('cat-file -p ') }).Count | Should -Be 1 }
    $reviewCalls = @($joined | Where-Object { $_.StartsWith('merge-base ') -or $_.StartsWith('diff ') }).Count
    if ($reviewCalls -gt 0) { $reached | Should -Contain 'R' }
}

function Register-DirectLegMock {
    # Set the counting reader fakes, answer git from the selected entry, and refuse every gh call.
    $script:GetSessionRoot = { $script:SessionCalls++; return [string]$script:Row.session_root }
    $script:ReadEpic = {
        param($Root)
        $script:ReaderCalls++
        if ($script:Row.reader_throws.epic) { throw [string]$script:Row.reader_throws.epic }
        if ($script:EpicTexts.ContainsKey([string]$Root)) { return $script:EpicTexts[[string]$Root] }
        return $null
    }
    $script:ReadChild = {
        param($Root)
        $script:ReaderCalls++
        if ($script:Row.reader_throws.child) { throw [string]$script:Row.reader_throws.child }
        if ($script:ChildTexts.ContainsKey([string]$Root)) { return $script:ChildTexts[[string]$Root] }
        return $null
    }

    Mock Invoke-DocsOnlyGhExe { throw 'Invoke-DocsOnlyGhExe must not be called by the direct-merge leg (AC-7).' }
    Mock Invoke-DocsOnlyGitExe {
        $script:GitCalls.Add([string[]]$GitArgs)
        $git = $script:Row.git
        if ($GitArgs[0] -ceq 'worktree') {
            if ($script:Row.worktree_listing.no_result) { return $null }
            return [pscustomobject]@{ ExitCode = [int]$script:Row.worktree_listing.exit; Output = [string]$script:Row.worktree_listing.text }
        }
        if ($GitArgs -ccontains 'MERGE_HEAD') { return [pscustomobject]@{ ExitCode = [int]$git.merge_head_exit; Output = '' } }
        if (@($GitArgs | Where-Object { $_.StartsWith('refs/remotes/origin/') }).Count -gt 0) {
            if ($git.pushed_head_throw) { throw [string]$git.pushed_head_throw }
            return [pscustomobject]@{ ExitCode = [int]$git.pushed_head_exit; Output = [string]$git.pushed_head_output }
        }
        if ($GitArgs[0] -ceq 'merge-base') { return [pscustomobject]@{ ExitCode = [int]$git.ancestry_exit; Output = '' } }
        if ($GitArgs[0] -ceq 'diff') { return [pscustomobject]@{ ExitCode = [int]$git.diff_exit; Output = [string]$git.diff_output } }
        if ($GitArgs[0] -ceq 'cat-file') { return [pscustomobject]@{ ExitCode = [int]$git.evidence_exit; Output = [string]$git.evidence_text } }
        return [pscustomobject]@{ ExitCode = 1; Output = '' }
    }
}
