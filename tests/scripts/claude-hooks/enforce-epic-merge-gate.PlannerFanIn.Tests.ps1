#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Planning fan-in rows of the Claude epic merge gate (issue #1331).

.DESCRIPTION
    Runs the incident layout through the Claude gate: the epic planner checkpoint lies in the main
    checkout, the integration branch is checked out in a sibling worktree, no epic checkpoint exists,
    and the command is the canonical fan-in merge of a prepared child. The checkpoint texts and the
    git answers are in memory; no row starts a process or writes a file.
#>

BeforeAll {
    . (Join-Path (Resolve-Path "$PSScriptRoot/../../..").Path '.claude/hooks/enforce-epic-merge-gate.ps1')
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
    Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' -Surface 'Claude'
    Register-EpicStateBaselineMock -Seam 'Get-ChildOrchestratorCheckpointContent', 'Get-EpicOrchestratorCheckpointContent', 'Get-ParallelOrchestratorCheckpointContent' -Surface 'Codex'

    $script:MainRoot = '/synthetic-worktrees/main'
    $script:IntegrationRoot = '/synthetic-worktrees/integration'
    $script:HeadSha = 'a' * 40
    $script:DenyPrefix = 'EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: '
    $script:StageT = 'stage T (target): the target worktree is on epic/demo-integration, which matches the integration branch pattern, but no epic checkpoint resolves for it.'
    $script:StageK1 = 'stage K1 (planner checkpoint): an epic planner checkpoint is not a readable JSON object.'
    $script:PathTypes = @{}

    function Get-PlannerFanInCheckpoint {
        # Build the planner checkpoint of the incident layout.
        param([string] $NextStep = 'P5_fan_in')
        $folder = '.dev/active/101-demo'
        return ([ordered]@{
                integration_branch = 'epic/demo-integration'
                next_step          = $NextStep
                planner_worktrees  = @(@{ branch = 'feature/demo-101'; purpose = 'preparation'; preparation_status = 'prepared'; feature_folder = $folder })
                features           = @(@{ feature_folder = $folder; preparation_status = 'prepared'; preflight_status = 'PREFLIGHT: ALL CLEAR'; head_sha = $script:HeadSha })
            } | ConvertTo-Json -Depth 6 -Compress)
    }

    function Invoke-PlannerFanInGate {
        # Run the gate from the main checkout with a planner text beneath it, or $null for an absent file.
        param([AllowNull()] $PlannerText)
        $script:PlannerText = $PlannerText
        $script:ReadPaths = [System.Collections.Generic.List[string]]::new()
        $script:ExactPaths = [System.Collections.Generic.List[string]]::new()
        $command = "git -C $($script:IntegrationRoot) merge --no-ff --no-edit $($script:HeadSha)"
        return (Invoke-EpicMergeGateDecision -ToolInputRaw (@{ tool_input = @{ command = $command } } | ConvertTo-Json -Compress)).hookSpecificOutput
    }

    Mock Test-Path -ParameterFilter { [string]$LiteralPath -like '*synthetic-worktrees*' } {
        # A synthetic path exists only when the row lists it; the separators are compared as received.
        $type = $script:PathTypes[[string]$LiteralPath]
        return ($null -ne $type -and (@('', 'Any', $type) -ccontains [string]$PathType))
    }
    Mock Get-EpicMergeGateSessionWorktreeRoot { $script:MainRoot }
    Mock Get-EpicOrchestratorCheckpointContent {
        $normalized = $Path.Replace([char]92, '/')
        $script:ReadPaths.Add($normalized)
        $script:ExactPaths.Add($Path)
        if ($normalized -ceq "$($script:MainRoot)/artifacts/orchestration/epic-planner-state.json") { return $script:PlannerText }
        return $null
    }
    Mock Invoke-DocsOnlyGhExe { throw 'The planning fan-in route makes no gh call.' }
    Mock Invoke-DocsOnlyGitExe {
        $script:GitCalls.Add((@($WorktreeRoot) + $GitArgs) -join '|')
        $answer = switch -CaseSensitive ($GitArgs[0]) {
            'worktree' { 0, "worktree $($script:MainRoot)`nHEAD $('c' * 40)`nbranch refs/heads/main`n`nworktree $($script:IntegrationRoot)`nHEAD $('c' * 40)`nbranch refs/heads/epic/demo-integration`n" }
            'symbolic-ref' { 0, $script:HeadRef }
            'rev-parse' { 1, '' }
            'for-each-ref' { 0, 'refs/remotes/origin/feature/demo-101' }
            'merge-base' { 0, ('b' * 40) }
            'diff-tree' { 0, (":000000 100644 $('0' * 40) $('d' * 40) A" + [char]0 + '.dev/active/101-demo/plan.md' + [char]0) }
            default { -1, '' }
        }
        return [pscustomobject]@{ ExitCode = [int]$answer[0]; Output = [string]$answer[1] }
    }
}

AfterAll {
    foreach ($name in 'Get-PlannerFanInCheckpoint', 'Invoke-PlannerFanInGate') { Remove-Item -LiteralPath "Function:\$name" -ErrorAction SilentlyContinue }
}

Describe 'Claude epic merge gate during the planning fan-in (issue #1331)' {
    BeforeEach {
        $script:HeadRef = 'refs/heads/epic/demo-integration'
        $script:GitCalls = [System.Collections.Generic.List[string]]::new()
        $script:PathTypes = @{}
        $script:MainRoot = '/synthetic-worktrees/main'
        $script:IntegrationRoot = '/synthetic-worktrees/integration'
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    It 'INCIDENT-ADMIT admits the canonical fan-in merge of a prepared child (AC-1)' {
        # Act
        $decision = Invoke-PlannerFanInGate -PlannerText (Get-PlannerFanInCheckpoint)

        # Assert
        $decision.permissionDecision | Should -BeExactly 'allow' -Because $decision.permissionDecisionReason
    }

    It 'GATE-K2-READY denies the same merge once the plan is ready for execution (AC-20)' {
        # Act
        $decision = Invoke-PlannerFanInGate -PlannerText (Get-PlannerFanInCheckpoint -NextStep 'EPIC_EXECUTION_READY')

        # Assert
        $decision.permissionDecision | Should -BeExactly 'deny'
        $decision.permissionDecisionReason | Should -BeExactly ($script:DenyPrefix + 'stage K2 (planning state): next_step EPIC_EXECUTION_READY does not permit a planning fan-in merge.')
    }

    It 'GATE-K4-OTHER-BRANCH denies the merge when the target folder has another branch checked out (N1)' {
        # Arrange
        $script:HeadRef = 'refs/heads/main'

        # Act
        $decision = Invoke-PlannerFanInGate -PlannerText (Get-PlannerFanInCheckpoint)

        # Assert
        $decision.permissionDecision | Should -BeExactly 'deny'
        $decision.permissionDecisionReason | Should -BeExactly ($script:DenyPrefix + 'stage K4 (checked-out branch): epic/demo-integration is not the branch checked out in the target worktree, or this could not be verified.')
        $calls = @($script:GitCalls | Where-Object { -not $_.EndsWith('|worktree|list|--porcelain', [System.StringComparison]::Ordinal) })
        ($calls -join "`n") | Should -BeExactly "$($script:IntegrationRoot)|symbolic-ref|-q|HEAD"
    }

    It 'GATE-READER-PATH reads the planner checkpoint beneath each live worktree root' {
        # Act
        $null = Invoke-PlannerFanInGate -PlannerText (Get-PlannerFanInCheckpoint)

        # Assert
        $planner = @($script:ReadPaths | Where-Object { $_.EndsWith('/epic-planner-state.json', [System.StringComparison]::Ordinal) })
        ($planner -join "`n") | Should -BeExactly ((@($script:MainRoot, $script:IntegrationRoot) | ForEach-Object { "$_/artifacts/orchestration/epic-planner-state.json" }) -join "`n")
    }

    It 'GATE-ABSENT-FILE keeps the stage T denial when no worktree holds a planner checkpoint' {
        # Act
        $decision = Invoke-PlannerFanInGate -PlannerText $null

        # Assert
        $decision.permissionDecision | Should -BeExactly 'deny'
        $decision.permissionDecisionReason | Should -BeExactly ($script:DenyPrefix + $script:StageT)
    }

    It 'GATE-EMPTY-PLANNER denies an empty planner checkpoint file beside a valid one' {
        # Arrange
        $script:PathTypes["$($script:IntegrationRoot)/artifacts/orchestration/epic-planner-state.json"] = 'Leaf'

        # Act
        $decision = Invoke-PlannerFanInGate -PlannerText (Get-PlannerFanInCheckpoint)

        # Assert
        $decision.permissionDecision | Should -BeExactly 'deny'
        $decision.permissionDecisionReason | Should -BeExactly ($script:DenyPrefix + $script:StageK1)
    }

    It 'GATE-DIRECTORY-PLANNER denies a directory at a planner checkpoint path beside a valid checkpoint' {
        # Arrange
        $script:PathTypes["$($script:IntegrationRoot)/artifacts/orchestration/epic-planner-state.json"] = 'Container'

        # Act
        $decision = Invoke-PlannerFanInGate -PlannerText (Get-PlannerFanInCheckpoint)

        # Assert
        $decision.permissionDecision | Should -BeExactly 'deny'
        $decision.permissionDecisionReason | Should -BeExactly ($script:DenyPrefix + $script:StageK1)
    }

    It 'GATE-EMPTY-EPIC denies an empty epic checkpoint file beside a valid planner checkpoint' {
        # Arrange
        $script:PathTypes["$($script:IntegrationRoot)/artifacts/orchestration/epic-orchestrator-state.json"] = 'Leaf'

        # Act
        $decision = Invoke-PlannerFanInGate -PlannerText (Get-PlannerFanInCheckpoint)

        # Assert
        $decision.permissionDecision | Should -BeExactly 'deny'
        $decision.permissionDecisionReason | Should -BeExactly ($script:DenyPrefix + $script:StageT)
    }

    It 'GATE-DIRECTORY-EPIC denies a directory at an epic checkpoint path beside a valid planner checkpoint' {
        # Arrange
        $script:PathTypes["$($script:IntegrationRoot)/artifacts/orchestration/epic-orchestrator-state.json"] = 'Container'

        # Act
        $decision = Invoke-PlannerFanInGate -PlannerText (Get-PlannerFanInCheckpoint)

        # Assert
        $decision.permissionDecision | Should -BeExactly 'deny'
        $decision.permissionDecisionReason | Should -BeExactly ($script:DenyPrefix + $script:StageT)
    }

    It 'GATE-DRIVE-ROOT admits the merge and composes each reader path beneath a drive root with forward slashes' {
        # Arrange
        $script:MainRoot = 'D:/synthetic-worktrees/main'
        $script:IntegrationRoot = 'D:/synthetic-worktrees/integration'

        # Act
        $decision = Invoke-PlannerFanInGate -PlannerText (Get-PlannerFanInCheckpoint)

        # Assert
        $decision.permissionDecision | Should -BeExactly 'allow' -Because $decision.permissionDecisionReason
        foreach ($leaf in 'epic-orchestrator-state.json', 'epic-planner-state.json') {
            $expected = @($script:MainRoot, $script:IntegrationRoot) | ForEach-Object { "$_/artifacts/orchestration/$leaf" }
            $read = @($script:ExactPaths | Where-Object { $_.EndsWith($leaf, [System.StringComparison]::Ordinal) } | Select-Object -Unique)
            ($read -join "`n") | Should -BeExactly ($expected -join "`n") -Because "the reader of $leaf receives these exact paths"
        }
    }
}
