#Requires -Version 7.0
<#
.SYNOPSIS
    Tests of TestCadenceDiagnostic.psm1 (issue #1244, rule DG): the parallel, lanes, and outliers checks,
    the not-run result, the result fields, the check order, and the absence of clock reads.
.DESCRIPTION
    Every JUnit text and policy text is held in memory, and so is every test-file text except those of the
    TCD-LANES-REPO-FILE and TCD-LANES-SOURCES-CLEAN rows, which read committed test files. No test writes a
    file.
#>

BeforeAll {
    $repositoryRoot = (Resolve-Path -LiteralPath (Join-Path -Path $PSScriptRoot -ChildPath '../../../..')).ProviderPath
    Import-Module (Join-Path -Path $repositoryRoot -ChildPath '.claude/skills/test-execution-policy/scripts/TestCadenceDiagnostic.psm1') -Force
    $script:Config = @{
        outlier = @{ medianMultiplier = 10; floorSeconds = 60 }
        suites  = @{ pester = @{ junitArtifacts = @('poshqc-test-results-shard-1') }; pytest = @{ junitArtifacts = @('python-coverage-shard-1') }; jest = @{ junitArtifacts = @() } }
    }
    $script:Workspace = 'D:\a\drm-harness\drm-harness\'

    function Get-TcdPesterJUnit {
        # Returns Pester JUnit text with one testsuite per (path, seconds, tests) entry.
        param([object[]] $File)
        $suites = foreach ($entry in $File) { '<testsuite name="{0}{1}" tests="{2}" time="{3}" />' -f $script:Workspace, $entry[0].Replace('/', '\'), $entry[2], $entry[1] }
        return '<testsuites>' + ($suites -join '') + '</testsuites>'
    }

    function Get-TcdPytestJUnit {
        # Returns pytest JUnit text with one testcase per (classname, seconds) entry.
        param([object[]] $Case)
        $cases = foreach ($entry in $Case) { '<testcase classname="{0}" name="t" time="{1}" />' -f $entry[0], $entry[1] }
        return '<testsuites><testsuite name="pytest" tests="{0}">' -f @($Case).Count + ($cases -join '') + '</testsuite></testsuites>'
    }

    function ConvertTo-TcdJUnit {
        # Parses each JUnit text for the runner.
        param([string[]] $Text, [string] $Runner)
        return @($Text | ForEach-Object { ConvertFrom-TestCadenceJUnit -Text $_ -Runner $Runner })
    }

    function Get-TcdTaggedLaneResult {
        # Runs the lanes check over one Pester file whose text is given, with the built-in lane policy.
        param([string] $Text)
        $content = $Text
        $junit = ConvertTo-TcdJUnit @(Get-TcdPesterJUnit @(, @('tests/scripts/a.Tests.ps1', 1, 1))) 'pester'
        return Test-TestCadenceLanes -JUnit $junit -Runner pester -ReadText { param([string] $Path) if ($Path -eq 'tests/scripts/a.Tests.ps1') { $content } }.GetNewClosure()
    }

    $script:RepositoryRoot = $repositoryRoot
    $script:NoText = { param([string] $Path) $null = $Path; $null }
    $script:TwoShards = @((Get-TcdPesterJUnit @(, @('tests/scripts/a.Tests.ps1', 1, 3))), (Get-TcdPesterJUnit @(, @('tests/scripts/b.Tests.ps1', 2, 4))))
}

Describe 'TestCadenceDiagnostic parallel check (DG-2)' {
    It 'TCD-PARALLEL-PASS passes with two shard JUnit files that ran tests' {
        $result = Test-TestCadenceParallel -JUnit (ConvertTo-TcdJUnit $script:TwoShards 'pester') -ShardCount 2
        $result.status | Should -BeExactly 'pass'
        $result.reason | Should -BeExactly 'PARALLEL_OK'
        $result.worker_count | Should -Be 2
    }

    It 'TCD-PARALLEL-SINGLE-WORKER fails with <Workers> worker(s)' -ForEach @(
        @{ Workers = 1; Shards = @(@('tests/scripts/a.Tests.ps1', 1, 3), @('tests/scripts/b.Tests.ps1', 0, 0)) }
        @{ Workers = 0; Shards = @(, @('tests/scripts/a.Tests.ps1', 0, 0)) }
    ) {
        $text = @($Shards | ForEach-Object { Get-TcdPesterJUnit @(, $_) })
        $result = Test-TestCadenceParallel -JUnit (ConvertTo-TcdJUnit $text 'pester') -ShardCount $null
        $result.status | Should -BeExactly 'fail'
        $result.reason | Should -BeExactly 'DIAGNOSTIC_SINGLE_WORKER'
        $result.worker_count | Should -Be $Workers
    }

    It 'TCD-PARALLEL-NO-JUNIT fails when <Case>' -ForEach @(
        @{ Case = 'no JUnit artifact is configured'; Suite = 'jest'; Files = @() }
        @{ Case = 'the artifact holds no JUnit file'; Suite = 'pester'; Files = @([pscustomobject]@{ Name = 'a/powershell-coverage.xml'; Text = '<report name="x" />' }) }
    ) {
        $result = Invoke-TestCadenceDiagnose -Suite @($Suite) -RunId 1 -Config $script:Config -GetArtifactFile { $Files }.GetNewClosure() -ReadText $script:NoText
        $parallel = $result.suites[0].checks[0]
        $parallel.status | Should -BeExactly 'fail'
        $parallel.reason | Should -BeExactly 'DIAGNOSTIC_NO_JUNIT'
    }

    It 'TCD-PARALLEL-SHARD-COUNT reports the shard count for information only' {
        $files = @(
            [pscustomobject]@{ Name = 's1/pester-junit.xml'; Text = $script:TwoShards[0] }, [pscustomobject]@{ Name = 's1/shard-files.json'; Text = '[]' },
            [pscustomobject]@{ Name = 's2/pester-junit.xml'; Text = $script:TwoShards[1] }, [pscustomobject]@{ Name = 's2/shard-files.json'; Text = '[]' }
        )
        $result = Invoke-TestCadenceDiagnose -Suite @('pester') -RunId 1 -Config $script:Config -GetArtifactFile { $files }.GetNewClosure() -ReadText $script:NoText
        $result.suites[0].checks[0].shard_count | Should -Be 2
        $result.suites[0].checks[0].status | Should -BeExactly 'pass'
    }
}

Describe 'TestCadenceDiagnostic lanes check (DG-3)' {
    It 'TCD-LANES-SUFFIX-CASE matches the integration suffix ignoring letter case' {
        $junit = ConvertTo-TcdJUnit @(Get-TcdPesterJUnit @(@('tests/scripts/Gate.INTEGRATION.Tests.ps1', 1, 1), @('tests/scripts/b.Tests.ps1', 1, 1))) 'pester'
        $result = Test-TestCadenceLanes -JUnit $junit -Runner pester -ReadText $script:NoText
        $result.reason | Should -BeExactly 'DIAGNOSTIC_LANE_IN_UNIT_RUN'
        @($result.files | ForEach-Object { $_.path }) | Should -Be @('tests/scripts/Gate.INTEGRATION.Tests.ps1')
        $result.files[0].lane | Should -BeExactly 'integration'
    }

    It 'TCD-LANES-PESTER-TAG adds a file tagged <Tag>' -ForEach @(@{ Tag = 'Integration'; Lane = 'integration' }, @{ Tag = 'Golden'; Lane = 'golden' }) {
        $text = "Describe 'x' -Tag '$Tag' { It 'y' { } }"
        $junit = ConvertTo-TcdJUnit @(Get-TcdPesterJUnit @(, @('tests/scripts/a.Tests.ps1', 1, 1))) 'pester'
        $result = Test-TestCadenceLanes -JUnit $junit -Runner pester -ReadText { param([string] $Path) if ($Path -eq 'tests/scripts/a.Tests.ps1') { $text } }.GetNewClosure()
        $result.reason | Should -BeExactly 'DIAGNOSTIC_LANE_IN_UNIT_RUN'
        $result.files[0].lane | Should -BeExactly $Lane
    }

    It 'TCD-LANES-PESTER-PARSED-TAG reads the tag of the <Case> form' -ForEach @(
        @{ Case = 'Describe'; Text = "Describe 'x' -Tag 'Integration' { It 'y' { } }"; Lane = 'integration' }
        @{ Case = 'Context'; Text = "Describe 'x' { Context 'c' -Tag 'Integration' { It 'y' { } } }"; Lane = 'integration' }
        @{ Case = 'It'; Text = "Describe 'x' { It 'y' -Tag 'Golden' { } }"; Lane = 'golden' }
        @{ Case = 'Tags'; Text = "Describe 'x' -Tags 'Integration' { It 'y' { } }"; Lane = 'integration' }
        @{ Case = 'colon'; Text = "Describe 'x' -Tag:'Integration' { It 'y' { } }"; Lane = 'integration' }
        @{ Case = 'comma list'; Text = "Describe 'x' -Tag 'Slow', 'Integration' { It 'y' { } }"; Lane = 'integration' }
        @{ Case = 'array'; Text = "Describe 'x' -Tag @('Slow', 'Integration') { It 'y' { } }"; Lane = 'integration' }
        @{ Case = 'continued array'; Text = "Describe 'x' -Tag @('Slow',`n    'Integration') { It 'y' { } }"; Lane = 'integration' }
        @{ Case = 'lowercase'; Text = "Describe 'x' -Tag 'integration' { It 'y' { } }"; Lane = 'integration' }
    ) {
        $result = Get-TcdTaggedLaneResult -Text $Text
        $result.reason | Should -BeExactly 'DIAGNOSTIC_LANE_IN_UNIT_RUN'
        $result.files[0].lane | Should -BeExactly $Lane
    }

    It 'TCD-LANES-PESTER-NOT-A-TAG gives no lane for tag-like text in the <Case> case' -ForEach @(
        @{ Case = 'data'; Text = "Describe 'x' { It 'y' -ForEach @(@{ Words = @('-Tag', 'Integration') }) { } }" }
        @{ Case = 'test name'; Text = "Describe 'x' { It 'passes -Tag to the run' -ForEach @(@{ Value = 'Integration' }) { } }" }
        @{ Case = 'string'; Text = "Describe 'x' { It 'y' { `$text = `"Describe 'z' -Tag 'Integration' { }`" } }" }
        @{ Case = 'comment'; Text = "# Describe 'z' -Tag 'Integration' { }`nDescribe 'x' { It 'y' { } }" }
        @{ Case = 'other tag'; Text = "Describe 'x' -Tag 'RepositoryScan' { It 'y' { } }" }
    ) {
        $result = Get-TcdTaggedLaneResult -Text $Text
        $result.reason | Should -BeExactly 'LANES_OK'
        @($result.files).Count | Should -Be 0
    }

    It 'TCD-LANES-PESTER-PARSE-FALLBACK classifies a file that does not parse by its text' {
        $result = Get-TcdTaggedLaneResult -Text "Describe 'x' -Tag 'Integration' { It 'y' {"
        $result.reason | Should -BeExactly 'DIAGNOSTIC_LANE_IN_UNIT_RUN'
        $result.files[0].lane | Should -BeExactly 'integration'
    }

    It 'TCD-LANES-REPO-FILE gives no lane for <Path>' -ForEach @(
        @{ Path = 'tests/scripts/claude-hooks/test-execution-policy.Tests.ps1' }
        @{ Path = 'tests/scripts/claude-skills/test-execution-policy/TestCadenceDiagnostic.Tests.ps1' }
    ) {
        $text = Get-Content -Raw -LiteralPath (Join-Path -Path $script:RepositoryRoot -ChildPath $Path)
        $text | Should -Match '-Tag\b' -Because 'the file holds the tag-like text that the text rule misread'
        (Get-TcdTaggedLaneResult -Text $text).reason | Should -BeExactly 'LANES_OK'
    }

    It 'TCD-LANES-SOURCES-CLEAN gives no lane for <Path>, whose lane blocks are in its integration file' -ForEach @(
        @{ Path = 'tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1' }
        @{ Path = 'tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Tests.ps1' }
        @{ Path = 'tests/scripts/codex-hooks/hook-dispatch.Tests.ps1' }
        @{ Path = 'tests/scripts/dev-tools/Measure-HookProcessCost.Tests.ps1' }
    ) {
        $integrationPath = $Path -replace '\.Tests\.ps1$', '.Integration.Tests.ps1'
        Join-Path -Path $script:RepositoryRoot -ChildPath $integrationPath | Should -Exist
        (Get-TcdTaggedLaneResult -Text (Get-Content -Raw -LiteralPath (Join-Path -Path $script:RepositoryRoot -ChildPath $Path))).reason | Should -BeExactly 'LANES_OK'
    }

    It 'TCD-LANES-PYTEST-MARKER adds a module marked <Marker>' -ForEach @(@{ Marker = 'integration' }, @{ Marker = 'golden' }) {
        $text = "import pytest`npytestmark = pytest.mark.$Marker`n"
        $junit = ConvertTo-TcdJUnit @(Get-TcdPytestJUnit @(, @('tests.unit.test_a', 0.1))) 'pytest'
        $result = Test-TestCadenceLanes -JUnit $junit -Runner pytest -ReadText { param([string] $Path) if ($Path -eq 'tests/unit/test_a.py') { $text } }.GetNewClosure()
        $result.reason | Should -BeExactly 'DIAGNOSTIC_LANE_IN_UNIT_RUN'
        $result.files[0].path | Should -BeExactly 'tests/unit/test_a.py'
        $result.files[0].lane | Should -BeExactly $Marker
    }

    It 'TCD-LANES-UNMAPPED fails when a JUnit entry cannot be mapped to a repository-relative path' {
        $junit = ConvertTo-TcdJUnit @('<testsuites><testsuite name="E:\elsewhere\x.Tests.ps1" tests="1" time="1" /></testsuites>') 'pester'
        (Test-TestCadenceLanes -JUnit $junit -Runner pester -ReadText $script:NoText).reason | Should -BeExactly 'DIAGNOSTIC_UNMAPPED_FILE'
    }

    It 'TCD-LANES-CLEAN passes when no file is in a lane' {
        $result = Test-TestCadenceLanes -JUnit (ConvertTo-TcdJUnit $script:TwoShards 'pester') -Runner pester -ReadText $script:NoText
        $result.status | Should -BeExactly 'pass'
        $result.reason | Should -BeExactly 'LANES_OK'
    }

    It 'TCD-LANES-CLASSIFIER-SEAM takes its suffixes from Get-TestExecutionExcludedLane' {
        Mock -ModuleName TestCadenceDiagnostic Get-TestExecutionExcludedLane { @([pscustomobject]@{ Name = 'slow'; Lane = @{ fileNameSuffixes = @('.Tests.ps1'); pesterTags = @(); pytestMarkers = @() } }) }
        $result = Test-TestCadenceLanes -JUnit (ConvertTo-TcdJUnit $script:TwoShards 'pester') -Runner pester -ReadText $script:NoText
        $result.reason | Should -BeExactly 'DIAGNOSTIC_LANE_IN_UNIT_RUN'
        @($result.files | ForEach-Object { $_.lane } | Sort-Object -Unique) | Should -Be @('slow')
        Should -Invoke -ModuleName TestCadenceDiagnostic Get-TestExecutionExcludedLane -Times 1 -Exactly
    }
}

Describe 'TestCadenceDiagnostic outliers check (DG-4)' {
    It 'TCD-OUTLIER-ABOVE reports a file strictly above the threshold' {
        $junit = ConvertTo-TcdJUnit @(Get-TcdPesterJUnit @(@('tests/a.Tests.ps1', 1, 1), @('tests/b.Tests.ps1', 2, 1), @('tests/c.Tests.ps1', 60.5, 1))) 'pester'
        $result = Test-TestCadenceOutliers -JUnit $junit -Config $script:Config
        $result.reason | Should -BeExactly 'DIAGNOSTIC_OUTLIER'
        $result.files[0].path | Should -BeExactly 'tests/c.Tests.ps1'
        $result.threshold_seconds | Should -Be 60
    }

    It 'TCD-OUTLIER-AT-THRESHOLD does not report a file exactly at the threshold' {
        $junit = ConvertTo-TcdJUnit @(Get-TcdPesterJUnit @(@('tests/a.Tests.ps1', 1, 1), @('tests/b.Tests.ps1', 2, 1), @('tests/c.Tests.ps1', 60, 1))) 'pester'
        (Test-TestCadenceOutliers -JUnit $junit -Config $script:Config).reason | Should -BeExactly 'OUTLIERS_OK'
    }

    It 'TCD-OUTLIER-MULTIPLIER uses 10 x median when the median is above 6 seconds' {
        $junit = ConvertTo-TcdJUnit @(Get-TcdPesterJUnit @(@('tests/a.Tests.ps1', 7, 1), @('tests/b.Tests.ps1', 8, 1), @('tests/c.Tests.ps1', 75, 1), @('tests/d.Tests.ps1', 81, 1), @('tests/e.Tests.ps1', 8, 1))) 'pester'
        $result = Test-TestCadenceOutliers -JUnit $junit -Config $script:Config
        $result.median_seconds | Should -Be 8
        $result.threshold_seconds | Should -Be 80
        @($result.files | ForEach-Object { $_.path }) | Should -Be @('tests/d.Tests.ps1')
    }

    It 'TCD-OUTLIER-EVEN-MEDIAN takes the mean of the two middle values' {
        $junit = ConvertTo-TcdJUnit @(Get-TcdPesterJUnit @(@('tests/a.Tests.ps1', 7, 1), @('tests/b.Tests.ps1', 9, 1), @('tests/c.Tests.ps1', 11, 1), @('tests/d.Tests.ps1', 13, 1))) 'pester'
        (Test-TestCadenceOutliers -JUnit $junit -Config $script:Config).median_seconds | Should -Be 10
    }

    It 'TCD-OUTLIER-PYTEST-MODULE-SUM sums testcase times per module' {
        $junit = ConvertTo-TcdJUnit @(Get-TcdPytestJUnit @(@('tests.a.test_x', 40), @('tests.a.test_x', 30), @('tests.b.test_y', 1), @('tests.c.test_z', 1), @('tests.d.test_w', 1))) 'pytest'
        $result = Test-TestCadenceOutliers -JUnit $junit -Config $script:Config
        $result.files[0].path | Should -BeExactly 'tests/a/test_x.py'
        $result.files[0].seconds | Should -Be 70
    }

    It 'TCD-OUTLIER-CONFIG reads the multiplier and floor from the configuration' {
        $config = @{ outlier = @{ medianMultiplier = 2; floorSeconds = 5 }; suites = @{} }
        $junit = ConvertTo-TcdJUnit @(Get-TcdPesterJUnit @(@('tests/a.Tests.ps1', 3, 1), @('tests/b.Tests.ps1', 3, 1), @('tests/c.Tests.ps1', 7, 1))) 'pester'
        $result = Test-TestCadenceOutliers -JUnit $junit -Config $config
        $result.threshold_seconds | Should -Be 6
        $result.files[0].path | Should -BeExactly 'tests/c.Tests.ps1'
    }
}

Describe 'TestCadenceDiagnostic diagnose command' {
    It 'TCD-NOT-RUN gives not-run with DIAGNOSTIC_ARTIFACTS_UNAVAILABLE when the artifact seam fails' {
        $result = Invoke-TestCadenceDiagnose -Suite @('pester') -RunId 1 -Config $script:Config -GetArtifactFile { throw 'download failed' } -ReadText $script:NoText
        $result.suites[0].status | Should -BeExactly 'not-run'
        $result.suites[0].reason | Should -BeExactly 'DIAGNOSTIC_ARTIFACTS_UNAVAILABLE'
        @($result.suites[0].checks | ForEach-Object { $_.status } | Sort-Object -Unique) | Should -Be @('not-run')
        $result.exit_code | Should -Be 3
    }

    It 'TCD-RESULT-FIELDS carries every diagnose field of the result object' {
        $files = @([pscustomobject]@{ Name = 's1/pester-junit.xml'; Text = $script:TwoShards[0] }, [pscustomobject]@{ Name = 's2/pester-junit.xml'; Text = $script:TwoShards[1] })
        $result = Invoke-TestCadenceDiagnose -Suite @('pester') -RunId 42 -Config $script:Config -GetArtifactFile { $files }.GetNewClosure() -ReadText $script:NoText
        @($result.Keys) | Should -Be @('schema_version', 'command', 'exit_code', 'errors', 'run_id', 'suites')
        $result.run_id | Should -Be 42
        @($result.suites[0].Keys) | Should -Be @('suite', 'status', 'reason', 'local_run_scope', 'checks')
        @($result.suites[0].checks[0].Keys) | Should -Be @('check', 'status', 'reason', 'files', 'worker_count', 'shard_count')
        @($result.suites[0].checks[2].Keys) | Should -Be @('check', 'status', 'reason', 'files', 'median_seconds', 'threshold_seconds')
        $result.suites[0].status | Should -BeExactly 'pass'
        $result.exit_code | Should -Be 0
    }

    It 'TCD-CHECK-ORDER runs parallel, lanes, and outliers in that order and fails on any failing check' {
        $files = @([pscustomobject]@{ Name = 's1/pester-junit.xml'; Text = $script:TwoShards[0] })
        $result = Invoke-TestCadenceDiagnose -Suite @('pester') -RunId 1 -Config $script:Config -GetArtifactFile { $files }.GetNewClosure() -ReadText $script:NoText
        @($result.suites[0].checks | ForEach-Object { $_.check }) | Should -Be @('parallel', 'lanes', 'outliers')
        $result.suites[0].status | Should -BeExactly 'fail'
        $result.suites[0].reason | Should -BeExactly 'DIAGNOSTIC_FAILED'
        $result.exit_code | Should -Be 1
    }

    It 'TCD-NO-CLOCK reads no clock' {
        Mock -ModuleName TestCadenceDiagnostic Get-Date { throw 'the diagnostic read the clock' }
        $files = @([pscustomobject]@{ Name = 's1/pester-junit.xml'; Text = $script:TwoShards[0] }, [pscustomobject]@{ Name = 's2/pester-junit.xml'; Text = $script:TwoShards[1] })
        $null = Invoke-TestCadenceDiagnose -Suite @('pester', 'pytest', 'jest') -RunId 1 -Config $script:Config -GetArtifactFile { $files }.GetNewClosure() -ReadText $script:NoText
        Should -Invoke -ModuleName TestCadenceDiagnostic Get-Date -Times 0 -Exactly
    }

    It 'TCD-LOCAL-RUN-SCOPE-INFORMATIONAL reports the run-scope record without changing the status' {
        $scope = '{"schema_version":1,"suite":"pester","runner":"pester","scope":"selection","started_utc":"2026-11-28T10:00:00Z","completed_utc":"2026-11-28T10:05:00Z"}'
        $read = { param([string] $Path) if ($Path -eq 'artifacts/test-execution/run-scope.pester.json') { $scope } }.GetNewClosure()
        $files = @([pscustomobject]@{ Name = 's1/pester-junit.xml'; Text = $script:TwoShards[0] }, [pscustomobject]@{ Name = 's2/pester-junit.xml'; Text = $script:TwoShards[1] })
        $result = Invoke-TestCadenceDiagnose -Suite @('pester') -RunId 1 -Config $script:Config -GetArtifactFile { $files }.GetNewClosure() -ReadText $read
        $result.suites[0].local_run_scope.scope | Should -BeExactly 'selection'
        $result.suites[0].local_run_scope.started_utc | Should -BeExactly '2026-11-28T10:00:00Z'
        $result.suites[0].status | Should -BeExactly 'pass'
    }
}
