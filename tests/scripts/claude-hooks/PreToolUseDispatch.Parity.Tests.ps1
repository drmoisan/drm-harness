#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Registration shape and stdin reader parity of the PreToolUse dispatchers (issues #1159 and #1187).

.DESCRIPTION
    Every set is derived from .claude/settings.json, .codex/config.toml and the two registries
    .claude/hooks/pretooluse-dispatch.json and .codex/hooks/pretooluse-dispatch.json, so no hook
    list, hook name set or per-tool count is frozen here.

    The registration rows assert one PreToolUse registration per runtime (the dispatcher), a
    dispatcher matcher that admits every tool name a registry group admits, the Codex timeout
    equal to the registry timeout sum, existing hook files, the settings shape of every group and
    the shipped isolation value.

    The reader row compares the bodies of the Claude and Codex stdin readers. The process-level
    parity and module-loading blocks are in PreToolUseDispatch.Parity.Integration.Tests.ps1, which CI
    runs in the integration lane (issue #1307). This file starts no process and writes no file.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
}

Describe 'PreToolUse dispatcher registration shape (issue #1159)' {
    BeforeAll {
        $script:Settings = Get-Content -LiteralPath (Join-Path $script:RepoRoot '.claude/settings.json') -Raw | ConvertFrom-Json
        $script:ConfigLines = @(Get-Content -LiteralPath (Join-Path $script:RepoRoot '.codex/config.toml'))
        $script:Registries = @{
            claude = Get-Content -LiteralPath (Join-Path $script:RepoRoot '.claude/hooks/pretooluse-dispatch.json') -Raw | ConvertFrom-Json
            codex  = Get-Content -LiteralPath (Join-Path $script:RepoRoot '.codex/hooks/pretooluse-dispatch.json') -Raw | ConvertFrom-Json
        }
        $sectionLines = [System.Collections.Generic.List[string]]::new()
        $inSection = $false
        foreach ($line in $script:ConfigLines) {
            if ($line -match '^\[\[hooks\.(?<table>[A-Za-z.]+)\]\]$') { $inSection = $Matches['table'] -like 'PreToolUse*' }
            if ($inSection) { $sectionLines.Add($line) }
        }
        $script:CodexSection = $sectionLines.ToArray()

        function Get-ParityGroupToolName {
            # Expands a registry group matcher into concrete tool names ('.*' becomes a sample suffix).
            param([string] $Matcher)
            $body = $Matcher -replace '^\^\(?', '' -replace '\)?\$$', ''
            return @($body -split '\|' | ForEach-Object { $_.Trim().Replace('.*', 'sample') } | Where-Object { $_ })
        }
    }

    It 'registers exactly one PreToolUse entry, the dispatcher, in .claude/settings.json' {
        $entries = @($script:Settings.hooks.PreToolUse)
        $entries.Count | Should -Be 1
        @($entries[0].hooks).Count | Should -Be 1
        [string]$entries[0].hooks[0].command | Should -BeLike '*.claude/hooks/invoke-pretooluse-dispatch.ps1*'
    }

    It 'registers exactly one PreToolUse table, the dispatcher, in .codex/config.toml' {
        @($script:CodexSection | Where-Object { $_ -match '^\[\[hooks\.PreToolUse\]\]$' }).Count | Should -Be 1
        $commands = @($script:CodexSection | Where-Object { $_ -match '^command\s*=' })
        $commands.Count | Should -Be 1
        $commands[0] | Should -BeLike '*.codex/hooks/invoke-pretooluse-dispatch.ps1*'
    }

    It 'admits every Claude registry tool name with the dispatcher matcher' {
        $matcher = [string]@($script:Settings.hooks.PreToolUse)[0].matcher
        $names = @($script:Registries.claude.hooks.PreToolUse | ForEach-Object { Get-ParityGroupToolName -Matcher ([string]$_.matcher) } | Sort-Object -Unique)
        $names.Count | Should -BeGreaterThan 0
        foreach ($name in $names) { [regex]::IsMatch($name, $matcher) | Should -BeTrue -Because "the dispatcher matcher must admit $name" }
    }

    It 'admits every Codex registry tool name with the dispatcher matcher' {
        $line = @($script:CodexSection | Where-Object { $_ -match '^matcher\s*=' })[0]
        $matcher = [regex]::Match($line, '^matcher\s*=\s*"(?<m>.+)"\s*$').Groups['m'].Value
        $names = @($script:Registries.codex.hooks.PreToolUse | ForEach-Object { Get-ParityGroupToolName -Matcher ([string]$_.matcher) } | Sort-Object -Unique)
        $names.Count | Should -BeGreaterThan 0
        foreach ($name in $names) { [regex]::IsMatch($name, $matcher) | Should -BeTrue -Because "the dispatcher matcher must admit $name" }
    }

    It 'sets the Codex dispatcher timeout to the registry timeout sum' {
        $sum = 0
        foreach ($group in @($script:Registries.codex.hooks.PreToolUse)) { foreach ($hook in @($group.hooks)) { $sum += [int]$hook.timeout } }
        $timeouts = @($script:CodexSection | Where-Object { $_ -match '^timeout\s*=' } | ForEach-Object { [int]($_ -replace '^timeout\s*=\s*', '') })
        $timeouts | Should -Be @($sum)
    }

    It 'resolves every <Runtime> registry hook to an existing file in the settings shape' -ForEach @(@{ Runtime = 'claude' }, @{ Runtime = 'codex' }) {
        $groups = @($script:Registries[$Runtime].hooks.PreToolUse)
        $groups.Count | Should -BeGreaterThan 0
        foreach ($group in $groups) {
            $group.matcher | Should -BeOfType [string]
            @($group.hooks).Count | Should -BeGreaterThan 0
            foreach ($hook in @($group.hooks)) {
                $hook.type | Should -Be 'command'
                $leaf = [regex]::Match([string]$hook.command, "\.$Runtime/hooks/(?<leaf>[A-Za-z0-9.-]+\.ps1)").Groups['leaf'].Value
                $leaf | Should -Not -BeNullOrEmpty -Because "$($hook.command) must name a $Runtime hook script"
                Test-Path -LiteralPath (Join-Path $script:RepoRoot ".$Runtime/hooks/$leaf") -PathType Leaf | Should -BeTrue -Because "$leaf is registered"
            }
        }
    }

    It 'ships both registries with isolation set to in-process' {
        $script:Registries.claude.isolation | Should -Be 'in-process'
        $script:Registries.codex.isolation | Should -Be 'in-process'
    }
}

Describe 'PreToolUse dispatcher stdin reader parity (issue #1187)' {
    It 'defines the Claude and Codex stdin readers with equal bodies apart from the name' {
        # Arrange: the two reader definitions, parsed from the two dispatchers only.
        $readers = @(
            @{ Path = Join-Path $script:RepoRoot '.claude/hooks/invoke-pretooluse-dispatch.ps1'; Name = 'Read-PreToolUseDispatchStandardInput' }
            @{ Path = Join-Path $script:RepoRoot '.codex/hooks/invoke-pretooluse-dispatch.ps1'; Name = 'Read-CodexPreToolUseDispatchStandardInput' }
        )

        # Act
        $bodies = foreach ($reader in $readers) {
            $tokens = $null; $parseErrors = $null
            $ast = [System.Management.Automation.Language.Parser]::ParseFile($reader.Path, [ref] $tokens, [ref] $parseErrors)
            $readerName = $reader.Name
            $definition = $ast.Find({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -ceq $readerName }, $true)
            $definition | Should -Not -BeNullOrEmpty -Because "$($reader.Path) must define $readerName"
            $definition.Body.Extent.Text
        }

        # Assert: ordinal equality of the two function bodies.
        @($bodies).Count | Should -Be 2
        [string]::Equals([string] $bodies[0], [string] $bodies[1], [System.StringComparison]::Ordinal) | Should -BeTrue -Because 'the Codex reader duplicates the Claude reader body exactly'
    }
}
