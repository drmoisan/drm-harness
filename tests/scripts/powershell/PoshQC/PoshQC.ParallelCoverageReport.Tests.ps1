Set-StrictMode -Version Latest

# Unit tests for New-PoshQCParallelCoverageReport in scripts/powershell/PoshQC/PoshQC.ParallelCoverage.psm1 (issue
# #1364). Commands, hits, and reports are held in memory; no test reads or writes a coverage report.

BeforeAll {
    # Module-collision guard: keep exactly one PoshQC instance, loaded from the repo-root module.
    $modulePath = Join-Path $PSScriptRoot '../../../../scripts/powershell/PoshQC/PoshQC.psm1'
    $resolvedModulePath = (Resolve-Path -Path $modulePath).Path
    foreach ($module in Get-Module -Name PoshQC) {
        $loadedPath = if ($module.Path) { (Resolve-Path -Path $module.Path).Path } else { $null }
        if ($loadedPath -ne $resolvedModulePath) {
            Remove-Module -ModuleInfo $module -Force
        }
    }

    Import-Module -Name $resolvedModulePath -Force

    # Turns 'path:line:column' words into command records.
    $script:NewCommand = {
        param([string[]] $Word)
        foreach ($item in $Word) {
            $null = $item -match '^(.+):(\d+):(\d+)$'
            [pscustomobject]@{ File = $Matches[1]; StartLine = [int] $Matches[2]; StartColumn = [int] $Matches[3] }
        }
    }
    $script:NewReport = {
        param([object[]] $Command, [object[]] $HitText, [string] $Root = '/r')
        InModuleScope PoshQC -Parameters @{ Command = $Command; HitText = $HitText; Root = $Root } {
            param($Command, $HitText, $Root)
            New-PoshQCParallelCoverageReport -Command $Command -HitText $HitText -Root $Root
        }
    }
    $script:GetLine = {
        param([string] $Report)
        (@(([xml] $Report).SelectNodes('//line') | ForEach-Object { "$($_.nr):$($_.ci)/$($_.mi)" }) -join ' ')
    }
    $script:Commands = @(& $script:NewCommand '/r/scripts/a.ps1:1:1', '/r/scripts/a.ps1:1:9', '/r/scripts/a.ps1:2:1', '/r/top.psm1:5:3')
}

Describe 'New-PoshQCParallelCoverageReport (issue #1364)' {
    It 'CR01-FIXED-TEXT writes packages, source files, lines, and the two counters of every level' {
        $report = & $script:NewReport $script:Commands @("/r/scripts/a.ps1`t1`t9`n")
        $report | Should -BeExactly (
            '<?xml version="1.0" encoding="utf-8" standalone="no"?><!DOCTYPE report PUBLIC "-//JACOCO//DTD Report 1.1//EN" "report.dtd"><report name="Pester">' +
            '<package name="scripts"><sourcefile name="a.ps1">' +
            '<line nr="1" mi="1" ci="1" mb="0" cb="0" />' + "`n" + '<line nr="2" mi="1" ci="0" mb="0" cb="0" />' + "`n" +
            '<counter type="INSTRUCTION" missed="2" covered="1" /><counter type="LINE" missed="1" covered="1" /></sourcefile>' + "`n" +
            '<counter type="INSTRUCTION" missed="2" covered="1" /><counter type="LINE" missed="1" covered="1" /></package>' + "`n" +
            '<package name="."><sourcefile name="top.psm1"><line nr="5" mi="1" ci="0" mb="0" cb="0" />' + "`n" +
            '<counter type="INSTRUCTION" missed="1" covered="0" /><counter type="LINE" missed="1" covered="0" /></sourcefile>' + "`n" +
            '<counter type="INSTRUCTION" missed="1" covered="0" /><counter type="LINE" missed="1" covered="0" /></package>' + "`n" +
            '<counter type="INSTRUCTION" missed="3" covered="1" /><counter type="LINE" missed="2" covered="1" /></report>')
    }

    It 'CR02-EQUALS-PESTER-COUNTS has the line and instruction counts of the report that Pester writes' {
        # Arrange: Pester's writer needs the function name and the hit count of each command.
        $hit = '/r/scripts/a.ps1:1:9', '/r/top.psm1:5:3'
        $pesterCommands = @($script:Commands | ForEach-Object {
                $hitCount = [int] ("$($_.File):$($_.StartLine):$($_.StartColumn)" -in $hit)
                [pscustomobject]@{ File = $_.File; StartLine = $_.StartLine; StartColumn = $_.StartColumn; Function = 'Get-Thing'; Breakpoint = @{ HitCount = $hitCount } }
            })
        $pesterReport = InModuleScope Pester -Parameters @{ Command = $pesterCommands } {
            param($Command)
            Get-JaCoCoReportXml -CommandCoverage $Command -CoverageReport ([pscustomobject]@{ NumberOfCommandsAnalyzed = $Command.Count }) -TotalMilliseconds 1 -ReportRoot '/r'
        }

        # Act: the merge of a single report recomputes its counters in the format of a concurrent run.
        $expected = [xml] (Merge-PoshQCCoverageReport -CoverageXml @($pesterReport))
        $actual = [xml] (& $script:NewReport $script:Commands @("/r/scripts/a.ps1`t1`t9`n/r/top.psm1`t5`t3`n"))

        # Assert
        $describe = {
            param([xml] $Report)
            foreach ($file in $Report.SelectNodes('//sourcefile')) {
                $lines = @($file.SelectNodes('line') | ForEach-Object { "$($_.nr):$($_.ci)/$($_.mi)" }) -join ' '
                $counters = @($file.SelectNodes('counter') | ForEach-Object { "$($_.type)=$($_.covered)/$($_.missed)" } | Sort-Object) -join ' '
                "$($file.ParentNode.name)|$($file.name)|$lines|$counters"
            }
        }
        $expectedText = @(& $describe $expected | Sort-Object) -join "`n"
        $expectedText | Should -Match 'scripts\|a.ps1\|1:1/1 2:0/1'
        (@(& $describe $actual | Sort-Object) -join "`n") | Should -BeExactly $expectedText
    }

    It 'CR03-UNION covers a command that any batch executed, and counts it once' {
        $report = & $script:NewReport $script:Commands @("/r/scripts/a.ps1`t1`t1`n/r/scripts/a.ps1`t2`t1`n", "/r/scripts/a.ps1`t1`t9`n/r/scripts/a.ps1`t2`t1`n")
        & $script:GetLine $report | Should -BeExactly '1:2/0 2:1/0 5:0/1'
    }

    It 'CR04-EMPTY-HITS accepts a batch that executed no measured command' {
        & $script:GetLine (& $script:NewReport $script:Commands @('')) | Should -BeExactly '1:0/2 2:0/1 5:0/1'
    }

    It 'CR05-MALFORMED-HITS rejects a row that <Case>' -ForEach @(
        @{ Case = 'is cut off'; Row = "/r/scripts/a.ps1`t1" }
        @{ Case = 'is not tab-separated'; Row = '<report><unclosed>' }
        @{ Case = 'names an unknown command'; Row = "/r/scripts/a.ps1`t3`t1" }
    ) {
        { & $script:NewReport $script:Commands @("/r/scripts/a.ps1`t1`t9`n$Row`n") } | Should -Throw '*names no measured command*'
    }

    It 'CR06-MISSING-HITS rejects an absent hits text instead of reading it as no coverage' {
        { & $script:NewReport $script:Commands @("/r/scripts/a.ps1`t1`t9`n", $null) } | Should -Throw '*Batch 2 wrote no coverage hits*'
    }

    It 'CR07-NON-ASCII-PATH keeps a path with non-ASCII text and XML characters' {
        $folder = "gr$([char] 0xF6)$([char] 0xDF)e & $([char] 0x5DE5)$([char] 0x5177)"
        $file = "$([char] 0xE9)<1>.ps1"
        $command = & $script:NewCommand "/r/$folder/${file}:1:1"
        $report = [xml] (& $script:NewReport @($command) @("/r/$folder/$file`t1`t1`n"))
        $report.report.package.name | Should -BeExactly $folder
        $report.report.package.sourcefile.name | Should -BeExactly $file
        $report.report.package.sourcefile.line.ci | Should -Be '1'
    }

    It 'CR08-SEPARATORS gives the same package for <Root>' -ForEach @(
        @{ Root = '/r/repo'; File = '/r/repo/scripts/ci/a.ps1' }
        @{ Root = 'C:\r\repo'; File = 'C:\r\repo\scripts\ci\a.ps1' }
        @{ Root = 'c:\R\repo\'; File = 'C:\r\repo\scripts\ci\a.ps1' }
    ) {
        $command = [pscustomobject]@{ File = $File; StartLine = 1; StartColumn = 1 }
        $report = [xml] (& $script:NewReport @($command) @("$File`t1`t1`r`n") -Root $Root)
        $report.report.package.name | Should -BeExactly 'scripts/ci'
        $report.report.package.sourcefile.name | Should -BeExactly 'a.ps1'
        $report.report.package.sourcefile.line.ci | Should -Be '1'
    }

    Context 'readers of the report' {
        BeforeAll {
            $script:ReportText = & $script:NewReport $script:Commands @("/r/scripts/a.ps1`t1`t9`n/r/top.psm1`t5`t3`n")
        }

        It 'CR09-READERS Get-PoshQCCoverageLineSummary reads the repository line coverage' {
            $summary = Get-PoshQCCoverageLineSummary -CoverageXml $script:ReportText
            "$($summary.covered)/$($summary.total) $($summary.percent)" | Should -BeExactly '2/3 66.67'
        }

        It 'CR09-READERS the runtime-tier command reads repository and per-file line coverage' {
            $modulePath = Join-Path $PSScriptRoot '../../../../.claude/skills/test-execution-policy/scripts/TestCadenceCoverage.psm1'
            $module = Import-Module $modulePath -Force -PassThru
            try {
                $coverage = & $module { param($Text) ConvertFrom-TestCadencePesterCoverage -Text $Text } $script:ReportText
            } finally {
                Remove-Module -ModuleInfo $module
            }
            $coverage.RepoLine | Should -Be 66.67
            (@($coverage.Files | ForEach-Object { "$($_.path)=$($_.line_coverage)" }) -join ',') | Should -BeExactly 'scripts/a.ps1=50,./top.psm1=100'
        }

        It 'CR09-READERS the Claude review hook reads the repository line coverage' {
            . (Join-Path $PSScriptRoot '../../../../.claude/hooks/validate-feature-review-coverage-metrics.ps1')
            Mock Get-ArtifactFileContent { [pscustomobject]@{ Exists = $true; Text = $script:ReportText } }
            Get-JacocoRepoCoverage -Path 'report.xml' | Should -Be 66.67
        }

        It 'CR09-READERS the Codex review hook reads the repository line coverage' {
            # The Codex hook runs when it is dot-sourced, so only its reading function is loaded.
            $hookPath = Join-Path $PSScriptRoot '../../../../.codex/hooks/validate-feature-review-coverage.ps1'
            $ast = [System.Management.Automation.Language.Parser]::ParseFile((Resolve-Path -LiteralPath $hookPath).Path, [ref] $null, [ref] $null)
            $function = $ast.Find({ param($Node) $Node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $Node.Name -eq 'Get-JacocoRepoCoverage' }, $true)
            . ([scriptblock]::Create($function.Extent.Text))
            Mock Test-Path { $true }
            Mock Get-Content { $script:ReportText }
            Get-JacocoRepoCoverage -Path 'report.xml' | Should -Be 66.67
        }
    }
}
