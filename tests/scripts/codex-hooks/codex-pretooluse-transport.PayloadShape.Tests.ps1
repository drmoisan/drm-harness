#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Unmapped patches, missing members, and tool_input faults on the Codex file-edit group (issue #1376).

.DESCRIPTION
    Divided from codex-pretooluse-transport.Tests.ps1. Each case starts the hook as a child process, so no
    gate function is loaded here and no read is mocked. No case writes a file.
#>

Describe 'Codex PreToolUse hooks honour the native stdin transport contract' {
    BeforeAll {
        . (Join-Path $PSScriptRoot 'CodexPreToolUseTransport.Helpers.ps1')
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        $script:HookRoot = Join-Path $script:RepoRoot '.codex/hooks'
        $script:PwshPath = (Get-Command pwsh -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
        $script:GroupHookNames = @(Get-CodexPreToolUseGroupHookName)
        $script:BatchBudgetHookNames = @(
            'enforce-python-batch-budget.ps1',
            'enforce-powershell-batch-budget.ps1'
        )
        $script:CheckpointHookNames = @(
            'enforce-checkpoint-monotonic.ps1',
            'enforce-completion-consistency.ps1'
        )
    }

    It 'allows a well-formed apply_patch payload whose tool_input maps to no file edit (<Label>)' -ForEach @(
        @{ Label = "command:''"; Command = '' }
        @{ Label = "command:'noop'"; Command = 'noop' }
    ) {
        # Well-formed input naming nothing the hook governs is an allow, not a
        # transport failure. This is the second half of the defect in issue #415.
        $payload = ConvertTo-CodexPreToolPayload -ToolName 'apply_patch' -ToolInput @{ command = $Command }

        foreach ($name in $script:GroupHookNames) {
            $result = Invoke-CodexHookProcess -HookName $name -PayloadRaw $payload

            $result.ExitCode | Should -Be 0 -Because "$name must allow unmapped apply_patch input"
            $result.Stdout | Should -BeNullOrEmpty -Because "$name must produce no stdout when allowing"
        }
    }

    It 'fails closed with exit 2 when a batch-budget payload omits session_id' {
        # The batch counter is keyed by session_id, so its absence stays fatal.
        $payload = '{"hook_event_name":"PreToolUse","tool_name":"Edit","tool_input":{"file_path":"README.md","old_string":"a","new_string":"b"}}'

        foreach ($name in $script:BatchBudgetHookNames) {
            $result = Invoke-CodexHookProcess -HookName $name -PayloadRaw $payload

            $result.ExitCode | Should -Be 2 -Because "$name requires session_id"
            $result.Stdout | Should -BeNullOrEmpty
            $result.Stderr | Should -Not -BeNullOrEmpty
            $result.Stderr | Should -Match 'session_id'
        }
    }

    It 'allows an apply_patch update that touches only ungoverned files with a missing source' {
        # Regression for the latent defect at spec.md:98. Before the fix, any
        # unreadable update source made the checkpoint hooks exit 2 even when they
        # governed none of the patched files.
        $patch = "*** Begin Patch`n*** Update File: does/not/exist/anywhere.json`n@@`n-old`n+new`n*** End Patch"
        $payload = ConvertTo-CodexPreToolPayload -ToolName 'apply_patch' -ToolInput @{ command = $patch }

        foreach ($name in $script:CheckpointHookNames) {
            $result = Invoke-CodexHookProcess -HookName $name -PayloadRaw $payload

            $result.ExitCode | Should -Be 0 -Because "$name governs none of the patched files"
            $result.Stdout | Should -BeNullOrEmpty
            $result.Stderr | Should -BeNullOrEmpty
        }
    }

    It 'fails closed with exit 2 for <Label> on every group handler' -ForEach @(
        @{ Label = 'a missing tool_input'; Payload = '{"session_id":"s","hook_event_name":"PreToolUse","tool_name":"Edit"}' }
        @{ Label = 'a null tool_input'; Payload = '{"session_id":"s","hook_event_name":"PreToolUse","tool_name":"Edit","tool_input":null}' }
    ) {
        # Scoped to the nine group handlers only. The seven non-implicated
        # handlers allow this input today and must not be behaviourally changed.
        foreach ($name in $script:GroupHookNames) {
            $result = Invoke-CodexHookProcess -HookName $name -PayloadRaw $Payload

            $result.ExitCode | Should -Be 2 -Because "$name must reject $Label"
            $result.Stdout | Should -BeNullOrEmpty
            $result.Stderr | Should -Not -BeNullOrEmpty
            $result.Stderr | Should -Match 'tool_input'
        }
    }
}
