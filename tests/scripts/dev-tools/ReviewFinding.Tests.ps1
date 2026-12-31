# Pester tests for scripts/dev-tools/ReviewFinding.psm1 (issue #1335). Case names begin with the
# identifiers of the test inventory in the issue plan. All input is inline text; the read cases mock
# the disk commands inside the module, no test writes a file, and no live finding file is read.

BeforeAll {
    Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath '../../../scripts/dev-tools/ReviewFinding.psm1') -Force -ErrorAction Stop

    function Get-ParsedFinding {
        param([string[]]$Line)
        ConvertFrom-ReviewFindingText -Text ($Line -join "`n")
    }

    function New-SourceFile {
        [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Builds an object in memory.')]
        param([string]$RelativePath, [string[]]$Line)
        [pscustomobject]@{ RelativePath = $RelativePath; Text = $Line -join "`n" }
    }
}

AfterAll {
    Remove-Module -Name ReviewFinding -Force -ErrorAction SilentlyContinue
}

Describe 'Read-ReviewFindingSource' {
    It 'RF-READ-ROOT returns root-relative forward-slash paths for a <Kind> root' -TestCases @(
        @{ Kind = 'absolute'; Root = (Join-Path -Path $PSScriptRoot -ChildPath 'docs') }
        @{ Kind = 'relative'; Root = 'docs' }
    ) {
        param($Root)
        $script:fullRoot = Join-Path -Path $PSScriptRoot -ChildPath 'docs'
        Mock -ModuleName ReviewFinding Test-Path { $true }
        Mock -ModuleName ReviewFinding Resolve-Path { [pscustomobject]@{ ProviderPath = $fullRoot } } -ParameterFilter { $LiteralPath -eq $Root }
        Mock -ModuleName ReviewFinding Get-ChildItem {
            [pscustomobject]@{ FullName = [System.IO.Path]::Combine($fullRoot, 'active', 'a', 'cycles', 'remediation-inputs.x.md') }
            [pscustomobject]@{ FullName = [System.IO.Path]::Combine($fullRoot, 'remediation-inputs.md') }
        }
        Mock -ModuleName ReviewFinding Get-Content { 'text' }

        $files = @(Read-ReviewFindingSource -Root $Root)

        $files.RelativePath | Should -Be @('active/a/cycles/remediation-inputs.x.md', 'remediation-inputs.md')
        $files.Text | Should -Be @('text', 'text')
        Should -Invoke -ModuleName ReviewFinding Get-ChildItem -Times 1 -Exactly -ParameterFilter { $LiteralPath -eq $fullRoot -and $Filter -ceq 'remediation-inputs*.md' -and $Recurse -and $File }
    }

    It 'RF-READ-ERRORS throws for a missing root' {
        Mock -ModuleName ReviewFinding Test-Path { $false }

        { Read-ReviewFindingSource -Root 'missing' } | Should -Throw 'Root folder not found: missing'
    }

    It 'RF-READ-ERRORS names the relative path of a file that cannot be read' {
        $script:fullRoot = Join-Path -Path $PSScriptRoot -ChildPath 'docs'
        Mock -ModuleName ReviewFinding Test-Path { $true }
        Mock -ModuleName ReviewFinding Resolve-Path { [pscustomobject]@{ ProviderPath = $fullRoot } }
        Mock -ModuleName ReviewFinding Get-ChildItem { [pscustomobject]@{ FullName = [System.IO.Path]::Combine($fullRoot, 'active', 'remediation-inputs.md') } }
        Mock -ModuleName ReviewFinding Get-Content { throw 'access denied' }

        { Read-ReviewFindingSource -Root 'docs' } | Should -Throw 'Cannot read active/remediation-inputs.md: access denied'
    }

    It 'RF-READ-TEXT returns the text of one file and throws for a missing file' {
        Mock -ModuleName ReviewFinding Test-Path { $LiteralPath -eq 'labels.tsv' }
        Mock -ModuleName ReviewFinding Get-Content { 'row' } -ParameterFilter { $LiteralPath -eq 'labels.tsv' }

        Read-ReviewFindingSource -Path 'labels.tsv' | Should -BeExactly 'row'
        { Read-ReviewFindingSource -Path 'none.tsv' } | Should -Throw 'File not found: none.tsv'
    }
}

Describe 'Date and feature' {
    It 'RF-DATE <Case>' -TestCases @(
        @{ Case = 'file name date'; Path = 'active/a/remediation-inputs.2026-10-16T07-53.md'; Text = '2026-01-01'; Expected = '2026-10-16' }
        @{ Case = 'first of two file name dates'; Path = 'active/a/remediation-inputs.2026-10-16.2026-11-01.md'; Text = ''; Expected = '2026-10-16' }
        @{ Case = 'text date when the name has none'; Path = 'active/a/remediation-inputs.md'; Text = "x`non 2026-09-02 and 2026-09-03"; Expected = '2026-09-02' }
        @{ Case = 'a folder date is not used'; Path = 'active/2026-05-05-a/remediation-inputs.md'; Text = 'none'; Expected = 'undated' }
        @{ Case = 'an impossible file name date is skipped'; Path = 'active/a/remediation-inputs.2026-13-40.2026-10-02.md'; Text = ''; Expected = '2026-10-02' }
        @{ Case = 'an impossible text date is skipped'; Path = 'active/a/remediation-inputs.md'; Text = '2026-02-30'; Expected = 'undated' }
    ) {
        param($Path, $Text, $Expected)
        Get-ReviewFindingDate -RelativePath $Path -Text $Text | Should -BeExactly $Expected
    }

    It 'RF-FEATURE gives <Expected> for <Path>' -TestCases @(
        @{ Path = 'active/a/remediation-inputs.md'; Expected = 'a' }
        @{ Path = 'archive/b/remediation-inputs.md'; Expected = 'b' }
        @{ Path = 'completed/c/remediation-inputs.md'; Expected = 'c' }
        @{ Path = 'potential/d/remediation-inputs.md'; Expected = 'd' }
        @{ Path = 'active/a/evidence/other/remediation-inputs.md'; Expected = 'a' }
        @{ Path = 'remediation-inputs.md'; Expected = 'remediation-inputs.md' }
    ) {
        param($Path, $Expected)
        Get-ReviewFindingFeature -RelativePath $Path | Should -BeExactly $Expected
    }
}

Describe 'Block splitting' {
    It 'RF-SPLIT-LEVEL starts a block at levels 2 to 5 only' {
        $findings = @(Get-ParsedFinding '# A1 (Blocking)', '## A2 (Blocking)', '### A3 (Blocking)', '#### A4 (Blocking)', '##### A5 (Blocking)', '###### A6 (Blocking)')

        $findings.Identifier | Should -Be @('A2', 'A3', 'A4', 'A5')
    }

    It 'RF-SPLIT-LEVEL ends a block at the next heading of level <Level>' -TestCases @(@{ Level = 1 }, @{ Level = 2 }, @{ Level = 5 }, @{ Level = 6 }) {
        param($Level)
        $findings = @(Get-ParsedFinding '## F1 x', 'own line', ('#' * $Level + ' Next'), 'Severity: Blocking')

        $findings[0].IsBlocking | Should -BeFalse
        $findings[0].Description | Should -BeExactly 'own line'
    }

    It 'RF-SPLIT-FENCE starts nothing inside a <Fence> fence' -TestCases @(@{ Fence = '```' }, @{ Fence = '~~~' }) {
        param($Fence)
        $findings = @(Get-ParsedFinding '## Blocking findings', '- **F1** x', "${Fence}text", '## F2 (Blocking)', '- **F3** x', '| F4 | x |', 'Severity: Minor', $Fence, '- **F5** x')

        $findings.Identifier | Should -Be @('F1', 'F5')
        $findings.IsBlocking | Should -Be @($true, $true)
    }

    It 'RF-SECTION-ITEMS splits the section "<Name>"' -TestCases @(@{ Name = 'Blocking findings' }, @{ Name = 'Required fixes' }, @{ Name = 'Enumerated fix list' }) {
        param($Name)
        $findings = @(Get-ParsedFinding "## $Name", '- **F1** a', '1. **Name the file (Major)**', '- **neither** b', '- F9 plain item', '', '| ID | Blocking |', '|---|---|', '| F2 | c |', '| d | Major |', '| neither | e |', '| Severity | Blocking |')

        $findings.Title | Should -Be @('F1 a', 'Name the file (Major)', 'F2 c', 'd Major')
        $findings.IsBlocking | Should -Be @($true, $true, $true, $true)
    }

    It 'RF-SECTION-ITEMS reads a severity from the indented lines of a bold item' {
        $findings = @(Get-ParsedFinding '## Required fixes', '- **Name the file** a', '', '  - Severity: Major', '- **Other** b', '- Severity: Major')

        $findings.Title | Should -Be @('Name the file a')
    }

    It 'RF-SECTION-SCOPE ends a section at a heading of level <Level>' -TestCases @(@{ Level = 2 }, @{ Level = 3 }) {
        param($Level)
        $findings = @(Get-ParsedFinding '### Blocking findings', '- **F1** a', ('#' * $Level + ' Notes'), '- **F2** b')

        $findings.Identifier | Should -Be @('F1')
    }

    It 'RF-SECTION-SCOPE keeps a nested finding heading as one item' {
        $findings = @(Get-ParsedFinding '## Blocking findings', '### F1 a', '- **F2** b', '### Wrong path (Major)', '- **F3** c', '### Missing name', 'Severity: Major', '- **F4** d', '### Group', '- **F5** e')

        $findings.Title | Should -Be @('F1 a', 'Wrong path (Major)', 'Missing name', 'F5 e')
        $findings.IsBlocking | Should -Be @($true, $true, $true, $true)
    }

    It 'RF-SECTION-SCOPE yields nothing from a non-blocking heading' {
        @(Get-ParsedFinding '## Non-blocking findings', '- **F1** a').Count | Should -Be 0
        $nested = @(Get-ParsedFinding '## Blocking findings', '### Non-blocking findings', '- **F1** a', '#### Group', '- **F2** b', '### Group', '- **F3** c')
        $nested.Identifier | Should -Be @('F3')
    }

    It 'RF-SECTION-SCOPE counts an identifier heading once, <Place>, followed by <Case>' -TestCases @(
        foreach ($place in 'alone', 'nested') {
            @{ Place = $place; Case = 'nothing'; Below = @() }
            @{ Place = $place; Case = 'bold fields'; Below = @('- **Severity:** Blocking', '- **File:** `a.ps1`') }
            @{ Place = $place; Case = 'bold items with identifiers'; Below = @('- **F1** a', '- **F2** b') }
            @{ Place = $place; Case = 'a table with identifiers'; Below = @('| ID |', '|---|', '| F1 |', '| F2 |') }
            @{ Place = $place; Case = 'a subheading with bold items'; Below = @('#### Detail', '- **F1** a', '- **F2** b') }
        }
    ) {
        param($Place, $Below)
        $outer = if ($Place -eq 'nested') { '## Blocking findings' } else { '# Findings' }
        $findings = @(Get-ParsedFinding (@($outer, '### Blocking finding CR-4: x') + $Below))

        $findings.Title | Should -Be @('Blocking finding CR-4: x')
        $findings.IsBlocking | Should -Be @($true)
    }

    It 'RF-SECTION-SCOPE keeps a negated identifier heading as one non-blocking finding' {
        foreach ($outer in '# Findings', '## Blocking findings') {
            $findings = @(Get-ParsedFinding $outer, '### Non-blocking finding CR-4: x', '- **F1** a')
            $findings.Identifier | Should -Be @('CR-4')
            $findings.IsBlocking | Should -Be @($false)
        }
    }

    It 'RF-SECTION-SCOPE treats "<Title>" as a section' -TestCases @(@{ Title = 'Required fixes (Blocking)' }, @{ Title = 'Blocking findings 2026-12-31T11-49' }) {
        param($Title)
        @(Get-ParsedFinding "## $Title", '- **F1** a').Title | Should -Be @('F1 a')
    }

    It 'RF-SECTION-SCOPE splits a section below an identifier heading' {
        @(Get-ParsedFinding '## CR-1 (Blocking)', '### Required fixes', '- **F1** a').Identifier | Should -Be @('CR-1', 'F1')
    }
}

Describe 'Finding test' {
    It 'RF-FINDING-TEST (R6) reads "<Token>" as the identifier "<Expected>"' -TestCases @(
        @{ Token = 'F1'; Expected = 'F1' }
        @{ Token = 'F-1'; Expected = 'F-1' }
        @{ Token = 'ABCD1'; Expected = 'ABCD1' }
        @{ Token = 'ABCD-12'; Expected = 'ABCD-12' }
        @{ Token = 'PA-B1'; Expected = 'PA-B1' }
        @{ Token = 'R1-F1'; Expected = 'R1-F1' }
        @{ Token = 'FR-614-001'; Expected = 'FR-614-001' }
        @{ Token = 'PA-1R'; Expected = 'PA-1R' }
        @{ Token = 'ABCDE1'; Expected = '' }
        @{ Token = 'f1'; Expected = '' }
        @{ Token = '614'; Expected = '' }
        @{ Token = '2026-12-31T11-49'; Expected = '' }
    ) {
        param($Token, $Expected)
        $findings = @(Get-ParsedFinding "## $Token text", 'Severity: Blocking')

        $findings.Count | Should -Be 1
        $findings[0].Identifier | Should -BeExactly $Expected
        @(Get-ParsedFinding "## $Token text").Count | Should -Be ([int]($Expected -ne ''))
    }

    It 'RF-FINDING-TEST (R6) accepts a severity without an identifier and rejects neither' {
        @(Get-ParsedFinding '## Wrong path (Major)', '## Wrong path').Title | Should -Be @('Wrong path (Major)')
    }

    It 'RF-FINDING-TEST, field lines: "<Line>" starts no item' -TestCases @(
        @{ Line = '- **Severity:** Blocking' }
        foreach ($label in 'Severity', 'Blocking', 'Remediability', 'Remediability-Evidence', 'Finding-Scope', 'File', 'Files', 'Location', 'Expected behavior', 'Expected behavior after fix', 'Acceptance criteria') {
            @{ Line = "- **${label}:** CR-9 applies" }
            @{ Line = "- **$label**: CR-9 applies" }
        }
    ) {
        param($Line)
        @(Get-ParsedFinding '## Blocking findings', $Line).Count | Should -Be 0
    }

    It 'RF-FINDING-TEST, field lines: a bold label with an identifier starts an item' {
        $findings = @(Get-ParsedFinding '## Blocking findings', '- **CR-1:** text', '- **Expected behavior after fix:** CR-9 holds', '- **Missing test: CR-3**')

        $findings.Identifier | Should -Be @('CR-1', 'CR-3')
        $findings[0].Description | Should -BeExactly '- **Expected behavior after fix:** CR-9 holds'
    }
}

Describe 'Blocking test' {
    It 'RF-BLOCKING "<Line>" is blocking' -TestCases @(
        foreach ($word in 'Blocking', 'Blocker', 'Critical', 'High', 'Major') {
            @{ Line = @("## Path x ($word)") }
            @{ Line = @('## F1 x', "- **Severity:** $word") }
        }
        # A tilde stands for an em dash, so this file stays ASCII.
        foreach ($title in 'BLOCKING: x', 'F1 [BLOCKING] x', 'F1 x BLOCKING y', 'R-01 ~ Blocking ~ x', 'F1 ~ Major: x', 'R8 ~ Major, x', 'R1 ~ Blocking. x', 'FR-614-001 ~ P0 / Blocker ~ x', 'F-1 ~ Severity: Blocking ~ x', 'RF-1 x ~ Blocking', 'R-1 ~ x. **Blocking.**') {
            @{ Line = @("## $($title.Replace('~', [string][char]0x2014))") }
        }
        @{ Line = @('## F1 x', '**BLOCKING** until fixed') }
        @{ Line = @('## F1 (Minor)', 'Severity: Blocking') }
        @{ Line = @('## F1 x', 'Severity: Blocking (Medium)') }
        @{ Line = @('## Blocking findings', '- **F1** x') }
        @{ Line = @('## Blocking findings', '| F1 | x |') }
        @{ Line = @('## Blocking findings', '### F1 x') }
        @{ Line = @('## Blocking findings', '| x | Major |') }
    ) {
        param($Line)
        $findings = @(Get-ParsedFinding $Line)

        $findings.Count | Should -Be 1
        $findings[0].IsBlocking | Should -BeTrue
    }

    It 'RF-NOT-BLOCKING "<Line>" is not blocking' -TestCases @(
        foreach ($word in 'Medium', 'Minor', 'Low', 'Info', 'Nit') {
            @{ Line = @("## F1 x ($word)") }
            @{ Line = @('## Blocking findings', "- **F1** x ($word)") }
            @{ Line = @('## Blocking findings', "| F1 | $word | x |") }
        }
        foreach ($title in 'F1 x', 'F1 ~ Minor: x', 'F1 ~ High load drops x', 'F1 `docs/high.md` x', 'F1 non-blocking x', 'F1 x (Non-blocking, Major)', 'Blocking finding CR-4 (Minor)') {
            @{ Line = @("## $($title.Replace('~', [string][char]0x2014))") }
        }
        @{ Line = @('## F1 x (Major)', 'Severity: Non-blocking') }
        @{ Line = @('## F1 x (Major)', 'Blocking: none') }
        @{ Line = @('## Blocking findings', '- **F1** x (non-blocking)') }
        @{ Line = @('## Blocking findings', '| F1 | non-blocking | Major |') }
        @{ Line = @('## Blocking finding CR-4', 'Severity: Minor') }
        @{ Line = @('## F1 BLOCKING x', 'Severity: Minor') }
    ) {
        param($Line)
        $findings = @(Get-ParsedFinding $Line)

        $findings.Count | Should -Be 1
        $findings[0].IsBlocking | Should -BeFalse
    }

    It 'RF-NOT-BLOCKING ignores "non-blocking" in descriptive prose' {
        @(Get-ParsedFinding '## F1 x (Blocking)', 'The note is non-blocking.')[0].IsBlocking | Should -BeTrue
    }
}

Describe 'PASS and malformed files' {
    It 'RF-PASS gives <Expected> finding(s) for "<Verdict>"' -TestCases @(
        @{ Verdict = 'Review-Verdict: PASS'; Expected = 0 }
        @{ Verdict = '- **Review-Verdict:** `PASS`'; Expected = 0 }
        @{ Verdict = 'Review-Verdict: REMEDIATION_REQUIRED'; Expected = 1 }
        @{ Verdict = 'Review-Verdict: AWAITING_CI'; Expected = 1 }
        @{ Verdict = ''; Expected = 1 }
        @{ Verdict = "``````text`nReview-Verdict: PASS`n``````"; Expected = 1 }
    ) {
        param($Verdict, $Expected)
        @(Get-ParsedFinding $Verdict, '## F1 (Blocking)').Count | Should -Be $Expected
    }

    It 'RF-MALFORMED parses <Case> without an error' -TestCases @(
        @{ Case = 'empty text'; Line = @(''); Expected = 0 }
        @{ Case = 'text without headings'; Line = @('F1 (Blocking)', '- **F2** x'); Expected = 0 }
        @{ Case = 'an unclosed fence'; Line = @('## F1 (Blocking)', '```', '## F2 (Blocking)'); Expected = 1 }
        @{ Case = 'a broken table row'; Line = @('## Required fixes', '|', '| F1 | x', '||'); Expected = 1 }
        @{ Case = 'an older format'; Line = @('# Remediation', '', '## 1. Wrong path', '', '**Severity**: Blocker'); Expected = 1 }
        @{ Case = 'an unclosed bold item'; Line = @('## Required fixes', '- **F1 x'); Expected = 1 }
    ) {
        param($Line, $Expected)
        @(Get-ParsedFinding $Line).Count | Should -Be $Expected
    }
}

Describe 'Get-ReviewFindingCause' {
    It 'RF-R1 "<Value>" gives <Disposition>' -TestCases @(
        @{ Value = 'awaiting_ci'; Disposition = 'wait'; Cause = 'ci_pending' }
        @{ Value = '`awaiting_ci`'; Disposition = 'wait'; Cause = 'ci_pending' }
        @{ Value = 'autonomous'; Disposition = 'rework'; Cause = 'static_analysis' }
        @{ Value = 'external_dependency'; Disposition = 'rework'; Cause = 'static_analysis' }
        @{ Value = 'policy_hold'; Disposition = 'rework'; Cause = 'static_analysis' }
        @{ Value = 'human_decision_required'; Disposition = 'rework'; Cause = 'static_analysis' }
        @{ Value = $null; Disposition = 'not stated'; Cause = 'static_analysis' }
        @{ Value = ''; Disposition = 'not stated'; Cause = 'static_analysis' }
    ) {
        param($Value, $Disposition, $Cause)
        $result = Get-ReviewFindingCause -Title 'Pyright error' -Description '' -Remediability $Value

        $result.Disposition | Should -BeExactly $Disposition
        $result.Cause | Should -BeExactly $Cause
    }

    It 'RF-R1 reads the field of a parsed finding and not its prose' {
        $findings = @(Get-ParsedFinding '## F1 (Blocking)', 'Remediability: awaiting_ci', '## F2 (Blocking)', 'The value awaiting_ci was considered.', '## F3 (Blocking)', '- **Remediability:**')

        $findings.Remediability | Should -Be @('awaiting_ci', $null, '')
        (Get-ReviewFindingCause -Title 'F2' -Description $findings[1].Description).Disposition | Should -BeExactly 'not stated'
        (Get-ReviewFindingCause -Title 'F2' -Description $findings[1].Description).Cause | Should -BeExactly 'unclassified'
    }

    It 'RF-R2 requires a divergence word for mirror_parity' {
        (Get-ReviewFindingCause -Title 'The bundle copies were edited' -Description '').Cause | Should -BeExactly 'unclassified'
        (Get-ReviewFindingCause -Title 'The bundle copies differ' -Description '').Cause | Should -BeExactly 'mirror_parity'
    }

    It 'RF-R2 ignores "<Phrase>" in a location line' -TestCases @(
        foreach ($phrase in 'pending CI', 'merge conflict', 'npm audit', 'coverage report is absent', 'quality-tiers', 'bundle copies differ', '800-line limit', 'Pyright', 'untested', 'stale wording', 'missing evidence') { @{ Phrase = $phrase } }
    ) {
        param($Phrase)
        $findings = @(Get-ParsedFinding '## F1 (Blocking)', "File: $Phrase", "- **Files:** $Phrase", "Location: $Phrase")

        (Get-ReviewFindingCause -Title $findings[0].Title -Description $findings[0].Description).Cause | Should -BeExactly 'unclassified'
    }

    It 'RF-R3 gives "<Expected>" for "<Text>"' -TestCases @(
        @{ Text = 'The coverage report is absent'; Expected = 'coverage/evidence' }
        @{ Text = 'The coverage report is absent; line coverage was 62% and below the floor'; Expected = 'coverage/evidence' }
        @{ Text = '`powershell-coverage.xml` was written by a selection run and shows 52.00%'; Expected = 'coverage/evidence' }
        @{ Text = 'Line coverage of 62.5% is below the 85% floor'; Expected = 'coverage/threshold' }
        @{ Text = 'Coverage regressed on changed lines'; Expected = 'coverage/threshold' }
        @{ Text = 'test_coverage_report_missing is below the 85 floor'; Expected = 'unclassified/' }
        @{ Text = '`reports coverage below the floor` has the wrong name'; Expected = 'unclassified/' }
        @{ Text = 'Coverage.Tests.ps1 is missing a comment'; Expected = 'unclassified/' }
    ) {
        param($Text, $Expected)
        $result = Get-ReviewFindingCause -Title $Text -Description ''

        "$($result.Cause)/$($result.SubType)" | Should -BeExactly $Expected
    }

    It 'RF-R4 gives registry_manifest for "<Text>"' -TestCases @(@{ Text = 'QT008 for a folder' }, @{ Text = 'The folder has no entry' }) {
        param($Text)
        (Get-ReviewFindingCause -Title $Text -Description '').Cause | Should -BeExactly 'registry_manifest'
    }

    It 'RF-R5 does not give document_text for the location <Path>' -TestCases @(@{ Path = '.claude/skills/a/SKILL.md' }, @{ Path = 'spec.md' }) {
        param($Path)
        $finding = @(Get-ParsedFinding '## F1 (Blocking)', "File: $Path", 'The value is not set.')[0]

        (Get-ReviewFindingCause -Title $finding.Title -Description $finding.Description).Cause | Should -BeExactly 'unclassified'
    }

    It 'RF-CAUSE gives <Cause> for "<Text>"' -TestCases @(
        @{ Text = 'The result is pending CI'; Cause = 'ci_pending' }
        @{ Text = 'The branch is behind main'; Cause = 'merge_conflict' }
        @{ Text = 'npm audit reports GHSA-1234'; Cause = 'dependency_advisory' }
        @{ Text = 'Branch coverage is below the threshold'; Cause = 'coverage' }
        @{ Text = 'The pack manifest was not updated'; Cause = 'registry_manifest' }
        @{ Text = 'The runtimes are out of sync'; Cause = 'mirror_parity' }
        @{ Text = 'The file size is above the 800-line limit'; Cause = 'file_size' }
        @{ Text = 'PSScriptAnalyzer reports a warning'; Cause = 'static_analysis' }
        @{ Text = 'The assertion cannot fail'; Cause = 'test_strength' }
        @{ Text = 'The section contradicts the rule'; Cause = 'document_text' }
        @{ Text = 'The criterion is unchecked'; Cause = 'ac_evidence_record' }
        @{ Text = 'The loop returns too early'; Cause = 'unclassified' }
    ) {
        param($Text, $Cause)
        (Get-ReviewFindingCause -Title $Text -Description '').Cause | Should -BeExactly $Cause
    }

    It 'RF-ORDER gives <First> before <Second>' -TestCases @(
        $phrases = [ordered]@{
            ci_pending = 'pending CI'; merge_conflict = 'merge conflict'; dependency_advisory = 'npm audit'; coverage = 'coverage report is absent'
            registry_manifest = 'quality-tiers'; mirror_parity = 'copies differ'; file_size = '800-line limit'; static_analysis = 'Pyright'
            test_strength = 'untested'; document_text = 'stale wording'; ac_evidence_record = 'missing evidence'
        }
        $names = @($phrases.Keys)
        for ($index = 0; $index -lt $names.Count - 1; $index++) {
            @{ First = $names[$index]; Second = $names[$index + 1]; Text = "$($phrases[$index + 1]). $($phrases[$index])." }
        }
    ) {
        param($First, $Text)
        (Get-ReviewFindingCause -Title $Text -Description '').Cause | Should -BeExactly $First
        (Get-ReviewFindingCause -Title 'F1' -Description $Text).Cause | Should -BeExactly $First
    }

    It 'RF-ORDER prefers the title to the description' {
        (Get-ReviewFindingCause -Title 'Missing evidence' -Description 'pending CI').Cause | Should -BeExactly 'ac_evidence_record'
        (Get-ReviewFindingCause -Title 'F1' -Description "The value is`npending CI").Cause | Should -BeExactly 'ci_pending'
    }
}

Describe 'Carried findings and ordering' {
    BeforeAll {
        function Get-Merged {
            param([pscustomobject[]]$Source)
            (Get-ReviewFindingSet -Source $Source).Findings
        }
    }

    It 'RF-R7-FILE counts an identifier once in one file' {
        $findings = @(Get-Merged (New-SourceFile 'active/a/remediation-inputs.md' '## F1 first (Blocking)', '## F1 second (Blocking)'))

        $findings.Title | Should -Be @('F1 first (Blocking)')
    }

    It 'RF-R7-FILE keeps <First> and <Second> separate' -TestCases @(
        @{ First = 'PA-B1'; Second = 'FA-B1' }
        @{ First = 'FR-614-001'; Second = 'FR-614-003' }
        @{ First = 'R1-1'; Second = 'R1-2' }
        @{ First = 'R1-F1'; Second = 'R2-F1' }
        @{ First = 'PA-1'; Second = 'PA-1R' }
    ) {
        param($First, $Second)
        @(Get-Merged (New-SourceFile 'active/a/remediation-inputs.md' "## $First x (Blocking)", "## $Second x (Blocking)")).Identifier | Should -Be @($First, $Second)
    }

    It 'RF-R7-ACROSS gives <Expected> finding(s) for <Case>' -TestCases @(
        @{ Case = 'the same identifier and title'; Path = 'active/a/2/remediation-inputs.md'; Title = 'F1 (Blocking) wrong path'; Expected = 1 }
        @{ Case = 'another case and repeated whitespace'; Path = 'active/a/2/remediation-inputs.md'; Title = 'F1  (blocking)  Wrong   PATH'; Expected = 1 }
        @{ Case = 'a different title'; Path = 'active/a/2/remediation-inputs.md'; Title = 'F1 (Blocking) other'; Expected = 2 }
        @{ Case = 'a different feature'; Path = 'active/b/remediation-inputs.md'; Title = 'F1 (Blocking) wrong path'; Expected = 2 }
        @{ Case = 'a different identifier'; Path = 'active/a/2/remediation-inputs.md'; Title = 'F2 (Blocking) wrong path'; Expected = 2 }
    ) {
        param($Path, $Title, $Expected)
        $sources = @((New-SourceFile 'active/a/1/remediation-inputs.md' '## F1 (Blocking) wrong path'), (New-SourceFile $Path "## $Title"))

        @(Get-Merged $sources).Count | Should -Be $Expected
    }

    It 'RF-R7-ACROSS joins findings that a later file links' {
        # The third file holds the titles of both earlier findings under one identifier.
        $sources = @(
            (New-SourceFile 'active/a/1/remediation-inputs.md' '## F1 (Blocking) x')
            (New-SourceFile 'active/a/2/remediation-inputs.md' '## F1 (Blocking) y')
            (New-SourceFile 'active/a/3/remediation-inputs.md' '## F1 (Blocking) y', '## F1 (Blocking) x')
        )
        $findings = @(Get-Merged $sources)

        $findings.Title | Should -Be @('F1 (Blocking) x')
        $findings[0].Sources | Sort-Object | Should -Be @('active/a/1/remediation-inputs.md', 'active/a/2/remediation-inputs.md', 'active/a/3/remediation-inputs.md')
    }

    It 'RF-R7-NOID merges by title and separates by title' {
        $sources = @(
            (New-SourceFile 'active/a/1/remediation-inputs.md' '## Wrong path (Major)', '## Wrong path (Major)')
            (New-SourceFile 'active/a/2/remediation-inputs.md' '## wrong path (major)', '## Other (Major)')
        )
        @(Get-Merged $sources).Title | Should -Be @('Wrong path (Major)', 'Other (Major)')
    }

    It 'RF-R7-GENERIC compares "<Title>" by the first description line' -TestCases @(@{ Title = 'Finding R1 (code review F1)' }, @{ Title = 'R1' }, @{ Title = 'Finding R1' }) {
        param($Title)
        $number = 0
        $files = foreach ($case in @('Severity: Blocking', 'The path is wrong.'), @('- **Severity:** Major', 'File: `a`', '', 'The path  is wrong.', 'More.'), @('Severity: Blocking', 'The name is wrong.')) {
            $number++
            New-SourceFile "active/a/$number/remediation-inputs.md" (@("## $Title") + $case)
        }

        @(Get-Merged $files[0, 1]).Count | Should -Be 1
        @(Get-Merged $files[0, 2]).Count | Should -Be 2
    }

    It 'RF-R7-EARLIEST takes every value from the earliest occurrence (<Case>)' -TestCases @(
        @{ Case = 'the earlier path sorts later'; First = 'active/a/z/remediation-inputs.2026-10-01.md'; Later = 'active/a/b/remediation-inputs.2026-11-01.md'; Date = '2026-10-01' }
        @{ Case = 'undated sorts last'; First = 'active/a/z/remediation-inputs.2026-10-01.md'; Later = 'active/a/b/remediation-inputs.md'; Date = '2026-10-01' }
        @{ Case = 'equal dates use path order'; First = 'active/a/B/remediation-inputs.2026-10-01.md'; Later = 'active/a/a/remediation-inputs.2026-10-01.md'; Date = '2026-10-01' }
    ) {
        param($First, $Later, $Date)
        $sources = @(
            (New-SourceFile $Later '## F1 (Blocking) x', 'Remediability: awaiting_ci')
            (New-SourceFile $First '## F1 (Blocking) x', 'Remediability: autonomous', 'Pyright fails.')
        )
        $findings = @(Get-Merged $sources)

        $findings.Count | Should -Be 1
        $findings[0].Date | Should -BeExactly $Date
        $findings[0].Cause | Should -BeExactly 'static_analysis'
        $findings[0].Disposition | Should -BeExactly 'rework'
        $findings[0].Sources | Should -Be @($First, $Later)
    }

    It 'RF-STABLE gives identical findings, report, and sample for a reversed file order' {
        $sources = @(
            (New-SourceFile 'active/a/remediation-inputs.md' '## F2 (Blocking) x', '## F1 (Blocking) y')
            (New-SourceFile 'active/B/remediation-inputs.md' '## F3 (Blocking) z', '## F4 (Major) z')
            (New-SourceFile 'active/A/remediation-inputs.md' '## F5 (Blocking) w')
        )
        $forward = Get-ReviewFindingSet -Source $sources
        $reversed = Get-ReviewFindingSet -Source $sources[2, 1, 0]

        # Ordinal order puts upper case before lower case, and findings keep their file position.
        $forward.Findings.Identifier | Should -Be @('F5', 'F3', 'F4', 'F2', 'F1')
        ($reversed | ConvertTo-Json -Depth 5) | Should -BeExactly ($forward | ConvertTo-Json -Depth 5)
        Format-ReviewFindingReport -FindingSet $reversed | Should -Be (Format-ReviewFindingReport -FindingSet $forward)
        $samples = foreach ($set in $forward, $reversed) { (Format-ReviewFindingSample -Seed 7 -Sample @(Get-ReviewFindingSample -Finding $set.Findings -Seed 7 -Size 5)) -join "`n" }
        $samples[1] | Should -BeExactly $samples[0]
    }
}
