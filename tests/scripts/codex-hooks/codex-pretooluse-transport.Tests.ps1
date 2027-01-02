#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
    The safe payload case is in codex-pretooluse-transport.SafePayload.Tests.ps1, and the cases of the
    payload shape are in codex-pretooluse-transport.PayloadShape.Tests.ps1. The shared functions are in
    CodexPreToolUseTransport.Helpers.ps1 (issue #1376).
#>

Describe 'Codex PreToolUse hooks honour the native stdin transport contract' {
    BeforeAll {
        . (Join-Path $PSScriptRoot 'CodexPreToolUseTransport.Helpers.ps1')
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        $script:HookRoot = Join-Path $script:RepoRoot '.codex/hooks'
        $script:PwshPath = (Get-Command pwsh -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
        # Issue #707 (D10): load the gate so its epic-scope read is mocked for every in-process row.
        . (Join-Path $script:HookRoot 'enforce-orchestration-preimplementation-gate.ps1')
        Mock Get-EpicScopeCheckpointText { $null }
    }

    It 'emits only the native deny envelope for <HookName> on a forbidden <ToolName> payload' -ForEach @(
        # Purity hooks. The Edit record carries new_string, the Write record carries
        # content, and the apply_patch record carries the added patch lines; each
        # reaches the same unchanged forbidden-pattern policy.
        @{ HookName = 'check-python-test-purity.ps1'; ToolName = 'Edit'; Marker = 'tempfile usage forbidden'
            ToolInput = @{ file_path = 'tests/unit/test_bad.py'; old_string = 'x'; new_string = 'import tempfile' }
        }
        @{ HookName = 'check-python-test-purity.ps1'; ToolName = 'Write'; Marker = 'tempfile usage forbidden'
            ToolInput = @{ file_path = 'tests/unit/test_bad.py'; content = 'import tempfile' }
        }
        @{ HookName = 'check-python-test-purity.ps1'; ToolName = 'apply_patch'; Marker = 'tempfile usage forbidden'
            ToolInput = @{ command = "*** Begin Patch`n*** Add File: tests/unit/test_bad.py`n+import tempfile`n*** End Patch" }
        }
        @{ HookName = 'check-powershell-test-purity.ps1'; ToolName = 'Edit'; Marker = 'Start-Sleep forbidden'
            ToolInput = @{ file_path = 'tests/scripts/bad.Tests.ps1'; old_string = 'x'; new_string = 'Start-Sleep -Seconds 1' }
        }
        @{ HookName = 'check-powershell-test-purity.ps1'; ToolName = 'Write'; Marker = 'Start-Sleep forbidden'
            ToolInput = @{ file_path = 'tests/scripts/bad.Tests.ps1'; content = 'Start-Sleep -Seconds 1' }
        }
        @{ HookName = 'check-powershell-test-purity.ps1'; ToolName = 'apply_patch'; Marker = 'Start-Sleep forbidden'
            ToolInput = @{ command = "*** Begin Patch`n*** Add File: tests/scripts/bad.Tests.ps1`n+Start-Sleep -Seconds 1`n*** End Patch" }
        }
        # Evidence locations.
        @{ HookName = 'enforce-evidence-locations.ps1'; ToolName = 'Edit'; Marker = 'EVIDENCE_LOCATION_BLOCKED'
            ToolInput = @{ file_path = 'artifacts/research/bad.md'; old_string = 'a'; new_string = 'b' }
        }
        @{ HookName = 'enforce-evidence-locations.ps1'; ToolName = 'Write'; Marker = 'EVIDENCE_LOCATION_BLOCKED'
            ToolInput = @{ file_path = 'artifacts/research/bad.md'; content = 'bad' }
        }
        @{ HookName = 'enforce-evidence-locations.ps1'; ToolName = 'apply_patch'; Marker = 'EVIDENCE_LOCATION_BLOCKED'
            ToolInput = @{ command = "*** Begin Patch`n*** Add File: artifacts/research/bad.md`n+bad`n*** End Patch" }
        }
        # Checkpoint monotonicity. The Write and apply_patch rows carry regressing
        # completed_steps. The Edit row supplies no content, which the unchanged
        # policy at enforce-checkpoint-monotonic.ps1 treats as deletion and denies;
        # it is a reachable, deterministic deny rather than an allow. Both Edit
        # rows use an old_string sentinel that cannot occur in the on-disk
        # checkpoint, so they resolve identically whatever the checkpoint holds.
        # These literals are inlined because -ForEach data is evaluated at
        # discovery time, before BeforeAll has run.
        @{ HookName = 'enforce-checkpoint-monotonic.ps1'; ToolName = 'Write'; Marker = 'CHECKPOINT_ORDER_BLOCKED'
            ToolInput = @{ file_path = 'artifacts/orchestration/orchestrator-state.json'
                content              = '{"completed_steps":["S5_atomic_execution","S4_atomic_planning"]}'
            }
        }
        @{ HookName = 'enforce-checkpoint-monotonic.ps1'; ToolName = 'apply_patch'; Marker = 'CHECKPOINT_ORDER_BLOCKED'
            ToolInput = @{ command = "*** Begin Patch`n*** Add File: artifacts/orchestration/orchestrator-state.json`n+{`"completed_steps`":[`"S5_atomic_execution`",`"S4_atomic_planning`"]}`n*** End Patch" }
        }
        @{ HookName = 'enforce-checkpoint-monotonic.ps1'; ToolName = 'Edit'; Marker = 'cannot be deleted or replaced with empty content'
            ToolInput = @{ file_path = 'artifacts/orchestration/orchestrator-state.json'
                old_string = 'ZZZ-SENTINEL-NEVER-PRESENT-IN-CHECKPOINT-415'; new_string = 'b'
            }
        }
        # Completion consistency. The Edit row cannot resolve its patch against the
        # on-disk checkpoint, which the unchanged policy denies fail-closed.
        @{ HookName = 'enforce-completion-consistency.ps1'; ToolName = 'Write'; Marker = 'COMPLETION_CONSISTENCY_BLOCKED'
            ToolInput = @{ file_path = 'artifacts/orchestration/orchestrator-state.json'
                content              = '{"next_step":"complete","completed_steps":["S12_complete"]}'
            }
        }
        @{ HookName = 'enforce-completion-consistency.ps1'; ToolName = 'apply_patch'; Marker = 'COMPLETION_CONSISTENCY_BLOCKED'
            ToolInput = @{ command = "*** Begin Patch`n*** Add File: artifacts/orchestration/orchestrator-state.json`n+{`"next_step`":`"complete`",`"completed_steps`":[`"S12_complete`"]}`n*** End Patch" }
        }
        @{ HookName = 'enforce-completion-consistency.ps1'; ToolName = 'Edit'; Marker = 'replaced through an unresolved patch'
            ToolInput = @{ file_path = 'artifacts/orchestration/orchestrator-state.json'
                old_string = 'ZZZ-SENTINEL-NEVER-PRESENT-IN-CHECKPOINT-415'; new_string = 'b'
            }
        }
    ) {
        $payload = ConvertTo-CodexPreToolPayload -ToolName $ToolName -ToolInput $ToolInput
        $result = Invoke-CodexHookProcess -HookName $HookName -PayloadRaw $payload

        $result.ExitCode | Should -Be 0 -Because 'a deny is reported through stdout, not an exit code'
        $result.Stdout | Should -Not -BeNullOrEmpty

        $decision = $result.Stdout | ConvertFrom-Json
        $decision.PSObject.Properties.Name | Should -Not -Contain 'decision' -Because 'the legacy decision envelope must never be emitted'
        $decision.PSObject.Properties.Name | Should -Contain 'hookSpecificOutput'
        $decision.hookSpecificOutput.hookEventName | Should -Be 'PreToolUse'
        $decision.hookSpecificOutput.permissionDecision | Should -Be 'deny'
        $decision.hookSpecificOutput.permissionDecisionReason | Should -Match $Marker
    }

    It 'denies a preimplementation-gate implementation path mapped from <ToolName>' -ForEach @(
        @{ ToolName = 'Edit'; ToolInput = @{ file_path = 'src/contract.py'; old_string = 'a'; new_string = 'value = 1' } }
        @{ ToolName = 'Write'; ToolInput = @{ file_path = 'src/contract.py'; content = 'value = 1' } }
        @{ ToolName = 'apply_patch'; ToolInput = @{ command = "*** Begin Patch`n*** Add File: src/contract.py`n+value = 1`n*** End Patch" } }
    ) {
        # Kept unit-level so the case never depends on the repository's live
        # checkpoint: the non-ready checkpoint is injected through -CheckpointRaw.
        . (Join-Path $script:HookRoot 'enforce-orchestration-preimplementation-gate.ps1')
        . (Join-Path $script:HookRoot 'codex-pretooluse-file-mapping.ps1')

        $payload = (ConvertTo-CodexPreToolPayload -ToolName $ToolName -ToolInput $ToolInput) | ConvertFrom-Json
        $mapped = @(ConvertTo-CodexFileEditInput -Payload $payload)
        $mapped.Count | Should -BeGreaterThan 0 -Because "a $ToolName implementation path must map to a record"

        $mappedRaw = @{ file_path = [string]$mapped[0].file_path } | ConvertTo-Json -Compress
        $decision = Invoke-OrchestrationPreimplementationGateDecision -ToolInputRaw $mappedRaw -CheckpointRaw '{}'

        $decision.hookSpecificOutput.permissionDecision | Should -Be 'deny'
        $decision.hookSpecificOutput.permissionDecisionReason | Should -Match 'PREIMPLEMENTATION_GATE_BLOCKED'
    }

    Context 'enforce-completion-consistency in-process behaviour (issue #415 R1)' {
        BeforeAll {
            $script:ConsistencyHookPath = Join-Path $script:HookRoot 'enforce-completion-consistency.ps1'
            $script:CheckpointRelativePath = 'artifacts/orchestration/orchestrator-state.json'

            . $script:ConsistencyHookPath

            function ConvertTo-CompletionCheckpointJson {
                param([hashtable] $Overrides = @{})

                $base = [ordered]@{
                    next_step        = 'complete'
                    'issue-num'      = '415'
                    'feature-folder' = '.dev/active/sample'
                    ci_gate          = [ordered]@{ conclusion = 'success'; head_sha = 'abc123' }
                }
                foreach ($key in $Overrides.Keys) {
                    $base[$key] = $Overrides[$key]
                }
                return ($base | ConvertTo-Json -Compress -Depth 10)
            }

            function Invoke-ConsistencyEntrypoint {
                <#
                    Drives the hook's own entrypoint in-process with a StringReader on
                    stdin. No temporary file is used and both console readers are
                    restored in finally.
                #>
                param([Parameter(Mandatory)][AllowEmptyString()][string] $PayloadRaw)

                $originalIn = [System.Console]::In
                $originalError = [System.Console]::Error
                $errorWriter = [System.IO.StringWriter]::new()
                try {
                    [System.Console]::SetIn([System.IO.StringReader]::new($PayloadRaw))
                    [System.Console]::SetError($errorWriter)
                    $stdout = & $script:ConsistencyHookPath
                    return [pscustomobject]@{
                        ExitCode = $LASTEXITCODE
                        Stdout   = ($stdout -join "`n")
                        Stderr   = $errorWriter.ToString()
                    }
                } finally {
                    [System.Console]::SetIn($originalIn)
                    [System.Console]::SetError($originalError)
                }
            }
        }

        It 'returns null checkpoint content when the path is not a file' {
            Get-CheckpointFileContent -Path (Join-Path $script:RepoRoot 'no-such-checkpoint.json') |
                Should -BeNullOrEmpty
        }

        It 'returns the file text when the checkpoint path resolves to a file' {
            $content = Get-CheckpointFileContent -Path $script:ConsistencyHookPath

            $content | Should -Match 'COMPLETION_CONSISTENCY_BLOCKED'
        }

        It 'returns an empty string for a null checkpoint payload property lookup' {
            Get-CheckpointStringValue -Payload $null -Name 'next_step' | Should -Be ''
        }

        It 'returns an empty string when the checkpoint property value is null' {
            $payload = '{"next_step":null}' | ConvertFrom-Json

            Get-CheckpointStringValue -Payload $payload -Name 'next_step' | Should -Be ''
        }

        It 'treats a null payload as asserting no completion' {
            Test-CompletionAsserted -Payload $null | Should -BeFalse
        }

        It 'detects completion asserted by <Label>' -ForEach @(
            @{ Label = 'next_step'; Json = '{"next_step":"complete"}' }
            @{ Label = 'completed_steps'; Json = '{"completed_steps":["S11","S12_complete"]}' }
            @{ Label = 'step8_status'; Json = '{"step8_status":"completed"}' }
            @{ Label = 'step9_status'; Json = '{"step9_status":"completed"}' }
            @{ Label = 'step10_status'; Json = '{"step10_status":"completed"}' }
        ) {
            Test-CompletionAsserted -Payload ($Json | ConvertFrom-Json) | Should -BeTrue
        }

        It 'detects no completion assertion for <Label>' -ForEach @(
            @{ Label = 'an in-progress next_step'; Json = '{"next_step":"S07_review"}' }
            @{ Label = 'completed_steps without the terminal step'; Json = '{"completed_steps":["S11"]}' }
            @{ Label = 'an empty completed_steps list'; Json = '{"completed_steps":[]}' }
            @{ Label = 'an in-progress step8_status'; Json = '{"step8_status":"in_progress"}' }
        ) {
            Test-CompletionAsserted -Payload ($Json | ConvertFrom-Json) | Should -BeFalse
        }

        It 'allows when no mapped tool_input is supplied' {
            $decision = Invoke-CompletionConsistencyDecision -ToolInputRaw ''

            $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow'
        }

        It 'throws a hook-named error for malformed mapped tool_input JSON' {
            { Invoke-CompletionConsistencyDecision -ToolInputRaw 'not json' } |
                Should -Throw -ExpectedMessage 'enforce-completion-consistency received malformed mapped tool_input JSON: *'
        }

        It 'allows mapped tool_input that carries no file_path' {
            $decision = Invoke-CompletionConsistencyDecision -ToolInputRaw '{"content":"{}"}'

            $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow'
        }

        It 'allows a file path that is not the governed checkpoint' {
            $decision = Invoke-CompletionConsistencyDecision -ToolInputRaw '{"file_path":"docs/notes.md","content":"{}"}'

            $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow'
        }

        It 'denies a checkpoint edit whose patch cannot be resolved' {
            $raw = @{ file_path = $script:CheckpointRelativePath; old_string = 'absent-marker' } | ConvertTo-Json -Compress

            $decision = Invoke-CompletionConsistencyDecision -ToolInputRaw $raw -CheckpointReader { param($Path) if ($Path) { '{"next_step":"S07"}' } }

            $decision.hookSpecificOutput.permissionDecision | Should -Be 'deny'
            $decision.hookSpecificOutput.permissionDecisionReason | Should -Match 'unresolved patch'
        }

        It 'allows a checkpoint write that does not assert completion' {
            $raw = @{ file_path = $script:CheckpointRelativePath; content = '{"next_step":"S07_review"}' } | ConvertTo-Json -Compress

            $decision = Invoke-CompletionConsistencyDecision -ToolInputRaw $raw

            $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow'
        }

        It 'denies a completion-asserting checkpoint write through its own entrypoint' {
            $content = ConvertTo-CompletionCheckpointJson -Overrides @{ 'issue-num' = '' }
            $payload = ConvertTo-CodexPreToolPayload -ToolName 'Write' -ToolInput @{
                file_path = $script:CheckpointRelativePath
                content   = $content
            }

            $result = Invoke-ConsistencyEntrypoint -PayloadRaw $payload

            $result.ExitCode | Should -Be 0
            $result.Stdout | Should -Match 'COMPLETION_CONSISTENCY_BLOCKED'
            $result.Stderr | Should -BeNullOrEmpty
        }

        It 'allows an unrelated mapped write through its own entrypoint' {
            $payload = ConvertTo-CodexPreToolPayload -ToolName 'Write' -ToolInput @{
                file_path = 'docs/notes.md'
                content   = 'body'
            }

            $result = Invoke-ConsistencyEntrypoint -PayloadRaw $payload

            $result.ExitCode | Should -Be 0
            $result.Stdout | Should -BeNullOrEmpty
        }

        It 'fails closed with exit 2 when its entrypoint receives empty stdin' {
            $result = Invoke-ConsistencyEntrypoint -PayloadRaw ''

            $result.ExitCode | Should -Be 2
            $result.Stderr | Should -Match 'enforce-completion-consistency hook input is empty'
        }

        It 'reads issue-num and feature-folder from variables and reports ci_gate gaps' {
            $payload = '{"variables":{"issue-num":"415","feature-folder":".dev/active/absent"},"ci_gate":{"conclusion":"failure"}}' |
                ConvertFrom-Json

            $missing = @(Get-MissingCompletionEvidence -Payload $payload)

            $missing | Should -Not -Contain "issue-num value '415' is not a valid issue number (must be digits-only)"
            $missing | Should -Contain 'ci_gate.conclusion == "success"'
            $missing | Should -Contain 'ci_gate.head_sha'
        }
    }
}
