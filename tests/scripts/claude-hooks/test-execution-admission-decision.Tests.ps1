#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Tests for the ticket times and the admission decision of the lock decision helper (issue #1339).

.DESCRIPTION
    Every case runs against both byte-identical copies under .claude/hooks and .codex/hooks. The functions
    are pure and receive every time as a value: no case touches a file, starts a process, or waits.
#>

BeforeDiscovery {
    $script:DecisionCopies = @(
        @{ Copy = '.claude/hooks/test-execution-lock-decision.ps1' }
        @{ Copy = '.codex/hooks/test-execution-lock-decision.ps1' }
    )
}

Describe 'test-execution admission decision <Copy> (issue #1339)' -ForEach $script:DecisionCopies {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        . (Join-Path $script:RepoRoot $Copy)
        $script:Now = [datetime]::new(2026, 12, 31, 12, 0, 0, [System.DateTimeKind]::Utc)

        function Get-CaseEntry {
            # One run, running record, or ticket. Ages are minutes before now; a ticket was last seen LastSeen seconds ago.
            param([string] $Key = 'new', [int] $Cost = 10, [int] $Budget = 80, [double] $Age = 0, [string] $Hash = 'm', [double] $LastSeen = 0, [bool] $Readable = $true)
            return [pscustomobject]@{ Readable = $Readable; OutputKey = $Key; CpuPercent = $Cost; BudgetPercent = $Budget; FirstSeenUtc = $script:Now.AddMinutes(-$Age); LastSeenUtc = $script:Now.AddSeconds(-$LastSeen); Hash = $Hash }
        }

        function Get-CaseDecision {
            # Decision and reason as one text, for example 'Wait Budget' or 'Admit '.
            param($Run = (Get-CaseEntry), [object[]] $Running = @(), [object[]] $Ticket = @())
            $result = Get-TestExecutionAdmissionDecision -Run $Run -RunningSuite $Running -Ticket $Ticket -NowUtc $script:Now
            return "$($result.Decision) $($result.Reason)".Trim()
        }
    }

    Context 'running suites and budget' {
        It '<Id>: <Scenario>' -ForEach @(
            @{ Id = 'DEC-SAME-KEY-WAITS'; Scenario = 'a running suite with the same key waits'; Run = @{ Key = 'k' }; Running = @(@{ Key = 'k' }); Expected = 'Wait OutputKey' }
            @{ Id = 'DEC-UNREADABLE-WAITS'; Scenario = 'an unreadable live record waits'; Run = @{ Cost = 1 }; Running = @(@{ Readable = $false; Key = 'x'; Cost = 1 }); Expected = 'Wait UnreadableRecord' }
            @{ Id = 'DEC-SAME-KEY-BEFORE-BUDGET'; Scenario = 'the key is reported when the budget is exceeded too'; Run = @{ Key = 'k'; Cost = 90 }; Running = @(@{ Key = 'k'; Cost = 90 }); Expected = 'Wait OutputKey' }
            @{ Id = 'DEC-EMPTY-ADMITS-OVER-BUDGET'; Scenario = 'an empty machine admits a run above the budget'; Run = @{ Cost = 100 }; Running = @(); Expected = 'Admit' }
            @{ Id = 'DEC-BELOW-BUDGET'; Scenario = 'a sum of 79 fits 80'; Run = @{ Cost = 19 }; Running = @(@{ Key = 'a'; Cost = 60 }); Expected = 'Admit' }
            @{ Id = 'DEC-EQUAL-BUDGET'; Scenario = 'a sum of 80 fits 80'; Run = @{ Cost = 20 }; Running = @(@{ Key = 'a'; Cost = 60 }); Expected = 'Admit' }
            @{ Id = 'DEC-ONE-ABOVE-BUDGET'; Scenario = 'a sum of 81 exceeds 80'; Run = @{ Cost = 21 }; Running = @(@{ Key = 'a'; Cost = 60 }); Expected = 'Wait Budget' }
            @{ Id = 'DEC-SUM-OF-SEVERAL'; Scenario = 'every running cost counts'; Run = @{ Cost = 21 }; Running = @(@{ Key = 'a'; Cost = 30 }, @{ Key = 'b'; Cost = 30 }); Expected = 'Wait Budget' }
            @{ Id = 'DEC-MIN-BUDGET-NEW'; Scenario = 'the smaller budget of the new run governs'; Run = @{ Cost = 20; Budget = 70 }; Running = @(@{ Key = 'a'; Cost = 60; Budget = 100 }); Expected = 'Wait Budget' }
            @{ Id = 'DEC-MIN-BUDGET-RUNNING'; Scenario = 'the smaller budget of a running suite governs'; Run = @{ Cost = 20; Budget = 100 }; Running = @(@{ Key = 'a'; Cost = 60; Budget = 70 }); Expected = 'Wait Budget' }
            @{ Id = 'DEC-BUDGET-ZERO-NEW-WAITS'; Scenario = 'a run with budget 0 waits for a running suite'; Run = @{ Cost = 1; Budget = 0 }; Running = @(@{ Key = 'a'; Cost = 1 }); Expected = 'Wait Budget' }
            @{ Id = 'DEC-BUDGET-ZERO-NEW-ALONE'; Scenario = 'a run with budget 0 starts alone'; Run = @{ Cost = 60; Budget = 0 }; Running = @(); Expected = 'Admit' }
            @{ Id = 'DEC-BUDGET-ZERO-RUNNING-STAYS-ALONE'; Scenario = 'a suite that started with budget 0 stays alone'; Run = @{ Cost = 1; Budget = 100 }; Running = @(@{ Key = 'a'; Cost = 1; Budget = 0 }); Expected = 'Wait Budget' }
        ) {
            # Arrange
            $runEntry = Get-CaseEntry @Run
            $runningEntries = @($Running | ForEach-Object { $values = $_; Get-CaseEntry @values })

            # Act / Assert
            Get-CaseDecision -Run $runEntry -Running $runningEntries | Should -BeExactly $Expected
        }

        It 'DEC-EXHAUSTIVE: every combination of cost, budget, running suites, key, and ticket matches the reference' {
            # Arrange
            $costs = 1, 40, 80, 100
            $budgets = 0, 80, 100
            $running = [System.Collections.Generic.List[object]]::new()
            $running.Add(@())
            foreach ($cost in $costs) {
                foreach ($budget in $budgets) {
                    foreach ($key in 'new', 'a') { $running.Add(@(Get-CaseEntry -Key $key -Cost $cost -Budget $budget -Age 2)) }
                    foreach ($second in $costs) { $running.Add(@((Get-CaseEntry -Key 'a' -Cost $cost -Budget $budget -Age 2), (Get-CaseEntry -Key 'b' -Cost $second -Budget 80 -Age 20))) }
                }
            }
            $overdue = Get-CaseEntry -Key 't' -Cost 40 -Budget 80 -Age 10 -Hash 't'
            $failure = ''

            # Act: the reference states the rules as one admission condition instead of ordered exits.
            foreach ($cost in $costs) {
                foreach ($budget in $budgets) {
                    $run = Get-CaseEntry -Key 'new' -Cost $cost -Budget $budget
                    foreach ($suites in $running) {
                        foreach ($hasTicket in $false, $true) {
                            $smallest = (@($budget) + @($suites | ForEach-Object { $_.BudgetPercent }) | Measure-Object -Minimum).Minimum
                            $sum = $cost + ($suites | Measure-Object -Property CpuPercent -Sum).Sum
                            $free = @($suites | Where-Object { $_.OutputKey -eq 'new' }).Count -eq 0
                            $fits = $suites.Count -eq 0 -or $sum -le $smallest
                            # The ticket is 10 minutes old: only suites aged 2 minutes started after it.
                            $later = 40 + $cost + (@($suites | Where-Object { $_.FirstSeenUtc -gt $overdue.FirstSeenUtc }) | Measure-Object -Property CpuPercent -Sum).Sum
                            $leavesRoom = -not $hasTicket -or $later -le [math]::Min(80, $smallest)
                            $expected = if ($free -and $fits -and $leavesRoom) { 'Admit' } else { 'Wait' }
                            $ticket = @(if ($hasTicket) { $overdue })
                            $actual = (Get-TestExecutionAdmissionDecision -Run $run -RunningSuite $suites -Ticket $ticket -NowUtc $script:Now).Decision
                            if ($actual -ne $expected -and -not $failure) { $failure = "cost $cost, budget $budget, running [$(@($suites | ForEach-Object { "$($_.OutputKey) $($_.CpuPercent)/$($_.BudgetPercent)" }) -join '; ')], ticket ${hasTicket}: expected $expected, got $actual" }
                        }
                    }
                }
            }

            # Assert
            $failure | Should -BeNullOrEmpty
        }
    }

    Context 'ticket times' {
        It '<Id>: first seen <First> s and last seen <Last> s ago gives <Flag> <Expected>' -ForEach @(
            @{ Id = 'TIME-OVERDUE'; First = 299.999; Last = 0; Flag = 'Overdue'; Expected = $false }
            @{ Id = 'TIME-OVERDUE'; First = 300; Last = 0; Flag = 'Overdue'; Expected = $true }
            @{ Id = 'TIME-RESERVED'; First = 400; Last = 60; Flag = 'Reserved'; Expected = $true }
            @{ Id = 'TIME-RESERVED'; First = 400; Last = 60.001; Flag = 'Reserved'; Expected = $false }
            @{ Id = 'TIME-EXPIRED'; First = 4000; Last = 1799.999; Flag = 'Expired'; Expected = $false }
            @{ Id = 'TIME-EXPIRED'; First = 4000; Last = 1800; Flag = 'Expired'; Expected = $true }
            @{ Id = 'TIME-FUTURE-FIRST-SEEN'; First = -0.001; Last = 0; Flag = 'Expired'; Expected = $true }
            @{ Id = 'TIME-FUTURE-LAST-SEEN'; First = 400; Last = -0.001; Flag = 'Expired'; Expected = $true }
        ) {
            # Act
            $state = Get-TestExecutionTicketState -FirstSeenUtc $script:Now.AddMilliseconds(-1000 * $First) -LastSeenUtc $script:Now.AddMilliseconds(-1000 * $Last) -NowUtc $script:Now

            # Assert
            $state.$Flag | Should -Be $Expected
        }
    }

    Context 'reservation of an overdue ticket' {
        # The default ticket: key t, cost 55, budget 80, waiting 10 minutes, last seen now, hash t.
        It '<Id>: <Scenario>' -ForEach @(
            @{ Id = 'RSV-NOT-OVERDUE-FREE'; Scenario = 'a ticket below 5 minutes restricts nothing'; Ticket = @{ Age = 4.99 }; Run = @{ Cost = 60 }; Running = @(); Expected = 'Admit' }
            @{ Id = 'RSV-INACTIVE-FREE'; Scenario = 'a ticket not seen for 61 seconds restricts nothing'; Ticket = @{ LastSeen = 61 }; Run = @{ Cost = 60 }; Running = @(); Expected = 'Admit' }
            @{ Id = 'RSV-SAME-KEY-WAITS'; Scenario = 'a later run with the ticket key waits although it fits'; Ticket = @{}; Run = @{ Key = 't'; Cost = 1 }; Running = @(); Expected = 'Wait Reservation' }
            @{ Id = 'RSV-FITS-ADMITS'; Scenario = '55 and 24 leave room in 80'; Ticket = @{}; Run = @{ Cost = 24 }; Running = @(); Expected = 'Admit' }
            @{ Id = 'RSV-EQUAL-ADMITS'; Scenario = '55 and 25 equal 80'; Ticket = @{}; Run = @{ Cost = 25 }; Running = @(); Expected = 'Admit' }
            @{ Id = 'RSV-DELAYS-WAITS'; Scenario = '55 and 26 exceed 80'; Ticket = @{}; Run = @{ Cost = 26 }; Running = @(@{ Key = 'a'; Cost = 10; Age = 20 }); Expected = 'Wait Reservation' }
            @{ Id = 'RSV-LATER-RUNNING-COUNTED'; Scenario = 'a running suite younger than the ticket counts'; Ticket = @{}; Run = @{ Cost = 20 }; Running = @(@{ Key = 'a'; Cost = 10; Age = 9 }); Expected = 'Wait Reservation' }
            @{ Id = 'RSV-SAME-TIME-RUNNING-NOT-COUNTED'; Scenario = 'a running suite with an equal first time is not later'; Ticket = @{}; Run = @{ Cost = 20 }; Running = @(@{ Key = 'a'; Cost = 10; Age = 10 }); Expected = 'Admit' }
            @{ Id = 'RSV-EARLIER-RUNNING-NOT-COUNTED'; Scenario = 'a running suite older than the ticket does not count'; Ticket = @{}; Run = @{ Cost = 20 }; Running = @(@{ Key = 'a'; Cost = 10; Age = 11 }); Expected = 'Admit' }
            @{ Id = 'RSV-TICKET-BUDGET-IN-MINIMUM'; Scenario = 'the smaller budget of the ticket governs'; Ticket = @{ Budget = 60 }; Run = @{ Cost = 10 }; Running = @(); Expected = 'Wait Reservation' }
            @{ Id = 'RSV-EMPTY-MACHINE-WAITS'; Scenario = 'the reservation applies when nothing runs'; Ticket = @{}; Run = @{ Cost = 60 }; Running = @(); Expected = 'Wait Reservation' }
            @{ Id = 'RSV-TICKET-OVER-BUDGET-BLOCKS-ALL'; Scenario = 'a ticket above the budget lets no later run start'; Ticket = @{ Cost = 100 }; Run = @{ Cost = 1 }; Running = @(); Expected = 'Wait Reservation' }
            @{ Id = 'RSV-EARLIER-RUN-UNRESTRICTED'; Scenario = 'a run older than the ticket is not restricted'; Ticket = @{}; Run = @{ Cost = 60; Age = 11 }; Running = @(); Expected = 'Admit' }
            @{ Id = 'RSV-TIE-BY-HASH'; Scenario = 'with equal times the lower ticket hash is earlier'; Ticket = @{ Hash = 'a' }; Run = @{ Cost = 60; Age = 10; Hash = 'b' }; Running = @(); Expected = 'Wait Reservation' }
            @{ Id = 'RSV-TIE-BY-HASH'; Scenario = 'with equal times the higher ticket hash is later'; Ticket = @{ Hash = 'b' }; Run = @{ Cost = 60; Age = 10; Hash = 'a' }; Running = @(); Expected = 'Admit' }
            @{ Id = 'RSV-OWN-TICKET-IGNORED'; Scenario = 'the run does not wait for its own ticket'; Ticket = @{ Key = 'new'; Hash = 'm' }; Run = @{ Cost = 60; Hash = 'm' }; Running = @(); Expected = 'Admit' }
        ) {
            # Arrange
            $values = @{ Key = 't'; Cost = 55; Age = 10; Hash = 't' }
            foreach ($name in $Ticket.Keys) { $values[$name] = $Ticket[$name] }
            $runningEntries = @($Running | ForEach-Object { $suite = $_; Get-CaseEntry @suite })

            # Act / Assert
            Get-CaseDecision -Run (Get-CaseEntry @Run) -Running $runningEntries -Ticket @(Get-CaseEntry @values) | Should -BeExactly $Expected
        }

        It 'RSV-EVERY-TICKET-CHECKED: a run that leaves room for one ticket waits for another in either order' {
            # Arrange
            $small = Get-CaseEntry -Key 's' -Cost 10 -Age 12 -Hash 's'
            $large = Get-CaseEntry -Key 't' -Cost 70 -Age 10 -Hash 't'
            $run = Get-CaseEntry -Cost 20

            # Act / Assert
            Get-CaseDecision -Run $run -Ticket @($small) | Should -BeExactly 'Admit'
            Get-CaseDecision -Run $run -Ticket @($small, $large) | Should -BeExactly 'Wait Reservation'
            Get-CaseDecision -Run $run -Ticket @($large, $small) | Should -BeExactly 'Wait Reservation'
        }
    }
}
