#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of UxBlockedReason.psm1 (issue #1326).
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-workflow/UxWorkflow.psm1') -Force -ErrorAction Stop
    . (Join-Path $PSScriptRoot 'UxWorkflow.Fixtures.ps1')
}

AfterAll {
    Remove-Module -Name UxWorkflow -Force -ErrorAction SilentlyContinue
}

Describe 'UxBlockedReason' {
    Context 'classification' {
        It '<Reason>' -ForEach @(
            @{ Reason = 'none'; Expected = 'not_blocked' }
            @{ Reason = 'human_decision_required'; Expected = 'waiting_for_human' }
            @{ Reason = 'spawn_agent_unavailable'; Expected = 'technical_failure' }
            @{ Reason = 'delegation_launch_failed'; Expected = 'technical_failure' }
            @{ Reason = 'delegate_no_receipt'; Expected = 'technical_failure' }
            @{ Reason = 'delegate_contract_incomplete'; Expected = 'technical_failure' }
            @{ Reason = 'validator_failed'; Expected = 'technical_failure' }
            @{ Reason = 'user_requested_stop'; Expected = 'technical_failure' }
            @{ Reason = 'premise_falsified'; Expected = 'external_dependency' }
            @{ Reason = 'external_dependency'; Expected = 'external_dependency' }
            @{ Reason = 'policy_hold'; Expected = 'external_dependency' }
            @{ Reason = 'awaiting_ci'; Expected = 'external_dependency' }
        ) {
            Get-UxBlockerClassification -BlockedReason $Reason | Should -BeExactly $Expected
        }

        It 'unknown-throws' { { Get-UxBlockerClassification -BlockedReason 'waiting' } | Should -Throw -ExpectedMessage "*'waiting'*" }

        It 'case-variant-throws' { { Get-UxBlockerClassification -BlockedReason 'None' } | Should -Throw -ExpectedMessage "*'None'*" }

        It 'parity-with-orchestrator-state' {
            # Arrange: read both list pairs inside their own module scopes.
            $owner = Import-Module (Join-Path $script:RepoRoot '.claude/lib/orchestrator-state/OrchestratorState.psm1') -PassThru -Force -ErrorAction Stop
            $library = Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-workflow/UxBlockedReason.psm1') -PassThru -Force -ErrorAction Stop

            # Act
            $expectedMechanical = [System.Collections.Generic.HashSet[string]]::new([string[]]@(& $owner { $script:MECHANICAL_BLOCKED_REASONS }))
            $expectedOther = [System.Collections.Generic.HashSet[string]]::new([string[]]@(& $owner { $script:NON_MECHANICAL_BLOCKED_REASONS }))
            $mechanical = [string[]]@(& $library { $script:MechanicalBlockedReason })
            $other = [string[]]@(& $library { $script:NonMechanicalBlockedReason })

            # Assert
            $expectedMechanical.Count | Should -BeGreaterThan 0
            $expectedMechanical.SetEquals($mechanical) | Should -BeTrue
            $expectedOther.SetEquals($other) | Should -BeTrue
        }
    }
}
