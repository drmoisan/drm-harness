Set-StrictMode -Version Latest

# Unit tests for scripts/powershell/PoshQC/PoshQC.ParallelSchedule.psm1 (issue #1364). Processes, time, waiting, log
# lengths, and memory are injected. Simulated time advances one second per poll, so no test starts a process or waits.

# A process of a .NET version that can end the child processes too.
class SchedulePoshQCTreeProcess {
    [int] $Id = 4242
    [bool] $HasExited
    [string] $FailKill = ''
    [System.Collections.Generic.List[string]] $Calls = [System.Collections.Generic.List[string]]::new()
    [void] Kill() { $this.Calls.Add('kill') }
    [void] Kill([bool] $EntireTree) {
        $this.Calls.Add("kill tree=$EntireTree")
        if ($this.FailKill -eq 'exited') { $this.HasExited = $true }
        if ($this.FailKill) { throw 'the process cannot be ended' }
    }
    [bool] WaitForExit([int] $Milliseconds) { $this.Calls.Add("wait $Milliseconds"); return $false }
}

# A process of a .NET version that can end only the process itself.
class SchedulePoshQCPlainProcess {
    [int] $Id = 4242
    [bool] $HasExited
    [System.Collections.Generic.List[string]] $Calls = [System.Collections.Generic.List[string]]::new()
    [void] Kill() { $this.Calls.Add('kill') }
    [bool] WaitForExit([int] $Milliseconds) { $this.Calls.Add("wait $Milliseconds"); return $true }
}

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

    # Returns a simulated run: batch index to run time in seconds, exit codes, log length, and memory are data.
    $script:NewWorld = {
        param([hashtable] $Seconds = @{}, [hashtable] $ExitCode = @{}, [scriptblock] $LogLength = { 0 }, [scriptblock] $Memory = { 8GB })
        $source = @{ LogLength = $LogLength; Memory = $Memory }
        $world = @{
            Now = 0; Seconds = $Seconds; ExitCode = $ExitCode
            StartTime = [ordered]@{}; Waited = @(); Stopped = @(); StopTime = $null; MemoryReads = 0; MaxRunning = 0
            Log = New-Object 'System.Collections.Generic.List[string]'
        }
        $seams = @{
            StartedSeconds       = 0
            DurationLimitMinutes = 100
            ProgressLimitMinutes = 100
            StartBatch           = {
                param([int] $Index)
                $world.StartTime["$Index"] = $world.Now
                $world.MaxRunning = [math]::Max($world.MaxRunning, $world.StartTime.Count - $world.Waited.Count)
                [pscustomobject]@{ ShardIndex = $Index; Directory = "shard-$Index"; LogPath = "log-$Index"; Process = [pscustomobject]@{ Index = $Index }; ExitCode = $null }
            }.GetNewClosure()
            TestExited           = {
                param($Process)
                $runTime = if ($world.Seconds.ContainsKey($Process.Index)) { $world.Seconds[$Process.Index] } else { 10 }
                $world.Now - $world.StartTime["$($Process.Index)"] -ge $runTime
            }.GetNewClosure()
            WaitProcess          = {
                param($Process)
                $world.Waited += $Process.Index
                if ($world.ExitCode.ContainsKey($Process.Index)) { $world.ExitCode[$Process.Index] } else { 0 }
            }.GetNewClosure()
            StopProcess          = { param($Process) $world.Stopped += $Process.Index; $world.StopTime = $world.Now }.GetNewClosure()
            GetLogLength         = { param([string] $Path) & $source.LogLength $Path $world.Now }.GetNewClosure()
            GetAvailableMemory   = { $world.MemoryReads++; & $source.Memory $world }.GetNewClosure()
            GetElapsedSeconds    = { $world.Now }.GetNewClosure()
            Sleep                = { $world.Now++ }.GetNewClosure()
            Logger               = { param([string] $Message) $world.Log.Add($Message) }.GetNewClosure()
        }
        [pscustomobject]@{ World = $world; Seams = $seams }
    }

    $script:RunSchedule = {
        param([hashtable] $Seams, [int] $BatchCount, [int] $WorkerCount)
        InModuleScope PoshQC -Parameters @{ Seams = $Seams; BatchCount = $BatchCount; WorkerCount = $WorkerCount } {
            param($Seams, $BatchCount, $WorkerCount)
            Invoke-PoshQCParallelSchedule @Seams -BatchCount $BatchCount -WorkerCount $WorkerCount
        }
    }
    $script:Never = [int]::MaxValue
}

Describe 'Get-PoshQCParallelBatchCount (issue #1364)' {
    It 'SB01-BATCH-COUNT gives <Expected> batches for <Files> files and <Workers> workers' -ForEach @(
        @{ Files = 1; Workers = 4; Expected = 1 }
        @{ Files = 3; Workers = 4; Expected = 3 }
        @{ Files = 4; Workers = 4; Expected = 4 }
        @{ Files = 200; Workers = 4; Expected = 4 }
        @{ Files = 201; Workers = 4; Expected = 8 }
        @{ Files = 400; Workers = 4; Expected = 8 }
        @{ Files = 401; Workers = 4; Expected = 12 }
        @{ Files = 871; Workers = 4; Expected = 20 }
        @{ Files = 50; Workers = 1; Expected = 1 }
        @{ Files = 51; Workers = 1; Expected = 2 }
    ) {
        InModuleScope PoshQC -Parameters @{ Files = $Files; Workers = $Workers } {
            param($Files, $Workers)
            Get-PoshQCParallelBatchCount -FileCount $Files -WorkerCount $Workers
        } | Should -Be $Expected
    }

    It 'SB02-FILES-PER-BATCH gives <Expected> batches for <Files> files, <Workers> workers, and <PerBatch> files per batch (issue #1370)' -ForEach @(
        @{ Files = 452; Workers = 2; PerBatch = 500; Expected = 2 }
        @{ Files = 452; Workers = 3; PerBatch = 500; Expected = 3 }
        @{ Files = 501; Workers = 1; PerBatch = 500; Expected = 2 }
        @{ Files = 3; Workers = 2; PerBatch = 1; Expected = 3 }
    ) {
        InModuleScope PoshQC -Parameters @{ Files = $Files; Workers = $Workers; PerBatch = $PerBatch } {
            param($Files, $Workers, $PerBatch)
            Get-PoshQCParallelBatchCount -FileCount $Files -WorkerCount $Workers -FilesPerBatch $PerBatch
        } | Should -Be $Expected
    }

    It 'SB03-FILES-PER-BATCH-RANGE rejects a batch size below 1 (issue #1370)' {
        { InModuleScope PoshQC { Get-PoshQCParallelBatchCount -FileCount 1 -WorkerCount 1 -FilesPerBatch 0 } } | Should -Throw -ExpectedMessage '*FilesPerBatch*'
    }
}

Describe 'Get-PoshQCAvailableMemory (issue #1364)' {
    BeforeAll {
        $script:GetMemory = {
            param([scriptblock] $Text, [scriptblock] $Collector)
            InModuleScope PoshQC -Parameters @{ Text = $Text; Collector = $Collector } {
                param($Text, $Collector)
                Get-PoshQCAvailableMemory -ReadMemoryText $Text -ReadCollectorMemory $Collector
            }
        }
    }

    It 'SM01-MEMAVAILABLE-PARSED returns MemAvailable in bytes and does not ask the garbage collector' {
        & $script:GetMemory { "MemTotal:  24000 kB`nMemFree:  100 kB`nMemAvailable:    2048 kB`n" } { throw 'not used' } | Should -Be 2MB
    }

    It 'SM02-GC-FALLBACK returns the free memory of the garbage collector when there is no meminfo file' {
        & $script:GetMemory { $null } { [pscustomobject]@{ TotalAvailableMemoryBytes = 10GB; MemoryLoadBytes = 4GB } } | Should -Be 6GB
    }

    It 'SM03-UNREADABLE-NULL returns null when <Case>' -ForEach @(
        @{ Case = 'the text has no MemAvailable row'; Text = { 'MemTotal: 24000 kB' }; Collector = { throw 'not used' } }
        @{ Case = 'the file cannot be read'; Text = { throw 'denied' }; Collector = { throw 'not used' } }
        @{ Case = 'the collector has no memory information'; Text = { $null }; Collector = { $null } }
        @{ Case = 'the collector has not run yet'; Text = { $null }; Collector = { [pscustomobject]@{ TotalAvailableMemoryBytes = 0; MemoryLoadBytes = 0 } } }
    ) {
        & $script:GetMemory $Text $Collector | Should -BeNullOrEmpty
    }

    It 'SM04-DEFAULT-SEAMS reads the meminfo file, and without it asks the garbage collector' {
        $read = InModuleScope PoshQC {
            Mock -CommandName Test-Path -MockWith { $true }
            Mock -CommandName Get-Content -MockWith { 'MemAvailable: 1024 kB' } -ParameterFilter { $LiteralPath -eq '/proc/meminfo' }
            Get-PoshQCAvailableMemory
        }
        $read | Should -Be 1MB
        $collector = InModuleScope PoshQC {
            Mock -CommandName Test-Path -MockWith { $false }
            @(Get-PoshQCAvailableMemory)
        }
        if ($null -ne $collector) { $collector | Should -BeGreaterOrEqual 0 }
    }
}

Describe 'Stop-PoshQCParallelProcess (issue #1364)' {
    BeforeAll {
        $script:StopProcess = {
            param($Process)
            InModuleScope PoshQC -Parameters @{ Process = $Process } { param($Process) Stop-PoshQCParallelProcess -Process $Process -TimeoutMilliseconds 700 }
        }
    }

    It 'SK01-STOP-TREE ends the process with its child processes' {
        $process = [SchedulePoshQCTreeProcess]::new()
        & $script:StopProcess $process
        $process.Calls[0] | Should -BeExactly 'kill tree=True'
    }

    It 'SK02-STOP-WITHOUT-OVERLOAD ends the process where child processes cannot be included' {
        $process = [SchedulePoshQCPlainProcess]::new()
        & $script:StopProcess $process
        $process.Calls[0] | Should -BeExactly 'kill'
    }

    It 'SK03-ALREADY-EXITED accepts a process that exited before the call or during it' {
        $before = [SchedulePoshQCTreeProcess]::new()
        $before.HasExited = $true
        $during = [SchedulePoshQCTreeProcess]::new()
        $during.FailKill = 'exited'

        & $script:StopProcess $before
        & $script:StopProcess $during

        $before.Calls.Count | Should -Be 0
        $during.HasExited | Should -BeTrue
    }

    It 'SK04-STOP-WAIT-BOUNDED waits for the exit with the time limit, and returns when the limit passes' {
        $process = [SchedulePoshQCTreeProcess]::new()
        & $script:StopProcess $process
        $process.Calls[1] | Should -BeExactly 'wait 700' -Because 'a wait without a limit also waits for children that hold the output pipe'
    }

    It 'SK05-STOP-FAILURE-THROWS reports a process that cannot be ended' {
        $process = [SchedulePoshQCTreeProcess]::new()
        $process.FailKill = 'running'
        { & $script:StopProcess $process } | Should -Throw '*the process cannot be ended*'
    }
}

Describe 'Invoke-PoshQCParallelSchedule order and workers (issue #1364)' {
    It 'SS01-INDEX-ORDER-NEXT-FREE starts the batches in index order, each as soon as a worker is free' {
        $run = & $script:NewWorld -Seconds @{ 1 = 10; 2 = 3; 3 = 3; 4 = 3; 5 = 3 }
        $result = & $script:RunSchedule $run.Seams 5 2

        ($run.World.StartTime.Keys -join ',') | Should -BeExactly '1,2,3,4,5'
        ($run.World.StartTime.Values -join ',') | Should -BeExactly '0,0,3,6,9'
        $result.Completed | Should -BeTrue
        (@($result.Shards | ForEach-Object { $_.ShardIndex }) -join ',') | Should -BeExactly '1,2,3,4,5'
        $run.World.Stopped.Count | Should -Be 0
    }

    It 'SS02-NEVER-ABOVE-WORKERS runs as many batches at once as there are workers, and no more' {
        $run = & $script:NewWorld
        $null = & $script:RunSchedule $run.Seams 7 3
        $run.World.MaxRunning | Should -Be 3
    }

    It 'SS03-FAILED-BATCH-CONTINUES runs the remaining batches after a failed one' {
        $run = & $script:NewWorld -ExitCode @{ 1 = 3 }
        $result = & $script:RunSchedule $run.Seams 3 1

        (@($result.Shards | ForEach-Object { $_.ExitCode }) -join ',') | Should -BeExactly '3,0,0'
        $result.Completed | Should -BeTrue
        $run.World.Log[0] | Should -BeExactly 'Shard 1 exited with code 3; log: log-1'
    }

    It 'SS04-EXCEPTION-STOPS-WORKERS stops every running worker when the loop throws, also after a failed stop' {
        $run = & $script:NewWorld -Seconds @{ 1 = $script:Never; 2 = $script:Never }
        $world = $run.World
        $seams = $run.Seams
        $seams.Sleep = { throw 'loop failure' }
        $seams.StopProcess = { param($Process) $world.Stopped += $Process.Index; if ($Process.Index -eq 1) { throw 'cannot stop' } }.GetNewClosure()

        { & $script:RunSchedule $seams 3 2 } | Should -Throw '*loop failure*'
        ($world.Stopped -join ',') | Should -BeExactly '1,2'
        ($world.Log -join "`n") | Should -Match 'Shard 1 could not be stopped: .*cannot stop'
    }

    It 'SS05-EXITED-BEFORE-FIRST-POLL collects a worker that exited at once with its exit code' {
        $run = & $script:NewWorld -Seconds @{ 1 = 0 } -ExitCode @{ 1 = 7 }
        $result = & $script:RunSchedule $run.Seams 1 1
        $result.Shards[0].ExitCode | Should -Be 7
        $result.Completed | Should -BeTrue
    }
}

Describe 'Invoke-PoshQCParallelSchedule limits (issue #1364)' {
    It 'SL01-DURATION-BOUNDARY stops exactly at the limit, counted from the start of the whole run' {
        $run = & $script:NewWorld -Seconds @{ 1 = $script:Never }
        $run.Seams.DurationLimitMinutes = 1
        $run.Seams.StartedSeconds = -15
        $result = & $script:RunSchedule $run.Seams 1 1

        $run.World.StopTime | Should -Be 45 -Because '15 seconds passed before the first batch'
        $result.Completed | Should -BeFalse
        $result.Shards[0].ExitCode | Should -BeNullOrEmpty
    }

    It 'SL02-PROGRESS-BOUNDARY stops exactly at the limit without log growth or a finished batch' {
        $run = & $script:NewWorld -Seconds @{ 1 = $script:Never }
        $run.Seams.ProgressLimitMinutes = 1
        $result = & $script:RunSchedule $run.Seams 1 1
        $run.World.StopTime | Should -Be 60
        $result.Completed | Should -BeFalse
    }

    It 'SL03-LOG-GROWTH-RESTARTS restarts the progress limit when the log of any worker grows' {
        $run = & $script:NewWorld -Seconds @{ 1 = $script:Never; 2 = $script:Never } -LogLength { param($Path, $Now) if ($Path -eq 'log-2' -and $Now -ge 50) { 100 } else { 0 } }
        $run.Seams.ProgressLimitMinutes = 1
        $null = & $script:RunSchedule $run.Seams 2 2
        $run.World.StopTime | Should -Be 110
    }

    It 'SL04-FINISHED-BATCH-RESTARTS restarts the progress limit when a batch finishes' {
        $run = & $script:NewWorld -Seconds @{ 1 = 40; 2 = $script:Never }
        $run.Seams.ProgressLimitMinutes = 1
        $null = & $script:RunSchedule $run.Seams 2 2
        $run.World.StopTime | Should -Be 100
    }

    It 'SL05-LIMIT-STOPS-ALL stops the workers, starts no further batch, and logs one line at the <Limit> limit' -ForEach @(
        @{ Limit = 'duration'; Parameter = 'DurationLimitMinutes'; Seconds = 60 }
        @{ Limit = 'progress'; Parameter = 'ProgressLimitMinutes'; Seconds = 65 }
    ) {
        $run = & $script:NewWorld -Seconds @{ 1 = 5; 2 = $script:Never; 3 = $script:Never }
        $run.Seams[$Parameter] = 1
        $null = & $script:RunSchedule $run.Seams 5 2

        ($run.World.Stopped -join ',') | Should -BeExactly '2,3'
        ($run.World.StartTime.Keys -join ',') | Should -BeExactly '1,2,3'
        $lines = @($run.World.Log | Where-Object { $_ -match 'limit' })
        $lines.Count | Should -Be 1
        $lines[0] | Should -BeExactly "The run was stopped at the $Limit limit of 1 minutes (-$Parameter) after $Seconds s. Unfinished batches: 2, 3, 4, 5. No merged artifact was written."
    }
}

Describe 'Invoke-PoshQCParallelSchedule memory (issue #1364)' {
    It 'SR01-LOW-MEMORY-WAITS starts no further batch while another runs and memory is low' {
        $run = & $script:NewWorld -Memory { param($World) if ($World.StartTime.Count -gt 0 -and $World.Now -lt 5) { 2GB - 1 } else { 8GB } }
        $null = & $script:RunSchedule $run.Seams 2 2
        ($run.World.StartTime.Values -join ',') | Should -BeExactly '0,5'
        ($run.World.Log -join "`n") | Should -Not -Match 'Warning'
    }

    It 'SR02-LOW-MEMORY-ALONE-WARNS starts one batch with a warning when none runs and memory stays low' {
        $run = & $script:NewWorld -Memory { 1GB }
        $result = & $script:RunSchedule $run.Seams 2 2

        ($run.World.StartTime.Values -join ',') | Should -BeExactly '0,10'
        $result.Completed | Should -BeTrue
        $warnings = @($run.World.Log | Where-Object { $_ -match '^Warning' })
        $warnings.Count | Should -Be 2
        $warnings[0] | Should -BeExactly 'Warning: only 1024 MB of memory is available; batch 1 starts because no other batch is running.'
    }

    It 'SR03-EVERY-BATCH-CHECKED reads the available memory before each start' {
        $run = & $script:NewWorld
        $null = & $script:RunSchedule $run.Seams 4 2
        $run.World.MemoryReads | Should -Be 4
    }

    It 'SR04-EXACTLY-RESERVE-STARTS starts a further batch when exactly 2 GB is left <Case>' -ForEach @(
        @{ Case = 'after the 1 GB of a new batch'; Memory = { 3GB }; Expected = '0,0' }
        @{ Case = 'and not one byte less'; Memory = { 3GB - 1 }; Expected = '0,30' }
        @{ Case = 'with no new batch'; Memory = { 2GB }; Expected = '0,30' }
    ) {
        $run = & $script:NewWorld -Seconds @{ 1 = 40 } -Memory $Memory
        $null = & $script:RunSchedule $run.Seams 2 2
        ($run.World.StartTime.Values -join ',') | Should -BeExactly $Expected
    }

    It 'SR05-UNREADABLE-NO-CHECK starts the batches without a warning when the memory is unknown' {
        $run = & $script:NewWorld -Memory { $null }
        $result = & $script:RunSchedule $run.Seams 2 2
        ($run.World.StartTime.Values -join ',') | Should -BeExactly '0,0'
        $result.Completed | Should -BeTrue
        ($run.World.Log -join "`n") | Should -Not -Match 'Warning'
    }

    It 'SR06-NEW-BATCH-COUNTED starts one batch per 30 seconds when a constant 2.1 GB is available' {
        $run = & $script:NewWorld -Seconds @{ 1 = 100; 2 = 100; 3 = 100 } -Memory { 2.1GB }
        $null = & $script:RunSchedule $run.Seams 3 4
        ($run.World.StartTime.Values -join ',') | Should -BeExactly '0,30,60' -Because 'the memory of a new process is not yet visible, and counts for 30 seconds only'
    }

    It 'SR07-ENOUGH-MEMORY-STARTS-ALL starts four batches at once when a constant 6 GB is available' {
        $run = & $script:NewWorld -Memory { 6GB }
        $null = & $script:RunSchedule $run.Seams 4 4
        ($run.World.StartTime.Values -join ',') | Should -BeExactly '0,0,0,0'
    }

    It 'SR08-FINISHED-NOT-COUNTED does not count a new batch that has already finished' {
        $run = & $script:NewWorld -Seconds @{ 1 = 5; 2 = 100 } -Memory { 3GB }
        $null = & $script:RunSchedule $run.Seams 3 2
        ($run.World.StartTime.Values -join ',') | Should -BeExactly '0,0,5'
    }
}
