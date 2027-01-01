#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Pins the tolerated, unvalidated task_trials checkpoint key for the PowerShell validator
    (issue #1337).

.DESCRIPTION
    No validator reads the key, so each shape must leave the error list of
    Get-OrchestratorStateUnconditionalError equal to the list for the same checkpoint without the
    key. A control removes a required key, which proves the validator ran. As in the stage_timing
    suite, the functions for completion read a checkpoint path, so only the plain mode is driven.
    The base checkpoint is a committed fixture read in place, and the key is added in memory.
#>

Describe 'Orchestrator-state task_trials tolerated key' {
    BeforeAll {
        $script:Root = Join-Path $PSScriptRoot '../../../..'
        Import-Module (Join-Path $script:Root '.claude/lib/orchestrator-state/OrchestratorStateUnconditional.psm1') -Force
        # Returns the error lines of the base checkpoint; Change edits the parsed object first.
        function Get-ErrorText([scriptblock] $Change = { }) {
            $state = [System.IO.File]::ReadAllText((Join-Path $script:Root 'tests/fixtures/orchestrator_state_blocked_reason_backcompat/none.json')) | ConvertFrom-Json
            & $Change $state
            @(Get-OrchestratorStateUnconditionalError -State $state) -join "`n"
        }
    }

    It 'OST-PLAIN-IGNORES-TASK-TRIALS' {
        $expected = Get-ErrorText
        $shapes = '{"parallel_tasks":true,"routine_model":false,"trial_branches":["feature/x-7-trial-P1-T1"],"task_signals":{}}', 'null', '"on"', '{"parallel_tasks":"true","routine_model":1}'
        foreach ($shape in $shapes) {
            $observed = Get-ErrorText { param($State) $State | Add-Member -NotePropertyName 'task_trials' -NotePropertyValue (ConvertFrom-Json $shape) }
            $observed | Should -BeExactly $expected -Because $shape
            $observed | Should -Not -BeLike '*task_trials*'
        }
    }

    It 'OST-CONTROL-MISSING-REQUIRED-KEY-REPORTED-WITH-TASK-TRIALS' {
        $observed = Get-ErrorText { param($State) $State | Add-Member -NotePropertyName 'task_trials' -NotePropertyValue 'on'; $State.PSObject.Properties.Remove('last_updated') }
        $observed | Should -BeLike '*Checkpoint missing required key: last_updated*'
        $observed | Should -Not -BeLike '*task_trials*'
    }
}
