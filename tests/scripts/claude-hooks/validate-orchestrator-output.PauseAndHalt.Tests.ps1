#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Pause and recorded-halt rows PH-1 to PH-18 of validate-orchestrator-output.ps1 (issue #1333).

.DESCRIPTION
    A stop is a pause when a running child agent of the stopping agent is proven by the payload and
    the child's metadata file. A valid recorded halt blocks once and is then released. A completion
    claim with unmet requirements, and a malformed halt, block on every stop. "Both stops" means
    stop_hook_active absent and true.

    Pause rows name agent-parent-1.jsonl in the committed fixture folder as the transcript, so the
    default metadata reader runs; that transcript does not exist and is never read. Checkpoint text,
    the transcript head, the worktree list, and the routing result are in-memory seams. PH-16 swaps
    the console streams and restores them. No row creates a file or reads a clock.
#>

[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Injected routing stubs mirror the production $Invoker scriptblock signature param($Path, $Type) for testing')]
param()

BeforeDiscovery {
    $script:TypeRows = @(
        @{ Type = 'orchestrator-state' }
        @{ Type = 'epic-orchestrator-state' }
        @{ Type = 'parallel-orchestrator-state' }
    )
    $script:CoordinatorRows = @($script:TypeRows | Select-Object -Skip 1)
    $script:FullCheckRows = @(
        @{ Case = 'the child is absent'; Json = '[]'; Set = @{}; Remove = @() }
        @{ Case = 'the child failed'; Json = '[{"id":"child-1","type":"subagent","status":"failed"}]'; Set = @{}; Remove = @() }
        @{ Case = 'the child completed'; Json = '[{"id":"child-1","type":"subagent","status":"completed"}]'; Set = @{}; Remove = @() }
        @{ Case = 'only the agent itself runs'; Json = '[{"id":"parent-1","type":"subagent","status":"running"}]'; Set = @{}; Remove = @() }
        @{ Case = 'the child belongs to another parent'; Json = '[{"id":"child-2","type":"subagent","status":"running"}]'; Set = @{}; Remove = @() }
        @{ Case = 'only a shell and a monitor run'; Json = '[{"id":"child-1","type":"shell","status":"running"},{"id":"child-1","type":"monitor","status":"running"}]'; Set = @{}; Remove = @() }
        @{ Case = 'agent_id is missing'; Json = '[{"id":"child-1","type":"subagent","status":"running"}]'; Set = @{}; Remove = @('agent_id') }
        @{ Case = 'background_tasks is an object'; Json = '{"id":"child-1","type":"subagent","status":"running"}'; Set = @{}; Remove = @() }
        @{ Case = 'the transcript leaf does not match'; Json = '[{"id":"child-1","type":"subagent","status":"running"}]'; Set = @{ TranscriptLeaf = 'agent-parent-2.jsonl' }; Remove = @() }
        @{ Case = 'the metadata file is missing'; Json = '[{"id":"child-3","type":"subagent","status":"running"}]'; Set = @{}; Remove = @() }
    )
    $script:ClaimRows = @(
        @{ Term = 'next_step complete'; Name = 'next_step'; Value = 'complete' }
        @{ Term = 'completed_steps S12_complete'; Name = 'completed_steps'; Value = @('S1', 'S12_complete') }
        @{ Term = 'step8_status completed'; Name = 'step8_status'; Value = 'completed' }
        @{ Term = 'step9_status completed'; Name = 'step9_status'; Value = 'completed' }
        @{ Term = 'step10_status completed'; Name = 'step10_status'; Value = 'completed' }
    )
    $script:MalformedHaltRows = @(
        @{ Case = 'the required key plan-path is missing'; Set = @{}; Remove = @('plan-path') }
        @{ Case = 'blocked_reason is unknown'; Set = @{ blocked_reason = 'waiting_for_a_reason' }; Remove = @() }
        @{ Case = 'blocked_reason is none without a completion claim'; Set = @{ blocked_reason = 'none' }; Remove = @() }
        @{ Case = 'blocked_reason is a number'; Set = @{ blocked_reason = 7 }; Remove = @() }
        @{ Case = 'blocked_reason is null'; Set = @{ blocked_reason = $null }; Remove = @() }
        @{ Case = 'blocked_reason is a one-element array'; Set = @{ blocked_reason = @('awaiting_ci') }; Remove = @() }
        @{ Case = 'an optional record is malformed'; Set = @{ complexity_assessments = 'not a list' }; Remove = @() }
    )
    $script:ParityRows = @($script:ClaimRows) + @(
        @{ Term = 'a padded next_step'; Name = 'next_step'; Value = '  complete ' }
        @{ Term = 'a differently cased status'; Name = 'step9_status'; Value = 'COMPLETED' }
    )
    $script:BriefRows = @(
        @{ Copy = 'the .agents source'; Path = '.agents/skills/execution-environment/SKILL.md' }
        @{ Copy = 'the .claude copy'; Path = '.claude/skills/execution-environment/SKILL.md' }
        @{ Copy = 'the Claude bundle copy'; Path = 'extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md' }
        @{ Copy = 'the Codex bundle copy'; Path = 'extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md' }
    )
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
    . (Join-Path $PSScriptRoot '../../../.claude/hooks/validate-orchestrator-output.ps1')
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
    Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText', 'Get-OrchestratorStateCheckpoint', 'Get-CheckpointFileContent' -Surface 'Claude'

    $script:SessionRoot = '/synthetic-worktrees/main'
    $script:FixtureFolder = Join-Path $script:RepoRoot 'tests/fixtures/subagentstop-running-child'
    $script:RunningTasks = '[{"id":"parent-1","type":"subagent","status":"running"},{"id":"child-7","type":"subagent","status":"completed"},{"id":"child-2","type":"subagent","status":"running"},{"id":"child-1","type":"subagent","status":"running"},{"id":"shell-1","type":"shell","status":"running"}]'
    $script:PassingRoute = { param($Path, $Type) [pscustomobject]@{ ExitCode = 0; Output = '' } }
    $script:FailingRoute = { param($Path, $Type) [pscustomobject]@{ ExitCode = 1; Output = 'Checkpoint completion validation failed: synthetic requirement.' } }
    $script:HaltLine = 'Report it to the operator and halt.'
    $script:HumanHalt = @{ requirements = @(@{ response = 'halt' }) }
    $script:HumanHaltText = 'DONE is blocked while a halt is present'

    function Get-PauseHaltCheckpointText {
        # A checkpoint with every required key that satisfies each valid-halt condition; Set and Remove edit top-level keys.
        param([hashtable] $Set = @{}, [string[]] $Remove = @())
        $table = [ordered]@{
            objective = 'run the item'; change_budget_estimate = 'small'; path_selected = 'large'; 'promotion-type' = 'bug'
            'short-name' = 's'; relativeFile = 'r'; 'long-name' = 'l'; 'issue-num' = '1333'; 'feature-folder' = 'f'; 'work-mode' = 'full-bug'
            'plan-path' = 'p'; completed_steps = @('S1'); next_step = 'S9_ci_gate'; last_updated = 't'
            step5_status = 'verified'; step6_status = 'verified'; step7_status = 'verified'; step8_status = 'verified'; step9_status = 'pending'; step10_status = 'pending'
            delegation_receipts = @(); blocked_reason = 'awaiting_ci'
        }
        foreach ($key in $Set.Keys) { $table[$key] = $Set[$key] }
        foreach ($key in $Remove) { $table.Remove($key) }
        return ($table | ConvertTo-Json -Compress -Depth 8)
    }

    function Get-OwnerDirectiveErrorSet {
        # The owner keys of the committed fixture, with the refused-class record changed to honored.
        $fixture = Get-Content -Raw -LiteralPath (Join-Path $script:RepoRoot 'tests/fixtures/orchestrator_state_owner_directives/valid-checkpoint.json') | ConvertFrom-Json -DateKind String
        $fixture.owner_directive_records[1].outcome = 'honored'
        return @{ owner_directives = $fixture.owner_directives; owner_directive_records = $fixture.owner_directive_records }
    }

    function Set-PauseHaltCheckpoint {
        # Serves the text for the checkpoint path only, so ledger and parent reads find nothing.
        [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Registers a Pester mock for one test only; it changes no system state.')]
        param([string] $Text)
        $content = $Text
        Mock Get-CheckpointFileContent {
            param($Path)
            if (([string]$Path).EndsWith('orchestrator-state.json', [System.StringComparison]::Ordinal)) { return @{ Exists = $true; Content = $content } }
            return @{ Exists = $false; Content = $null }
        }.GetNewClosure()
    }

    function Set-PauseHaltLoader {
        # Serves the text to the default routing invoker through the checkpoint loader of the completion module.
        [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Registers a Pester mock for one test only; it changes no system state.')]
        param([string] $Text)
        $state = $Text | ConvertFrom-Json
        Mock Get-OrchestratorStateCheckpoint -ModuleName OrchestratorStateCompletion { @{ Ok = $true; State = $state; Error = '' } }.GetNewClosure()
    }

    function Invoke-PauseHaltStop {
        # Runs one stop. TaskJson adds background_tasks; a null RoutingInvoker selects the default invoker.
        param(
            [AllowEmptyString()] [string] $TaskJson = '',
            [hashtable] $Set = @{},
            [string[]] $Remove = @(),
            [switch] $Active,
            [AllowEmptyString()] [string] $Text = 'Waiting.',
            [string] $ArtifactType = 'orchestrator-state',
            [AllowNull()] [scriptblock] $RoutingInvoker = $script:FailingRoute
        )
        $leaf = if ($Set.ContainsKey('TranscriptLeaf')) { $Set['TranscriptLeaf'] } else { 'agent-parent-1.jsonl' }
        $envelope = [ordered]@{ hook_event_name = 'SubagentStop'; agent_id = 'parent-1'; agent_transcript_path = (Join-Path $script:FixtureFolder $leaf); last_assistant_message = $Text }
        if ($Active) { $envelope['stop_hook_active'] = $true }
        foreach ($key in $Remove) { $envelope.Remove($key) }
        $json = $envelope | ConvertTo-Json -Compress
        if ($TaskJson -ne '') { $json = $json.TrimEnd('}') + ',"background_tasks":' + $TaskJson + '}' }
        $lines = [string[]]@('{"type":"user","message":{"role":"user","content":"Run the item."}}')
        $arguments = @{
            InputText           = $json
            SessionRoot         = $script:SessionRoot
            ArtifactType        = $ArtifactType
            CheckpointPath      = "artifacts/orchestration/$ArtifactType.json"
            ReadTranscriptHead  = { param([string] $Path) $null = $Path; $lines }.GetNewClosure()
            WorktreeListInvoker = { param($SessionRoot) $null = $SessionRoot; "worktree /synthetic-worktrees/main`nbranch refs/heads/main`n" }
        }
        if ($null -ne $RoutingInvoker) { $arguments['RoutingInvoker'] = $RoutingInvoker }
        if ($ArtifactType -ne 'orchestrator-state') {
            # The coordinator types resolve through a run identity these rows do not model; orchestrator-state uses the real resolver.
            Mock Resolve-OrchestratorOutputCheckpointPath {
                [pscustomobject]@{ Resolved = $true; CheckpointPath = "/synthetic-worktrees/main/artifacts/orchestration/$ArtifactType.json"; WorktreeRoot = '/synthetic-worktrees/main'; Status = 'SessionRoot'; ReasonCode = $null; Detail = 'synthetic' }
            }
        }
        return (Invoke-OrchestratorOutputValidation @arguments)
    }

    function Get-StopNote {
        # The Note of a stop result, or an empty string when the result has none.
        param([hashtable] $Result)
        if ($Result.ContainsKey('Note')) { return [string]$Result['Note'] }
        return ''
    }

    function Assert-BlockedOnBothStop {
        # Runs both stops and asserts that each blocks with a message that starts with the token.
        param([hashtable] $Arguments = @{}, [string] $Token)
        foreach ($active in @($false, $true)) {
            $result = Invoke-PauseHaltStop @Arguments -Active:$active
            $result.Ok | Should -BeFalse -Because "stop_hook_active is $active"
            ([string]$result.Message).StartsWith($Token, [System.StringComparison]::Ordinal) | Should -BeTrue -Because $result.Message
        }
    }

    function Assert-HaltedAfterOneBlock {
        # Asserts one block that contains the token and the report-and-halt line, then a release with the halted note.
        param([hashtable] $Arguments = @{}, [string] $Token)
        $first = Invoke-PauseHaltStop @Arguments
        $first.Ok | Should -BeFalse -Because 'the first stop of a halt is reported'
        ([string]$first.Message).Contains($Token) | Should -BeTrue -Because $first.Message
        ([string]$first.Message).Contains($script:HaltLine) | Should -BeTrue -Because $first.Message
        $second = Invoke-PauseHaltStop @Arguments -Active
        $second.Ok | Should -BeTrue -Because ([string]$second.Message)
        $note = Get-StopNote -Result $second
        $note.StartsWith('ORCHESTRATOR_STOP_HALTED:', [System.StringComparison]::Ordinal) | Should -BeTrue -Because "the note is '$note'"
        $note | Should -Match 'halted, not complete'
    }
}

Describe 'epic-state baseline isolation (issue #1333 pause and halt)' {
    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }
}

Describe 'validate-orchestrator-output.ps1 pause and halt (issue #1333)' {
    BeforeEach {
        $session = $script:SessionRoot
        Mock Resolve-WorktreeOperandTarget { [pscustomobject]@{ Status = 'SessionRoot'; WorktreeRoot = $session; ReasonCode = $null; Detail = 'synthetic session worktree' } }.GetNewClosure()
        Mock Get-OrchestratorStateEpicWaveBarrierError { }
        Set-PauseHaltCheckpoint -Text (Get-PauseHaltCheckpointText -Set @{ blocked_reason = 'none' })
    }

    Context 'pause' {
        It 'PH-1 allows both stops for <Type> while one attributed child runs' -ForEach $script:TypeRows {
            Mock Resolve-OrchestratorOutputItemTarget { $null }
            foreach ($active in @($false, $true)) {
                $result = Invoke-PauseHaltStop -TaskJson $script:RunningTasks -ArtifactType $Type -Active:$active
                $result.Ok | Should -BeTrue -Because ([string]$result.Message)
                $result.Note | Should -Match '\AORCHESTRATOR_STOP_PAUSED: 1 '
                $result.Note | Should -Match 'completion was not evaluated'
            }
            Should -Invoke Get-CheckpointFileContent -Times 0 -Exactly
            Should -Invoke Resolve-OrchestratorOutputItemTarget -Times 0 -Exactly
        }

        It 'PH-1 counts two attributed running children' {
            Mock Get-SubagentStopChildMetadataText { '{"parentAgentId":"parent-1"}' }
            foreach ($active in @($false, $true)) {
                $result = Invoke-PauseHaltStop -TaskJson $script:RunningTasks -Active:$active
                $result.Ok | Should -BeTrue -Because ([string]$result.Message)
                $result.Note | Should -Match '\AORCHESTRATOR_STOP_PAUSED: 2 '
            }
        }

        It 'PH-2 allows both stops when the assistant text is empty' {
            foreach ($active in @($false, $true)) {
                $result = Invoke-PauseHaltStop -TaskJson $script:RunningTasks -Text '' -Active:$active
                $result.Ok | Should -BeTrue -Because ([string]$result.Message)
                $result.Note | Should -Match '\AORCHESTRATOR_STOP_PAUSED: 1 '
            }
            Should -Invoke Get-CheckpointFileContent -Times 0 -Exactly
        }

        It 'PH-3 applies the full check on both stops when <Case>' -ForEach $script:FullCheckRows {
            foreach ($route in @($script:FailingRoute, $script:PassingRoute)) {
                foreach ($active in @($false, $true)) {
                    $plain = Invoke-PauseHaltStop -Set $Set -Remove $Remove -RoutingInvoker $route -Active:$active
                    $actual = Invoke-PauseHaltStop -TaskJson $Json -Set $Set -Remove $Remove -RoutingInvoker $route -Active:$active
                    $actual.Ok | Should -Be $plain.Ok
                    $actual.Message | Should -BeExactly $plain.Message
                    (Get-StopNote -Result $actual) | Should -BeExactly (Get-StopNote -Result $plain)
                    $plain.Ok | Should -Be ($route -eq $script:PassingRoute) -Because 'the compared result is the routing decision'
                }
            }
        }

        It 'PH-3 applies the full check on both stops when the metadata reader throws' {
            Mock Get-SubagentStopChildMetadataText { throw 'simulated read failure (issue #1333)' }
            foreach ($active in @($false, $true)) {
                $plain = Invoke-PauseHaltStop -Active:$active
                $actual = Invoke-PauseHaltStop -TaskJson '[{"id":"child-1","type":"subagent","status":"running"}]' -Active:$active
                $actual.Ok | Should -BeFalse
                $actual.Message | Should -BeExactly $plain.Message
                (Get-StopNote -Result $actual) | Should -BeExactly (Get-StopNote -Result $plain)
            }
            Should -Invoke Get-SubagentStopChildMetadataText -Times 2 -Exactly
        }

        It 'PH-4 ignores a checkpoint that states a child is running' {
            $claim = @{ blocked_reason = 'none'; waiting_on_child = $true; background_tasks = @(@{ id = 'child-1'; type = 'subagent'; status = 'running' }) }
            Set-PauseHaltCheckpoint -Text (Get-PauseHaltCheckpointText -Set $claim)
            Assert-BlockedOnBothStop -Token 'ROUTING_CONTRACT_BLOCKED:'
        }

        It 'PH-5 keeps the payload-anomaly block for an invalid envelope with running-child evidence' {
            $result = Invoke-PauseHaltStop -TaskJson $script:RunningTasks -Remove @('last_assistant_message')
            $result.Ok | Should -BeFalse
            $result.Message | Should -Match 'payload anomaly'
        }
    }

    Context 'false completion' {
        It 'PH-6 blocks a completion claim on both stops with blocked_reason <Reason>' -ForEach @(@{ Reason = 'none' }, @{ Reason = 'validator_failed' }) {
            Set-PauseHaltCheckpoint -Text (Get-PauseHaltCheckpointText -Set @{ next_step = 'complete'; blocked_reason = $Reason })
            Assert-BlockedOnBothStop -Token 'ROUTING_CONTRACT_BLOCKED:'
        }

        It 'PH-6 blocks a completion claim on both stops through the default routing invoker' {
            $text = Get-PauseHaltCheckpointText -Set @{ next_step = 'complete'; blocked_reason = 'none' }
            Set-PauseHaltCheckpoint -Text $text
            Set-PauseHaltLoader -Text $text
            Assert-BlockedOnBothStop -Arguments @{ RoutingInvoker = $null } -Token 'ROUTING_CONTRACT_BLOCKED:'
        }
    }

    Context 'recorded halt' {
        It 'PH-7 blocks a valid halt once and then releases it' {
            Set-PauseHaltCheckpoint -Text (Get-PauseHaltCheckpointText)
            Assert-HaltedAfterOneBlock -Token 'ROUTING_CONTRACT_BLOCKED:'
        }

        It 'PH-7 blocks a valid halt once and then releases it through the default routing invoker' {
            $text = Get-PauseHaltCheckpointText
            Set-PauseHaltCheckpoint -Text $text
            Set-PauseHaltLoader -Text $text
            Assert-HaltedAfterOneBlock -Arguments @{ RoutingInvoker = $null } -Token 'blocked_reason is not `none`'
        }

        It 'PH-8 blocks a valid halt with a model-routing error once and then releases it' {
            Set-PauseHaltCheckpoint -Text (Get-PauseHaltCheckpointText)
            $route = { param($Path, $Type) [pscustomobject]@{ ExitCode = 1; Output = 'Checkpoint model_routing_receipts is missing a receipt for delegated agent: atomic-executor.' } }
            Assert-HaltedAfterOneBlock -Arguments @{ RoutingInvoker = $route } -Token 'MODEL_ROUTING_BLOCKED:'
        }

        It 'PH-10 blocks on both stops when <Case>' -ForEach $script:MalformedHaltRows {
            Set-PauseHaltCheckpoint -Text (Get-PauseHaltCheckpointText -Set $Set -Remove $Remove)
            Assert-BlockedOnBothStop -Token 'ROUTING_CONTRACT_BLOCKED:'
        }

        It 'PH-10 blocks blocked_reason none on both stops through the default routing invoker' {
            $text = Get-PauseHaltCheckpointText -Set @{ blocked_reason = 'none' }
            Set-PauseHaltCheckpoint -Text $text
            Set-PauseHaltLoader -Text $text
            Assert-BlockedOnBothStop -Arguments @{ RoutingInvoker = $null } -Token 'ROUTING_CONTRACT_BLOCKED:'
        }

        It 'PH-10 blocks on both stops when the structural check throws' {
            Set-PauseHaltCheckpoint -Text (Get-PauseHaltCheckpointText)
            Mock Get-OrchestratorStateUnconditionalError { throw 'simulated structural failure (issue #1333)' }
            Assert-BlockedOnBothStop -Token 'ROUTING_CONTRACT_BLOCKED:'
        }

        It 'PH-11 blocks a human_interaction halt once and then releases it' {
            Set-PauseHaltCheckpoint -Text (Get-PauseHaltCheckpointText -Set @{ blocked_reason = 'none'; human_interaction = $script:HumanHalt })
            Assert-HaltedAfterOneBlock -Token $script:HumanHaltText
        }

        It 'PH-11 blocks a human_interaction halt on both stops with <Term>' -ForEach $script:ClaimRows {
            Set-PauseHaltCheckpoint -Text (Get-PauseHaltCheckpointText -Set @{ blocked_reason = 'none'; human_interaction = $script:HumanHalt; $Name = $Value })
            Assert-BlockedOnBothStop -Token 'orchestrator hook: ''human_interaction.requirements[0]'' has ''response'' == ''halt'';'
        }

        It 'PH-11 decides the human_interaction halt before an owner-directive error' {
            $set = Get-OwnerDirectiveErrorSet
            $set['human_interaction'] = $script:HumanHalt
            Set-PauseHaltCheckpoint -Text (Get-PauseHaltCheckpointText -Set $set)
            Assert-HaltedAfterOneBlock -Token $script:HumanHaltText
        }

        It 'PH-12 blocks a valid halt with an owner-directive error on both stops' {
            Set-PauseHaltCheckpoint -Text (Get-PauseHaltCheckpointText -Set (Get-OwnerDirectiveErrorSet))
            Assert-BlockedOnBothStop -Token 'OWNER_DIRECTIVE_BLOCKED: Checkpoint owner_directive_records entry #2'
        }

        It 'PH-12 blocks a valid halt with a pass-down error on both stops' {
            Mock Get-OrchestratorOutputOwnerPassDownDecision { @{ Ok = $false; Repairable = $true; Message = 'OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_RELAY_MISSING: synthetic' } }
            Set-PauseHaltCheckpoint -Text (Get-PauseHaltCheckpointText)
            Assert-BlockedOnBothStop -Token 'OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_RELAY_MISSING:'
        }

        It 'PH-13 never probes the feature folder for a valid halt' {
            Mock Get-OrchestratorOutputFeatureFolderDecision { @{ Ok = $false; Repairable = $true; Message = 'the feature-folder probe must not run' } }
            Set-PauseHaltCheckpoint -Text (Get-PauseHaltCheckpointText)
            Assert-HaltedAfterOneBlock -Token 'ROUTING_CONTRACT_BLOCKED:'
            Should -Invoke Get-OrchestratorOutputFeatureFolderDecision -Times 0 -Exactly
        }
    }

    Context 'coordinator checkpoint types' {
        It 'PH-14 gives the same result with and without a blocked_reason for <Type>' -ForEach $script:CoordinatorRows {
            foreach ($route in @($script:PassingRoute, $script:FailingRoute)) {
                foreach ($active in @($false, $true)) {
                    Set-PauseHaltCheckpoint -Text (Get-PauseHaltCheckpointText -Remove @('blocked_reason'))
                    $plain = Invoke-PauseHaltStop -ArtifactType $Type -RoutingInvoker $route -Active:$active
                    Set-PauseHaltCheckpoint -Text (Get-PauseHaltCheckpointText)
                    $actual = Invoke-PauseHaltStop -ArtifactType $Type -RoutingInvoker $route -Active:$active
                    $actual.Ok | Should -Be $plain.Ok
                    $actual.Message | Should -BeExactly $plain.Message
                    (Get-StopNote -Result $actual) | Should -BeExactly (Get-StopNote -Result $plain)
                    $plain.Ok | Should -Be ($route -eq $script:PassingRoute) -Because 'the compared result is the routing decision'
                }
            }
        }

        It 'PH-14 releases a human_interaction halt without a halted note for <Type> with next_step <NextStep>' -ForEach @(
            @{ Type = 'epic-orchestrator-state'; NextStep = 'S9_ci_gate' }
            @{ Type = 'epic-orchestrator-state'; NextStep = 'complete' }
            @{ Type = 'parallel-orchestrator-state'; NextStep = 'S9_ci_gate' }
            @{ Type = 'parallel-orchestrator-state'; NextStep = 'complete' }
        ) {
            Set-PauseHaltCheckpoint -Text (Get-PauseHaltCheckpointText -Set @{ human_interaction = $script:HumanHalt; next_step = $NextStep })
            $first = Invoke-PauseHaltStop -ArtifactType $Type
            $first.Ok | Should -BeFalse
            ([string]$first.Message).Contains($script:HumanHaltText) | Should -BeTrue -Because $first.Message
            $second = Invoke-PauseHaltStop -ArtifactType $Type -Active
            $second.Ok | Should -BeTrue -Because ([string]$second.Message)
            (Get-StopNote -Result $second) | Should -BeExactly ''
        }
    }

    Context 'hook text' {
        It 'PH-9 calls no file-writing command in the three hook files' {
            $writers = @('Set-Content', 'Add-Content', 'Out-File', 'New-Item')
            foreach ($name in @('validate-orchestrator-output.ps1', 'validate-orchestrator-output-routing.ps1', 'subagentstop-running-child.ps1')) {
                $file = (Resolve-Path -LiteralPath (Join-Path $script:RepoRoot ".claude/hooks/$name") -ErrorAction Stop).Path
                $ast = [System.Management.Automation.Language.Parser]::ParseFile($file, [ref]$null, [ref]$null)
                $commands = @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] }, $true) | ForEach-Object { $_.GetCommandName() })
                @($commands | Where-Object { $writers -contains $_ }) | Should -BeNullOrEmpty -Because "$name writes no file"
                $members = @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.InvokeMemberExpressionAst] }, $true) | ForEach-Object { $_.Extent.Text })
                @($members | Where-Object { $_ -match '\[(System\.)?IO\.File\]::(Write|Append|Create|Open|Copy|Move|Replace|Delete)' }) | Should -BeNullOrEmpty -Because "$name writes no file"
                @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.FileRedirectionAst] }, $true)) | Should -BeNullOrEmpty -Because "$name redirects to no file"
            }
        }

        It 'PH-17 describes the pause, the valid halt, and the re-entry rules in the comment header' {
            $text = Get-Content -Raw -LiteralPath (Join-Path $script:RepoRoot '.claude/hooks/validate-orchestrator-output.ps1')
            $header = $text.Substring(0, $text.IndexOf('#>', [System.StringComparison]::Ordinal)) -replace '\s+', ' '
            foreach ($phrase in @('ORCHESTRATOR_STOP_PAUSED:', 'ORCHESTRATOR_STOP_HALTED:', 'background_tasks', 'parentAgentId', 'valid halt', 'blocks once', 'blocks on every stop')) {
                $header.Contains($phrase) | Should -BeTrue -Because "the header states '$phrase'"
            }
        }

        It 'PH-18 states the pause and halt rules in one brief bullet of <Copy>' -ForEach $script:BriefRows {
            $lines = @(Get-Content -LiteralPath (Join-Path $script:RepoRoot $Path))
            $start = [array]::IndexOf($lines, '## Hook Execution Context')
            $start | Should -BeGreaterThan -1
            $section = @($lines | Select-Object -Skip ($start + 1))
            $end = @($section | Where-Object { $_.StartsWith('## ', [System.StringComparison]::Ordinal) })[0]
            $bullets = @($section | Select-Object -First ([array]::IndexOf($section, $end)) | Where-Object { $_.StartsWith('- ', [System.StringComparison]::Ordinal) })
            $matching = @($bullets | Where-Object { $_.Contains('ORCHESTRATOR_STOP_PAUSED:') -and $_.Contains('ORCHESTRATOR_STOP_HALTED:') -and $_.Contains('claude -p') -and $_.Contains('OWNER_DIRECTIVE_RELAY_MISSING') })
            $matching.Count | Should -Be 1
        }
    }
}

Describe 'completion-claim parity (issue #1333)' {
    BeforeAll {
        . (Join-Path $PSScriptRoot '../../../.claude/hooks/enforce-completion-consistency.ps1')
        Register-EpicStateBaselineMock -Seam 'Get-CheckpointFileContent' -Surface 'Claude'
    }

    It 'PH-15 equals Test-CompletionAsserted for <Term>' -ForEach $script:ParityRows {
        $checkpoint = Get-PauseHaltCheckpointText -Set @{ $Name = $Value } | ConvertFrom-Json
        Test-CompletionAsserted -Payload $checkpoint | Should -BeTrue
        Test-OrchestratorOutputCompletionClaim -Checkpoint $checkpoint | Should -BeTrue
    }

    It 'PH-15 equals Test-CompletionAsserted for a checkpoint without a completion term and for null' {
        $checkpoint = Get-PauseHaltCheckpointText | ConvertFrom-Json
        Test-CompletionAsserted -Payload $checkpoint | Should -BeFalse
        Test-OrchestratorOutputCompletionClaim -Checkpoint $checkpoint | Should -BeFalse
        Test-CompletionAsserted -Payload $null | Should -BeFalse
        Test-OrchestratorOutputCompletionClaim -Checkpoint $null | Should -BeFalse
    }
}

Describe 'validate-orchestrator-output.ps1 entry script (issue #1333)' {
    # The entry run force-imports the hook modules again, so this block stays last.
    It 'PH-16 exits 0 and writes the paused note to stderr' {
        $envelope = [ordered]@{ hook_event_name = 'SubagentStop'; agent_id = 'parent-1'; agent_transcript_path = (Join-Path $script:FixtureFolder 'agent-parent-1.jsonl'); last_assistant_message = 'Waiting.' }
        $json = ($envelope | ConvertTo-Json -Compress).TrimEnd('}') + ',"background_tasks":' + $script:RunningTasks + '}'
        $priorIn = [Console]::In
        $priorError = [Console]::Error
        $priorExitCode = Get-Variable -Name LASTEXITCODE -Scope Global -ValueOnly -ErrorAction SilentlyContinue
        $stderr = [System.IO.StringWriter]::new()
        try {
            [Console]::SetIn([System.IO.StringReader]::new($json))
            [Console]::SetError($stderr)
            $global:LASTEXITCODE = 0
            & (Join-Path $PSScriptRoot '../../../.claude/hooks/validate-orchestrator-output.ps1')
            $exitCode = $global:LASTEXITCODE
        }
        finally {
            [Console]::SetIn($priorIn)
            [Console]::SetError($priorError)
            $global:LASTEXITCODE = $priorExitCode
        }
        $exitCode | Should -Be 0 -Because $stderr.ToString()
        $stderr.ToString() | Should -Match '\AORCHESTRATOR_STOP_PAUSED: 1 '
    }
}

AfterAll {
    # The hook force-imports the run module; discard only the stale fixture-owned scope binding.
    Reset-EpicStateProbeModuleBinding
}
