# Pester tests for the sample, label, and report functions of scripts/dev-tools/ReviewFinding.psm1 (issue #1335). Case names begin with the
# identifiers of the test inventory in the issue plan. All input is inline text, no test
# writes a file, and no live finding file is read.

BeforeAll {
    Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath '../../../scripts/dev-tools/ReviewFinding.psm1') -Force -ErrorAction Stop

    function New-SourceFile {
        [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Builds an object in memory.')]
        param([string]$RelativePath, [string[]]$Line)
        [pscustomobject]@{ RelativePath = $RelativePath; Text = $Line -join "`n" }
    }
}

AfterAll {
    Remove-Module -Name ReviewFinding -Force -ErrorAction SilentlyContinue
}

Describe 'Blind sample' {
    BeforeAll {
        $script:sampleSet = @((Get-ReviewFindingSet -Source @(
                    foreach ($number in 1..9) {
                        New-SourceFile "active/f$number/remediation-inputs.2026-12-01.md" "## F$number (Blocking) Pyright  error", 'Remediability: autonomous', '~~~~', 'example', '~~~~'
                    })).Findings)
    }

    It 'RF-SAMPLE is fixed by its seed' {
        $first = @(Get-ReviewFindingSample -Finding $sampleSet -Seed 1 -Size 5).Identifier
        $again = @(Get-ReviewFindingSample -Finding $sampleSet -Seed 1 -Size 5).Identifier
        $other = @(Get-ReviewFindingSample -Finding $sampleSet -Seed 2 -Size 5).Identifier

        $again | Should -Be $first
        ($other -join ',') | Should -Not -BeExactly ($first -join ',')
        @($first | Select-Object -Unique).Count | Should -Be 5
    }

    It 'RF-SAMPLE shows source, title, and text, and adds no classifier output' {
        $sample = @(Get-ReviewFindingSample -Finding $sampleSet[0] -Seed 1 -Size 1)

        $text = @(Format-ReviewFindingSample -Sample $sample -Seed 1) -join "`n"

        $text | Should -BeExactly (@(
                '# Blind sample of review findings', '', '- Seed: 1', '- Size: 1', '', '## S1', '',
                '- Source: active/f1/remediation-inputs.2026-12-01.md', '- Title: F1 (Blocking) Pyright error', '',
                '~~~~~', '## F1 (Blocking) Pyright  error', 'Remediability: autonomous', '~~~~', 'example', '~~~~', '~~~~~'
            ) -join "`n")
    }

    It 'RF-SAMPLE-SIZE accepts the eligible count and rejects one more and zero' {
        @(Get-ReviewFindingSample -Finding $sampleSet -Seed 1 -Size 9).Count | Should -Be 9
        { Get-ReviewFindingSample -Finding $sampleSet -Seed 1 -Size 10 } | Should -Throw 'The sample size 10 is larger than the 9 eligible findings.'
        { Get-ReviewFindingSample -Finding $sampleSet -Seed 1 -Size 0 } | Should -Throw 'The sample size must be at least 1: 0'
    }

    It 'RF-EXCLUDE excludes a finding by any occurrence, ignoring blank rows' -TestCases @(@{ Listed = 'active/a/1/remediation-inputs.md' }, @{ Listed = 'active/a/2/remediation-inputs.md' }) {
        param($Listed)
        $findings = (Get-ReviewFindingSet -Source @(
                (New-SourceFile 'active/a/1/remediation-inputs.md' '## F1 (Blocking) x')
                (New-SourceFile 'active/a/2/remediation-inputs.md' '## F1 (Blocking) x')
                (New-SourceFile 'active/a/3/remediation-inputs.md' '## F2 (Blocking) y')
            )).Findings

        @(Get-ReviewFindingSample -Finding $findings -Seed 1 -Size 1 -ExcludeText "`r`n$Listed`r`n`n").Identifier | Should -Be @('F2')
        { Get-ReviewFindingSample -Finding $findings -Seed 1 -Size 2 -ExcludeText $Listed } | Should -Throw '*larger than the 1 eligible*'
    }

    It 'RF-EXCLUDE does not offer findings that share a path and title' {
        $findings = (Get-ReviewFindingSet -Source (New-SourceFile 'active/a/remediation-inputs.md' '## Finding', 'Severity: Major', 'One.', '## Finding', 'Severity: Major', 'Two.', '## F2 (Major)')).Findings

        $findings.Count | Should -Be 3
        @(Get-ReviewFindingSample -Finding $findings -Seed 1 -Size 1).Identifier | Should -Be @('F2')
        { Get-ReviewFindingSample -Finding $findings -Seed 1 -Size 2 } | Should -Throw '*larger than the 1 eligible*'
    }
}

Describe 'Hand labels' {
    BeforeAll {
        $script:labelSet = @((Get-ReviewFindingSet -Source @(
                    (New-SourceFile 'active/a/remediation-inputs.md' '## F1 (Major) Pyright  error', '## F2 (Major) untested', '## F3 (Major) other', '## Finding', 'Severity: Major', 'One.', '## Finding', 'Severity: Major', 'Two.')
                )).Findings)
        $script:labelPath = 'active/a/remediation-inputs.md'
    }

    It 'RF-LABELS counts by classifier, by hand, and agreed' {
        $labels = "$labelPath`tF1 (Major)   Pyright error`tstatic_analysis`r`n$labelPath`tF2 (Major) untested`tnot_a_finding`n`n$labelPath`tF3 (Major) other`tfile_size`n"

        $result = Get-ReviewFindingAgreement -Finding $labelSet -LabelText $labels

        "$($result.Labelled) $($result.Agreed) $($result.NotAFinding)" | Should -BeExactly '3 1 1'
        $rows = foreach ($cause in 'static_analysis', 'test_strength', 'file_size', 'unclassified') { $row = $result.ByCause[$cause]; "$($row.Classifier) $($row.Hand) $($row.Agreed)" }
        $rows | Should -Be @('1 1 1', '1 0 0', '0 1 0', '1 0 0')
    }

    It 'RF-LABELS rejects <Case>' -TestCases @(
        @{ Case = 'a row without three columns'; Row = "PATH`tF3 (Major) other"; Message = 'Label row 1 does not have three columns.' }
        @{ Case = 'a row that matches nothing'; Row = "PATH`tF9`tcoverage"; Message = 'Label row 1 does not select a single finding: active/a/remediation-inputs.md' }
        @{ Case = 'a row that matches two findings'; Row = "PATH`tFinding`tcoverage"; Message = 'Label row 1 does not select a single finding: active/a/remediation-inputs.md' }
        @{ Case = 'an unknown label'; Row = "PATH`tF3 (Major) other`tlogic"; Message = 'Label row 1 has an unknown label: logic' }
        @{ Case = 'a repeated row'; Row = "PATH`tF3 (Major) other`tcoverage`nPATH`tF3 (Major) other`tcoverage"; Message = 'Label row 2 repeats a labelled finding: active/a/remediation-inputs.md' }
    ) {
        param($Row, $Message)
        $text = $Row.Replace('PATH', $labelPath)
        { Get-ReviewFindingAgreement -Finding $labelSet -LabelText $text } | Should -Throw $Message
    }
}

Describe 'Report' {
    BeforeAll {
        $script:reportSet = Get-ReviewFindingSet -Source @(
            (New-SourceFile 'active/a/remediation-inputs.2026-09-30.md' '## F1 (Major) Pyright')
            (New-SourceFile 'active/a/remediation-inputs.2026-10-01.md' '## F2 (Major) Pyright', 'Remediability: autonomous', '## F3 (Major) Ruff', 'Remediability: awaiting_ci')
            (New-SourceFile 'active/b/remediation-inputs.2026-11-19.md' '## F4 (Major) Pyright', '## F5 (Major) coverage report is absent')
            (New-SourceFile 'active/c/remediation-inputs.2026-11-20.md' '## F6 (Major) coverage is below the 85 floor')
            (New-SourceFile 'active/d/remediation-inputs.md' '## F7 (Major) other')
            (New-SourceFile 'active/e/remediation-inputs.md' 'Review-Verdict: PASS', '## F8 (Major)')
            (New-SourceFile 'active/f/remediation-inputs.md' '## F9 (Minor)')
            (New-SourceFile 'active/g/remediation-inputs.md' 'No heading')
        )
        $script:report = @(Format-ReviewFindingReport -FindingSet $reportSet)

        function Get-ReportSection {
            param([string[]]$Report, [string]$Heading)
            $start = [Array]::IndexOf($Report, "## $Heading")
            $end = $start + 1
            while ($end -lt $Report.Count -and -not $Report[$end].StartsWith('## ')) { $end++ }
            $Report[$start..($end - 1)]
        }
        $script:causeOrder = 'ci_pending', 'merge_conflict', 'dependency_advisory', 'coverage', 'registry_manifest', 'mirror_parity', 'file_size', 'static_analysis', 'test_strength', 'document_text', 'ac_evidence_record', 'unclassified'
    }

    It 'RF-REPORT-PERIOD prints the four periods in order' {
        @($report | Where-Object { $_.StartsWith('## Period') }) | Should -Be @('## Period: before 2026-10-01', '## Period: 2026-10-01 to 2026-11-19', '## Period: from 2026-11-20', '## Period: undated')
    }

    It 'RF-REPORT-PERIOD puts <Row> in the period <Period>' -TestCases @(
        @{ Period = 'before 2026-10-01'; Row = '| `static_analysis` | 1 | 1 | 0 | 0 | 1 |' }
        @{ Period = '2026-10-01 to 2026-11-19'; Row = '| `static_analysis` | 2 | 2 | 0 | 1 | 1 |' }
        @{ Period = '2026-10-01 to 2026-11-19'; Row = '| `ci_pending` | 1 | 1 | 1 | 0 | 0 |' }
        @{ Period = 'from 2026-11-20'; Row = '| `coverage` | 1 | 1 | 0 | 0 | 1 |' }
        @{ Period = 'undated'; Row = '| `unclassified` | 1 | 1 | 0 | 0 | 1 |' }
    ) {
        param($Period, $Row)
        Get-ReportSection $report "Period: $Period" | Should -Contain $Row
    }

    It 'RF-REPORT-COUNTS prints every cause in order with features before findings' {
        foreach ($heading in 'Causes, all periods', 'Period: undated') {
            $section = @(Get-ReportSection $report $heading)
            @($section | Where-Object { $_ -match '^\| `' } | ForEach-Object { ($_ -split '`')[1] }) | Should -Be $causeOrder
            @($section | Where-Object { $_.StartsWith('| Cause | Distinct features | Distinct findings | Wait | Rework | Not stated |') }).Count | Should -Be 1
        }
        # Issue folder a holds two of the three findings, and counts once.
        Get-ReportSection $report 'Causes, all periods' | Should -Contain '| `static_analysis` | 2 | 3 | 0 | 1 | 2 | not sampled |'
        Get-ReportSection $report 'Causes, all periods' | Should -Contain '| `merge_conflict` | 0 | 0 | 0 | 0 | 0 | not sampled |'
    }

    It 'RF-REPORT-COUNTS prints the coverage sub-types' {
        $section = Get-ReportSection $report 'Coverage sub-types, all periods'
        $section | Should -Contain '| `evidence` | 1 | 1 | 0 | 0 | 1 |'
        $section | Should -Contain '| `threshold` | 1 | 1 | 0 | 0 | 1 |'
    }

    It 'RF-REPORT-FILES prints the file and unclassified counts' {
        $section = Get-ReportSection $report 'Input'
        $section | Should -Contain '- Files read: 8'
        $section | Should -Contain '- Files with no parsed finding, including files with the verdict PASS: 2'
        $section | Should -Contain '- Files with only non-blocking findings: 1'
        $section | Should -Contain '- Distinct blocking findings: 7'
        $section | Should -Contain '- Unclassified findings: 1'
    }

    It 'RF-REPORT-AGREEMENT prints the agreement in the row of the cause' {
        $labels = "active/a/remediation-inputs.2026-09-30.md`tF1 (Major) Pyright`tstatic_analysis`nactive/d/remediation-inputs.md`tF7 (Major) other`tfile_size"
        $agreement = Get-ReviewFindingAgreement -Finding $reportSet.Findings -LabelText $labels

        $section = Get-ReportSection @(Format-ReviewFindingReport -FindingSet $reportSet -Agreement $agreement) 'Causes, all periods'

        $section | Should -Contain '| `static_analysis` | 2 | 3 | 0 | 1 | 2 | 1 / 1 / 1 |'
        $section | Should -Contain '| `file_size` | 0 | 0 | 0 | 0 | 0 | 0 / 1 / 0 |'
        $section | Should -Contain '| `coverage` | 2 | 2 | 0 | 0 | 2 | not sampled |'
        ($section -join "`n") | Should -Match 'agree on 1 of 2 labelled findings'
        @($report | Where-Object { $_ -match '^\| `.*\| not sampled \|$' }).Count | Should -Be 12
    }

    It 'RF-REPORT-LIMITS states "<Text>"' -TestCases @(
        @{ Text = 'whose title was reworded is counted again' }
        @{ Text = 'added later change a regenerated report' }
        @{ Text = 'There is no pass threshold' }
        @{ Text = 'hand-grouped frequencies in `spec.md` come from reading findings and are separate from these totals' }
    ) {
        param($Text)
        (Get-ReportSection $report 'Method and limits') -join "`n" | Should -BeLike "*$($Text.Replace('`', '``'))*"
    }
}
