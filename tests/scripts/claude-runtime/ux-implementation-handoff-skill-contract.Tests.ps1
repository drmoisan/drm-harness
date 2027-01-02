#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Contract tests of the skill ux-implementation-handoff (issue #1330).

.DESCRIPTION
    Covers the source, the Claude copy, and both bundle copies of the skill. A section is taken by its
    heading, and its whitespace is collapsed, so that a reflow breaks no assertion and a token under
    another heading fails. The uncovered write paths are compared with the list of ux-orchestrate.
    The last group covers the two items of this issue in the four copies of the execution-environment brief.
    No test creates a file.
#>

BeforeDiscovery {
    $bundle = 'extensions/drm-harness/resources'
    $script:AgentsCopy = @(
        @{ Case = 'source'; Root = '.agents/skills' }
        @{ Case = 'Codex bundle'; Root = "$bundle/codex-and-agents-customizations/.agents/skills" }
    )
    $script:ClaudeCopy = @(
        @{ Case = 'generated copy'; Root = '.claude/skills' }
        @{ Case = 'Claude bundle'; Root = "$bundle/claude-customizations/.claude/skills" }
    )
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
    Import-Module (Join-Path $script:RepoRoot 'scripts/harness/HarnessSkillContract.psm1') -Force
    $script:AgentsWriter = '.codex/lib/ux-workflow/Invoke-UxImplementationHandoff.ps1'
    $script:ClaudeWriter = '.claude/lib/ux-workflow/Invoke-UxImplementationHandoff.ps1'
    $script:ProcedureToken = [string[]]@(
        'mcp__drm-harness__potential_to_issue', 'full-feature', 'mcp__drm-harness__new_active_feature_folder', 'prd-feature', '/orchestrate', '/epic-plan'
    )

    function Get-RepositoryText {
        <# .SYNOPSIS Return the text of a repository file. #>
        param([string] $Path)
        return [System.IO.File]::ReadAllText((Join-Path $script:RepoRoot $Path))
    }
    function Get-SectionLine {
        <# .SYNOPSIS Return the lines below a level-2 heading up to the next level-2 heading. #>
        param([string] $Path, [string] $Heading)
        $inside = $false
        foreach ($text in ((Get-RepositoryText -Path $Path) -split "`r?`n")) {
            if ($text.StartsWith('## ', [System.StringComparison]::Ordinal)) { $inside = $text -ceq $Heading; continue }
            if ($inside) { $text }
        }
    }
    function Get-SectionText {
        <# .SYNOPSIS Return a level-2 section as one text with collapsed whitespace. #>
        param([string] $Path, [string] $Heading)
        return (@(Get-SectionLine -Path $Path -Heading $Heading) -join ' ') -replace '\s+', ' '
    }
    function Get-UncoveredPath {
        <# .SYNOPSIS Return the nested items of the list item Uncovered paths, in order. #>
        param([string] $Path, [string] $Heading)
        $inside = $false
        foreach ($text in @(Get-SectionLine -Path $Path -Heading $Heading)) {
            if ($text.StartsWith('- ', [System.StringComparison]::Ordinal)) { $inside = $text.StartsWith('- Uncovered paths:', [System.StringComparison]::Ordinal); continue }
            if ($inside -and $text.StartsWith('  - ', [System.StringComparison]::Ordinal)) { $text.Substring(4) }
        }
    }
    function Assert-Procedure {
        <# .SYNOPSIS Assert that the procedure tokens occur in After Success in the required order. #>
        param([string] $Path)
        $section = Get-SectionText -Path $Path -Heading '## After Success'
        $position = @($script:ProcedureToken | ForEach-Object { $section.IndexOf($_, [System.StringComparison]::Ordinal) })
        $position | Should -Not -Contain -1 -Because "After Success of $Path names each step"
        ($position -join ' ') | Should -BeExactly (@($position | Sort-Object) -join ' ') -Because "After Success of $Path names the steps in order"
    }
}

AfterAll {
    Remove-Module -Name HarnessSkillContract -ErrorAction SilentlyContinue
}

Describe 'ux-implementation-handoff for Codex and the shared layer' {
    It '<Case> names the Codex writer path only' -ForEach $script:AgentsCopy {
        $text = Get-RepositoryText -Path "$Root/ux-implementation-handoff/SKILL.md"

        $text.Contains($script:AgentsWriter) | Should -BeTrue
        $text.Contains('.claude/') | Should -BeFalse -Because 'a Codex-only installation has no .claude folder'
    }

    It '<Case> names the post-success procedure in order' -ForEach $script:AgentsCopy {
        Assert-Procedure -Path "$Root/ux-implementation-handoff/SKILL.md"
    }

    It '<Case> enforcement boundary names each uncovered path' -ForEach $script:AgentsCopy {
        $expected = @(Get-UncoveredPath -Path "$Root/ux-orchestrate/SKILL.md" -Heading '## Enforcement Boundaries')
        $path = "$Root/ux-implementation-handoff/SKILL.md"

        $expected.Count | Should -Be 3 -Because 'ux-orchestrate lists three classes of uncovered paths'
        @(Get-UncoveredPath -Path $path -Heading '## Enforcement Boundary') | Should -BeExactly $expected
        (Get-SectionText -Path $path -Heading '## Enforcement Boundary').Contains('docs/ux-gated-workflow.md') | Should -BeTrue
    }

    It 'standard reference has no skill contract violation' {
        $content = Get-RepositoryText -Path '.agents/skills/ux-implementation-handoff/references/standard.md'

        @(Get-HarnessSkillContractViolation -Name 'ux-implementation-handoff' -Content $content | ForEach-Object Message) | Should -BeNullOrEmpty
    }
}

Describe 'ux-implementation-handoff for Claude' {
    It '<Case> names the Claude writer path only' -ForEach $script:ClaudeCopy {
        $text = Get-RepositoryText -Path "$Root/ux-implementation-handoff/SKILL.md"

        $text.Contains($script:ClaudeWriter) | Should -BeTrue
        $text.Contains('.codex/lib/ux-workflow/') | Should -BeFalse
    }

    It '<Case> names the post-success procedure in order' -ForEach $script:ClaudeCopy {
        Assert-Procedure -Path "$Root/ux-implementation-handoff/SKILL.md"
    }

    It '<Case> enforcement boundary names each uncovered path' -ForEach $script:ClaudeCopy {
        $expected = @(Get-UncoveredPath -Path "$Root/ux-orchestrate/SKILL.md" -Heading '## Enforcement Boundaries')

        $expected.Count | Should -Be 3
        @(Get-UncoveredPath -Path "$Root/ux-implementation-handoff/SKILL.md" -Heading '## Enforcement Boundary') | Should -BeExactly $expected
    }
}

Describe 'ux-implementation-handoff in the parity matrix' {
    It 'parity matrix holds the <Id> entry' -ForEach @(
        @{ Id = 'claude:skill:ux-implementation-handoff'; Disposition = 'generated'; Generator = 'harness-generation/skills'; Previous = 'claude:skill:ux-design'; Next = 'claude:skill:ux-orchestrate' }
        @{ Id = 'codex:skill:ux-implementation-handoff'; Disposition = 'shared'; Generator = $null; Previous = 'codex:skill:ux-design'; Next = 'codex:skill:ux-orchestrate' }
    ) {
        $feature = @((Get-RepositoryText -Path 'config/harness-parity-matrix.json' | ConvertFrom-Json -AsHashtable)['features'])
        $position = [array]::IndexOf([string[]]@($feature | ForEach-Object { $_['id'] }), $Id)

        $position | Should -BeGreaterThan 0 -Because "the matrix holds $Id"
        $feature[$position]['disposition'] | Should -BeExactly $Disposition
        $feature[$position]['owner_child'] | Should -Be 3
        $feature[$position]['generator'] | Should -BeExactly $Generator
        $feature[$position]['consumers'].Count | Should -Be 3
        $feature[$position - 1]['id'] | Should -BeExactly $Previous
        $feature[$position + 1]['id'] | Should -BeExactly $Next
    }
}

Describe 'execution-environment brief' {
    It 'brief copy <Case> names both pinning tests' -ForEach @($script:AgentsCopy + $script:ClaudeCopy) {
        $section = Get-SectionText -Path "$Root/execution-environment/SKILL.md" -Heading '## Contract Tests That Pin Mirrored Files'

        foreach ($path in 'tests/scripts/claude-lib/ux-workflow/UxImplementationHandoff.Parity.Tests.ps1', 'extensions/drm-harness/test/lib/push-down/codex-only-ux-install.test.ts') {
            $section.Contains("``$path``", [System.StringComparison]::Ordinal) | Should -BeTrue -Because "the brief names $path"
            Test-Path -LiteralPath (Join-Path $script:RepoRoot $path) -PathType Leaf | Should -BeTrue
        }
    }

    It 'brief copy <Case> states the relative-name rule of the agent write scope' -ForEach @($script:AgentsCopy + $script:ClaudeCopy) {
        $item = @(Get-SectionLine -Path "$Root/execution-environment/SKILL.md" -Heading '## Hook Execution Context' | Where-Object { $_.StartsWith('- UX agent write scope (#1328):', [System.StringComparison]::Ordinal) })

        $item.Count | Should -Be 1
        $item[0].Contains('also as a relative name', [System.StringComparison]::Ordinal) | Should -BeTrue
    }
}
