#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Acceptance scenarios UX-11, UX-12 (fixture portion), and UX-13 of the gated UX workflow (issue #1330).

.DESCRIPTION
    The Penpot responses are synthetic objects of fixture-manifest.json; none is a live Penpot result.
    Every approval, receipt, and Penpot response is a fixture, and every write goes to memory.
#>

BeforeAll {
    . (Join-Path $PSScriptRoot 'UxAcceptanceFixture.ps1')
    $script:PenpotTarget = @{ file_id = 'fixture-file-1'; page_id = 'fixture-page-1'; board_id = 'fixture-board-1' }
    $script:PenpotWrite = @{ workflow_slug = 'sample'; kind = 'create'; target = $script:PenpotTarget; payload = @{ shapes = @(@{ name = 'fixture-shape'; properties = @{ width = 120 } }) } }

    function Get-PenpotResponse {
        # Returns one fixture response; -Override replaces fields.
        param([string] $Name, [hashtable] $Override = @{})
        $response = (Get-UxAcceptanceData).penpot_responses[$Name]
        foreach ($field in $Override.Keys) { $response[$field] = $Override[$field] }
        return $response
    }
    function Add-PenpotRecord {
        # Appends one record to the in-memory journal and returns the result.
        param([string] $State, [string] $Session = 'fixture-session-a')
        $record = @{ state = $State; target = $script:PenpotTarget; session_id = $Session; source = 'fixture' }
        if ($State -cne 'scope_verified') { $record += @{ kind = $script:PenpotWrite.kind; payload = $script:PenpotWrite.payload; op_id = $script:PenpotId } }
        return Add-UxPenpotJournalRecord -WorkflowSlug 'sample' -Record $record -Clock (Get-UxFixtureClock)
    }
    function Get-PenpotJournal {
        # Emits the journal records one by one.
        $journal = Read-UxPenpotJournal -WorkflowSlug 'sample'
        return $journal
    }
    function Invoke-PenpotResume {
        # Resumes the open write in a second session and appends the record that the adapter must append.
        param([AllowNull()] [hashtable] $Observation)
        $step = Resolve-UxPenpotResume -Journal (Get-PenpotJournal) -FileId 'fixture-file-1' -SessionId 'fixture-session-b' -ProbeObservation $Observation
        if ($step.Record) { (Add-UxPenpotJournalRecord -WorkflowSlug 'sample' -Record $step.Record -Clock (Get-UxFixtureClock)).Appended | Should -BeTrue }
        return $step
    }
    $script:PenpotId = Get-UxPenpotOperationId -WorkflowSlug 'sample' -Target $script:PenpotTarget -Kind 'create' -Payload $script:PenpotWrite.payload
}

AfterAll { Restore-UxAcceptanceModule }

Describe 'UX acceptance: design tools' {
    BeforeEach {
        $script:Line = [System.Collections.Generic.List[string]]::new()
        Mock -ModuleName UxPenpotJournal Read-UxPenpotJournalLine { return , $script:Line.ToArray() }
        Mock -ModuleName UxPenpotJournal Add-UxPenpotJournalLine { $script:Line.Add($Line); return $true }
        Mock -ModuleName UxPenpotObservation Read-UxEvidenceBytes { return $null }
    }

    It 'UX-11 reports the missing Penpot capability (fixture)' {
        # Act: no Penpot tool exists, and the run uses HTML/CSS evidence only.
        $capability = Get-UxPenpotCapability -Observation $null
        $export = New-UxPenpotExportEntry -ExportPath '.dev/ux/sample/evidence/fixture-board.svg' -Target $script:PenpotTarget
        $live = Get-UxPenpotLiveCheckStatus -Journal @()
        $handoff = Invoke-UxAcceptanceHandoff -Run (Get-UxAcceptanceRun)

        # Assert: the gap is explicit, no result is invented, and the other stages work.
        $capability.State | Should -BeExactly 'not_configured'
        $capability.Code | Should -BeExactly 'PENPOT_NOT_CONFIGURED'
        $export.Entries | Should -BeNullOrEmpty
        $export.Failure.code | Should -BeExactly 'PENPOT_EXPORT_MISSING'
        $live.Status | Should -BeExactly 'unverified'
        $live.MissingPrerequisite | Should -BeExactly 'owner_authentication'
        $handoff.ExitCode | Should -Be 0 -Because $handoff.ErrorText
        [System.Text.Encoding]::UTF8.GetString($handoff.EntryByte) | Should -Not -Match 'Penpot'
    }

    It 'UX-12 <Case> is reported and scope is preserved (fixture)' -ForEach @(
        @{ Case = 'disconnect' }
        @{ Case = 'missing export' }
        @{ Case = 'resumed write' }
    ) {
        # Arrange: the scope was verified, and one write was sent.
        (Test-UxPenpotScope -Observation (Get-PenpotResponse -Name 'scope') -Target $script:PenpotTarget).Ok | Should -BeTrue
        $null = Add-PenpotRecord -State 'scope_verified'
        (Get-UxPenpotNextAction -Journal (Get-PenpotJournal) -Operation $script:PenpotWrite -SessionId 'fixture-session-a').Action | Should -BeExactly 'dispatch'
        (Add-PenpotRecord -State 'dispatched').Appended | Should -BeTrue

        switch ($Case) {
            'disconnect' {
                # Act
                $seen = Get-UxPenpotCapability -Observation (Get-PenpotResponse -Name 'disconnected')
                $same = Get-UxPenpotNextAction -Journal (Get-PenpotJournal) -Operation $script:PenpotWrite -SessionId 'fixture-session-a'
                $other = Get-UxPenpotNextAction -Journal (Get-PenpotJournal) -Operation $script:PenpotWrite -SessionId 'fixture-session-b'

                # Assert: the cause is named, and no session sends the write again before a probe.
                $seen.State | Should -BeExactly 'disconnected'
                $seen.ErrorText | Should -BeExactly 'fixture: the session ended'
                $same.Action | Should -BeExactly 'probe'
                $other.Code | Should -BeExactly 'PENPOT_WRITE_LOCKED'
            }
            'missing export' {
                # Act
                $response = Get-PenpotResponse -Name 'export_without_file'
                $export = New-UxPenpotExportEntry -ExportPath '.dev/ux/sample/evidence/fixture-board.svg' -Target $script:PenpotTarget

                # Assert: a successful call without a stored file is no evidence.
                (ConvertTo-UxPenpotClassification -Observation $response).Ok | Should -BeTrue
                $response.export_text | Should -BeNullOrEmpty
                $export.Failure.code | Should -BeExactly 'PENPOT_EXPORT_MISSING'
                $export.Failure.source | Should -BeExactly '.dev/ux/sample/evidence/fixture-board.svg'
                $export.Entries | Should -BeNullOrEmpty
                $export.Penpot | Should -BeNullOrEmpty
            }
            'resumed write' {
                # Act: another session takes the write over; its probe finds the marker of the first session.
                $probe = Invoke-PenpotResume -Observation $null
                $elsewhere = Resolve-UxPenpotResume -Journal (Get-PenpotJournal) -FileId 'fixture-file-1' -SessionId 'fixture-session-b' -ProbeObservation (Get-PenpotResponse -Name 'probe_without_marker' -Override @{ board_id = 'fixture-board-2' })
                $absent = Resolve-UxPenpotResume -Journal (Get-PenpotJournal) -FileId 'fixture-file-1' -SessionId 'fixture-session-b' -ProbeObservation (Get-PenpotResponse -Name 'probe_without_marker')
                $present = Invoke-PenpotResume -Observation (Get-PenpotResponse -Name 'probe_without_marker' -Override @{ marker_op_ids = @($script:PenpotId) })

                # Assert: a probe comes first, a probe of another board decides nothing, and a write that is present is not sent again.
                $probe.Action | Should -BeExactly 'probe'
                $elsewhere.Code | Should -BeExactly 'PENPOT_SCOPE_MISMATCH'
                $absent.Action | Should -BeExactly 'dispatch'
                $present.Action | Should -BeExactly 'none'
                $present.Record.state | Should -BeExactly 'confirmed'
                (Get-UxPenpotNextAction -Journal (Get-PenpotJournal) -Operation $script:PenpotWrite -SessionId 'fixture-session-b').Action | Should -BeExactly 'none'
            }
        }
        # Assert: the write was sent once, every record names the verified board, and nothing counts as live.
        @(Get-PenpotJournal | Where-Object { $_.state -ceq 'dispatched' }).Count | Should -Be 1
        foreach ($record in Get-PenpotJournal) { $record.target.board_id | Should -BeExactly 'fixture-board-1' }
        (Get-UxPenpotLiveCheckStatus -Journal (Get-PenpotJournal)).Status | Should -BeExactly 'unverified'
    }

    It 'UX-13 previews handle HTTP and IPC and claim no native validation (fixture)' {
        # Arrange
        $file = Get-UxAcceptanceFile
        $text = @{}
        foreach ($path in 'mocks/import-mocks.ts', 'src/renderer/ImportPanel.tsx', 'src/preload/index.ts') { $text[$path] = [System.Text.Encoding]::UTF8.GetString($file[$path]) }
        $mock = $text['mocks/import-mocks.ts']
        $templateRoot = Join-Path $script:AcceptanceRepoRoot '.claude/lib/ux-evidence/templates'
        $disclaimer = @([System.IO.File]::ReadAllLines((Join-Path $templateRoot 'msw-handlers.ts.template')) | Select-Object -First 8)
        $exposed = @([regex]::Matches($text['src/preload/index.ts'], '(?m)^  (\w+): ') | ForEach-Object { $_.Groups[1].Value })
        $used = @([regex]::Matches($text['src/renderer/ImportPanel.tsx'], 'window\.electronAPI\.(\w+)') | ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique | Sort-Object)

        # Assert: the preview mocks the HTTP request of the panel, its failure, and each IPC function that the panel calls.
        $text['src/renderer/ImportPanel.tsx'] | Should -Match 'fetch\(`\$\{sidecarUrl\}/imports`\)'
        $mock | Should -Match "http\.get\('http://127\.0\.0\.1:4310/imports'"
        $mock | Should -Match 'HttpResponse\.error\(\)'
        $used | Should -BeExactly @($exposed | Sort-Object)
        foreach ($name in $used) { $mock | Should -Match "(?m)^  ${name}: " }
        $text['src/renderer/ImportPanel.tsx'] | Should -Not -Match 'ipcRenderer'
        # Assert: the preview carries the disclaimer of the templates, which names the native checks as not performed.
        @($mock.Split("`n") | Select-Object -First 8) | Should -BeExactly $disclaimer
        ($disclaimer -join "`n") | Should -Match 'native Electron focus(?s:.*)recorded as not performed until run in the shell'
        (ConvertFrom-UxFixtureJson -Text ([System.Text.Encoding]::UTF8.GetString($file['.claude/lib/ux-workflow/profiles/electron-react-sidecar.json']))).boundary_checks | Should -BeExactly @('http', 'ipc', 'sidecar_lifecycle')
    }
}
