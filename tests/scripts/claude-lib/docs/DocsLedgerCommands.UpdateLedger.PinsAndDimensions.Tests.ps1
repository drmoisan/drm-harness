#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Unit tests for the update-ledger subcommand of .claude/lib/docs/DocsLedgerCommands.psm1: pin, unpin,
    set-dimension, and sync-refs (issue #1376).

.DESCRIPTION
    Divided from DocsLedgerCommands.UpdateLedger.Tests.ps1, which describes the suite family. Assertions use
    codes, exit codes, pointers and identifiers, never Test-Json message text. No file is written.
#>

BeforeAll {
    $script:LibraryRoot = Join-Path -Path $PSScriptRoot -ChildPath '../../../../.claude/lib'
    foreach ($name in 'DocsJson', 'DocsFinding', 'DocsSurface', 'DocsSchema', 'DocsProfile', 'DocsLedger', 'DocsLedgerRules', 'DocsParity', 'DocsEvidencePins', 'DocsStaleness', 'DocsReceipt', 'DocsValidation', 'DocsLedgerMutation', 'DocsCoverageReport', 'DocsLedgerCommands') {
        Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath "docs/$name.psm1") -Force -ErrorAction Stop
    }
    Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'DocsLedger.TestSupport.psm1') -Force -ErrorAction Stop
    . (Join-Path -Path $script:LibraryRoot -ChildPath 'docs/Invoke-DocsCommand.ps1')

    $script:Composed = Get-DocsLedgerTestSchemaSet
    $script:Actor = @{ kind = 'tool'; id = 'fixture-tool' }
    $script:IssuedAt = '2026-03-01T12:00:00Z'
    $script:Page = 'docs/reference/Cli.md'
    $script:ProfilePath = 'docs/documentation-estate/docs-profile.json'
    $script:LedgerPath = 'estate/docs-coverage-ledger.json'
    $script:MatrixPath = 'estate/docs-parity-matrix.json'
    $script:PinPath = 'estate/docs-evidence-pins.json'
    $script:Common = @('-ActorKind', 'tool', '-ActorId', 'fixture-tool')
    . (Join-Path -Path $PSScriptRoot -ChildPath 'DocsLedgerCommands.UpdateLedger.Helpers.ps1')
}

AfterAll {
    Remove-Module -Name 'Docs*', 'DiscoveryEncoding' -Force -ErrorAction SilentlyContinue
}

Describe 'update-ledger pin, unpin, set-dimension, sync-refs and the Write commit' {
    BeforeAll {
        $script:Snapshot = New-DocsLedgerTestSnapshot
        $script:Complete = Get-TestCompleteSet -Snapshot $script:Snapshot
        $script:Ids = $script:Complete.Ids
        $script:LimitId = @($script:Complete.View.PrecisionLimit.Keys)[0]
        $script:NewPage = 'docs/guides/New.md'
    }

    It 're-pins the same element and page under the same pin_id and clears staleness' {
        # Arrange: the pin of element 0 records a stale digest.
        $set = Get-TestCompleteSet -Snapshot $script:Snapshot
        $stale = @($set.PinSet['pins'] | Where-Object { $_['element_id'] -ceq $script:Ids[0] })[0]
        $stale['source_sha256'] = '0' * 64
        $stale['pinned_at'] = '2025-01-01T00:00:00Z'
        $test = New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $set)
        (Get-DocsStalePage -PinSet $set.PinSet -Element $set.View.Element).Count | Should -Be 1

        # Act
        $run = Invoke-TestUpdate -Argument @('-Operation', 'pin', '-Element', $script:Ids[0], '-Page', $script:Page, '-Claim', 'Describes the command.', '-Write') -Test $test

        # Assert
        $run.Outcome.ExitCode | Should -Be 0
        @($run.Result['writes'] | ForEach-Object { $_['path'] + ' ' + $_['status'] }) | Should -Be @("$($script:LedgerPath) skipped", "$($script:PinPath) updated", "$($script:MatrixPath) skipped")
        $pins = Get-TestWrittenDocument -Test $test -Path $script:PinPath
        $pins['pins'].Count | Should -Be 6
        $replaced = @($pins['pins'] | Where-Object { $_['element_id'] -ceq $script:Ids[0] })
        $replaced.Count | Should -Be 1
        $replaced[0]['pin_id'] | Should -BeExactly $stale['pin_id']
        $replaced[0]['source_sha256'] | Should -BeExactly $set.View.Element[$script:Ids[0]]['source_sha256']
        $replaced[0]['pinned_at'] | Should -BeExactly $script:IssuedAt
        $replaced[0]['revision'] | Should -BeExactly $set.View.Revision
        $replaced[0]['claim'] | Should -BeExactly 'Describes the command.'
        $replaced[0]['pinned_by']['id'] | Should -BeExactly 'fixture-tool'
        (Get-DocsStalePage -PinSet $pins -Element $set.View.Element).Count | Should -Be 0
        $run.Envelope['findings'].Count | Should -Be 0
    }

    It 'unpin removes the pin and its id from every row' {
        # Arrange: the accurate dimension of element 0 is not-assessed, so removing its pin introduces no error.
        $set = Get-TestCompleteSet -Snapshot $script:Snapshot
        $row = @($set.Matrix['rows'] | Where-Object { $_['element_id'] -ceq $script:Ids[0] })[0]
        $row['dimensions']['accurate']['state'] = 'not-assessed'
        $pinId = [string] $row['dimensions']['accurate']['evidence_pin_ids'][0]
        $test = New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $set)
        $missing = New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $set)

        # Act
        $run = Invoke-TestUpdate -Argument @('-Operation', 'unpin', '-Element', $script:Ids[0], '-Page', $script:Page, '-Write') -Test $test
        $missingRun = Invoke-TestUpdate -Argument @('-Operation', 'unpin', '-Element', $script:Ids[0], '-Page', $script:NewPage) -Test $missing

        # Assert
        $run.Outcome.ExitCode | Should -Be 0
        @($run.Result['writes'] | ForEach-Object { $_['path'] + ' ' + $_['status'] }) | Should -Be @("$($script:LedgerPath) skipped", "$($script:PinPath) updated", "$($script:MatrixPath) updated")
        $pins = Get-TestWrittenDocument -Test $test -Path $script:PinPath
        $pins['pins'].Count | Should -Be 5
        @($pins['pins'] | Where-Object { $_['pin_id'] -ceq $pinId }).Count | Should -Be 0
        $matrix = Get-TestWrittenDocument -Test $test -Path $script:MatrixPath
        $written = @($matrix['rows'] | Where-Object { $_['element_id'] -ceq $script:Ids[0] })[0]
        $written['dimensions']['accurate']['evidence_pin_ids'].Count | Should -Be 0
        @($matrix['rows'] | ForEach-Object { @($_['dimensions'].Values | ForEach-Object { $_['evidence_pin_ids'] }) } | Where-Object { $_ -ceq $pinId }).Count | Should -Be 0
        $missingRun.Outcome.ExitCode | Should -Be 1
        $missingRun.Envelope['findings'][0]['code'] | Should -BeExactly 'DOCS_UPDATE_TARGET_INVALID'
    }

    It 'set-dimension creates the row and derives evidence_pin_ids' {
        # Arrange: element 0 is also bound to a new page (its row missing) and pinned there.
        $set = Get-TestCompleteSet -Snapshot $script:Snapshot
        $element = $set.View.Element[$script:Ids[0]]
        $index = [Array]::IndexOf([string[]]@($set.Ledger['entries'] | ForEach-Object { $_['element_id'] }), $script:Ids[0])
        $set.Ledger['entries'][$index] = New-DocsLedgerEntry -Element $element -Disposition 'documented' -PageBinding @(@{ page_path = $script:Page; anchor = $null }, @{ page_path = $script:NewPage; anchor = $null }) -Actor $script:Actor
        $newPin = New-DocsEvidencePin -Element $element -PagePath $script:NewPage -Revision $set.View.Revision -PinnedAt $script:IssuedAt -Actor $script:Actor
        $set.PinSet['pins'] = [object[]](@($set.PinSet['pins']) + @($newPin))
        $set.Matrix['ledger_ref']['sha256'] = Get-DocsSha256Hex -Text (Get-TestText -Document $set.Ledger)
        $files = New-TestEstate -Snapshot $script:Snapshot -Set $set
        $files[$script:NewPage] = '# New'
        $test = New-DocsLedgerTestContext -File $files
        $update = New-DocsLedgerTestContext -File $files

        # Act
        $run = Invoke-TestUpdate -Argument @('-Operation', 'set-dimension', '-Element', $script:Ids[0], '-Page', $script:NewPage, '-Dimension', 'accurate', '-State', 'pass', '-Write') -Test $test
        $updateRun = Invoke-TestUpdate -Argument @('-Operation', 'set-dimension', '-Element', $script:Ids[0], '-Page', $script:Page, '-Dimension', 'example_present', '-State', 'fail', '-Rationale', 'No example.', '-Write') -Test $update

        # Assert
        $run.Outcome.ExitCode | Should -Be 0
        $run.Result['preexisting_errors'] | Should -Be 1 -Because 'the missing row was an error before the operation'
        @($run.Result['writes'] | ForEach-Object { $_['path'] + ' ' + $_['status'] }) | Should -Be @("$($script:LedgerPath) skipped", "$($script:PinPath) skipped", "$($script:MatrixPath) updated")
        $matrix = Get-TestWrittenDocument -Test $test -Path $script:MatrixPath
        $matrix['rows'].Count | Should -Be 7
        $created = @($matrix['rows'] | Where-Object { $_['element_id'] -ceq $script:Ids[0] -and $_['page_path'] -ceq $script:NewPage })
        $created.Count | Should -Be 1
        $created[0]['kind'] | Should -BeExactly $element['kind']
        $created[0]['dimensions']['accurate']['state'] | Should -BeExactly 'pass'
        $created[0]['dimensions']['accurate']['evidence_pin_ids'] | Should -Be @($newPin['pin_id'])
        @($created[0]['dimensions']['exists'], $created[0]['dimensions']['example_present'], $created[0]['dimensions']['owner_assigned'], $created[0]['dimensions']['diataxis_mode'] | ForEach-Object { $_['state'] } | Sort-Object -Unique) | Should -Be @('not-assessed')
        (Test-DocsArtifactText -ArtifactKind 'docs-parity-matrix' -JsonText ([System.Text.Encoding]::UTF8.GetString($test.Files[$script:MatrixPath])) -ComposedSchemaSet $script:Composed).Count | Should -Be 0
        $updateRun.Outcome.ExitCode | Should -Be 0
        $updated = @((Get-TestWrittenDocument -Test $update -Path $script:MatrixPath)['rows'] | Where-Object { $_['element_id'] -ceq $script:Ids[0] -and $_['page_path'] -ceq $script:Page })[0]
        $updated['dimensions']['example_present']['state'] | Should -BeExactly 'fail'
        $updated['dimensions']['example_present']['rationale'] | Should -BeExactly 'No example.'
        $updated['dimensions']['accurate']['state'] | Should -BeExactly 'pass' -Because 'the other dimensions keep their state'
    }

    It 'sync-refs refreshes analysis_method and sets both refs' {
        # Arrange: stale references and a flipped analysis method.
        $set = Get-TestCompleteSet -Snapshot $script:Snapshot
        $set.Ledger['snapshot_ref']['sha256'] = 'b' * 64
        $set.Ledger['entries'][0]['analysis_method'] = $(if ($set.Ledger['entries'][0]['analysis_method'] -ceq 'native') { 'scanner' } else { 'native' })
        $set.Matrix['snapshot_ref']['sha256'] = 'c' * 64
        $set.Matrix['ledger_ref']['sha256'] = 'd' * 64
        $test = New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $set)

        # Act
        $run = Invoke-TestUpdate -Argument @('-Operation', 'sync-refs', '-Write') -Test $test

        # Assert
        $run.Outcome.ExitCode | Should -Be 0
        $run.Result['preexisting_errors'] | Should -Be 0
        @($run.Result['writes'] | ForEach-Object { $_['path'] + ' ' + $_['status'] }) | Should -Be @("$($script:LedgerPath) updated", "$($script:PinPath) skipped", "$($script:MatrixPath) updated")
        $ledgerBytes = $test.Files[$script:LedgerPath]
        $ledger = Get-TestWrittenDocument -Test $test -Path $script:LedgerPath
        $ledger['snapshot_ref']['sha256'] | Should -BeExactly $set.View.Sha256
        $ledger['entries'][0]['analysis_method'] | Should -BeExactly $set.View.Element[$ledger['entries'][0]['element_id']]['analysis_method']
        $matrix = Get-TestWrittenDocument -Test $test -Path $script:MatrixPath
        $matrix['snapshot_ref']['sha256'] | Should -BeExactly $set.View.Sha256
        $matrix['ledger_ref']['sha256'] | Should -BeExactly (Get-DocsBytesSha256Hex -Bytes $ledgerBytes) -Because 'ledger_ref pins the ledger bytes as written'
        $run.Envelope['findings'].Count | Should -Be 0 -Because 'sync-refs resolves the reference warnings and introduces none'
    }

    It 'rejects pin, unpin and set-dimension on a precision-limit id' {
        foreach ($arguments in @(
                @('-Operation', 'pin', '-Element', $script:LimitId, '-Page', $script:Page),
                @('-Operation', 'unpin', '-Element', $script:LimitId, '-Page', $script:Page),
                @('-Operation', 'set-dimension', '-Element', $script:LimitId, '-Page', $script:Page, '-Dimension', 'exists', '-State', 'pass')
            )) {
            # Arrange
            $test = New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $script:Complete)

            # Act
            $run = Invoke-TestUpdate -Argument ($arguments + @('-Write')) -Test $test

            # Assert
            $run.Outcome.ExitCode | Should -Be 1 -Because ($arguments -join ' ')
            $run.Envelope['findings'].Count | Should -Be 1
            $run.Envelope['findings'][0]['code'] | Should -BeExactly 'DOCS_UPDATE_TARGET_INVALID'
            $run.Envelope['findings'][0]['related_ids'] | Should -Be @($script:LimitId)
            Get-TestWriteCallCount -Test $test | Should -Be 0
        }
    }
}
