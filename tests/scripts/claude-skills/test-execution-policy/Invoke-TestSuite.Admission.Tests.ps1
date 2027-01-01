#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    CPU-cost admission of the test-execution launcher Invoke-TestSuite.ps1 (issue #1339).

.DESCRIPTION
    Several simulated launchers share one in-memory lock directory (TestExecutionLockTable.Helpers.ps1) and
    one simulated clock. A second launcher runs from inside the suite or the sleep of the first, so every
    interleaving is fixed. No case starts a process, creates a file, opens the real lock directory, or waits.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    . (Join-Path $script:RepoRoot '.claude/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1')
    . (Join-Path $script:RepoRoot 'tests/scripts/claude-hooks/TestExecutionLockTable.Helpers.ps1')
    $script:Start = [datetime]::new(2026, 12, 31, 12, 0, 0, [System.DateTimeKind]::Utc)
    # Pester 60 and 15 per file, pytest and jest 60 and 15, budget 80, on 8 logical CPUs.
    $script:CostConfig = '{"version":1,"machineLock":{"cpuBudgetPercent":80},"suites":{"pester":{"cpuPercent":{"full":60,"selection":15}},"pytest":{"cpuPercent":{"full":60,"selection":15}},"jest":{"cpuPercent":{"full":60,"selection":15}}}}'

    function Invoke-CaseLauncher {
        # One simulated launcher. OnRun runs while its suite runs; OnSleep runs at each poll wait. The state
        # variable $script:World holds the shared table, clock, and event list.
        param(
            [string] $Name = 'first', [string[]] $Word, [string] $Config = $script:CostConfig,
            [scriptblock] $OnRun = { }, [scriptblock] $OnSleep = { }, [int] $ExitCode = 0, [switch] $Throw, [switch] $ScopeFails
        )
        $case = @{ Config = $Config; OnRun = $OnRun; OnSleep = $OnSleep; ExitCode = $ExitCode; Throw = [bool]$Throw; ScopeFails = [bool]$ScopeFails }
        $seams = @{
            RepositoryRoot     = "/repo/$Name"
            LauncherDirectory  = "/repo/$Name/.claude/skills/test-execution-policy/scripts"
            TestPath           = { param([string] $Path) $Path.Replace('\', '/').EndsWith('/.claude/hooks/test-execution-policy.ps1') }
            ImportHelper       = { param([string] $Path) . (Join-Path $script:RepoRoot ".claude/hooks/$(Split-Path -Leaf $Path)") }
            ReadConfigText     = { param([string] $Path) [void] $Path; $case.Config }
            GetLockDirectory   = { $script:World.LockDirectoryReads++; '/locks' }
            StateFileSeam      = Get-TestExecutionLockTableSeam -Table $script:World.Table -Owner $Name
            GetProcessStartUtc = { param([int] $Id) [void] $Id; $script:Start }
            GetProcessorCount  = { 8 }
            Clock              = { $script:World.Now }
            Sleep              = { param([int] $Milliseconds) $script:World.Now = $script:World.Now.AddMilliseconds($Milliseconds); & $case.OnSleep }
            WriteStandardError = { param([string] $Line) $script:World.Errors.Add($Line) }
            WriteRunScope      = { param([string] $Path, [string] $Text) [void] $Path; [void] $Text; if ($case.ScopeFails) { throw 'disk full' }; $script:World.Table.Event.Add("scope $Name") }
            StartSuiteProcess  = {
                param([string] $FilePath, [string[]] $ArgumentList, [string] $WorkingDirectory)
                [void] $FilePath; [void] $ArgumentList; [void] $WorkingDirectory
                $script:World.Table.Event.Add("start $Name")
                $script:World.Records.Add((Get-TestExecutionLockTableRecord -Table $script:World.Table | Where-Object { $_['worktreeRoot'] -eq "/repo/$Name" }))
                $null = & $case.OnRun
                if ($case.Throw) { throw 'suite crashed' }
                $case.ExitCode
            }
        }
        $code = Invoke-TestSuiteLauncher @seams -ArgumentList $Word
        $script:World.Codes[$Name] = $code
        return $code
    }

    function Get-CaseStart {
        # The names of the launchers whose suite started, in order.
        return (@($script:World.Table.Event | Where-Object { $_ -like 'start *' } | ForEach-Object { $_.Substring(6) }) -join ',')
    }
}

Describe 'Invoke-TestSuiteLauncher admission by CPU cost (issue #1339)' {
    BeforeEach {
        $script:World = @{
            Table = Get-TestExecutionLockTable; Now = $script:Start; Codes = @{}; LockDirectoryReads = 0
            Errors = [System.Collections.Generic.List[string]]::new(); Records = [System.Collections.Generic.List[object]]::new()
        }
    }

    Context 'concurrent runs' {
        It '<Id>: a small selection starts while a full pester suite runs' -ForEach @(
            @{ Id = 'LAUNCH-SELECTION-BESIDE-FULL-OTHER-WORKTREE'; SecondRoot = 'second'; SecondWord = @('pester', '-TestPath', 'tests/a.Tests.ps1') }
            @{ Id = 'LAUNCH-SELECTION-BESIDE-FULL-OTHER-RUNNER'; SecondRoot = 'first'; SecondWord = @('pytest', 'tests/test_a.py') }
        ) {
            # Act: the second run starts inside the first suite; it would exit 75 if it had to wait.
            $code = Invoke-CaseLauncher -Name 'first' -Word @('pester') -OnRun { $script:Inner = Invoke-CaseLauncher -Name $SecondRoot -Word $SecondWord }

            # Assert
            $code | Should -Be 0
            $script:Inner | Should -Be 0
            Get-CaseStart | Should -BeExactly "first,$SecondRoot"
            $script:World.Now | Should -Be $script:Start -Because 'the second run never waited'
        }

        It 'LAUNCH-SAME-KEY-WAITS: a selection of the running runner in the same worktree exits 75' {
            # Act
            $null = Invoke-CaseLauncher -Name 'first' -Word @('pester', '-TestPath', 'tests/a.Tests.ps1') -OnRun { $script:Inner = Invoke-CaseLauncher -Name 'first' -Word @('pester', '-TestPath', 'tests/b.Tests.ps1') }

            # Assert
            $script:Inner | Should -Be 75
            Get-CaseStart | Should -BeExactly 'first'
            # Every simulated launcher has the pid of this test process, so the holder is described as stale.
            $script:World.Errors[0] | Should -BeLike "TEST_EXECUTION_QUEUE_TIMEOUT:*(stale record for pid $PID); waited 90000 ms*"
        }

        It 'LAUNCH-OVER-BUDGET-WAITS-THEN-RUNS: a second full suite waits and starts after the first is released' {
            # Arrange: a full suite of another process runs until the second launcher has polled twice.
            $seam = Get-TestExecutionLockTableSeam -Table $script:World.Table -Owner 'other'
            . (Join-Path $script:RepoRoot '.claude/hooks/test-execution-lock-decision.ps1')
            . (Join-Path $script:RepoRoot '.claude/hooks/test-execution-lock.ps1')
            $run = @{ ProcessId = 1; ProcessStartUtc = $script:Start; Suite = 'pester'; CommandLine = @(); WorktreeRoot = '/repo/other'; PolicyVersion = 1; OutputKey = 'pester|/repo/other'; Hash = 'other'; CpuPercent = 60; BudgetPercent = 80; FirstAttemptUtc = $script:Start }
            $other = Invoke-TestExecutionAdmissionAttempt -Directory '/locks' -Run $run -Clock { $script:Start } -StateFileSeam $seam
            $script:Polls = 0

            # Act
            $code = Invoke-CaseLauncher -Name 'second' -Word @('pester') -OnSleep {
                $script:Polls++
                $script:StartedWhileWaiting = Get-CaseStart
                if ($script:Polls -eq 2) { Complete-TestExecutionAdmission -Lease $other.Lease -StateFileSeam $seam }
            }

            # Assert
            $code | Should -Be 0
            $script:Polls | Should -Be 2
            $script:StartedWhileWaiting | Should -BeExactly ''
            Get-CaseStart | Should -BeExactly 'second'
        }

        It 'LAUNCH-UNDECLARED-RUNS-ALONE: without declared costs a small selection waits for another suite' {
            # Act
            $null = Invoke-CaseLauncher -Name 'first' -Config '{"version":1}' -Word @('pester', '-TestPath', 'tests/a.Tests.ps1') -OnRun { $script:Inner = Invoke-CaseLauncher -Name 'second' -Config '{"version":1}' -Word @('pytest', 'tests/test_a.py') }

            # Assert
            $script:Inner | Should -Be 75
            $script:World.Records[0]['cpuPercent'] | Should -Be 100
        }

        It 'LAUNCH-BUDGET-ZERO: a run with budget 0 starts alone and keeps a later run with a higher budget waiting' {
            # Arrange
            $zero = $script:CostConfig.Replace('"cpuBudgetPercent":80', '"cpuBudgetPercent":0')

            # Act
            $code = Invoke-CaseLauncher -Name 'first' -Config $zero -Word @('pytest', 'tests/test_a.py') -OnRun { $script:Inner = Invoke-CaseLauncher -Name 'second' -Word @('pytest', 'tests/test_a.py') }

            # Assert
            $code | Should -Be 0
            $script:Inner | Should -Be 75
        }
    }

    Context 'order of the launcher steps' {
        It 'LAUNCH-EVENT-ORDER: the run is admitted, runs, writes its run scope, and is then released' {
            # Act
            $null = Invoke-CaseLauncher -Word @('pytest')

            # Assert
            ($script:World.Table.Event -join ',') | Should -BeExactly 'open admission.lock,open test-suite.lock,list run,list wait,open run,flush run,close admission.lock,start first,scope first,close run,delete run,close test-suite.lock'
        }

        It 'LAUNCH-THROW-RELEASES: a suite that throws writes no run scope and releases every handle' {
            # Act / Assert
            { Invoke-CaseLauncher -Word @('pytest') -Throw } | Should -Throw '*suite crashed*'
            $script:World.Table.Event | Should -Not -Contain 'scope first'
            $script:World.Table.Handle.Count | Should -Be 0
            @(Get-TestExecutionLockTableRecord -Table $script:World.Table).Count | Should -Be 0
        }

        It 'LAUNCH-SCOPE-FAILURE-RELEASES: a run-scope write failure keeps the exit code and releases every handle' {
            # Act
            $code = Invoke-CaseLauncher -Word @('pytest') -ExitCode 4 -ScopeFails

            # Assert
            $code | Should -Be 4
            $script:World.Errors[0] | Should -BeLike 'TEST_EXECUTION_RUN_SCOPE_UNWRITTEN:*disk full*'
            $script:World.Table.Handle.Count | Should -Be 0
        }
    }

    Context 'place in the queue' {
        BeforeEach {
            # A full pytest suite of another worktree runs; the waiter is a full pester suite that exits 75 four
            # times, each retry 30 seconds after the last exit, so it is overdue when the running suite ends.
            $script:WaitUntilOverdue = {
                foreach ($try in 1..4) {
                    $script:Exit = Invoke-CaseLauncher -Name 'waiter' -Word @('pester')
                    if ($try -lt 4) { $script:World.Now = $script:World.Now.AddSeconds(30) }
                }
            }
        }

        It 'LAUNCH-RETRY-KEEPS-PLACE: a retry within 60 seconds of an exit 75 runs before a later run that would delay it' {
            # Arrange
            $null = Invoke-CaseLauncher -Name 'running' -Word @('pytest') -OnRun $script:WaitUntilOverdue
            $script:Exit | Should -Be 75
            $script:World.Now = $script:World.Now.AddSeconds(59)

            # Act: a later full run polls on the empty machine, and the waiter returns during its first poll.
            $script:Returned = $false
            $later = Invoke-CaseLauncher -Name 'later' -Word @('pytest') -OnSleep {
                if (-not $script:Returned) { $script:Returned = $true; $script:Retry = Invoke-CaseLauncher -Name 'waiter' -Word @('pester') }
            }

            # Assert
            $script:Retry | Should -Be 0
            $later | Should -Be 0
            Get-CaseStart | Should -BeExactly 'running,waiter,later'
        }

        It 'LAUNCH-HARMLESS-RUN-PASSES: a later selection that leaves room for the overdue waiter starts at once' {
            # Arrange
            $null = Invoke-CaseLauncher -Name 'running' -Word @('pytest') -OnRun $script:WaitUntilOverdue
            $before = $script:World.Now

            # Act
            $code = Invoke-CaseLauncher -Name 'later' -Word @('pytest', 'tests/test_a.py')

            # Assert
            $code | Should -Be 0
            $script:World.Now | Should -Be $before
        }

        It 'LAUNCH-RESERVATION-UNIDENTIFIED: a run that waits only for the overdue ticket names no holder with <Case>' -ForEach @(
            @{ Case = 'no running suite'; WithRunning = $false }
            @{ Case = 'a running suite'; WithRunning = $true }
        ) {
            # Arrange: the ticket is refreshed at each poll of the later run, so its reservation stays active.
            # Without the ticket the later run would fit: 60 alone, or 60 beside the running selection of 15.
            $null = Invoke-CaseLauncher -Name 'running' -Word @('pytest') -OnRun $script:WaitUntilOverdue
            $script:World.Errors.Clear()
            $ticketKey = @($script:World.Table.File.Keys | Where-Object { $_ -like '*/wait.*.json' })[0]
            $refresh = {
                $ticket = ConvertFrom-Json -InputObject $script:World.Table.File[$ticketKey] -AsHashtable
                $ticket['lastSeenUtc'] = $script:World.Now
                $script:World.Table.File[$ticketKey] = ConvertTo-Json -InputObject $ticket -Compress
            }
            & $refresh
            $later = { $script:Inner = Invoke-CaseLauncher -Name 'later' -Word @('pytest') -OnSleep $refresh }

            # Act
            if ($WithRunning) { $null = Invoke-CaseLauncher -Name 'small' -Word @('jest', 'a.test.ts') -OnRun $later } else { & $later }

            # Assert
            $script:Inner | Should -Be 75
            $script:World.Errors[0] | Should -BeLike 'TEST_EXECUTION_QUEUE_TIMEOUT:* held by an unidentified process; waited 90000 ms*'
        }
    }

    Context 'launcher inputs' {
        It 'LAUNCH-COST-FROM-CALLER-WORDS: the lane-exclusion words do not change the cost of <Word>' -ForEach @(
            @{ Word = @('pytest', 'tests/test_a.py'); Expected = 15 }
            @{ Word = @('jest', 'test/a.test.ts'); Expected = 15 }
            @{ Word = @('pester', '-TestPath', 'a.Tests.ps1', 'b.Tests.ps1'); Expected = 30 }
            @{ Word = @('pester'); Expected = 60 }
        ) {
            # Act
            $null = Invoke-CaseLauncher -Word $Word

            # Assert
            $script:World.Records[0]['cpuPercent'] | Should -Be $Expected
            $script:World.Records[0]['budgetPercent'] | Should -Be 80
        }

        It 'LAUNCH-INVALID-KEY: <Field> stops with exit 2 before the lock directory is read' -ForEach @(
            @{ Field = 'machineLock.cpuBudgetPercent'; Config = '{"machineLock":{"cpuBudgetPercent":101}}' }
            @{ Field = 'suites.pester.cpuPercent.full'; Config = '{"suites":{"pester":{"cpuPercent":{"full":0}}}}' }
            @{ Field = 'suites.pester.cpuPercent.selection'; Config = '{"suites":{"pester":{"cpuPercent":{"full":50,"selection":1.5}}}}' }
        ) {
            # Act
            $code = Invoke-CaseLauncher -Config $Config -Word @('pester')

            # Assert
            $code | Should -Be 2
            $script:World.Errors[0] | Should -BeLike "TEST_EXECUTION_POLICY_BLOCKED:*'$Field'*"
            $script:World.LockDirectoryReads | Should -Be 0
            $script:World.Table.Event.Count | Should -Be 0
        }

        It 'LAUNCH-DISABLED-NO-STATE: with the lock disabled the suite runs beside another and leaves no state' {
            # Act
            $code = Invoke-CaseLauncher -Config '{"machineLock":{"enabled":false}}' -Word @('pester')

            # Assert
            $code | Should -Be 0
            ($script:World.Table.Event -join ',') | Should -BeExactly 'start first,scope first'
            $script:World.Table.File.Count | Should -Be 0
            $script:World.LockDirectoryReads | Should -Be 0
        }
    }
}
