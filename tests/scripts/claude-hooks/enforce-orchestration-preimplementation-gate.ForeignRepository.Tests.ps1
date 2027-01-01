#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Foreign-repository exit and staging-pattern rows for the Claude preimplementation gate (issue #1292).

.DESCRIPTION
    Drives Invoke-OrchestrationPreimplementationGateDecision of
    .claude/hooks/enforce-orchestration-preimplementation-gate.ps1 with a hook envelope and no ready session
    checkpoint. G1, G2, G3, G13, and the C1 rows fail before the issue #1292 fix. Every other row
    asserts the reason that the gate returned before the fix. The Codex suite carries the same rows.

    Unless a row states otherwise, the listing names the session root and one registered worktree,
    and every path outside the session root reads a distinct common directory. In a command, `<o>`
    is the foreign repository, `<s>` the session root, and `<i>` the registered worktree. No row
    creates a file, reads a clock, or starts git.
#>

BeforeAll {
    . (Resolve-Path "$PSScriptRoot/../../../.claude/hooks/enforce-orchestration-preimplementation-gate.ps1").Path
    # Captured before any mock, so G3 can count the calls of the real decision function.
    $script:RealEpicScopeDecision = ${function:Get-OrchestrationEpicScopeDecision}
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
    Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-EpicScopeCheckpointText', 'Get-WorktreeRunCheckpointText' -Surface 'Claude'
    Register-EpicStateBaselineMock -Seam 'Get-CheckpointContent', 'Get-EpicCheckpointContent', 'Get-ParallelCheckpointContent', 'Get-WorktreeResolutionGitFileText' -Surface 'Codex'

    $script:Session = ConvertTo-HookTargetWorktreeNormalizedPath -Path (Get-Location).Path
    $script:Listing = "worktree $($script:Session)`nbranch refs/heads/main`n`nworktree /synthetic-worktrees/registered-item`nbranch refs/heads/feature/item`n"
    $script:ItemCheckpoint = '/synthetic-worktrees/registered-item/artifacts/orchestration/orchestrator-state.json'
    $script:ReadyItem = '{"issue-num":"1292","feature-folder":".dev/active/sample-1292","route_id":"large","lifecycle_ready":true}'
    $script:ReadyEpic = '{"route_id":"epic","epic_feature_folder":"sample-epic","epic_manifest_path":".dev/epics/sample-epic/epic.md","integration_branch":"epic/sample-epic-integration","epic_issue_num":900,"features":[{"feature_folder":"2026-09-25-child-a-901","merge_status":"merged"}],"model_routing_receipts":[{"agent":"pr-author"}]}'
    $script:NotReadyReason = 'PREIMPLEMENTATION_GATE_BLOCKED: Implementation operations require artifacts/orchestration/orchestrator-state.json*'
    $script:NotDerivableReason = 'PREIMPLEMENTATION_GATE_BLOCKED: TARGET_WORKTREE_NOT_DERIVABLE:*'

    # Register the listing, checkpoint, and common-directory mocks. Each filter compares forward slashes.
    function Set-ForeignGateFixture {
        [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Registers Pester mocks for one test only; it changes no system state.')]
        param(
            [AllowNull()][object] $TargetCommonDir = '/synthetic-repos/other/.git', [AllowNull()][object] $SessionCommonDir = "$($script:Session)/.git",
            [AllowEmptyString()][string] $ItemBody = ''
        )
        $listing = $script:Listing
        $session = $script:Session
        $targetValue = $TargetCommonDir
        $sessionValue = $SessionCommonDir
        $itemText = $ItemBody
        Mock Get-OrchestrationGateWorktreeList { $listing }.GetNewClosure()
        Mock Get-OrchestrationGateRepositoryCommonDir { $targetValue }.GetNewClosure()
        Mock Get-OrchestrationGateRepositoryCommonDir { $sessionValue }.GetNewClosure() -ParameterFilter { $Path.Replace('\', '/') -eq $script:Session }
        Mock Find-WorktreeResolutionRoot -ModuleName WorktreeRunResolution { $session }.GetNewClosure()
        Mock Get-CheckpointContent { '' }
        Mock Get-CheckpointContent { $itemText }.GetNewClosure() -ParameterFilter { $Path -eq $script:ItemCheckpoint }
    }

    # Put the session root in epic scope with a ready epic checkpoint and a merge in progress.
    # Every other path is a worktree root on another branch.
    function Set-EpicSessionFixture {
        [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Registers Pester mocks for one test only; it changes no system state.')]
        param()
        $checkpointText = $script:ReadyEpic
        Mock Find-WorktreeResolutionRoot -ModuleName EpicScopeResolution { $Path }
        Mock Get-EpicScopeCheckpointText -ModuleName EpicScopeResolution { $checkpointText }.GetNewClosure()
        Mock Get-EpicScopeWorktreeHeadBranch -ModuleName EpicScopeResolution { 'epic/sample-epic-integration' }
        Mock Get-EpicScopeWorktreeHeadBranch -ModuleName EpicScopeResolution { 'main' } -ParameterFilter { $WorktreeRoot -eq '/synthetic-repos/other' }
        Mock Test-EpicScopeMergeInProgress -ModuleName EpicScopeResolution { $true }
        Mock Resolve-WorktreeEpicTarget -ModuleName EpicScopeResolution { [pscustomobject]@{ Status = 'SessionRoot'; WorktreeRoot = $SessionRoot; ReasonCode = $null; Detail = 'synthetic session target' } }
    }

    # Return the gate decision record for one Bash command or one file tool call.
    function Get-GateDecision {
        param([string] $Command = '', [string] $Tool = 'Bash', [string] $FilePath = '')
        $text = $Command.Replace('<o>', '/synthetic-repos/other').Replace('<s>', $script:Session).Replace('<i>', '/synthetic-worktrees/registered-item')
        $toolInput = switch ($Tool) {
            'Write' { @{ file_path = $FilePath; content = 'x' } }
            'Edit' { @{ file_path = $FilePath; old_string = 'a'; new_string = 'b' } }
            default { @{ command = $text } }
        }
        $payload = @{ tool_name = $Tool; tool_input = $toolInput } | ConvertTo-Json -Compress -Depth 5
        return (Invoke-OrchestrationPreimplementationGateDecision -ToolInputRaw $payload).hookSpecificOutput
    }

    function Assert-GateDeny {
        param([Parameter(Mandatory)][object] $Decision, [Parameter(Mandatory)][string] $Reason)
        $Decision.permissionDecision | Should -Be 'deny'
        $Decision.permissionDecisionReason | Should -BeLike $Reason
    }
}

Describe 'Claude gate foreign-repository exit (issue #1292)' {
    BeforeEach { Set-ForeignGateFixture }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    Context 'allowed commands' {
        It 'G1 allows a git -C add aimed at a foreign repository with no ready session checkpoint' {
            (Get-GateDecision -Command 'git -C <o> add -- f').permissionDecision | Should -Be 'allow'
        }

        It 'G2 allows a chained foreign add and commit with no ready session checkpoint' {
            (Get-GateDecision -Command 'git -C <o> add -- f && git -C <o> commit -m m').permissionDecision | Should -Be 'allow'
        }

        It 'G3 allows the foreign command in an epic-scope session' {
            # Arrange: count the epic-scope decision calls and keep their real result.
            Set-EpicSessionFixture
            Mock Get-OrchestrationEpicScopeDecision { & $script:RealEpicScopeDecision @PesterBoundParameters }

            # Act
            $decision = Get-GateDecision -Command 'git -C <o> add -- f'

            # Assert
            $decision.permissionDecision | Should -Be 'allow' -Because ([string]$decision.permissionDecisionReason)
            Should -Invoke Get-OrchestrationEpicScopeDecision -Times 0 -Exactly
        }

        It 'G13 allows git commit-tree with no ready session checkpoint' {
            (Get-GateDecision -Command 'git commit-tree 4b825dc642cb6eb9a060e54bf8d69288fbee4904 -p HEAD -m m').permissionDecision | Should -Be 'allow'
        }
    }

    Context 'unchanged decisions' {
        It 'G4 denies a git -C add aimed at the session root' {
            Assert-GateDeny -Decision (Get-GateDecision -Command 'git -C <s> add f') -Reason $script:NotReadyReason
        }

        It 'G5 lets the registered worktree checkpoint decide a git -C add aimed at that worktree' {
            # Act: the item checkpoint is absent first and ready second; the session stays without one.
            $absent = Get-GateDecision -Command 'git -C <i> add f'
            Set-ForeignGateFixture -ItemBody $script:ReadyItem
            $ready = Get-GateDecision -Command 'git -C <i> add f'

            # Assert
            Assert-GateDeny -Decision $absent -Reason $script:NotReadyReason
            $ready.permissionDecision | Should -Be 'allow'
            Should -Invoke Get-CheckpointContent -Times 2 -Exactly -ParameterFilter { $Path -eq $script:ItemCheckpoint }
        }

        It 'G6 denies a git -C add aimed at an ancestor of the session root' {
            $parent = (Split-Path -Path $script:Session -Parent).Replace('\', '/')
            Assert-GateDeny -Decision (Get-GateDecision -Command "git -C '$parent' add f") -Reason $script:NotReadyReason
        }

        It 'G7 denies a variable selector with TARGET_WORKTREE_NOT_DERIVABLE' {
            Assert-GateDeny -Decision (Get-GateDecision -Command 'git -C $W add f') -Reason $script:NotDerivableReason
        }

        It 'G8 denies a relative selector' {
            Assert-GateDeny -Decision (Get-GateDecision -Command 'git -C ../other add f') -Reason $script:NotReadyReason
        }

        It 'G9 denies a foreign add chained with a non-git segment' {
            Assert-GateDeny -Decision (Get-GateDecision -Command 'git -C <o> add -- f && pytest') -Reason $script:NotReadyReason
        }

        It 'G10 denies when the worktree listing <Failure>' -ForEach @(
            @{ Failure = 'throws' }
            @{ Failure = 'names no worktree' }
        ) {
            if ($Failure -eq 'throws') {
                Mock Get-OrchestrationGateWorktreeList { throw 'simulated listing failure (issue #1292)' }
            } else {
                Mock Get-OrchestrationGateWorktreeList { '' }
            }
            Assert-GateDeny -Decision (Get-GateDecision -Command 'git -C <o> add f') -Reason $script:NotDerivableReason
        }

        It 'G11 denies when the common-dir read fails for <Side>' -ForEach @(
            @{ Side = 'the target'; Fixture = @{ TargetCommonDir = $null } }
            @{ Side = 'the session root'; Fixture = @{ SessionCommonDir = $null } }
        ) {
            Set-ForeignGateFixture @Fixture
            Assert-GateDeny -Decision (Get-GateDecision -Command 'git -C <o> add f') -Reason $script:NotReadyReason
        }

        It 'G12 denies when the foreign target shares the session common directory' {
            Set-ForeignGateFixture -TargetCommonDir "$($script:Session)/.git"
            Assert-GateDeny -Decision (Get-GateDecision -Command 'git -C <o> add f') -Reason $script:NotReadyReason
        }

        It 'G14 denies a <Tool> of an implementation file in another repository without evaluating the foreign predicate' -ForEach @(
            @{ Tool = 'Write' }
            @{ Tool = 'Edit' }
        ) {
            Mock Test-OrchestrationGateForeignRepositoryCommand { $true }
            Assert-GateDeny -Decision (Get-GateDecision -Tool $Tool -FilePath '/synthetic-repos/other/scripts/Sample.ps1') -Reason $script:NotReadyReason
            Should -Invoke Test-OrchestrationGateForeignRepositoryCommand -Times 0 -Exactly
        }

        It 'G15 denies a non-git implementation command without reading a common directory' {
            Assert-GateDeny -Decision (Get-GateDecision -Command 'pytest') -Reason $script:NotReadyReason
            Should -Invoke Get-OrchestrationGateRepositoryCommonDir -Times 0 -Exactly
        }

        It 'G16 denies naming the foreign-repository sibling when its dot-source failed' {
            # Arrange
            Add-HookDependencyFailure -Name 'enforce-orchestration-preimplementation-gate-foreign.ps1'
            try {
                # Act
                $decision = Get-GateDecision -Command 'git -C <o> add -- f'
            } finally {
                $script:HookDependencyFailures = [System.Collections.Generic.List[object]]::new()
            }

            # Assert
            Assert-GateDeny -Decision $decision -Reason '*enforce-orchestration-preimplementation-gate-foreign.ps1*'
        }

        It 'G17 denies with target-mixed in an epic-scope session when the common-dir read fails' {
            Set-ForeignGateFixture -TargetCommonDir $null
            Set-EpicSessionFixture
            Assert-GateDeny -Decision (Get-GateDecision -Command 'git -C <o> add -- f') -Reason 'PREIMPLEMENTATION_GATE_BLOCKED: target-mixed: target /synthetic-repos/other *'
        }

        It 'G18 denies a foreign commit whose here-document body stages a file in the session repository' {
            Assert-GateDeny -Decision (Get-GateDecision -Command "git -C <o> commit -F - <<EOF`n`$(git add x)`nEOF") -Reason $script:NotReadyReason
        }

        It 'G19 denies a foreign command that can run a nested command in the session repository (<Form>)' -ForEach @(
            @{ Form = '-c core.editor'; Command = "git -C <o> -c core.editor='git add g' commit" }
            @{ Form = 'leading GIT_EDITOR='; Command = "GIT_EDITOR='git add g' git -C <o> commit" }
            @{ Form = 'PowerShell stop-parsing token'; Command = "git -C <o> commit --% -m 'a | git add g #'" }
            @{ Form = 'submodule foreach after an add'; Command = "git -C <o> add f && git -C <o> submodule foreach 'git add g'" }
            @{ Form = 'selector PowerShell ends at a closing quote'; Command = "git -C '<o>'add commit" }
        ) {
            Assert-GateDeny -Decision (Get-GateDecision -Command $Command) -Reason $script:NotReadyReason
        }
    }
}

Describe 'Claude staging pattern boundary (issue #1292)' {
    It 'C1 Test-ImplementationCommand does not classify <Command>' -ForEach @(
        @{ Command = 'git commit-tree 4b825dc642cb6eb9a060e54bf8d69288fbee4904 -p HEAD -m m' }
        @{ Command = 'git commit-graph write' }
    ) {
        Test-ImplementationCommand -Command $Command | Should -BeFalse
    }

    It 'C2 Test-ImplementationCommand still classifies <Command>' -ForEach @(
        @{ Command = 'git commit -m m' }
        @{ Command = 'git commit;' }
        @{ Command = 'git commit&& echo done' }
        @{ Command = 'bash -c "git commit"' }
        @{ Command = 'git commit' }
        @{ Command = 'git add f' }
    ) {
        Test-ImplementationCommand -Command $Command | Should -BeTrue
    }
}
