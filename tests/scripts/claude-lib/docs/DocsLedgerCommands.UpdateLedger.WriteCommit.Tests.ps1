#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Unit tests for the update-ledger subcommand of .claude/lib/docs/DocsLedgerCommands.psm1: the -Write
    commit path, conflicts and failures, envelopes, and the text summary (issue #1376).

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

    It 'writes only through Invoke-DocsArtifactWrite with Write' {
        # Arrange
        $test = New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $script:Complete)
        $dry = New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $script:Complete)

        # Act
        $run = Invoke-TestUpdate -Argument @('-Operation', 'set-disposition', '-Element', $script:Ids[0], '-Disposition', 'excluded', '-Rationale', 'Internal.', '-Write') -Test $test
        $dryRun = Invoke-TestUpdate -Argument @('-Operation', 'set-disposition', '-Element', $script:Ids[0], '-Disposition', 'excluded', '-Rationale', 'Internal.') -Test $dry

        # Assert: every WriteText call follows the boundary protocol (a digest re-read of the same path right before an overwrite).
        $run.Outcome.ExitCode | Should -Be 0
        $log = @($test.CallLog)
        $writes = @(0..($log.Count - 1) | Where-Object { $log[$_].Member -ceq 'WriteText' })
        $writes.Count | Should -Be 3
        foreach ($position in $writes) {
            $log[$position].Mode | Should -BeExactly 'overwrite'
            $log[$position - 1].Member | Should -BeExactly 'ReadBytes'
            $log[$position - 1].RelativePath | Should -BeExactly $log[$position].RelativePath
        }
        @($log | Where-Object { $_.Member -ceq 'WriteText' } | ForEach-Object { $_.RelativePath }) | Should -Be @($script:LedgerPath, $script:PinPath, $script:MatrixPath) -Because 'writes happen in ascending path order'
        $run.Result['dry_run'] | Should -BeFalse
        @($run.Result['writes'] | ForEach-Object { $_['status'] }) | Should -Be @('updated', 'updated', 'updated')
        $dryRun.Outcome.ExitCode | Should -Be 0
        Get-TestWriteCallCount -Test $dry | Should -Be 0
        @($dryRun.Result['writes'] | ForEach-Object { $_['status'] }) | Should -Be @('planned', 'planned', 'planned')
    }

    It 'exits 3 with one DOCS_CLI_RUNTIME naming the path on a digest conflict' {
        # Arrange: the matrix changes between the load and the digest re-read before its overwrite.
        $test = New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $script:Complete)
        $inner = $test.Context.ReadBytes
        $files = $test.Files
        $matrixPath = $script:MatrixPath
        $state = @{ Count = 0 }
        $test.Context.ReadBytes = {
            param($RelativePath)
            $bytes = & $inner $RelativePath
            if ([string] $RelativePath -ceq $matrixPath) {
                $state.Count++
                if ($state.Count -eq 1) { $files[$matrixPath] = [System.Text.Encoding]::UTF8.GetBytes('{"changed":true}') }
            }
            , $bytes
        }.GetNewClosure()

        # Act
        $run = Invoke-TestUpdate -Argument @('-Operation', 'set-disposition', '-Element', $script:Ids[0], '-Disposition', 'excluded', '-Rationale', 'Internal.', '-Write') -Test $test

        # Assert
        $run.Outcome.ExitCode | Should -Be 3
        $run.Envelope['findings'].Count | Should -Be 1
        $finding = $run.Envelope['findings'][0]
        $finding['code'] | Should -BeExactly 'DOCS_CLI_RUNTIME'
        $finding['artifact_path'] | Should -BeExactly $script:MatrixPath
        $finding['message'].Contains($script:MatrixPath, [System.StringComparison]::Ordinal) | Should -BeTrue
        $finding['message'].Contains('conflict', [System.StringComparison]::Ordinal) | Should -BeTrue
        $finding['related_paths'] | Should -Be @($script:LedgerPath, $script:PinPath, $script:MatrixPath) -Because 'the conflicting path and every path already written are listed'
        $null -eq $run.Envelope['result'] | Should -BeTrue
        @($test.WriteLog | ForEach-Object { $_.RelativePath }) | Should -Be @($script:LedgerPath, $script:PinPath) -Because 'earlier writes are not rolled back and the conflicting document is not written'
        $run.Outcome.Stderr | Should -Match 'exit 3 \(DOCS_CLI_RUNTIME\)'
    }

    It 'exits 3 for an injected write failure, an injected read failure and a non-UTC clock' {
        # Arrange
        $files = New-TestEstate -Snapshot $script:Snapshot -Set $script:Complete
        $writeFail = New-DocsLedgerTestContext -File $files -WriteTextFailure @{ $script:PinPath = 'disk full' }
        $readFail = New-DocsLedgerTestContext -File $files -ReadBytesFailure @{ 'estate/surface-inventory-snapshot.json' = 'permission denied' }
        $local = New-DocsLedgerTestContext -File $files -UtcNow ([datetime]::new(2026, 3, 1, 12, 0, 0, [System.DateTimeKind]::Local))
        $arguments = @('-Operation', 'set-disposition', '-Element', $script:Ids[0], '-Disposition', 'excluded', '-Rationale', 'Internal.', '-Write')

        # Act
        $writeRun = Invoke-TestUpdate -Argument $arguments -Test $writeFail
        $readRun = Invoke-TestUpdate -Argument $arguments -Test $readFail
        $clockRun = Invoke-TestUpdate -Argument $arguments -Test $local

        # Assert
        foreach ($run in @($writeRun, $readRun, $clockRun)) {
            $run.Outcome.ExitCode | Should -Be 3
            $run.Envelope['findings'].Count | Should -Be 1
            $run.Envelope['findings'][0]['code'] | Should -BeExactly 'DOCS_CLI_RUNTIME'
            $null -eq $run.Envelope['result'] | Should -BeTrue
        }
        $writeRun.Envelope['findings'][0]['message'].Contains('disk full', [System.StringComparison]::Ordinal) | Should -BeTrue
        $writeRun.Envelope['findings'][0]['related_paths'] | Should -Be @($script:LedgerPath, $script:PinPath) -Because 'the failed path and the path already written'
        @($writeFail.WriteLog | ForEach-Object { $_.RelativePath }) | Should -Be @($script:LedgerPath)
        $readRun.Envelope['findings'][0]['message'].Contains('permission denied', [System.StringComparison]::Ordinal) | Should -BeTrue
        $clockRun.Envelope['findings'][0]['message'].Contains('DOCS_CLOCK_NOT_UTC', [System.StringComparison]::Ordinal) | Should -BeTrue
        $local.CallLog.Count | Should -Be 0
    }

    It 'emits schema-valid byte-identical Json envelopes' {
        # Arrange
        $files = New-TestEstate -Snapshot $script:Snapshot -Set $script:Complete
        $cases = @(
            @{ Argument = @('-Operation', 'sync-refs'); Clock = [System.DateTimeKind]::Utc }
            @{ Argument = @('-Operation', 'set-disposition', '-Element', $script:Ids[0], '-Disposition', 'excluded'); Clock = [System.DateTimeKind]::Utc }
            @{ Argument = @('-Operation', 'pin', '-Element', $script:Ids[0]); Clock = [System.DateTimeKind]::Utc }
            @{ Argument = @('-Operation', 'sync-refs'); Clock = [System.DateTimeKind]::Local }
        )

        # Act and Assert
        $codes = foreach ($case in $cases) {
            $run = Invoke-TestUpdate -Argument $case.Argument -Test (New-DocsLedgerTestContext -File $files -UtcNow ([datetime]::new(2026, 3, 1, 12, 0, 0, $case.Clock)))
            (Test-DocsArtifactText -ArtifactKind 'docs-command-envelope' -JsonText $run.Outcome.Stdout -ComposedSchemaSet $script:Composed).Count | Should -Be 0 -Because ($case.Argument -join ' ')
            $run.Envelope['command'] | Should -BeExactly 'update-ledger'
            $run.Envelope['ok'] | Should -Be ($run.Outcome.ExitCode -eq 0)
            $run.Outcome.ExitCode
        }
        @($codes) | Should -Be @(0, 1, 2, 3)
        $first = Invoke-TestUpdate -Argument @('-Operation', 'pin', '-Element', $script:Ids[0], '-Page', $script:Page, '-Write') -Test (New-DocsLedgerTestContext -File $files)
        $second = Invoke-TestUpdate -Argument @('-Operation', 'pin', '-Element', $script:Ids[0], '-Page', $script:Page, '-Write') -Test (New-DocsLedgerTestContext -File $files)
        $first.Outcome.Stdout | Should -BeExactly $second.Outcome.Stdout
    }

    It 'prints the summary line without Json' {
        # Act
        $run = Invoke-TestUpdate -Argument @('-Operation', 'set-disposition', '-Element', $script:Ids[0], '-Disposition', 'excluded', '-Rationale', 'Internal.') -Test (New-DocsLedgerTestContext -File (New-TestEstate -Snapshot $script:Snapshot -Set $script:Complete)) -Text

        # Assert
        $lines = @($run.Outcome.Stdout.TrimEnd("`n") -split "`n")
        $lines[0] | Should -Match '^warning DOCS_MATRIX_LEDGER_REF estate/docs-parity-matrix.json/ledger_ref/sha256: '
        $lines | Should -Contain "planned $($script:LedgerPath)"
        $lines[-1] | Should -BeExactly 'update-ledger: exit=0 errors=0 warnings=1 infos=0'
        $run.Outcome.Stdout.Contains('{', [System.StringComparison]::Ordinal) | Should -BeFalse
    }
}
