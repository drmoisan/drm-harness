Set-StrictMode -Version Latest

# Contract guard for issue #1364: coverage of a scoped Pester run is on request, so the three steps that need coverage
# of a selection name the switch, and no other scoped step does. Files are read in place; the suite writes nothing.

BeforeDiscovery {
    $script:SkillRoot = @(
        @{ Root = '.agents' }
        @{ Root = '.claude' }
        @{ Root = 'extensions/drm-harness/resources/claude-customizations/.claude' }
        @{ Root = 'extensions/drm-harness/resources/codex-and-agents-customizations/.agents' }
    )
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../../..')).Path

    # Returns a skill text with every run of white space collapsed.
    $script:ReadSkill = {
        param([string] $Root, [string] $Skill)
        (Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $script:RepoRoot "$Root/skills/$Skill/SKILL.md")) -replace '\s+', ' '
    }
}

Describe 'Scoped Pester coverage wording (issue #1364)' {
    Context 'under <Root>' -ForEach $script:SkillRoot {
        It 'SW01-DEFINITION defines the switch, the steps that use it, and the deletion of earlier coverage files' {
            $text = & $script:ReadSkill $Root 'test-execution-policy'
            $start = $text.IndexOf('### Scoped Pester runs')
            $section = $text.Substring($start, $text.IndexOf('### Run-scope record') - $start)
            foreach ($token in @(
                    'In coverage mode, `-Coverage` follows the last path'
                    'Only a remediation gate, the T6 selection run of the final QA loop, and a reviewer''s re-run'
                    'every other scoped run measures no coverage'
                    'Every scoped run first deletes the merged coverage files'
                )) {
                $section | Should -BeLike "*$([WildcardPattern]::Escape($token))*"
            }
        }

        It 'SW02-REMEDIATION-GATE names the switch in the test step of the remediation gate' {
            & $script:ReadSkill $Root 'powershell-qa-gate' | Should -Match 'In a remediation gate, [^;]*coverage mode [^;]*`-TestPath` and, after the last path, `-Coverage` for the launcher `pester` suite'
        }

        It 'SW03-REVIEWER-RERUN names the switch in the re-run of missing or stale coverage' {
            & $script:ReadSkill $Root 'feature-review-workflow' | Should -Match 'absent or stale for a changed language, [^.]*R4 re-audit, [^.]*`-TestPath` and, after the last path, `-Coverage` for Pester'
        }

        It 'SW04-NO-OTHER-STEP names the switch in no other skill, and states that task checks and phase gates measure no coverage' {
            $skillFolder = Join-Path $script:RepoRoot "$Root/skills"
            $named = @(Get-ChildItem -LiteralPath $skillFolder -Filter '*.md' -Recurse -File |
                    Where-Object { (Get-Content -Raw -Encoding utf8 -LiteralPath $_.FullName) -cmatch '`-Coverage`' } |
                        ForEach-Object { Split-Path -Leaf (Split-Path -Parent $_.FullName) } | Sort-Object)
            $named -join ',' | Should -BeExactly 'feature-review-workflow,powershell-qa-gate,test-execution-policy'

            $contract = & $script:ReadSkill $Root 'atomic-plan-contract'
            $contract | Should -Match 'measures no coverage'
            $contract | Should -Match 'phase gate measures no coverage'
        }
    }

    It 'SW05-COPIES-IDENTICAL keeps the <Skill> bundle copy of <Source> byte-identical' -ForEach @(
        foreach ($skill in 'test-execution-policy', 'powershell-qa-gate', 'feature-review-workflow') {
            @{ Skill = $skill; Source = '.agents'; Bundle = 'codex-and-agents-customizations' }
            @{ Skill = $skill; Source = '.claude'; Bundle = 'claude-customizations' }
        }
    ) {
        $sourcePath = Join-Path $script:RepoRoot "$Source/skills/$Skill/SKILL.md"
        $bundlePath = Join-Path $script:RepoRoot "extensions/drm-harness/resources/$Bundle/$Source/skills/$Skill/SKILL.md"
        (Get-FileHash -LiteralPath $bundlePath).Hash | Should -BeExactly (Get-FileHash -LiteralPath $sourcePath).Hash
    }
}
