#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Text contract tests of the UX review corrections (issue #1386, AC-5 to AC-8).

.DESCRIPTION
    Each test takes one statement and one file, collapses whitespace, and removes backticks, so that a
    reflow breaks no assertion. Every repository copy and bundle copy is a row. No test creates a file.
#>

BeforeDiscovery {
    $script:ClaudeBundle = 'extensions/drm-harness/resources/claude-customizations'
    $script:CodexBundle = 'extensions/drm-harness/resources/codex-and-agents-customizations'

    function Join-FixtureRow {
        <# .SYNOPSIS Return one row for each pair of a path and a statement. #>
        param([string[]] $Path, [hashtable[]] $Statement)
        foreach ($file in $Path) { foreach ($row in $Statement) { $row + @{ Path = $file } } }
    }
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path

    function Get-FixturePlainText {
        <# .SYNOPSIS Return a repository text, or its lines below one level-2 heading, as one line without backticks. #>
        param([string] $Path, [string] $Heading)
        $line = [System.IO.File]::ReadAllLines((Join-Path $script:RepoRoot $Path))
        if ($Heading) {
            $inside = $false
            $line = @(foreach ($text in $line) {
                    if ($text.StartsWith('## ', [System.StringComparison]::Ordinal)) { $inside = $text -ceq $Heading; continue }
                    if ($inside) { $text }
                })
        }
        return ($line -join ' ').Replace('`', '') -replace '\s+', ' '
    }

    function Get-FixtureHelpText {
        <# .SYNOPSIS Return the first comment block of a script as one line without backticks. #>
        param([string] $Path)
        return [regex]::Match((Get-FixturePlainText -Path $Path), '<#.*?#>').Value
    }
}

Describe 'UX review corrections: help blocks of the write boundary' {
    BeforeDiscovery {
        $exception = @(
            @{ Item = 'the end of the refusal at four approved gates'; Text = 'is denied while a run is active, until G1, G2, G3, and G4 each have the recorded status approved.' }
            @{ Item = 'the source of the scope change'; Text = 'Issue #1386 introduced this exception to AC-36 of issue #1327.' }
            @{ Item = 'the exception in the uncovered classes'; Text = 'On a modelled write command such an operand is denied while a run is active, until all four gates are approved (issue #1386).' }
        )
        $policyItem = $exception + @(
            @{ Item = 'the store rule'; Text = 'The receipt store stays denied in every state.' }
            @{ Item = 'the state used for a sibling worktree'; Text = 'A hidden target in a sibling worktree is judged by the state of the session worktree.' }
            @{ Item = 'the code that is dropped'; Text = 'It drops no other code, and it does not apply with an unreadable profile or state.' }
        )
        $entryItem = $exception + @(
            @{ Item = 'the store rule'; Text = 'names the parent folder of the store as a whole path segment, or directly after a variable, is denied as a store write in every state (issue #1386).' }
            @{ Item = 'the state used for a sibling worktree'; Text = 'The state that decides is the one of the session-root worktree, also for a hidden target in a sibling worktree.' }
            @{ Item = 'the accepted cost beside the limits'; Text = 'Accepted cost: a text that only reads the store and also holds a target that cannot be derived is denied in every state, with no run too. Limits: the name rule does not recognize a path held wholly in a variable set elsewhere, a glob in the folder name, a script file, and the literal parent folder itself. The comparison of the name is case-sensitive, so on a file system that ignores case the folder name in another letter case is not recognized.' }
            @{ Item = 'the working-directory rule'; Text = 'A hidden target of a call whose working directory is the parent folder of the store or a folder below it is denied as a store write in every state, whatever the text names.' }
            @{ Item = 'the full scope of the accepted cost'; Text = 'The accepted cost applies to every text with a hidden target that names the folder, not only to one that reads the store, and to every call with a hidden target from such a working directory.' }
            @{ Item = 'the limit for a name formed in part'; Text = 'A folder name that a variable, a brace expansion, or an escape sequence forms only in part is not recognized.' }
            @{ Item = 'the comparison of the working directory'; Text = 'The working directory is compared as text and with letter case, the drive letter included.' }
        )
        $policyPath = '.claude/hooks', '.codex/hooks', "$script:ClaudeBundle/.claude/hooks", "$script:CodexBundle/.codex/hooks" | ForEach-Object { "$_/ux-write-boundary-policy.ps1" }
        $entryPath = '.claude/hooks', '.codex/hooks', "$script:ClaudeBundle/.claude/hooks", "$script:CodexBundle/.codex/hooks" | ForEach-Object { "$_/enforce-ux-write-boundary.ps1" }
        $script:HelpRow = @(Join-FixtureRow -Path $policyPath -Statement $policyItem) + @(Join-FixtureRow -Path $entryPath -Statement $entryItem)
    }

    It 'AC-5 states <Item> in the help block of <Path>' -ForEach $script:HelpRow {
        (Get-FixtureHelpText -Path $Path).Contains($Text, [System.StringComparison]::Ordinal) | Should -BeTrue -Because $Text
    }
}

Describe 'UX review corrections: input-file form of the Penpot adapter' {
    BeforeDiscovery {
        $library = '.claude/lib/ux-evidence', "$script:ClaudeBundle/.claude/lib/ux-evidence", 'extensions/drm-harness/resources/lib/ux-evidence'
        $skill = '.agents/skills', '.claude/skills', "$script:ClaudeBundle/.claude/skills", "$script:CodexBundle/.agents/skills" | ForEach-Object { "$_/ux-design/SKILL.md" }
        $path = @($library | ForEach-Object { "$_/Invoke-UxPenpotAdapter.ps1"; "$_/penpot-live-check-runbook.md" }) + $skill
        $script:FormRow = @(Join-FixtureRow -Path $path -Statement @(
                @{ Item = 'the form'; Text = 'a .json file that holds one JSON object, in a folder under the temporary folder of the operating system, outside every registered worktree.' }
                @{ Item = 'the scratch rule'; Text = 'The scratch rule (#1026) of the preimplementation gate admits such a file with no checkpoint.' }
                @{ Item = 'the refusal with a worktree under the temporary folder'; Text = 'The gate refuses it in three cases: with a registered worktree under the temporary folder,' }
                @{ Item = 'the refusal on Codex'; Text = 'on Codex through apply_patch,' }
                @{ Item = 'the refusal in an epic scope'; Text = 'and in an epic scope. ' }
                @{ Item = 'the checkpoint rule'; Text = "In the first two cases the step then needs a ready checkpoint of the session's feature." }
                @{ Item = 'the need in an epic scope'; Text = 'In an epic scope, no checkpoint admits the file, so the step then needs a session in a feature worktree with a ready checkpoint.' }
                @{ Item = 'no other extension'; Text = '' }
            ))
    }

    It 'AC-6 states <Item> of the input-file form in <Path>' -ForEach $script:FormRow {
        $passage = [regex]::Matches((Get-FixturePlainText -Path $Path), 'a \.json file that holds one JSON object.*?a session in a feature worktree with a ready checkpoint\.')

        $passage.Count | Should -Be 1 -Because 'the full statement stands once in each file'
        $passage[0].Value.Contains($Text, [System.StringComparison]::Ordinal) | Should -BeTrue -Because $Text
        if ($Item -ceq 'no other extension') {
            @([regex]::Matches($passage[0].Value, '\.[A-Za-z]\w*').Value | Sort-Object -Unique) | Should -Be @('.json')
        }
    }
}

Describe 'UX review corrections: coordinator skill and user guide' {
    BeforeDiscovery {
        $skill = '.agents/skills', '.claude/skills', "$script:ClaudeBundle/.claude/skills", "$script:CodexBundle/.agents/skills" | ForEach-Object { @{ Path = "$_/ux-orchestrate/SKILL.md" } }
        $script:SkillRow = @($skill)
    }

    It 'AC-7 states the Codex profile rule in <Path>' -ForEach $script:SkillRow {
        $text = Get-FixturePlainText -Path $Path -Heading '## Model Routing'

        $text.Contains('Only the generated profiles of the UX agents may be started on Codex, because the matchers and the routing checks do not cover the base names.', [System.StringComparison]::Ordinal) | Should -BeTrue
    }

    It 'AC-5 states the end of the refusal in the library use of <Path>' -ForEach $script:SkillRow {
        $text = Get-FixturePlainText -Path $Path -Heading '## Library Use'

        $text.Contains('This refusal holds until all four gates are approved.', [System.StringComparison]::Ordinal) | Should -BeTrue
    }

    It 'AC-5 states <Item> in the user guide' -ForEach @(
        @{ Item = 'the scope of the refusal'; Heading = '## Mechanically Enforced'; Text = 'while a run is active until all four gates are approved.' }
        @{ Item = 'the source of the scope change'; Heading = '## Mechanically Enforced'; Text = 'This changes the scope of AC-36 of #1327 through #1386.' }
        @{ Item = 'the store rule'; Heading = '## Mechanically Enforced'; Text = 'It refuses a write to the receipt store in every state. Apart from the receipt store, it acts only while a UX run is active.' }
        @{ Item = 'the working-directory rule'; Heading = '## Uncovered Write Paths'; Text = 'A hidden target of a call whose working directory is the parent folder of the store or a folder below it is refused as a store write in every state, whatever the text names.' }
        @{ Item = 'the full scope of the accepted cost'; Heading = '## Uncovered Write Paths'; Text = 'The accepted cost applies to every text with a hidden target that names the folder, not only to one that reads the store, and to every call with a hidden target from such a working directory.' }
        @{ Item = 'the limit for a name formed in part'; Heading = '## Uncovered Write Paths'; Text = 'A folder name that a variable, a brace expansion, or an escape sequence forms only in part is not recognized.' }
        @{ Item = 'the comparison of the working directory'; Heading = '## Uncovered Write Paths'; Text = 'The working directory is compared as text and with letter case, the drive letter included.' }
        @{ Item = 'the accepted cost beside the limits'; Heading = '## Uncovered Write Paths'; Text = 'A command text that only reads the receipt store and also holds a hidden target is refused in every state, with no run too. The rule does not recognize a path held wholly in a variable set elsewhere, a glob in the folder name, a script file, or the literal parent folder, as in rm -rf ~/.drm-harness. The comparison of the name is case-sensitive, so on a file system that ignores case the folder name in another letter case is not recognized.' }
    ) {
        (Get-FixturePlainText -Path 'docs/ux-gated-workflow.md' -Heading $Heading).Contains($Text, [System.StringComparison]::Ordinal) | Should -BeTrue -Because $Text
    }

    It 'AC-8 states <Item> in the user guide' -ForEach @(
        @{ Item = 'the rule'; Text = '.dev/ux/** -text' }
        @{ Item = 'the file of the rule'; Text = 'the .gitattributes file of a destination repository' }
        @{ Item = 'the reason'; Text = 'An approval is bound to the bytes of the reviewed files. Line-ending conversion, for example with core.autocrlf=true, changes these bytes' }
        @{ Item = 'that the effect was not tested'; Text = 'The effect was not tested.' }
    ) {
        (Get-FixturePlainText -Path 'docs/ux-gated-workflow.md' -Heading '## Setup in a Destination').Contains($Text, [System.StringComparison]::Ordinal) | Should -BeTrue -Because $Text
    }
}
