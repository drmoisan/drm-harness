#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Unit tests for the update-ledger subcommand of .claude/lib/docs/DocsLedgerCommands.psm1: the
    newly-introduced rule, the precision-limit entry, remove-entry, absent targets, and document creation
    (issue #1376).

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

Describe 'update-ledger set-disposition and remove-entry' {
    BeforeAll {
        $script:Snapshot = New-DocsLedgerTestSnapshot
        $script:Complete = Get-TestCompleteSet -Snapshot $script:Snapshot
        $script:Ids = $script:Complete.Ids
        $script:LimitId = @($script:Complete.View.PrecisionLimit.Keys)[0]
        $script:DiagnosticId = $script:Complete.View.PrecisionLimit[$script:LimitId]['DiagnosticId']
    }

    It 'exits 0 when only pre-existing errors for other elements exist and carries no error finding' {
        # Arrange: element 2 has no entry before the operation (DOCS_LEDGER_MISSING_DISPOSITION, and its row is unbound).
        $set = Get-TestCompleteSet -Snapshot $script:Snapshot
        $set.Ledger['entries'] = [object[]]@($set.Ledger['entries'] | Where-Object { $_['element_id'] -cne $script:Ids[2] })
        $test = New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $set)

        # Act
        $run = Invoke-TestUpdate -Argument @('-Operation', 'set-disposition', '-Element', $script:Ids[3], '-Disposition', 'excluded', '-Rationale', 'Internal.', '-Write') -Test $test
        $fixed = Invoke-TestUpdate -Argument @('-Operation', 'set-disposition', '-Element', $script:Ids[2], '-Disposition', 'documented', '-Page', $script:Page) -Test (New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $set))

        # Assert
        $run.Outcome.ExitCode | Should -Be 0
        $run.Result['preexisting_errors'] | Should -Be 2 -Because 'the missing disposition and the unbound row of element 2'
        @($run.Envelope['findings'] | Where-Object { $_['severity'] -ceq 'error' }).Count | Should -Be 0
        $run.Envelope['ok'] | Should -BeTrue
        Get-TestWriteCallCount -Test $test | Should -BeGreaterThan 0
        $fixed.Outcome.ExitCode | Should -Be 0 -Because 'recording the missing disposition introduces no new error'
        $fixed.Result['preexisting_errors'] | Should -Be 2
        @($fixed.Result['writes'] | ForEach-Object { $_['status'] }) | Should -Be @('planned', 'skipped', 'skipped')
    }

    It 'set-disposition Limit writes the deferred scanner entry and clears DOCS_LEDGER_LIMIT_UNRECORDED' {
        # Arrange: a ledger without the precision-limit entry.
        $set = Get-TestCompleteSet -Snapshot $script:Snapshot
        $set.Ledger['entries'] = [object[]]@($set.Ledger['entries'] | Where-Object { -not $_['extensions'].Contains('docs.precision-limit') })
        $test = New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $set)
        $before = Get-DocsLedgerFinding -Ledger $set.Ledger -SnapshotView $set.View
        (Get-TestCode -Finding $before -Code 'DOCS_LEDGER_LIMIT_UNRECORDED').Count | Should -Be 1

        # Act
        $run = Invoke-TestUpdate -Argument @('-Operation', 'set-disposition', '-Limit', $script:DiagnosticId, '-Disposition', 'deferred', '-Owner', 'scanner-team', '-Target', 'Native analyzer', '-Write') -Test $test

        # Assert
        $run.Outcome.ExitCode | Should -Be 0
        $run.Result['dry_run'] | Should -BeFalse
        @($run.Result['writes'] | Where-Object { $_['path'] -ceq $script:LedgerPath })[0]['status'] | Should -BeExactly 'updated'
        $ledger = Get-TestWrittenDocument -Test $test -Path $script:LedgerPath
        $entries = @($ledger['entries'] | Where-Object { $_['element_id'] -ceq $script:LimitId })
        $entries.Count | Should -Be 1
        $entries[0]['disposition'] | Should -BeExactly 'deferred'
        $entries[0]['analysis_method'] | Should -BeExactly 'scanner'
        $entries[0]['owner'] | Should -BeExactly 'scanner-team'
        $entries[0]['target'] | Should -BeExactly 'Native analyzer'
        $entries[0]['kind'] | Should -BeExactly 'cli-command'
        $entries[0]['element_id'] | Should -BeExactly (Get-DocsElementId -Kind 'cli-command' -Path 'src/app/Dynamic.ps1' -Declaration $script:DiagnosticId)
        $entries[0]['extensions']['docs.precision-limit']['analyzer_id'] | Should -BeExactly 'fixture-scanner'
        $entries[0]['extensions']['docs.precision-limit']['code'] | Should -BeExactly 'DOCS_SCANNER_DYNAMIC_COMMAND'
        $entries[0]['extensions']['docs.precision-limit']['diagnostic_id'] | Should -BeExactly $script:DiagnosticId
        $after = Get-DocsLedgerFinding -Ledger $ledger -SnapshotView $set.View
        (Get-TestCode -Finding $after -Code 'DOCS_LEDGER_LIMIT_UNRECORDED').Count | Should -Be 0
        (Test-DocsArtifactText -ArtifactKind 'docs-coverage-ledger' -JsonText ([System.Text.Encoding]::UTF8.GetString($test.Files[$script:LedgerPath])) -ComposedSchemaSet $script:Composed).Count | Should -Be 0
    }

    It 'remove-entry removes the entry, rows and pins' {
        # Arrange
        $test = New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $script:Complete)
        $limitTest = New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $script:Complete)

        # Act
        $run = Invoke-TestUpdate -Argument @('-Operation', 'remove-entry', '-Element', $script:Ids[4], '-Write') -Test $test
        $limitRun = Invoke-TestUpdate -Argument @('-Operation', 'remove-entry', '-Limit', $script:DiagnosticId, '-Write') -Test $limitTest

        # Assert
        $run.Outcome.ExitCode | Should -Be 1 -Because 'removing the entry of a current element introduces DOCS_LEDGER_MISSING_DISPOSITION'
        $run.Envelope['findings'][0]['code'] | Should -BeExactly 'DOCS_LEDGER_MISSING_DISPOSITION'
        Get-TestWriteCallCount -Test $test | Should -Be 0
        $limitRun.Outcome.ExitCode | Should -Be 1 -Because 'removing the limit entry introduces DOCS_LEDGER_LIMIT_UNRECORDED'
        $limitRun.Envelope['findings'][0]['code'] | Should -BeExactly 'DOCS_LEDGER_LIMIT_UNRECORDED'
    }

    It 'remove-entry removes the entry, rows and pins of an element that left the snapshot' {
        # Arrange: a snapshot without element 4 makes its entry an orphan; removing it introduces no error.
        $droppedKind = [string] $script:Complete.View.Element[$script:Ids[4]]['kind']
        $reduced = New-DocsLedgerTestSnapshot -Element @(foreach ($kind in Get-DocsElementKind) { if ($kind -cne $droppedKind) { New-DocsLedgerTestElement -Kind $kind } })
        $set = Get-TestCompleteSet -Snapshot $script:Snapshot
        $set.Ledger['snapshot_ref']['sha256'] = Get-DocsSha256Hex -Text (Get-TestText -Document $reduced)
        $test = New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $reduced -Set $set)
        $absentLimit = New-DocsLedgerTestSnapshot -Diagnostic @()
        $limitTest = New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $absentLimit -Set $script:Complete)

        # Act
        $run = Invoke-TestUpdate -Argument @('-Operation', 'remove-entry', '-Element', $script:Ids[4], '-Write') -Test $test
        $limitRun = Invoke-TestUpdate -Argument @('-Operation', 'remove-entry', '-Limit', $script:DiagnosticId, '-Write') -Test $limitTest

        # Assert
        $run.Outcome.ExitCode | Should -Be 0
        $ledger = Get-TestWrittenDocument -Test $test -Path $script:LedgerPath
        @($ledger['entries'] | Where-Object { $_['element_id'] -ceq $script:Ids[4] }).Count | Should -Be 0
        @((Get-TestWrittenDocument -Test $test -Path $script:MatrixPath)['rows'] | Where-Object { $_['element_id'] -ceq $script:Ids[4] }).Count | Should -Be 0
        @((Get-TestWrittenDocument -Test $test -Path $script:PinPath)['pins'] | Where-Object { $_['element_id'] -ceq $script:Ids[4] }).Count | Should -Be 0
        @($run.Result['writes'] | ForEach-Object { $_['status'] }) | Should -Be @('updated', 'updated', 'updated')
        $limitRun.Outcome.ExitCode | Should -Be 0
        @((Get-TestWrittenDocument -Test $limitTest -Path $script:LedgerPath)['entries'] | Where-Object { $_['element_id'] -ceq $script:LimitId }).Count | Should -Be 0
    }

    It 'exits 1 with DOCS_UPDATE_TARGET_INVALID for an absent element or limit' {
        # Arrange
        $unknown = 'cli-command-' + ('0' * 64)
        $cases = @(
            @('-Operation', 'set-disposition', '-Element', $unknown, '-Disposition', 'excluded', '-Rationale', 'x'),
            @('-Operation', 'set-disposition', '-Limit', ('diagnostic-' + ('0' * 64)), '-Disposition', 'deferred', '-Owner', 'o', '-Target', 't'),
            @('-Operation', 'set-disposition', '-Element', $script:LimitId, '-Disposition', 'excluded', '-Rationale', 'x'),
            @('-Operation', 'remove-entry', '-Element', $unknown),
            @('-Operation', 'remove-entry', '-Limit', ('diagnostic-' + ('0' * 64)))
        )

        foreach ($arguments in $cases) {
            $test = New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $script:Complete)

            # Act
            $run = Invoke-TestUpdate -Argument ($arguments + @('-Write')) -Test $test

            # Assert
            $run.Outcome.ExitCode | Should -Be 1 -Because ($arguments -join ' ')
            $run.Envelope['findings'].Count | Should -Be 1
            $run.Envelope['findings'][0]['code'] | Should -BeExactly 'DOCS_UPDATE_TARGET_INVALID'
            $null -eq $run.Result | Should -BeTrue
            Get-TestWriteCallCount -Test $test | Should -Be 0
        }
    }

    It 'creates a document with the 1020 header and a repository-derived id' {
        # Arrange: no ledger, matrix or pin collection exists.
        $test = New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot)

        # Act
        $run = Invoke-TestUpdate -Argument @('-Operation', 'set-disposition', '-Element', $script:Ids[0], '-Disposition', 'excluded', '-Rationale', 'Internal.', '-Write') -Test $test

        # Assert
        $run.Outcome.ExitCode | Should -Be 0
        @($run.Result['writes'] | ForEach-Object { $_['path'] + ' ' + $_['status'] }) | Should -Be @("$($script:LedgerPath) created") -Because 'an absent, unchanged matrix or pin collection is not created'
        @($test.CallLog | Where-Object { $_.Member -ceq 'WriteText' } | ForEach-Object { $_.Mode }) | Should -Be @('create')
        $ledger = Get-TestWrittenDocument -Test $test -Path $script:LedgerPath
        $ledger['$schema'] | Should -BeExactly 'urn:drm-copilot:docs:1.0.0:docs-coverage-ledger'
        $ledger['schema_version'] | Should -BeExactly '1.0.0'
        $ledger['artifact_kind'] | Should -BeExactly 'docs-coverage-ledger'
        $ledger['repository'] | Should -BeExactly 'fixture-repo'
        $ledger['id'] | Should -BeExactly (Get-DocsStableId -Prefix 'docs-coverage-ledger' -Value ([ordered]@{ repository = 'fixture-repo' }))
        $ledger['snapshot_ref']['sha256'] | Should -BeExactly $script:Complete.View.Sha256
        $ledger['entries'].Count | Should -Be 1
        $run.Result['writes'][0]['artifact_id'] | Should -BeExactly $ledger['id']
        (Test-DocsArtifactText -ArtifactKind 'docs-coverage-ledger' -JsonText ([System.Text.Encoding]::UTF8.GetString($test.Files[$script:LedgerPath])) -ComposedSchemaSet $script:Composed).Count | Should -Be 0
    }
}
