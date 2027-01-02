#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Pushes to main beside merges and pulls through the direct leg of the Codex epic merge gate
    (issue #1367), rows DP-01 to DP-04.

.DESCRIPTION
    Rule G3 of the issue #1367 spec: when the first evaluation does not apply, each push to main is
    also evaluated alone. Every DP-01 text holds a push to main from a fast-mode epic worktree, which
    is denied alone (DP-04).

    /plain is a worktree on a feature branch, /int is a worktree on a fast-mode integration branch,
    and the session worktree is on main. Each DP-01, DP-02, and DP-04 text runs through the leg and
    through the full gate. The readers and the worktree listing are in-memory fakes. No row starts a
    process, runs git or gh, or writes a file; every text is data for the decision functions.
#>

BeforeDiscovery {
    $lf = "`n"
    $push = 'git -C /int push origin HEAD:main'
    $pushAll = 'git -C /int push --all origin'
    $merge = 'git -C /plain merge x'
    $pull = 'git -C /plain pull'
    $unreadable = 'git -C $B merge y'
    $mergeMain = 'git -C /int merge origin/main'
    $pushChild = 'git -C /plain push origin feature/x'
    $pushIntegration = 'git -C /int push origin epic/demo-integration'
    $pushPlain = 'git -C /plain push origin main'
    $newRow = { param([string] $Name, [string] $Text) @{ Name = $Name; Text = $Text } }

    $script:DeniedRows = @(
        foreach ($p in @{ Form = 'HEAD:main'; Text = $push }, @{ Form = '--all'; Text = $pushAll }) {
            foreach ($o in @{ Word = 'merge'; Text = $merge }, @{ Word = 'pull'; Text = $pull }) {
                & $newRow "push $($p.Form) before a plain $($o.Word)" "$($p.Text); $($o.Text)"
                & $newRow "push $($p.Form) after a plain $($o.Word)" "$($o.Text); $($p.Text)"
            }
        }
        & $newRow 'push before a merge with an unreadable target' "$push; $unreadable"
        & $newRow 'push after a merge with an unreadable target' "$unreadable; $push"
        & $newRow 'push after a plain push to main' "$pushPlain; $push"
        & $newRow 'push after a plain merge and a merge of main into the integration branch' "$merge; $mergeMain; $push"
        foreach ($t in @{ Place = 'a comment'; Text = ' # note' }, @{ Place = 'an option value'; Text = ' -o x' }, @{ Place = 'a redirection target'; Text = ' 2> log' }) {
            & $newRow "push, 2 before LF after $($t.Place), plain merge" "$push$($t.Text)\\$lf$merge"
            & $newRow "push, 2 before LF after $($t.Place), plain pull" "$push$($t.Text)\\$lf$pull"
        }
        & $newRow 'push --all, 2 before LF after a comment, plain merge' "$pushAll # note\\$lf$merge"
        & $newRow 'push --all, 2 before LF after a comment, plain pull' "$pushAll # note\\$lf$pull"
        & $newRow 'push, 2 before LF after a comment, merge with an unreadable target' "$push # note\\$lf$unreadable"
    )
    $script:AdmittedRows = @(
        & $newRow 'feature branch push before a plain merge' "$pushChild; $merge"
        & $newRow 'feature branch push after a plain merge' "$merge; $pushChild"
        & $newRow 'integration branch push before a plain merge' "$pushIntegration; $merge"
        & $newRow 'integration branch push after a plain merge' "$merge; $pushIntegration"
        & $newRow 'plain push to main before a plain merge' "$pushPlain; $merge"
        & $newRow 'plain push to main after a plain merge' "$merge; $pushPlain"
    )
    $script:CallRows = @(
        @{ Name = 'a feature branch push beside a plain merge'; Text = "$pushChild; $merge"; Calls = 1 }
        @{ Name = 'a plain push to main beside a plain merge'; Text = "$pushPlain; $merge"; Calls = 1 }
        @{ Name = 'two merge targets and an integration branch push'; Text = "$merge; $mergeMain; $pushIntegration"; Calls = 2 }
    )
    $script:SingleRows = @(
        & $newRow 'a push to main from the fast-mode worktree' $push
        & $newRow 'a merge in the fast-mode worktree' "git -C /int merge --no-ff $('a' * 40)"
    )
}

Describe 'Codex direct leg with a push to main beside other commands (issue #1367)' {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        . (Join-Path $script:RepoRoot '.codex/hooks/enforce-epic-merge-gate.ps1')
        . (Join-Path $script:RepoRoot '.codex/hooks/enforce-epic-merge-gate-direct.ps1')
        . (Join-Path $PSScriptRoot '../claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1')
        Import-Module (Resolve-Path (Join-Path $PSScriptRoot '../../../.claude/lib/worktree-resolution/WorktreeItemResolution.psm1')).Path -ErrorAction Stop
        Import-Module (Resolve-Path (Join-Path $PSScriptRoot '../../../.claude/lib/worktree-resolution/WorktreeRunResolution.psm1')).Path -ErrorAction Stop
        Mock Get-WorktreeItemCheckpointText -ModuleName WorktreeItemResolution { $null }
        Mock Get-WorktreeItemLiveRoot -ModuleName WorktreeItemResolution { $null }
        Mock Get-WorktreeRunCheckpointText -ModuleName WorktreeRunResolution { $null }

        $script:Prefix = 'EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: '
        $script:EpicText = '{"route_id":"epic","fast_mode":true,"child_ci":"integration_only","integration_branch":"epic/demo-integration","features":[]}'
        $script:Session = '/synthetic/session'
        $script:Listing = [ordered]@{ '/synthetic/session' = 'main'; '/plain' = 'feature/x'; '/int' = 'epic/demo-integration' }
        $script:ListingText = @(foreach ($root in $script:Listing.Keys) { "worktree $root`nHEAD $('b' * 40)`nbranch refs/heads/$($script:Listing[$root])`n" }) -join "`n"
        $script:SessionCalls = 0
        $script:GetSessionRoot = { $script:SessionCalls++; $script:Session }
        $script:ReadEpic = { param($Root) if ($Root -ceq '/int') { $script:EpicText } }
        $script:ReadNone = { param($Root) $null = $Root }

        Mock Invoke-DocsOnlyGhExe { throw 'The direct leg must not start gh.' }
        Mock Invoke-DocsOnlyGitExe { [pscustomobject]@{ ExitCode = 1; Output = '' } }
        Mock Invoke-DocsOnlyGitExe -ParameterFilter { ($GitArgs -join ' ') -ceq 'worktree list --porcelain' } -MockWith { [pscustomobject]@{ ExitCode = 0; Output = $script:ListingText } }
        # The Codex gate receives its readers as arguments; a seam that another file loaded stays inert.
        if (Get-Command Get-ChildOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Mock Get-ChildOrchestratorCheckpointContent { $null } }
        if (Get-Command Get-ParallelOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Mock Get-ParallelOrchestratorCheckpointContent { $null } }
        if (Get-Command Get-EpicOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Mock Get-EpicOrchestratorCheckpointContent { $null } }

        function Invoke-MainPushLeg {
            # Run the leg on one text with the fakes.
            param([Parameter(Mandatory)][string] $Text)
            return Get-EpicMergeGateDirectMergeDecision -CommandText $Text -GetSessionRoot $script:GetSessionRoot -ReadEpicCheckpointText $script:ReadEpic -ReadChildCheckpointText $script:ReadNone -ReadPlannerCheckpointText $script:ReadNone
        }

        function Invoke-MainPushGate {
            # Run the full gate on one text and return its decision and reason.
            param([Parameter(Mandatory)][string] $Text)
            $raw = @{ session_id = 's'; tool_name = 'Bash'; tool_input = @{ command = $Text } } | ConvertTo-Json -Compress
            $decision = Invoke-CodexEpicMergeDecision -PayloadRaw $raw -ChildCheckpointRaw '' -EpicCheckpointRaw '' -RepositoryRoot $script:Session -ReadEpicCheckpointText $script:ReadEpic -ReadChildCheckpointText $script:ReadNone -ReadPlannerCheckpointText $script:ReadNone
            if ($null -eq $decision) { return [pscustomobject]@{ Decision = 'allow'; Reason = '' } }
            return [pscustomobject]@{ Decision = [string]$decision.hookSpecificOutput.permissionDecision; Reason = [string]$decision.hookSpecificOutput.permissionDecisionReason }
        }
    }

    BeforeEach {
        $script:SessionCalls = 0
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    It 'DP-01 the leg denies <Name>' -ForEach $script:DeniedRows {
        $result = Invoke-MainPushLeg -Text $Text

        $result.Applies | Should -BeTrue
        $result.Allowed | Should -BeFalse
        $result.Reason.StartsWith($script:Prefix + 'stage X (main push)', [System.StringComparison]::Ordinal) | Should -BeTrue -Because $result.Reason
    }

    It 'DP-01 the full gate denies <Name>' -ForEach $script:DeniedRows {
        $result = Invoke-MainPushGate -Text $Text

        $result.Decision | Should -Be 'deny'
        $result.Reason.StartsWith($script:Prefix + 'stage X (main push)', [System.StringComparison]::Ordinal) | Should -BeTrue -Because $result.Reason
    }

    It 'DP-02 the leg does not apply to <Name>' -ForEach $script:AdmittedRows {
        $result = Invoke-MainPushLeg -Text $Text

        $result.Applies | Should -BeFalse -Because "reason: $($result.Reason)"
    }

    It 'DP-02 the full gate admits <Name>' -ForEach $script:AdmittedRows {
        $result = Invoke-MainPushGate -Text $Text

        $result.Decision | Should -Be 'allow' -Because $result.Reason
    }

    It 'DP-03 reads the listing and the session root <Calls> time(s) for <Name>' -ForEach $script:CallRows {
        $result = Invoke-MainPushLeg -Text $Text

        $result.Applies | Should -BeFalse -Because "reason: $($result.Reason)"
        Should -Invoke Invoke-DocsOnlyGitExe -Exactly -Times $Calls -Scope It -ParameterFilter { ($GitArgs -join ' ') -ceq 'worktree list --porcelain' }
        $script:SessionCalls | Should -Be $Calls
    }

    It 'DP-04 the leg and the full gate deny <Name> alone' -ForEach $script:SingleRows {
        $leg = Invoke-MainPushLeg -Text $Text
        $gate = Invoke-MainPushGate -Text $Text

        $leg.Applies | Should -BeTrue
        $leg.Allowed | Should -BeFalse
        $leg.Reason.StartsWith($script:Prefix, [System.StringComparison]::Ordinal) | Should -BeTrue -Because $leg.Reason
        $gate.Decision | Should -Be 'deny'
        $gate.Reason.StartsWith($script:Prefix, [System.StringComparison]::Ordinal) | Should -BeTrue -Because $gate.Reason
    }
}
