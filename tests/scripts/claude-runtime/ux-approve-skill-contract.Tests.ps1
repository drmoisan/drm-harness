#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Contract tests of the ux-approve skill text, the brief, and the hook help blocks (issue #1327).

.DESCRIPTION
    Each row reads one repository file and asserts one short single-line token, compared after
    backticks are removed and whitespace runs are collapsed, so that a missing statement names its
    file. The rows cover AC-42 (the frontmatter key), AC-43 (the three skill-body statements),
    AC-50 (the four DD-12 limit statements), AC-51 (the uncovered path classes, apart from the
    covered tools, and the carry contract), and AC-52 (the two DD-9 statements).

    The Context named bundle and brief locations holds the rows for the Codex bundle copy of the
    skill and for the limit statements in the four copies of the execution-environment brief.
#>

BeforeDiscovery {
    $claudeBundle = 'extensions/drm-harness/resources/claude-customizations'
    $codexBundle = 'extensions/drm-harness/resources/codex-and-agents-customizations'
    $skillCopy = @(
        @{ Copy = 'the skill source'; Path = '.agents/skills/ux-approve/SKILL.md' }
        @{ Copy = 'the Claude skill copy'; Path = '.claude/skills/ux-approve/SKILL.md' }
        @{ Copy = 'the Claude bundle skill copy'; Path = "$claudeBundle/.claude/skills/ux-approve/SKILL.md" }
    )
    $pendingSkillCopy = @(@{ Copy = 'the Codex bundle skill copy'; Path = "$codexBundle/.agents/skills/ux-approve/SKILL.md" })
    $briefCopy = @(
        @{ Copy = 'the brief source'; Path = '.agents/skills/execution-environment/SKILL.md' }
        @{ Copy = 'the Codex bundle brief copy'; Path = "$codexBundle/.agents/skills/execution-environment/SKILL.md" }
        @{ Copy = 'the Claude brief copy'; Path = '.claude/skills/execution-environment/SKILL.md' }
        @{ Copy = 'the Claude bundle brief copy'; Path = "$claudeBundle/.claude/skills/execution-environment/SKILL.md" }
    )
    $boundaryHelp = @(
        '.claude/hooks/enforce-ux-write-boundary.ps1', '.codex/hooks/enforce-ux-write-boundary.ps1'
        '.claude/hooks/ux-write-boundary-policy.ps1', '.codex/hooks/ux-write-boundary-policy.ps1'
        '.claude/hooks/ux-write-boundary-command.ps1', '.codex/hooks/ux-write-boundary-command.ps1'
        '.claude/hooks/ux-write-boundary-command-scan.ps1', '.codex/hooks/ux-write-boundary-command-scan.ps1'
        '.claude/hooks/ux-write-boundary-command-structure.ps1', '.codex/hooks/ux-write-boundary-command-structure.ps1'
        '.claude/hooks/ux-write-boundary-command-words.ps1', '.codex/hooks/ux-write-boundary-command-words.ps1'
    ) | ForEach-Object { @{ Copy = "the help block of $_"; Path = $_ } }
    $otherHelp = @(
        '.claude/hooks/record-ux-approval.ps1', '.codex/hooks/record-ux-approval.ps1', '.claude/hooks/enforce-ux-approve-typed-invocation.ps1'
        '.claude/lib/ux-approval/UxApprovalReceipt.psm1', '.claude/lib/ux-approval/UxApprovalReceiptLookup.psm1'
    ) | ForEach-Object { @{ Copy = "the help block of $_"; Path = $_ } }

    $limit = @(
        @{ Statement = 'that the receipt prevents fabrication by assertion'; Token = 'the receipt prevents fabrication by assertion' }
        @{ Statement = 'that it is not cryptographic authentication'; Token = 'it is not cryptographic authentication' }
        @{ Statement = 'that a direct store write is not prevented'; Token = 'a process that writes the store directly is not prevented' }
        @{ Statement = 'that the controls are policy-level'; Token = 'the controls are policy-level' }
    )
    $body = @(
        @{ Statement = 'when a receipt was recorded'; Token = 'a receipt was recorded only when the hook context text of the same turn names a gate, an option, and a receipt_sha256' }
        @{ Statement = 'that otherwise no receipt was recorded'; Token = 'otherwise no receipt was recorded' }
        @{ Statement = 'that only the coordinator records an approval'; Token = 'only the ux-orchestrate coordinator records an approval, after a lookup' }
    )
    $limitNine = @(
        @{ Statement = 'that editing ux-state.json alone can open a boundary'; Token = 'editing ux-state.json alone can open a boundary' }
        @{ Statement = 'that receipt-backed gate state is not implemented'; Token = 'receipt-backed gate state is not implemented' }
    )
    $class = @(
        'variables', 'substitutions', 'globs outside modelled commands', 'script files', 'interpreters with inline programs', 'xargs', 'find -exec'
        'git checkout and git apply', 'package scripts', 'formatters with a write option', 'MCP tools', 'subprocesses', 'a human edit', 'Copilot'
    )

    function Join-ContractRow {
        <# .SYNOPSIS Return one row per statement and location. #>
        param([hashtable[]] $Statement, [hashtable[]] $Location)
        foreach ($place in $Location) { foreach ($item in $Statement) { @{ Statement = $item.Statement; Token = $item.Token; Location = $place.Copy; Copy = $place.Copy; Path = $place.Path } } }
    }
    function Join-ClassRow {
        <# .SYNOPSIS Return one row per uncovered class and location. #>
        param([string[]] $Class, [hashtable[]] $Location)
        foreach ($place in $Location) { foreach ($name in $Class) { @{ Class = $name; Location = $place.Copy; Path = $place.Path } } }
    }

    $script:FrontmatterRow = $skillCopy
    $script:BodyRow = @(Join-ContractRow -Statement $body -Location $skillCopy)
    $script:LimitRow = @(Join-ContractRow -Statement $limit -Location ($skillCopy + $boundaryHelp + $otherHelp))
    $script:LimitNineRow = @(Join-ContractRow -Statement $limitNine -Location ($skillCopy + $boundaryHelp))
    $script:ClassRow = @(Join-ClassRow -Class $class -Location ($skillCopy + $boundaryHelp))
    $script:ApartRow = @($skillCopy + $boundaryHelp)
    $script:CarryRow = $skillCopy

    $script:PendingBodyRow = @(Join-ContractRow -Statement $body -Location $pendingSkillCopy)
    $script:PendingLimitRow = @(Join-ContractRow -Statement $limit -Location ($pendingSkillCopy + $briefCopy))
    $script:PendingLimitNineRow = @(Join-ContractRow -Statement $limitNine -Location $pendingSkillCopy)
    $script:PendingClassRow = @(Join-ClassRow -Class $class -Location $pendingSkillCopy)
    $script:PendingCopyRow = $pendingSkillCopy
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path

    function Get-ContractText {
        <#
        .SYNOPSIS
            Return the text of a repository file with backticks removed and whitespace runs collapsed.
        .DESCRIPTION
            For a PowerShell file the text is the first block comment, which is the help block. An
            absent file gives an empty string, so that the row fails on its token and names the file.
        #>
        param([string] $Path)
        $full = Join-Path $script:RepoRoot $Path
        if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { return '' }
        $text = [System.IO.File]::ReadAllText($full)
        if ($Path -match '\.psm?1$') {
            $start = $text.IndexOf('<#', [System.StringComparison]::Ordinal)
            $end = $text.IndexOf('#>', [System.StringComparison]::Ordinal)
            $text = if ($start -ge 0 -and $end -gt $start) { $text.Substring($start, $end - $start) } else { '' }
        }
        return (($text -replace '`', '') -replace '\s+', ' ')
    }

    function Get-UncoveredSection {
        <# .SYNOPSIS Return the collapsed text of the uncovered section of a skill copy or a help block. #>
        param([string] $Path)
        $text = Get-ContractText -Path $Path
        $isCode = $Path -match '\.psm?1$'
        $startToken = if ($isCode) { 'Uncovered classes' } else { '## Uncovered Paths' }
        $start = $text.IndexOf($startToken, [System.StringComparison]::Ordinal)
        if ($start -lt 0) { return '' }
        $endToken = if ($isCode) { 'Limit statement (DD-12)' } else { ' ## ' }
        $end = $text.IndexOf($endToken, $start + $startToken.Length, [System.StringComparison]::Ordinal)
        if ($end -lt 0) { $end = $text.Length }
        return $text.Substring($start, $end - $start)
    }

    function Test-ContractToken {
        <# .SYNOPSIS Return true when the text holds the token; the comparison is ordinal and ignores case. #>
        param([AllowEmptyString()] [string] $Text, [string] $Token)
        return $Text.IndexOf($Token, [System.StringComparison]::OrdinalIgnoreCase) -ge 0
    }

    function Test-UncoveredSectionApart {
        <# .SYNOPSIS Return true when the uncovered section names no covered tool and the rest of the text names one. #>
        param([string] $Path)
        $section = Get-UncoveredSection -Path $Path
        if (-not $section) { return $false }
        foreach ($covered in 'NotebookEdit', 'apply_patch', 'sed -i') { if (Test-ContractToken -Text $section -Token $covered) { return $false } }
        $rest = (Get-ContractText -Path $Path).Replace($section, ' ')
        return @('NotebookEdit', 'apply_patch', 'output redirection' | Where-Object { Test-ContractToken -Text $rest -Token $_ }).Count -gt 0
    }
}

Describe 'ux-approve skill contract' {
    Context 'present locations' {
        It 'AC-42 carries disable-model-invocation true in <Copy>' -ForEach $script:FrontmatterRow {
            $lines = @([System.IO.File]::ReadAllLines((Join-Path $script:RepoRoot $Path)))
            $end = [array]::IndexOf($lines, '---', 1)

            $lines[0] | Should -BeExactly '---' -Because "$Path starts with frontmatter"
            @($lines[1..($end - 1)] | Where-Object { $_ -ceq 'disable-model-invocation: true' }).Count | Should -Be 1 -Because "$Path carries the frontmatter key"
            @($lines[1..($end - 1)] | Where-Object { $_ -ceq 'name: ux-approve' }).Count | Should -Be 1
        }

        It 'AC-43 states <Statement> in <Copy>' -ForEach $script:BodyRow {
            Test-ContractToken -Text (Get-ContractText -Path $Path) -Token $Token | Should -BeTrue -Because "$Path must state: $Token"
        }

        It 'AC-50 states <Statement> in <Location>' -ForEach $script:LimitRow {
            Test-ContractToken -Text (Get-ContractText -Path $Path) -Token $Token | Should -BeTrue -Because "$Path must state: $Token"
        }

        It 'AC-52 states <Statement> in <Location>' -ForEach $script:LimitNineRow {
            Test-ContractToken -Text (Get-ContractText -Path $Path) -Token $Token | Should -BeTrue -Because "$Path must state: $Token"
        }

        It 'AC-51 lists <Class> in <Location>' -ForEach $script:ClassRow {
            Test-ContractToken -Text (Get-UncoveredSection -Path $Path) -Token $Class | Should -BeTrue -Because "the uncovered section of $Path must list: $Class"
        }

        It 'AC-51 keeps the uncovered section apart from the covered tools' {
            foreach ($row in $script:ApartRow) {
                Test-UncoveredSectionApart -Path $row.Path | Should -BeTrue -Because "$($row.Path) lists the uncovered classes in a section that names no covered tool"
            }
        }

        It 'AC-51 states the carry contract in <Copy>' -ForEach $script:CarryRow {
            $section = Get-UncoveredSection -Path $Path

            Test-ContractToken -Text $section -Token 'the ux-orchestrate skill carries this list' | Should -BeTrue -Because "$Path must state that ux-orchestrate carries the list"
            Test-ContractToken -Text $section -Token 'the coordinator records uncovered events per run' | Should -BeTrue -Because "$Path must state who records uncovered events"
        }

        It 'detects a missing statement, an absent file, and a covered tool inside the uncovered section' {
            # Fixture texts: the comparison functions must fail for a text without the token.
            Test-ContractToken -Text 'fixture text without the statement' -Token 'the controls are policy-level' | Should -BeFalse
            Test-ContractToken -Text 'Fixture: The Controls are policy-level.' -Token 'the controls are policy-level' | Should -BeTrue
            Get-ContractText -Path 'fixture-folder/fixture-absent-file.md' | Should -BeExactly ''
            Test-UncoveredSectionApart -Path 'fixture-folder/fixture-absent-file.md' | Should -BeFalse
        }
    }

    Context 'bundle and brief locations' {
        It 'AC-42 carries disable-model-invocation true in <Copy>' -ForEach $script:PendingCopyRow {
            $full = Join-Path $script:RepoRoot $Path
            Test-Path -LiteralPath $full -PathType Leaf | Should -BeTrue -Because "$Path exists after the bundle copy is placed"
            @([System.IO.File]::ReadAllLines($full) | Where-Object { $_ -ceq 'disable-model-invocation: true' }).Count | Should -Be 1
        }

        It 'AC-43 states <Statement> in <Copy>' -ForEach $script:PendingBodyRow {
            Test-ContractToken -Text (Get-ContractText -Path $Path) -Token $Token | Should -BeTrue -Because "$Path must state: $Token"
        }

        It 'AC-50 states <Statement> in <Location>' -ForEach $script:PendingLimitRow {
            Test-ContractToken -Text (Get-ContractText -Path $Path) -Token $Token | Should -BeTrue -Because "$Path must state: $Token"
        }

        It 'AC-52 states <Statement> in <Location>' -ForEach $script:PendingLimitNineRow {
            Test-ContractToken -Text (Get-ContractText -Path $Path) -Token $Token | Should -BeTrue -Because "$Path must state: $Token"
        }

        It 'AC-51 lists <Class> in <Location>' -ForEach $script:PendingClassRow {
            Test-ContractToken -Text (Get-UncoveredSection -Path $Path) -Token $Class | Should -BeTrue -Because "the uncovered section of $Path must list: $Class"
        }

        It 'AC-51 keeps the uncovered section apart from the covered tools in <Copy>' -ForEach $script:PendingCopyRow {
            Test-UncoveredSectionApart -Path $Path | Should -BeTrue -Because "$Path lists the uncovered classes in a section that names no covered tool"
        }

        It 'AC-51 states the carry contract in <Copy>' -ForEach $script:PendingCopyRow {
            $section = Get-UncoveredSection -Path $Path

            Test-ContractToken -Text $section -Token 'the ux-orchestrate skill carries this list' | Should -BeTrue -Because "$Path must state that ux-orchestrate carries the list"
            Test-ContractToken -Text $section -Token 'the coordinator records uncovered events per run' | Should -BeTrue -Because "$Path must state who records uncovered events"
        }
    }
}
