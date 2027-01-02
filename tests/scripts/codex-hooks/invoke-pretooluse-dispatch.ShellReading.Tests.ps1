#Requires -Version 7.0
<#
.SYNOPSIS
    Tests for the second run of .codex/hooks/invoke-pretooluse-dispatch.ps1 on the shell reading (issue #1382).

.DESCRIPTION
    The entry script is dot-sourced, which defines its functions and runs nothing. The payload
    reader, the registry reader and the trace writer are seams, and Invoke-CodexHookDispatchRunner is
    mocked: it returns $script:First for the payload of the tool call and $script:Second for every
    other payload. No hook runs, no process starts and no file is written.
#>

BeforeAll {
    . (Join-Path $PSScriptRoot '../../../.codex/hooks/invoke-pretooluse-dispatch.ps1')
    $script:Registry = '{"isolation":"in-process","hooks":{"PreToolUse":[{"matcher":".*","hooks":[{"type":"command","command":"pwsh -NoProfile -File .codex/hooks/validate-bash.ps1"}]}]}}'
    # The command is: echo a, two backslashes, a line break, echo b.
    $script:Triggered = '{"tool_name":"Bash","tool_input":{"command":"echo a\\\\\necho b"}}'
    $script:Note = ' [Shell reading, issue #1382: this denial applies to the command as a shell reads it, with a line break kept where the shell does not join the lines.]'

    function Get-TestHookResult {
        param([string] $Hook = 'validate-bash.ps1', [AllowNull()] [string] $Decision, [AllowNull()] [string] $Reason, [AllowNull()] [string] $Context)
        [pscustomobject]@{ Hook = $Hook; Command = 'c'; Isolation = 'in-process'; ExitCode = 0; Stdout = ''; Stderr = ''; Decision = $Decision; Reason = $Reason; AdditionalContext = $Context; Error = $null; ModulesLoaded = [string[]]@() }
    }

    function Invoke-TestDispatch {
        <# Runs the entry point for one payload and returns its decision JSON ('' for none) and its trace lines. #>
        param([string] $Payload)
        $script:CurrentPayload = $Payload
        $registryText = $script:Registry
        $lines = [System.Collections.Generic.List[string]]::new()
        $output = @(Invoke-CodexPreToolUseDispatchEntryPoint -ReadPayload { $Payload }.GetNewClosure() -ReadRegistry { $registryText }.GetNewClosure() -PerHookTrace -WriteTrace { param([string] $Line) $lines.Add($Line) }.GetNewClosure())
        $output[-1] | Should -Be 0
        [pscustomobject]@{ Json = @($output | Select-Object -SkipLast 1) -join "`n"; Trace = @($lines | ForEach-Object { $_ | ConvertFrom-Json }) }
    }
}

Describe 'Codex dispatcher shell reading' {
    BeforeEach {
        $script:First = @(Get-TestHookResult)
        $script:Second = @(Get-TestHookResult)
        Mock Invoke-CodexHookDispatchRunner { if ($PayloadText -ceq $script:CurrentPayload) { $script:First } else { $script:Second } }
    }

    Context 'trigger' {
        It 'runs the hooks once for <Case>' -ForEach @(
            @{ Case = 'a command without a backslash before a line break'; Payload = '{"tool_name":"Bash","tool_input":{"command":"echo a\\\\b\necho b"}}' }
            @{ Case = 'a command that equals its shell reading'; Payload = '{"tool_name":"Bash","tool_input":{"command":"echo a \\\n b"}}' }
            @{ Case = 'a tool that is no shell tool'; Payload = '{"tool_name":"Write","tool_input":{"command":"echo a\\\\\necho b"}}' }
            @{ Case = 'the tool apply_patch'; Payload = '{"tool_name":"apply_patch","tool_input":{"command":"echo a\\\\\necho b"}}' }
            @{ Case = 'a command that is an array'; Payload = '{"tool_name":"Bash","tool_input":{"command":["echo a\\\\\necho b"]}}' }
            @{ Case = 'a command that is a number'; Payload = '{"tool_name":"Bash","tool_input":{"command":7}}' }
        ) {
            $script:Second = @(Get-TestHookResult -Decision 'deny' -Reason 'X_BLOCKED: second')
            (Invoke-TestDispatch -Payload $Payload).Json | Should -BeExactly ''
            Should -Invoke Invoke-CodexHookDispatchRunner -Times 1 -Exactly
        }

        It 'returns a first deny unchanged and runs no second time' {
            $script:First = @(Get-TestHookResult -Decision 'deny' -Reason 'X_BLOCKED: first')
            (Invoke-TestDispatch -Payload $script:Triggered).Json | Should -BeExactly '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"X_BLOCKED: first"}}'
            Should -Invoke Invoke-CodexHookDispatchRunner -Times 1 -Exactly
        }

        It 'runs the hooks exactly once more, on the shell reading, for <Case>' -ForEach @(
            @{ Case = 'the tool Bash'; Payload = '{"tool_name":"Bash","tool_input":{"command":"echo a\\\\\necho b"}}'; Expected = "echo a\\ `necho b" }
            @{ Case = 'the tool shell_command'; Payload = '{"tool_name":"shell_command","tool_input":{"command":"echo a\\\\\necho b"}}'; Expected = "echo a\\ `necho b" }
            @{ Case = 'non-ASCII text'; Payload = '{"tool_name":"Bash","tool_input":{"command":"echo \u00e9\\\\\necho b"}}'; Expected = "echo $([char]0x00E9)\\ `necho b" }
            @{ Case = 'a reading that holds a further even run'; Payload = '{"tool_name":"Bash","tool_input":{"command":"echo a\\\\\necho b\\\\\necho c"}}'; Expected = "echo a\\ `necho b\\ `necho c" }
        ) {
            $null = Invoke-TestDispatch -Payload $Payload
            Should -Invoke Invoke-CodexHookDispatchRunner -Times 2 -Exactly
            Should -Invoke Invoke-CodexHookDispatchRunner -Times 1 -Exactly -ParameterFilter { ($PayloadText | ConvertFrom-Json).tool_input.command -ceq $Expected }
        }

        It 'changes no other field of the payload' {
            $payload = '{"session_id":"s","cwd":"/w","tool_name":"Bash","tool_input":{"command":"echo a\\\\\necho b","description":"d"}}'
            $null = Invoke-TestDispatch -Payload $payload
            Should -Invoke Invoke-CodexHookDispatchRunner -Times 1 -Exactly -ParameterFilter { $PayloadText -ceq '{"session_id":"s","cwd":"/w","tool_name":"Bash","tool_input":{"command":"echo a\\\\ \necho b","description":"d"}}' }
        }
    }

    Context 'combination' {
        It 'returns the output of the first run when the second run gives <Case>' -ForEach @(
            @{ Case = 'no decision'; Decision = $null; Reason = $null; Context = $null }
            @{ Case = 'an allow'; Decision = 'allow'; Reason = 'second'; Context = $null }
            @{ Case = 'additional context only'; Decision = $null; Reason = $null; Context = 'second' }
        ) {
            $script:First = @((Get-TestHookResult -Decision 'ask' -Reason 'first'), (Get-TestHookResult -Context 'note'))
            $script:Second = @(Get-TestHookResult -Decision $Decision -Reason $Reason -Context $Context)
            (Invoke-TestDispatch -Payload $script:Triggered).Json | Should -BeExactly '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"first","additionalContext":"note"}}'
            Should -Invoke Invoke-CodexHookDispatchRunner -Times 2 -Exactly
        }

        It 'keeps the token of the gate first and adds one sentence to each deny of the second run' {
            $script:First = @(Get-TestHookResult -Decision 'allow' -Reason 'first' -Context 'note')
            $script:Second = @((Get-TestHookResult -Decision 'deny' -Reason 'X_BLOCKED: a' -Context 'dropped'), (Get-TestHookResult -Decision 'allow' -Reason 'dropped'), (Get-TestHookResult -Decision 'deny' -Reason 'Y_BLOCKED: b'))
            $output = ((Invoke-TestDispatch -Payload $script:Triggered).Json | ConvertFrom-Json).hookSpecificOutput
            $output.permissionDecision | Should -BeExactly 'deny'
            $output.permissionDecisionReason | Should -BeExactly "X_BLOCKED: a$($script:Note)`nY_BLOCKED: b$($script:Note)"
            $output.additionalContext | Should -BeExactly 'note'
        }

        It 'gives a deny without a reason a dispatcher reason' {
            $script:Second = @(Get-TestHookResult -Decision 'deny' -Reason '')
            $output = ((Invoke-TestDispatch -Payload $script:Triggered).Json | ConvertFrom-Json).hookSpecificOutput
            $output.permissionDecisionReason | Should -BeExactly "HOOK_DISPATCH_BLOCKED: validate-bash.ps1 denied the command without a reason.$($script:Note)"
        }

        It 'keeps a second <Decision> with its reason unchanged' -ForEach @(@{ Decision = 'ask' }, @{ Decision = 'defer' }) {
            $script:First = @(Get-TestHookResult -Decision 'allow' -Reason 'first')
            $script:Second = @(Get-TestHookResult -Decision $Decision -Reason 'second' -Context 'dropped')
            (Invoke-TestDispatch -Payload $script:Triggered).Json | Should -BeExactly "{`"hookSpecificOutput`":{`"hookEventName`":`"PreToolUse`",`"permissionDecision`":`"$Decision`",`"permissionDecisionReason`":`"second`"}}"
        }
    }

    Context 'trace' {
        It 'marks only the trace lines of the second run, which hold the unmodified results' {
            $script:First = @(Get-TestHookResult -Context 'first')
            $script:Second = @(Get-TestHookResult -Decision 'deny' -Reason 'X_BLOCKED: a' -Context 'second')
            $trace = (Invoke-TestDispatch -Payload $script:Triggered).Trace
            $trace.Count | Should -Be 2
            $trace[0].PSObject.Properties['reading'] | Should -BeNullOrEmpty
            $trace[0].additionalContext | Should -BeExactly 'first'
            $trace[1].reading | Should -BeExactly 'shell'
            $trace[1].reason | Should -BeExactly 'X_BLOCKED: a'
            $trace[1].additionalContext | Should -BeExactly 'second'
        }

        It 'writes the trace of today without a second run' {
            $trace = (Invoke-TestDispatch -Payload '{"tool_name":"Bash","tool_input":{"command":"git status"}}').Trace
            $trace.Count | Should -Be 1
            @($trace[0].PSObject.Properties.Name) | Should -Be @('hook', 'exitCode', 'stdout', 'stderr', 'decision', 'reason', 'additionalContext', 'error', 'modulesLoaded')
        }
    }

    Context 'failure' {
        It 'denies and names the step when <Part> fails' -ForEach @(
            @{ Part = 'the trigger'; Name = 'ConvertTo-HookCommandShellReadingPayload' }
            @{ Part = 'the rewrite'; Name = 'ConvertTo-HookCommandShellReadingText' }
            @{ Part = 'the combination'; Name = 'Join-CodexHookDispatchDecision' }
        ) {
            if ($Name -eq 'Join-CodexHookDispatchDecision') {
                # The first combination succeeds; only the one of both runs fails.
                $script:Second = @(Get-TestHookResult -Decision 'deny' -Reason 'X_BLOCKED: a')
                Mock Join-CodexHookDispatchDecision { throw 'injected' } -ParameterFilter { $Result.Count -eq 2 }
                Mock Join-CodexHookDispatchDecision { $null } -ParameterFilter { $Result.Count -eq 1 }
            } else {
                Mock $Name { throw 'injected' }
            }
            $output = ((Invoke-TestDispatch -Payload $script:Triggered).Json | ConvertFrom-Json).hookSpecificOutput
            $output.permissionDecision | Should -BeExactly 'deny'
            $output.permissionDecisionReason | Should -BeExactly 'HOOK_DISPATCH_BLOCKED: the shell-reading step of issue #1382 failed (injected); the dispatcher fails closed.'
        }

        It 'denies when the payload cannot be rebuilt' {
            $output = ((Invoke-TestDispatch -Payload '{"tool_name":"Bash","tool_input":{"command":"x","command":"echo a\\\\\necho b"}}').Json | ConvertFrom-Json).hookSpecificOutput
            $output.permissionDecisionReason | Should -BeLike 'HOOK_DISPATCH_BLOCKED: the shell-reading step of issue #1382 failed (*'
            Should -Invoke Invoke-CodexHookDispatchRunner -Times 1 -Exactly
        }

        It 'denies when the read-back differs' {
            # A lone surrogate cannot be written, so the payload reads back with U+FFFD.
            Mock ConvertTo-HookCommandShellReadingText { 'a' + [char]0xD800 }
            $output = ((Invoke-TestDispatch -Payload $script:Triggered).Json | ConvertFrom-Json).hookSpecificOutput
            $output.permissionDecisionReason | Should -BeLike 'HOOK_DISPATCH_BLOCKED: the shell-reading step of issue #1382 failed (*read back*'
            Should -Invoke Invoke-CodexHookDispatchRunner -Times 1 -Exactly
        }

        It 'denies when the second run fails' {
            Mock Invoke-CodexHookDispatchRunner { if ($PayloadText -ceq $script:CurrentPayload) { $script:First } else { throw 'injected' } }
            $output = ((Invoke-TestDispatch -Payload $script:Triggered).Json | ConvertFrom-Json).hookSpecificOutput
            $output.permissionDecisionReason | Should -BeExactly 'HOOK_DISPATCH_BLOCKED: the shell-reading step of issue #1382 failed (injected); the dispatcher fails closed.'
        }
    }
}
