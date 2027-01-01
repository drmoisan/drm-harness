#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Long-path command form of the Claude epic worktree-removal gate (issue #1298).

.DESCRIPTION
    Compares the decision and deny text of git -c core.longpaths=true worktree remove, with and
    without -C, with those of git worktree remove over six targets. Every read and git seam is
    mocked in memory; no row reads or writes a file or starts git.
#>

Describe 'enforce-epic-worktree-removal-gate.ps1 long-path command form' {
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

        $script:Root = '/synthetic-worktrees/main'
        $script:MergeSha = 'a' * 40
        $script:Listing = @(
            "worktree $($script:Root)", 'branch refs/heads/main', ''
            "worktree $($script:Root)/.claude/worktrees/epic-plan", 'branch refs/heads/feature/epic-plan', ''
            "worktree $($script:Root)/.claude/worktrees/parallel-plan", 'branch refs/heads/replan/item-a', ''
            'worktree /synthetic-worktrees/standalone-a', 'branch refs/heads/feature/standalone-a', ''
            'worktree /synthetic-worktrees/unrecorded', 'branch refs/heads/feature/unrecorded', ''
        )
        # The removal target of each row name.
        $script:TargetPath = @{
            'parallel-item'    = '/synthetic-worktrees/item-a'
            'epic-feature'     = '/synthetic-worktrees/feature-a'
            'epic-planner'     = "$($script:Root)/.claude/worktrees/epic-plan"
            'parallel-planner' = "$($script:Root)/.claude/worktrees/parallel-plan"
            'standalone'       = '/synthetic-worktrees/standalone-a'
            'unrecorded'       = '/synthetic-worktrees/unrecorded'
        }

        function Invoke-LongPathGateRow {
            # Run the gate for one command and return the decision as JSON text.
            param([string] $Command)
            return Invoke-EpicWorktreeRemovalGateDecision -ToolInputRaw (@{ tool_input = @{ command = $Command } } | ConvertTo-Json -Compress -Depth 5) | ConvertTo-Json -Compress -Depth 5
        }
    }

    BeforeEach {
        Mock Get-Location { [pscustomobject]@{ Path = '/synthetic-worktrees/main' } }
        Mock Get-EpicWorktreeGateParallelCheckpointContent { '{"route_id":"parallel","items":[{"worktree_path":"/synthetic-worktrees/item-a","merge_status":"merged"}]}' }
        Mock Get-EpicWorktreeGateCheckpointContent { '{"route_id":"epic","features":[{"worktree_path":"/synthetic-worktrees/feature-a","merge_status":"merged"}]}' }
        Mock Get-PlannerWorktreeCheckpointText {
            if ($RelativePath -ceq 'artifacts/orchestration/epic-planner-state.json') {
                [pscustomobject]@{ Root = '/synthetic-worktrees/main'; RelativePath = $RelativePath; Text = '{"planner_worktrees":[{"branch":"feature/epic-plan","purpose":"preparation","preparation_status":"prepared"}]}' }
                [pscustomobject]@{ Root = '/synthetic-worktrees/main'; RelativePath = 'artifacts/orchestration/parallel-planner-state.json'; Text = '{"planner_worktrees":[{"branch":"replan/item-a","purpose":"preparation","preparation_status":"prepared"}]}' }
            }
        }
        Mock Invoke-PlannerWorktreeGitExe {
            param([string[]] $GitArgs)
            $lines = switch ($GitArgs[2]) { 'worktree' { $script:Listing } 'rev-parse' { 'abc1234' } default { @() } }
            [pscustomobject]@{ ExitCode = 0; Output = $lines }
        }
        Mock Get-StandaloneWorktreeCheckpointText {
            if ($Path -ceq '/synthetic-worktrees/standalone-a/artifacts/orchestration/orchestrator-state.json') { '{"pr_gate":{"pr_number":4321},"pr_merge":{"merge_commit_sha":"' + $script:MergeSha + '","target_branch":"main"}}' }
        }
        Mock Resolve-StandaloneWorktreeRunRecord { [pscustomobject]@{ Status = 'NoTarget' } }
        Mock Invoke-StandaloneWorktreeGitExe {
            param([string[]] $GitArgs)
            [pscustomobject]@{ ExitCode = 0; Output = $(if ($GitArgs[2] -eq 'worktree') { $script:Listing } else { @() }) }
        }
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    It 'decides the -c form like the short form for <Target>' -ForEach @(
        @{ Target = 'parallel-item'; Expected = 'allow' }
        @{ Target = 'epic-feature'; Expected = 'allow' }
        @{ Target = 'epic-planner'; Expected = 'allow' }
        @{ Target = 'parallel-planner'; Expected = 'allow' }
        @{ Target = 'standalone'; Expected = 'allow' }
        @{ Target = 'unrecorded'; Expected = 'deny' }
    ) {
        $path = $script:TargetPath[$Target]
        $short = Invoke-LongPathGateRow -Command "git worktree remove $path"
        $long = Invoke-LongPathGateRow -Command "git -c core.longpaths=true worktree remove $path"
        ($short | ConvertFrom-Json).hookSpecificOutput.permissionDecision | Should -BeExactly $Expected -Because $short
        $long | Should -BeExactly $short
    }

    It 'decides the -C and -c form like the short form for <Target>' -ForEach @(
        @{ Target = 'parallel-item'; Expected = 'allow' }
        @{ Target = 'epic-feature'; Expected = 'allow' }
        @{ Target = 'epic-planner'; Expected = 'allow' }
        @{ Target = 'parallel-planner'; Expected = 'allow' }
        @{ Target = 'standalone'; Expected = 'allow' }
        @{ Target = 'unrecorded'; Expected = 'deny' }
    ) {
        $path = $script:TargetPath[$Target]
        $short = Invoke-LongPathGateRow -Command "git worktree remove $path"
        $long = Invoke-LongPathGateRow -Command "git -C $($script:Root) -c core.longpaths=true worktree remove $path"
        ($short | ConvertFrom-Json).hookSpecificOutput.permissionDecision | Should -BeExactly $Expected -Because $short
        $long | Should -BeExactly $short
    }

    It 'is a plain command: <Form>' -ForEach @(
        @{ Form = 'git worktree remove /synthetic-worktrees/item-a' }
        @{ Form = 'git -c core.longpaths=true worktree remove /synthetic-worktrees/item-a' }
        @{ Form = 'git -C /synthetic-worktrees/main -c core.longpaths=true worktree remove /synthetic-worktrees/item-a' }
    ) {
        Test-PlainWorktreeRemovalCommand -CommandText $Form | Should -BeTrue
    }
}
