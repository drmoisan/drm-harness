Set-StrictMode -Version Latest

# Unit tests for coverage on request in Invoke-PoshQCParallelTest of scripts/powershell/PoshQC/PoshQC.Parallel.psm1
# (issue #1364). Process start, wait, file access, the coverage preparation, and time are injected seams, so no process
# is started and no file is read or written.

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

    $script:Root = Join-Path ([System.IO.Path]::GetPathRoot($PSScriptRoot)) 'parallel-coverage-root'
    $script:OutputPath = { param([string] $Leaf) Join-Path (Join-Path $script:Root 'artifacts/pester') $Leaf }
    $script:Junit = '<testsuites tests="1" errors="0" failures="0" disabled="0" time="1"><testsuite name="s" tests="1" errors="0" failures="0" id="0" skipped="0" disabled="0" time="1" /></testsuites>'

    # Returns a recording state and the runner seams for a run over the test files a and b with two workers. Files holds
    # the texts that the workers have written, by shard number and file name.
    $script:NewRun = {
        $files = @{}
        foreach ($index in 1, 2) {
            $files["$index/coverage-hits.tsv"] = "/r/a.ps1`t$index`t1`n"
            $files["$index/pester-junit.xml"] = $script:Junit
            $files["$index/shard-files.json"] = [ordered]@{ shardIndex = $index; shardCount = 2; all = @('tests/a.Tests.ps1', 'tests/b.Tests.ps1'); selected = @(('tests/a.Tests.ps1', 'tests/b.Tests.ps1')[$index - 1]) } | ConvertTo-Json
        }
        $state = @{
            Files    = $files
            Events   = New-Object 'System.Collections.Generic.List[string]'
            Commands = New-Object 'System.Collections.Generic.List[string]'
            Written  = @{}
            Prepared = $null
            ExitCode = 0
            Log      = New-Object 'System.Collections.Generic.List[string]'
        }
        $seams = @{
            Root                = $script:Root
            WorkerCount         = 2
            ResolveTestFile     = { param([string] $RootPath, [string[]] $Paths, [string[]] $Suffixes) $null = $RootPath, $Paths, $Suffixes; $state.Events.Add('resolve'); 'tests/a.Tests.ps1', 'tests/b.Tests.ps1' }.GetNewClosure()
            RemoveFile          = { param([string] $Path) $state.Events.Add("remove $(Split-Path -Leaf $Path)") }.GetNewClosure()
            InitializeCoverage  = {
                param([hashtable] $Parameter)
                $state.Events.Add('prepare')
                $state.Prepared = $Parameter
                [pscustomobject]@{
                    TestFile = @('tests/a.Tests.ps1', 'tests/b.Tests.ps1')
                    Command  = @(1..3 | ForEach-Object { [pscustomobject]@{ File = '/r/a.ps1'; StartLine = $_; StartColumn = 1 } })
                }
            }.GetNewClosure()
            ResetShardDirectory = { param([string] $Path) $null = $Path }
            StartShardProcess   = {
                param([string[]] $ArgumentList, [string] $LogPath)
                $null = $LogPath
                $state.Events.Add('start')
                $state.Commands.Add($ArgumentList[-1])
                [pscustomobject]@{ Index = $state.Commands.Count }
            }.GetNewClosure()
            WaitShardProcess    = { param($Process) $null = $Process; $state.ExitCode }.GetNewClosure()
            TestShardExited     = { param($Process) $null = $Process; $true }
            StopShardProcess    = { param($Process) $null = $Process }
            GetLogLength        = { param([string] $Path) $null = $Path; 0 }
            GetAvailableMemory  = { $null }
            GetElapsedSeconds   = { 0 }
            Sleep               = { }
            ReadText            = { param([string] $Path) $state.Files[(($Path -replace '\\', '/') -replace '^.*/parallel/shard-', '')] }.GetNewClosure()
            WriteText           = { param([string] $Path, [string] $Text) $state.Written[$Path] = $Text }.GetNewClosure()
            Clock               = { [datetime]::new(2027, 1, 1, 12, 0, 0, [System.DateTimeKind]::Utc) }
            Logger              = { param([string] $Message) $state.Log.Add($Message) }.GetNewClosure()
        }
        [pscustomobject]@{ State = $state; Seams = $seams }
    }
}

Describe 'Invoke-PoshQCParallelTest coverage on request (issue #1364)' {
    It 'CS01-SCOPED-NO-COVERAGE runs a selection without coverage work and writes only the list file and the merged JUnit report' {
        # Arrange: no worker writes a coverage file.
        $run = & $script:NewRun
        $seams = $run.Seams

        # Act
        $result = Invoke-PoshQCParallelTest @seams -TestPath @('tests')

        # Assert
        $run.State.Commands.Count | Should -Be 2
        foreach ($command in $run.State.Commands) {
            $command | Should -Match ' -DisableCoverage( |$)'
            $command | Should -Not -Match 'CoveragePointPath|CoverageOutputPath'
        }
        $result.ExitCode | Should -Be 0
        $expected = @((& $script:OutputPath 'parallel/test-files.txt'), (& $script:OutputPath 'pester-junit.xml'))
        (@($run.State.Written.Keys | Sort-Object) -join ',') | Should -BeExactly (@($expected | Sort-Object) -join ',')
    }

    It 'CS02-SCOPED-DELETES-OLD-FIRST deletes both old coverage files before any coverage work or worker, <Case>' -ForEach @(
        @{ Case = 'without the switch'; Coverage = $false; Expected = 'resolve,remove powershell-coverage.xml,remove powershell-coverage.koverage.xml,start,start' }
        @{ Case = 'with the switch'; Coverage = $true; Expected = 'resolve,remove powershell-coverage.xml,remove powershell-coverage.koverage.xml,prepare,start,start' }
    ) {
        $run = & $script:NewRun
        $seams = $run.Seams
        $null = Invoke-PoshQCParallelTest @seams -TestPath @('tests') -Coverage:$Coverage
        ($run.State.Events -join ',') | Should -BeExactly $Expected
    }

    It 'CS03-EMPTY-SELECTION-KEEPS deletes nothing when the selection has no test file' {
        $run = & $script:NewRun
        $seams = $run.Seams
        $seams.ResolveTestFile = { @() }
        $result = Invoke-PoshQCParallelTest @seams -TestPath @('tests/none') -Coverage
        $result.ExitCode | Should -Be 1
        $run.State.Events.Count | Should -Be 0
    }

    It 'CS04-SCOPED-COVERAGE-WRITES-BOTH writes the coverage report and its Koverage copy with the hits of the selection' {
        $run = & $script:NewRun
        $seams = $run.Seams
        $result = Invoke-PoshQCParallelTest @seams -TestPath @('tests') -Coverage

        $result.ExitCode | Should -Be 0
        $run.State.Written.Count | Should -Be 4 -Because 'the run writes the list file and three merged files'
        $run.State.Written.Keys | Should -Contain (& $script:OutputPath 'parallel/test-files.txt')
        foreach ($leaf in 'powershell-coverage.xml', 'powershell-coverage.koverage.xml') {
            $report = [xml] $run.State.Written[(& $script:OutputPath $leaf)]
            (@($report.SelectNodes('//line') | ForEach-Object { "$($_.nr):$($_.ci)" }) -join ' ') | Should -BeExactly '1:1 2:1 3:0' -Because 'each worker executed one of the three commands'
        }
        ($run.State.Prepared.TestPath -join ',') | Should -BeExactly 'tests/a.Tests.ps1,tests/b.Tests.ps1'
    }

    It 'CS05-SCOPED-COVERAGE-FAILURE-LEAVES-NONE leaves neither coverage file when a worker fails' {
        $run = & $script:NewRun
        $seams = $run.Seams
        $run.State.ExitCode = 1
        $result = Invoke-PoshQCParallelTest @seams -TestPath @('tests') -Coverage
        $result.ExitCode | Should -Be 1
        ($run.State.Written.Keys -join ',') | Should -BeExactly (& $script:OutputPath 'parallel/test-files.txt') -Because 'no merged file is written'
        @($run.State.Events | Where-Object { $_ -like 'remove *' }).Count | Should -Be 2
    }

    It 'CS06-FULL-SWITCH-NO-EFFECT collects coverage in a full run with and without the switch' {
        $plain = & $script:NewRun
        $switched = & $script:NewRun
        $plainSeams = $plain.Seams
        $switchedSeams = $switched.Seams
        $plainResult = Invoke-PoshQCParallelTest @plainSeams
        $switchedResult = Invoke-PoshQCParallelTest @switchedSeams -Coverage

        $plainResult.ExitCode | Should -Be 0
        $switchedResult.ExitCode | Should -Be 0
        $plain.State.Written.Keys | Should -Contain (& $script:OutputPath 'powershell-coverage.xml')
        ($plain.State.Commands -join "`n") | Should -BeExactly ($switched.State.Commands -join "`n")
        foreach ($path in $plain.State.Written.Keys) { $switched.State.Written[$path] | Should -BeExactly $plain.State.Written[$path] }
        $switched.State.Written.Count | Should -Be $plain.State.Written.Count
    }

    It 'CS07-PREPARED-ONCE prepares the points once, and every worker traces them without coverage of its own' {
        $run = & $script:NewRun
        $seams = $run.Seams
        $null = Invoke-PoshQCParallelTest @seams -ExcludeTag @('Golden') -ExcludeTestFileSuffix @('.golden.tests.ps1')

        ($run.State.Events -join ',') | Should -BeExactly 'prepare,start,start'
        $pointPath = Join-Path $script:Root 'artifacts/pester/parallel/coverage-points.tsv'
        $run.State.Prepared.PointPath | Should -BeExactly $pointPath
        $run.State.Prepared.Root | Should -BeExactly $script:Root
        $run.State.Prepared.TestPath.Count | Should -Be 0
        ($run.State.Prepared.ExcludeTag -join ',') | Should -BeExactly 'Golden'
        ($run.State.Prepared.ExcludeTestFileSuffix -join ',') | Should -BeExactly '.golden.tests.ps1'
        foreach ($index in 1, 2) {
            $hitPath = Join-Path $script:Root "artifacts/pester/parallel/shard-$index/coverage-hits.tsv"
            $run.State.Commands[$index - 1] | Should -Match ([regex]::Escape(" -DisableCoverage -CoveragePointPath '$pointPath' -CoverageHitPath '$hitPath'"))
        }
    }

    It 'CS08-MISSING-FUNCTION-NO-WORKER fails without a worker and logs the reason when the preparation fails' {
        $run = & $script:NewRun
        $seams = $run.Seams
        $seams.InitializeCoverage = { throw "Pester 6.2.0 has no internal function 'Get-TracerPoint'." }
        $result = Invoke-PoshQCParallelTest @seams
        $result.ExitCode | Should -Be 1
        $run.State.Commands.Count | Should -Be 0
        ($run.State.Log -join "`n") | Should -Match "preparing coverage failed: .*'Get-TracerPoint'"
    }

    It 'CS09-MISSING-HITS-FAILS writes no merged file when a worker of a run with coverage wrote no hits file' {
        $run = & $script:NewRun
        $seams = $run.Seams
        $run.State.Files.Remove('2/coverage-hits.tsv')
        $result = Invoke-PoshQCParallelTest @seams -TestPath @('tests') -Coverage
        $result.ExitCode | Should -Be 1
        ($run.State.Written.Keys -join ',') | Should -BeExactly (& $script:OutputPath 'parallel/test-files.txt') -Because 'no merged file is written'
        ($run.State.Log -join "`n") | Should -Match 'Shard 2 wrote no Hits output'
    }

    It 'CS10-FULL-FAILURE-KEEPS-OLD deletes and writes nothing when a full run fails' {
        $run = & $script:NewRun
        $seams = $run.Seams
        $run.State.ExitCode = 1
        $result = Invoke-PoshQCParallelTest @seams
        $result.ExitCode | Should -Be 1
        $run.State.Written.Count | Should -Be 0
        ($run.State.Events -join ',') | Should -BeExactly 'prepare,start,start'
    }

    It 'CS11-DEFAULT-REMOVE removes only the coverage files that exist through the default seam' {
        $run = & $script:NewRun
        $seams = $run.Seams
        $seams.Remove('RemoveFile')
        $removed = InModuleScope PoshQC -Parameters @{ Seams = $seams } {
            param($Seams)
            $script:RemovedFile = @()
            try {
                Mock -CommandName Test-Path -MockWith { $LiteralPath -like '*powershell-coverage.xml' }
                Mock -CommandName Remove-Item -MockWith { $script:RemovedFile += Split-Path -Leaf $LiteralPath[0] }
                $null = Invoke-PoshQCParallelTest @Seams -TestPath @('tests')
                $script:RemovedFile -join ','
            } finally {
                Remove-Variable -Name RemovedFile -Scope Script
            }
        }
        $removed | Should -BeExactly 'powershell-coverage.xml'
    }
}
