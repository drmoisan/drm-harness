#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Registration contracts of the UX approval capture, write boundary, and typed-invocation hooks (issue #1327).

.DESCRIPTION
    Reads committed files only, located from $PSScriptRoot: .claude/settings.json, .codex/config.toml,
    the two PreToolUse dispatch registries, their bundle copies, and config/harness-parity-matrix.json.
    No hook is loaded, no file is written, and no process is started. Covers AC-44, AC-45, AC-46, and AC-65.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
    $script:ClaudeBundle = 'extensions/drm-harness/resources/claude-customizations'
    $script:CodexBundle = 'extensions/drm-harness/resources/codex-and-agents-customizations'
    $script:ClaudeWriteMatcher = 'Write|Edit|MultiEdit|NotebookEdit|Bash'
    $script:CodexWriteMatcher = '^(Bash|shell_command|apply_patch|Edit|Write|mcp__.*)$'

    function Get-UxRegistrationText {
        # Read one committed file as text.
        param([Parameter(Mandatory)] [string] $RelativePath)
        return [string](Get-Content -Raw -LiteralPath (Join-Path $script:RepoRoot $RelativePath))
    }

    function Get-UxRegistrationJson {
        # Read one committed JSON file.
        param([Parameter(Mandatory)] [string] $RelativePath)
        return (Get-UxRegistrationText -RelativePath $RelativePath | ConvertFrom-Json)
    }

    function Get-UxRegistrationTomlTable {
        # Return the text of each [[hooks.<Event>]] table of a Codex config, up to the next [[hooks.<Other>]] table.
        param([Parameter(Mandatory)] [string] $Text, [Parameter(Mandatory)] [string] $HookEvent)
        $tables = [System.Collections.Generic.List[string]]::new()
        $current = $null
        foreach ($line in ($Text -split "`r?`n")) {
            if ($line -ceq "[[hooks.$HookEvent]]") {
                if ($null -ne $current) { $tables.Add($current) }
                $current = ''
                continue
            }
            if ($line -cmatch '^\[' -and $line -cne "[[hooks.$HookEvent.hooks]]") {
                if ($null -ne $current) { $tables.Add($current) }
                $current = $null
                continue
            }
            if ($null -ne $current) { $current += "$line`n" }
        }
        if ($null -ne $current) { $tables.Add($current) }
        return , $tables.ToArray()
    }

    function Get-UxRegistrationMatrixEntry {
        # Return the matrix entries with one name.
        param([Parameter(Mandatory)] [string] $Name)
        return @((Get-UxRegistrationJson -RelativePath 'config/harness-parity-matrix.json').features | Where-Object { $_.kind -ceq 'hook-registration' -and $_.name -ceq $Name })
    }
}

Describe 'UX hook registrations (issue #1327)' {
    It 'registers record-ux-approval under UserPromptExpansion with matcher ux-approve' {
        foreach ($path in '.claude/settings.json', "$($script:ClaudeBundle)/.claude/settings.json") {
            $groups = @((Get-UxRegistrationJson -RelativePath $path).hooks.UserPromptExpansion)

            $groups.Count | Should -Be 1 -Because "$path holds one UserPromptExpansion group"
            $groups[0].matcher | Should -BeExactly 'ux-approve'
            @($groups[0].hooks).Count | Should -Be 1
            $groups[0].hooks[0].type | Should -BeExactly 'command'
            $groups[0].hooks[0].command | Should -BeExactly 'pwsh -NoProfile -File .claude/hooks/record-ux-approval.ps1'
        }
    }

    It 'registers no UserPromptSubmit hook in the Claude settings' {
        foreach ($path in '.claude/settings.json', "$($script:ClaudeBundle)/.claude/settings.json") {
            $names = @((Get-UxRegistrationJson -RelativePath $path).hooks.PSObject.Properties.Name)

            ($names -ccontains 'UserPromptSubmit') | Should -BeFalse -Because "$path must not capture approvals on UserPromptSubmit"
        }
    }

    It 'registers record-ux-approval in a second Codex UserPromptSubmit table' {
        foreach ($path in '.codex/config.toml', "$($script:CodexBundle)/.codex/config.toml") {
            $tables = Get-UxRegistrationTomlTable -Text (Get-UxRegistrationText -RelativePath $path) -HookEvent 'UserPromptSubmit'

            $tables.Count | Should -Be 2 -Because "$path holds the epic table and the capture table"
            $tables[0].Contains('/.codex/hooks/authorize-root-epic-invocation.ps1"') | Should -BeTrue -Because 'the existing epic hook stays first'
            $tables[1].Contains("command = 'pwsh -NoProfile -File `"`$(git rev-parse --show-toplevel)/.codex/hooks/record-ux-approval.ps1`"'") | Should -BeTrue
            $tables[1].Contains("command_windows = 'pwsh -NoProfile -File `"`$(git rev-parse --show-toplevel)/.codex/hooks/record-ux-approval.ps1`"'") | Should -BeTrue
            ([regex]::Matches($tables[1], '(?m)^type = "command"$')).Count | Should -Be 1 -Because 'the capture table holds one hook'
        }
    }

    It 'equals its bundle copy: <File>' -ForEach @(
        @{ File = '.claude/settings.json'; Bundle = 'extensions/drm-harness/resources/claude-customizations' }
        @{ File = '.claude/hooks/pretooluse-dispatch.json'; Bundle = 'extensions/drm-harness/resources/claude-customizations' }
        @{ File = '.codex/config.toml'; Bundle = 'extensions/drm-harness/resources/codex-and-agents-customizations' }
        @{ File = '.codex/hooks/pretooluse-dispatch.json'; Bundle = 'extensions/drm-harness/resources/codex-and-agents-customizations' }
    ) {
        $source = (Get-FileHash -LiteralPath (Join-Path $script:RepoRoot $File) -Algorithm SHA256).Hash
        $copy = (Get-FileHash -LiteralPath (Join-Path $script:RepoRoot "$Bundle/$File") -Algorithm SHA256).Hash

        $copy | Should -BeExactly $source -Because "$Bundle/$File is a byte-identical copy"
    }

    It 'holds the matrix entry <Name>' -ForEach @(
        @{ Name = 'UserPromptExpansion/ux-approve/record-ux-approval'; Ecosystem = 'claude'; Group = 'hook:ux-approval-capture'; Source = '.claude/settings.json' }
        @{ Name = 'UserPromptSubmit//record-ux-approval'; Ecosystem = 'codex'; Group = 'hook:ux-approval-capture'; Source = '.codex/config.toml' }
        @{ Name = 'PreToolUse/Write|Edit|MultiEdit|NotebookEdit|Bash/enforce-ux-write-boundary'; Ecosystem = 'claude'; Group = 'hook:enforce-ux-write-boundary'; Source = '.claude/hooks/pretooluse-dispatch.json' }
        @{ Name = 'PreToolUse/^(Bash|shell_command|apply_patch|Edit|Write|mcp__.*)$/enforce-ux-write-boundary'; Ecosystem = 'codex'; Group = 'hook:enforce-ux-write-boundary'; Source = '.codex/hooks/pretooluse-dispatch.json' }
    ) {
        $entries = Get-UxRegistrationMatrixEntry -Name $Name

        $entries.Count | Should -Be 1 -Because "the matrix holds one entry named $Name"
        $entries[0].ecosystem | Should -BeExactly $Ecosystem
        $entries[0].parity_group | Should -BeExactly $Group
        $entries[0].source_path | Should -BeExactly $Source
        $entries[0].disposition | Should -BeExactly 'native'
    }

    It 'keeps one PreToolUse registration in <Runtime>' -ForEach @(
        @{ Runtime = 'Claude' }
        @{ Runtime = 'Codex' }
    ) {
        if ($Runtime -ceq 'Claude') {
            foreach ($path in '.claude/settings.json', "$($script:ClaudeBundle)/.claude/settings.json") {
                $groups = @((Get-UxRegistrationJson -RelativePath $path).hooks.PreToolUse)

                $groups.Count | Should -Be 1 -Because "$path registers the dispatcher only"
                @($groups[0].hooks).Count | Should -Be 1
                $groups[0].hooks[0].command | Should -BeExactly 'pwsh -NoProfile -File .claude/hooks/invoke-pretooluse-dispatch.ps1'
            }
        } else {
            foreach ($path in '.codex/config.toml', "$($script:CodexBundle)/.codex/config.toml") {
                $tables = Get-UxRegistrationTomlTable -Text (Get-UxRegistrationText -RelativePath $path) -HookEvent 'PreToolUse'

                $tables.Count | Should -Be 1 -Because "$path registers the dispatcher only"
                ([regex]::Matches($tables[0], '(?m)^type = "command"$')).Count | Should -Be 1
                $tables[0].Contains('/.codex/hooks/invoke-pretooluse-dispatch.ps1"') | Should -BeTrue
            }
        }
    }

    It 'registers the typed-invocation hook as the one hook of the Skill group' {
        foreach ($path in '.claude/hooks/pretooluse-dispatch.json', "$($script:ClaudeBundle)/.claude/hooks/pretooluse-dispatch.json") {
            $groups = @((Get-UxRegistrationJson -RelativePath $path).hooks.PreToolUse)
            $skill = @($groups | Where-Object { $_.matcher -ceq 'Skill' })

            $skill.Count | Should -Be 1 -Because "$path holds one group with matcher Skill"
            @($skill[0].hooks).Count | Should -Be 1
            $skill[0].hooks[0].command | Should -BeExactly 'pwsh -NoProfile -File .claude/hooks/enforce-ux-approve-typed-invocation.ps1'
            $groups[-1].matcher | Should -BeExactly 'Skill' -Because 'the Skill group is the last group'
            @($groups | Where-Object { @($_.hooks | Where-Object { $_.command -clike '*enforce-ux-approve-typed-invocation.ps1' }).Count -gt 0 }).Count | Should -Be 1 -Because 'no other group runs the hook'
        }
    }

    It 'admits Skill in the Claude dispatcher matcher' {
        foreach ($path in '.claude/settings.json', "$($script:ClaudeBundle)/.claude/settings.json") {
            $matcher = [string] (Get-UxRegistrationJson -RelativePath $path).hooks.PreToolUse[0].matcher

            (@($matcher -split '\|') -ccontains 'Skill') | Should -BeTrue -Because "the dispatcher matcher of $path is $matcher"
        }
    }

    It 'names the dispatcher matrix entry by the new matcher' {
        $matcher = [string] (Get-UxRegistrationJson -RelativePath '.claude/settings.json').hooks.PreToolUse[0].matcher
        $entries = @((Get-UxRegistrationJson -RelativePath 'config/harness-parity-matrix.json').features | Where-Object { $_.parity_group -ceq 'hook:invoke-pretooluse-dispatch' -and $_.ecosystem -ceq 'claude' })

        $entries.Count | Should -Be 1
        $entries[0].name | Should -BeExactly "PreToolUse/$matcher/invoke-pretooluse-dispatch"
        $entries[0].id | Should -BeExactly "claude:hook-registration:PreToolUse/$([uri]::EscapeDataString($matcher))/invoke-pretooluse-dispatch"
    }

    It 'registers enforce-ux-write-boundary <Position> in the <Runtime> group' -ForEach @(
        @{ Runtime = 'Claude'; Position = 'directly before the agent write-scope hook'; Registry = '.claude/hooks/pretooluse-dispatch.json'; Bundle = 'extensions/drm-harness/resources/claude-customizations' }
        @{ Runtime = 'Codex'; Position = 'last'; Registry = '.codex/hooks/pretooluse-dispatch.json'; Bundle = 'extensions/drm-harness/resources/codex-and-agents-customizations' }
    ) {
        $matcher = if ($Runtime -ceq 'Claude') { $script:ClaudeWriteMatcher } else { $script:CodexWriteMatcher }
        foreach ($path in $Registry, "$Bundle/$Registry") {
            $groups = @((Get-UxRegistrationJson -RelativePath $path).hooks.PreToolUse)
            $group = @($groups | Where-Object { $_.matcher -ceq $matcher })
            $holding = @($groups | Where-Object { @($_.hooks | Where-Object { $_.command -cmatch 'enforce-ux-write-boundary\.ps1"?$' }).Count -gt 0 })

            $group.Count | Should -Be 1 -Because "$path holds one group with matcher $matcher"
            $holding.Count | Should -Be 1 -Because 'one group runs the boundary hook'
            $holding[0].matcher | Should -BeExactly $matcher
            if ($Runtime -ceq 'Claude') {
                $group[0].hooks[-2].command | Should -Match 'enforce-ux-write-boundary\.ps1"?$' -Because 'the boundary hook is directly before the last hook'
                $group[0].hooks[-1].command | Should -Match 'enforce-ux-agent-write-scope\.ps1"?$' -Because 'the agent write-scope hook of issue #1328 is the last hook of the group'
            } else {
                $group[0].hooks[-1].command | Should -Match 'enforce-ux-write-boundary\.ps1"?$' -Because 'the boundary hook is the last hook of the group'
                $group[0].hooks[-1].timeout | Should -Be 30
                $group[0].hooks[-1].command_windows | Should -BeExactly $group[0].hooks[-1].command
            }
        }
    }

    It 'ships no Codex copy of the typed-invocation hook' {
        foreach ($folder in '.codex/hooks', "$($script:CodexBundle)/.codex/hooks") {
            Test-Path -LiteralPath (Join-Path $script:RepoRoot "$folder/enforce-ux-approve-typed-invocation.ps1") | Should -BeFalse -Because "$folder holds no typed-invocation hook"
        }
        foreach ($path in '.codex/hooks/pretooluse-dispatch.json', "$($script:CodexBundle)/.codex/hooks/pretooluse-dispatch.json", '.codex/config.toml') {
            (Get-UxRegistrationText -RelativePath $path).Contains('enforce-ux-approve-typed-invocation') | Should -BeFalse -Because "$path registers no typed-invocation hook"
        }
    }

    It 'records the typed-invocation hook as Claude only with a NOT-APPLICABLE gap' {
        $entries = Get-UxRegistrationMatrixEntry -Name 'PreToolUse/Skill/enforce-ux-approve-typed-invocation'
        $group = @((Get-UxRegistrationJson -RelativePath 'config/harness-parity-matrix.json').features | Where-Object { $_.parity_group -ceq 'hook:enforce-ux-approve-typed-invocation' })

        $entries.Count | Should -Be 1
        $entries[0].ecosystem | Should -BeExactly 'claude'
        $entries[0].source_path | Should -BeExactly '.claude/hooks/pretooluse-dispatch.json'
        $group.Count | Should -Be 1 -Because 'the group has a single member'
        ([string] $entries[0].notes).StartsWith('GAP:NOT-APPLICABLE: ', [System.StringComparison]::Ordinal) | Should -BeTrue -Because "the notes are: $($entries[0].notes)"
        ([string] $entries[0].notes).Length | Should -BeGreaterThan 40 -Because 'the notes state the reason'
    }

    It 'sets the Codex dispatcher timeout to the registry sum' {
        foreach ($bundle in '', "$($script:CodexBundle)/") {
            $sum = 0
            foreach ($group in @((Get-UxRegistrationJson -RelativePath "$bundle.codex/hooks/pretooluse-dispatch.json").hooks.PreToolUse)) { foreach ($hook in @($group.hooks)) { $sum += [int] $hook.timeout } }
            $tables = Get-UxRegistrationTomlTable -Text (Get-UxRegistrationText -RelativePath "$bundle.codex/config.toml") -HookEvent 'PreToolUse'

            $sum | Should -Be 750
            ([regex]::Match($tables[0], '(?m)^timeout = (\d+)$')).Groups[1].Value | Should -BeExactly ([string] $sum)
        }
    }
}
