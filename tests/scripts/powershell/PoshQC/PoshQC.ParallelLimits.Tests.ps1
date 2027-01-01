Set-StrictMode -Version Latest

# Unit tests for batches, limits, and the selection message of Invoke-PoshQCParallelTest in
# scripts/powershell/PoshQC/PoshQC.Parallel.psm1 (issue #1364). Process start, exit, and stop, file access, time, and
# memory are injected seams, so no process is started, no file is used, and no test waits.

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

    $script:Root = Join-Path ([System.IO.Path]::GetPathRoot($PSScriptRoot)) 'parallel-limits-root'

    # Returns a simulated run over the given number of files. Every worker writes its outputs; batch i selects every
    # file whose position belongs to it. Time advances one second per poll, and a worker in Stuck never exits.
    $script:NewRun = {
        param([int] $FileCount = 2, [int[]] $Stuck = @())
        $files = [string[]] @(1..$FileCount | ForEach-Object { 'tests/f{0:d4}.Tests.ps1' -f $_ })
        $state = @{
            Now      = 0
            Files    = $files
            Stuck    = $Stuck
            Commands = New-Object 'System.Collections.Generic.List[string]'
            Log      = New-Object 'System.Collections.Generic.List[string]'
            Written  = New-Object 'System.Collections.Generic.List[string]'
            Stopped  = New-Object 'System.Collections.Generic.List[int]'
            Started  = New-Object 'System.Collections.Generic.List[int]'
            Manifest = { param([int] $Index, [int] $Count) @(for ($i = $Index - 1; $i -lt $files.Count; $i += $Count) { $files[$i] }) }.GetNewClosure()
        }
        $seams = @{
            Root                = $script:Root
            ResolveTestFile     = { param([string] $RootPath, [string[]] $Paths, [string[]] $Suffixes) $null = $RootPath, $Paths, $Suffixes; $state.Files }.GetNewClosure()
            RemoveFile          = { param([string] $Path) $null = $Path }
            InitializeCoverage  = { param([hashtable] $Parameter) $null = $Parameter; [pscustomobject]@{ TestFile = $state.Files; Command = @([pscustomobject]@{ File = '/r/a.ps1'; StartLine = 1; StartColumn = 1 }) } }.GetNewClosure()
            ResetShardDirectory = { param([string] $Path) $null = $Path }
            StartShardProcess   = {
                param([string[]] $ArgumentList, [string] $LogPath)
                $null = $LogPath
                $state.Commands.Add($ArgumentList[-1])
                $state.Started.Add($state.Now)
                [pscustomobject]@{ Index = $state.Commands.Count }
            }.GetNewClosure()
            WaitShardProcess    = { param($Process) $null = $Process; 0 }
            TestShardExited     = { param($Process) $state.Stuck -notcontains $Process.Index }.GetNewClosure()
            StopShardProcess    = { param($Process) $state.Stopped.Add($Process.Index) }.GetNewClosure()
            GetLogLength        = { param([string] $Path) $null = $Path; 0 }
            GetAvailableMemory  = { $null }
            GetElapsedSeconds   = { $state.Now }.GetNewClosure()
            Sleep               = { $state.Now++ }.GetNewClosure()
            ReadText            = {
                param([string] $Path)
                $null = $Path -match 'shard-(\d+)'
                $index = [int] $Matches[1]
                switch (Split-Path -Leaf $Path) {
                    'pester-junit.xml' { '<testsuites tests="1" errors="0" failures="0" disabled="0" time="1" />' }
                    'coverage-hits.tsv' { '' }
                    'shard-files.json' { [ordered]@{ shardIndex = $index; shardCount = $state.Commands.Count; all = $state.Files; selected = @(& $state.Manifest $index $state.Commands.Count) } | ConvertTo-Json }
                }
            }.GetNewClosure()
            WriteText           = { param([string] $Path, [string] $Text) $null = $Text; $state.Written.Add((Split-Path -Leaf $Path)) }.GetNewClosure()
            Clock               = { [datetime]::new(2027, 1, 1, 12, 0, 0, [System.DateTimeKind]::Utc) }
            Logger              = { param([string] $Message) $state.Log.Add($Message) }.GetNewClosure()
        }
        [pscustomobject]@{ State = $state; Seams = $seams }
    }
}

Describe 'Invoke-PoshQCParallelTest batches (issue #1364)' {
    It 'PL01-BATCHES-PASSED-AS-SHARDS runs 201 files as eight shards in index order on four workers' {
        $run = & $script:NewRun -FileCount 201
        $seams = $run.Seams
        $result = Invoke-PoshQCParallelTest @seams -WorkerCount 4

        $result.ExitCode | Should -Be 0
        $run.State.Commands.Count | Should -Be 8
        for ($index = 1; $index -le 8; $index++) {
            $run.State.Commands[$index - 1] | Should -Match "-ShardIndex $index -ShardCount 8 "
            $run.State.Commands[$index - 1] | Should -Match "shard-$index[\\/]shard-files.json"
        }
        ($run.State.Started -join ',') | Should -BeExactly '0,0,0,0,1,1,1,1'
    }

    It 'PL02-WORKERCOUNT-CONCURRENT reports the concurrent workers, and one shard record per batch' {
        $run = & $script:NewRun -FileCount 201
        $seams = $run.Seams
        $result = Invoke-PoshQCParallelTest @seams -WorkerCount 4
        $result.WorkerCount | Should -Be 4
        $result.Shards.Count | Should -Be 8
        $run.State.Log[$run.State.Log.Count - 1] | Should -Match '^Invoke-PoshQCParallelTest: workers=4;'
    }

    It 'PL03-COMPLETENESS-OVER-BATCHES writes no merged file when a batch <Case> a file' -ForEach @(
        @{ Case = 'misses'; Broken = { param($Files, $Selected) $null = $Files; @($Selected | Select-Object -Skip 1) } }
        @{ Case = 'repeats'; Broken = { param($Files, $Selected) @($Selected) + $Files[0] } }
    ) {
        $run = & $script:NewRun -FileCount 201
        $seams = $run.Seams
        $state = $run.State
        $complete = $state.Manifest
        $state.Manifest = { param([int] $Index, [int] $Count) $selected = @(& $complete $Index $Count); if ($Index -eq 6) { & $Broken $state.Files $selected } else { $selected } }.GetNewClosure()

        $result = Invoke-PoshQCParallelTest @seams -WorkerCount 4

        $result.ExitCode | Should -Be 1
        $state.Written.Count | Should -Be 0
        ($state.Log -join "`n") | Should -Match 'Shard completeness check failed'
    }

    It 'PL12-FULL-RUN-WORKERS-CAPPED starts no more workers than a full run has files' {
        $run = & $script:NewRun -FileCount 2
        $seams = $run.Seams
        $result = Invoke-PoshQCParallelTest @seams -WorkerCount 8
        $result.WorkerCount | Should -Be 2
        $run.State.Commands.Count | Should -Be 2
        $result.ExitCode | Should -Be 0
    }
}

Describe 'Invoke-PoshQCParallelTest limits (issue #1364)' {
    It 'PL04-LIMIT-EXIT-ONE-NO-REPORT stops the workers and returns 1 without a merged file at the <Parameter>' -ForEach @(
        @{ Parameter = 'DurationLimitMinutes' }
        @{ Parameter = 'ProgressLimitMinutes' }
    ) {
        $run = & $script:NewRun -Stuck @(1, 2)
        $seams = $run.Seams
        $seams[$Parameter] = 1
        $result = Invoke-PoshQCParallelTest @seams -WorkerCount 2

        $result.ExitCode | Should -Be 1
        ($run.State.Stopped -join ',') | Should -BeExactly '1,2'
        $run.State.Written.Count | Should -Be 0
        $run.State.Now | Should -Be 60
    }

    It 'PL05-LIMIT-LOG-LINE logs the limit, the elapsed time, and the unfinished batches once' {
        $run = & $script:NewRun -Stuck @(2)
        $seams = $run.Seams
        $null = Invoke-PoshQCParallelTest @seams -WorkerCount 2 -DurationLimitMinutes 0.5
        $lines = @($run.State.Log | Where-Object { $_ -match ' limit of ' })
        $lines.Count | Should -Be 1
        $lines[0] | Should -Match 'duration limit of 0.5 minutes \(-DurationLimitMinutes\) after 30 s\. Unfinished batches: 2\.'
    }

    It 'PL08-DEFAULT-LIMITS uses <Minutes> minutes as the default of the <Name> limit' -ForEach @(
        @{ Name = 'duration'; Minutes = 20; Other = 'ProgressLimitMinutes' }
        @{ Name = 'progress'; Minutes = 10; Other = 'DurationLimitMinutes' }
    ) {
        $run = & $script:NewRun -FileCount 1 -Stuck @(1)
        $state = $run.State
        $seams = $run.Seams
        $seams[$Other] = 1000
        $seams.Sleep = { $state.Now += 60 }.GetNewClosure()
        $null = Invoke-PoshQCParallelTest @seams -WorkerCount 1
        $state.Now | Should -Be (60 * $Minutes)
        ($state.Log -join "`n") | Should -Match "$Name limit of $Minutes minutes"
    }

    It 'PL09-NONPOSITIVE-REJECTED rejects <Value> for <Parameter>' -ForEach @(
        @{ Parameter = 'DurationLimitMinutes'; Value = 0 }
        @{ Parameter = 'DurationLimitMinutes'; Value = -1 }
        @{ Parameter = 'ProgressLimitMinutes'; Value = 0 }
        @{ Parameter = 'ProgressLimitMinutes'; Value = -1 }
    ) {
        $run = & $script:NewRun
        $seams = $run.Seams
        $seams[$Parameter] = $Value
        { Invoke-PoshQCParallelTest @seams } | Should -Throw "*$Parameter*"
        $run.State.Commands.Count | Should -Be 0
    }

    It 'PL10-PREPARATION-COUNTS counts the coverage preparation, and starts no worker when it reached the limit' {
        $run = & $script:NewRun
        $state = $run.State
        $seams = $run.Seams
        $prepare = $seams.InitializeCoverage
        $seams.InitializeCoverage = { param([hashtable] $Parameter) $state.Now += 60; & $prepare $Parameter }.GetNewClosure()
        $result = Invoke-PoshQCParallelTest @seams -WorkerCount 2 -DurationLimitMinutes 1
        $result.ExitCode | Should -Be 1
        $state.Commands.Count | Should -Be 0
        ($state.Log -join "`n") | Should -Match 'after 60 s\. Unfinished batches: 1, 2\.'
    }

    It 'PL11-EXIT-WAIT-BOUNDED waits for an exited worker with a time limit <Case>' -ForEach @(
        @{ Case = 'through the task of the process'; HasTask = $true; Expected = 'task 10000' }
        @{ Case = 'where the process has no such task'; HasTask = $false; Expected = 'wait 10000' }
    ) {
        # The fake never reports that its output pipe is closed, as when a child of the worker still holds it.
        $waits = New-Object 'System.Collections.Generic.List[string]'
        $process = [pscustomobject]@{ HasExited = $true; ExitCode = 5; Waits = $waits }
        $process | Add-Member -MemberType ScriptMethod -Name WaitForExit -Value { param($Milliseconds) $this.Waits.Add("wait $Milliseconds"); $false }
        if ($HasTask) {
            $task = [pscustomobject]@{ Waits = $waits }
            $task | Add-Member -MemberType ScriptMethod -Name Wait -Value { param($Milliseconds) $this.Waits.Add("task $Milliseconds"); $false }
            $process | Add-Member -MemberType NoteProperty -Name Task -Value $task
            $process | Add-Member -MemberType ScriptMethod -Name WaitForExitAsync -Value { $this.Task }
        }
        $run = & $script:NewRun -FileCount 1
        $seams = $run.Seams
        $seams.Remove('WaitShardProcess')
        $seams.StartShardProcess = { param([string[]] $ArgumentList, [string] $LogPath) $null = $ArgumentList, $LogPath; $process }.GetNewClosure()
        $seams.TestShardExited = { param($Process) $Process.HasExited }

        $result = Invoke-PoshQCParallelTest @seams -WorkerCount 1

        $result.Shards[0].ExitCode | Should -Be 5
        ($waits -join ',') | Should -BeExactly $Expected
    }
}

Describe 'Invoke-PoshQCParallelTest selection message (issue #1364)' {
    BeforeAll {
        $script:IsMessage = { param([string] $Text) $Text -match 'Name only the test files that the change affects' }
    }

    It 'PL06-MESSAGE-ABOVE-200 logs the file count of a selection of 201 files before the first worker starts' {
        $run = & $script:NewRun -FileCount 201
        $state = $run.State
        $seams = $run.Seams
        $start = $seams.StartShardProcess
        $seams.StartShardProcess = { param([string[]] $ArgumentList, [string] $LogPath) $state.Log.Add('worker started'); & $start $ArgumentList $LogPath }.GetNewClosure()
        $null = Invoke-PoshQCParallelTest @seams -WorkerCount 4 -TestPath @('tests')

        $messages = @($state.Log | Where-Object { & $script:IsMessage $_ })
        $messages.Count | Should -Be 1
        $messages[0] | Should -Match '\b201 test files\b'
        $state.Log.IndexOf($messages[0]) | Should -BeLessThan $state.Log.IndexOf('worker started')
    }

    It 'PL07-NO-MESSAGE-AT-200-OR-FULL logs no message for <Case>' -ForEach @(
        @{ Case = 'a selection of 200 files'; FileCount = 200; TestPath = @('tests') }
        @{ Case = 'a full run of 201 files'; FileCount = 201; TestPath = @() }
    ) {
        $run = & $script:NewRun -FileCount $FileCount
        $seams = $run.Seams
        $result = Invoke-PoshQCParallelTest @seams -WorkerCount 4 -TestPath $TestPath
        $result.ExitCode | Should -Be 0
        @($run.State.Log | Where-Object { & $script:IsMessage $_ }).Count | Should -Be 0
    }
}
