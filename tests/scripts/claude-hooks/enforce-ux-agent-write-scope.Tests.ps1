#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Unit tests of the UX agent write-scope hook (.claude/hooks/enforce-ux-agent-write-scope.ps1, issue #1328).

.DESCRIPTION
    Decision rows call Invoke-UxAgentWriteScopeDecision with synthetic in-memory PreToolUse payloads.
    The payload cwd gives a synthetic forward-slash repository root, and every call passes a profile
    resolver that returns a synthetic folder, so no row reads the profile of the machine. Expected
    store paths are built from the root that the hook returns for that resolver. Entry-tail rows run
    the hook in process with the payload supplied through [Console]::SetIn and CLAUDE_HOOK_INPUT,
    both restored in finally. No row starts a process, waits on a timer, or creates a file.
#>

BeforeDiscovery {
    $agents = @('ux-brief-facilitator', 'ux-designer', 'ux-reviewer')
    $protected = [ordered]@{
        'an approval record'                 = '.dev/ux/w/approvals/G1-1.json'
        'an approval manifest'               = '.dev/ux/w/approvals/G1-1.manifest.json'
        'a record of a second workflow'      = '.dev/ux/second-flow/approvals/G1-1.json'
        'a path with .. that names a record' = '.dev/ux/w/review/../approvals/G1-1.json'
        'the run state'                      = 'artifacts/orchestration/ux-state.json'
    }

    $script:AgentRow = @($agents | ForEach-Object { @{ Agent = $_ } })
    $script:ShellAgentRow = @($agents[0..1] | ForEach-Object { @{ Agent = $_ } })
    $script:ProtectedRow = @(foreach ($agent in $agents) { foreach ($name in $protected.Keys) { @{ Agent = $agent; Protected = $name; Target = $protected[$name] } } })
    # Issue #1385: on a file system that ignores case and drops trailing dots these synthetic spellings name the same files.
    $respelled = [ordered]@{
        'a record with .DEV in upper case'                      = '.DEV/ux/w/approvals/G1-1.json'
        'a record with ux in upper case'                        = '.dev/UX/w/approvals/G1-1.json'
        'a record with a changed case of the record folder'     = '.dev/ux/w/Approvals/G1-1.json'
        'a record with a trailing dot after .dev'               = '.dev./ux/w/approvals/G1-1.json'
        'a record with two trailing dots after ux'              = '.dev/ux../w/approvals/G1-1.json'
        'a record with a trailing dot after the record folder'  = '.dev/ux/w/approvals./G1-1.json'
        'a record with two trailing dots after that folder'     = '.dev/ux/w/approvals../G1-1.json'
        'a record with changed case and trailing dots'          = '.Dev./UX../w/APPROVALS./G1-1.json'
        'the run state with a changed case of the first folder' = 'Artifacts/orchestration/ux-state.json'
        'the run state with a changed case of its folder'       = 'artifacts/ORCHESTRATION/ux-state.json'
        'the run state with a changed case of its name'         = 'artifacts/orchestration/UX-State.JSON'
        'the run state with a trailing dot after a folder'      = 'artifacts./orchestration/ux-state.json'
        'the run state with two trailing dots after its folder' = 'artifacts/orchestration../ux-state.json'
        'the run state with a trailing dot after its name'      = 'artifacts/orchestration/ux-state.json.'
        'the run state with two trailing dots after its name'   = 'artifacts/orchestration/ux-state.json..'
        'the run state with changed case and trailing dots'     = 'ARTIFACTS../Orchestration./UX-STATE.json.'
    }
    $script:RespelledRow = @(foreach ($agent in $agents) {
            foreach ($name in $respelled.Keys) {
                @{ Agent = $agent; Protected = "$name in POSIX form"; Target = $respelled[$name] }
                @{ Agent = $agent; Protected = "$name in Windows form"; Target = $respelled[$name].Replace('/', '\') }
            }
        })
    $script:ShellProtectedRow = @($script:ProtectedRow | Where-Object { $_.Agent -cne 'ux-reviewer' })
    $script:SpellingRow = @(
        foreach ($agent in $agents[0..1]) { foreach ($spelling in 'absolute', 'absolute with backslashes', 'home-relative') { @{ Agent = $agent; Spelling = $spelling } } }
    )
    # Relative and respelled names that rule U4 denies after a directory change or as an operand.
    $relative = [ordered]@{
        'a record after a directory change'            = 'cd .dev/ux/w && cat approvals/G1-1.json'
        'the run state after a directory change'       = 'cd artifacts/orchestration && tee ux-state.json'
        'a record operand of git -C'                   = 'git -C .dev/ux/w checkout approvals/G1-1.json'
        'a bare folder operand of a recursive removal' = 'cd .dev/ux/w && rm -r approvals'
        'quotes inside the name'                       = 'cd .dev/ux/w && cat app"rov"als/G1-1.json'
        'a backslash before a character of the name'   = 'cd artifacts/orchestration && cat ux-st\ate.js\on'
        'backslash separators'                         = 'cat ux\w\approvals\G1-1.json'
        'a line continuation inside the name'          = "cd artifacts/orchestration && cat ux-sta\`nte.json"
        'the name directly after a one-letter option'  = 'cd .dev/ux/w && git -Capprovals status'
        'an upper-case folder name'                    = 'cd .dev/ux/w && ls APPROVALS/'
        'a mixed-case state name'                      = 'cd artifacts/orchestration && cat UX-State.json'
        'a path that leaves the segment again'         = 'cd .dev/ux/w && cat approvals/../x'
        'the state name with a trailing dot'           = 'cd artifacts/orchestration && tee ux-state.json.'
        'a folder name with a trailing dot'            = 'cd .dev/ux/w && cat approvals./G1-1.json'
        'a folder name with two trailing dots'         = 'cd .dev/ux/w && cat approvals../G1-1.json'
    }
    $script:RelativeRow = @(foreach ($agent in $agents[0..1]) { foreach ($name in $relative.Keys) { @{ Agent = $agent; Case = $name; Command = $relative[$name] } } })
    $script:OutsideRow = @(
        @{ Case = 'a path with a .. segment'; Target = '.dev/ux/w/review/../brief.md' }
        @{ Case = 'a path with a .. segment that resolves to the findings path'; Target = '.dev/ux/w/brief/../review/f.md' }
        @{ Case = 'an empty slug'; Target = '.dev/ux//review/f.md' }
        @{ Case = 'a dot slug'; Target = '.dev/ux/./review/f.md' }
        @{ Case = 'an absolute path outside the repository'; Target = '/elsewhere/.dev/ux/w/review/f.md' }
        @{ Case = 'a sibling folder whose name starts with the root'; Target = '/fixture/repository-2/.dev/ux/w/review/f.md' }
        @{ Case = 'the case variant .dev/UX/w/review/f.md'; Target = '.dev/UX/w/review/f.md' }
        @{ Case = 'the findings folder itself'; Target = '.dev/ux/w/review' }
        @{ Case = 'a folder below a second level'; Target = '.dev/ux/w/evidence/review/f.md' }
        @{ Case = 'production code'; Target = 'src/app.ts' }
    )
    $script:RegistryRow = @(
        @{ Registry = '.claude/hooks/pretooluse-dispatch.json' }
        @{ Registry = 'extensions/drm-harness/resources/claude-customizations/.claude/hooks/pretooluse-dispatch.json' }
    )
}

BeforeAll {
    $script:RepoRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../..'))
    $script:Hook = Join-Path $script:RepoRoot '.claude/hooks/enforce-ux-agent-write-scope.ps1'
    . $script:Hook
    $script:Root = '/fixture/repository'
    $script:Resolver = { '/fixture/profile' }
    $script:ThrowingResolver = { throw 'fixture: no profile' }
    $script:Store = Get-UxAgentWriteScopeStoreRoot -RepositoryRoot $script:Root -ProfileResolver $script:Resolver

    function ConvertTo-UxScopePayload {
        # Builds a compressed PreToolUse payload from named tool_input values; -Agent '' omits agent_type.
        param([AllowEmptyString()] [string] $Agent, [string] $Tool, [hashtable] $ToolInput)
        $payload = [ordered]@{ session_id = 'fixture-1328'; hook_event_name = 'PreToolUse'; tool_name = $Tool; cwd = $script:Root }
        if ($Agent) { $payload['agent_type'] = $Agent }
        $payload['tool_input'] = $ToolInput
        return ($payload | ConvertTo-Json -Compress -Depth 5)
    }
    function Invoke-UxScopeCall {
        # Returns the decision for one call; a file tool gets the key that the real tool uses.
        param([AllowEmptyString()] [string] $Agent, [string] $Tool = 'Write', [string] $Target, [scriptblock] $ProfileResolver = $script:Resolver)
        $key = switch -CaseSensitive ($Tool) { 'Bash' { 'command' } 'NotebookEdit' { 'notebook_path' } default { 'file_path' } }
        return Invoke-UxAgentWriteScopeDecision -HookInputRaw (ConvertTo-UxScopePayload -Agent $Agent -Tool $Tool -ToolInput @{ $key = $Target }) -ProfileResolver $ProfileResolver
    }
    function Assert-UxScopeDenial {
        # Asserts a deny decision whose reason starts with the prefix of the rule.
        param([AllowNull()] [object] $Decision, [string] $Rule)
        $Decision | Should -Not -BeNullOrEmpty -Because "rule $Rule denies this call"
        $Decision.hookSpecificOutput.hookEventName | Should -BeExactly 'PreToolUse'
        $Decision.hookSpecificOutput.permissionDecision | Should -BeExactly 'deny'
        $reason = $Decision.hookSpecificOutput.permissionDecisionReason
        $reason.StartsWith("UX_AGENT_WRITE_SCOPE_BLOCKED: rule $Rule - ", [System.StringComparison]::Ordinal) | Should -BeTrue -Because $reason
    }
    function Invoke-UxScopeHookTail {
        # Runs the hook entry tail with stdin, stderr and CLAUDE_HOOK_INPUT replaced for one call; all are restored in finally.
        param([AllowEmptyString()] [string] $Payload)
        $prior = @{ In = [System.Console]::In; Error = [System.Console]::Error; Input = $env:CLAUDE_HOOK_INPUT }
        $errorWriter = [System.IO.StringWriter]::new()
        try {
            [System.Console]::SetIn([System.IO.StringReader]::new($Payload))
            [System.Console]::SetError($errorWriter)
            $env:CLAUDE_HOOK_INPUT = $Payload
            $global:LASTEXITCODE = 0
            $stdout = @(& $script:Hook)
            $exitCode = $LASTEXITCODE
        } finally {
            [System.Console]::SetIn($prior.In)
            [System.Console]::SetError($prior.Error)
            $env:CLAUDE_HOOK_INPUT = $prior.Input
            $script:HookDependencyFailures = [System.Collections.Generic.List[object]]::new()
            $script:HookDependencyGuardLoadFailed = $false
            $global:LASTEXITCODE = 0
        }
        return [pscustomobject]@{ Stdout = ($stdout -join "`n"); Stderr = $errorWriter.ToString(); ExitCode = $exitCode }
    }
}

Describe 'enforce-ux-agent-write-scope decisions' {
    Context 'calls of other agents (U0)' {
        It 'emits nothing for a payload without agent_type (U0)' {
            Invoke-UxScopeCall -Agent '' -Target '.dev/ux/w/approvals/G1-1.json' | Should -BeNullOrEmpty
        }

        It 'emits nothing for a non-UX agent_type (U0)' {
            foreach ($agent in 'atomic-executor', 'docs-author', 'UX-Reviewer', 'ux-reviewer-c3') {
                Invoke-UxScopeCall -Agent $agent -Target 'artifacts/orchestration/ux-state.json' | Should -BeNullOrEmpty
                Invoke-UxScopeCall -Agent $agent -Tool 'Bash' -Target 'cat artifacts/orchestration/ux-state.json' | Should -BeNullOrEmpty
            }
        }

        It 'emits nothing for <Caller> that names a protected file in Bash (U0)' -ForEach @(
            @{ Caller = 'another agent type'; Agent = 'atomic-executor' }
            @{ Caller = 'a payload without agent_type'; Agent = '' }
        ) {
            foreach ($command in 'cd .dev/ux/w && cat approvals/G1-1.json', 'cat ux-state.json') {
                Invoke-UxScopeCall -Agent $Agent -Tool 'Bash' -Target $command | Should -BeNullOrEmpty
            }
        }

        It 'reads no tool_input for a non-UX agent_type (U0)' {
            Mock Get-ClaudeHookToolInput { throw 'fixture: tool_input was read' }

            Invoke-UxScopeCall -Agent 'atomic-executor' -Target 'src/app.ts' | Should -BeNullOrEmpty
            Should -Invoke Get-ClaudeHookToolInput -Times 0 -Exactly
        }

        It 'emits nothing for a non-UX agent_type when the profile resolver throws (U0)' {
            Invoke-UxScopeCall -Agent 'atomic-executor' -Target 'src/app.ts' -ProfileResolver $script:ThrowingResolver | Should -BeNullOrEmpty
            Invoke-UxScopeCall -Agent '' -Tool 'Bash' -Target 'ls' -ProfileResolver $script:ThrowingResolver | Should -BeNullOrEmpty
        }

        It 'emits nothing for an envelope that is not valid JSON' {
            Invoke-UxAgentWriteScopeDecision -HookInputRaw '{ fixture' -ProfileResolver $script:Resolver | Should -BeNullOrEmpty
        }
    }

    Context 'ux-reviewer (U1, U2)' {
        It 'denies ux-reviewer Bash (U1)' {
            Assert-UxScopeDenial -Rule 'U1' -Decision (Invoke-UxScopeCall -Agent 'ux-reviewer' -Tool 'Bash' -Target 'ls')
        }

        It 'denies ux-reviewer a Bash command that names a protected file (U1)' {
            foreach ($command in 'cat approvals/G1-1.json', 'cat artifacts/orchestration/ux-state.json') {
                Assert-UxScopeDenial -Rule 'U1' -Decision (Invoke-UxScopeCall -Agent 'ux-reviewer' -Tool 'Bash' -Target $command)
            }
        }

        It 'denies a ux-reviewer <Tool> outside the findings path (U2)' -ForEach @(@{ Tool = 'Write' }, @{ Tool = 'Edit' }, @{ Tool = 'MultiEdit' }, @{ Tool = 'NotebookEdit' }) {
            Assert-UxScopeDenial -Rule 'U2' -Decision (Invoke-UxScopeCall -Agent 'ux-reviewer' -Tool $Tool -Target '.dev/ux/w/brief.md')
        }

        It 'denies a ux-reviewer Write to <Case> (U2)' -ForEach $script:OutsideRow {
            Assert-UxScopeDenial -Rule 'U2' -Decision (Invoke-UxScopeCall -Agent 'ux-reviewer' -Target $Target)
        }

        It 'denies a ux-reviewer Write that names no target (U2)' {
            Assert-UxScopeDenial -Rule 'U2' -Decision (Invoke-UxScopeCall -Agent 'ux-reviewer' -Target '')
            Assert-UxScopeDenial -Rule 'U2' -Decision (Invoke-UxAgentWriteScopeDecision -ProfileResolver $script:Resolver -HookInputRaw (ConvertTo-UxScopePayload -Agent 'ux-reviewer' -Tool 'Write' -ToolInput @{ content = 'fixture' }))
        }

        It 'allows a ux-reviewer Write inside the findings path' {
            Invoke-UxScopeCall -Agent 'ux-reviewer' -Target '.dev/ux/w/review/f.md' | Should -BeNullOrEmpty
            Invoke-UxScopeCall -Agent 'ux-reviewer' -Target '.dev/ux/w/review/round-2/f.md' | Should -BeNullOrEmpty
        }

        It 'allows a ux-reviewer Write to an absolute path inside the injected root' {
            Invoke-UxScopeCall -Agent 'ux-reviewer' -Target "$script:Root/.dev/ux/w/review/f.md" | Should -BeNullOrEmpty
        }

        It 'reads notebook_path for a NotebookEdit call (U2, U3)' {
            $mixed = ConvertTo-UxScopePayload -Agent 'ux-reviewer' -Tool 'NotebookEdit' -ToolInput @{ file_path = '.dev/ux/w/review/f.md'; notebook_path = 'src/app.ipynb' }
            $only = ConvertTo-UxScopePayload -Agent 'ux-reviewer' -Tool 'NotebookEdit' -ToolInput @{ file_path = '.dev/ux/w/review/f.md' }

            Assert-UxScopeDenial -Rule 'U2' -Decision (Invoke-UxAgentWriteScopeDecision -HookInputRaw $mixed -ProfileResolver $script:Resolver)
            Assert-UxScopeDenial -Rule 'U2' -Decision (Invoke-UxAgentWriteScopeDecision -HookInputRaw $only -ProfileResolver $script:Resolver)
            Assert-UxScopeDenial -Rule 'U3' -Decision (Invoke-UxScopeCall -Agent 'ux-designer' -Tool 'NotebookEdit' -Target '.dev/ux/w/approvals/G1-1.json')
            Invoke-UxScopeCall -Agent 'ux-reviewer' -Tool 'NotebookEdit' -Target '.dev/ux/w/review/f.ipynb' | Should -BeNullOrEmpty
        }
    }

    Context 'protected targets of a file tool (U3)' {
        It 'denies <Agent> a write to <Protected> (U3)' -ForEach ($script:ProtectedRow + $script:RespelledRow) {
            Assert-UxScopeDenial -Rule 'U3' -Decision (Invoke-UxScopeCall -Agent $Agent -Target $Target)
            Assert-UxScopeDenial -Rule 'U3' -Decision (Invoke-UxScopeCall -Agent $Agent -Target "$script:Root/$Target")
        }

        It 'denies ux-designer an <Tool> call on an approval record (U3)' -ForEach @(@{ Tool = 'Edit' }, @{ Tool = 'MultiEdit' }, @{ Tool = 'NotebookEdit' }) {
            Assert-UxScopeDenial -Rule 'U3' -Decision (Invoke-UxScopeCall -Agent 'ux-designer' -Tool $Tool -Target '.dev/ux/w/approvals/G1-1.json')
        }

        It 'denies <Agent> a Write to an absolute path under the receipt store (U3)' -ForEach $script:AgentRow {
            foreach ($target in "$script:Store/key/receipt.json", "$script:Store/../ux-approval/receipt.json", '~/.drm-harness/ux-approval/receipt.json') {
                Assert-UxScopeDenial -Rule 'U3' -Decision (Invoke-UxScopeCall -Agent $Agent -Target $target)
            }
        }

        It 'denies a protected path that is spelled with backslashes, dot segments, or repeated slashes (U3)' {
            foreach ($target in '.dev\ux\w\approvals\G1-1.json', '.dev/ux/./w//approvals/G1-1.json', './artifacts/orchestration/ux-state.json', '../repository/artifacts/orchestration/ux-state.json') {
                Assert-UxScopeDenial -Rule 'U3' -Decision (Invoke-UxScopeCall -Agent 'ux-designer' -Target $target)
            }
        }

        It 'denies a record of another worktree (U3)' {
            Assert-UxScopeDenial -Rule 'U3' -Decision (Invoke-UxScopeCall -Agent 'ux-designer' -Target '/elsewhere/worktree/.dev/ux/w/approvals/G1-1.json')
        }

        It 'keeps a path that only resembles a protected path outside U3' {
            foreach ($target in '.dev/ux/w/approvals-notes.md', '.dev/ux/w/Approvals-Notes.md', '.dev/ux/w/myapprovals/a.md', '.dev/ux/w/approvals.md', 'artifacts/orchestration/my-ux-state.json', '.dev/ux/w/evidence/approvals/a.md', '.dev/ux/w/approvals/../brief.md', 'artifacts/orchestration/ux-state.json.md', "$script:Store-notes/a.md", '~/notes.md') {
                Invoke-UxScopeCall -Agent 'ux-designer' -Target $target | Should -BeNullOrEmpty -Because "$target is not protected"
            }
        }

        It 'denies <Agent> a file write when the profile resolver throws (fail closed)' -ForEach $script:AgentRow {
            Assert-UxScopeDenial -Rule 'U3' -Decision (Invoke-UxScopeCall -Agent $Agent -Target '.dev/ux/w/review/f.md' -ProfileResolver $script:ThrowingResolver)
            Assert-UxScopeDenial -Rule 'U3' -Decision (Invoke-UxScopeCall -Agent $Agent -Target '.dev/ux/w/review/f.md' -ProfileResolver { '' })
        }
    }

    Context 'protected names in a shell command (U4)' {
        It 'denies <Agent> a Bash command naming <Protected> (U4)' -ForEach $script:ShellProtectedRow {
            Assert-UxScopeDenial -Rule 'U4' -Decision (Invoke-UxScopeCall -Agent $Agent -Tool 'Bash' -Target "printf x > $Target")
            Assert-UxScopeDenial -Rule 'U4' -Decision (Invoke-UxScopeCall -Agent $Agent -Tool 'Bash' -Target "cp a.json '$script:Root/$Target'; ls")
        }

        It 'denies <Agent> a Bash command with the <Spelling> spelling of the receipt store (U4)' -ForEach $script:SpellingRow {
            $path = switch ($Spelling) { 'absolute' { $script:Store } 'absolute with backslashes' { $script:Store.Replace('/', '\') } 'home-relative' { '~/' + ($script:Store.Split('/')[-2..-1] -join '/') } }

            Assert-UxScopeDenial -Rule 'U4' -Decision (Invoke-UxScopeCall -Agent $Agent -Tool 'Bash' -Target "cp a.json $path/receipt.json")
        }

        It 'denies a protected path that is quoted in parts, doubled, or named as a folder (U4)' {
            foreach ($command in 'rm -r .dev/ux/w/approvals', 'tee ".dev/ux/w"/approvals/a.json', 'tee .dev/ux//w/./approvals/a.json', 'tee .dev/ux/a/b/../../w/approvals/a.json', 'tee .dev\ux\w\approvals\a.json', 'rm .dev/ux/*/approvals/G1-1.json') {
                Assert-UxScopeDenial -Rule 'U4' -Decision (Invoke-UxScopeCall -Agent 'ux-designer' -Tool 'Bash' -Target $command)
            }
        }

        It 'denies <Agent> a Bash command with a relative protected name: <Case> (U4)' -ForEach $script:RelativeRow {
            Assert-UxScopeDenial -Rule 'U4' -Decision (Invoke-UxScopeCall -Agent $Agent -Tool 'Bash' -Target $Command)
        }

        It 'denies <Agent> a Bash command when the profile resolver throws (fail closed)' -ForEach $script:ShellAgentRow {
            Assert-UxScopeDenial -Rule 'U4' -Decision (Invoke-UxScopeCall -Agent $Agent -Tool 'Bash' -Target 'ls' -ProfileResolver $script:ThrowingResolver)
        }

        It 'emits nothing for a designer Bash command whose protected path is variable-held (U4 scope, D18)' {
            Invoke-UxScopeCall -Agent 'ux-designer' -Tool 'Bash' -Target 'd=.dev/ux/w; a=appr; b=ovals; cat "$d/$a$b/G1-1.json"' | Should -BeNullOrEmpty
        }

        It 'help names the forms outside U4' {
            $notes = [regex]::Match((Get-Content -LiteralPath $script:Hook -Raw), '(?s)\.NOTES(.*?)#>').Groups[1].Value -replace '\s+', ' '

            foreach ($form in 'globs', 'brace lists', 'variables', 'names built at run time') {
                $notes.Contains($form) | Should -BeTrue -Because "the notes name $form as outside U4"
            }
        }
    }

    Context 'other calls of the UX agents (U5)' {
        It 'emits nothing for <Agent> on an unprotected call (U5)' -ForEach @(
            @{ Agent = 'ux-brief-facilitator'; Tool = 'Write'; Target = '.dev/ux/w/brief.md' }
            @{ Agent = 'ux-designer'; Tool = 'Bash'; Target = 'pwsh -NoProfile -File .claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1 -WorkflowSlug w' }
        ) {
            Invoke-UxScopeCall -Agent $Agent -Tool $Tool -Target $Target | Should -BeNullOrEmpty
        }

        It 'emits nothing for a designer Bash command with the look-alike <Name> (U5)' -ForEach @(
            @{ Name = 'approvals-notes.md' }, @{ Name = 'my-ux-state.json.md' }, @{ Name = 'preapprovals/x' }
            @{ Name = 'ux-state.json.tmp' }, @{ Name = 'approvals.md' }, @{ Name = 'approvals..md' }, @{ Name = 'approvals.-old' }
        ) {
            Invoke-UxScopeCall -Agent 'ux-designer' -Tool 'Bash' -Target "cd .dev/ux/w && cat $Name" | Should -BeNullOrEmpty
        }

        It 'emits nothing for a tool outside the rules and for a designer write without a target' {
            Invoke-UxScopeCall -Agent 'ux-reviewer' -Tool 'Read' -Target '.dev/ux/w/approvals/G1-1.json' | Should -BeNullOrEmpty
            Invoke-UxScopeCall -Agent 'ux-designer' -Target '' | Should -BeNullOrEmpty
        }
    }

    Context 'dependency failures (U6) and reasons' {
        It 'denies when a dependency fails to load (U6)' {
            try {
                Add-HookDependencyFailure -Name 'UxApprovalReceipt.psm1' -ErrorRecord ([System.Management.Automation.ErrorRecord]::new([System.Exception]::new('fixture'), 'fixture', 'NotSpecified', $null))

                Assert-UxScopeDenial -Rule 'U6' -Decision (Invoke-UxScopeCall -Agent 'ux-designer' -Target '.dev/ux/w/brief.md')
                Assert-UxScopeDenial -Rule 'U6' -Decision (Invoke-UxScopeCall -Agent '' -Target 'src/app.ts')
            } finally { $script:HookDependencyFailures = [System.Collections.Generic.List[object]]::new() }
        }

        It 'denies a call of a UX agent that cannot be evaluated (U6)' {
            $empty = ConvertTo-UxScopePayload -Agent 'ux-designer' -Tool 'Write' -ToolInput @{}

            Assert-UxScopeDenial -Rule 'U6' -Decision (Invoke-UxAgentWriteScopeDecision -HookInputRaw $empty -ProfileResolver $script:Resolver)
        }

        It 'starts every deny reason with the rule prefix' {
            $decision = @(
                Invoke-UxScopeCall -Agent 'ux-reviewer' -Tool 'Bash' -Target 'ls'
                Invoke-UxScopeCall -Agent 'ux-reviewer' -Target 'src/app.ts'
                Invoke-UxScopeCall -Agent 'ux-designer' -Target 'artifacts/orchestration/ux-state.json'
                Invoke-UxScopeCall -Agent 'ux-designer' -Tool 'Bash' -Target 'cat artifacts/orchestration/ux-state.json'
            )

            @($decision | ForEach-Object { [regex]::Match($_.hookSpecificOutput.permissionDecisionReason, '^UX_AGENT_WRITE_SCOPE_BLOCKED: rule (U[1-6]) - \S').Groups[1].Value }) | Should -BeExactly @('U1', 'U2', 'U3', 'U4')
        }
    }

    Context 'seams' {
        It 'takes the repository root from the payload cwd and otherwise from the current location' {
            Get-UxAgentWriteScopeRepositoryRoot -HookInput ([pscustomobject]@{ cwd = $script:Root }) | Should -BeExactly $script:Root
            Get-UxAgentWriteScopeRepositoryRoot -HookInput $null | Should -BeExactly (Get-Location).ProviderPath
        }

        It 'resolves a drive-letter target without the repository root' {
            Resolve-UxAgentWriteScopeTarget -Target 'C:\work\..\repo\a.md' -RepositoryRoot $script:Root | Should -BeExactly 'C:/repo/a.md'
        }
    }
}

Describe 'enforce-ux-agent-write-scope entry point' {
    It 'writes the deny JSON at exit 0 and nothing for an allowed call' {
        $denied = Invoke-UxScopeHookTail -Payload (ConvertTo-UxScopePayload -Agent 'ux-reviewer' -Tool 'Bash' -ToolInput @{ command = 'ls' })
        $allowed = Invoke-UxScopeHookTail -Payload (ConvertTo-UxScopePayload -Agent 'atomic-executor' -Tool 'Bash' -ToolInput @{ command = 'ls' })

        Assert-UxScopeDenial -Rule 'U1' -Decision ($denied.Stdout | ConvertFrom-Json)
        $denied.ExitCode | Should -Be 0
        $allowed.Stdout | Should -BeNullOrEmpty
        $allowed.ExitCode | Should -Be 0
    }

    It 'writes the U6 deny JSON when <Dependency> fails to load' -ForEach @(@{ Dependency = '../lib/hook-payload/HookPayload.psm1' }, @{ Dependency = '../lib/ux-approval/UxApprovalReceipt.psm1' }) {
        $originalJoinPath = Get-Command Join-Path -CommandType Cmdlet
        $failing = $Dependency
        Mock Join-Path {
            # Only the selected dependency fails; other path joins retain native semantics.
            if ($ChildPath -eq $failing) { throw "simulated load failure: $failing" }
            & $originalJoinPath @PesterBoundParameters
        }

        $result = Invoke-UxScopeHookTail -Payload (ConvertTo-UxScopePayload -Agent 'atomic-executor' -Tool 'Bash' -ToolInput @{ command = 'ls' })

        $result.ExitCode | Should -Be 0
        Assert-UxScopeDenial -Rule 'U6' -Decision ($result.Stdout | ConvertFrom-Json)
        $result.Stdout.Contains([System.IO.Path]::GetFileName($failing)) | Should -BeTrue
    }

    It 'exits 2 with the U6 prefix when hook-dependency-guard.ps1 fails to load' {
        $originalJoinPath = Get-Command Join-Path -CommandType Cmdlet
        Mock Join-Path {
            # Only the guard fails; other path joins retain native semantics.
            if ($ChildPath -eq 'hook-dependency-guard.ps1') { throw 'simulated load failure: hook-dependency-guard.ps1' }
            & $originalJoinPath @PesterBoundParameters
        }

        $result = Invoke-UxScopeHookTail -Payload (ConvertTo-UxScopePayload -Agent 'ux-reviewer' -Tool 'Bash' -ToolInput @{ command = 'ls' })

        $result.ExitCode | Should -Be 2
        $result.Stderr.StartsWith('UX_AGENT_WRITE_SCOPE_BLOCKED: rule U6 - hook-dependency-guard.ps1 failed to load', [System.StringComparison]::Ordinal) | Should -BeTrue -Because $result.Stderr
    }
}

Describe 'enforce-ux-agent-write-scope registration' {
    It 'registers enforce-ux-agent-write-scope.ps1 exactly once in <Registry>' -ForEach $script:RegistryRow {
        $group = @((Get-Content -LiteralPath (Join-Path $script:RepoRoot $Registry) -Raw | ConvertFrom-Json).hooks.PreToolUse)
        $owner = @($group | Where-Object { ($_.hooks | ConvertTo-Json -Depth 5) -like '*enforce-ux-agent-write-scope.ps1*' })

        $owner.Count | Should -Be 1
        $owner[0].matcher | Should -BeExactly 'Write|Edit|MultiEdit|NotebookEdit|Bash'
        @($owner[0].hooks | Where-Object { ($_ | ConvertTo-Json -Depth 5) -like '*enforce-ux-agent-write-scope.ps1*' }).Count | Should -Be 1
        ($owner[0].hooks[-1] | ConvertTo-Json -Depth 5) | Should -BeLike '*enforce-ux-agent-write-scope.ps1*'
    }

    It 'keeps the bundle copy of the hook byte-identical' {
        $bundle = Join-Path $script:RepoRoot 'extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-ux-agent-write-scope.ps1'

        (Get-FileHash -LiteralPath $bundle).Hash | Should -BeExactly (Get-FileHash -LiteralPath $script:Hook).Hash
    }
}
