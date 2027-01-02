#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Safe payloads on every handler of the Codex file-edit group (issue #1376).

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
    }

    It 'allows a safe <ToolName> payload on every group handler' -ForEach @(
        @{ ToolName = 'Edit'; ToolInput = @{ file_path = 'README.md'; old_string = 'a'; new_string = 'b' } }
        @{ ToolName = 'Write'; ToolInput = @{ file_path = 'README.md'; content = 'safe' } }
        @{ ToolName = 'apply_patch'; ToolInput = @{ command = "*** Begin Patch`n*** Add File: README.md`n+safe`n*** End Patch" } }
    ) {
        $payload = ConvertTo-CodexPreToolPayload -ToolName $ToolName -ToolInput $ToolInput

        foreach ($name in $script:GroupHookNames) {
            $result = Invoke-CodexHookProcess -HookName $name -PayloadRaw $payload

            $result.ExitCode | Should -Be 0 -Because "$name must accept a safe $ToolName payload"
            $result.Stdout | Should -BeNullOrEmpty -Because "$name must allow silently"
            $result.Stderr | Should -BeNullOrEmpty -Because "$name must not report a transport error"
        }
    }
}
