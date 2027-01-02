#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Row observation tests of EpicMergeGateDirectPlanner.Cases.Helpers.ps1 (issue #1307).

.DESCRIPTION
    Proves that a completed row evaluation records its git calls, its expected git calls, and its gh
    call count, that a second read does not evaluate the row again, and that no observation depends on
    case order or on another row. The suite dot-sources the case helper only. It loads no hook: the two
    exe seams and the decision function are in-memory stand-ins, and the decision stand-in counts its
    calls. No case starts a process or writes a file.
#>

BeforeAll {
    # Stand-ins for the functions that the hook supplies to the twin suites; the helper mocks the two exe seams.
    function Invoke-DocsOnlyGitExe { param([string] $WorktreeRoot, [string[]] $GitArgs) throw "The git seam is not mocked ($WorktreeRoot $GitArgs)." }
    function Invoke-DocsOnlyGhExe { param([string[]] $GhArgs) throw "The gh seam is not mocked ($GhArgs)." }
    function Get-EpicMergeGateDirectMergeDecision {
        param([string] $CommandText, [scriptblock] $GetSessionRoot, [Parameter(ValueFromRemainingArguments)] $Reader)
        $null = $Reader
        $script:EvaluationCount++
        if ($script:EvaluationThrows) { throw 'the evaluation failed' }
        $null = Invoke-DocsOnlyGitExe -WorktreeRoot (& $GetSessionRoot) -GitArgs @('worktree', 'list', '--porcelain')
        for ($call = 0; $call -lt $script:GhCallPerEvaluation; $call++) {
            try { $null = Invoke-DocsOnlyGhExe -GhArgs @('api') } catch { $script:GhFailure.Add("$_") }
        }
        return [ordered]@{ Applies = $true; Allowed = $false; Reason = $CommandText }
    }
}

AfterAll {
    Remove-Item -LiteralPath 'Function:\Invoke-DocsOnlyGitExe', 'Function:\Invoke-DocsOnlyGhExe', 'Function:\Get-EpicMergeGateDirectMergeDecision' -ErrorAction SilentlyContinue
}

Describe 'direct-planner row observations (issue #1307)' {
    BeforeEach {
        . (Join-Path $PSScriptRoot 'EpicMergeGateDirectPlanner.Cases.Helpers.ps1')
        Register-EpicMergeGateDirectPlannerMock
        $script:EvaluationCount = 0
        $script:EvaluationThrows = $false
        $script:GhCallPerEvaluation = 0
        $script:GhFailure = [System.Collections.Generic.List[string]]::new()
        $entries = @((Import-EpicMergeGateDirectPlannerTable).entries)
        $script:FirstId = [string] $entries[0].id
        $script:AdmitId = [string] @($entries | Where-Object { $_.expect -ceq 'ADMIT' })[0].id
    }

    It 'OBS-RECORDED records the git calls, the expected git calls, and the gh call count of an evaluation' {
        # Act
        $null = Invoke-EpicMergeGateDirectPlannerCase -Id $script:AdmitId
        $expected = @($script:PlannerCase.GitCalls)
        $observation = Get-EpicMergeGateDirectPlannerRowObservation -Id $script:AdmitId

        # Assert: the stand-in makes the listing call only, and the spec table expects six calls.
        $script:EvaluationCount | Should -Be 1
        $observation.GitCalls | Should -Be @("$($script:PlannerCase.SessionRoot)|worktree|list|--porcelain")
        $observation.ExpectedGitCalls | Should -Be $expected
        $observation.ExpectedGitCalls.Count | Should -Be 6
        $observation.GhCallCount | Should -Be 0
    }

    It 'OBS-SECOND-READ does not evaluate a row again' {
        # Act
        $first = Get-EpicMergeGateDirectPlannerRowObservation -Id $script:FirstId
        $second = Get-EpicMergeGateDirectPlannerRowObservation -Id $script:FirstId

        # Assert
        $script:EvaluationCount | Should -Be 1
        $second.GitCalls | Should -Be $first.GitCalls
    }

    It 'OBS-MISSING evaluates a row that has no observation' {
        # Act
        $observation = Get-EpicMergeGateDirectPlannerRowObservation -Id $script:AdmitId

        # Assert
        $script:EvaluationCount | Should -Be 1
        $observation.GitCalls.Count | Should -Be 1
    }

    It 'OBS-THROW records nothing for an evaluation that throws' {
        # Arrange
        $script:EvaluationThrows = $true

        # Act and assert: the next read evaluates the row again.
        { Invoke-EpicMergeGateDirectPlannerCase -Id $script:FirstId } | Should -Throw -ExpectedMessage 'the evaluation failed'
        $script:PlannerRowObservation.Count | Should -Be 0
        $script:EvaluationThrows = $false
        (Get-EpicMergeGateDirectPlannerRowObservation -Id $script:FirstId).GitCalls.Count | Should -Be 1
        $script:EvaluationCount | Should -Be 2
    }

    It 'OBS-KEY-CASE keeps a case variant of a row id distinct' {
        # Arrange: an observation under the case variant of the id.
        $variant = if ($script:FirstId -cne $script:FirstId.ToUpperInvariant()) { $script:FirstId.ToUpperInvariant() } else { $script:FirstId.ToLowerInvariant() }
        $variant | Should -Not -BeExactly $script:FirstId
        $script:PlannerRowObservation[$variant] = [pscustomobject]@{ GitCalls = [string[]]@('variant'); ExpectedGitCalls = [string[]]@(); GhCallCount = 7 }

        # Act
        $observation = Get-EpicMergeGateDirectPlannerRowObservation -Id $script:FirstId

        # Assert
        $script:EvaluationCount | Should -Be 1
        $observation.GitCalls | Should -Not -Contain 'variant'
        $observation.GhCallCount | Should -Be 0
    }

    It 'OBS-RELOAD-EMPTY starts with no observation after the helper is loaded' {
        # Arrange
        $null = Get-EpicMergeGateDirectPlannerRowObservation -Id $script:FirstId

        # Act
        . (Join-Path $PSScriptRoot 'EpicMergeGateDirectPlanner.Cases.Helpers.ps1')

        # Assert
        $script:PlannerRowObservation.Count | Should -Be 0
        $null = Get-EpicMergeGateDirectPlannerRowObservation -Id $script:FirstId
        $script:EvaluationCount | Should -Be 2
    }

    It 'OBS-GH-COUNT counts each gh call before it throws and restarts for the next evaluation' {
        # Act
        $script:GhCallPerEvaluation = 2
        $null = Invoke-EpicMergeGateDirectPlannerCase -Id $script:FirstId
        $script:GhCallPerEvaluation = 1
        $null = Invoke-EpicMergeGateDirectPlannerCase -Id $script:AdmitId

        # Assert
        $script:GhFailure | Should -Be (@('The planning fan-in route makes no gh call.') * 3)
        (Get-EpicMergeGateDirectPlannerRowObservation -Id $script:FirstId).GhCallCount | Should -Be 2
        (Get-EpicMergeGateDirectPlannerRowObservation -Id $script:AdmitId).GhCallCount | Should -Be 1
    }

    It 'OBS-GH-REPORT reports a row that called gh and no other row' {
        # Arrange
        $script:GhCallPerEvaluation = 1
        $null = Invoke-EpicMergeGateDirectPlannerCase -Id $script:FirstId
        $script:GhCallPerEvaluation = 0
        $null = Invoke-EpicMergeGateDirectPlannerCase -Id $script:AdmitId

        # Act and assert
        Get-EpicMergeGateDirectPlannerGhCallFinding -Id $script:FirstId | Should -BeExactly "${firstId}: gh calls"
        Get-EpicMergeGateDirectPlannerGhCallFinding -Id $script:AdmitId | Should -BeNullOrEmpty
    }

    It 'OBS-READ-ONLY keeps the stored observation when a returned one is changed' {
        # Arrange
        $returned = Get-EpicMergeGateDirectPlannerRowObservation -Id $script:FirstId
        $original = $returned.GitCalls[0]
        $originalExpected = $returned.ExpectedGitCalls[0]

        # Act
        $returned.GitCalls[0] = 'changed'
        $returned.ExpectedGitCalls[0] = 'changed'
        $returned.GhCallCount = 9
        $again = Get-EpicMergeGateDirectPlannerRowObservation -Id $script:FirstId

        # Assert
        $again.GitCalls[0] | Should -BeExactly $original
        $again.ExpectedGitCalls[0] | Should -BeExactly $originalExpected
        $again.GhCallCount | Should -Be 0
    }

    It 'OBS-OTHER-ROW keeps an observation when another row is evaluated' {
        # Arrange
        $before = Get-EpicMergeGateDirectPlannerRowObservation -Id $script:AdmitId

        # Act
        $null = Invoke-EpicMergeGateDirectPlannerCase -Id $script:FirstId
        $after = Get-EpicMergeGateDirectPlannerRowObservation -Id $script:AdmitId

        # Assert
        $after.GitCalls | Should -Be $before.GitCalls
        $after.ExpectedGitCalls | Should -Be $before.ExpectedGitCalls
        $script:EvaluationCount | Should -Be 2
    }

    It 'OBS-CLEANUP removes every function that the helper defines, apart from the clean-up function' {
        # Arrange: the function names come from the syntax tree of the helper.
        $path = Join-Path $PSScriptRoot 'EpicMergeGateDirectPlanner.Cases.Helpers.ps1'
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($path, [ref] $null, [ref] $null)
        $names = @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true) | ForEach-Object { $_.Name })
        $names | Should -Contain 'Get-EpicMergeGateDirectPlannerRowObservation'
        $names | Should -Contain 'Get-EpicMergeGateDirectPlannerGhCallFinding'

        # Act
        Remove-EpicMergeGateDirectPlannerCaseFunction

        # Assert
        @($names | Where-Object { Test-Path -LiteralPath "Function:\$_" }) | Should -Be @('Remove-EpicMergeGateDirectPlannerCaseFunction')
    }
}
