#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Texts with more than one direct merge or pull through the direct leg of both epic merge gates
    (issue #1367), rows DM-01 to DM-03.

.DESCRIPTION
    Rule G3 of the issue #1367 spec: when the first evaluation does not apply and the text holds more
    than one git merge or git pull, each of them with another target is evaluated alone, and the
    first evaluation that applies decides. The last command of each DM-01 text is denied alone.

    /plain is a worktree on a feature branch and /int is a worktree on a fast-mode integration
    branch. Each DM-01 and DM-02 text runs through the leg and through the full gate. The readers and
    the worktree listing are in-memory fakes. No row starts a process, runs git or gh, or writes a
    file; every text is data for the decision functions.
#>

BeforeDiscovery {
    $lf = "`n"
    $child = 'a' * 40
    $plain = [ordered]@{ '/synthetic/session' = 'main'; '/plain' = 'feature/x'; '/int' = 'epic/demo-integration' }
    $shallow = [ordered]@{ '/a/b/c' = 'feature/c'; '/a/b/int' = 'feature/int'; '/int' = 'epic/demo-integration' }
    $newRow = {
        param([string] $Name, [string] $Text, [string] $Session = '/synthetic/session', $Listing = $plain)
        @{ Name = $Name; Text = $Text; Session = $Session; Listing = $Listing }
    }
    $script:DeniedRows = @(
        & $newRow 'two merges, semicolon' "git -C /plain merge x; git -C /int merge --no-ff $child"
        & $newRow 'two merges, 2 before LF' "git -C /plain merge x\\${lf}git -C /int merge --no-ff $child"
        & $newRow 'two pulls, semicolon' 'git -C /plain pull; git -C /int pull origin feature/y'
        & $newRow 'two pulls, 2 before LF' "git -C /plain pull\\${lf}git -C /int pull origin feature/y"
        & $newRow 'relative and absolute target under a shallow root' "git -C ../int merge x; git -C /int merge --no-ff $child" '/a/b/c' $shallow
        & $newRow 'readable, then unreadable target' 'git -C /plain merge x; git -C $B merge y' '/int'
    )
    $script:AdmittedRows = @(
        & $newRow 'feature merge, then a merge of main into the integration branch' 'git -C /plain merge x; git -C /int merge origin/main'
        & $newRow 'two merges in one feature worktree' 'git -C /plain merge a && git -C /plain merge b'
        & $newRow 'two pulls in one feature worktree' 'git -C /plain pull; git -C /plain pull'
        & $newRow 'two pulls in the session worktree' 'git pull; git pull'
        & $newRow 'feature pull, then a pull of the upstream into the integration branch' 'git -C /plain pull; git -C /int pull'
    )
    $script:SingleCallRows = @(
        & $newRow 'two merges of one target' 'git -C /plain merge a; git -C /plain merge b'
        & $newRow 'two unreadable targets' 'git -C $A merge x; git -C $B merge y' '/plain'
    )
}

Describe 'direct leg with more than one target, <Runtime> copy (issue #1367)' -ForEach @(
    @{ Runtime = 'claude' }
    @{ Runtime = 'codex' }
) {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        . (Join-Path $script:RepoRoot ".$Runtime/hooks/enforce-epic-merge-gate.ps1")
        . (Join-Path $script:RepoRoot ".$Runtime/hooks/enforce-epic-merge-gate-direct.ps1")
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        Import-Module (Resolve-Path (Join-Path $PSScriptRoot '../../../.claude/lib/worktree-resolution/WorktreeItemResolution.psm1')).Path -ErrorAction Stop
        Import-Module (Resolve-Path (Join-Path $PSScriptRoot '../../../.claude/lib/worktree-resolution/WorktreeRunResolution.psm1')).Path -ErrorAction Stop
        Mock Get-WorktreeItemCheckpointText -ModuleName WorktreeItemResolution { $null }
        Mock Get-WorktreeItemLiveRoot -ModuleName WorktreeItemResolution { $null }
        Mock Get-WorktreeRunCheckpointText -ModuleName WorktreeRunResolution { $null }

        $script:Prefix = 'EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: '
        $script:EpicText = '{"route_id":"epic","fast_mode":true,"child_ci":"integration_only","integration_branch":"epic/demo-integration","features":[]}'
        $script:Session = $null
        $script:ListingText = ''
        $script:SessionCalls = 0
        $script:GetSessionRoot = { $script:SessionCalls++; $script:Session }
        $script:ReadEpic = { param($Root) if ($Root -ceq '/int') { $script:EpicText } }
        $script:ReadNone = { param($Root) $null = $Root }

        Mock Invoke-DocsOnlyGhExe { throw 'The direct leg must not start gh.' }
        Mock Invoke-DocsOnlyGitExe { [pscustomobject]@{ ExitCode = 1; Output = '' } }
        Mock Invoke-DocsOnlyGitExe -ParameterFilter { ($GitArgs -join ' ') -ceq 'worktree list --porcelain' } -MockWith { [pscustomobject]@{ ExitCode = 0; Output = $script:ListingText } }
        # Only the Claude gate has these read seams; the Codex gate receives its readers as arguments.
        if (Get-Command Get-ChildOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Mock Get-ChildOrchestratorCheckpointContent { $null } }
        if (Get-Command Get-ParallelOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Mock Get-ParallelOrchestratorCheckpointContent { $null } }
        if (Get-Command Get-EpicOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Mock Get-EpicOrchestratorCheckpointContent { $null } }

        function Initialize-DirectRow {
            # Select the session root and the worktree listing of one row.
            param([Parameter(Mandatory)][string] $Session, [Parameter(Mandatory)] $Listing)
            $script:Session = $Session
            $script:SessionCalls = 0
            $script:ListingText = @(foreach ($root in $Listing.Keys) { "worktree $root`nHEAD $('b' * 40)`nbranch refs/heads/$($Listing[$root])`n" }) -join "`n"
        }

        function Invoke-DirectRowLeg {
            # Run the leg on one text with the fakes.
            param([Parameter(Mandatory)][string] $Text)
            return Get-EpicMergeGateDirectMergeDecision -CommandText $Text -GetSessionRoot $script:GetSessionRoot -ReadEpicCheckpointText $script:ReadEpic -ReadChildCheckpointText $script:ReadNone -ReadPlannerCheckpointText $script:ReadNone
        }

        function Invoke-DirectRowGate {
            # Run the full gate of the runtime on one text and return its decision and reason.
            param([Parameter(Mandatory)][string] $Runtime, [Parameter(Mandatory)][string] $Text)
            $raw = @{ session_id = 's'; tool_name = 'Bash'; tool_input = @{ command = $Text } } | ConvertTo-Json -Compress
            $decision = if ($Runtime -ceq 'claude') {
                Invoke-EpicMergeGateDecision -ToolInputRaw $raw
            } else {
                Invoke-CodexEpicMergeDecision -PayloadRaw $raw -ChildCheckpointRaw '' -EpicCheckpointRaw '' -RepositoryRoot $script:Session -ReadEpicCheckpointText $script:ReadEpic -ReadChildCheckpointText $script:ReadNone -ReadPlannerCheckpointText $script:ReadNone
            }
            if ($null -eq $decision) { return [pscustomobject]@{ Decision = 'allow'; Reason = '' } }
            return [pscustomobject]@{ Decision = [string]$decision.hookSpecificOutput.permissionDecision; Reason = [string]$decision.hookSpecificOutput.permissionDecisionReason }
        }
    }

    BeforeEach {
        if ($Runtime -ceq 'claude') {
            Mock Get-EpicMergeGateSessionWorktreeRoot { $script:Session }
            Mock Get-EpicOrchestratorCheckpointContent { if (([string]$Path).Replace([char]92, '/') -clike '/int/*orchestrator-state.json') { $script:EpicText } }
        }
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    It 'DM-01 the leg denies <Name>' -ForEach $script:DeniedRows {
        Initialize-DirectRow -Session $Session -Listing $Listing

        $result = Invoke-DirectRowLeg -Text $Text

        $result.Applies | Should -BeTrue
        $result.Allowed | Should -BeFalse
        $result.Reason.StartsWith($script:Prefix, [System.StringComparison]::Ordinal) | Should -BeTrue -Because $result.Reason
    }

    It 'DM-01 the full gate denies <Name>' -ForEach $script:DeniedRows {
        Initialize-DirectRow -Session $Session -Listing $Listing

        $result = Invoke-DirectRowGate -Runtime $Runtime -Text $Text

        $result.Decision | Should -Be 'deny'
        $result.Reason.StartsWith($script:Prefix, [System.StringComparison]::Ordinal) | Should -BeTrue -Because $result.Reason
    }

    It 'DM-02 the leg does not apply to <Name>' -ForEach $script:AdmittedRows {
        Initialize-DirectRow -Session $Session -Listing $Listing

        $result = Invoke-DirectRowLeg -Text $Text

        $result.Applies | Should -BeFalse -Because "reason: $($result.Reason)"
    }

    It 'DM-02 the full gate admits <Name>' -ForEach $script:AdmittedRows {
        Initialize-DirectRow -Session $Session -Listing $Listing

        $result = Invoke-DirectRowGate -Runtime $Runtime -Text $Text

        $result.Decision | Should -Be 'allow' -Because $result.Reason
    }

    It 'DM-03 reads the listing and the session root once for <Name>' -ForEach $script:SingleCallRows {
        Initialize-DirectRow -Session $Session -Listing $Listing

        $result = Invoke-DirectRowLeg -Text $Text

        $result.Applies | Should -BeFalse -Because "reason: $($result.Reason)"
        Should -Invoke Invoke-DocsOnlyGitExe -Exactly -Times 1 -Scope It -ParameterFilter { ($GitArgs -join ' ') -ceq 'worktree list --porcelain' }
        $script:SessionCalls | Should -Be 1
    }
}
