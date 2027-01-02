#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of UxPenpotJournal.psm1 over in-memory journals and labeled synthetic fixtures (issue #1329).

.DESCRIPTION
    The journal is the string list $script:Line. Both journal I/O functions are mocked with it, so
    no test writes a file. No case is a live Penpot result.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $script:ModulePath = Join-Path $script:RepoRoot '.claude/lib/ux-evidence/UxPenpotJournal.psm1'
    Import-Module $script:ModulePath -Force -ErrorAction Stop
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-workflow/UxCommon.psm1') -ErrorAction Stop
    . (Join-Path $PSScriptRoot 'UxPenpot.Fixtures.ps1')

    function Get-Write {
        # Return the default write; -Override replaces fields.
        param([hashtable] $Override = @{})
        $write = @{ workflow_slug = 'demo'; kind = 'create'; target = $script:PenpotTarget; payload = $script:PenpotPayload }
        foreach ($name in $Override.Keys) { $write[$name] = $Override[$name] }
        return $write
    }

    function Add-State {
        # Append one state of a write (or a scope record) through the production function.
        param([string] $State, [string] $Session = 'A', [hashtable] $Write = (Get-Write), [hashtable] $Detail = @{}, [switch] $Preview)
        $record = @{ state = $State; target = $Write.target; session_id = $Session; source = 'fixture'; detail = $Detail }
        if ($State -notlike '*_verified') {
            $record.op_id = Get-UxPenpotOperationId -WorkflowSlug $Write.workflow_slug -Target $Write.target -Kind $Write.kind -Payload $Write.payload
            $record.kind = $Write.kind
            $record.payload = $Write.payload
        }
        return Add-UxPenpotJournalRecord -WorkflowSlug 'demo' -Record $record -Clock { [datetime]::new(2026, 12, 31, 1, 2, 3, [System.DateTimeKind]::Utc) } -WhatIf:$Preview
    }

    function Get-Next {
        param([string] $Session = 'A', [hashtable] $Write = (Get-Write))
        return Get-UxPenpotNextAction -Journal (Read-UxPenpotJournal -WorkflowSlug 'demo') -Operation $Write -SessionId $Session
    }

    function Get-Resume {
        # Resume, and append the returned record as the adapter does.
        param([string] $Session = 'A', [AllowNull()] [object] $Observation)
        $step = Resolve-UxPenpotResume -Journal (Read-UxPenpotJournal -WorkflowSlug 'demo') -FileId 'fixture-file-0001' -SessionId $Session -ProbeObservation $Observation
        if ($step.Record) { (Add-UxPenpotJournalRecord -WorkflowSlug 'demo' -Record $step.Record).Code | Should -BeNullOrEmpty }
        return $step
    }

    function Get-State {
        # Return the states of the journal as one comparable text.
        return (@(Read-UxPenpotJournal -WorkflowSlug 'demo').state -join ' ')
    }

    function Import-FixtureJournal {
        # Load the journal of a fixture as journal lines.
        param([hashtable] $Fixture)
        foreach ($record in $Fixture.journal) { $script:Line.Add((ConvertTo-Json -InputObject $record -Depth 8 -Compress)) }
    }
}

AfterAll {
    Remove-Module -Name UxPenpotJournal, UxPenpotObservation, UxEvidenceCapture, UxCommon -Force -ErrorAction SilentlyContinue
}

Describe 'UxPenpotJournal' {
    BeforeEach {
        $script:Line = [System.Collections.Generic.List[string]]::new()
        $script:SeamPath = [System.Collections.Generic.List[string]]::new()
        Mock -ModuleName UxPenpotJournal Read-UxPenpotJournalLine { $script:SeamPath.Add($Path); return , $script:Line.ToArray() }
        Mock -ModuleName UxPenpotJournal Add-UxPenpotJournalLine {
            $script:SeamPath.Add($Path)
            if ($ExpectedCount -ne $script:Line.Count) { return $false }
            $script:Line.Add($Line)
            return $true
        }
    }

    Context 'operation identifier' {
        It 'is the SHA-256 of the canonical JSON' {
            Get-UxPenpotOperationId -WorkflowSlug demo -Target $script:PenpotTarget -Kind create -Payload $script:PenpotPayload | Should -BeExactly $script:PenpotOpId
        }

        It 'ignores the key order and the object type of the payload' {
            $first = Get-UxPenpotOperationId -WorkflowSlug demo -Target $script:PenpotTarget -Kind create -Payload ([ordered]@{ b = @(1, $null, $true); a = @{} })
            Get-UxPenpotOperationId -WorkflowSlug demo -Target ([pscustomobject] $script:PenpotTarget) -Kind create -Payload ([pscustomobject][ordered]@{ a = [pscustomobject]@{}; b = @(1, $null, $true) }) | Should -BeExactly $first
        }

        It 'changes with <Name>' -ForEach @(
            @{ Name = 'the payload'; Override = @{ payload = @{ shapes = @() } } }
            @{ Name = 'the kind'; Override = @{ kind = 'property-change' } }
            @{ Name = 'the slug'; Override = @{ workflow_slug = 'other' } }
            @{ Name = 'the board'; Override = @{ target = @{ file_id = 'fixture-file-0001'; page_id = 'fixture-page-0001'; board_id = 'fixture-board-0002' } } }
        ) {
            $write = Get-Write $Override
            Get-UxPenpotOperationId -WorkflowSlug $write.workflow_slug -Target $write.target -Kind $write.kind -Payload $write.payload | Should -Not -Be $script:PenpotOpId
        }
    }

    Context 'journal records' {
        It 'reads and writes the journal of the workflow slug' {
            (Add-State 'scope_verified').Appended | Should -BeTrue
            $script:SeamPath | Select-Object -Unique | Should -BeExactly 'artifacts/orchestration/ux-penpot/demo.journal.jsonl'
        }

        It 'refuses the slug ../demo before any journal access' {
            { Read-UxPenpotJournal -WorkflowSlug '../demo' } | Should -Throw '*kebab-case*'
            { Add-UxPenpotJournalRecord -WorkflowSlug '../demo' -Record @{ state = 'scope_verified' } } | Should -Throw '*kebab-case*'
            $script:SeamPath.Count | Should -Be 0
        }

        It 'writes every field of a record' {
            $null = Add-State 'dispatched' -Detail @{ tagging = 'unavailable' }
            $record = (Read-UxPenpotJournal -WorkflowSlug demo)[0]
            @($record.Keys | Sort-Object) | Should -BeExactly @('detail', 'kind', 'op_id', 'payload', 'recorded_at', 'session_id', 'source', 'state', 'target')
            "$($record.op_id) $($record.state) $($record.kind) $($record.session_id) $($record.source) $($record.recorded_at)" | Should -BeExactly "$($script:PenpotOpId) dispatched create A fixture 2026-12-31T01:02:03Z"
            $record.target.board_id | Should -BeExactly 'fixture-board-0001'
            $record.payload.shapes[0].name | Should -BeExactly 'fixture-shape'
            $record.detail.tagging | Should -BeExactly 'unavailable'
        }

        It 'only appends' {
            $null = Add-State 'planned'
            $first = $script:Line[0]
            $null = Add-State 'dispatched'
            $null = Add-State 'confirmed'
            $script:Line[0] | Should -BeExactly $first
            Get-State | Should -BeExactly 'planned dispatched confirmed'
        }

        It 'appends nothing with -WhatIf' {
            (Add-State 'dispatched' -Preview).Appended | Should -BeFalse
            $script:Line.Count | Should -Be 0
        }

        It 'reports a changed or busy journal as locked' {
            Mock -ModuleName UxPenpotJournal Add-UxPenpotJournalLine { $false }
            $result = Add-State 'dispatched'
            $result.Appended | Should -BeFalse
            $result.Code | Should -BeExactly 'PENPOT_WRITE_LOCKED'
        }

        It 'names the number of a malformed line "<_>"' -ForEach '{"state":', '[]', '' {
            $null = Add-State 'scope_verified'
            $script:Line.Add($_)
            { Read-UxPenpotJournal -WorkflowSlug demo } | Should -Throw 'Line 2 of *'
        }

        It 'refuses a <State> record without an open write' -ForEach @{ State = 'confirmed' }, @{ State = 'failed' }, @{ State = 'unknown' } {
            { Add-State $State } | Should -Throw '*is not open*'
            $script:Line.Count | Should -Be 0
        }

        It 'refuses to record a write that the adapter does not offer' {
            (Add-State 'dispatched' -Write (Get-Write @{ kind = 'delete' })).Code | Should -BeExactly 'PENPOT_UNSUPPORTED_OPERATION'
            $script:Line.Count | Should -Be 0
        }

        It 'refuses the state <_>' -ForEach 'Confirmed', 'done' {
            $null = Add-State 'dispatched'
            { Add-State $_ } | Should -Throw '*is not a journal state*'
        }

        It 'takes the source from the write, then from the scope, then fixture' {
            Get-UxPenpotRecordSource -Journal @() -OperationId 'x' | Should -BeExactly 'fixture'
            $scope = @{ op_id = $null; state = 'scope_verified'; source = 'live' }
            Get-UxPenpotRecordSource -Journal @($scope) -OperationId 'x' | Should -BeExactly 'live'
            Get-UxPenpotRecordSource -Journal @(@{ op_id = 'x'; state = 'dispatched'; source = 'fixture' }, $scope) -OperationId 'x' | Should -BeExactly 'fixture'
        }
    }

    Context 'refused writes' {
        BeforeEach { $null = Add-State 'scope_verified' }

        It 'refuses the target <_>' -ForEach 'selection', 'page-focus', 'browser-focus' {
            $step = Get-Next -Write @{ workflow_slug = 'demo'; kind = 'create'; target = $_; payload = @{} }
            $step.Code | Should -BeExactly 'PENPOT_UNSUPPORTED_OPERATION'
            $step.Action | Should -BeNullOrEmpty
        }

        It 'refuses a target without <_>' -ForEach 'file_id', 'page_id', 'board_id' {
            $target = $script:PenpotTarget.Clone()
            $target.Remove($_)
            (Get-Next -Write (Get-Write @{ target = $target })).Code | Should -BeExactly 'PENPOT_UNSUPPORTED_OPERATION'
        }

        It 'refuses the kind <_>' -ForEach 'delete', 'replace', 'move' {
            (Get-Next -Write (Get-Write @{ kind = $_ })).Code | Should -BeExactly 'PENPOT_UNSUPPORTED_OPERATION'
        }
    }

    Context 'scope' {
        It 'asks for a verified scope first' {
            (Get-Next).Action | Should -BeExactly 'verify_scope'
        }

        It 'dispatches with the identifier and the marker after a matching scope' {
            $null = Add-State 'scope_verified'
            $step = Get-Next
            "$($step.Action) $($step.OpId) $($step.Marker)" | Should -BeExactly "dispatch $($script:PenpotOpId) ux-op-id=$($script:PenpotOpId)"
        }

        It 'blocks when the last scope has another <_>' -ForEach 'file_id', 'page_id', 'board_id' {
            $null = Add-State 'scope_verified'
            $other = $script:PenpotTarget.Clone()
            $other[$_] = 'fixture-other'
            $null = Add-State 'scope_verified' -Write (Get-Write @{ target = $other })
            $step = Get-Next
            $step.Code | Should -BeExactly 'PENPOT_SCOPE_MISMATCH'
            $step.Action | Should -BeNullOrEmpty
        }
    }

    Context 'lock' {
        BeforeAll { $script:Other = Get-Write @{ payload = @{ shapes = @(@{ name = 'fixture-second'; properties = @{} }) } } }

        BeforeEach {
            $null = Add-State 'scope_verified'
            (Add-State 'dispatched').Appended | Should -BeTrue
        }

        It 'gives the holder probe for the open write and a lock for another one' {
            $step = Get-Next
            "$($step.Action) $($step.Marker)" | Should -BeExactly "probe ux-op-id=$($script:PenpotOpId)"
            (Get-Next -Write $script:Other).Code | Should -BeExactly 'PENPOT_WRITE_LOCKED'
        }

        It 'locks out a second session while the write is dispatched and while it is unknown' {
            (Get-Next 'B').Code | Should -BeExactly 'PENPOT_WRITE_LOCKED'
            $null = Add-State 'unknown'
            (Get-Next 'B').Code | Should -BeExactly 'PENPOT_WRITE_LOCKED'
            (Get-Next 'B' -Write $script:Other).Code | Should -BeExactly 'PENPOT_WRITE_LOCKED'
        }

        It 'locks out the second session of the concurrent-write fixture' {
            $script:Line.Clear()
            $fixture = Get-PenpotFixture 'concurrent-write'
            Import-FixtureJournal $fixture
            (Get-Next $fixture.session_id).Code | Should -BeExactly 'PENPOT_WRITE_LOCKED'
            (Add-State 'dispatched' -Session $fixture.session_id).Code | Should -BeExactly 'PENPOT_WRITE_LOCKED'
            $script:Line.Count | Should -Be 2
        }

        It 'keeps the lock when a planned record follows' {
            $null = Add-State 'planned' -Session 'B' -Write $script:Other
            (Get-Next 'B' -Write $script:Other).Code | Should -BeExactly 'PENPOT_WRITE_LOCKED'
        }

        It 'does not lock another file' {
            $target = @{ file_id = 'fixture-file-0002'; page_id = 'fixture-page-0001'; board_id = 'fixture-board-0001' }
            $null = Add-State 'scope_verified' -Write (Get-Write @{ target = $target })
            (Get-Next 'B' -Write (Get-Write @{ target = $target })).Action | Should -BeExactly 'dispatch'
        }

        It 'releases the next write of every session after <_>' -ForEach 'confirmed', 'failed' {
            (Add-State $_).Appended | Should -BeTrue
            (Get-Next 'B' -Write $script:Other).Action | Should -BeExactly 'dispatch'
        }

        It 'does not dispatch a confirmed write again' {
            $null = Add-State 'confirmed'
            $null = Add-State 'planned'
            (Get-Next).Action | Should -BeExactly 'none'
            { Add-State 'dispatched' } | Should -Throw '*already confirmed*'
        }

        It 'refuses a dispatched record of <Name>' -ForEach @(
            @{ Name = 'another session'; Session = 'B'; Second = $false }
            @{ Name = 'another write'; Session = 'A'; Second = $true }
            @{ Name = 'the holder directly after the first'; Session = 'A'; Second = $false }
        ) {
            $write = if ($Second) { $script:Other } else { Get-Write }
            $result = Add-State 'dispatched' -Session $Session -Write $write
            $result.Code | Should -BeExactly 'PENPOT_WRITE_LOCKED'
            Get-State | Should -BeExactly 'scope_verified dispatched'
        }

        It 'refuses a third dispatched record' {
            $null = Add-State 'unknown'
            (Add-State 'dispatched').Appended | Should -BeTrue
            $null = Add-State 'unknown'
            (Add-State 'dispatched').Code | Should -BeExactly 'PENPOT_RESUME_BLOCKED'
            (Get-Next).Code | Should -BeExactly 'PENPOT_RESUME_BLOCKED'
            Get-State | Should -BeExactly 'scope_verified dispatched unknown dispatched unknown'
        }

        It 'refuses the <_> record of a session that lost the lock' -ForEach 'confirmed', 'failed' {
            $null = Get-Resume 'B'
            (Add-State $_ -Session 'A').Code | Should -BeExactly 'PENPOT_WRITE_LOCKED'
            (Get-Next 'B').Action | Should -BeExactly 'probe'
        }
    }

    Context 'resume' {
        BeforeEach {
            $null = Add-State 'scope_verified'
            $null = Add-State 'dispatched'
        }

        It 'gives none and no record when nothing is open' {
            $null = Add-State 'confirmed'
            $step = Get-Resume
            $step.Action | Should -BeExactly 'none'
            $step.Record | Should -BeNullOrEmpty
        }

        It 'records unknown for a new session and releases only the probe, <Name>' -ForEach @(
            @{ Name = 'without an observation'; Fixture = $null }
            @{ Name = 'and does not use an early observation'; Fixture = 'interrupted-write-without-marker' }
        ) {
            $observation = if ($Fixture) { Get-PenpotFixture $Fixture } else { $null }
            $step = Get-Resume 'B' $observation
            $step.Action | Should -BeExactly 'probe'
            "$($step.Record.state) $($step.Record.session_id)" | Should -BeExactly 'unknown B'
            Get-State | Should -BeExactly 'scope_verified dispatched unknown'
        }

        It 'moves the lock and the re-dispatch to the resuming session' {
            $null = Get-Resume 'B'
            (Get-Next 'A').Code | Should -BeExactly 'PENPOT_WRITE_LOCKED'
            (Get-Resume 'B' (Get-PenpotFixture 'interrupted-write-without-marker')).Action | Should -BeExactly 'dispatch'
            (Add-State 'dispatched' -Session 'A').Code | Should -BeExactly 'PENPOT_WRITE_LOCKED'
            (Add-State 'dispatched' -Session 'B').Appended | Should -BeTrue
        }

        It 'confirms the fixture whose marker is found, without a dispatch' {
            # Arrange
            $script:Line.Clear()
            $fixture = Get-PenpotFixture 'interrupted-write-with-marker'
            Import-FixtureJournal $fixture

            # Act
            $null = Get-Resume 'B'
            $step = Get-Resume 'B' $fixture

            # Assert
            $step.Action | Should -BeExactly 'none'
            $step.Record.state | Should -BeExactly 'confirmed'
            Get-State | Should -BeExactly 'scope_verified dispatched unknown confirmed'
        }

        It 'releases one re-dispatch for the fixture without a marker, and then blocks' {
            $fixture = Get-PenpotFixture 'interrupted-write-without-marker'
            $null = Get-Resume 'A'
            $step = Get-Resume 'A' $fixture
            "$($step.Action) $($step.Marker)" | Should -BeExactly "dispatch ux-op-id=$($script:PenpotOpId)"
            $step.Record | Should -BeNullOrEmpty
            $null = Add-State 'dispatched'
            $blocked = Get-Resume 'A' $fixture
            $blocked.Code | Should -BeExactly 'PENPOT_RESUME_BLOCKED'
            $blocked.Record.state | Should -BeExactly 'unknown'
        }

        It 'counts the dispatched records of all sessions' {
            $null = Get-Resume 'B'
            $null = Add-State 'dispatched' -Session 'B'
            (Get-Resume 'C').Code | Should -BeExactly 'PENPOT_RESUME_BLOCKED'
            (Add-State 'failed' -Session 'C').Appended | Should -BeTrue
        }

        It 'uses up no attempt by a repeated resume' {
            $null = Get-Resume 'B'
            $null = Get-Resume 'C'
            (Get-Resume 'C' (Get-PenpotFixture 'interrupted-write-without-marker')).Action | Should -BeExactly 'dispatch'
        }

        It 'blocks on <Name> and keeps the write open' -ForEach @(
            @{ Name = 'a probe with an error'; Fixture = 'unknown-error' }
            @{ Name = 'a probe without a session'; Fixture = 'disconnected-no-session' }
            @{ Name = 'a probe without a marker list'; Fixture = 'connected' }
        ) {
            $null = Get-Resume 'A'
            $step = Get-Resume 'A' (Get-PenpotFixture $Fixture)
            $step.Code | Should -BeExactly 'PENPOT_RESUME_BLOCKED'
            $step.Record | Should -BeNullOrEmpty
            (Get-Next 'A').Action | Should -BeExactly 'probe'
        }

        It 'refuses a probe with <Name> and accepts the correct probe afterwards' -ForEach @(
            @{ Name = 'another file'; Field = 'file_id'; Value = 'fixture-file-0002' }
            @{ Name = 'another page'; Field = 'page_id'; Value = 'fixture-page-0002' }
            @{ Name = 'another board'; Field = 'board_id'; Value = 'fixture-board-0002' }
            @{ Name = 'a null board'; Field = 'board_id'; Value = $null }
            @{ Name = 'an empty list as the board'; Field = 'board_id'; Value = @() }
        ) {
            $null = Get-Resume 'A'
            $step = Get-Resume 'A' (Get-PenpotFixture 'interrupted-write-without-marker' @{ $Field = $Value })
            $step.Code | Should -BeExactly 'PENPOT_SCOPE_MISMATCH'
            $step.Action | Should -BeNullOrEmpty
            $step.Record | Should -BeNullOrEmpty
            (Get-Next 'A').Action | Should -BeExactly 'probe'
            (Get-Resume 'A' (Get-PenpotFixture 'interrupted-write-without-marker')).Action | Should -BeExactly 'dispatch'
        }

        It 'blocks on <Name> and accepts the correct probe afterwards' -ForEach @(
            @{ Name = 'a marker list with null'; Override = { @{ marker_op_ids = @($null) } } }
            @{ Name = 'a marker list with a number'; Override = { @{ marker_op_ids = @(5) } } }
            @{ Name = 'a marker list with true'; Override = { @{ marker_op_ids = @($true) } } }
            @{ Name = 'a marker list with an object'; Override = { @{ marker_op_ids = @(@{ op_id = $script:PenpotOpId }) } } }
            @{ Name = 'a marker list with the prefixed marker'; Override = { @{ marker_op_ids = @("ux-op-id=$($script:PenpotOpId)") } } }
            @{ Name = 'a marker list with the op_id and null'; Override = { @{ marker_op_ids = @($script:PenpotOpId, $null) } } }
            @{ Name = 'an empty marker list and the tagging Unavailable'; Override = { @{ tagging = 'Unavailable' } } }
        ) {
            $null = Get-Resume 'A'
            $step = Get-Resume 'A' (Get-PenpotFixture 'interrupted-write-without-marker' (& $Override))
            $step.Code | Should -BeExactly 'PENPOT_RESUME_BLOCKED'
            $step.Record | Should -BeNullOrEmpty
            (Get-Next 'A').Action | Should -BeExactly 'probe'
            (Get-Resume 'A' (Get-PenpotFixture 'interrupted-write-without-marker')).Action | Should -BeExactly 'dispatch'
        }

        It 'releases the re-dispatch when only the marker of another write is found' {
            $null = Get-Resume 'A'
            (Get-Resume 'A' (Get-PenpotFixture 'interrupted-write-without-marker' @{ marker_op_ids = @('0' * 64) })).Action | Should -BeExactly 'dispatch'
        }

        It 'does not confirm a write from a marker on another board' {
            $null = Get-Resume 'A'
            $step = Get-Resume 'A' (Get-PenpotFixture 'interrupted-write-with-marker' @{ board_id = 'fixture-board-0002' })
            $step.Code | Should -BeExactly 'PENPOT_SCOPE_MISMATCH'
            Get-State | Should -BeExactly 'scope_verified dispatched unknown'
        }
    }

    Context 'resume without plugin data' {
        It 'refuses the read-back of <Name> for the fixture <Fixture> and accepts the correct one afterwards' -ForEach @(
            foreach ($fixture in 'fallback-full-match', 'fallback-no-match') {
                @{ Name = 'another board'; Fixture = $fixture; Board = 'fixture-board-0002' }
                @{ Name = 'an empty list as the board'; Fixture = $fixture; Board = @() }
            }
        ) {
            Import-FixtureJournal (Get-PenpotFixture $Fixture)
            $null = Get-Resume 'B'
            $step = Get-Resume 'B' (Get-PenpotFixture $Fixture @{ board_id = $Board })
            $step.Code | Should -BeExactly 'PENPOT_SCOPE_MISMATCH'
            $step.Record | Should -BeNullOrEmpty
            (Get-Resume 'B' (Get-PenpotFixture $Fixture)).Code | Should -BeNullOrEmpty
        }

        It 'gives <Expected> for the fixture <Name>' -ForEach @(
            @{ Name = 'fallback-full-match'; Expected = 'confirmed' }
            @{ Name = 'fallback-no-match'; Expected = 'dispatch' }
            @{ Name = 'fallback-partial-match'; Expected = 'PENPOT_RESUME_BLOCKED' }
            @{ Name = 'fallback-unreadable'; Expected = 'PENPOT_RESUME_BLOCKED' }
            @{ Name = 'fallback-absent'; Expected = 'PENPOT_RESUME_BLOCKED' }
        ) {
            # Arrange
            $fixture = Get-PenpotFixture $Name
            Import-FixtureJournal $fixture

            # Act
            $first = Get-Resume 'B'
            $step = Get-Resume 'B' $fixture

            # Assert
            $first.Record.detail.digest_comparison | Should -BeExactly 'not_performed'
            $result = if ($step.Code) { $step.Code } elseif ($step.Record) { $step.Record.state } else { $step.Action }
            $result | Should -BeExactly $Expected
            if ($Expected -ceq 'confirmed') { $step.Record.detail.digest_comparison | Should -BeExactly 'not_performed' }
        }

        It 'gives <Expected> for <Name>' -ForEach @(
            @{ Name = 'a property change whose shape keeps its old values'; Kind = 'property-change'; Shapes = @(@{ name = 'fixture-shape'; properties = @{ fill = '#FFFFFF'; width = 64 } }); Expected = 'dispatch' }
            @{ Name = 'a property change with one new value'; Kind = 'property-change'; Shapes = @(@{ name = 'fixture-shape'; properties = @{ fill = '#336699'; width = 64 } }); Expected = 'PENPOT_RESUME_BLOCKED' }
            @{ Name = 'a created shape with other values'; Kind = 'create'; Shapes = @(@{ name = 'fixture-shape'; properties = @{ fill = '#FFFFFF' } }); Expected = 'PENPOT_RESUME_BLOCKED' }
            @{ Name = 'a board without any shape'; Kind = 'create'; Shapes = @(); Expected = 'dispatch' }
            @{ Name = 'a board shape without a name'; Kind = 'create'; Shapes = @(@{ properties = @{} }); Expected = 'PENPOT_RESUME_BLOCKED' }
        ) {
            $write = Get-Write @{ kind = $Kind }
            $null = Add-State 'dispatched' -Write $write -Detail @{ tagging = 'unavailable' }
            $null = Get-Resume 'A'
            $step = Get-Resume 'A' (Get-PenpotFixture 'fallback-absent' @{ read_back = $Shapes })
            $(if ($step.Code) { $step.Code } else { $step.Action }) | Should -BeExactly $Expected
        }

        It 'needs one board shape for each of two created shapes with the same name' {
            $shape = @{ name = 'fixture-twin'; properties = @{ width = 1 } }
            $null = Add-State 'dispatched' -Write (Get-Write @{ payload = @{ shapes = @($shape, $shape) } }) -Detail @{ tagging = 'unavailable' }
            $null = Get-Resume 'A'
            (Get-Resume 'A' (Get-PenpotFixture 'fallback-absent' @{ read_back = @($shape) })).Code | Should -BeExactly 'PENPOT_RESUME_BLOCKED'
        }

        It 'blocks when the payload holds nothing to compare' {
            $null = Add-State 'dispatched' -Write (Get-Write @{ payload = @{ shapes = @() } }) -Detail @{ tagging = 'unavailable' }
            $null = Get-Resume 'A'
            (Get-Resume 'A' (Get-PenpotFixture 'fallback-no-match')).Code | Should -BeExactly 'PENPOT_RESUME_BLOCKED'
        }
    }
}

Describe 'Journal file functions' {
    It 'reads an absent journal as an empty list' {
        $lines = Read-UxPenpotJournalLine -Path (Join-Path $PSScriptRoot 'fixture-absent.journal.jsonl')
        , $lines | Should -BeOfType [string[]]
        $lines.Count | Should -Be 0
    }

    It 'reads the lines of an existing file' {
        (Read-UxPenpotJournalLine -Path (Join-Path $script:PenpotFolder 'connected.json'))[0] | Should -BeExactly '{'
    }

    It 'opens the journal for an append without sharing' {
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:ModulePath, [ref] $null, [ref] $null)
        $body = $ast.Find({ param($Node) $Node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $Node.Name -eq 'Add-UxPenpotJournalLine' }, $true).Extent.Text
        $body | Should -Match '\[System\.IO\.FileStream\]::new\([^\r\n]*\[System\.IO\.FileShare\]::None\)'
        $body | Should -Not -Match 'Add-Content|Out-File|AppendAll'
    }
}
