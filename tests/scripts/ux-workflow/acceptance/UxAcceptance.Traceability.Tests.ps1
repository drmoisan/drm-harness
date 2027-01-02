#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Traceability of the acceptance scenarios UX-01 to UX-16, and rules for their fixtures (issue #1330).

.DESCRIPTION
    Reads data/ux-acceptance-traceability.json, the test files that it names, and the fixture
    application. The test starts no program and writes no file.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $script:FixtureRoot = Join-Path $script:RepoRoot 'tests/fixtures/ux_electron_react_sidecar'
    $script:Row = @((ConvertFrom-Json -AsHashtable -InputObject ([System.IO.File]::ReadAllText((Join-Path $PSScriptRoot 'data/ux-acceptance-traceability.json')))).scenarios)
    $script:Manifest = ConvertFrom-Json -AsHashtable -InputObject ([System.IO.File]::ReadAllText((Join-Path $script:FixtureRoot 'fixture-manifest.json')))

    function Get-FixtureRelativePath {
        # Returns the path of each file below the fixture root, with forward slashes.
        return @(Get-ChildItem -LiteralPath $script:FixtureRoot -Recurse -File -Force | ForEach-Object { [System.IO.Path]::GetRelativePath($script:FixtureRoot, $_.FullName).Replace('\', '/') })
    }
}

Describe 'UX acceptance: traceability' {
    It 'traceability holds one row per scenario' {
        $expected = @(1..16 | ForEach-Object { 'UX-{0:d2}' -f $_ })
        $owner = 'ux-skills-and-agents', 'ux-engineering-handoff-and-distribution', 'ux-visual-evidence-and-design-tools', 'ux-run-state-and-approval-manifest', 'ux-approval-capture-and-write-boundaries'

        @($script:Row.id) | Should -BeExactly $expected
        foreach ($row in $script:Row) {
            @($row.Keys | Sort-Object) | Should -BeExactly @('id', 'note', 'primary_owner', 'status', 'tests')
            $row.primary_owner | Should -BeIn $owner -Because "$($row.id) has an owner child"
            @($row.tests).Count | Should -BeGreaterThan 0 -Because "$($row.id) has a test"
            $row.note | Should -Not -BeNullOrEmpty
        }
    }

    It 'every traceability test path exists and names its test' {
        foreach ($row in $script:Row) {
            foreach ($test in $row.tests) {
                $path = Join-Path $script:RepoRoot $test.path
                Test-Path -LiteralPath $path -PathType Leaf | Should -BeTrue -Because "$($row.id) names $($test.path)"
                [System.IO.File]::ReadAllText($path).Contains($test.name, [System.StringComparison]::Ordinal) | Should -BeTrue -Because "$($test.path) holds the test '$($test.name)'"
            }
        }
    }

    It 'only UX-12 is unverified-live' {
        @($script:Row | Where-Object { $_.status -ceq 'unverified-live' } | ForEach-Object { $_.id }) | Should -BeExactly @('UX-12')
        @($script:Row | Where-Object { $_.status -ceq 'verified' }).Count | Should -Be 15
    }

    It 'UX-12 note names Penpot authentication and the runbook' {
        $note = ($script:Row | Where-Object { $_.id -ceq 'UX-12' }).note
        $runbook = '.claude/lib/ux-evidence/penpot-live-check-runbook.md'

        $note.Contains('Penpot authentication') | Should -BeTrue
        $note.Contains($runbook) | Should -BeTrue
        Test-Path -LiteralPath (Join-Path $script:RepoRoot $runbook) -PathType Leaf | Should -BeTrue
    }

    It 'UX-12 note separates verified live steps from the interrupted write' {
        $note = ($script:Row | Where-Object { $_.id -ceq 'UX-12' }).note

        $note.Contains('The scoped read, create, property change, and SVG export were verified live on 2027-01-01.') | Should -BeTrue
        $note.Contains("The interrupted write was not exercised live and needs the owner's authenticated session.") | Should -BeTrue
    }
}

Describe 'UX acceptance: fixture rules' {
    It 'every fixture approval, receipt, and Penpot object is labeled' {
        $labeled = @($script:Manifest.approvals) + @($script:Manifest.receipts) + @($script:Manifest.penpot_responses.Values) + @($script:Manifest.shared_foundation, $script:Manifest.shared_foundation.receipt, $script:Manifest.ux_state)

        $labeled.Count | Should -Be 15
        foreach ($item in $labeled) { $item['fixture'] | Should -BeTrue -Because "$(ConvertTo-Json -InputObject $item -Compress -Depth 5) is a fixture" }
        $script:Manifest.fixture | Should -BeTrue
    }

    It 'every test using a fixture object names fixture' {
        # Arrange: the loader functions and the helpers of the test files give access to the objects.
        $use = 'Get-UxAcceptance(Run|Data|PromptPayload)|Invoke-UxAcceptance|Get-(Fixture(Decision|Report|Invalidation)|PenpotResponse)|\$script:Manifest\.'
        $count = 0
        foreach ($file in Get-ChildItem -LiteralPath $PSScriptRoot -Filter '*.Tests.ps1') {
            $ast = [System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref] $null, [ref] $null)
            $block = $ast.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.CommandAst] -and $Node.GetCommandName() -ceq 'It' }, $true)

            # Assert
            foreach ($test in $block) {
                if ($test.CommandElements[-1].Extent.Text -cnotmatch $use) { continue }
                $count++
                $test.CommandElements[1].Extent.Text | Should -MatchExactly 'fixture' -Because "$($file.Name) uses a fixture object in this test"
            }
        }
        $count | Should -BeGreaterThan 20
    }

    It 'fixture tree holds txt sources and no dev or artifacts folder' {
        # Act
        $path = Get-FixtureRelativePath
        $other = @($path | Where-Object { -not $_.EndsWith('.txt', [System.StringComparison]::Ordinal) } | Sort-Object)

        # Assert: the manifest and the golden entry are the only files that are not .txt text.
        $other | Should -BeExactly @('expected/ux-sample-slice-1.md', 'fixture-manifest.json')
        @($path | Where-Object { $_.StartsWith('app/', [System.StringComparison]::Ordinal) }).Count | Should -Be 6
        @(Get-ChildItem -LiteralPath $script:FixtureRoot -Recurse -Directory -Force | Where-Object { $_.Name -in '.dev', 'artifacts' }) | Should -BeNullOrEmpty
        @($script:Manifest.files.Keys | Sort-Object) | Should -BeExactly @($path | Where-Object { $_.EndsWith('.txt', [System.StringComparison]::Ordinal) } | Sort-Object)
    }

    It 'no acceptance or writer test file starts a process, writes a temporary file, or uses the network' {
        # Arrange: each name is joined here, so that this file does not hold it.
        $forbidden = @(('Start', 'Process'), ('New', 'TemporaryFile'), ('Invoke', 'WebRequest'), ('Invoke', 'RestMethod') | ForEach-Object { $_ -join '-' })
        $folder = 'tests/scripts/ux-workflow/acceptance', 'tests/scripts/claude-lib/ux-workflow' | ForEach-Object { Join-Path $script:RepoRoot $_ }

        # Act and assert
        $file = @(Get-ChildItem -LiteralPath $folder -Recurse -File)
        $file.Count | Should -BeGreaterThan 20
        foreach ($item in $file) {
            $text = [System.IO.File]::ReadAllText($item.FullName)
            foreach ($name in $forbidden) { $text.Contains($name, [System.StringComparison]::OrdinalIgnoreCase) | Should -BeFalse -Because "$($item.Name) does not use $name" }
        }
    }
}

Describe 'UX acceptance: documentation' {
    BeforeAll {
        $script:DocumentPath = 'docs/ux-gated-workflow.md'

        function Get-MarkdownSection {
            # Returns the lines below one heading, up to the next heading of the same or a higher level.
            param([string] $Path, [string] $Heading)
            $level = $Heading.Split(' ')[0].Length
            $inside = $false
            foreach ($line in [System.IO.File]::ReadAllLines((Join-Path $script:RepoRoot $Path))) {
                if ($line -cmatch '^(#+) ' -and $Matches[1].Length -le $level) { $inside = $line -ceq $Heading; continue }
                if ($inside) { $line }
            }
        }
        function Get-SectionText {
            # Returns a section as one line: white space collapsed and backticks removed.
            param([string] $Heading, [string] $Path = $script:DocumentPath)
            $text = ((Get-MarkdownSection -Path $Path -Heading $Heading) -join ' ').Replace('`', '') -replace '\s+', ' '
            $text | Should -Not -BeNullOrEmpty -Because "$Path has the section $Heading"
            return $text
        }
    }

    Context 'Documentation' {
        It 'mechanically enforced names <Case>' -ForEach @(
            @{ Case = 'the write boundary'; Text = 'judges Edit, Write, apply_patch, and Bash with a visible target' }
            @{ Case = 'the capture hooks'; Text = 'Receipt capture hooks' }
            @{ Case = 'the validator'; Text = 'Validator rejection of stale or unbound approvals' }
            @{ Case = 'the writer'; Text = 'Writer refusals' }
        ) {
            (Get-SectionText -Heading '## Mechanically Enforced').Contains($Text, [System.StringComparison]::Ordinal) | Should -BeTrue -Because $Text
        }

        It 'agent policy names <Case>' -ForEach @(
            @{ Case = 'gate presentation'; Text = 'Gate presentation:' }
            @{ Case = 'reviewer materiality'; Text = 'Reviewer materiality:' }
            @{ Case = 'an invisible target'; Text = 'Bash with an invisible target:' }
            @{ Case = 'external tools'; Text = 'External tools:' }
            @{ Case = 'canvas edits'; Text = 'Penpot canvas edits:' }
            @{ Case = 'edits outside sessions'; Text = 'Edits outside agent sessions:' }
        ) {
            (Get-SectionText -Heading '## Agent Policy').Contains("- $Text", [System.StringComparison]::Ordinal) | Should -BeTrue -Because $Text
        }

        It 'agent policy states that UX agents write no memory' {
            $text = Get-SectionText -Heading '## Agent Policy'

            $text.Contains('UX agents write no memory', [System.StringComparison]::Ordinal) | Should -BeTrue
            $text.Contains('policy only', [System.StringComparison]::Ordinal) | Should -BeTrue
        }

        It 'uncovered write paths match ux-orchestrate' {
            # Arrange: the nested items below Uncovered paths of the coordinator skill.
            $inside = $false
            $expected = foreach ($line in Get-MarkdownSection -Path '.agents/skills/ux-orchestrate/SKILL.md' -Heading '## Enforcement Boundaries') {
                if ($line.StartsWith('- ', [System.StringComparison]::Ordinal)) { $inside = $line.StartsWith('- Uncovered paths:', [System.StringComparison]::Ordinal) } elseif ($inside -and $line.StartsWith('  - ', [System.StringComparison]::Ordinal)) { $line.Trim() }
            }

            # Act
            $actual = @(Get-MarkdownSection -Path $script:DocumentPath -Heading '## Uncovered Write Paths' | Where-Object { $_.StartsWith('- ', [System.StringComparison]::Ordinal) })

            # Assert
            @($expected).Count | Should -Be 3
            $actual | Should -BeExactly @($expected)
        }

        It 'limits state <Case>' -ForEach @(
            @{ Case = 'the purpose of a receipt'; Text = 'prevents agent fabrication' }
            @{ Case = 'the absence of cryptographic authentication'; Text = 'not cryptographic authentication' }
            @{ Case = 'the absence of native validation'; Text = 'not validation of native Electron behavior' }
            @{ Case = 'the open UX-12 live check'; Text = 'unverified pending owner sign-in' }
        ) {
            (Get-SectionText -Heading '## Limits').Contains($Text, [System.StringComparison]::Ordinal) | Should -BeTrue -Because $Text
        }

        It 'limits state the manifest recompute is a policy-level integrity check' {
            (Get-SectionText -Heading '## Limits').Contains('policy-level integrity check, not a cryptographic control', [System.StringComparison]::Ordinal) | Should -BeTrue
        }

        It 'limits state the present behavior of <Case>' -ForEach @(
            @{ Case = 'the interrupted write'; Text = 'interrupted write was not exercised live' }
            @{ Case = 'the live ux-approve check'; Text = 'live /ux-approve check is unverified' }
            @{ Case = 'the option source'; Text = 'is checked against the receipt only, because the run state holds no selected option' }
            @{ Case = 'the handoff input gate'; Text = 'handoff-input.json' }
            @{ Case = 'the Python core packs'; Text = 'does not publish the .codex/lib/ libraries' }
        ) {
            (Get-SectionText -Heading '## Limits').Contains($Text, [System.StringComparison]::Ordinal) | Should -BeTrue -Because $Text
        }

        It 'traceability table equals the data' {
            # Arrange
            $expected = foreach ($row in $script:Row) {
                $test = @($row.tests | ForEach-Object { '`{0}` (`{1}`)' -f $_.name, $_.path }) -join '<br>'
                "| $($row.id) | $($row.primary_owner) | $test | $($row.status) |"
            }

            # Act
            $actual = @(Get-MarkdownSection -Path $script:DocumentPath -Heading '## Traceability' | Where-Object { $_.StartsWith('|', [System.StringComparison]::Ordinal) })

            # Assert
            $actual[0] | Should -BeExactly '| Scenario | Owner child | Tests | Status |'
            @($actual | Select-Object -Skip 2) | Should -BeExactly @($expected)
        }

        It 'README links the document' {
            (Get-SectionText -Path 'README.md' -Heading '### Other ecosystem surfaces').Contains('](docs/ux-gated-workflow.md)', [System.StringComparison]::Ordinal) | Should -BeTrue
            Test-Path -LiteralPath (Join-Path $script:RepoRoot $script:DocumentPath) -PathType Leaf | Should -BeTrue
        }
    }
}
