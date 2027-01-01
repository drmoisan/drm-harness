#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Planning fan-in rows of the Codex epic merge gate (issue #1331).

.DESCRIPTION
    Runs the incident layout through the Codex gate: the epic planner checkpoint lies in the main
    checkout, the integration branch is checked out in a sibling worktree, no epic checkpoint exists,
    and the command is the canonical fan-in merge of a prepared child. The checkpoint texts and the
    git answers are in memory; no row starts a process or writes a file.
#>

BeforeAll {
    . (Join-Path (Resolve-Path "$PSScriptRoot/../../..").Path '.codex/hooks/enforce-epic-merge-gate.ps1')
    . (Join-Path $PSScriptRoot '../claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1')
    Import-Module (Resolve-Path (Join-Path $PSScriptRoot '../../../.claude/lib/worktree-resolution/WorktreeItemResolution.psm1')).Path -ErrorAction Stop
    Import-Module (Resolve-Path (Join-Path $PSScriptRoot '../../../.claude/lib/worktree-resolution/WorktreeRunResolution.psm1')).Path -ErrorAction Stop
    if (Get-Command Get-ChildOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Mock Get-ChildOrchestratorCheckpointContent { $null } }
    if (Get-Command Get-EpicOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Mock Get-EpicOrchestratorCheckpointContent { $null } }
    if (Get-Command Get-ParallelOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Mock Get-ParallelOrchestratorCheckpointContent { $null } }
    Mock Get-WorktreeItemCheckpointText -ModuleName WorktreeItemResolution { $null }
    Mock Get-WorktreeItemLiveRoot -ModuleName WorktreeItemResolution { $null }
    Mock Get-WorktreeRunCheckpointText -ModuleName WorktreeRunResolution { $null }

    $script:MainRoot = '/synthetic-worktrees/main'
    $script:IntegrationRoot = '/synthetic-worktrees/integration'
    $script:HeadSha = 'a' * 40
    $script:DenyPrefix = 'EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: '
    $script:StageT = 'stage T (target): the target worktree is on epic/demo-integration, which matches the integration branch pattern, but no epic checkpoint resolves for it.'
    $script:StageK1 = 'stage K1 (planner checkpoint): an epic planner checkpoint is not a readable JSON object.'
    $script:PathTypes = @{}

    # The readers of the entry point, taken from its syntax tree because the entry-point tail does not run when it is dot-sourced.
    $script:EntryAst = [System.Management.Automation.Language.Parser]::ParseFile((Join-Path (Resolve-Path "$PSScriptRoot/../../..").Path '.codex/hooks/enforce-epic-merge-gate.ps1'), [ref] $null, [ref] $null)

    function Get-PlannerFanInEntryReader {
        # Return the script block that the entry point assigns to one reader variable.
        param([Parameter(Mandatory)][string] $Name)
        $assignments = @($script:EntryAst.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.AssignmentStatementAst] -and $Node.Left.Extent.Text -ceq "`$$Name" }, $true))
        $assignments.Count | Should -Be 1 -Because "the entry point assigns `$$Name once"
        return $assignments[0].Right.Expression.ScriptBlock.GetScriptBlock()
    }

    function Invoke-PlannerFanInEntryReader {
        # Run one reader of the entry point. Get-Content is replaced for this block only: a mock of it needs the drive of the path, because -Raw is a provider parameter.
        param([Parameter(Mandatory)][string] $Name, [Parameter(Mandatory)][string] $Root)
        $content = {
            param([switch] $Raw, [string] $LiteralPath)
            if (-not $Raw -or -not $script:FileTexts.ContainsKey($LiteralPath)) { throw "The row lists no readable file $LiteralPath." }
            return $script:FileTexts[$LiteralPath]
        }
        $result = (Get-PlannerFanInEntryReader -Name $Name).InvokeWithContext(@{ 'Get-Content' = $content }, $null, $Root)
        $result.Count | Should -Be 1 -Because "the reader $Name returns one value"
        return $result[0]
    }

    function Invoke-PlannerFanInEntryGate {
        # Run the gate from the main checkout with the readers of the entry point over synthetic paths.
        param([AllowNull()] $PlannerText)
        $planner = "$($script:MainRoot)/artifacts/orchestration/epic-planner-state.json"
        $script:PlannerText = $PlannerText
        $script:PathTypes[$planner] = 'Leaf'
        $script:FileTexts = @{}
        foreach ($path in $script:PathTypes.Keys) { $script:FileTexts[$path] = $null }
        $script:FileTexts[$planner] = $PlannerText
        $command = "git -C $($script:IntegrationRoot) merge --no-ff --no-edit $($script:HeadSha)"
        return Invoke-CodexEpicMergeDecision -PayloadRaw (@{ tool_name = 'Bash'; tool_input = @{ command = $command } } | ConvertTo-Json -Compress) -ChildCheckpointRaw '' -EpicCheckpointRaw '' -RepositoryRoot $script:MainRoot `
            -ReadEpicCheckpointText { param($Root) Invoke-PlannerFanInEntryReader -Name 'readEpic' -Root $Root } -ReadChildCheckpointText { param($Root) $null = $Root; $null } -ReadPlannerCheckpointText { param($Root) Invoke-PlannerFanInEntryReader -Name 'readPlanner' -Root $Root }
    }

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
        # Run the gate from the main checkout. The planner reader is passed only when the function exposes it.
        param([AllowNull()] $PlannerText, [switch] $WithoutPlannerReader)
        $script:PlannerText = $PlannerText
        $command = "git -C $($script:IntegrationRoot) merge --no-ff --no-edit $($script:HeadSha)"
        $arguments = @{
            PayloadRaw              = (@{ tool_name = 'Bash'; tool_input = @{ command = $command } } | ConvertTo-Json -Compress)
            ChildCheckpointRaw      = ''
            EpicCheckpointRaw       = ''
            RepositoryRoot          = $script:MainRoot
            ReadEpicCheckpointText  = { param($Root) $null = $Root; $null }
            ReadChildCheckpointText = { param($Root) $null = $Root; $null }
        }
        if (-not $WithoutPlannerReader -and (Get-Command Invoke-CodexEpicMergeDecision).Parameters.ContainsKey('ReadPlannerCheckpointText')) {
            $arguments.ReadPlannerCheckpointText = { param($Root) if ($Root -ceq $script:MainRoot) { $script:PlannerText } else { $null } }
        }
        return Invoke-CodexEpicMergeDecision @arguments
    }

    Mock Test-Path -ParameterFilter { [string]$LiteralPath -like '*synthetic-worktrees*' } {
        # A synthetic path exists only when the row lists it; the separators are compared as received.
        $script:ReadPaths.Add([string]$LiteralPath)
        $type = $script:PathTypes[[string]$LiteralPath]
        return ($null -ne $type -and (@('', 'Any', $type) -ccontains [string]$PathType))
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
    foreach ($name in 'Get-PlannerFanInCheckpoint', 'Invoke-PlannerFanInGate', 'Get-PlannerFanInEntryReader', 'Invoke-PlannerFanInEntryReader', 'Invoke-PlannerFanInEntryGate') { Remove-Item -LiteralPath "Function:\$name" -ErrorAction SilentlyContinue }
}

Describe 'Codex epic merge gate during the planning fan-in (issue #1331)' {
    BeforeEach {
        $script:HeadRef = 'refs/heads/epic/demo-integration'
        $script:GitCalls = [System.Collections.Generic.List[string]]::new()
        $script:PathTypes = @{}
        $script:ReadPaths = [System.Collections.Generic.List[string]]::new()
        $script:MainRoot = '/synthetic-worktrees/main'
        $script:IntegrationRoot = '/synthetic-worktrees/integration'
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    It 'INCIDENT-ADMIT admits the canonical fan-in merge of a prepared child (AC-1)' {
        # Act
        $decision = Invoke-PlannerFanInGate -PlannerText (Get-PlannerFanInCheckpoint)

        # Assert
        $decision | Should -BeNullOrEmpty -Because ([string]$decision.hookSpecificOutput.permissionDecisionReason)
    }

    It 'GATE-K2-READY denies the same merge once the plan is ready for execution (AC-20)' {
        # Act
        $decision = Invoke-PlannerFanInGate -PlannerText (Get-PlannerFanInCheckpoint -NextStep 'EPIC_EXECUTION_READY')

        # Assert
        $decision.hookSpecificOutput.permissionDecision | Should -BeExactly 'deny'
        $decision.hookSpecificOutput.permissionDecisionReason | Should -BeExactly ($script:DenyPrefix + 'stage K2 (planning state): next_step EPIC_EXECUTION_READY does not permit a planning fan-in merge.')
    }

    It 'GATE-K4-OTHER-BRANCH denies the merge when the target folder has another branch checked out (N1)' {
        # Arrange
        $script:HeadRef = 'refs/heads/main'

        # Act
        $decision = Invoke-PlannerFanInGate -PlannerText (Get-PlannerFanInCheckpoint)

        # Assert
        $decision.hookSpecificOutput.permissionDecision | Should -BeExactly 'deny'
        $decision.hookSpecificOutput.permissionDecisionReason | Should -BeExactly ($script:DenyPrefix + 'stage K4 (checked-out branch): epic/demo-integration is not the branch checked out in the target worktree, or this could not be verified.')
        $calls = @($script:GitCalls | Where-Object { -not $_.EndsWith('|worktree|list|--porcelain', [System.StringComparison]::Ordinal) })
        ($calls -join "`n") | Should -BeExactly "$($script:IntegrationRoot)|symbolic-ref|-q|HEAD"
    }

    It 'GATE-NO-PLANNER-READER keeps the leg enabled and the stage T denial without the planner reader' {
        # Act
        $decision = Invoke-PlannerFanInGate -PlannerText (Get-PlannerFanInCheckpoint) -WithoutPlannerReader

        # Assert
        $decision.hookSpecificOutput.permissionDecision | Should -BeExactly 'deny'
        $decision.hookSpecificOutput.permissionDecisionReason | Should -BeExactly ($script:DenyPrefix + $script:StageT)
    }

    It 'GATE-EMPTY-PLANNER denies an empty planner checkpoint file beside a valid one' {
        # Arrange
        $script:PathTypes["$($script:IntegrationRoot)/artifacts/orchestration/epic-planner-state.json"] = 'Leaf'

        # Act
        $decision = Invoke-PlannerFanInEntryGate -PlannerText (Get-PlannerFanInCheckpoint)

        # Assert
        $decision.hookSpecificOutput.permissionDecision | Should -BeExactly 'deny'
        $decision.hookSpecificOutput.permissionDecisionReason | Should -BeExactly ($script:DenyPrefix + $script:StageK1)
    }

    It 'GATE-DIRECTORY-PLANNER denies a directory at a planner checkpoint path beside a valid checkpoint' {
        # Arrange
        $script:PathTypes["$($script:IntegrationRoot)/artifacts/orchestration/epic-planner-state.json"] = 'Container'

        # Act
        $decision = Invoke-PlannerFanInEntryGate -PlannerText (Get-PlannerFanInCheckpoint)

        # Assert
        $decision.hookSpecificOutput.permissionDecision | Should -BeExactly 'deny'
        $decision.hookSpecificOutput.permissionDecisionReason | Should -BeExactly ($script:DenyPrefix + $script:StageK1)
    }

    It 'GATE-EMPTY-EPIC denies an empty epic checkpoint file beside a valid planner checkpoint' {
        # Arrange
        $script:PathTypes["$($script:IntegrationRoot)/artifacts/orchestration/epic-orchestrator-state.json"] = 'Leaf'

        # Act
        $decision = Invoke-PlannerFanInEntryGate -PlannerText (Get-PlannerFanInCheckpoint)

        # Assert
        $decision.hookSpecificOutput.permissionDecision | Should -BeExactly 'deny'
        $decision.hookSpecificOutput.permissionDecisionReason | Should -BeExactly ($script:DenyPrefix + $script:StageT)
    }

    It 'GATE-DIRECTORY-EPIC denies a directory at an epic checkpoint path beside a valid planner checkpoint' {
        # Arrange
        $script:PathTypes["$($script:IntegrationRoot)/artifacts/orchestration/epic-orchestrator-state.json"] = 'Container'

        # Act
        $decision = Invoke-PlannerFanInEntryGate -PlannerText (Get-PlannerFanInCheckpoint)

        # Assert
        $decision.hookSpecificOutput.permissionDecision | Should -BeExactly 'deny'
        $decision.hookSpecificOutput.permissionDecisionReason | Should -BeExactly ($script:DenyPrefix + $script:StageT)
    }

    It 'GATE-DRIVE-ROOT admits the merge and composes each reader path beneath a drive root with forward slashes' {
        # Arrange
        $script:MainRoot = 'D:/synthetic-worktrees/main'
        $script:IntegrationRoot = 'D:/synthetic-worktrees/integration'

        # Act
        $decision = Invoke-PlannerFanInEntryGate -PlannerText (Get-PlannerFanInCheckpoint)

        # Assert
        $decision | Should -BeNullOrEmpty -Because ([string]$decision.hookSpecificOutput.permissionDecisionReason)
        foreach ($leaf in 'epic-orchestrator-state.json', 'epic-planner-state.json') {
            $expected = @($script:MainRoot, $script:IntegrationRoot) | ForEach-Object { "$_/artifacts/orchestration/$leaf" }
            $read = @($script:ReadPaths | Where-Object { $_.EndsWith($leaf, [System.StringComparison]::Ordinal) } | Select-Object -Unique)
            ($read -join "`n") | Should -BeExactly ($expected -join "`n") -Because "the reader of $leaf receives these exact paths"
        }
    }
}
