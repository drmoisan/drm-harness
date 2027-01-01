#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Standalone allow branch of the Claude epic worktree-removal gate (issue #1298).

.DESCRIPTION
    Drives Invoke-EpicWorktreeRemovalGateDecision with every read and git seam of the planner and
    standalone adapters mocked in memory. No row reads or writes a file or starts git; roots are
    synthetic forward-slash paths without a drive letter.
#>

Describe 'enforce-epic-worktree-removal-gate.ps1 standalone branch' {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        . (Join-Path $script:RepoRoot '.claude/hooks/enforce-epic-worktree-removal-gate.ps1')
        . (Join-Path $script:RepoRoot '.claude/hooks/enforce-worktree-removal-gate-planner.ps1')
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' -Surface 'Claude'
        Register-EpicStateBaselineMock -Seam 'Get-EpicWorktreeGateCheckpointContent', 'Get-EpicWorktreeGateParallelCheckpointContent' -Surface 'Codex'
        Import-Module (Join-Path $script:RepoRoot '.claude/lib/cleanup-manifest/CleanupWorktreeManifest.psm1') -ErrorAction Stop
        Register-EpicStateBaselineMock -Seam 'Get-CleanupWorktreeManifestContent' -Surface 'Claude'
        # No main checkout root is modelled, so no row reads the real repository (issue #995).
        Mock Get-WorktreeRunMainCheckoutRoot { $null }
        Mock Get-WorktreeRunMainCheckoutRoot -ModuleName WorktreeRunResolution { $null }
        Mock Resolve-EpicWorktreeGateRunTarget { [pscustomobject]@{ Status = 'SessionRoot'; WorktreeRoot = '/synthetic-worktrees/default-session'; ReasonCode = $null; Detail = 'default SessionRoot target (issue #690)' } }

        $script:Target = '/synthetic-worktrees/standalone-a'
        $script:MergeSha = 'a' * 40
        $script:DenyText = 'EPIC_WORKTREE_REMOVAL_BLOCKED: git worktree remove for ''<TARGET>'' requires either an epic checkpoint features[] record with merge_status in {merged, worktree_removed}, or a parallel-orchestrator checkpoint with route_id == "parallel" whose matching items[] record (matched by worktree_path) has merge_status in {merged, worktree_removed}. No checkpoint authorized this removal.' +
        " Diagnostics: epic run SessionRoot (checkpoint '/synthetic-worktrees/default-session/artifacts/orchestration/epic-orchestrator-state.json'), no matching features[] record; parallel run SessionRoot (checkpoint '/synthetic-worktrees/default-session/artifacts/orchestration/parallel-orchestrator-state.json'), no matching items[] record."
        $script:Standalone = '{"step9_status":"passed","pr_gate":{"pr_number":4321},"pr_merge":{"merge_commit_sha":"' + $script:MergeSha + '","target_branch":"main"}}'
        $script:Listing = @('worktree /synthetic-worktrees/main', 'branch refs/heads/main', '', "worktree $($script:Target)", 'branch refs/heads/feature/standalone-a', '')

        function Use-GateStandaloneScenario {
            # Install the standalone checkpoint, listing, git results, and recorded queries of one row.
            param([AllowNull()] $Checkpoint = $script:Standalone, [string[]] $Listing = $script:Listing, [hashtable] $Git = @{}, [string[]] $Recorded = @())
            $script:StandaloneText = $Checkpoint
            $script:StandaloneGit = @{
                worktree = @{ ExitCode = 0; Output = $Listing }; status = @{ ExitCode = 0; Output = @() }
                merge = @{ ExitCode = 0; Output = @() }; head = @{ ExitCode = 0; Output = @() }
            }
            foreach ($key in $Git.Keys) { $script:StandaloneGit[$key] = $Git[$key] }
            $script:RecordedQuery = $Recorded
        }

        function Use-GateStateRead {
            # Give one checkpoint path a state read other than the absent baseline.
            param([string] $StatePath, [AllowNull()] $Text)
            $script:GateStatePath = $StatePath
            $script:GateStateText = $Text
            Mock Get-RemovalGateStateRead -ParameterFilter { $Path -ceq $script:GateStatePath } { [pscustomobject]@{ Presence = 'Present'; Text = $script:GateStateText } }
        }

        function Invoke-StandaloneGateRow {
            # Run the gate for one command and return the decision output.
            param([string] $Command = "git worktree remove $($script:Target)")
            $decision = Invoke-EpicWorktreeRemovalGateDecision -ToolInputRaw (@{ tool_input = @{ command = $Command } } | ConvertTo-Json -Compress -Depth 5)
            return $decision.hookSpecificOutput
        }
    }

    BeforeEach {
        Use-GateStandaloneScenario
        Mock Get-EpicWorktreeGateParallelCheckpointContent { '{"route_id":"parallel","items":[]}' }
        Mock Get-EpicWorktreeGateCheckpointContent { '{"features":[]}' }
        Mock Get-PlannerWorktreeCheckpointText { }
        Mock Get-StandaloneWorktreeCheckpointText { $script:StandaloneText }
        Mock Resolve-StandaloneWorktreeRunRecord { [pscustomobject]@{ Status = $(if ($script:RecordedQuery -ccontains "$Kind $RecordField") { 'SessionRoot' } else { 'NoTarget' }) } }
        Mock Invoke-StandaloneWorktreeGitExe {
            param([string[]] $GitArgs)
            $key = $GitArgs[2]
            if ($key -eq 'merge-base') { $key = if ($GitArgs[4] -ceq 'HEAD') { 'head' } else { 'merge' } }
            [pscustomobject] $script:StandaloneGit[$key]
        }
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    It 'allows a merged standalone worktree that satisfies S1 to S7' {
        $output = Invoke-StandaloneGateRow
        $output.permissionDecision | Should -BeExactly 'allow' -Because $output.permissionDecisionReason
    }

    Context 'refusals' {
        It 'denies with STANDALONE_WORKTREE_<Code>' -ForEach @(
            @{ Code = 'HEAD_AFTER_MERGE'; Git = @{ head = @{ ExitCode = 1; Output = @() } }; Lock = @(); Recorded = @() }
            @{ Code = 'MERGE_NOT_ON_MAIN'; Git = @{ merge = @{ ExitCode = 1; Output = @() } }; Lock = @(); Recorded = @() }
            @{ Code = 'DIRTY'; Git = @{ status = @{ ExitCode = 0; Output = @('?? notes.txt') } }; Lock = @(); Recorded = @() }
            @{ Code = 'LOCKED'; Git = @{}; Lock = @('locked claude agent agent-a (pid 4242 start 99)'); Recorded = @() }
            @{ Code = 'RUN_RECORDED'; Git = @{}; Lock = @(); Recorded = @('parallel worktree_path') }
        ) {
            $listing = @($script:Listing[0..4]) + $Lock + @('')
            Use-GateStandaloneScenario -Git $Git -Listing $listing -Recorded $Recorded
            $output = Invoke-StandaloneGateRow
            $output.permissionDecision | Should -BeExactly 'deny'
            $output.permissionDecisionReason | Should -BeLike ([WildcardPattern]::Escape($script:DenyText.Replace('<TARGET>', $script:Target)) + " Standalone worktree: STANDALONE_WORKTREE_$($Code): *.")
        }

        It 'denies a removal issued from inside the target' {
            Mock Get-Location { [pscustomobject]@{ Path = '/synthetic-worktrees/standalone-a/src' } }
            $output = Invoke-StandaloneGateRow
            $output.permissionDecision | Should -BeExactly 'deny'
            $output.permissionDecisionReason | Should -BeLike '* Standalone worktree: STANDALONE_WORKTREE_IN_USE: *'
            Should -Invoke Invoke-StandaloneWorktreeGitExe -Times 1 -Exactly
        }

        It 'denies <Flag> for a standalone worktree' -ForEach @(@{ Flag = '--force' }, @{ Flag = '-f' }) {
            $output = Invoke-StandaloneGateRow -Command "git worktree remove $Flag $($script:Target)"
            $output.permissionDecision | Should -BeExactly 'deny'
            $output.permissionDecisionReason | Should -BeLike '* Standalone worktree: STANDALONE_WORKTREE_COMMAND_NOT_PLAIN: *'
            Should -Invoke Invoke-StandaloneWorktreeGitExe -Times 0 -Exactly
        }

        It 'denies a standalone worktree that contains a registered worktree' {
            Use-GateStandaloneScenario -Listing ($script:Listing + @("worktree $($script:Target)/.claude/worktrees/agent-inner", 'branch refs/heads/inner', ''))
            $output = Invoke-StandaloneGateRow
            $output.permissionDecision | Should -BeExactly 'deny'
            $output.permissionDecisionReason | Should -BeExactly ($script:DenyText.Replace('<TARGET>', $script:Target) + " Standalone worktree: STANDALONE_WORKTREE_IN_USE: the worktree contains the registered worktree '$($script:Target)/.claude/worktrees/agent-inner'.")
        }

        It 'denies a standalone worktree with a truncated <Kind> checkpoint' -ForEach @(@{ Kind = 'epic' }, @{ Kind = 'parallel' }) {
            $path = "/synthetic-worktrees/main/artifacts/orchestration/$Kind-orchestrator-state.json"
            Use-GateStateRead -StatePath $path -Text '{"route_id":'
            $output = Invoke-StandaloneGateRow
            $output.permissionDecision | Should -BeExactly 'deny'
            $output.permissionDecisionReason | Should -BeExactly ($script:DenyText.Replace('<TARGET>', $script:Target) + " Standalone worktree: STANDALONE_WORKTREE_RUN_RECORDED: the checkpoint '$path' cannot be read as a JSON object.")
        }

        It 'appends the planner suffix before the standalone suffix' {
            Mock Get-PlannerWorktreeCheckpointText {
                if ($RelativePath -ceq 'artifacts/orchestration/epic-planner-state.json') {
                    [pscustomobject]@{ Root = '/synthetic-worktrees/main'; Text = '{"planner_worktrees":[{"branch":"feature/standalone-a","purpose":"preparation","preparation_status":"prepared"}]}' }
                }
            }
            Mock Invoke-PlannerWorktreeGitExe {
                param([string[]] $GitArgs)
                if ($GitArgs[2] -eq 'worktree') { return [pscustomobject]@{ ExitCode = 0; Output = $script:Listing } }
                [pscustomobject]@{ ExitCode = 0; Output = @('?? notes.txt') }
            }
            Use-GateStandaloneScenario -Listing (@($script:Listing[0..4]) + @('locked', ''))
            $reason = (Invoke-StandaloneGateRow).permissionDecisionReason
            $expected = $script:DenyText.Replace('<TARGET>', $script:Target) +
            " Planner worktree: PLANNER_WORKTREE_DIRTY: branch 'feature/standalone-a' has uncommitted or untracked changes." +
            ' Standalone worktree: STANDALONE_WORKTREE_LOCKED: the worktree is locked.'
            $reason | Should -BeExactly $expected
        }
    }

    Context 'branch order' {
        It 'parallel item allow precedes the recorded-branch decision' {
            Mock Get-EpicWorktreeGateParallelCheckpointContent { '{"route_id":"parallel","items":[{"worktree_path":"/synthetic-worktrees/standalone-a","merge_status":"merged"}]}' }
            Mock Get-WorktreeRemovalRecordedBranchDecision { throw 'the recorded-branch decision must not run' }
            (Invoke-StandaloneGateRow).permissionDecision | Should -BeExactly 'allow'
            Should -Invoke Get-WorktreeRemovalRecordedBranchDecision -Times 0 -Exactly
        }

        It 'epic feature allow precedes the recorded-branch decision' {
            Mock Get-EpicWorktreeGateCheckpointContent { '{"route_id":"epic","features":[{"worktree_path":"/synthetic-worktrees/standalone-a","merge_status":"merged"}]}' }
            Mock Get-WorktreeRemovalRecordedBranchDecision { throw 'the recorded-branch decision must not run' }
            (Invoke-StandaloneGateRow).permissionDecision | Should -BeExactly 'allow'
            Should -Invoke Get-WorktreeRemovalRecordedBranchDecision -Times 0 -Exactly
        }

        It 'recorded-branch decision precedes the manifest for <Case>' -ForEach @(
            @{ Case = 'an allow'; HeadExit = 0; Expected = 'allow'; ManifestCalls = 0 }
            @{ Case = 'a refusal'; HeadExit = 1; Expected = 'deny'; ManifestCalls = 1 }
        ) {
            Use-GateStandaloneScenario -Git @{ head = @{ ExitCode = $HeadExit; Output = @() } }
            Mock Test-CleanupWorktreeManifestAuthorizesRemoval { $false }
            (Invoke-StandaloneGateRow).permissionDecision | Should -BeExactly $Expected
            Should -Invoke Test-CleanupWorktreeManifestAuthorizesRemoval -Times $ManifestCalls -Exactly
        }

        It 'manifest allow survives a standalone refusal' {
            Use-GateStandaloneScenario -Git @{ head = @{ ExitCode = 1; Output = @() } }
            Mock Test-CleanupWorktreeManifestAuthorizesRemoval { $true }
            (Invoke-StandaloneGateRow).permissionDecision | Should -BeExactly 'allow'
            Should -Invoke Invoke-StandaloneWorktreeGitExe -Times 4 -Exactly
        }

        It 'ambiguous run target denies before any recorded-branch allow' {
            Mock Resolve-EpicWorktreeGateRunTarget { [pscustomobject]@{ Status = 'Ambiguous'; WorktreeRoot = $null; ReasonCode = 'TARGET_WORKTREE_AMBIGUOUS'; Detail = 'two live worktrees record it' } }
            Mock Get-WorktreeRemovalRecordedBranchDecision { [pscustomobject]@{ Outcome = 'Allow'; Suffix = '' } }
            $output = Invoke-StandaloneGateRow
            $output.permissionDecision | Should -BeExactly 'deny'
            $output.permissionDecisionReason | Should -BeLike '*TARGET_WORKTREE_AMBIGUOUS: two live worktrees record it'
            Should -Invoke Get-WorktreeRemovalRecordedBranchDecision -Times 0 -Exactly
        }
    }

    Context 'deny text of unmatched targets' {
        It 'keeps the deny text for an unrecorded target with <Command>' -ForEach @(
            @{ Command = 'git worktree remove /synthetic-worktrees/unrecorded' }
            @{ Command = 'git worktree remove --force /synthetic-worktrees/unrecorded' }
        ) {
            Use-GateStandaloneScenario -Checkpoint $null
            (Invoke-StandaloneGateRow -Command $Command).permissionDecisionReason | Should -BeExactly $script:DenyText.Replace('<TARGET>', '/synthetic-worktrees/unrecorded')
        }

        It 'keeps the deny text for an unrecorded target with a truncated run checkpoint' {
            Use-GateStandaloneScenario -Checkpoint $null
            Use-GateStateRead -StatePath '/synthetic-worktrees/main/artifacts/orchestration/parallel-orchestrator-state.json' -Text '{"route_id":'
            (Invoke-StandaloneGateRow).permissionDecisionReason | Should -BeExactly $script:DenyText.Replace('<TARGET>', $script:Target)
            Should -Invoke Get-RemovalGateStateRead -Times 0 -Exactly
            Should -Invoke Get-RemovalGateLiveRoot -Times 0 -Exactly
        }

        It 'keeps the deny text for a <Case> checkpoint' -ForEach @(
            @{ Case = 'epic-child, plain'; Marker = '"epic_mode":true'; Flag = '' }
            @{ Case = 'epic-child, forced'; Marker = '"epic_mode":true'; Flag = '--force ' }
            @{ Case = 'parallel-child, plain'; Marker = '"parallel_mode":true'; Flag = '' }
            @{ Case = 'parallel-child, forced'; Marker = '"parallel_mode":true'; Flag = '--force ' }
        ) {
            Use-GateStandaloneScenario -Checkpoint $script:Standalone.Replace('"step9_status":"passed"', $Marker)
            (Invoke-StandaloneGateRow -Command "git worktree remove $Flag$($script:Target)").permissionDecisionReason | Should -BeExactly $script:DenyText.Replace('<TARGET>', $script:Target)
        }
    }

    Context 'wiring' {
        It 'passes the unmodified command text' {
            $script:RawCommand = 'git  worktree   remove "/synthetic-worktrees/standalone-a"'
            Mock Get-WorktreeRemovalRecordedBranchDecision { [pscustomobject]@{ Outcome = 'Allow'; Suffix = '' } }
            (Invoke-StandaloneGateRow -Command $script:RawCommand).permissionDecision | Should -BeExactly 'allow'
            Should -Invoke Get-WorktreeRemovalRecordedBranchDecision -Times 1 -Exactly
            Should -Invoke Get-WorktreeRemovalRecordedBranchDecision -Times 1 -Exactly -ParameterFilter { $CommandText -ceq $script:RawCommand -and $WorktreePath -ceq '/synthetic-worktrees/standalone-a' }
        }

        It 'fails closed when <File> does not load' -ForEach @(
            @{ File = 'hook-planner-worktree-removal-parallel.ps1' }
            @{ File = 'hook-standalone-worktree-removal.ps1' }
            @{ File = 'enforce-worktree-removal-gate-standalone.ps1' }
        ) {
            Mock Import-Module { }
            $failedFile = $File
            $originalJoinPath = Get-Command Join-Path -CommandType Cmdlet
            Mock Join-Path {
                # Only the selected dependency fails; other path joins keep their native result.
                if ($ChildPath -eq $failedFile) { throw "simulated load failure: $failedFile"; return }
                & $originalJoinPath @PesterBoundParameters
            }
            try {
                . "$($script:RepoRoot)/.claude/hooks/enforce-epic-worktree-removal-gate.ps1"
                $output = Invoke-StandaloneGateRow
            } finally { $script:HookDependencyFailures = [System.Collections.Generic.List[object]]::new() }
            $output.permissionDecision | Should -BeExactly 'deny'
            $output.permissionDecisionReason | Should -BeLike "*'$File' failed to load*"
        }

        It 'keeps the forced allow of the <Branch> branch' -ForEach @(
            @{ Branch = 'parallel item' }
            @{ Branch = 'epic feature' }
            @{ Branch = 'epic planner' }
            @{ Branch = 'manifest' }
        ) {
            Use-GateStandaloneScenario -Checkpoint $null
            switch ($Branch) {
                'parallel item' { Mock Get-EpicWorktreeGateParallelCheckpointContent { '{"route_id":"parallel","items":[{"worktree_path":"/synthetic-worktrees/standalone-a","merge_status":"merged"}]}' } }
                'epic feature' { Mock Get-EpicWorktreeGateCheckpointContent { '{"route_id":"epic","features":[{"worktree_path":"/synthetic-worktrees/standalone-a","merge_status":"merged"}]}' } }
                'manifest' { Mock Test-CleanupWorktreeManifestAuthorizesRemoval { $true } }
                'epic planner' {
                    Mock Get-PlannerWorktreeCheckpointText {
                        if ($RelativePath -ceq 'artifacts/orchestration/epic-planner-state.json') {
                            [pscustomobject]@{ Root = '/synthetic-worktrees/main'; Text = '{"planner_worktrees":[{"branch":"feature/standalone-a","purpose":"preparation","preparation_status":"prepared"}]}' }
                        }
                    }
                    Mock Invoke-PlannerWorktreeGitExe {
                        param([string[]] $GitArgs)
                        $lines = switch ($GitArgs[2]) { 'worktree' { $script:Listing } 'rev-parse' { 'abc1234' } default { @() } }
                        [pscustomobject]@{ ExitCode = 0; Output = $lines }
                    }
                }
            }
            $output = Invoke-StandaloneGateRow -Command "git worktree remove --force $($script:Target)"
            $output.permissionDecision | Should -BeExactly 'allow' -Because $output.permissionDecisionReason
        }
    }
}
