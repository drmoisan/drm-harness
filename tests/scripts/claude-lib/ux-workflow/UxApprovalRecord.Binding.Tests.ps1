#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Binding, reuse, and order tests of Test-UxApprovalRecord (issue #1326, schema S3).
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-workflow/UxWorkflow.psm1') -Force -ErrorAction Stop
    . (Join-Path $PSScriptRoot 'UxWorkflow.Fixtures.ps1')
}

AfterAll {
    Remove-Module -Name UxWorkflow -Force -ErrorAction SilentlyContinue
}

Describe 'UxApprovalRecord binding' {
    Context 'binding' {
        It 'valid-record-<_>' -ForEach 'G1', 'G2', 'G3', 'G4' {
            $result = Invoke-UxFixtureRecordCheck -Run (Get-UxFixtureRun -Approved $_) -Gate $_
            $result.Valid | Should -BeTrue -Because $result.Detail
            $result.ReasonCode | Should -BeNullOrEmpty
            $result.Detail | Should -Not -BeNullOrEmpty
        }

        # Rows that stay valid after an edit of the record before its receipt is built.
        It '<Id>' -ForEach @(
            @{ Id = 'valid-fixture-record'; Edit = @{} }
            @{ Id = 'valid-schema-version-one-point-zero'; Edit = @{ schema_version = [double] 1.0 } }
            @{ Id = 'valid-option-no-break-space'; Edit = @{ option = "$([char]0xA0)" }; Override = @{ ExpectedOption = "$([char]0xA0)" } }
            @{ Id = 'valid-record-without-fixture-marker'; Edit = @{ fixture = '$REMOVED' }; Override = @{ AllowFixture = $false } }
            @{ Id = 'approved-at-equals-recorded-valid'; Edit = @{ approved_at = '2026-12-31T00:00:00Z' } }
            @{ Id = 'valid-after-expiry-without-at-record-time'; Edit = @{}; Clock = '2027-01-31T00:00:00Z' }
            @{ Id = 'at-record-time-one-second-before'; Edit = @{}; Clock = '2026-12-31T00:29:59Z'; Override = @{ AtRecordTime = $true } }
        ) {
            # Arrange
            $run = Get-UxFixtureRun
            $null = Edit-UxFixture -InputObject $run.Record.G1 -Edit $Edit
            $run.Receipt.G1 = Get-UxFixtureReceipt -Record $run.Record.G1
            $arguments = if ($_.ContainsKey('Override')) { $_.Override.Clone() } else { @{} }
            if ($_.ContainsKey('Clock')) { $arguments.Clock = Get-UxFixtureClock -At $_.Clock }

            # Act
            $result = Invoke-UxFixtureRecordCheck -Run $run -Override $arguments

            # Assert
            $result.Valid | Should -BeTrue -Because $result.Detail
        }

        # Edit changes the record after its receipt was built, Receipt changes only the receipt.
        It '<RejectionId>' -ForEach @(
            @{ RejectionId = 'fixture-not-allowed'; Code = 'FIXTURE_NOT_ALLOWED'; Override = @{ AllowFixture = $false } }
            @{ RejectionId = 'source-recommendation'; Code = 'SOURCE_NOT_OWNER_RECEIPT'; Edit = @{ source = 'recommendation' } }
            @{ RejectionId = 'source-directive'; Code = 'SOURCE_NOT_OWNER_RECEIPT'; Edit = @{ source = 'directive' } }
            @{ RejectionId = 'source-validator'; Code = 'SOURCE_NOT_OWNER_RECEIPT'; Edit = @{ source = 'validator' } }
            @{ RejectionId = 'source-hash_only'; Code = 'SOURCE_NOT_OWNER_RECEIPT'; Edit = @{ source = 'hash_only' } }
            @{ RejectionId = 'source-case-variant'; Code = 'SOURCE_NOT_OWNER_RECEIPT'; Edit = @{ source = 'Owner_Receipt' } }
            @{ RejectionId = 'scope-mismatch-repository'; Code = 'SCOPE_MISMATCH'; Override = @{ ExpectedRepository = 'fixture-owner/fixture-other' } }
            @{ RejectionId = 'scope-mismatch-repository-case-variant'; Code = 'SCOPE_MISMATCH'; Override = @{ ExpectedRepository = 'Fixture-owner/fixture-app' } }
            @{ RejectionId = 'scope-mismatch-workflow-slug'; Code = 'SCOPE_MISMATCH'; Override = @{ ExpectedWorkflowSlug = 'fixture-other' } }
            @{ RejectionId = 'gate-mismatch-expected'; Code = 'GATE_MISMATCH'; Override = @{ ExpectedGate = 'G2' } }
            @{ RejectionId = 'gate-mismatch-manifest-name'; Code = 'GATE_MISMATCH'; Override = @{ ManifestPath = '.dev/ux/fixture-checkout/approvals/G2-1.manifest.json' } }
            @{ RejectionId = 'manifest-name-sequence-zero'; Code = 'GATE_MISMATCH'; Override = @{ ManifestPath = '.dev/ux/fixture-checkout/approvals/G1-0.manifest.json' } }
            @{ RejectionId = 'manifest-name-without-sequence'; Code = 'GATE_MISMATCH'; Override = @{ ManifestPath = '.dev/ux/fixture-checkout/approvals/G1.manifest.json' } }
            @{ RejectionId = 'option-mismatch-revised'; Code = 'OPTION_MISMATCH'; Edit = @{ candidate_lineage = @('fixture-option-b-r1') }; Override = @{ ExpectedOption = 'fixture-option-b-r1' } }
            @{ RejectionId = 'option-mismatch-combined'; Code = 'OPTION_MISMATCH'; Edit = @{ candidate_lineage = @('fixture-option-a', 'fixture-option-b') }; Override = @{ ExpectedOption = 'fixture-option-a-b' } }
            @{ RejectionId = 'option-mismatch-case-variant'; Code = 'OPTION_MISMATCH'; Override = @{ ExpectedOption = 'Fixture-option-b' } }
            @{ RejectionId = 'receipt-reference-missing-absent'; Code = 'RECEIPT_REFERENCE_MISSING'; Edit = @{ receipt = '$REMOVED' } }
            @{ RejectionId = 'receipt-reference-missing-null'; Code = 'RECEIPT_REFERENCE_MISSING'; Edit = @{ receipt = $null } }
            @{ RejectionId = 'receipt-not-found'; Code = 'RECEIPT_NOT_FOUND'; Override = @{ ReceiptLookup = { $null } } }
            @{ RejectionId = 'receipt-mismatch-gate'; Code = 'RECEIPT_MISMATCH'; Receipt = @{ gate = 'G2' } }
            @{ RejectionId = 'receipt-mismatch-option'; Code = 'RECEIPT_MISMATCH'; Receipt = @{ option = 'fixture-option-a' } }
            @{ RejectionId = 'receipt-mismatch-option-case-variant'; Code = 'RECEIPT_MISMATCH'; Receipt = @{ option = 'Fixture-option-b' } }
            @{ RejectionId = 'receipt-mismatch-repository'; Code = 'RECEIPT_MISMATCH'; Receipt = @{ repository = 'fixture-owner/fixture-other' } }
            @{ RejectionId = 'receipt-mismatch-workflow_slug'; Code = 'RECEIPT_MISMATCH'; Receipt = @{ workflow_slug = 'fixture-other' } }
            @{ RejectionId = 'receipt-mismatch-receipt_sha256'; Code = 'RECEIPT_MISMATCH'; Receipt = @{ receipt_sha256 = 'e' * 64 } }
            @{ RejectionId = 'receipt-mismatch-session'; Code = 'RECEIPT_MISMATCH'; Receipt = @{ session = 'fixture-session-9' } }
            @{ RejectionId = 'receipt-mismatch-recorded_at'; Code = 'RECEIPT_MISMATCH'; Receipt = @{ recorded_at = '2026-12-31T00:00:01Z' } }
            @{ RejectionId = 'receipt-mismatch-expires_at'; Code = 'RECEIPT_MISMATCH'; Receipt = @{ expires_at = '2026-12-31T00:30:01Z' } }
            @{ RejectionId = 'expired-approved-at-equals-expires'; Code = 'RECEIPT_EXPIRED'; Edit = @{ approved_at = '2026-12-31T00:30:00Z' } }
            @{ RejectionId = 'at-record-time-after-expiry'; Code = 'RECEIPT_EXPIRED'; Clock = '2026-12-31T00:30:01Z'; Override = @{ AtRecordTime = $true } }
            @{ RejectionId = 'at-record-time-clock-equals-expires'; Code = 'RECEIPT_EXPIRED'; Clock = '2026-12-31T00:30:00Z'; Override = @{ AtRecordTime = $true } }
            @{ RejectionId = 'manifest-missing'; Code = 'MANIFEST_MISSING'; File = @{ '.dev/ux/fixture-checkout/approvals/G1-1.manifest.json' = $null } }
            @{ RejectionId = 'manifest-hash-mismatch'; Code = 'MANIFEST_HASH_MISMATCH'; Edit = @{ manifest_sha256 = 'd' * 64 } }
            @{ RejectionId = 'manifest-stale-entry-changed'; Code = 'MANIFEST_STALE'; File = @{ '.dev/ux/fixture-checkout/evidence/fixture-G1.md' = 'changed' } }
            @{ RejectionId = 'manifest-stale-penpot-missing'; Code = 'MANIFEST_STALE'; File = @{ '.dev/ux/fixture-checkout/evidence/fixture-G1.png' = $null } }
        ) {
            # Arrange
            $row = $_
            $run = Get-UxFixtureRun -WithPenpot
            if ($row.ContainsKey('Edit')) { $null = Edit-UxFixture -InputObject $run.Record.G1 -Edit $row.Edit }
            $arguments = if ($row.ContainsKey('Override')) { $row.Override.Clone() } else { @{} }
            if ($row.ContainsKey('Receipt')) {
                $receipt = Edit-UxFixture -InputObject $run.Receipt.G1 -Edit $row.Receipt
                $arguments.ReceiptLookup = { $receipt }.GetNewClosure()
            }
            if ($row.ContainsKey('Clock')) { $arguments.Clock = Get-UxFixtureClock -At $row.Clock }
            if ($row.ContainsKey('File')) { foreach ($path in $row.File.Keys) { if ($null -eq $row.File[$path]) { $run.File.Remove($path) } else { $run.File[$path] = $row.File[$path] } } }

            # Act
            $result = Invoke-UxFixtureRecordCheck -Run $run -Override $arguments

            # Assert
            $result.Valid | Should -BeFalse
            $result.ReasonCode | Should -BeExactly $Code
            $result.Detail | Should -Not -BeNullOrEmpty
        }

        It 'manifest-malformed-stale' {
            # Arrange: the record holds the hash of a manifest file that breaks an S4 rule.
            $run = Get-UxFixtureRun
            $run.File[$run.ManifestPath.G1] = '{"schema_version": 1}'
            $run.Record.G1.manifest_sha256 = Get-UxApprovalManifestHash -ManifestPath $run.ManifestPath.G1 -ByteReader (Get-UxFixtureReader -File $run.File)

            # Act
            $result = Invoke-UxFixtureRecordCheck -Run $run

            # Assert
            $result.ReasonCode | Should -BeExactly 'MANIFEST_STALE'
            $result.Detail | Should -Match 'MANIFEST_MALFORMED'
        }

        It 'lookup-receives-sha-and-session' {
            $run = Get-UxFixtureRun
            $log = [System.Collections.Generic.List[string]]::new()
            $lookup = Get-UxFixtureLookup -Receipt $run.Receipt.G1 -Log $log
            (Invoke-UxFixtureRecordCheck -Run $run -Override @{ ReceiptLookup = $lookup }).Valid | Should -BeTrue
            $log | Should -Be @("$('1' * 64)|fixture-session-1")
        }

        It 'clock-read-only-at-record-time' {
            (Invoke-UxFixtureRecordCheck -Run (Get-UxFixtureRun) -Override @{ Clock = { throw 'the clock was read' } }).Valid | Should -BeTrue
        }

        It 'clock-without-time-throws' {
            { Invoke-UxFixtureRecordCheck -Run (Get-UxFixtureRun) -Override @{ Clock = { 'noon' }; AtRecordTime = $true } } | Should -Throw -ExpectedMessage '*-Clock*'
        }

        It 'clock-kind-<Id>' -ForEach @(
            @{ Id = 'unspecified-is-utc'; Clock = { [datetime]::new(2026, 12, 31, 0, 30, 0) } }
            @{ Id = 'local-is-converted'; Clock = { [datetime]::new(2026, 12, 31, 0, 30, 0, [System.DateTimeKind]::Utc).ToLocalTime() } }
            @{ Id = 'offset-is-converted'; Clock = { [datetimeoffset]::new(2026, 12, 31, 2, 30, 0, [timespan]::FromHours(2)) } }
        ) {
            (Invoke-UxFixtureRecordCheck -Run (Get-UxFixtureRun) -Override @{ Clock = $Clock; AtRecordTime = $true }).ReasonCode | Should -BeExactly 'RECEIPT_EXPIRED'
        }

        It 'record-read-with-converted-times' {
            # ConvertFrom-Json turns a timestamp string into a UTC DateTime; the record stays valid.
            $run = Get-UxFixtureRun
            $run.Record.G1 = ConvertTo-Json -InputObject $run.Record.G1 -Depth 12 | ConvertFrom-Json -AsHashtable
            $run.Record.G1.approved_at | Should -BeOfType [datetime]
            (Invoke-UxFixtureRecordCheck -Run $run).Valid | Should -BeTrue
        }

        It 'receipt-as-custom-object' {
            $run = Get-UxFixtureRun
            $receipt = [pscustomobject] $run.Receipt.G1
            (Invoke-UxFixtureRecordCheck -Run $run -Override @{ ReceiptLookup = { $receipt }.GetNewClosure() }).Valid | Should -BeTrue
        }
    }

    Context 'reuse' {
        BeforeAll {
            # Add the reused record and its manifest under another path and point the entry at it.
            # The original paths stay, because the in-memory table ignores key case.
            function Copy-UxReusedRecord {
                param([string] $Path)

                $script:Run.File[$Path] = $script:Foundation.Record.G3
                $script:Run.File[($Path -creplace '\.json\z', '.manifest.json')] = $script:Foundation.File[$script:Foundation.ManifestPath.G3]
                $script:Entry.approval_record_path = $Path
            }
        }

        BeforeEach {
            # A second workflow, fixture-foundation, holds the approved G3 record that is reused.
            $script:Run = Get-UxFixtureRun -Approved G3
            $script:Foundation = Get-UxFixtureRun -Approved G3 -Slug fixture-foundation
            $script:RecordPath = '.dev/ux/fixture-foundation/approvals/G3-1.json'
            foreach ($path in $script:Foundation.File.Keys) { $script:Run.File[$path] = $script:Foundation.File[$path] }
            $script:Entry = @{ workflow_slug = 'fixture-foundation'; gate = 'G3'; approval_record_path = $script:RecordPath; manifest_sha256 = $script:Foundation.Record.G3.manifest_sha256 }
            $script:Run.Record.G3.reuses = @($script:Entry)
        }

        It 'valid' {
            $result = Invoke-UxFixtureRecordCheck -Run $script:Run -Gate G3
            $result.Valid | Should -BeTrue -Because $result.Detail
        }

        It 'reused-fixture-with-allow-fixture-valid' {
            # Counterpart of reused-fixture-without-allow-fixture: only the switch differs.
            $script:Run.Record.G3.Remove('fixture')
            $result = Invoke-UxFixtureRecordCheck -Run $script:Run -Gate G3 -Override @{ AllowFixture = $true }
            $result.Valid | Should -BeTrue -Because $result.Detail
        }

        It 'reused-record-without-fixture-marker-valid' {
            # Without the switch, a synthetic reused record that has no fixture marker is accepted.
            $script:Run.Record.G3.Remove('fixture')
            $script:Foundation.Record.G3.Remove('fixture')
            $result = Invoke-UxFixtureRecordCheck -Run $script:Run -Gate G3 -Override @{ AllowFixture = $false }
            $result.Valid | Should -BeTrue -Because $result.Detail
        }

        It 'reused-approved-one-second-before-expiry-valid' {
            # The expiry is compared with approved_at, so a reuse check never reads the clock.
            $script:Foundation.Record.G3.approved_at = '2026-12-31T00:29:59Z'
            $result = Invoke-UxFixtureRecordCheck -Run $script:Run -Gate G3 -Override @{ Clock = { throw 'the clock was read' } }
            $result.Valid | Should -BeTrue -Because $result.Detail
        }

        It '<Id>' -ForEach @(
            @{ Id = 'reused-file-name-two-digit-sequence-valid'; ReusedPath = '.dev/ux/fixture-foundation/approvals/G3-10.json' }
            @{ Id = 'reused-file-name-backslash-path-valid'; ReusedPath = '.dev\ux\fixture-foundation\approvals\G3-1.json' }
        ) {
            Copy-UxReusedRecord -Path $ReusedPath
            $result = Invoke-UxFixtureRecordCheck -Run $script:Run -Gate G3
            $result.Valid | Should -BeTrue -Because $result.Detail
        }

        It '<Id>' -ForEach @(
            @{ Id = 'entry-hash-differs-from-record'; Arrange = { $script:Entry.manifest_sha256 = 'd' * 64 }; Match = 'another manifest hash' }
            @{ Id = 'manifest-bytes-changed'; Arrange = { $script:Run.File[$script:Foundation.ManifestPath.G3] = 'changed' }; Match = 'unreadable or changed' }
            @{ Id = 'manifest-unreadable'; Arrange = { $script:Run.File.Remove($script:Foundation.ManifestPath.G3) }; Match = 'unreadable or changed' }
            @{ Id = 'record-absent'; Arrange = { $script:Run.File.Remove($script:RecordPath) }; Match = 'is unreadable' }
            @{ Id = 'record-unparseable'; Arrange = { $script:Run.File[$script:RecordPath] = '{' }; Match = 'not a JSON object' }
            @{ Id = 'gate-differs'; Arrange = { $script:Foundation.Record.G3.gate = 'G2' }; Match = 'another gate' }
            @{ Id = 'workflow-slug-differs'; Arrange = { $script:Foundation.Record.G3.scope.workflow_slug = 'fixture-other' }; Match = 'another workflow' }
            @{ Id = 'reused-record-malformed'; Arrange = { $script:Foundation.Record.G3.option = '' }; Match = 'is malformed: option must be' }
            # The outer record has no fixture marker, so only the reused fixture record is rejected.
            @{ Id = 'reused-fixture-without-allow-fixture'; Arrange = { $script:Run.Record.G3.Remove('fixture') }; Override = @{ AllowFixture = $false }; Match = 'is a test fixture' }
            @{ Id = 'reused-source-recommendation'; Arrange = { $script:Foundation.Record.G3.source = 'recommendation' }; Match = 'not owner_receipt' }
            @{ Id = 'reused-source-case-variant'; Arrange = { $script:Foundation.Record.G3.source = 'Owner_Receipt' }; Match = 'not owner_receipt' }
            @{ Id = 'reused-receipt-absent'; Arrange = { $script:Foundation.Record.G3.Remove('receipt') }; Match = 'no receipt reference' }
            @{ Id = 'reused-receipt-null'; Arrange = { $script:Foundation.Record.G3.receipt = $null }; Match = 'no receipt reference' }
            @{ Id = 'reused-evidence-changed'; Arrange = { $script:Run.File['.dev/ux/fixture-foundation/evidence/fixture-G3.md'] = 'changed' }; Match = 'unreadable or changed: ENTRY_HASH_MISMATCH .*fixture-G3\.md' }
            @{ Id = 'reused-evidence-deleted'; Arrange = { $script:Run.File.Remove('.dev/ux/fixture-foundation/evidence/fixture-G3.md') }; Match = 'unreadable or changed: ENTRY_MISSING .*fixture-G3\.md' }
            # The receipt of the reused record expires at 00:30:00Z.
            @{ Id = 'reused-approved-at-expiry'; Arrange = { $script:Foundation.Record.G3.approved_at = '2026-12-31T00:30:00Z' }; Match = 'approved_at is not earlier than receipt\.expires_at' }
            @{ Id = 'reused-approved-after-expiry'; Arrange = { $script:Foundation.Record.G3.approved_at = '2026-12-31T00:30:01Z' }; Match = 'approved_at is not earlier than receipt\.expires_at' }
            @{ Id = 'reused-file-name-other-gate'; Arrange = { Copy-UxReusedRecord -Path '.dev/ux/fixture-foundation/approvals/G1-1.json' }; Match = 'file name' }
            @{ Id = 'reused-file-name-sequence-zero'; Arrange = { Copy-UxReusedRecord -Path '.dev/ux/fixture-foundation/approvals/G3-0.json' }; Match = 'file name' }
            @{ Id = 'reused-file-name-without-sequence'; Arrange = { Copy-UxReusedRecord -Path '.dev/ux/fixture-foundation/approvals/G3.json' }; Match = 'file name' }
            @{ Id = 'reused-file-name-case-variant'; Arrange = { Copy-UxReusedRecord -Path '.dev/ux/fixture-foundation/approvals/g3-1.json' }; Match = 'file name' }
            @{ Id = 'reused-file-name-leading-zero'; Arrange = { Copy-UxReusedRecord -Path '.dev/ux/fixture-foundation/approvals/G3-01.json' }; Match = 'file name' }
            @{ Id = 'reused-file-name-with-prefix'; Arrange = { Copy-UxReusedRecord -Path '.dev/ux/fixture-foundation/approvals/fixture-G3-1.json' }; Match = 'file name' }
            @{ Id = 'reused-file-name-with-suffix'; Arrange = { Copy-UxReusedRecord -Path '.dev/ux/fixture-foundation/approvals/G3-1.json.json' }; Match = 'file name' }
            # Breaks both rules; the earlier receipt check decides.
            @{ Id = 'reused-receipt-absent-before-file-name'; Arrange = { $script:Foundation.Record.G3.Remove('receipt'); Copy-UxReusedRecord -Path '.dev/ux/fixture-foundation/approvals/G1-1.json' }; Match = 'no receipt reference' }
        ) {
            # Arrange
            & $Arrange
            $arguments = if ($_.ContainsKey('Override')) { $_.Override } else { @{} }

            # Act
            $result = Invoke-UxFixtureRecordCheck -Run $script:Run -Gate G3 -Override $arguments

            # Assert
            $result.ReasonCode | Should -BeExactly 'REUSE_INVALID'
            $result.Detail | Should -Match $Match
        }

        It 'does-not-satisfy-own-gate' {
            # The reuse entry is valid, but the new workflow's own gate has no receipt reference.
            $script:Run.Record.G3.Remove('receipt')
            (Invoke-UxFixtureRecordCheck -Run $script:Run -Gate G3).ReasonCode | Should -BeExactly 'RECEIPT_REFERENCE_MISSING'

            # The reused record itself is rejected for the new workflow.
            $script:Run.Record.G3 = $script:Foundation.Record.G3
            (Invoke-UxFixtureRecordCheck -Run $script:Run -Gate G3).ReasonCode | Should -BeExactly 'SCOPE_MISMATCH'
        }
    }

    Context 'order' {
        # Each row breaks the record for two adjacent codes; only the earlier code is returned.
        It '<Earlier>-before-<Later>' -ForEach @(
            @{ Earlier = 'RECORD_MALFORMED'; Later = 'FIXTURE_NOT_ALLOWED'; Edit = @{ option = '' }; Override = @{ AllowFixture = $false } }
            @{ Earlier = 'FIXTURE_NOT_ALLOWED'; Later = 'SOURCE_NOT_OWNER_RECEIPT'; Edit = @{ source = 'directive' }; Override = @{ AllowFixture = $false } }
            @{ Earlier = 'SOURCE_NOT_OWNER_RECEIPT'; Later = 'SCOPE_MISMATCH'; Edit = @{ source = 'directive' }; Override = @{ ExpectedRepository = 'fixture-owner/fixture-other' } }
            @{ Earlier = 'SCOPE_MISMATCH'; Later = 'GATE_MISMATCH'; Edit = @{}; Override = @{ ExpectedRepository = 'fixture-owner/fixture-other'; ExpectedGate = 'G2' } }
            @{ Earlier = 'GATE_MISMATCH'; Later = 'OPTION_MISMATCH'; Edit = @{}; Override = @{ ExpectedGate = 'G2'; ExpectedOption = 'fixture-option-a' } }
            @{ Earlier = 'OPTION_MISMATCH'; Later = 'RECEIPT_REFERENCE_MISSING'; Edit = @{ receipt = $null }; Override = @{ ExpectedOption = 'fixture-option-a' } }
            @{ Earlier = 'RECEIPT_REFERENCE_MISSING'; Later = 'RECEIPT_NOT_FOUND'; Edit = @{ receipt = $null }; Override = @{ ReceiptLookup = { $null } } }
            @{ Earlier = 'RECEIPT_NOT_FOUND'; Later = 'RECEIPT_MISMATCH'; Edit = @{ 'receipt.session' = 'fixture-session-9' }; Override = @{ ReceiptLookup = { $null } } }
            @{ Earlier = 'RECEIPT_MISMATCH'; Later = 'RECEIPT_EXPIRED'; Edit = @{ 'receipt.session' = 'fixture-session-9'; approved_at = '2026-12-31T00:30:00Z' }; Override = @{} }
            @{ Earlier = 'RECEIPT_EXPIRED'; Later = 'MANIFEST_MISSING'; Edit = @{ approved_at = '2026-12-31T00:30:00Z' }; Override = @{}; Removed = '.dev/ux/fixture-checkout/approvals/G1-1.manifest.json' }
            @{ Earlier = 'MANIFEST_MISSING'; Later = 'MANIFEST_HASH_MISMATCH'; Edit = @{ manifest_sha256 = 'd' * 64 }; Override = @{}; Removed = '.dev/ux/fixture-checkout/approvals/G1-1.manifest.json' }
            @{ Earlier = 'MANIFEST_HASH_MISMATCH'; Later = 'MANIFEST_STALE'; Edit = @{ manifest_sha256 = 'd' * 64 }; Override = @{}; Removed = '.dev/ux/fixture-checkout/evidence/fixture-G1.md' }
            @{ Earlier = 'MANIFEST_STALE'; Later = 'REUSE_INVALID'; Edit = @{ reuses = @(@{ workflow_slug = 'fixture-foundation'; gate = 'G3'; approval_record_path = 'fixture-absent.json'; manifest_sha256 = 'd' * 64 }) }; Override = @{}; Removed = '.dev/ux/fixture-checkout/evidence/fixture-G1.md' }
        ) {
            # Arrange
            $run = Get-UxFixtureRun
            $null = Edit-UxFixture -InputObject $run.Record.G1 -Edit $Edit
            if ($_.ContainsKey('Removed')) { $run.File.Remove($_.Removed) }

            # Act / Assert
            (Invoke-UxFixtureRecordCheck -Run $run -Override $Override).ReasonCode | Should -BeExactly $Earlier
        }
    }
}
