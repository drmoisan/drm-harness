#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the Claude hook enforce-ux-approve-typed-invocation.ps1 (issue #1327, DD-13).

.DESCRIPTION
    Every envelope is a synthetic fixture and carries the word fixture in its data or in the case
    name. No file is created or read: the decision function takes the envelope text and has no seam.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
    $script:HookPath = Join-Path $script:RepoRoot '.claude/hooks/enforce-ux-approve-typed-invocation.ps1'
    . $script:HookPath

    function Get-FixtureSkillEnvelope {
        <# .SYNOPSIS Return the text of a fixture PreToolUse envelope of the Skill tool. #>
        param([object] $Skill, [string] $ToolName = 'Skill', [hashtable] $Extra = @{}, [hashtable] $ExtraInput = @{})
        $toolInput = @{ skill = $Skill } + $ExtraInput
        $envelope = @{ hook_event_name = 'PreToolUse'; session_id = 'fixture-session'; tool_name = $ToolName; tool_input = $toolInput } + $Extra
        return ConvertTo-Json -InputObject $envelope -Compress -Depth 5
    }

    function Get-FixtureCommentStrippedText {
        <# .SYNOPSIS Return the comment-stripped token text of a script file. #>
        param([string] $Path)
        $token = $null
        $null = [System.Management.Automation.Language.Parser]::ParseFile($Path, [ref] $token, [ref] $null)
        return (@($token | Where-Object { $_.Kind -ne [System.Management.Automation.Language.TokenKind]::Comment }) | ForEach-Object { $_.Text }) -join ' '
    }
}

AfterAll {
    Remove-Module -Name HookPayload -Force -ErrorAction SilentlyContinue
}

Describe 'enforce-ux-approve-typed-invocation.ps1: deny' {
    It 'AC-63 denies skill name <Value>' -ForEach @(
        @{ Label = 'plain'; Value = 'ux-approve' }
        @{ Label = 'leading slash'; Value = '/ux-approve' }
        @{ Label = 'plugin qualifier'; Value = 'fixture-plugin:ux-approve' }
        @{ Label = 'leading slash and plugin qualifier'; Value = '/fixture-plugin:ux-approve' }
        @{ Label = 'upper case'; Value = 'UX-APPROVE' }
        @{ Label = 'mixed case'; Value = 'Ux-Approve' }
        @{ Label = 'leading and trailing space'; Value = ' ux-approve ' }
    ) {
        $decision = Invoke-UxApproveTypedInvocationDecision -PayloadRaw (Get-FixtureSkillEnvelope -Skill $Value)

        $decision.hookSpecificOutput.permissionDecision | Should -BeExactly 'deny'
        $reason = $decision.hookSpecificOutput.permissionDecisionReason
        $reason.StartsWith('UX_APPROVE_MODEL_INVOCATION_BLOCKED:', [System.StringComparison]::Ordinal) | Should -BeTrue
        $reason.Contains('/ux-approve <gate> <option>') | Should -BeTrue
    }

    It 'AC-63 denies <Condition>' -ForEach @(
        @{ Condition = 'the model invocation fixture of the spec, with args'; Raw = '{"hook_event_name":"PreToolUse","tool_name":"Skill","tool_input":{"skill":"ux-approve","args":"G2 fixture-option-b"}}' }
        @{ Condition = 'the fixture envelope without args'; Raw = '{"hook_event_name":"PreToolUse","tool_name":"Skill","tool_input":{"skill":"ux-approve"}}' }
        @{ Condition = 'the fixture envelope with a fixture agent_id'; Raw = '{"hook_event_name":"PreToolUse","agent_id":"fixture-agent","tool_name":"Skill","tool_input":{"skill":"ux-approve","args":"G2 fixture-option-b"}}' }
        @{ Condition = 'the fixture envelope without an agent_id'; Raw = '{"hook_event_name":"PreToolUse","session_id":"fixture-session","tool_name":"Skill","tool_input":{"skill":"ux-approve","args":"G2 fixture-option-b"}}' }
    ) {
        $decision = Invoke-UxApproveTypedInvocationDecision -PayloadRaw $Raw

        $decision.hookSpecificOutput.permissionDecision | Should -BeExactly 'deny'
        $decision.hookSpecificOutput.permissionDecisionReason.StartsWith('UX_APPROVE_MODEL_INVOCATION_BLOCKED:', [System.StringComparison]::Ordinal) | Should -BeTrue
    }

    It 'emits the deny as permissionDecision deny JSON at exit 0' {
        $raw = Get-FixtureSkillEnvelope -Skill 'ux-approve' -ExtraInput @{ args = 'G2 fixture-option-b' }
        $other = Get-FixtureSkillEnvelope -Skill 'fixture-other-skill'

        $denied = Invoke-UxApproveTypedInvocationHook -ReadPayload { $raw }.GetNewClosure()
        $none = Invoke-UxApproveTypedInvocationHook -ReadPayload { $other }.GetNewClosure()

        $denied.ExitCode | Should -Be 0
        $output = ConvertFrom-Json -InputObject $denied.Output -AsHashtable
        @($output.hookSpecificOutput.Keys) | Should -Be @('hookEventName', 'permissionDecision', 'permissionDecisionReason')
        $output.hookSpecificOutput.hookEventName | Should -BeExactly 'PreToolUse'
        $output.hookSpecificOutput.permissionDecision | Should -BeExactly 'deny'
        $none.ExitCode | Should -Be 0
        $none.Output | Should -BeNullOrEmpty
    }

    It 'decides without reading a file' {
        $common = [System.Management.Automation.PSCmdlet]::CommonParameters

        $parameter = @((Get-Command Invoke-UxApproveTypedInvocationDecision).Parameters.Keys | Where-Object { $common -notcontains $_ })

        $parameter | Should -Be @('PayloadRaw') -Because 'the decision function has no seam parameter and no file-reading parameter'
        $code = Get-FixtureCommentStrippedText -Path $script:HookPath
        foreach ($forbidden in 'Get-Content', 'ReadAllText', 'ReadAllBytes', 'Test-Path', 'Get-ChildItem') {
            $code.Contains($forbidden) | Should -BeFalse -Because "the hook must not use $forbidden"
        }
    }

    It 'denies with the prefix when a dependency failed to load' {
        Mock Get-HookDependencyFailureDecision { [ordered]@{ hookSpecificOutput = [ordered]@{ hookEventName = 'PreToolUse'; permissionDecision = 'deny'; permissionDecisionReason = "$ReasonPrefix fixture dependency failure" } } }

        $decision = Invoke-UxApproveTypedInvocationDecision -PayloadRaw (Get-FixtureSkillEnvelope -Skill 'fixture-other-skill')

        $decision.hookSpecificOutput.permissionDecisionReason | Should -BeExactly 'UX_APPROVE_MODEL_INVOCATION_BLOCKED: fixture dependency failure'
    }
}

Describe 'enforce-ux-approve-typed-invocation.ps1: no output' {
    It 'AC-64 gives no output for <Case>' -ForEach @(
        @{ Case = 'the skill fixture-other-skill'; Raw = '{"tool_name":"Skill","tool_input":{"skill":"fixture-other-skill"}}' }
        @{ Case = 'the skill ux-approve-fixture'; Raw = '{"tool_name":"Skill","tool_input":{"skill":"ux-approve-fixture"}}' }
        @{ Case = 'the skill fixture-ux-approve'; Raw = '{"tool_name":"Skill","tool_input":{"skill":"fixture-ux-approve"}}' }
        @{ Case = 'the skill ux-approve:fixture-other'; Raw = '{"tool_name":"Skill","tool_input":{"skill":"ux-approve:fixture-other"}}' }
        @{ Case = 'the skill ux approve'; Raw = '{"tool_name":"Skill","tool_input":{"skill":"ux approve"},"fixture":true}' }
        @{ Case = 'the tool_name Bash'; Raw = '{"tool_name":"Bash","tool_input":{"skill":"ux-approve"},"fixture":true}' }
        @{ Case = 'the tool_name skill in lower case'; Raw = '{"tool_name":"skill","tool_input":{"skill":"ux-approve"},"fixture":true}' }
        @{ Case = 'no tool_input'; Raw = '{"tool_name":"Skill","fixture":true}' }
        @{ Case = 'an absent skill field'; Raw = '{"tool_name":"Skill","tool_input":{"args":"G2 fixture-option-b"}}' }
        @{ Case = 'an empty skill field'; Raw = '{"tool_name":"Skill","tool_input":{"skill":""},"fixture":true}' }
        @{ Case = 'a whitespace-only skill field'; Raw = '{"tool_name":"Skill","tool_input":{"skill":"   "},"fixture":true}' }
        @{ Case = 'a number skill field'; Raw = '{"tool_name":"Skill","tool_input":{"skill":7},"fixture":true}' }
        @{ Case = 'an object skill field'; Raw = '{"tool_name":"Skill","tool_input":{"skill":{"name":"ux-approve"}},"fixture":true}' }
        @{ Case = 'unparseable fixture envelope text'; Raw = '{fixture-not-json' }
        @{ Case = 'empty fixture envelope text'; Raw = '' }
        @{ Case = 'a fixture envelope that is a JSON array'; Raw = '["fixture"]' }
    ) {
        $result = Invoke-UxApproveTypedInvocationHook -ReadPayload { $Raw }.GetNewClosure()

        $result.ExitCode | Should -Be 0
        $result.Output | Should -BeNullOrEmpty
    }

    It 'gives no output for an injected error' {
        $result = Invoke-UxApproveTypedInvocationHook -ReadPayload { throw 'fixture read failure' }
        Mock ConvertFrom-Json { throw 'fixture parse failure' }
        $decision = Invoke-UxApproveTypedInvocationDecision -PayloadRaw (Get-FixtureSkillEnvelope -Skill 'ux-approve')

        $result.ExitCode | Should -Be 0
        $result.Output | Should -BeNullOrEmpty
        $decision | Should -BeNullOrEmpty
    }

    It 'writes no state' {
        $code = Get-FixtureCommentStrippedText -Path $script:HookPath

        foreach ($forbidden in 'Set-Content', 'Add-Content', 'Out-File', 'New-Item', 'WriteAllText', 'WriteAllBytes') {
            $code.Contains($forbidden) | Should -BeFalse -Because "the hook must not use $forbidden"
        }
    }

    It 'reads no environment variable for the store location' {
        $code = Get-FixtureCommentStrippedText -Path $script:HookPath

        foreach ($forbidden in '$env:', 'Env:', 'GetEnvironmentVariable') {
            $code.Contains($forbidden) | Should -BeFalse -Because "the hook must not read the environment ($forbidden)"
        }
    }
}
