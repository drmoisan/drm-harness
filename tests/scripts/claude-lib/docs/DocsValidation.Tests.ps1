#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Unit tests for .claude/lib/docs/DocsValidation.psm1.

.DESCRIPTION
    Covers the profile and ledger layers of Invoke-DocsValidation over in-memory inputs from
    DocsLedger.TestSupport.psm1: profile findings, the null receipt, absent inputs, schema
    findings, the revision rule, the unbounded finding set, the receipt defect guard and
    schema-valid receipts pinned to the revision. Assertions use codes, pointers, severities and
    identifiers, never Test-Json message text. No file is written.

    The matrix and docs-complete layers are in DocsValidation.MatrixAndComplete.Tests.ps1, and the fixture
    functions are in DocsValidation.Helpers.ps1 (issue #1376).
#>

BeforeAll {
    $script:LibraryRoot = Join-Path -Path $PSScriptRoot -ChildPath '../../../../.claude/lib'
    foreach ($name in 'DocsJson', 'DocsFinding', 'DocsSurface', 'DocsSchema', 'DocsProfile', 'DocsLedger', 'DocsLedgerRules', 'DocsParity', 'DocsEvidencePins', 'DocsStaleness', 'DocsReceipt', 'DocsValidation') {
        Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath "docs/$name.psm1") -Force -ErrorAction Stop
    }
    Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'DocsLedger.TestSupport.psm1') -Force -ErrorAction Stop

    $script:Composed = Get-DocsLedgerTestSchemaSet
    $script:Revision = '0123456789abcdef0123456789abcdef01234567'
    $script:IssuedAt = '2026-03-01T12:00:00Z'
    $script:ProfilePath = 'docs/documentation-estate/docs-profile.json'
    $script:Actor = @{ kind = 'tool'; id = 'fixture-tool' }
    $script:Utf8 = [System.Text.UTF8Encoding]::new($false)
    $script:Paths = @{
        'surface-inventory-snapshot' = 'estate/surface-inventory-snapshot.json'
        'docs-coverage-ledger'       = 'estate/docs-coverage-ledger.json'
        'docs-parity-matrix'         = 'estate/docs-parity-matrix.json'
        'docs-evidence-pin'          = 'estate/docs-evidence-pins.json'
    }
    . (Join-Path -Path $PSScriptRoot -ChildPath 'DocsValidation.Helpers.ps1')
}

AfterAll {
    Remove-Module -Name 'Docs*', 'DiscoveryEncoding' -Force -ErrorAction SilentlyContinue
}

Describe 'Invoke-DocsValidation profile and ledger layers' {
    BeforeAll {
        $script:Snapshot = New-DocsLedgerTestSnapshot
        $script:Ledger = Get-TestCompleteLedger -Snapshot $script:Snapshot
    }

    It 'profile mode returns ConvertFrom-DocsProfileText findings' {
        # Arrange
        $broken = New-DocsLedgerTestProfile
        $broken['documentation_roots'][0]['audience_ids'] = @('maintainers', 'auditors')

        # Act
        $result = Invoke-TestValidation -Mode 'profile' -Artifact (Get-TestArtifact -ProfileDocument $broken) -ProfileDocument $broken
        $clean = Invoke-TestValidation -Mode 'profile' -Artifact (Get-TestArtifact)

        # Assert
        $result.Ok | Should -BeFalse
        (Get-TestCode -Finding $result.Findings -Code 'DOCS_PROFILE_AUDIENCE_UNKNOWN').Count | Should -Be 1
        $result.Receipt['validation_result'] | Should -BeExactly 'fail'
        $result.Receipt['mode'] | Should -BeExactly 'profile'
        $result.Receipt['inputs'].Count | Should -Be 1
        $result.Receipt['inputs'][0]['artifact_kind'] | Should -BeExactly 'docs-profile'
        $clean.Ok | Should -BeTrue
        $clean.Findings.Count | Should -Be 0
        $clean.Receipt['inputs'].Count | Should -Be 0 -Because 'no artifact entry was supplied for the profile'
        $clean.Receipt['counts']['elements_total'] | Should -Be 0 -Because 'profile mode reads no snapshot'
    }

    It 'returns a null receipt when the profile does not load' {
        # Arrange
        $missing = New-DocsLedgerTestProfile
        $missing.Remove('audiences')

        # Act
        $schema = Invoke-TestValidation -Mode 'ledger' -Artifact (Get-TestArtifact -Snapshot $script:Snapshot -Ledger $script:Ledger) -ProfileDocument $missing
        $parse = Invoke-DocsValidation -Mode 'ledger' -Revision $script:Revision -IssuedAt $script:IssuedAt -ProfileText '{"id":' -ProfilePath $script:ProfilePath -Artifact (Get-TestArtifact) -PagePath @() -ComposedSchemaSet $script:Composed

        # Assert
        $null -eq $schema.Receipt | Should -BeTrue
        $schema.Ok | Should -BeFalse
        (Get-TestCode -Finding $schema.Findings -Code 'DOCS_SCHEMA_REQUIRED_MISSING').Count | Should -BeGreaterThan 0
        $null -eq $parse.Receipt | Should -BeTrue
        $parse.Findings[0]['code'] | Should -BeExactly 'DOCS_JSON_INVALID'
    }

    It 'reports DOCS_INPUT_UNREADABLE for an absent snapshot or ledger' {
        # Act
        $noSnapshot = Invoke-TestValidation -Mode 'ledger' -Artifact (Get-TestArtifact -Ledger $script:Ledger)
        $noLedger = Invoke-TestValidation -Mode 'ledger' -Artifact (Get-TestArtifact -Snapshot $script:Snapshot)
        $profileOnly = Invoke-TestValidation -Mode 'profile' -Artifact (Get-TestArtifact)

        # Assert
        $noSnapshot.Ok | Should -BeFalse
        $snapshotFinding = Get-TestCode -Finding $noSnapshot.Findings -Code 'DOCS_INPUT_UNREADABLE'
        $snapshotFinding.Count | Should -Be 1
        $snapshotFinding[0]['artifact_path'] | Should -BeExactly 'estate/surface-inventory-snapshot.json'
        $snapshotFinding[0]['severity'] | Should -BeExactly 'error'
        $noSnapshot.Receipt['inputs'].Count | Should -Be 1 -Because 'only the ledger was read'
        $ledgerFinding = Get-TestCode -Finding $noLedger.Findings -Code 'DOCS_INPUT_UNREADABLE'
        $ledgerFinding.Count | Should -Be 1
        $ledgerFinding[0]['artifact_path'] | Should -BeExactly 'estate/docs-coverage-ledger.json'
        $noLedger.Receipt['counts']['elements_total'] | Should -Be 6
        $noLedger.Receipt['counts']['undocumented'] | Should -Be 6
        $profileOnly.Ok | Should -BeTrue -Because 'profile mode needs no snapshot or ledger'
    }

    It 'reports schema findings for a schema-invalid ledger' {
        # Arrange
        $invalid = Get-TestCompleteLedger -Snapshot $script:Snapshot
        $invalid['entries'][0]['disposition'] = 'unknown'
        $badSnapshot = New-DocsLedgerTestSnapshot
        $badSnapshot.Remove('analyzers')

        # Act
        $result = Invoke-TestValidation -Mode 'ledger' -Artifact (Get-TestArtifact -Snapshot $script:Snapshot -Ledger $invalid)
        $snapshotResult = Invoke-TestValidation -Mode 'ledger' -Artifact (Get-TestArtifact -Snapshot $badSnapshot -Ledger $script:Ledger)

        # Assert
        $result.Ok | Should -BeFalse
        $schemaFinding = @($result.Findings | Where-Object { $_['code'].StartsWith('DOCS_SCHEMA_', [System.StringComparison]::Ordinal) })
        $schemaFinding.Count | Should -BeGreaterThan 0
        $schemaFinding[0]['artifact_path'] | Should -BeExactly 'estate/docs-coverage-ledger.json'
        (Get-TestCode -Finding $result.Findings -Code 'DOCS_LEDGER_MISSING_DISPOSITION').Count | Should -Be 0 -Because 'the ledger rules do not run over a schema-invalid ledger'
        $result.Receipt['counts']['by_disposition']['documented'] | Should -Be 0
        $snapshotResult.Ok | Should -BeFalse
        @($snapshotResult.Findings | Where-Object { $_['artifact_path'] -ceq 'estate/surface-inventory-snapshot.json' -and $_['code'].StartsWith('DOCS_SCHEMA_', [System.StringComparison]::Ordinal) }).Count | Should -BeGreaterThan 0
        $snapshotResult.Receipt['counts']['elements_total'] | Should -Be 0 -Because 'no view is built from a schema-invalid snapshot'
    }

    It 'reports DOCS_REVISION_MISMATCH for a differing non-null snapshot revision' {
        # Arrange
        $unpinned = New-DocsLedgerTestSnapshot -NoRevision

        # Act
        $mismatch = Invoke-TestValidation -Mode 'ledger' -Artifact (Get-TestArtifact -Snapshot $script:Snapshot -Ledger $script:Ledger) -Revision ('f' * 40)
        $longer = Invoke-TestValidation -Mode 'ledger' -Artifact (Get-TestArtifact -Snapshot $script:Snapshot -Ledger $script:Ledger) -Revision ($script:Revision + ('0' * 24))
        $same = Invoke-TestValidation -Mode 'ledger' -Artifact (Get-TestArtifact -Snapshot $script:Snapshot -Ledger $script:Ledger)
        $nullRevision = Invoke-TestValidation -Mode 'ledger' -Artifact (Get-TestArtifact -Snapshot $unpinned -Ledger (Get-TestCompleteLedger -Snapshot $unpinned)) -Revision ('f' * 40)

        # Assert
        $finding = Get-TestCode -Finding $mismatch.Findings -Code 'DOCS_REVISION_MISMATCH'
        $finding.Count | Should -Be 1
        $finding[0]['severity'] | Should -BeExactly 'error'
        $finding[0]['pointer'] | Should -BeExactly '/revision'
        $finding[0]['artifact_path'] | Should -BeExactly 'estate/surface-inventory-snapshot.json'
        $mismatch.Receipt['revision'] | Should -BeExactly ('f' * 40) -Because 'the receipt pins the validated revision'
        (Get-TestCode -Finding $longer.Findings -Code 'DOCS_REVISION_MISMATCH').Count | Should -Be 1 -Because 'a 64-character revision sharing the 40-character prefix is a different revision'
        (Get-TestCode -Finding $same.Findings -Code 'DOCS_REVISION_MISMATCH').Count | Should -Be 0
        $same.Ok | Should -BeTrue
        (Get-TestCode -Finding $nullRevision.Findings -Code 'DOCS_REVISION_MISMATCH').Count | Should -Be 0 -Because 'a null snapshot revision is not a mismatch in ledger mode'
        $nullRevision.Ok | Should -BeTrue
    }

    It 'fails validation_result on an error beyond the finding bound' {
        # Arrange: 101 analysis-method warnings on the ledger path sort before one error on the snapshot path.
        $elements = @(for ($index = 0; $index -lt 101; $index++) { New-DocsSurfaceElement -Kind 'public-symbol' -Path 'src/app/Many.psm1' -Declaration "function Get-Thing$index" -Name "Get-Thing$index" -AnalyzerId 'fixture-native' -AnalysisMethod 'native' -SourceText "function Get-Thing$index`n" -LineRange @(1, 1) })
        $snapshot = New-DocsLedgerTestSnapshot -Element $elements -Diagnostic @()
        $view = Get-TestView -Snapshot $snapshot
        $entries = @(foreach ($id in @($view.Element.Keys | Sort-Object)) { $entry = New-DocsLedgerTestEntry -Element $view.Element[$id]; $entry['analysis_method'] = 'scanner'; $entry })
        $ledger = New-DocsLedgerTestLedger -SnapshotSha256 $view.Sha256 -Entry $entries

        # Act
        $result = Invoke-TestValidation -Mode 'ledger' -Artifact (Get-TestArtifact -Snapshot $snapshot -Ledger $ledger) -Revision ('f' * 40)
        $bounded = Get-DocsOrderedFinding -Finding $result.Findings -Limit 100

        # Assert
        $result.Ok | Should -BeFalse
        $result.Receipt['validation_result'] | Should -BeExactly 'fail'
        $result.Findings.Count | Should -BeGreaterThan 101
        $result.Receipt['findings'].Count | Should -Be $result.Findings.Count -Because 'the receipt carries the unbounded ordered set'
        (Get-TestCode -Finding $result.Findings -Code 'FINDINGS_LIMIT').Count | Should -Be 0
        @($bounded | Where-Object { $_['severity'] -ceq 'error' -and $_['code'] -cne 'FINDINGS_LIMIT' }).Count | Should -Be 0 -Because 'the only error sorts beyond the default bound of 100'
        (Get-TestCode -Finding $result.Findings -Code 'DOCS_REVISION_MISMATCH').Count | Should -Be 1
        Get-TestReceiptFindingCount -Receipt $result.Receipt | Should -Be 0
    }

    It 'raises the receipt defect guard for a receipt that fails its schema' {
        # Act and Assert
        { Invoke-TestValidation -Mode 'ledger' -Artifact (Get-TestArtifact -Snapshot $script:Snapshot -Ledger $script:Ledger) -Revision 'not-a-revision' } | Should -Throw -ExpectedMessage 'DOCS_RECEIPT_INVALID*'
        { Invoke-TestValidation -Mode 'other' -Artifact (Get-TestArtifact) } | Should -Throw -ExpectedMessage 'DOCS_VALIDATION_INPUT_INVALID*'
    }

    It 'returns a schema-valid receipt pinned to the revision in profile and ledger modes on pass and fail' {
        # Arrange
        $broken = New-DocsLedgerTestProfile
        $broken['documentation_roots'][0]['audience_ids'] = @('maintainers', 'auditors')
        $incomplete = New-DocsLedgerTestLedger -SnapshotSha256 ('a' * 64) -Entry @()
        $revision = 'f' * 64

        # Act
        $profilePass = Invoke-TestValidation -Mode 'profile' -Artifact (Get-TestArtifact -ProfileDocument (New-DocsLedgerTestProfile)) -Revision $revision
        $profileFail = Invoke-TestValidation -Mode 'profile' -Artifact (Get-TestArtifact -ProfileDocument $broken) -ProfileDocument $broken -Revision $revision
        $ledgerPass = Invoke-TestValidation -Mode 'ledger' -Artifact (Get-TestArtifact -Snapshot $script:Snapshot -Ledger $script:Ledger -ProfileDocument (New-DocsLedgerTestProfile))
        $ledgerFail = Invoke-TestValidation -Mode 'ledger' -Artifact (Get-TestArtifact -Snapshot $script:Snapshot -Ledger $incomplete -ProfileDocument (New-DocsLedgerTestProfile))

        # Assert
        foreach ($result in @($profilePass, $profileFail, $ledgerPass, $ledgerFail)) {
            Get-TestReceiptFindingCount -Receipt $result.Receipt | Should -Be 0
            $result.Receipt['issued_at'] | Should -BeExactly $script:IssuedAt
            $result.Receipt['repository'] | Should -BeExactly 'fixture-repo'
        }
        $profilePass.Receipt['revision'] | Should -BeExactly $revision
        $profileFail.Receipt['revision'] | Should -BeExactly $revision
        $ledgerPass.Receipt['revision'] | Should -BeExactly $script:Revision
        $ledgerFail.Receipt['revision'] | Should -BeExactly $script:Revision
        $profilePass.Receipt['validation_result'] | Should -BeExactly 'pass'
        $profileFail.Receipt['validation_result'] | Should -BeExactly 'fail'
        $ledgerPass.Receipt['validation_result'] | Should -BeExactly 'pass'
        $ledgerPass.Ok | Should -BeTrue
        $ledgerPass.Receipt['counts']['by_disposition']['documented'] | Should -Be 6
        @($ledgerPass.Receipt['inputs'] | ForEach-Object { $_['artifact_kind'] }) | Should -Be @('docs-coverage-ledger', 'docs-profile', 'surface-inventory-snapshot')
        $ledgerPass.Receipt['inputs'][2]['sha256'] | Should -BeExactly (Get-DocsBytesSha256Hex -Bytes (Get-TestByte -Document $script:Snapshot))
        $ledgerFail.Receipt['validation_result'] | Should -BeExactly 'fail'
        (Get-TestCode -Finding $ledgerFail.Findings -Code 'DOCS_LEDGER_MISSING_DISPOSITION').Count | Should -Be 6
        (Get-TestCode -Finding $ledgerFail.Findings -Code 'DOCS_LEDGER_LIMIT_UNRECORDED').Count | Should -Be 1
        (Get-TestCode -Finding $ledgerFail.Findings -Code 'DOCS_LEDGER_SNAPSHOT_REF').Count | Should -Be 1
    }
}
