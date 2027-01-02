#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Nested worktrees and unreadable run checkpoints in the standalone removal branch (issue #1298, F1 and F2).

.DESCRIPTION
    Each decision row starts from a merged, clean standalone worktree that the branch allows, and adds
    one registered inner worktree or one defective checkpoint. The adapter seams and the two state
    seams are mocked in memory. One row per checkpoint kind runs the real run-record resolver with
    mocked checkpoint text. No row writes a file or starts git, and every root is a synthetic
    forward-slash path.
#>

Describe 'enforce-worktree-removal-gate-standalone.ps1 state checks' {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
        Import-Module (Join-Path $script:RepoRoot '.claude/lib/worktree-resolution/WorktreeRunRecordPath.psm1') -ErrorAction Stop
        Import-Module (Join-Path $script:RepoRoot '.claude/lib/worktree-resolution/WorktreeRunResolution.psm1') -ErrorAction Stop
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        . (Join-Path $script:RepoRoot '.claude/hooks/enforce-worktree-removal-gate-planner.ps1')
        Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' -Surface 'Claude'

        $script:Main = '/synthetic-worktrees/main'
        $script:Target = '/synthetic-worktrees/standalone-a'
        $script:Inner = '/synthetic-worktrees/standalone-a/.claude/worktrees/agent-inner'
        $script:Checkpoint = '{"pr_gate":{"pr_number":4321},"pr_merge":{"merge_commit_sha":"' + ('a' * 40) + '","target_branch":"main"}}'
        $script:BaseListing = @('worktree /synthetic-worktrees/main', 'branch refs/heads/main', '', "worktree $($script:Target)", 'branch refs/heads/feature/standalone-a', '')

        function Get-StatePath {
            # The path of one run checkpoint beneath a root.
            param([string] $Kind, [string] $Root = '/synthetic-worktrees/main')
            return "$Root/artifacts/orchestration/$Kind-orchestrator-state.json"
        }

        function Get-StandaloneStateDecision {
            # Decide the target with a plain command.
            return Get-StandaloneWorktreeRemovalTargetDecision -WorktreePath $script:Target -SessionRoot $script:Main -CommandText "git worktree remove $($script:Target)"
        }
    }

    BeforeEach {
        $script:Listing = $script:BaseListing
        $script:LiveRoot = @('/synthetic-worktrees/main', '/synthetic-worktrees/standalone-a')
        $script:State = @{}
        $script:QueryStatus = 'NoTarget'
        $script:GitCalls = [System.Collections.Generic.List[string]]::new()
        Mock Get-StandaloneWorktreeCheckpointText { $script:Checkpoint }
        Mock Invoke-StandaloneWorktreeGitExe {
            param([string[]] $GitArgs)
            $script:GitCalls.Add($GitArgs -join ' ')
            [pscustomobject]@{ ExitCode = 0; Output = $(if ($GitArgs[2] -eq 'worktree') { $script:Listing } else { @() }) }
        }
        Mock Get-RemovalGateLiveRoot { $script:LiveRoot }
        Mock Get-RemovalGateStateRead { if ($script:State.ContainsKey($Path)) { $script:State[$Path] } else { [pscustomobject]@{ Presence = 'Absent'; Text = $null } } }
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    Context 'registered worktrees inside the target' {
        BeforeEach { Mock Resolve-StandaloneWorktreeRunRecord { [pscustomobject]@{ Status = $script:QueryStatus } } }

        It 'refuses IN_USE and names the inner worktree' {
            $script:Listing = $script:BaseListing + @("worktree $($script:Inner)", 'branch refs/heads/inner', '')
            $decision = Get-StandaloneStateDecision
            $decision.Outcome | Should -BeExactly 'Refuse'
            $decision.Code | Should -BeExactly 'IN_USE'
            $decision.Detail | Should -BeExactly "the worktree contains the registered worktree '$($script:Inner)'"
        }
        It 'refuses for a <State> inner worktree' -ForEach @(
            @{ State = 'clean'; Lines = @('branch refs/heads/inner') }
            @{ State = 'locked'; Lines = @('branch refs/heads/inner', 'locked claude agent agent-inner (pid 4242 start 99)') }
            @{ State = 'prunable'; Lines = @('branch refs/heads/inner', 'prunable gitdir file points to non-existent location') }
            @{ State = 'bare'; Lines = @('bare') }
        ) {
            $script:Listing = $script:BaseListing + @("worktree $($script:Inner)") + $Lines + @('')
            $decision = Get-StandaloneStateDecision
            $decision.Outcome | Should -BeExactly 'Refuse'
            $decision.Detail | Should -BeLike "*'$($script:Inner)'"
        }
        It 'allows a target with sibling worktrees only' {
            $script:Listing = $script:BaseListing + @('worktree /synthetic-worktrees/standalone-b', 'branch refs/heads/b', '', 'worktree /synthetic-worktrees/main/.claude/worktrees/agent-c', 'branch refs/heads/c', '')
            (Get-StandaloneStateDecision).Outcome | Should -BeExactly 'Allow'
        }
        It 'allows a target whose sibling shares its name prefix' {
            $script:Listing = $script:BaseListing + @('worktree /synthetic-worktrees/standalone-a-2', 'branch refs/heads/a2', '')
            (Get-StandaloneStateDecision).Outcome | Should -BeExactly 'Allow'
        }
        It 'starts no git on a target with an inner worktree' {
            $script:Listing = $script:BaseListing + @("worktree $($script:Inner)", 'branch refs/heads/inner', '')
            (Get-StandaloneStateDecision).Outcome | Should -BeExactly 'Refuse'
            @($script:GitCalls) | Should -Be @('-C /synthetic-worktrees/main worktree list --porcelain')
        }
    }

    Context 'real run-record resolver' {
        It 'refuses RUN_RECORDED through the real resolver for a truncated <Kind> checkpoint' -ForEach @(@{ Kind = 'epic'; Text = '{"route_id":"epic","features":[{"pr_num' }, @{ Kind = 'parallel'; Text = '{"route_id":"parallel","items":[{"pr_number":4321,"merge_stat' }) {
            # Only the reads beneath the resolver are mocked; the four queries themselves are real.
            $script:TruncatedPath = Get-StatePath $Kind
            $script:TruncatedText = $Text
            $script:State[$script:TruncatedPath] = [pscustomobject]@{ Presence = 'Present'; Text = $Text }
            Mock Get-WorktreeItemLiveRoot -ModuleName WorktreeRunResolution { , [string[]] @('/synthetic-worktrees/main', '/synthetic-worktrees/standalone-a') }
            Mock Get-WorktreeRunMainCheckoutRoot -ModuleName WorktreeRunResolution { '/synthetic-worktrees/main' }
            Mock Get-WorktreeRunCheckpointText -ModuleName WorktreeRunResolution { if (($Path -replace '\\', '/') -ceq $script:TruncatedPath) { $script:TruncatedText } else { $null } }
            $decision = Get-StandaloneStateDecision
            $decision.Outcome | Should -BeExactly 'Refuse'
            $decision.Code | Should -BeExactly 'RUN_RECORDED'
            $decision.Detail | Should -BeExactly "the checkpoint '$($script:TruncatedPath)' cannot be read as a JSON object"
            Should -Invoke Get-WorktreeRunCheckpointText -ModuleName WorktreeRunResolution -ParameterFilter { ($Path -replace '\\', '/') -ceq $script:TruncatedPath } -Times 2 -Exactly
        }
    }

    Context 'run checkpoints that cannot be read' {
        BeforeEach { Mock Resolve-StandaloneWorktreeRunRecord { [pscustomobject]@{ Status = $script:QueryStatus } } }

        It 'refuses RUN_RECORDED and names the file for <Text> text' -ForEach @(
            @{ Text = 'null'; Value = $null }
            @{ Text = 'empty'; Value = '' }
            @{ Text = 'array'; Value = '[{"route_id":"parallel"}]' }
            @{ Text = 'scalar'; Value = '5' }
            @{ Text = 'JSON null'; Value = 'null' }
        ) {
            $script:State[(Get-StatePath 'parallel')] = [pscustomobject]@{ Presence = 'Present'; Text = $Value }
            $decision = Get-StandaloneStateDecision
            $decision.Outcome | Should -BeExactly 'Refuse'
            $decision.Code | Should -BeExactly 'RUN_RECORDED'
            $decision.Detail | Should -BeExactly "the checkpoint '$(Get-StatePath 'parallel')' cannot be read as a JSON object"
        }
        It 'refuses for a truncated checkpoint below the second live root' {
            $script:LiveRoot = @('/synthetic-worktrees/main', '/synthetic-worktrees/coord')
            $script:State[(Get-StatePath 'epic' '/synthetic-worktrees/coord')] = [pscustomobject]@{ Presence = 'Present'; Text = '{"route_id":' }
            $decision = Get-StandaloneStateDecision
            $decision.Outcome | Should -BeExactly 'Refuse'
            $decision.Code | Should -BeExactly 'RUN_RECORDED'
            $decision.Detail | Should -BeLike "*'/synthetic-worktrees/coord/artifacts/orchestration/epic-orchestrator-state.json'*"
        }
        It 'refuses RUN_RECORDED when the presence is Unknown' {
            $script:State[(Get-StatePath 'epic')] = [pscustomobject]@{ Presence = 'Unknown'; Text = $null }
            $decision = Get-StandaloneStateDecision
            $decision.Code | Should -BeExactly 'RUN_RECORDED'
            $decision.Detail | Should -BeExactly "the checkpoint '$(Get-StatePath 'epic')' cannot be read as a JSON object"
        }
        It 'allows when every run checkpoint is absent' {
            (Get-StandaloneStateDecision).Outcome | Should -BeExactly 'Allow'
            foreach ($kind in 'epic', 'parallel') {
                foreach ($root in $script:LiveRoot) { Should -Invoke Get-RemovalGateStateRead -ParameterFilter { $Path -ceq (Get-StatePath $kind $root) } }
            }
        }
        It 'allows with readable run checkpoints that do not record the target' {
            foreach ($kind in 'epic', 'parallel') { $script:State[(Get-StatePath $kind)] = [pscustomobject]@{ Presence = 'Present'; Text = '{"items":[],"features":[]}' } }
            (Get-StandaloneStateDecision).Outcome | Should -BeExactly 'Allow'
        }
        It 'refuses when the live-root listing is <Case>' -ForEach @(@{ Case = 'empty'; Roots = @() }, @{ Case = 'blank'; Roots = @('', ' ') }, @{ Case = 'thrown'; Roots = $null }) {
            $script:CaseRoots = $Roots
            Mock Get-RemovalGateLiveRoot { if ($null -eq $script:CaseRoots) { throw 'git could not list the worktrees' } else { $script:CaseRoots } }
            $decision = Get-StandaloneStateDecision
            $decision.Code | Should -BeExactly 'RUN_RECORDED'
            $decision.Detail | Should -BeExactly 'the live worktree roots could not be listed'
        }
        It 'decides <Outcome> for a listed root outside the live set with a <Presence> checkpoint' -ForEach @(@{ Outcome = 'Refuse'; Presence = 'Present' }, @{ Outcome = 'Refuse'; Presence = 'Unknown' }, @{ Outcome = 'Allow'; Presence = 'Absent' }) {
            $script:Listing = $script:BaseListing + @('worktree /synthetic-worktrees/offline', 'branch refs/heads/offline', '')
            $path = Get-StatePath 'parallel' '/synthetic-worktrees/offline'
            $script:State[$path] = [pscustomobject]@{ Presence = $Presence; Text = '{"items":[]}' }
            $decision = Get-StandaloneStateDecision
            $decision.Outcome | Should -BeExactly $Outcome
            if ($Outcome -eq 'Refuse') { $decision.Detail | Should -BeExactly "the checkpoint '$path' lies below a worktree root that the record queries did not examine" }
        }
        It 'keeps the recorded text and skips the state check when a query resolves' {
            $script:QueryStatus = 'Resolved'
            $decision = Get-StandaloneStateDecision
            $decision.Code | Should -BeExactly 'RUN_RECORDED'
            $decision.Detail | Should -BeExactly 'an epic or parallel checkpoint records pull request 4321 or the worktree, or could not be resolved'
            Should -Invoke Get-RemovalGateStateRead -Times 0 -Exactly
            Should -Invoke Get-RemovalGateLiveRoot -Times 0 -Exactly
        }
    }
}

Describe 'removal gate state seams' {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
        Import-Module (Join-Path $script:RepoRoot '.claude/lib/worktree-resolution/WorktreeRunRecordPath.psm1') -ErrorAction Stop
        Import-Module (Join-Path $script:RepoRoot '.claude/lib/worktree-resolution/WorktreeRunResolution.psm1') -ErrorAction Stop
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        . (Join-Path $script:RepoRoot '.claude/hooks/enforce-worktree-removal-gate-planner.ps1')
        # The run seam is mocked directly: naming it in the helper would also mock the state seams under test.
        Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot' -Surface 'Claude'
        Mock Get-WorktreeRunCheckpointText -ModuleName WorktreeRunResolution -MockWith { $null }
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    It 'presence is <Expected> for <Case>' -ForEach @(
        @{ Expected = 'Present'; Case = 'a tracked file'; Relative = 'CLAUDE.md' }
        @{ Expected = 'Absent'; Case = 'a missing file'; Relative = 'no-such-file-1298.json' }
        @{ Expected = 'Absent'; Case = 'a missing directory'; Relative = 'no-such-directory-1298/state.json' }
        @{ Expected = 'Unknown'; Case = 'an invalid path'; Relative = "state`0.json" }
    ) {
        Get-RemovalGateStatePresence -Path "$($script:RepoRoot)/$Relative" | Should -BeExactly $Expected
    }

    It 'reads text only when the presence is Present' {
        Mock Get-WorktreeRunCheckpointText { '{"items":[]}' }
        foreach ($presence in 'Absent', 'Unknown') {
            $script:SeamPresence = $presence
            Mock Get-RemovalGateStatePresence { $script:SeamPresence }
            $read = Get-RemovalGateStateRead -Path '/synthetic-worktrees/main/state.json'
            $read.Presence | Should -BeExactly $presence
            $read.Text | Should -BeNullOrEmpty
        }
        Should -Invoke Get-WorktreeRunCheckpointText -Times 0 -Exactly
        Mock Get-RemovalGateStatePresence { 'Present' }
        (Get-RemovalGateStateRead -Path '/synthetic-worktrees/main/state.json').Text | Should -BeExactly '{"items":[]}'
        Should -Invoke Get-WorktreeRunCheckpointText -Times 1 -Exactly
    }

    It 'live-root seam unwraps the module result' {
        Mock Get-WorktreeItemLiveRoot { , [string[]] @('/synthetic-worktrees/main', '/synthetic-worktrees/standalone-a') }
        $roots = @(Get-RemovalGateLiveRoot -SessionRoot '/synthetic-worktrees/main')
        $roots.Count | Should -Be 2
        $roots[1] | Should -BeExactly '/synthetic-worktrees/standalone-a'
    }
}
