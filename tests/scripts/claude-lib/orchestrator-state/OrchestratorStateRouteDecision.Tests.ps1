#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    The risk rule and the route_decision completion checks in PowerShell (issue #1336).

.DESCRIPTION
    The committed corpus tests/fixtures/orchestrator_state_route_decision/corpus.json pins every
    result to the Python and TypeScript twins. It is read in place. The checkpoint loads of the last
    context are mocked, so no file is written and no process is started.
#>

BeforeDiscovery {
    $corpusPath = (Resolve-Path "$PSScriptRoot/../../../../tests/fixtures/orchestrator_state_route_decision/corpus.json").Path
    $corpus = Get-Content -LiteralPath $corpusPath -Raw | ConvertFrom-Json
    $script:ResolverCase = @($corpus.resolver_cases | ForEach-Object { @{ Id = $_.id; Case = $_ } })
    $script:CompletionCase = @($corpus.completion_cases | ForEach-Object { @{ Id = $_.id; Case = $_ } })
}

BeforeAll {
    $script:LibDir = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/orchestrator-state").Path
    $script:CorpusPath = (Resolve-Path "$PSScriptRoot/../../../../tests/fixtures/orchestrator_state_route_decision/corpus.json").Path
    Import-Module (Join-Path $script:LibDir 'OrchestratorState.psm1') -Force
    Import-Module (Join-Path $script:LibDir 'OrchestratorStateCompletion.psm1') -Force
    Import-Module (Join-Path $script:LibDir 'OrchestratorStateRouteDecision.psm1') -Force
}

Describe 'route_decision corpus (issue #1336)' {
    It 'RD-CORPUS resolves <Id>' -ForEach $script:ResolverCase {
        # Act
        $actual = Resolve-OrchestratorRouteDecision -Signals $Case.signals

        # Assert
        $actual.route | Should -BeExactly $Case.route
        $actual.reason | Should -BeExactly $Case.reason
    }

    It 'RD-CORPUS checks <Id> at completion' -ForEach $script:CompletionCase {
        # Act
        $actual = @(Get-OrchestratorStateRouteDecisionError -State $Case.checkpoint) -join "`n"

        # Assert
        $actual | Should -BeExactly (@($Case.errors) -join "`n")
    }

    It 'RD-KNOWN-NAMES holds exactly the signal names of the corpus' {
        $known = (Get-Content -LiteralPath $script:CorpusPath -Raw | ConvertFrom-Json).known_signals
        (Get-OrchestratorRouteRiskSignal) -join ',' | Should -BeExactly ($known -join ',')
    }

    It 'RD-EXPORTS exports exactly the three functions' {
        $names = @((Get-Module -Name 'OrchestratorStateRouteDecision').ExportedFunctions.Keys | Sort-Object)
        $names -join ',' | Should -BeExactly 'Get-OrchestratorRouteRiskSignal,Get-OrchestratorStateRouteDecisionError,Resolve-OrchestratorRouteDecision'
    }
}

Describe 'route_decision in the completion gate (issue #1336)' {
    BeforeAll {
        $script:FixtureJson = '{"route_id": "small", "epic_mode": true, "fast_mode": true, "completed_steps": [], "route_decision": []}'
        $script:ObjectError = 'Checkpoint completion validation failed: route_decision must be an object.'
        Mock -ModuleName 'OrchestratorState' -CommandName Test-Path -MockWith { $true }
        Mock -ModuleName 'OrchestratorState' -CommandName Get-Content -MockWith { $script:FixtureJson }
    }

    It 'RD-ONLY-COMPLETION gives no error outside the completion gate' {
        # Act
        $plain = (Test-OrchestratorStatePrCreationReadiness -CheckpointPath 'checkpoint.json').Output
        $complete = (Test-OrchestratorStateCompletionReadiness -CheckpointPath 'checkpoint.json').Output

        # Assert
        $plain | Should -Not -BeNullOrEmpty
        $plain.Contains($script:ObjectError) | Should -BeFalse
        $complete.Contains($script:ObjectError) | Should -BeTrue
    }

    It 'RD-ORDER follows the fast-mode child CI error directly' {
        # Act
        $lines = @((Test-OrchestratorStateCompletionReadiness -CheckpointPath 'checkpoint.json').Output -split '\r?\n')

        # Assert
        $start = [array]::IndexOf($lines, 'Checkpoint completion validation failed: fast_mode requires child_ci integration_only.')
        $start | Should -BeGreaterOrEqual 0
        $lines[$start + 1] | Should -BeExactly $script:ObjectError
        $lines[$start + 2] | Should -BeLike '*missing mandatory phase S3_promotion*'
    }
}
