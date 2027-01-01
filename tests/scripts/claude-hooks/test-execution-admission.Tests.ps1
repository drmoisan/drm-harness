#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Tests for the admission attempt, release, and holder text of the machine test-suite lock adapter
    (issue #1339).

.DESCRIPTION
    Every case runs against both byte-identical copies under .claude/hooks and .codex/hooks. State files
    live in the in-memory table of TestExecutionLockTable.Helpers.ps1, which enforces share modes. A second
    simulated launcher runs from inside a seam of the first, so every interleaving is fixed. No case
    creates a file, opens the real lock directory, starts a process, or waits. The default list and read
    operations run over committed repository files only.
#>

BeforeDiscovery {
    $script:LockCopies = @(@{ Folder = '.claude/hooks' }, @{ Folder = '.codex/hooks' })
}

Describe 'test-execution admission in <Folder> (issue #1339)' -ForEach $script:LockCopies {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        . (Join-Path $PSScriptRoot 'TestExecutionLockTable.Helpers.ps1')
        . (Join-Path $script:RepoRoot "$Folder/test-execution-policy.ps1")
        . (Join-Path $script:RepoRoot "$Folder/test-execution-lock-decision.ps1")
        . (Join-Path $script:RepoRoot "$Folder/test-execution-lock.ps1")
        $script:Locks = '/locks'
        $script:Start = [datetime]::new(2026, 12, 31, 12, 0, 0, [System.DateTimeKind]::Utc)

        function Invoke-CaseAttempt {
            # One admission attempt of the simulated process Owner; the hash of its ticket is its owner name.
            param([hashtable] $Table, [string] $Owner = 'first', [string] $Key = "key-$Owner", [int] $Cost = 60, [int] $Budget = 80, [datetime] $FirstAttempt = $script:Now, [hashtable] $Seam)
            if ($null -eq $Seam) { $Seam = Get-TestExecutionLockTableSeam -Table $Table -Owner $Owner }
            $run = @{
                ProcessId = 101; ProcessStartUtc = $script:Start; Suite = 'pester'; CommandLine = @('pwsh', $Owner); WorktreeRoot = "/repo/$Owner"; PolicyVersion = 1
                OutputKey = $Key; Hash = $Owner; CpuPercent = $Cost; BudgetPercent = $Budget; FirstAttemptUtc = $FirstAttempt
            }
            return (Invoke-TestExecutionAdmissionAttempt -Directory $script:Locks -Run $run -Clock { $script:Now } -StateFileSeam $Seam)
        }

        function Complete-CaseRun {
            param([hashtable] $Table, $Attempt, [string] $Owner = 'first')
            Complete-TestExecutionAdmission -Lease $Attempt.Lease -StateFileSeam (Get-TestExecutionLockTableSeam -Table $Table -Owner $Owner)
        }

        function Add-CaseFile {
            # Store a state file that no process holds.
            param([hashtable] $Table, [string] $Name, [string] $Text)
            $Table.File["$script:Locks/$Name"] = $Text
        }

        function Get-CaseText {
            # Run-record or ticket text; a field set to $null is left out.
            param([hashtable] $Field = @{}, [string] $Suite = 'pytest')
            $time = { param($Value) $Value.ToString('o', [System.Globalization.CultureInfo]::InvariantCulture) }
            $record = [ordered]@{
                pid = 202; processStartUtc = (& $time $script:Start); suite = $Suite; commandLine = @(); worktreeRoot = '/repo/old'; acquiredAtUtc = (& $time $script:Start); policyVersion = 1
                outputKey = 'key-old'; cpuPercent = 10; budgetPercent = 80; firstSeenUtc = (& $time $script:Start); lastSeenUtc = (& $time $script:Start)
            }
            foreach ($name in $Field.Keys) {
                if ($null -eq $Field[$name]) { $record.Remove($name) } else { $record[$name] = if ($Field[$name] -is [datetime]) { & $time $Field[$name] } else { $Field[$name] } }
            }
            return (ConvertTo-Json -InputObject $record -Compress)
        }

        function Get-CaseTick {
            # UTC ticks of a parsed record time.
            param($Value)
            return ([datetime] $Value).ToUniversalTime().Ticks
        }
    }

    BeforeEach {
        $script:Now = $script:Start
        $script:Table = Get-TestExecutionLockTable
    }

    Context 'state directory' {
        It 'DIR-IGNORES-XDG-STATE-HOME: the directory is the per-user default with the variable unset and set' {
            # Arrange
            $previous = $env:XDG_STATE_HOME
            $expected = Get-TestExecutionLockDirectory -IsWindowsPlatform $IsWindows -LocalApplicationData ([Environment]::GetFolderPath('LocalApplicationData')) -HomeDirectory ([string] $env:HOME)
            try {
                # Act
                $env:XDG_STATE_HOME = $null
                $unset = Get-TestExecutionCurrentLockDirectory
                $env:XDG_STATE_HOME = '/elsewhere/state'
                $set = Get-TestExecutionCurrentLockDirectory
            } finally {
                $env:XDG_STATE_HOME = $previous
            }

            # Assert
            $unset | Should -BeExactly $expected
            $set | Should -BeExactly $expected
        }
    }

    Context 'admission attempt' {
        It 'ADM-GATE-BUSY-WRITES-NOTHING: a held gate returns Busy and touches no other file' {
            # Arrange
            $null = & $script:Table.Open $script:Table 'other' "$script:Locks/admission.lock" 'OpenOrCreate' 'None'
            $script:Table.Event.Clear()

            # Act
            $attempt = Invoke-CaseAttempt -Table $script:Table

            # Assert
            $attempt.Result | Should -BeExactly 'Busy'
            $attempt.Reason | Should -BeExactly 'Gate'
            $script:Table.Event.Count | Should -Be 0
            $script:Table.File.Count | Should -Be 1
        }

        It 'ADM-SHARED-BUSY-WRITES-TICKET: an exclusive holder of test-suite.lock leaves only a ticket' {
            # Arrange
            $null = & $script:Table.Open $script:Table 'old' "$script:Locks/test-suite.lock" 'OpenOrCreate' 'None'

            # Act
            $attempt = Invoke-CaseAttempt -Table $script:Table

            # Assert
            $attempt.Result | Should -BeExactly 'Busy'
            $attempt.Reason | Should -BeExactly 'SharedLock'
            @(Get-TestExecutionLockTableRecord -Table $script:Table -Kind 'wait').Count | Should -Be 1
            @(Get-TestExecutionLockTableRecord -Table $script:Table).Count | Should -Be 0
            @($script:Table.Handle.Values | ForEach-Object Owner) | Should -Be @('old') -Because 'the attempt releases its gate'
        }

        It 'ADM-WRAPPED-IOEXCEPTION-BUSY: an IOException wrapped by a method call also means Busy for <Name>' -ForEach @(
            @{ Name = 'admission.lock'; Reason = 'Gate' }
            @{ Name = 'test-suite.lock'; Reason = 'SharedLock' }
        ) {
            # Arrange
            $script:Table.Fail["open $Name"] = [System.Management.Automation.MethodInvocationException]::new('wrapped', [System.IO.IOException]::new('locked'))

            # Act
            $attempt = Invoke-CaseAttempt -Table $script:Table

            # Assert
            $attempt.Result | Should -BeExactly 'Busy'
            $attempt.Reason | Should -BeExactly $Reason
        }

        It 'ADM-DEAD-RECORD-DELETED: a record that nobody holds is deleted and its cost is not counted' {
            # Arrange
            Add-CaseFile -Table $script:Table -Name 'run.dead.json' -Text (Get-CaseText -Field @{ cpuPercent = 100; outputKey = 'key-first' })

            # Act
            $attempt = Invoke-CaseAttempt -Table $script:Table

            # Assert
            $attempt.Result | Should -BeExactly 'Free'
            $script:Table.File.Contains("$script:Locks/run.dead.json") | Should -BeFalse
        }

        It 'ADM-LIVE-RECORD-KEPT: a held record stays and its cost is counted' {
            # Arrange
            $null = Invoke-CaseAttempt -Table $script:Table -Owner 'first' -Cost 60

            # Act
            $attempt = Invoke-CaseAttempt -Table $script:Table -Owner 'second' -Cost 21

            # Assert
            $attempt.Reason | Should -BeExactly 'Budget'
            @(Get-TestExecutionLockTableRecord -Table $script:Table).Count | Should -Be 1
        }

        It 'ADM-EXPIRED-TICKET-DELETED: a ticket last seen 30 minutes ago is deleted and a newer one stays' {
            # Arrange
            Add-CaseFile -Table $script:Table -Name 'wait.gone.json' -Text (Get-CaseText)
            $script:Now = $script:Start.AddMinutes(30)
            Add-CaseFile -Table $script:Table -Name 'wait.kept.json' -Text (Get-CaseText -Field @{ firstSeenUtc = $script:Now; lastSeenUtc = $script:Now })

            # Act
            $attempt = Invoke-CaseAttempt -Table $script:Table

            # Assert
            $attempt.Result | Should -BeExactly 'Free'
            $script:Table.File.Contains("$script:Locks/wait.gone.json") | Should -BeFalse
            $script:Table.File.Contains("$script:Locks/wait.kept.json") | Should -BeTrue
        }

        It 'ADM-ADMIT-EFFECTS: admission holds the record and the shared lock and removes the ticket and the old holder file' {
            # Arrange
            Add-CaseFile -Table $script:Table -Name 'wait.first.json' -Text (Get-CaseText)
            Add-CaseFile -Table $script:Table -Name 'test-suite.holder.json' -Text '{}'

            # Act
            $attempt = Invoke-CaseAttempt -Table $script:Table

            # Assert
            $attempt.Result | Should -BeExactly 'Free'
            $attempt.Reason | Should -BeExactly ''
            (@($script:Table.Handle.Values | ForEach-Object { "$($_.Name) $($_.Share)" }) | Sort-Object) -join ',' | Should -BeExactly 'run Read,test-suite.lock ReadWrite'
            (@($script:Table.File.Keys | ForEach-Object { & $script:Table.Name $_ }) | Sort-Object) -join ',' | Should -BeExactly 'admission.lock,run,test-suite.lock'
        }

        It 'ADM-WAIT-EFFECTS: waiting writes the ticket and releases the shared lock and the gate' {
            # Arrange
            $null = Invoke-CaseAttempt -Table $script:Table -Owner 'first'

            # Act
            $attempt = Invoke-CaseAttempt -Table $script:Table -Owner 'second'

            # Assert
            $attempt.Result | Should -BeExactly 'Busy'
            $attempt.Lease | Should -BeNullOrEmpty
            @($script:Table.Handle.Values | Where-Object { $_.Owner -eq 'second' }).Count | Should -Be 0
            $script:Table.File.Contains("$script:Locks/wait.second.json") | Should -BeTrue
        }
    }

    Context 'record contents' {
        It 'ADM-RUN-FIELDS: the run record holds the seven holder fields and the four admission fields' {
            # Act
            $null = Invoke-CaseAttempt -Table $script:Table -Cost 55 -Budget 70

            # Assert
            $record = Get-TestExecutionLockTableRecord -Table $script:Table
            (@($record.Keys) -join ',') | Should -BeExactly 'pid,processStartUtc,suite,commandLine,worktreeRoot,acquiredAtUtc,policyVersion,outputKey,cpuPercent,budgetPercent,firstSeenUtc'
            $record['pid'] | Should -Be 101
            $record['suite'] | Should -BeExactly 'pester'
            ($record['commandLine'] -join ' ') | Should -BeExactly 'pwsh first'
            $record['worktreeRoot'] | Should -BeExactly '/repo/first'
            $record['outputKey'] | Should -BeExactly 'key-first'
            $record['cpuPercent'] | Should -Be 55
            $record['budgetPercent'] | Should -Be 70
            Get-CaseTick $record['firstSeenUtc'] | Should -Be $script:Start.Ticks
        }

        It 'ADM-TICKET-FIELDS: the ticket holds the run fields and lastSeenUtc' {
            # Arrange
            $null = Invoke-CaseAttempt -Table $script:Table -Owner 'first'

            # Act
            $null = Invoke-CaseAttempt -Table $script:Table -Owner 'second' -Cost 55 -Budget 70

            # Assert
            $ticket = Get-TestExecutionLockTableRecord -Table $script:Table -Kind 'wait'
            (@($ticket.Keys) -join ',') | Should -BeExactly 'pid,processStartUtc,suite,commandLine,worktreeRoot,acquiredAtUtc,policyVersion,outputKey,cpuPercent,budgetPercent,firstSeenUtc,lastSeenUtc'
            $ticket['outputKey'] | Should -BeExactly 'key-second'
            $ticket['cpuPercent'] | Should -Be 55
            $ticket['budgetPercent'] | Should -Be 70
        }

        It '<Id>: a retry gives the ticket field <Field> the time <Minute> minutes after the start' -ForEach @(
            @{ Id = 'ADM-TICKET-KEEPS-FIRST-SEEN'; Field = 'firstSeenUtc'; Minute = 0 }
            @{ Id = 'ADM-TICKET-UPDATES-LAST-SEEN'; Field = 'lastSeenUtc'; Minute = 3 }
        ) {
            # Arrange
            $null = Invoke-CaseAttempt -Table $script:Table -Owner 'first'
            $null = Invoke-CaseAttempt -Table $script:Table -Owner 'second'
            $script:Now = $script:Start.AddMinutes(3)

            # Act: the retry is a new launcher, so its own first attempt is later.
            $null = Invoke-CaseAttempt -Table $script:Table -Owner 'second'

            # Assert
            $ticket = Get-TestExecutionLockTableRecord -Table $script:Table -Kind 'wait'
            Get-CaseTick $ticket[$Field] | Should -Be $script:Start.AddMinutes($Minute).Ticks
        }

        It 'ADM-RUN-KEEPS-TICKET-FIRST-SEEN: a run admitted after waiting records the first time of its ticket' {
            # Arrange
            $first = Invoke-CaseAttempt -Table $script:Table -Owner 'first'
            $null = Invoke-CaseAttempt -Table $script:Table -Owner 'second'
            Complete-CaseRun -Table $script:Table -Attempt $first
            $script:Now = $script:Start.AddMinutes(3)

            # Act
            $attempt = Invoke-CaseAttempt -Table $script:Table -Owner 'second'

            # Assert
            $attempt.Result | Should -BeExactly 'Free'
            Get-CaseTick (Get-TestExecutionLockTableRecord -Table $script:Table)['firstSeenUtc'] | Should -Be $script:Start.Ticks
        }

        It 'ADM-NO-TICKET-USES-FIRST-ATTEMPT: without a ticket the time of the first attempt is recorded' {
            # Arrange
            $script:Now = $script:Start.AddMinutes(2)

            # Act
            $null = Invoke-CaseAttempt -Table $script:Table -FirstAttempt $script:Start

            # Assert
            Get-CaseTick (Get-TestExecutionLockTableRecord -Table $script:Table)['firstSeenUtc'] | Should -Be $script:Start.Ticks
        }

        It 'ADM-EXPIRED-OWN-TICKET-USES-FIRST-ATTEMPT: an expired own ticket gives no place' {
            # Arrange
            Add-CaseFile -Table $script:Table -Name 'wait.first.json' -Text (Get-CaseText)
            $script:Now = $script:Start.AddMinutes(31)

            # Act
            $null = Invoke-CaseAttempt -Table $script:Table

            # Assert
            Get-CaseTick (Get-TestExecutionLockTableRecord -Table $script:Table)['firstSeenUtc'] | Should -Be $script:Now.Ticks
        }
    }

    Context 'atomic admission' {
        It 'ADM-RACE-ONE-ADMITTED: a second launcher inside and after the gate of the first never exceeds the budget with it' {
            # Arrange
            $script:Inside = $null
            $script:After = $null
            $script:Table.After['list run'] = { $script:Inside = Invoke-CaseAttempt -Table $script:Table -Owner 'second' }
            $script:Table.After['close admission.lock'] = { $script:After = Invoke-CaseAttempt -Table $script:Table -Owner 'second' }

            # Act
            $first = Invoke-CaseAttempt -Table $script:Table -Owner 'first'

            # Assert
            $first.Result | Should -BeExactly 'Free'
            $script:Inside.Reason | Should -BeExactly 'Gate'
            $script:After.Reason | Should -BeExactly 'Budget'
            @(Get-TestExecutionLockTableRecord -Table $script:Table).Count | Should -Be 1
        }
    }

    Context 'seams and search scope' {
        It 'ADM-SEAM-COMPLETE: the test table replaces every default operation' {
            # Act
            $default = Get-TestExecutionStateFileSeam
            $injected = Get-TestExecutionLockTableSeam -Table $script:Table

            # Assert
            (@($default.Keys) | Sort-Object) -join ',' | Should -BeExactly 'DeleteFile,ListFile,OpenStream,ReadText,WriteText'
            (@($injected.Keys) | Sort-Object) -join ',' | Should -BeExactly ((@($default.Keys) | Sort-Object) -join ',')
        }

        It 'ADM-UNSEAMED-CALL-FAILS: a table without <Name> stops the attempt before any file is touched' -ForEach @(
            'OpenStream', 'ListFile', 'ReadText', 'WriteText', 'DeleteFile' | ForEach-Object { @{ Name = $_ } }
        ) {
            # Arrange
            $seam = Get-TestExecutionLockTableSeam -Table $script:Table
            $seam.Remove($Name)

            # Act / Assert
            { Invoke-CaseAttempt -Table $script:Table -Seam $seam } | Should -Throw "*'$Name'*missing*"
            $script:Table.Event.Count | Should -Be 0
        }

        It 'ADM-LIST-TOP-LEVEL-FULL-PATH: the default list returns full paths and does not search subfolders' {
            # Arrange: PoshQC.psd1 is in the folder and pssa.settings.psd1 is in its settings subfolder.
            $directory = Join-Path $script:RepoRoot 'scripts/powershell/PoshQC'

            # Act
            $found = @(& (Get-TestExecutionStateFileSeam)['ListFile'] $directory '*.psd1')

            # Assert
            $found | Should -Be @(Join-Path $directory 'PoshQC.psd1')
        }

        It 'ADM-LIST-MISSING-DIRECTORY: the default list of a missing directory is empty' {
            @(& (Get-TestExecutionStateFileSeam)['ListFile'] (Join-Path $script:RepoRoot 'no-such-folder') '*').Count | Should -Be 0
        }

        It 'ADM-READ-DEFAULT: the default read returns the text of a file and $null for a missing one' {
            # Arrange
            $path = Join-Path $script:RepoRoot 'config/test-execution-policy.json'
            $read = (Get-TestExecutionStateFileSeam)['ReadText']

            # Act / Assert
            & $read $path | Should -BeExactly ([System.IO.File]::ReadAllText($path))
            & $read "$path.missing" | Should -BeNullOrEmpty
        }
    }

    Context 'failure cases' {
        It 'FAIL-KILL-RUNNING: the cost of a killed launcher is free at the next attempt' {
            # Arrange
            $null = Invoke-CaseAttempt -Table $script:Table -Owner 'first'
            Invoke-TestExecutionLockTableKill -Table $script:Table -Owner 'first'

            # Act
            $attempt = Invoke-CaseAttempt -Table $script:Table -Owner 'second'

            # Assert
            $attempt.Result | Should -BeExactly 'Free'
            @(Get-TestExecutionLockTableRecord -Table $script:Table).Count | Should -Be 1
        }

        It 'FAIL-KILL-IN-GATE-PARTIAL-RECORD: a kill inside the gate leaves an unowned partial record that is deleted' {
            # Arrange: the first launcher is killed directly after it created its record.
            $script:Table.After['open run'] = { Invoke-TestExecutionLockTableKill -Table $script:Table -Owner 'first'; throw 'killed' }
            { Invoke-CaseAttempt -Table $script:Table -Owner 'first' } | Should -Throw '*killed*'
            @($script:Table.File.Keys | Where-Object { (& $script:Table.Name $_) -eq 'run' }).Count | Should -Be 1
            $script:Table.Handle.Count | Should -Be 0

            # Act
            $attempt = Invoke-CaseAttempt -Table $script:Table -Owner 'second'

            # Assert
            $attempt.Result | Should -BeExactly 'Free'
            (Get-TestExecutionLockTableRecord -Table $script:Table)['worktreeRoot'] | Should -BeExactly '/repo/second'
        }

        It 'FAIL-LIVE-UNREADABLE: a held record that cannot be read makes the run wait' {
            # Arrange
            $null = Invoke-CaseAttempt -Table $script:Table -Owner 'first' -Cost 1
            $script:Table.Fail['read run'] = [System.IO.IOException]::new('unreadable')

            # Act / Assert
            (Invoke-CaseAttempt -Table $script:Table -Owner 'second' -Cost 1).Reason | Should -BeExactly 'UnreadableRecord'
        }

        It 'FAIL-LIVE-INVALID: a held record with <Case> makes the run wait' -ForEach @(
            @{ Case = 'no outputKey'; Field = @{ outputKey = $null } }
            @{ Case = 'a blank outputKey'; Field = @{ outputKey = ' ' } }
            @{ Case = 'no cpuPercent'; Field = @{ cpuPercent = $null } }
            @{ Case = 'cpuPercent 0'; Field = @{ cpuPercent = 0 } }
            @{ Case = 'cpuPercent 101'; Field = @{ cpuPercent = 101 } }
            @{ Case = 'no budgetPercent'; Field = @{ budgetPercent = $null } }
            @{ Case = 'a text budgetPercent'; Field = @{ budgetPercent = '80' } }
            @{ Case = 'no firstSeenUtc'; Field = @{ firstSeenUtc = $null } }
            @{ Case = 'an invalid firstSeenUtc'; Field = @{ firstSeenUtc = 'today-ish' } }
            @{ Case = 'no pid'; Field = @{ pid = $null } }
        ) {
            # Arrange
            Add-CaseFile -Table $script:Table -Name 'run.live.json' -Text (Get-CaseText -Field $Field)
            $null = & $script:Table.Open $script:Table 'other' "$script:Locks/run.live.json" 'Open' 'Read'

            # Act / Assert
            (Invoke-CaseAttempt -Table $script:Table -Cost 1).Reason | Should -BeExactly 'UnreadableRecord'
        }

        It 'FAIL-LIVE-INVALID: the same held record with valid fields admits' {
            # Arrange
            Add-CaseFile -Table $script:Table -Name 'run.live.json' -Text (Get-CaseText)
            $null = & $script:Table.Open $script:Table 'other' "$script:Locks/run.live.json" 'Open' 'Read'

            # Act / Assert
            (Invoke-CaseAttempt -Table $script:Table -Cost 1).Result | Should -BeExactly 'Free'
        }

        It 'FAIL-RECORD-VANISHED: a record released between listing and probing makes one attempt wait' {
            # Arrange
            $first = Invoke-CaseAttempt -Table $script:Table -Owner 'first' -Cost 1
            $script:Table.After['list run'] = { Complete-CaseRun -Table $script:Table -Attempt $first }

            # Act
            $attempt = Invoke-CaseAttempt -Table $script:Table -Owner 'second' -Cost 1
            $next = Invoke-CaseAttempt -Table $script:Table -Owner 'second' -Cost 1

            # Assert
            $attempt.Reason | Should -BeExactly 'UnreadableRecord'
            $next.Result | Should -BeExactly 'Free'
        }

        It 'FAIL-TICKET-UNREADABLE-DELETED: a ticket with <Case> is deleted and restricts nothing' -ForEach @(
            @{ Case = 'partial text'; Text = '{"pid":1,' }
            @{ Case = 'no lastSeenUtc'; Text = '{"pid":1,"outputKey":"k","cpuPercent":100,"budgetPercent":80,"firstSeenUtc":"2026-12-31T11:00:00Z"}' }
        ) {
            # Arrange
            Add-CaseFile -Table $script:Table -Name 'wait.bad.json' -Text $Text

            # Act
            $attempt = Invoke-CaseAttempt -Table $script:Table

            # Assert
            $attempt.Result | Should -BeExactly 'Free'
            $script:Table.File.Contains("$script:Locks/wait.bad.json") | Should -BeFalse
        }

        It 'FAIL-UNAUTHORIZED-PROBE-ALIVE: an access-denied record probe counts as alive for the attempt' {
            # Arrange: a dead record that is pending deletion.
            Add-CaseFile -Table $script:Table -Name 'run.pending.json' -Text (Get-CaseText)
            $script:Table.Fail['open run'] = [System.UnauthorizedAccessException]::new('pending delete')
            $script:Table.Fail['read run'] = [System.UnauthorizedAccessException]::new('pending delete')

            # Act
            $attempt = Invoke-CaseAttempt -Table $script:Table -Cost 1

            # Assert
            $attempt.Reason | Should -BeExactly 'UnreadableRecord'
            $script:Table.File.Contains("$script:Locks/run.pending.json") | Should -BeTrue
        }

        It 'FAIL-OTHER-ERROR-RETHROWN: a <Type> from <Event> is rethrown and every handle is released' -ForEach @(
            @{ Event = 'open admission.lock'; Type = 'access error'; Failure = [System.UnauthorizedAccessException]::new('denied') }
            @{ Event = 'open test-suite.lock'; Type = 'access error'; Failure = [System.UnauthorizedAccessException]::new('denied') }
            @{ Event = 'open run'; Type = 'state error'; Failure = [System.InvalidOperationException]::new('denied') }
            @{ Event = 'read wait'; Type = 'state error'; Failure = [System.InvalidOperationException]::new('denied') }
            @{ Event = 'delete wait'; Type = 'state error'; Failure = [System.InvalidOperationException]::new('denied') }
        ) {
            # Arrange: an expired ticket is read and deleted; without a run record, 'open run' is the creation of the own record.
            Add-CaseFile -Table $script:Table -Name 'wait.old.json' -Text (Get-CaseText)
            $script:Now = $script:Start.AddMinutes(31)
            $script:Table.Fail[$Event] = $Failure

            # Act / Assert
            { Invoke-CaseAttempt -Table $script:Table } | Should -Throw '*denied*'
            $script:Table.Handle.Count | Should -Be 0
        }

        It 'FAIL-OTHER-ERROR-RETHROWN: an unexpected record-probe error is rethrown and every handle is released' {
            # Arrange
            Add-CaseFile -Table $script:Table -Name 'run.dead.json' -Text (Get-CaseText)
            $script:Table.Fail['open run'] = [System.InvalidOperationException]::new('denied')

            # Act / Assert
            { Invoke-CaseAttempt -Table $script:Table } | Should -Throw '*denied*'
            $script:Table.Handle.Count | Should -Be 0
        }

        It 'FAIL-OTHER-ERROR-RETHROWN: an unexpected record-read error is rethrown and every own handle is released' {
            # Arrange
            $null = Invoke-CaseAttempt -Table $script:Table -Owner 'first'
            $script:Table.Fail['read run'] = [System.InvalidOperationException]::new('denied')

            # Act / Assert
            { Invoke-CaseAttempt -Table $script:Table -Owner 'second' } | Should -Throw '*denied*'
            @($script:Table.Handle.Values | Where-Object { $_.Owner -eq 'second' }).Count | Should -Be 0
        }
    }

    Context 'release' {
        It 'REL-ORDER: release closes the record, deletes it, and then closes the shared lock' {
            # Arrange
            $attempt = Invoke-CaseAttempt -Table $script:Table
            $script:Table.Event.Clear()

            # Act
            Complete-CaseRun -Table $script:Table -Attempt $attempt

            # Assert
            ($script:Table.Event -join ',') | Should -BeExactly 'close run,delete run,close test-suite.lock'
            $script:Table.Handle.Count | Should -Be 0
        }

        It 'REL-NO-GATE: release succeeds while another launcher holds the gate' {
            # Arrange
            $attempt = Invoke-CaseAttempt -Table $script:Table
            $null = & $script:Table.Open $script:Table 'other' "$script:Locks/admission.lock" 'OpenOrCreate' 'None'

            # Act
            Complete-CaseRun -Table $script:Table -Attempt $attempt

            # Assert
            @($script:Table.Handle.Values | ForEach-Object Owner) | Should -Be @('other')
            @(Get-TestExecutionLockTableRecord -Table $script:Table).Count | Should -Be 0
        }

        It 'REL-DELETE-FAILS-IGNORED: a record that cannot be deleted does not stop the release and is removed later' {
            # Arrange
            $attempt = Invoke-CaseAttempt -Table $script:Table
            $script:Table.Fail['delete run'] = [System.IO.IOException]::new('in use')

            # Act
            { Complete-CaseRun -Table $script:Table -Attempt $attempt } | Should -Not -Throw
            $released = $script:Table.Handle.Count
            $script:Table.Fail.Clear()
            $next = Invoke-CaseAttempt -Table $script:Table -Owner 'second'

            # Assert
            $released | Should -Be 0
            $next.Result | Should -BeExactly 'Free'
            @(Get-TestExecutionLockTableRecord -Table $script:Table).Count | Should -Be 1
        }
    }

    Context 'compatibility with older launchers and templates' {
        BeforeAll {
            function Open-CaseOldLock {
                # The exclusive open of an older launcher, a template, or the hook probe.
                param([hashtable] $Table, [string] $Owner = 'old', [string] $Directory = $script:Locks)
                $open = (Get-TestExecutionLockTableSeam -Table $Table -Owner $Owner).OpenStream
                return (Open-TestExecutionLock -Directory $Directory -OpenLockStream { param([string] $Path) & $open $Path 'OpenOrCreate' 'None' })
            }
        }

        It 'COMPAT-OLD-THEN-NEW: a new run waits while an old one holds the default directory, then starts' {
            # Arrange
            $script:Locks = Get-TestExecutionCurrentLockDirectory
            try {
                $old = Open-CaseOldLock -Table $script:Table -Directory (Get-TestExecutionCurrentLockDirectory)

                # Act
                $during = Invoke-CaseAttempt -Table $script:Table -Cost 1
                $old.Stream.Dispose()
                $after = Invoke-CaseAttempt -Table $script:Table -Cost 1

                # Assert
                $old.Result | Should -BeExactly 'Free'
                $during.Result | Should -BeExactly 'Busy'
                $after.Result | Should -BeExactly 'Free'
            } finally {
                $script:Locks = '/locks'
            }
        }

        It 'COMPAT-NEW-THEN-OLD: an old run waits while a new one holds the default directory, then starts' {
            # Arrange
            $script:Locks = Get-TestExecutionCurrentLockDirectory
            try {
                $new = Invoke-CaseAttempt -Table $script:Table -Cost 1

                # Act
                $during = Open-CaseOldLock -Table $script:Table -Directory (Get-TestExecutionCurrentLockDirectory)
                Complete-CaseRun -Table $script:Table -Attempt $new
                $after = Open-CaseOldLock -Table $script:Table -Directory (Get-TestExecutionCurrentLockDirectory)

                # Assert
                $during.Result | Should -BeExactly 'Busy'
                $after.Result | Should -BeExactly 'Free'
            } finally {
                $script:Locks = '/locks'
            }
        }

        It 'COMPAT-XDG-VALUES-SHARE-STATE: a run with another XDG_STATE_HOME sees the record of the first' {
            # Arrange
            $previous = $env:XDG_STATE_HOME
            try {
                $env:XDG_STATE_HOME = '/state/one'
                $script:Locks = Get-TestExecutionCurrentLockDirectory
                $first = Invoke-CaseAttempt -Table $script:Table -Owner 'first'

                # Act
                $env:XDG_STATE_HOME = '/state/two'
                $script:Locks = Get-TestExecutionCurrentLockDirectory
                $second = Invoke-CaseAttempt -Table $script:Table -Owner 'second'
            } finally {
                $env:XDG_STATE_HOME = $previous
                $script:Locks = '/locks'
            }

            # Assert
            $first.Result | Should -BeExactly 'Free'
            $second.Reason | Should -BeExactly 'Budget'
        }

        It 'COMPAT-HOOK-PROBE: the exclusive probe is Busy with a run and Free with only a ticket' {
            # Arrange
            $first = Invoke-CaseAttempt -Table $script:Table -Owner 'first'
            $null = Invoke-CaseAttempt -Table $script:Table -Owner 'second'

            # Act
            $withRun = Open-CaseOldLock -Table $script:Table -Owner 'hook'
            Complete-CaseRun -Table $script:Table -Attempt $first
            $withTicket = Open-CaseOldLock -Table $script:Table -Owner 'hook'

            # Assert
            $withRun.Result | Should -BeExactly 'Busy'
            $withTicket.Result | Should -BeExactly 'Free'
            @(Get-TestExecutionLockTableRecord -Table $script:Table -Kind 'wait').Count | Should -Be 1
        }

        It 'COMPAT-DEFAULT-EXCLUSIVE: the default open of Open-TestExecutionLock shares with nobody' {
            # Act
            $parameter = (Get-Command Open-TestExecutionLock).ScriptBlock.Ast.Body.ParamBlock.Parameters | Where-Object { $_.Name.VariablePath.UserPath -eq 'OpenLockStream' }

            # Assert
            $parameter.DefaultValue.Extent.Text | Should -BeLike '*FileShare]::None)*'
            $parameter.DefaultValue.Extent.Text | Should -Not -BeLike '*ReadWrite, *Share*ReadWrite*'
        }

        It 'COMPAT-SIGNATURES: <Name> keeps the parameters <Parameter>' -ForEach @(
            @{ Name = 'Get-TestExecutionPolicy'; Parameter = 'ReadText,PesterSuiteScript' }
            @{ Name = 'Get-TestExecutionExcludedLane'; Parameter = 'Policy' }
            @{ Name = 'Get-TestExecutionCurrentLockDirectory'; Parameter = '' }
            @{ Name = 'Get-TestExecutionLockDirectory'; Parameter = 'IsWindowsPlatform,LocalApplicationData,XdgStateHome,HomeDirectory' }
            @{ Name = 'Invoke-TestExecutionLockWait'; Parameter = 'Probe,ReadHolder,GetProcessStartUtc,Clock,Sleep,Enabled,WaitMilliseconds,PollMilliseconds,CurrentProcessId' }
            @{ Name = 'Open-TestExecutionLock'; Parameter = 'Directory,OpenLockStream' }
            @{ Name = 'Read-TestExecutionHolderText'; Parameter = 'Directory,ReadHolderText' }
            @{ Name = 'Get-TestExecutionProcessStartTime'; Parameter = 'ProcessId,GetProcessStartUtc' }
            @{ Name = 'Get-TestExecutionQueueTimeoutMessage'; Parameter = 'HolderDescription,WaitedMilliseconds' }
            @{ Name = 'New-TestExecutionHolderRecord'; Parameter = 'ProcessId,ProcessStartUtc,Suite,CommandLine,WorktreeRoot,AcquiredAtUtc,PolicyVersion' }
            @{ Name = 'Write-TestExecutionHolderRecord'; Parameter = 'Directory,Text,WriteHolderText' }
            @{ Name = 'Remove-TestExecutionHolderRecord'; Parameter = 'Directory,RemoveHolderFile' }
            @{ Name = 'ConvertFrom-TestExecutionHolderText'; Parameter = 'Text' }
            @{ Name = 'Get-TestExecutionLockHolderDescription'; Parameter = 'HolderRecord,ProcessStartUtc,CurrentProcessId' }
        ) {
            # Arrange
            $parameters = @((Get-Command $Name).ScriptBlock.Ast.Body.ParamBlock.Parameters)
            $names = @($parameters | ForEach-Object { $_.Name.VariablePath.UserPath })
            $expected = @($Parameter -split ',' | Where-Object { $_ })

            # Act: a parameter added since must be optional and have a default value.
            $added = @($parameters | Where-Object { $expected -cnotcontains $_.Name.VariablePath.UserPath })

            # Assert
            foreach ($parameterName in $expected) { $names | Should -Contain $parameterName }
            foreach ($item in $added) { $item.DefaultValue | Should -Not -BeNullOrEmpty -Because "$($item.Name) was added to $Name" }
        }
    }

    Context 'holder text' {
        BeforeAll {
            function Read-CaseHolder {
                param([hashtable] $Table)
                $seam = Get-TestExecutionLockTableSeam -Table $Table
                return (Read-TestExecutionHolderText -Directory $script:Locks -ReadHolderText $seam.ReadText -ListRunRecord { param([string] $LockDirectory) & $seam.ListFile $LockDirectory 'run.*.json' })
            }
        }

        It 'HOLD-FILE-FIRST: the holder file of an old launcher is preferred to a run record' {
            # Arrange
            Add-CaseFile -Table $script:Table -Name 'run.a.json' -Text (Get-CaseText -Suite 'jest')
            Add-CaseFile -Table $script:Table -Name 'test-suite.holder.json' -Text (Get-CaseText -Suite 'bats')

            # Act / Assert
            (Read-CaseHolder -Table $script:Table | ConvertFrom-Json).suite | Should -BeExactly 'bats'
        }

        It 'HOLD-RUN-RECORD-FALLBACK: a held run record names its suite when no holder file exists' {
            # Arrange
            $null = Invoke-CaseAttempt -Table $script:Table

            # Act
            $holder = ConvertFrom-TestExecutionHolderText -Text (Read-CaseHolder -Table $script:Table)

            # Assert
            Get-TestExecutionLockHolderDescription -HolderRecord $holder -ProcessStartUtc $script:Start | Should -BeExactly 'suite pester (pid 101, worktree /repo/first)'
        }

        It 'HOLD-SKIPS-UNREADABLE: a record that is <Case> is skipped for the next readable one' -ForEach @(
            @{ Case = 'partial'; Text = '{"pid":'; Lock = $false }
            @{ Case = 'locked'; Text = '{"pid":1,"suite":"locked"}'; Lock = $true }
        ) {
            # Arrange
            Add-CaseFile -Table $script:Table -Name 'run.a.json' -Text $Text
            Add-CaseFile -Table $script:Table -Name 'run.b.json' -Text (Get-CaseText -Suite 'jest')
            if ($Lock) { $null = & $script:Table.Open $script:Table 'other' "$script:Locks/run.a.json" 'Open' 'None' }

            # Act / Assert
            (Read-CaseHolder -Table $script:Table | ConvertFrom-Json).suite | Should -BeExactly 'jest'
        }

        It 'HOLD-MISSING-DIRECTORY: a missing directory yields no text through the default operations' {
            Read-TestExecutionHolderText -Directory (Join-Path $script:RepoRoot 'no-such-folder') | Should -BeNullOrEmpty
        }
    }
}
