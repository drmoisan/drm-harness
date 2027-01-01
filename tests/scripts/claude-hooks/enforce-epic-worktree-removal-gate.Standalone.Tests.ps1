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
        # These seams do not exist before the standalone adapter is added.
        if (Get-Command Get-StandaloneWorktreeCheckpointText -ErrorAction SilentlyContinue) {
            Mock Get-StandaloneWorktreeCheckpointText { $script:StandaloneText }
            Mock Resolve-StandaloneWorktreeRunRecord { [pscustomobject]@{ Status = $(if ($script:RecordedQuery -ccontains "$Kind $RecordField") { 'SessionRoot' } else { 'NoTarget' }) } }
            Mock Invoke-StandaloneWorktreeGitExe {
                param([string[]] $GitArgs)
                $key = $GitArgs[2]
                if ($key -eq 'merge-base') { $key = if ($GitArgs[4] -ceq 'HEAD') { 'head' } else { 'merge' } }
                [pscustomobject] $script:StandaloneGit[$key]
            }
        }
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    It 'allows a merged standalone worktree that satisfies S1 to S7' {
        $output = Invoke-StandaloneGateRow
        $output.permissionDecision | Should -BeExactly 'allow' -Because $output.permissionDecisionReason
    }
}
