#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the entry script Invoke-UxPenpotAdapter.ps1 over labeled synthetic fixtures (issue #1329).

.DESCRIPTION
    Input files and the journal exist only in the table $fixture, which every mock reads through a
    plain variable, because $script: inside a mock names the scope of the entry script. No case is
    a live Penpot result.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $script:Entry = Join-Path $script:RepoRoot '.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1'
    foreach ($name in 'UxEvidenceCapture', 'UxPenpotObservation', 'UxPenpotJournal') { Import-Module (Join-Path $script:RepoRoot ".claude/lib/ux-evidence/$name.psm1") -ErrorAction Stop }
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-workflow/UxCommon.psm1') -ErrorAction Stop
    . (Join-Path $PSScriptRoot 'UxPenpot.Fixtures.ps1')

    function Invoke-FixtureAdapter {
        # Run one action in this process with the default write; return its exit code and JSON object.
        param([string] $Action, [hashtable] $Override = @{}, [string[]] $Without = @())
        $arguments = @{ Action = $Action; WorkflowSlug = 'demo'; SessionId = 'A'; FileId = 'fixture-file-0001'; PageId = 'fixture-page-0001'; BoardId = 'fixture-board-0001'; Kind = 'create'; PayloadPath = 'payload.json' }
        foreach ($name in $Override.Keys) { $arguments[$name] = $Override[$name] }
        foreach ($name in $Without) { $arguments.Remove($name) }
        $text = & $script:Entry @arguments
        return [pscustomobject]@{ ExitCode = $global:LASTEXITCODE; Json = ConvertFrom-Json -InputObject ($text -join "`n") -AsHashtable }
    }

    function Add-FixtureObservation {
        # Store the connected fixture, or the fixture -Name, with replaced or removed fields as observation.json.
        param([hashtable] $Override, [string] $Name = 'connected', [AllowNull()] [string[]] $Without)
        $observation = Get-PenpotFixture $Name $Override
        foreach ($field in $Without) { $observation.Remove($field) }
        $script:Fixture.File['observation.json'] = [System.Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -InputObject $observation -Depth 8))
    }

    function Get-FixtureRecord {
        # Return the journal records as parsed JSON.
        return @($script:Fixture.Line | ForEach-Object { ConvertFrom-Json -InputObject $_ -AsHashtable })
    }
}

AfterAll {
    Remove-Module -Name UxPenpotJournal, UxPenpotObservation, UxEvidenceCapture, UxCommon -Force -ErrorAction SilentlyContinue
}

Describe 'Invoke-UxPenpotAdapter' {
    BeforeEach {
        $fixture = @{
            File = @{ 'payload.json' = [System.Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -InputObject $script:PenpotPayload -Depth 6)); 'board.svg' = [System.Text.Encoding]::UTF8.GetBytes($script:PenpotSvg) }
            Line = [System.Collections.Generic.List[string]]::new()
        }
        foreach ($file in 'connected', 'scope-mismatch', 'unknown-error', 'not-configured', 'configured-unauthenticated', 'interrupted-write-with-marker', 'digest-mismatch', 'tab-suspended', 'disconnected-no-session', 'unsupported-operation') {
            $fixture.File["$file.json"] = [System.IO.File]::ReadAllBytes((Join-Path $script:PenpotFolder "$file.json"))
        }
        $script:Fixture = $fixture
        $read = { $key = [System.IO.Path]::GetFileName($Path); if ($fixture.File.ContainsKey($key)) { return , $fixture.File[$key] } }
        Mock Read-UxEvidenceBytes $read
        Mock -ModuleName UxPenpotObservation Read-UxEvidenceBytes $read
        Mock -ModuleName UxPenpotJournal Read-UxPenpotJournalLine { return , $fixture.Line.ToArray() }
        Mock -ModuleName UxPenpotJournal Add-UxPenpotJournalLine { $fixture.Line.Add($Line); return $true }
    }

    AfterEach { $global:LASTEXITCODE = 0 }

    Context 'arguments' {
        It 'refuses an unknown action' {
            { Invoke-FixtureAdapter 'delete' } | Should -Throw '*Action*'
        }

        It 'requires -SessionId for <_>' -ForEach 'next', 'record', 'resume' {
            { Invoke-FixtureAdapter $_ @{ State = 'planned' } -Without 'SessionId' } | Should -Throw '-SessionId is required*'
            $script:Fixture.Line.Count | Should -Be 0
        }

        It 'refuses the input file <Name>' -ForEach @(
            @{ Name = 'that is absent'; Path = 'absent.json' }
            @{ Name = 'that is not JSON'; Path = 'board.svg' }
        ) {
            { Invoke-FixtureAdapter 'capability' @{ ObservationPath = $Path } } | Should -Throw "-ObservationPath '$Path' is absent or not a JSON object."
        }

        It 'requires a payload for a write' {
            { Invoke-FixtureAdapter 'next' -Without 'PayloadPath' } | Should -Throw '-PayloadPath is required*'
        }
    }

    Context 'dispatch' {
        It 'passes <Action> to <Command>' -ForEach @(
            @{ Action = 'capability'; Command = 'Get-UxPenpotCapability'; Result = [pscustomobject]@{ State = 'mocked'; Code = $null; Reason = $null; ErrorText = ''; Source = 'fixture' }; Field = 'state' }
            @{ Action = 'next'; Command = 'Get-UxPenpotNextAction'; Result = [pscustomobject]@{ Action = 'mocked'; Code = $null; Message = $null; OpId = $null; Marker = $null }; Field = 'next_action' }
            @{ Action = 'resume'; Command = 'Resolve-UxPenpotResume'; Result = [pscustomobject]@{ Action = 'mocked'; Code = $null; Message = $null; OpId = $null; Marker = $null; Record = $null }; Field = 'next_action' }
            @{ Action = 'live-status'; Command = 'Get-UxPenpotLiveCheckStatus'; Result = [pscustomobject]@{ Status = 'mocked'; MissingPrerequisite = $null }; Field = 'status' }
        ) {
            $value = $Result
            Mock $Command { $value }.GetNewClosure()
            $run = Invoke-FixtureAdapter $Action
            $run.Json[$Field] | Should -BeExactly 'mocked'
            $run.ExitCode | Should -Be 0
            $script:Fixture.Line.Count | Should -Be 0
        }

        It 'passes the kind, the payload, and the target of next on' {
            Mock Get-UxPenpotNextAction { $fixture.Call = $PesterBoundParameters; [pscustomobject]@{ Action = 'none'; Code = $null; Message = $null; OpId = $null; Marker = $null } }
            (Invoke-FixtureAdapter 'next').ExitCode | Should -Be 0
            $operation = $script:Fixture.Call.Operation
            "$($script:Fixture.Call.SessionId) $($operation.workflow_slug) $($operation.kind) $($operation.target.board_id) $($operation.payload.shapes[0].name)" | Should -BeExactly 'A demo create fixture-board-0001 fixture-shape'
        }
    }

    Context 'capability' {
        It 'reports <State> with exit <Exit> for <Name>' -ForEach @(
            @{ Name = 'connected'; State = 'connected'; Exit = 0 }
            @{ Name = 'configured-unauthenticated'; State = 'configured_unauthenticated'; Exit = 0 }
            @{ Name = 'not-configured'; State = 'not_configured'; Exit = 1 }
        ) {
            $run = Invoke-FixtureAdapter 'capability' @{ ObservationPath = "$Name.json" }
            $run.Json.state | Should -BeExactly $State
            $run.ExitCode | Should -Be $Exit
        }
    }

    Context 'verify-scope' {
        It 'records a matching scope once' {
            $run = Invoke-FixtureAdapter 'verify-scope' @{ ObservationPath = 'connected.json' } -Without 'SessionId'
            $run.ExitCode | Should -Be 0
            $run.Json.recorded | Should -BeTrue
            $records = @(Get-FixtureRecord)
            $records.Count | Should -Be 1
            "$($records[0].state) $($records[0].target.board_id) $($records[0].source)" | Should -BeExactly 'scope_verified fixture-board-0001 fixture'
            $records[0].session_id | Should -BeNullOrEmpty
        }

        It 'records nothing for a different file' {
            $run = Invoke-FixtureAdapter 'verify-scope' @{ ObservationPath = 'scope-mismatch.json' }
            $run.Json.code | Should -BeExactly 'PENPOT_SCOPE_MISMATCH'
            $run.ExitCode | Should -Not -Be 0
            $script:Fixture.Line.Count | Should -Be 0
        }
    }

    Context 'write' {
        BeforeEach {
            $null = Invoke-FixtureAdapter 'verify-scope' @{ ObservationPath = 'connected.json' }
        }

        It 'releases, records, and confirms one write' {
            $next = Invoke-FixtureAdapter 'next'
            "$($next.Json.next_action) $($next.Json.marker)" | Should -BeExactly "dispatch ux-op-id=$($script:PenpotOpId)"
            (Invoke-FixtureAdapter 'record' @{ State = 'dispatched' }).Json.recorded | Should -BeTrue
            (Invoke-FixtureAdapter 'record' @{ State = 'Confirmed'; ObservationPath = 'connected.json' }).Json.recorded | Should -BeTrue
            @(Get-FixtureRecord).state -join ' ' | Should -BeExactly 'scope_verified dispatched confirmed'
            @(Get-FixtureRecord).op_id[1] | Should -BeExactly $script:PenpotOpId
            $done = Invoke-FixtureAdapter 'next'
            $done.Json.next_action | Should -BeExactly 'none'
            $done.ExitCode | Should -Be 0
        }

        It 'exits with an error for a locked write' {
            $null = Invoke-FixtureAdapter 'record' @{ State = 'dispatched' }
            $run = Invoke-FixtureAdapter 'next' @{ SessionId = 'B' }
            $run.Json.code | Should -BeExactly 'PENPOT_WRITE_LOCKED'
            $run.ExitCode | Should -Not -Be 0
        }

        It 'refuses the state unknown' {
            { Invoke-FixtureAdapter 'record' @{ State = 'unknown' } } | Should -Throw '*State*'
        }

        It 'refuses a <_> record without a basis' -ForEach 'confirmed', 'Failed' {
            $null = Invoke-FixtureAdapter 'record' @{ State = 'dispatched' }
            { Invoke-FixtureAdapter 'record' @{ State = $_ } } | Should -Throw '*-ObservationPath or -OwnerDecision*'
            $script:Fixture.Line.Count | Should -Be 2
        }

        It 'does not confirm from a failed observation' {
            $null = Invoke-FixtureAdapter 'record' @{ State = 'dispatched' }
            $run = Invoke-FixtureAdapter 'record' @{ State = 'confirmed'; ObservationPath = 'unknown-error.json' }
            $run.Json.code | Should -BeExactly 'PENPOT_UNKNOWN_ERROR'
            $run.Json.message | Should -BeExactly 'fixture: unexpected plugin failure 17'
            $script:Fixture.Line.Count | Should -Be 2
        }

        It 'keeps the error text of a failed write and the text of an owner decision' {
            $null = Invoke-FixtureAdapter 'record' @{ State = 'dispatched' }
            $null = Invoke-FixtureAdapter 'record' @{ State = 'failed'; ObservationPath = 'unknown-error.json' }
            $null = Invoke-FixtureAdapter 'record' @{ State = 'dispatched' }
            $null = Invoke-FixtureAdapter 'record' @{ State = 'confirmed'; OwnerDecision = 'fixture: the shape is present' }
            $records = Get-FixtureRecord
            $records[2].detail.error_text | Should -BeExactly 'fixture: unexpected plugin failure 17'
            $records[4].detail.owner_decision | Should -BeExactly 'fixture: the shape is present'
        }

        It 'refuses a <State> record from the fixture <Name> with <Field> "<Value>" and keeps the write open' -ForEach @(
            @{ State = 'confirmed'; Name = 'connected'; Field = 'file_id'; Value = 'fixture-file-0002' }
            @{ State = 'confirmed'; Name = 'connected'; Field = 'board_id'; Value = 'fixture-board-0002' }
            @{ State = 'confirmed'; Name = 'connected'; Field = 'board_id'; Value = $null }
            @{ State = 'failed'; Name = 'unknown-error'; Field = 'file_id'; Value = 'fixture-file-0002' }
            @{ State = 'failed'; Name = 'unknown-error'; Field = 'page_id'; Value = 'fixture-page-0002' }
            @{ State = 'failed'; Name = 'unknown-error'; Field = 'board_id'; Value = 'fixture-board-0002' }
        ) {
            $null = Invoke-FixtureAdapter 'record' @{ State = 'dispatched' }
            Add-FixtureObservation @{ $Field = $Value } $Name
            $run = Invoke-FixtureAdapter 'record' @{ State = $State; ObservationPath = 'observation.json' }
            $run.Json.code | Should -BeExactly 'PENPOT_SCOPE_MISMATCH'
            $run.Json.message | Should -BeLike "*$Field*"
            $run.Json.recorded | Should -BeFalse
            $run.ExitCode | Should -Not -Be 0
            $script:Fixture.Line.Count | Should -Be 2
            (Invoke-FixtureAdapter 'next').Json.next_action | Should -BeExactly 'probe'
        }

        It 'records nothing for <Name> with an empty list as the board_id' -ForEach @(
            @{ Name = 'verify-scope'; Override = @{} }
            @{ Name = 'a confirmed record'; Action = 'record'; Override = @{ State = 'confirmed' } }
            @{ Name = 'export'; Override = @{ ExportPath = 'board.svg' } }
        ) {
            $null = Invoke-FixtureAdapter 'record' @{ State = 'dispatched' }
            Add-FixtureObservation @{ board_id = @() }
            $run = Invoke-FixtureAdapter $(if ($Action) { $Action } else { $Name }) (@{ ObservationPath = 'observation.json' } + $Override)
            $run.Json.code | Should -BeExactly 'PENPOT_SCOPE_MISMATCH'
            $run.Json.message | Should -BeLike '*board_id*'
            $run.Json.recorded | Should -BeFalse
            $run.Json['entries'] | Should -BeNullOrEmpty
            $run.ExitCode | Should -Not -Be 0
            $script:Fixture.Line.Count | Should -Be 2
            (Invoke-FixtureAdapter 'next').Json.next_action | Should -BeExactly 'probe'
        }

        It 'keeps the write open for a failed record from the fixture <_>' -ForEach 'tab-suspended', 'disconnected-no-session' {
            $null = Invoke-FixtureAdapter 'record' @{ State = 'dispatched' }
            $run = Invoke-FixtureAdapter 'record' @{ State = 'failed'; ObservationPath = "$_.json" }
            $run.Json.code | Should -BeExactly 'PENPOT_DISCONNECTED'
            $run.Json.recorded | Should -BeFalse
            $run.ExitCode | Should -Not -Be 0
            $script:Fixture.Line.Count | Should -Be 2
            (Invoke-FixtureAdapter 'next').Json.next_action | Should -BeExactly 'probe'
        }

        It 'keeps the write open for a failed record from <Name>, which shows no tool call' -ForEach @(
            @{ Name = 'the fixture not-configured'; Path = 'not-configured.json' }
            @{ Name = 'an empty object'; Path = 'empty.json' }
        ) {
            $script:Fixture.File['empty.json'] = [System.Text.Encoding]::UTF8.GetBytes('{}')
            $null = Invoke-FixtureAdapter 'record' @{ State = 'dispatched' }
            $run = Invoke-FixtureAdapter 'record' @{ State = 'failed'; ObservationPath = $Path }
            $run.Json.code | Should -BeExactly 'PENPOT_NOT_CONFIGURED'
            $run.Json.recorded | Should -BeFalse
            $run.ExitCode | Should -Not -Be 0
            $script:Fixture.Line.Count | Should -Be 2
            (Invoke-FixtureAdapter 'next').Json.next_action | Should -BeExactly 'probe'
        }

        It 'records a failed write from <Name>' -ForEach @(
            @{ Name = 'an unsupported operation'; Basis = @{ ObservationPath = 'unsupported-operation.json' } }
            @{ Name = 'an owner decision'; Basis = @{ OwnerDecision = 'fixture: the shape is absent' } }
        ) {
            $null = Invoke-FixtureAdapter 'record' @{ State = 'dispatched' }
            (Invoke-FixtureAdapter 'record' (@{ State = 'failed' } + $Basis)).Json.recorded | Should -BeTrue
        }

        It 'keeps the write open for a failed record from <Name>' -ForEach @(
            @{ Name = 'an error object with the suspended phrase'; From = 'unknown-error'; Override = @{ error_text = @{ message = 'fixture: the tab appears to be suspended' } }; Code = 'PENPOT_DISCONNECTED' }
            @{ Name = 'an error with the correct file_id in a list'; From = 'unknown-error'; Override = @{ file_id = @('fixture-file-0001') }; Code = 'PENPOT_SCOPE_MISMATCH' }
            @{ Name = 'an error with the correct page_id in a list'; From = 'unknown-error'; Override = @{ page_id = @('fixture-page-0001') }; Code = 'PENPOT_SCOPE_MISMATCH' }
            @{ Name = 'an error with the correct board_id in a list'; From = 'unknown-error'; Override = @{ board_id = @('fixture-board-0001') }; Code = 'PENPOT_SCOPE_MISMATCH' }
            @{ Name = 'a success with a null board_id'; From = 'connected'; Override = @{ board_id = $null }; Code = 'PENPOT_SCOPE_MISMATCH' }
            @{ Name = 'a success without a board_id'; From = 'connected'; Override = @{}; Without = 'board_id'; Code = 'PENPOT_SCOPE_MISMATCH' }
            @{ Name = 'a tool without ok'; From = 'connected'; Override = @{}; Without = 'ok'; Code = 'PENPOT_UNKNOWN_ERROR' }
            @{ Name = 'a tool with a null ok'; From = 'connected'; Override = @{ ok = $null }; Code = 'PENPOT_UNKNOWN_ERROR' }
            @{ Name = 'a tool with the text false as ok'; From = 'connected'; Override = @{ ok = 'false' }; Code = 'PENPOT_UNKNOWN_ERROR' }
            @{ Name = 'a tool with a list as ok'; From = 'connected'; Override = @{ ok = @($false) }; Code = 'PENPOT_UNKNOWN_ERROR' }
            @{ Name = 'a success with the tagging Unavailable'; From = 'connected'; Override = @{ tagging = 'Unavailable' }; Code = 'PENPOT_UNKNOWN_ERROR' }
        ) {
            $null = Invoke-FixtureAdapter 'record' @{ State = 'dispatched' }
            Add-FixtureObservation -Override $Override -Name $From -Without $Without
            $run = Invoke-FixtureAdapter 'record' @{ State = 'failed'; ObservationPath = 'observation.json' }
            $run.Json.code | Should -BeExactly $Code
            $run.Json.recorded | Should -BeFalse
            $run.ExitCode | Should -Not -Be 0
            $script:Fixture.Line.Count | Should -Be 2
            (Invoke-FixtureAdapter 'next').Json.next_action | Should -BeExactly 'probe'
        }

        It 'records a failed write from <Name> of the correct target' -ForEach @(
            @{ Name = 'a successful read'; From = 'connected'; Without = $null }
            @{ Name = 'an error text without ok'; From = 'unknown-error'; Without = 'ok' }
        ) {
            $null = Invoke-FixtureAdapter 'record' @{ State = 'dispatched' }
            Add-FixtureObservation -Override @{} -Name $From -Without $Without
            (Invoke-FixtureAdapter 'record' @{ State = 'failed'; ObservationPath = 'observation.json' }).Json.recorded | Should -BeTrue
        }

        It 'records a failed write whose observation names no identifier' {
            $null = Invoke-FixtureAdapter 'record' @{ State = 'dispatched' }
            Add-FixtureObservation @{ file_id = $null; page_id = $null; board_id = $null } 'unknown-error'
            (Invoke-FixtureAdapter 'record' @{ State = 'failed'; ObservationPath = 'observation.json' }).Json.recorded | Should -BeTrue
        }

        It 'copies unavailable tagging into a dispatched record' {
            $observation = Get-PenpotFixture 'connected' @{ tagging = 'unavailable' }
            $script:Fixture.File['tagging.json'] = [System.Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -InputObject $observation))
            $null = Invoke-FixtureAdapter 'record' @{ State = 'dispatched'; ObservationPath = 'tagging.json' }
            (Get-FixtureRecord)[1].detail.tagging | Should -BeExactly 'unavailable'
        }

        It 'takes the source <_> of the scope for a record without an observation' -ForEach 'live', 'fixture' {
            $script:Fixture.Line[0] = $script:Fixture.Line[0].Replace('"source":"fixture"', "`"source`":`"$_`"")
            $null = Invoke-FixtureAdapter 'record' @{ State = 'dispatched' }
            (Get-FixtureRecord)[1].source | Should -BeExactly $_
        }
    }

    Context 'resume' {
        BeforeEach {
            $null = Invoke-FixtureAdapter 'verify-scope' @{ ObservationPath = 'connected.json' }
            $null = Invoke-FixtureAdapter 'record' @{ State = 'dispatched' }
        }

        It 'records unknown for the calling session and then confirms a found marker' {
            $first = Invoke-FixtureAdapter 'resume' @{ SessionId = 'B' }
            "$($first.Json.next_action) $($first.Json.recorded)" | Should -BeExactly 'probe True'
            $second = Invoke-FixtureAdapter 'resume' @{ SessionId = 'B'; ObservationPath = 'interrupted-write-with-marker.json' }
            "$($second.Json.next_action) $($second.ExitCode)" | Should -BeExactly 'none 0'
            $records = Get-FixtureRecord
            @($records[2, 3] | ForEach-Object { "$($_.state) $($_.session_id)" }) | Should -BeExactly @('unknown B', 'confirmed B')
        }

        It 'gives the code "<Code>" and <Added> new lines for <Step> with <Name>' -ForEach @(
            $all = @(
                @{ Name = 'the whole target'; From = 'interrupted-write-with-marker'; Override = @{}; Seen = $null; Failed = $null }
                @{ Name = 'another board'; From = 'interrupted-write-with-marker'; Override = @{ board_id = 'fixture-board-0002' }; Seen = 'PENPOT_SCOPE_MISMATCH'; Failed = 'PENPOT_SCOPE_MISMATCH' }
                @{ Name = 'a missing board'; From = 'interrupted-write-with-marker'; Override = @{ board_id = $null }; Seen = 'PENPOT_SCOPE_MISMATCH'; Failed = 'PENPOT_SCOPE_MISMATCH' }
                @{ Name = 'no tool call'; From = 'not-configured'; Override = @{}; Seen = 'PENPOT_NOT_CONFIGURED'; Failed = 'PENPOT_NOT_CONFIGURED' }
                @{ Name = 'a suspended tab'; From = 'tab-suspended'; Override = @{}; Seen = 'PENPOT_DISCONNECTED'; Failed = 'PENPOT_DISCONNECTED' }
                @{ Name = 'no session'; From = 'disconnected-no-session'; Override = @{}; Seen = 'PENPOT_DISCONNECTED'; Failed = 'PENPOT_DISCONNECTED' }
                @{ Name = 'an unsupported operation'; From = 'unsupported-operation'; Override = @{}; Seen = 'PENPOT_UNSUPPORTED_OPERATION'; Failed = $null }
                @{ Name = 'an unknown error of a call'; From = 'unknown-error'; Override = @{}; Seen = 'PENPOT_UNKNOWN_ERROR'; Failed = $null }
                @{ Name = 'no outcome of a call'; From = 'interrupted-write-with-marker'; Override = @{ ok = $null }; Seen = 'PENPOT_UNKNOWN_ERROR'; Failed = 'PENPOT_UNKNOWN_ERROR' }
            )
            foreach ($row in $all) {
                foreach ($step in 'verify-scope', 'confirmed', 'failed', 'resume', 'export') {
                    $code = if ($step -eq 'failed') { $row.Failed } elseif ($step -eq 'resume' -and $row.Seen -and $row.Seen -ne 'PENPOT_SCOPE_MISMATCH') { 'PENPOT_RESUME_BLOCKED' } else { $row.Seen }
                    $row + @{ Step = $step; Code = $code; Added = if ($code) { 0 } else { 1 } }
                }
            }
        ) {
            # Arrange
            $null = Invoke-FixtureAdapter 'resume'
            Add-FixtureObservation $Override $From
            $argument = @{ ObservationPath = 'observation.json'; ExportPath = 'board.svg' }
            if ($Step -cin 'confirmed', 'failed') { $argument.State = $Step }

            # Act
            $run = Invoke-FixtureAdapter $(if ($argument.State) { 'record' } else { $Step }) $argument

            # Assert
            $run.Json.code | Should -BeExactly $Code
            $run.Json.recorded | Should -Be ($Added -eq 1)
            $run.ExitCode | Should -Be (1 - $Added)
            $script:Fixture.Line.Count | Should -Be (3 + $Added)
            if (-not $Added) { (Invoke-FixtureAdapter 'next').Json.next_action | Should -BeExactly 'probe' }
        }

        It 'releases nothing when the returned record cannot be appended' {
            Mock -ModuleName UxPenpotJournal Add-UxPenpotJournalLine { $false }
            $run = Invoke-FixtureAdapter 'resume' @{ SessionId = 'B' }
            $run.Json.code | Should -BeExactly 'PENPOT_WRITE_LOCKED'
            $run.Json.next_action | Should -BeNullOrEmpty
            $run.ExitCode | Should -Not -Be 0
        }
    }

    Context 'export' {
        It 'returns the entries and the penpot object and records nothing without an observation' {
            $run = Invoke-FixtureAdapter 'export' @{ ExportPath = '.dev/ux/demo/evidence/penpot/board.svg' }
            $run.ExitCode | Should -Be 0
            $run.Json.entries.kind | Should -BeExactly @('penpot-export', 'penpot-target')
            $run.Json.penpot.export_path | Should -BeExactly '.dev/ux/demo/evidence/penpot/board.svg'
            $script:Fixture.Line.Count | Should -Be 0
        }

        It 'records export_verified once for a successful observation' {
            (Invoke-FixtureAdapter 'export' @{ ExportPath = 'board.svg'; ObservationPath = 'connected.json' }).Json.recorded | Should -BeTrue
            @(Get-FixtureRecord).state | Should -BeExactly 'export_verified'
        }

        It 'refuses an observation with <Field> "<Value>"' -ForEach @(
            @{ Field = 'file_id'; Value = 'fixture-file-0002' }
            @{ Field = 'board_id'; Value = 'fixture-board-0002' }
            @{ Field = 'board_id'; Value = $null }
        ) {
            Add-FixtureObservation @{ $Field = $Value }
            $run = Invoke-FixtureAdapter 'export' @{ ExportPath = 'board.svg'; ObservationPath = 'observation.json' }
            $run.Json.code | Should -BeExactly 'PENPOT_SCOPE_MISMATCH'
            $run.Json.entries.Count | Should -Be 0
            $run.Json.penpot | Should -BeNullOrEmpty
            $run.ExitCode | Should -Not -Be 0
            $script:Fixture.Line.Count | Should -Be 0
        }

        It 'returns <Code> and no entry for <Name>' -ForEach @(
            @{ Name = 'a failed observation'; Override = @{ ExportPath = 'board.svg'; ObservationPath = 'unknown-error.json' }; Code = 'PENPOT_UNKNOWN_ERROR' }
            @{ Name = 'an absent export'; Override = @{ ExportPath = 'absent.svg'; ObservationPath = 'connected.json' }; Code = 'PENPOT_EXPORT_MISSING' }
            @{ Name = 'another plugin digest'; Override = @{ ExportPath = 'board.svg'; PluginDigest = '0' * 64 }; Code = 'PENPOT_EXPORT_DIGEST_MISMATCH' }
        ) {
            $run = Invoke-FixtureAdapter 'export' $Override
            $run.Json.code | Should -BeExactly $Code
            $run.Json.entries.Count | Should -Be 0
            $run.Json.penpot | Should -BeNullOrEmpty
            $run.ExitCode | Should -Not -Be 0
            $script:Fixture.Line.Count | Should -Be 0
        }
    }

    It 'reports an unverified live check for an empty journal' {
        $run = Invoke-FixtureAdapter 'live-status'
        "$($run.Json.status) $($run.Json.missing_prerequisite) $($run.ExitCode)" | Should -BeExactly 'unverified owner_authentication 0'
    }
}
