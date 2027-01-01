#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    The small-route exemption of the Claude batch-budget hooks (issue #1336).

.DESCRIPTION
    A checkpoint on route small is exempt from the production-file cap only while its
    route_decision is a valid small decision. Each case runs both hooks with three
    counted files and asks for a fourth. Checkpoint and state access use in-memory
    seams; no file is written.
#>

Set-StrictMode -Version Latest

BeforeDiscovery {
    $script:FileKind = @(
        @{ Kind = 'Python'; Hook = 'enforce-python-batch-budget.ps1'; Extension = 'py' }
        @{ Kind = 'PowerShell'; Hook = 'enforce-powershell-batch-budget.ps1'; Extension = 'ps1' }
    )
}

Describe 'Claude <Kind> batch budget under route_decision (issue #1336)' -ForEach $script:FileKind {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        . (Join-Path $script:RepoRoot ".claude/hooks/$Hook")
        Import-Module (Join-Path $script:RepoRoot '.claude/lib/orchestrator-state/OrchestratorStateRouteDecision.psm1') -Force
        $script:HookFunction = "Invoke-${Kind}BatchBudgetHook"
        $script:FourthFile = "src/d.$Extension"
        $script:StateText = '{"prodFiles":["src/a.X","src/b.X","src/c.X"]}'.Replace('X', $Extension)
        # U+200B is a zero-width character that -ceq treats as absent.
        $script:ZeroWidth = [string][char]0x200B

        # Return the text of a checkpoint with a valid small decision, after an edit.
        function Get-SmallCheckpoint {
            param([scriptblock] $Edit = { })

            $signals = [ordered]@{}
            foreach ($name in Get-OrchestratorRouteRiskSignal) { $signals[$name] = $false }
            $state = [ordered]@{
                route_id       = 'small'
                next_step      = 'S5_atomic_execution'
                route_decision = [ordered]@{ signals = $signals; route = 'small'; reason = 'no_floor_signal' }
            }
            $null = $state | ForEach-Object -Process $Edit
            return ($state | ConvertTo-Json -Depth 5 -Compress)
        }

        # Ask the hook for a fourth production file and return its decision record.
        function Invoke-FourthFile {
            param([AllowEmptyString()][string] $CheckpointText)

            $script:CheckpointText = $CheckpointText
            $arguments = @{
                ToolInputRaw    = (@{ tool_name = 'Write'; tool_input = @{ file_path = $script:FourthFile; content = 'x' } } | ConvertTo-Json -Compress)
                SessionId       = 'route-decision'
                Root            = '/repo'
                ReadCheckpoint  = { param([string] $Path) [void] $Path; $script:CheckpointText }
                TestPathExists  = { param([string] $Path) [void] $Path; $true }
                EnsureDirectory = { param([string] $Path) [void] $Path }
                ReadState       = { param([string] $Path) [void] $Path; $script:StateText }
                WriteState      = { param([string] $Path, [System.Collections.IDictionary] $State) [void] $Path; [void] $State }
            }
            return (& $script:HookFunction @arguments).hookSpecificOutput
        }
    }

    It '<Id> allows a fourth production file' -ForEach @(
        @{ Id = 'BUD-VALID-SMALL'; Edit = { } }
        @{ Id = 'BUD-ESCALATED-NULL'; Edit = { $_.route_decision.escalated_from = $null } }
    ) {
        (Invoke-FourthFile -CheckpointText (Get-SmallCheckpoint -Edit $Edit)).permissionDecision | Should -BeExactly 'allow'
    }

    It '<Id> keeps the cap' -ForEach @(
        @{ Id = 'BUD-NO-RECORD'; Edit = { $_.Remove('route_decision') } }
        @{ Id = 'BUD-NULL-RECORD'; Edit = { $_.route_decision = $null } }
        @{ Id = 'BUD-SIGNAL-TRUE'; Edit = { $_.route_decision.signals.cause_unknown = $true } }
        @{ Id = 'BUD-SIGNALS-INVALID missing'; Edit = { $_.route_decision.signals.Remove('cause_unknown') } }
        @{ Id = 'BUD-SIGNALS-INVALID unknown'; Edit = { $_.route_decision.signals.Remove('cause_unknown'); $_.route_decision.signals['other'] = $false } }
        @{ Id = 'BUD-SIGNALS-INVALID extra'; Edit = { $_.route_decision.signals['other'] = $false } }
        @{ Id = 'BUD-SIGNALS-INVALID case'; Edit = { $_.route_decision.signals.Remove('cause_unknown'); $_.route_decision.signals['Cause_Unknown'] = $false } }
        @{ Id = 'BUD-SIGNALS-INVALID zero-width'; Edit = { $_.route_decision.signals.Remove('cause_unknown'); $_.route_decision.signals["cause_unknown$script:ZeroWidth"] = $false } }
        @{ Id = 'BUD-SIGNALS-INVALID string'; Edit = { $_.route_decision.signals.cause_unknown = 'false' } }
        @{ Id = 'BUD-SIGNALS-INVALID zero'; Edit = { $_.route_decision.signals.cause_unknown = 0 } }
        @{ Id = 'BUD-SIGNALS-INVALID null'; Edit = { $_.route_decision.signals = $null } }
        @{ Id = 'BUD-ROUTE-MISMATCH large'; Edit = { $_.route_decision.route = 'large' } }
        @{ Id = 'BUD-ROUTE-MISMATCH case'; Edit = { $_.route_decision.route = 'Small' } }
        @{ Id = 'BUD-ROUTE-MISMATCH absent'; Edit = { $_.route_decision.Remove('route') } }
        @{ Id = 'BUD-ROUTE-MISMATCH selected'; Edit = { $_.route_id = 'epic' } }
        @{ Id = 'BUD-SELECTED-CASE'; Edit = { $_.route_id = 'SMALL' } }
        @{ Id = 'BUD-ESCALATED-SMALL'; Edit = { $_.route_decision.escalated_from = 'small' } }
        @{ Id = 'BUD-TERMINAL next step'; Edit = { $_.next_step = 'complete' } }
        @{ Id = 'BUD-TERMINAL completed step'; Edit = { $_.completed_steps = @('S12_complete') } }
        @{ Id = 'BUD-VALUE-ZERO-WIDTH selected'; Edit = { $_.route_id = "small$script:ZeroWidth" } }
        @{ Id = 'BUD-VALUE-ZERO-WIDTH route'; Edit = { $_.route_decision.route = "small$script:ZeroWidth" } }
        @{ Id = 'BUD-VALUE-ZERO-WIDTH escalated'; Edit = { $_.route_decision.escalated_from = "small$script:ZeroWidth" } }
        @{ Id = 'BUD-NAME-CASE record'; Edit = { $record = $_.route_decision; $_.Remove('route_decision'); $_['Route_Decision'] = $record } }
        @{ Id = 'BUD-NAME-CASE route'; Edit = { $_.route_decision.Remove('route'); $_.route_decision['Route'] = 'small' } }
        @{ Id = 'BUD-NAME-CASE signals'; Edit = { $signals = $_.route_decision.signals; $_.route_decision.Remove('signals'); $_.route_decision['Signals'] = $signals } }
    ) {
        (Invoke-FourthFile -CheckpointText (Get-SmallCheckpoint -Edit $Edit)).permissionDecision | Should -BeExactly 'deny'
    }

    It 'BUD-READ-FAILURE keeps the cap when reading the route fails' {
        Mock -CommandName Get-BatchBudgetSelectedRoute -MockWith { throw 'route read failed' }

        Test-BatchBudgetLargePathRoute -CheckpointText (Get-SmallCheckpoint) | Should -BeFalse

        Should -Invoke -CommandName Get-BatchBudgetSelectedRoute -Times 1 -Exactly
    }

    It 'BUD-DIRECT-MODE keeps the cap without a checkpoint' {
        (Invoke-FourthFile -CheckpointText '').permissionDecision | Should -BeExactly 'deny'
    }

    It 'BUD-DENY-TEXT names an orchestrated path without a file cap' {
        $reason = (Invoke-FourthFile -CheckpointText '').permissionDecisionReason
        $reason.Contains('A change of this size belongs on an orchestrated path without a production-file cap. Route the change through /orchestrate.') | Should -BeTrue
        $reason.Contains('large path') | Should -BeFalse
    }

    It 'BUD-NAMES-EQUAL-MODULE holds the signal names of the module' {
        # Arrange: read the one assignment of the inline names.
        $helper = Join-Path $script:RepoRoot '.claude/hooks/enforce-batch-budget-route.ps1'
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($helper, [ref]$null, [ref]$null)
        $assignment = @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.AssignmentStatementAst] -and $node.Left.Extent.Text -eq '$riskSignals' }, $true))

        # Act
        $names = @($assignment[0].Right.FindAll({ param($node) $node -is [System.Management.Automation.Language.StringConstantExpressionAst] }, $true).Value)

        # Assert
        $names -join ',' | Should -BeExactly ((Get-OrchestratorRouteRiskSignal) -join ',')
    }
}
