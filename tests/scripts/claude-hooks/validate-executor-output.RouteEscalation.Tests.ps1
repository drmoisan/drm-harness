#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    The executor stop hook applied to a small-path run that stops with ROUTE-ESCALATION (issue #1336).

.DESCRIPTION
    A valid escalation line permits a stop with unchecked tasks; failing any one condition leaves the
    existing refusal. Plan and issue.md lines come from a Pester mock of Get-PlanFileContent. No test
    creates, reads, or deletes a file.
#>

BeforeDiscovery {
    Import-Module (Join-Path $PSScriptRoot '../../../.claude/lib/orchestrator-state/OrchestratorStateRouteDecision.psm1') -Force
    $script:SignalRow = @(Get-OrchestratorRouteRiskSignal | ForEach-Object { @{ Signal = $_ } })
}

BeforeAll {
    $script:HookPath = (Resolve-Path (Join-Path $PSScriptRoot '../../../.claude/hooks/validate-executor-output.ps1')).Path
    . $script:HookPath
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
    Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot' -Surface 'Claude'

    $script:PlanFile = '.dev/active/foo/plan.2027-01-01T10-00.md'
    $script:ValidLine = 'ROUTE-ESCALATION: cause_unknown at [P1-T2]'
    $script:PlanText = @('- [x] [P1-T1] First', '- [ ] [P1-T2] Second', '- [ ] [P1-T3] Third')

    # Return the hook decision for the given output lines, plan lines, and issue.md lines.
    function Get-EscalationDecision {
        param(
            [string[]] $OutputLine = @($script:ValidLine),
            [string[]] $PlanLine = $script:PlanText,
            [AllowNull()][string[]] $IssueLine = @('# Issue', '- Work Mode: minor-audit')
        )

        $script:ServedPlan = @{ Exists = $true; Lines = $PlanLine }
        $script:ServedIssue = if ($null -eq $IssueLine) { @{ Exists = $false; Lines = @() } } else { @{ Exists = $true; Lines = $IssueLine } }
        Mock -CommandName Get-PlanFileContent -MockWith { if ($Path -match '[\\/]foo[\\/]issue\.md$') { $script:ServedIssue } else { $script:ServedPlan } }
        return Get-ExecutorOutputBlockDecision -AgentOutput ((@("plan-path: $script:PlanFile") + $OutputLine) -join "`n")
    }
}

Describe 'epic-state baseline isolation (issue #1105)' {
    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot' }
}

Describe 'ROUTE-ESCALATION stop of a small-path run (issue #1336)' {
    It '<Id> allows the stop' -ForEach @(
        @{ Id = 'ESC-VALID'; Line = 'ROUTE-ESCALATION: cause_unknown at [P1-T2]' }
        @{ Id = 'ESC-BLANKS'; Line = " `t ROUTE-ESCALATION: cause_unknown at [P1-T2] `t" }
        @{ Id = 'ESC-BLANKS CRLF line end'; Line = @("ROUTE-ESCALATION: cause_unknown at [P1-T2]`r", 'End of report.') }
    ) {
        $decision = Get-EscalationDecision -OutputLine $Line
        $decision.Ok | Should -BeTrue -Because $decision.Message
    }

    It 'ESC-EACH-SIGNAL allows <Signal>' -ForEach $script:SignalRow {
        (Get-EscalationDecision -OutputLine "ROUTE-ESCALATION: $Signal at [P1-T2]").Ok | Should -BeTrue
    }

    It '<Id> keeps the unchecked-task refusal' -ForEach @(
        @{ Id = 'ESC-NONE'; Argument = @{ OutputLine = @('Work is not complete.') } }
        @{ Id = 'ESC-TWO'; Argument = @{ OutputLine = @('ROUTE-ESCALATION: cause_unknown at [P1-T2]', 'ROUTE-ESCALATION: cause_unknown at [P1-T2]') } }
        @{ Id = 'ESC-VALID-AND-MALFORMED'; Argument = @{ OutputLine = @('ROUTE-ESCALATION: cause_unknown at [P1-T2]', 'ROUTE-ESCALATION: cause_unknown') } }
        @{ Id = 'ESC-MALFORMED no task'; Argument = @{ OutputLine = @('ROUTE-ESCALATION: cause_unknown') } }
        @{ Id = 'ESC-MALFORMED trailing text'; Argument = @{ OutputLine = @('ROUTE-ESCALATION: cause_unknown at [P1-T2] now') } }
        @{ Id = 'ESC-MALFORMED leading text'; Argument = @{ OutputLine = @('- ROUTE-ESCALATION: cause_unknown at [P1-T2]') } }
        @{ Id = 'ESC-CASE token'; Argument = @{ OutputLine = @('Route-Escalation: cause_unknown at [P1-T2]') } }
        @{ Id = 'ESC-CASE signal'; Argument = @{ OutputLine = @('ROUTE-ESCALATION: Cause_Unknown at [P1-T2]') } }
        @{ Id = 'ESC-CASE task'; Argument = @{ OutputLine = @('ROUTE-ESCALATION: cause_unknown at [p1-t2]') } }
        @{ Id = 'ESC-UNKNOWN-SIGNAL'; Argument = @{ OutputLine = @('ROUTE-ESCALATION: other_signal at [P1-T2]') } }
        @{ Id = 'ESC-TASK-ABSENT'; Argument = @{ OutputLine = @('ROUTE-ESCALATION: cause_unknown at [P1-T9]') } }
        @{ Id = 'ESC-TASK-DUPLICATE'; Argument = @{ PlanLine = @('- [x] [P1-T2] Second', '- [ ] [P1-T2] Second again') } }
        @{ Id = 'ESC-TASK-CHECKED'; Argument = @{ OutputLine = @('ROUTE-ESCALATION: cause_unknown at [P1-T1]') } }
        @{ Id = 'ESC-FULL-MODE bug'; Argument = @{ IssueLine = @('- Work Mode: full-bug') } }
        @{ Id = 'ESC-FULL-MODE feature'; Argument = @{ IssueLine = @('- Work Mode: full-feature') } }
        @{ Id = 'ESC-ISSUE-MISSING'; Argument = @{ IssueLine = $null } }
        @{ Id = 'ESC-MARKER-MISSING'; Argument = @{ IssueLine = @('# Issue', 'No marker.') } }
    ) {
        # Act
        $decision = Get-EscalationDecision @Argument

        # Assert
        $decision.Ok | Should -BeFalse
        $decision.Repairable | Should -BeTrue
        $decision.Message | Should -Match 'unchecked task'
    }

    It 'ESC-REFUSAL-TEXT keeps the exact refusal text' {
        $expected = "atomic-executor hook: plan file '$script:PlanFile' has 2 unchecked task(s) at line(s) 2, 3. All - [ ] items must be ticked to - [x] before termination."
        (Get-EscalationDecision -OutputLine 'ROUTE-ESCALATION: other_signal at [P1-T2]').Message | Should -BeExactly $expected
    }

    It 'ESC-BLOCKED-TOKEN leaves output with the BLOCKED token to the existing check' {
        $decision = Get-EscalationDecision -OutputLine $script:ValidLine, 'BLOCKED'
        $decision.Ok | Should -BeFalse
        $decision.Repairable | Should -BeFalse
        $decision.Message | Should -Match 'blocking is permitted only during preflight'
    }

    It 'ESC-IMPORT-FAILURE blocks through the dependency guard' {
        # Arrange
        Mock -CommandName Import-Module -MockWith { if ([string]$Name -match 'OrchestratorStateRouteDecision\.psm1$') { throw 'synthetic load failure' } }

        try {
            # Act
            . $script:HookPath
            $decision = Get-HookDependencyFailureDecision -HookEvent SubagentStop -ReasonPrefix 'validate-executor-output:'

            # Assert
            $decision.ExitCode | Should -Be 2
            $decision.Reason | Should -Match "the dependency 'OrchestratorStateRouteDecision\.psm1' failed to load"
        } finally {
            $script:HookDependencyFailures = [System.Collections.Generic.List[object]]::new()
        }
    }
}
