#Requires -Version 7.0

<#
.SYNOPSIS
    Wording guard for the non-blocking invalid-ledger-line warning (issue #1291).

.DESCRIPTION
    The owner-directives skill, the orchestrator-state rule, and the execution-environment brief state
    how the stop hook treats a ledger line that fails the entry rules. These tests read every tracked
    copy by section, collapse whitespace so a reflow cannot break an assertion, and compare ordinal
    text. They read committed text only.
#>

BeforeDiscovery {
    $claudeBundle = 'extensions/drm-harness/resources/claude-customizations/'
    $codexBundle = 'extensions/drm-harness/resources/codex-and-agents-customizations/'
    $skillCopy = @('.agents/', '.claude/', "$claudeBundle.claude/", "$codexBundle.agents/")
    $script:DirectiveCopy = @($skillCopy | ForEach-Object { @{ Copy = "${_}skills/owner-directives/SKILL.md" } })
    $script:BriefCopy = @($skillCopy | ForEach-Object { @{ Copy = "${_}skills/execution-environment/SKILL.md" } })
    $script:RuleCopy = @('scripts/harness-generation/sources/rules/', '.claude/rules/', "$claudeBundle.claude/rules/") | ForEach-Object { @{ Copy = "${_}orchestrator-state.md" } }
    $script:AllCopy = $script:DirectiveCopy + $script:BriefCopy + $script:RuleCopy
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path

    function Get-LedgerWordingText {
        param([string] $Copy)
        return [System.IO.File]::ReadAllText((Join-Path $script:RepoRoot $Copy), [System.Text.Encoding]::UTF8).Replace("`r`n", "`n")
    }

    # The collapsed text of the first level-2 section with a heading, up to the next level-2 heading.
    function Get-LedgerWordingSection {
        param([string] $Copy, [string] $Heading)
        $match = [regex]::Match((Get-LedgerWordingText -Copy $Copy), '(?ms)^## ' + [regex]::Escape($Heading) + '\n(.*?)(?=^## |\z)')
        $match.Success | Should -BeTrue -Because "$Copy holds the section $Heading"
        return ($match.Groups[1].Value -replace '\s+', ' ')
    }

    # The collapsed text of the one bullet of a section that starts with a label.
    function Get-LedgerWordingBullet {
        param([string] $Copy, [string] $Heading, [string] $Label)
        $section = [regex]::Match((Get-LedgerWordingText -Copy $Copy), '(?ms)^## ' + [regex]::Escape($Heading) + '\n(.*?)(?=^## |\z)').Groups[1].Value
        $bullets = [regex]::Matches($section, '(?ms)^- ' + [regex]::Escape($Label) + '.*?(?=^- |^\n|^#|^<!--|\z)')
        $bullets.Count | Should -Be 1 -Because "$Copy holds one bullet $Label"
        return ($bullets[0].Value -replace '\s+', ' ')
    }

    function Assert-LedgerWording {
        param([string] $Text, [string[]] $Statement)
        foreach ($item in $Statement) { $Text.Contains($item, [System.StringComparison]::Ordinal) | Should -BeTrue -Because "the text states: $item" }
    }
}

Describe 'owner-directives skill (issue #1291)' {
    It 'states the non-blocking warning and the recovery procedure in Coordinator Ledger of <Copy>' -ForEach $script:DirectiveCopy {
        Assert-LedgerWording -Text (Get-LedgerWordingSection -Copy $Copy -Heading 'Coordinator Ledger') -Statement @(
            'A line that fails B2-B8 or is not a JSON object is never selected and does not block the stop hook'
            'the non-blocking warning `OWNER_DIRECTIVE_LEDGER_INVALID:`'
            'append a corrected entry with the `Write` tool as a new line with a new `id`'
        )
    }

    It 'states the stderr warning in Claude Pass-Down Hook of <Copy>' -ForEach $script:DirectiveCopy {
        Assert-LedgerWording -Text (Get-LedgerWordingSection -Copy $Copy -Heading 'Claude Pass-Down Hook') -Statement @(
            'It reports invalid ledger lines as the stderr warning `OWNER_DIRECTIVE_LEDGER_INVALID:`, which does not block the stop.'
        )
    }
}

Describe 'orchestrator-state rule (issue #1291)' {
    It 'states the non-blocking warning in the scope section of <Copy>' -ForEach $script:RuleCopy {
        Assert-LedgerWording -Text (Get-LedgerWordingSection -Copy $Copy -Heading 'Owner-Directive Scope and Backward Compatibility') -Statement @(
            'reports two results, of which only the first blocks:'
            'It writes the non-blocking stderr warning `OWNER_DIRECTIVE_LEDGER_INVALID: <details>` when a ledger line fails B2-B8 or is not a JSON object'
            'Such a line is never selected'
        )
    }

    It 'states the non-blocking warning in the Enforcement bullet of <Copy>' -ForEach $script:RuleCopy {
        Assert-LedgerWording -Text (Get-LedgerWordingBullet -Copy $Copy -Heading 'Enforcement' -Label 'Owner-directive pass-down (issue #1157)') -Statement @(
            'blocks with `OWNER_DIRECTIVE_RELAY_MISSING`; `OWNER_DIRECTIVE_LEDGER_INVALID` is a non-blocking warning on stderr.'
        )
    }
}

Describe 'execution-environment brief (issue #1291)' {
    It 'states the non-blocking warning in the pass-down bullet of <Copy>' -ForEach $script:BriefCopy {
        Assert-LedgerWording -Text (Get-LedgerWordingBullet -Copy $Copy -Heading 'Hook Execution Context' -Label 'Owner-directive pass-down (#1157)') -Statement @(
            'writes an invalid ledger line as the non-blocking stderr warning `OWNER_DIRECTIVE_LEDGER_INVALID:`'
        )
    }
}

Describe 'removed block statement (issue #1291)' {
    It 'holds no statement of the removed block in <Copy>' -ForEach $script:AllCopy {
        $text = (Get-LedgerWordingText -Copy $Copy) -replace '\s+', ' '
        $text.Contains('OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_LEDGER_INVALID', [System.StringComparison]::Ordinal) | Should -BeFalse
        $text.Contains('(and `OWNER_DIRECTIVE_LEDGER_INVALID`)', [System.StringComparison]::Ordinal) | Should -BeFalse
    }
}
