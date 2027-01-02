Set-StrictMode -Version Latest

# Unit tests for the outer shard of Invoke-PoshQCParallelTest in scripts/powershell/PoshQC/PoshQC.Parallel.psm1
# (issue #1370). Process start, wait, file access, the coverage preparation, and time are injected seams, so no process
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

    $script:Root = Join-Path ([System.IO.Path]::GetPathRoot($PSScriptRoot)) 'parallel-outer-root'
    $script:OutputPath = { param([string] $Leaf) Join-Path (Join-Path $script:Root 'artifacts/pester') $Leaf }
    $script:Junit = '<testsuites tests="1" errors="0" failures="0" disabled="0" time="1"><testsuite name="s" tests="1" errors="0" failures="0" id="0" skipped="0" disabled="0" time="1" /></testsuites>'
    $script:Selected = @('tests/b.Tests.ps1', 'tests/d.Tests.ps1')
    $script:ManifestText = '{ "shardIndex": 2, "shardCount": 2, "all": ["tests/a.Tests.ps1", "tests/b.Tests.ps1", "tests/c.Tests.ps1", "tests/d.Tests.ps1"], "selected": ["tests/b.Tests.ps1", "tests/d.Tests.ps1"] }'
    $script:Outer = @{ ShardIndex = 2; ShardCount = 2; ShardFileListPath = 'artifacts/pester/shard-files.json' }

    # Returns a recording state and the runner seams. Shard 2 of 2 holds two of the four test files. Each child has
    # written its own outputs. Every seam that works for the run adds an event.
    $script:NewRun = {
        $files = @{}
        foreach ($index in 1, 2) {
            $files["$index/coverage-hits.tsv"] = "/r/a.ps1`t$index`t1`n"
            $files["$index/pester-junit.xml"] = $script:Junit
            $files["$index/shard-files.json"] = [ordered]@{ shardIndex = $index; shardCount = 2; all = $script:Selected; selected = @($script:Selected[$index - 1]) } | ConvertTo-Json
        }
        $state = @{
            Files    = $files
            Events   = New-Object 'System.Collections.Generic.List[string]'
            Commands = New-Object 'System.Collections.Generic.List[string]'
            Written  = @{}
            Prepared = $null
            ExitCode = @{ 1 = 0; 2 = 0 }
        }
        $prepared = [pscustomobject]@{
            TestFile = $script:Selected
            Manifest = $script:ManifestText
            Command  = @(1..3 | ForEach-Object { [pscustomobject]@{ File = '/r/a.ps1'; StartLine = $_; StartColumn = 1 } })
        }
        $seams = @{
            Root                   = $script:Root
            WorkerCount            = 4
            ResolveTestFile        = { param([string] $RootPath, [string[]] $Paths, [string[]] $Suffixes) $null = $RootPath, $Paths, $Suffixes; $state.Events.Add('resolve') }.GetNewClosure()
            RemoveFile             = { param([string] $Path) $state.Events.Add("remove $(Split-Path -Leaf $Path)") }.GetNewClosure()
            InitializeCoverage     = { param([hashtable] $Parameter) $state.Events.Add('prepare'); $state.Prepared = $Parameter; $prepared }.GetNewClosure()
            InitializeTestRegistry = { }
            ResetShardDirectory    = { param([string] $Path) $null = $Path; $state.Events.Add('reset') }.GetNewClosure()
            StartShardProcess      = {
                param([string[]] $ArgumentList, [string] $LogPath)
                $null = $LogPath
                $state.Events.Add('start')
                $state.Commands.Add($ArgumentList[-1])
                [pscustomobject]@{ Index = $state.Commands.Count }
            }.GetNewClosure()
            WaitShardProcess       = { param($Process) $state.ExitCode[$Process.Index] }.GetNewClosure()
            TestShardExited        = { param($Process) $null = $Process; $true }
            StopShardProcess       = { param($Process) $null = $Process }
            GetLogLength           = { param([string] $Path) $null = $Path; 0 }
            GetAvailableMemory     = { $null }
            GetElapsedSeconds      = { $state.Events.Add('time'); 0 }.GetNewClosure()
            Sleep                  = { }
            ReadText               = { param([string] $Path) $state.Files[(($Path -replace '\\', '/') -replace '^.*/parallel/shard-', '')] }.GetNewClosure()
            WriteText              = { param([string] $Path, [string] $Text) $state.Events.Add("write $(Split-Path -Leaf $Path)"); $state.Written[$Path] = $Text }.GetNewClosure()
            Clock                  = { $state.Events.Add('clock'); [datetime]::new(2027, 1, 1, 12, 0, 0, [System.DateTimeKind]::Utc) }.GetNewClosure()
            Logger                 = { param([string] $Message) $null = $Message; $state.Events.Add('log') }.GetNewClosure()
        }
        [pscustomobject]@{ State = $state; Seams = $seams }
    }

    # Returns the events of a run that change or start something, in order.
    $script:GetWork = { param($State) @($State.Events | Where-Object { $_ -notin 'time', 'clock', 'log', 'reset' }) -join ',' }
}

Describe 'Invoke-PoshQCParallelTest outer shard (issue #1370)' {
    It 'OS01-OUTER-SELECTION gives every child the list file with the selected files, and batches and workers follow them' {
        $run = & $script:NewRun
        $seams = $run.Seams
        $outer = $script:Outer

        $result = Invoke-PoshQCParallelTest @seams @outer -ExcludeTag @('Golden')

        $run.State.Prepared.ShardIndex | Should -Be 2
        $run.State.Prepared.ShardCount | Should -Be 2
        $run.State.Prepared.TestPath.Count | Should -Be 0
        $result.WorkerCount | Should -Be 2 -Because 'the shard has two files'
        $run.State.Commands.Count | Should -Be 2
        $listPath = & $script:OutputPath 'parallel/test-files.txt'
        $run.State.Written[$listPath] | Should -BeExactly "tests/b.Tests.ps1`ntests/d.Tests.ps1"
        foreach ($index in 1, 2) {
            $run.State.Commands[$index - 1] | Should -Match " -ShardIndex $index -ShardCount 2 "
            $run.State.Commands[$index - 1] | Should -Match ([regex]::Escape(" -ExcludeTag @('Golden') -ScanFolders ([IO.File]::ReadAllLines('$listPath'))") + '$')
        }
    }

    It 'OS02-MANIFEST-BEFORE-START writes the unchanged manifest to <Case> and the list file before the first child starts' -ForEach @(
        @{ Case = 'a path relative to the root'; Rooted = $false }
        @{ Case = 'an absolute path'; Rooted = $true }
    ) {
        $run = & $script:NewRun
        $seams = $run.Seams
        $outer = $script:Outer.Clone()
        $expected = [IO.Path]::GetFullPath((& $script:OutputPath 'shard-files.json'))
        if ($Rooted) { $outer.ShardFileListPath = $expected }

        $null = Invoke-PoshQCParallelTest @seams @outer

        $run.State.Written[$expected] | Should -BeExactly $script:ManifestText
        (& $script:GetWork $run.State) | Should -BeLike 'prepare,write shard-files.json,write test-files.txt,start,start,*'
    }

    It 'OS03-INCOMPLETE-REJECTED throws before any seam is called when only <_> is given' -ForEach @(
        'ShardIndex', 'ShardCount', 'ShardFileListPath', 'ShardIndex ShardCount', 'ShardIndex ShardFileListPath', 'ShardCount ShardFileListPath'
    ) {
        $run = & $script:NewRun
        $seams = $run.Seams
        $part = @{}
        foreach ($name in $_.Split(' ')) { $part[$name] = $script:Outer[$name] }
        { Invoke-PoshQCParallelTest @seams @part } | Should -Throw '*must be given together*'
        $run.State.Events.Count | Should -Be 0
    }

    It 'OS04-TESTPATH-REJECTED throws before any seam is called when a test path is given too' {
        $run = & $script:NewRun
        $seams = $run.Seams
        $outer = $script:Outer
        { Invoke-PoshQCParallelTest @seams @outer -TestPath @('tests') } | Should -Throw '*cannot be combined with TestPath*'
        $run.State.Events.Count | Should -Be 0
    }

    It 'OS05-INVALID-VALUE-REJECTED throws before any seam is called for <Case>' -ForEach @(
        @{ Case = 'an index above the count'; Change = @{ ShardIndex = 3 }; Message = '*ShardIndex 3 is outside the range 1 to 2*' }
        @{ Case = 'an index of zero'; Change = @{ ShardIndex = 0 }; Message = '*ShardIndex 0 is outside the range 1 to 2*' }
        @{ Case = 'an empty list path'; Change = @{ ShardFileListPath = '' }; Message = '*ShardFileListPath must not be blank*' }
        @{ Case = 'a list path of spaces'; Change = @{ ShardFileListPath = '  ' }; Message = '*ShardFileListPath must not be blank*' }
    ) {
        $run = & $script:NewRun
        $seams = $run.Seams
        $outer = $script:Outer.Clone()
        foreach ($name in $Change.Keys) { $outer[$name] = $Change[$name] }
        { Invoke-PoshQCParallelTest @seams @outer } | Should -Throw $Message
        $run.State.Events.Count | Should -Be 0
    }

    It 'OS06-NO-SCOPED-BRANCH deletes no old coverage file and does not resolve paths' {
        $run = & $script:NewRun
        $seams = $run.Seams
        $outer = $script:Outer
        $null = Invoke-PoshQCParallelTest @seams @outer
        @($run.State.Events | Where-Object { $_ -like 'remove *' -or $_ -eq 'resolve' }).Count | Should -Be 0
    }

    It 'OS07-PREPARE-FAILURE writes no manifest and starts no child when the preparation fails' {
        $run = & $script:NewRun
        $seams = $run.Seams
        $outer = $script:Outer
        $seams.InitializeCoverage = { throw 'the shard selects no test file' }
        $result = Invoke-PoshQCParallelTest @seams @outer
        $result.ExitCode | Should -Be 1
        $result.Shards.Count | Should -Be 0
        (& $script:GetWork $run.State) | Should -BeExactly ''
    }

    It 'OS08-OUTER-RESULT writes the merged reports of a passing shard, and a failed child gives exit code 1 and its log path' {
        $passed = & $script:NewRun
        $failed = & $script:NewRun
        $failed.State.ExitCode[2] = 3
        $passedSeams = $passed.Seams
        $failedSeams = $failed.Seams
        $outer = $script:Outer

        $passedResult = Invoke-PoshQCParallelTest @passedSeams @outer
        $failedResult = Invoke-PoshQCParallelTest @failedSeams @outer

        $passedResult.ExitCode | Should -Be 0
        ([xml] $passed.State.Written[(& $script:OutputPath 'pester-junit.xml')]).testsuites.tests | Should -Be 2
        $report = [xml] $passed.State.Written[(& $script:OutputPath 'powershell-coverage.xml')]
        (@($report.SelectNodes('//line') | ForEach-Object { "$($_.nr):$($_.ci)" }) -join ' ') | Should -BeExactly '1:1 2:1 3:0'
        $failedResult.ExitCode | Should -Be 1
        $failedResult.Shards[1].ExitCode | Should -Be 3
        $failedResult.Shards[1].LogPath | Should -BeExactly (Join-Path $script:Root 'artifacts/pester/parallel/shard-2/shard.log')
        $expected = @([IO.Path]::GetFullPath((& $script:OutputPath 'shard-files.json')); & $script:OutputPath 'parallel/test-files.txt')
        (@($failed.State.Written.Keys | Sort-Object) -join ',') | Should -BeExactly (@($expected | Sort-Object) -join ',')
    }

    It 'OS09-REGISTRY-BEFORE-START prepares the registry key once, before the first child starts' {
        $run = & $script:NewRun
        $state = $run.State
        $seams = $run.Seams
        $outer = $script:Outer
        $seams.InitializeTestRegistry = { $state.Events.Add('registry') }.GetNewClosure()

        $null = Invoke-PoshQCParallelTest @seams @outer

        (& $script:GetWork $state) | Should -BeLike '*registry,write test-files.txt,start,start,*'
        @($state.Events | Where-Object { $_ -eq 'registry' }).Count | Should -Be 1
    }

    It 'OS10-REGISTRY-ERROR starts no child when the registry key cannot be created' {
        $run = & $script:NewRun
        $seams = $run.Seams
        $outer = $script:Outer
        $seams.InitializeTestRegistry = { throw 'access denied' }

        { Invoke-PoshQCParallelTest @seams @outer } | Should -Throw '*access denied*'

        $run.State.Commands.Count | Should -Be 0
    }
}
