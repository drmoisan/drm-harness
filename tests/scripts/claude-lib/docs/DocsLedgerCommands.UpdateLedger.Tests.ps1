#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Unit tests for the update-ledger subcommand of .claude/lib/docs/DocsLedgerCommands.psm1
    (the DocsLedgerCommands suite family).

.DESCRIPTION
    Runs update-ledger through Invoke-DocsCommandCli over the recording in-memory context of
    DocsLedger.TestSupport.psm1: dry-run planning, set-disposition (element and precision
    limit), remove-entry, the newly-introduced rule, pin, unpin, set-dimension, sync-refs, the
    -Write commit path, conflicts and failures, envelopes and the text summary. Assertions use
    codes, exit codes, pointers and identifiers, never Test-Json message text. No file is written.

    This file holds the first set-disposition cases. The other cases are in
    DocsLedgerCommands.UpdateLedger.RemoveEntry.Tests.ps1,
    DocsLedgerCommands.UpdateLedger.PinsAndDimensions.Tests.ps1, and
    DocsLedgerCommands.UpdateLedger.WriteCommit.Tests.ps1 (issue #1376). The fixture functions are in
    DocsLedgerCommands.UpdateLedger.Helpers.ps1.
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

Describe 'update-ledger set-disposition and remove-entry' {
    BeforeAll {
        $script:Snapshot = New-DocsLedgerTestSnapshot
        $script:Complete = Get-TestCompleteSet -Snapshot $script:Snapshot
        $script:Ids = $script:Complete.Ids
        $script:LimitId = @($script:Complete.View.PrecisionLimit.Keys)[0]
        $script:DiagnosticId = $script:Complete.View.PrecisionLimit[$script:LimitId]['DiagnosticId']
    }

    It 'plans the ledger write and makes no WriteText call without Write' {
        # Arrange
        $test = New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $script:Complete)

        # Act
        $run = Invoke-TestUpdate -Argument @('-Operation', 'set-disposition', '-Element', $script:Ids[0], '-Disposition', 'excluded', '-Rationale', 'Internal.') -Test $test

        # Assert
        $run.Outcome.ExitCode | Should -Be 0
        Get-TestWriteCallCount -Test $test | Should -Be 0
        $run.Result['dry_run'] | Should -BeTrue
        $run.Result['preexisting_errors'] | Should -Be 0
        @($run.Result['writes'] | ForEach-Object { $_['path'] + ' ' + $_['status'] }) | Should -Be @("$($script:LedgerPath) planned", "$($script:PinPath) planned", "$($script:MatrixPath) planned") -Because 'the dropped binding also changes the pins and the matrix; writes are sorted by path'
        $run.Result['writes'][0]['artifact_kind'] | Should -BeExactly 'docs-coverage-ledger'
        $run.Result['writes'][0]['artifact_id'] | Should -BeExactly $script:Complete.Ledger['id']
        $run.Result['writes'][0]['sha256'] | Should -Match '^[0-9a-f]{64}$'
        @($run.Envelope['findings'] | ForEach-Object { $_['code'] + ' ' + $_['severity'] }) | Should -Be @('DOCS_MATRIX_LEDGER_REF warning') -Because 'the planned ledger text leaves the matrix ledger_ref stale until sync-refs'
        $unchanged = Invoke-TestUpdate -Argument @('-Operation', 'set-disposition', '-Element', $script:Ids[0], '-Disposition', 'documented', '-Page', $script:Page) -Test (New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $script:Complete))
        @($unchanged.Result['writes'] | ForEach-Object { $_['status'] }) | Should -Be @('skipped', 'skipped', 'skipped') -Because 'an identical entry changes no document'
    }

    It 'records analysis_method from the current element' {
        # Arrange
        $test = New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $script:Complete)
        $scanner = @($script:Ids | Where-Object { $script:Complete.View.Element[$_]['analysis_method'] -ceq 'scanner' })[0]

        # Act
        $run = Invoke-TestUpdate -Argument @('-Operation', 'set-disposition', '-Element', $scanner, '-Disposition', 'excluded', '-Rationale', 'Internal.', '-Write') -Test $test

        # Assert
        $run.Outcome.ExitCode | Should -Be 0
        $ledger = Get-TestWrittenDocument -Test $test -Path $script:LedgerPath
        $entry = @($ledger['entries'] | Where-Object { $_['element_id'] -ceq $scanner })[0]
        $entry['analysis_method'] | Should -BeExactly 'scanner'
        $entry['kind'] | Should -BeExactly $script:Complete.View.Element[$scanner]['kind']
        $entry['disposition'] | Should -BeExactly 'excluded'
        $entry['rationale'] | Should -BeExactly 'Internal.'
        $entry['updated_by']['id'] | Should -BeExactly 'fixture-tool'
        $entry['page_bindings'].Count | Should -Be 0
        (Test-DocsArtifactText -ArtifactKind 'docs-coverage-ledger' -JsonText ([System.Text.Encoding]::UTF8.GetString($test.Files[$script:LedgerPath])) -ComposedSchemaSet $script:Composed).Count | Should -Be 0
    }

    It 'removes matrix rows and pins of a dropped binding' {
        # Arrange
        $test = New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $script:Complete)
        $anchorTest = New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $script:Complete)

        # Act
        $run = Invoke-TestUpdate -Argument @('-Operation', 'set-disposition', '-Element', $script:Ids[1], '-Disposition', 'excluded', '-Rationale', 'Internal.', '-Write') -Test $test
        $anchorRun = Invoke-TestUpdate -Argument @('-Operation', 'set-disposition', '-Element', $script:Ids[1], '-Disposition', 'documented', '-Page', $script:Page, '-Page', 'docs/guides/Other.md#intro', '-Write') -Test $anchorTest

        # Assert
        $run.Outcome.ExitCode | Should -Be 0
        $matrix = Get-TestWrittenDocument -Test $test -Path $script:MatrixPath
        @($matrix['rows'] | Where-Object { $_['element_id'] -ceq $script:Ids[1] }).Count | Should -Be 0
        $matrix['rows'].Count | Should -Be 5
        $pins = Get-TestWrittenDocument -Test $test -Path $script:PinPath
        @($pins['pins'] | Where-Object { $_['element_id'] -ceq $script:Ids[1] }).Count | Should -Be 0
        $pins['pins'].Count | Should -Be 5
        @((Get-TestWrittenDocument -Test $test -Path $script:LedgerPath)['entries'] | Where-Object { $_['element_id'] -ceq $script:Ids[1] })[0]['page_bindings'].Count | Should -Be 0
        @($run.Envelope['findings'] | ForEach-Object { $_['code'] } | Sort-Object -Unique) | Should -Be @('DOCS_MATRIX_LEDGER_REF') -Because 'the changed ledger text makes the matrix ledger_ref a newly-introduced warning'
        $anchorRun.Outcome.ExitCode | Should -Be 0
        @($anchorRun.Result['writes'] | ForEach-Object { $_['path'] + ' ' + $_['status'] }) | Should -Be @("$($script:LedgerPath) updated", "$($script:PinPath) skipped", "$($script:MatrixPath) skipped") -Because 'a kept binding drops no row or pin'
        $entry = @((Get-TestWrittenDocument -Test $anchorTest -Path $script:LedgerPath)['entries'] | Where-Object { $_['element_id'] -ceq $script:Ids[1] })[0]
        @($entry['page_bindings'] | ForEach-Object { $_['page_path'] }) | Should -Be @('docs/guides/Other.md', $script:Page)
        $entry['page_bindings'][0]['anchor'] | Should -BeExactly 'intro'
        $null -eq $entry['page_bindings'][1]['anchor'] | Should -BeTrue
    }

    It 'exits 1 naming the missing rationale for excluded and writes nothing' {
        # Arrange
        $test = New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $script:Complete)

        # Act
        $run = Invoke-TestUpdate -Argument @('-Operation', 'set-disposition', '-Element', $script:Ids[0], '-Disposition', 'excluded', '-Write') -Test $test

        # Assert
        $run.Outcome.ExitCode | Should -Be 1
        $finding = Get-TestCode -Finding $run.Envelope['findings'] -Code 'DOCS_LEDGER_RATIONALE_REQUIRED'
        $finding.Count | Should -Be 1
        $finding[0]['related_ids'] | Should -Be @($script:Ids[0])
        $finding[0]['pointer'] | Should -Match '^/entries/[0-9]+/rationale$'
        @($run.Envelope['findings'] | ForEach-Object { $_['severity'] } | Sort-Object -Unique) | Should -Be @('error') -Because 'only the newly-introduced errors are returned'
        $null -eq $run.Result | Should -BeTrue
        Get-TestWriteCallCount -Test $test | Should -Be 0
    }

    It 'exits 1 naming the missing owner or target for deferred' {
        # Act
        $noOwner = Invoke-TestUpdate -Argument @('-Operation', 'set-disposition', '-Element', $script:Ids[0], '-Disposition', 'deferred', '-Target', 'Later') -Test (New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $script:Complete))
        $noTarget = Invoke-TestUpdate -Argument @('-Operation', 'set-disposition', '-Element', $script:Ids[0], '-Disposition', 'deferred', '-Owner', 'docs-team') -Test (New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $script:Complete))
        $neither = Invoke-TestUpdate -Argument @('-Operation', 'set-disposition', '-Limit', $script:DiagnosticId, '-Disposition', 'deferred') -Test (New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $script:Complete))

        # Assert
        $noOwner.Outcome.ExitCode | Should -Be 1
        (Get-TestCode -Finding $noOwner.Envelope['findings'] -Code 'DOCS_LEDGER_OWNER_REQUIRED').Count | Should -Be 1
        (Get-TestCode -Finding $noOwner.Envelope['findings'] -Code 'DOCS_LEDGER_TARGET_REQUIRED').Count | Should -Be 0
        (Get-TestCode -Finding $noOwner.Envelope['findings'] -Code 'DOCS_LEDGER_OWNER_REQUIRED')[0]['related_ids'] | Should -Be @($script:Ids[0])
        $noTarget.Outcome.ExitCode | Should -Be 1
        (Get-TestCode -Finding $noTarget.Envelope['findings'] -Code 'DOCS_LEDGER_TARGET_REQUIRED').Count | Should -Be 1
        (Get-TestCode -Finding $noTarget.Envelope['findings'] -Code 'DOCS_LEDGER_OWNER_REQUIRED').Count | Should -Be 0
        $neither.Outcome.ExitCode | Should -Be 1
        (Get-TestCode -Finding $neither.Envelope['findings'] -Code 'DOCS_LEDGER_OWNER_REQUIRED').Count | Should -Be 1
        (Get-TestCode -Finding $neither.Envelope['findings'] -Code 'DOCS_LEDGER_TARGET_REQUIRED').Count | Should -Be 1
        (Get-TestCode -Finding $neither.Envelope['findings'] -Code 'DOCS_LEDGER_OWNER_REQUIRED')[0]['related_ids'] | Should -Be @($script:LimitId)
    }
}
