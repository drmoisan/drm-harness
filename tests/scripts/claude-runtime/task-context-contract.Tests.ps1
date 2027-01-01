#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    The instruction text of the task context block and rule G15 (issue #1336).

.DESCRIPTION
    Each row reads one file in place, collapses whitespace runs, and requires the given sentences.
    The suite writes nothing.
#>

Set-StrictMode -Version Latest

BeforeDiscovery {
    $resources = 'extensions/drm-harness/resources'
    $contractCopy = @(
        @{ Copy = 'CLAUDE'; Path = '.claude/skills/atomic-plan-contract/SKILL.md' }
        @{ Copy = 'AGENTS'; Path = '.agents/skills/atomic-plan-contract/SKILL.md' }
        @{ Copy = 'CLAUDE-BUNDLE'; Path = "$resources/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md" }
        @{ Copy = 'AGENTS-BUNDLE'; Path = "$resources/codex-and-agents-customizations/.agents/skills/atomic-plan-contract/SKILL.md" }
    )
    $check = [ordered]@{
        'TCC-BLOCK-FORM'        = 'the line `  - Context:`, then one to six rows indented four spaces, each ``- <kind>: `<path>` | `<symbol>` ``. `Edit` (at least one)'
        'TCC-TEST-ROW-REQUIRED' = '`Test` (required) names the test that proves the task'
        'TCC-TASK-LINE'         = 'The task line keeps the primary path, the behavior, and the acceptance condition'
        'TCC-START-FROM-BLOCK'  = 'The executor starts from the block and searches only when an entry does not resolve'
        'TCC-MATCH-LANGUAGE'    = 'A `Match` row in another language adds that language to the executor''s required PASS/FAIL lines'
        'TCC-LIMITS'            = 'it cannot detect a wrong symbol, an incomplete list, a missing `Test` row, or a code task whose task line names no code path'
        'TCC-TRIVIAL-DEFECT'    = 'a G15 context-block finding;'
    }
    $script:ContractRow = @(foreach ($entry in $check.GetEnumerator()) {
            foreach ($copy in $contractCopy) { @{ Id = $entry.Key; Copy = $copy.Copy; Path = $copy.Path; Required = $entry.Value } }
        })
}

Describe 'task context block instruction text (issue #1336)' {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path

        # Collapse whitespace runs so that a line wrap does not change the comparison.
        function Get-CollapsedText {
            param([Parameter(Mandatory)][AllowEmptyString()][string] $Text)
            return ($Text -replace '\s+', ' ')
        }
    }

    It '<Id>-<Copy> states the sentence' -ForEach $script:ContractRow {
        $text = Get-CollapsedText -Text (Get-Content -LiteralPath (Join-Path $script:RepoRoot $Path) -Raw)
        $text.Contains((Get-CollapsedText -Text $Required)) | Should -BeTrue -Because "$Path must state '$Required'"
    }
}
