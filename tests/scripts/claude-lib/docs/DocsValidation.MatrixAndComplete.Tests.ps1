#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Unit tests for the matrix and docs-complete layers of .claude/lib/docs/DocsValidation.psm1 (issue
    #1376).

.DESCRIPTION
    Divided from DocsValidation.Tests.ps1, which holds the profile and ledger layers. Inputs are in-memory
    documents from DocsLedger.TestSupport.psm1. Assertions use codes, pointers, severities and identifiers,
    never Test-Json message text. No file is written.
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

Describe 'Invoke-DocsValidation matrix and docs-complete layers' {
    BeforeAll {
        $script:Snapshot = New-DocsLedgerTestSnapshot
        $script:Complete = Get-TestCompleteSet -Snapshot $script:Snapshot
    }

    It 'matrix mode reports DOCS_STALE_PAGE as a warning' {
        # Arrange
        $set = Get-TestCompleteSet -Snapshot $script:Snapshot
        $set.PinSet['pins'][0]['source_sha256'] = '0' * 64

        # Act
        $stale = Invoke-TestSet -Mode 'matrix' -Set $set -Snapshot $script:Snapshot
        $clean = Invoke-TestSet -Mode 'matrix' -Set $script:Complete -Snapshot $script:Snapshot
        $gate = Invoke-TestSet -Mode 'docs-complete' -Set $set -Snapshot $script:Snapshot

        # Assert
        $finding = Get-TestCode -Finding $stale.Findings -Code 'DOCS_STALE_PAGE'
        $finding.Count | Should -Be 1
        $finding[0]['severity'] | Should -BeExactly 'warning'
        $finding[0]['related_paths'] | Should -Be @('docs/reference/Cli.md')
        $finding[0]['artifact_path'] | Should -BeExactly 'estate/docs-evidence-pins.json'
        $stale.Ok | Should -BeTrue
        $stale.Receipt['counts']['stale_pages'] | Should -Be 1
        $stale.Receipt['validation_result'] | Should -BeExactly 'pass'
        $clean.Findings.Count | Should -Be 0
        $clean.Receipt['counts']['stale_pages'] | Should -Be 0
        (Get-TestCode -Finding $gate.Findings -Code 'DOCS_STALE_PAGE')[0]['severity'] | Should -BeExactly 'error' -Because 'docs-complete with max_stale_pages 0 makes the stale page an error'
    }

    It 'reports DOCS_SNAPSHOT_UNPINNED for a null snapshot revision in docs-complete' {
        # Arrange
        $unpinned = New-DocsLedgerTestSnapshot -NoRevision
        $set = Get-TestCompleteSet -Snapshot $unpinned

        # Act
        $complete = Invoke-TestSet -Mode 'docs-complete' -Set $set -Snapshot $unpinned
        $matrix = Invoke-TestSet -Mode 'matrix' -Set $set -Snapshot $unpinned
        $pinned = Invoke-TestSet -Mode 'docs-complete' -Set $script:Complete -Snapshot $script:Snapshot

        # Assert
        $finding = Get-TestCode -Finding $complete.Findings -Code 'DOCS_SNAPSHOT_UNPINNED'
        $finding.Count | Should -Be 1
        $finding[0]['severity'] | Should -BeExactly 'error'
        $finding[0]['pointer'] | Should -BeExactly '/revision'
        $finding[0]['artifact_path'] | Should -BeExactly 'estate/surface-inventory-snapshot.json'
        $complete.Ok | Should -BeFalse
        $complete.Receipt['revision'] | Should -BeExactly $script:Revision
        (Get-TestCode -Finding $matrix.Findings -Code 'DOCS_SNAPSHOT_UNPINNED').Count | Should -Be 0 -Because 'matrix mode applies no completion gate'
        $matrix.Ok | Should -BeTrue
        (Get-TestCode -Finding $pinned.Findings -Code 'DOCS_SNAPSHOT_UNPINNED').Count | Should -Be 0
        $pinned.Ok | Should -BeTrue
    }

    It 'reports DOCS_PARITY_REQUIRED_DIMENSION for fail and not-assessed' {
        # Arrange
        $set = Get-TestCompleteSet -Snapshot $script:Snapshot
        $rows = $set.Matrix['rows']
        $rows[0]['dimensions']['accurate']['state'] = 'fail'
        $rows[0]['dimensions']['accurate']['rationale'] = 'The page describes an older signature.'
        $rows[1]['dimensions']['exists']['state'] = 'not-assessed'
        $rows[2]['dimensions']['example_present']['state'] = 'fail'
        $rows[2]['dimensions']['example_present']['rationale'] = 'No example yet.'
        $rows[3]['dimensions']['owner_assigned']['state'] = 'not-applicable'
        $rows[3]['dimensions']['owner_assigned']['rationale'] = 'Generated page.'

        # Act
        $result = Invoke-TestSet -Mode 'docs-complete' -Set $set -Snapshot $script:Snapshot
        $matrix = Invoke-TestSet -Mode 'matrix' -Set $set -Snapshot $script:Snapshot

        # Assert
        $finding = Get-TestCode -Finding $result.Findings -Code 'DOCS_PARITY_REQUIRED_DIMENSION'
        $finding.Count | Should -Be 2 -Because 'example_present is not required and not-applicable passes the gate'
        @($finding | ForEach-Object { $_['pointer'] } | Sort-Object) | Should -Be @('/rows/0/dimensions/accurate/state', '/rows/1/dimensions/exists/state')
        $finding[0]['artifact_path'] | Should -BeExactly 'estate/docs-parity-matrix.json'
        $finding[0]['related_ids'] | Should -Be @($rows[0]['element_id'])
        $finding[0]['related_paths'] | Should -Be @('docs/reference/Cli.md')
        $result.Ok | Should -BeFalse
        (Get-TestCode -Finding $matrix.Findings -Code 'DOCS_PARITY_REQUIRED_DIMENSION').Count | Should -Be 0
    }

    It 'reports DOCS_BOUND_PAGE_MISSING for a bound page outside the page-path set' {
        # Act
        $missing = Invoke-TestSet -Mode 'docs-complete' -Set $script:Complete -Snapshot $script:Snapshot -PagePath @('docs/other/Page.md')
        $present = Invoke-TestSet -Mode 'docs-complete' -Set $script:Complete -Snapshot $script:Snapshot -PagePath @('docs/other/Page.md', 'docs/reference/Cli.md')
        $matrix = Invoke-TestSet -Mode 'matrix' -Set $script:Complete -Snapshot $script:Snapshot -PagePath @()

        # Assert
        $finding = Get-TestCode -Finding $missing.Findings -Code 'DOCS_BOUND_PAGE_MISSING'
        $finding.Count | Should -Be 6 -Because 'every documented entry is bound to the missing page; the precision-limit entry has no binding'
        $finding[0]['pointer'] | Should -BeExactly '/entries/0/page_bindings/0/page_path'
        $finding[0]['artifact_path'] | Should -BeExactly 'estate/docs-coverage-ledger.json'
        $finding[0]['related_paths'] | Should -Be @('docs/reference/Cli.md')
        $finding[0]['severity'] | Should -BeExactly 'error'
        (Get-TestCode -Finding $present.Findings -Code 'DOCS_BOUND_PAGE_MISSING').Count | Should -Be 0
        $present.Ok | Should -BeTrue
        (Get-TestCode -Finding $matrix.Findings -Code 'DOCS_BOUND_PAGE_MISSING').Count | Should -Be 0 -Because 'matrix mode applies no completion gate'
        (Get-TestCode -Finding $matrix.Findings -Code 'DOCS_MATRIX_EXISTS_INCONSISTENT').Count | Should -Be 6 -Because 'the matrix rule still sees the exists pass for a page outside the set'
    }

    It 'makes DOCS_STALE_PAGE an error only above max_stale_pages' {
        # Arrange: two stale pages beyond the bound page.
        $view = $script:Complete.View
        $ids = @($view.Element.Keys | Sort-Object)
        $results = @{}
        foreach ($max in 1, 2, 3) {
            $set = Get-TestCompleteSet -Snapshot $script:Snapshot -MaxStalePages $max
            $extra = @(
                (New-DocsEvidencePin -Element $view.Element[$ids[0]] -PagePath 'docs/guides/A.md' -Revision $view.Revision -PinnedAt $script:IssuedAt -Actor $script:Actor)
                (New-DocsEvidencePin -Element $view.Element[$ids[1]] -PagePath 'docs/guides/B.md' -Revision $view.Revision -PinnedAt $script:IssuedAt -Actor $script:Actor)
            )
            foreach ($pin in $extra) { $pin['source_sha256'] = '0' * 64 }
            $set.PinSet['pins'] = [object[]](@($set.PinSet['pins']) + $extra)

            # Act
            $results[$max] = Invoke-TestSet -Mode 'docs-complete' -Set $set -Snapshot $script:Snapshot
        }

        # Assert
        foreach ($max in 1, 2, 3) {
            $finding = Get-TestCode -Finding $results[$max].Findings -Code 'DOCS_STALE_PAGE'
            $finding.Count | Should -Be 2 -Because "max_stale_pages=$max"
            $results[$max].Receipt['counts']['stale_pages'] | Should -Be 2 -Because "max_stale_pages=$max"
        }
        @((Get-TestCode -Finding $results[3].Findings -Code 'DOCS_STALE_PAGE') | ForEach-Object { $_['severity'] } | Sort-Object -Unique) | Should -Be @('warning') -Because 'below the bound'
        $results[3].Ok | Should -BeTrue
        @((Get-TestCode -Finding $results[2].Findings -Code 'DOCS_STALE_PAGE') | ForEach-Object { $_['severity'] } | Sort-Object -Unique) | Should -Be @('warning') -Because 'equal to the bound'
        $results[2].Ok | Should -BeTrue
        @((Get-TestCode -Finding $results[1].Findings -Code 'DOCS_STALE_PAGE') | ForEach-Object { $_['severity'] } | Sort-Object -Unique) | Should -Be @('error') -Because 'above the bound'
        $results[1].Ok | Should -BeFalse
        $results[1].Receipt['validation_result'] | Should -BeExactly 'fail'
    }

    It 'passes deferred and precision-limit entries with allow_deferred true and reports DOCS_DEFERRED_NOT_ALLOWED with false' {
        # Arrange: the first element becomes deferred (its row and pin removed), the precision-limit entry stays deferred.
        $sets = @{}
        foreach ($allow in $true, $false) {
            $set = Get-TestCompleteSet -Snapshot $script:Snapshot -AllowDeferred $allow
            $first = $set.Ledger['entries'][0]
            $set.Ledger['entries'][0] = New-DocsLedgerEntry -Element $set.View.Element[$first['element_id']] -Disposition 'deferred' -Owner 'docs-team' -Target 'Next release' -Actor $script:Actor
            $set.Matrix['rows'] = [object[]]@($set.Matrix['rows'] | Where-Object { $_['element_id'] -cne $first['element_id'] })
            $set.PinSet['pins'] = [object[]]@($set.PinSet['pins'] | Where-Object { $_['element_id'] -cne $first['element_id'] })
            $set.Matrix['ledger_ref']['sha256'] = Get-DocsBytesSha256Hex -Bytes (Get-TestByte -Document $set.Ledger)
            $sets[$allow] = $set
        }

        # Act
        $allowed = Invoke-TestSet -Mode 'docs-complete' -Set $sets[$true] -Snapshot $script:Snapshot
        $denied = Invoke-TestSet -Mode 'docs-complete' -Set $sets[$false] -Snapshot $script:Snapshot

        # Assert
        $allowed.Ok | Should -BeTrue
        (Get-TestCode -Finding $allowed.Findings -Code 'DOCS_DEFERRED_NOT_ALLOWED').Count | Should -Be 0
        $allowed.Receipt['counts']['by_disposition']['deferred'] | Should -Be 1 -Because 'the precision-limit entry is excluded from the counts'
        $denied.Ok | Should -BeFalse
        $finding = Get-TestCode -Finding $denied.Findings -Code 'DOCS_DEFERRED_NOT_ALLOWED'
        $finding.Count | Should -Be 2 -Because 'the element entry and the precision-limit entry are both deferred'
        @($finding | ForEach-Object { $_['pointer'] } | Sort-Object) | Should -Be @('/entries/0/disposition', '/entries/6/disposition')
        $finding[0]['artifact_path'] | Should -BeExactly 'estate/docs-coverage-ledger.json'
        $limitId = @($sets[$false].View.PrecisionLimit.Keys)[0]
        @($finding | Where-Object { $_['related_ids'] -ccontains $limitId }).Count | Should -Be 1
        @($finding | ForEach-Object { $_['severity'] } | Sort-Object -Unique) | Should -Be @('error')
    }

    It 'returns a schema-valid receipt pinned to the revision in matrix and docs-complete modes on pass and fail' {
        # Arrange
        $brokenMatrix = Get-TestCompleteSet -Snapshot $script:Snapshot
        $brokenMatrix.Matrix['rows'][0]['dimensions']['accurate']['evidence_pin_ids'] = [string[]]@('pin-' + ('0' * 64))
        $denied = Get-TestCompleteSet -Snapshot $script:Snapshot -AllowDeferred $false

        # Act
        $matrixPass = Invoke-TestSet -Mode 'matrix' -Set $script:Complete -Snapshot $script:Snapshot
        $matrixFail = Invoke-TestSet -Mode 'matrix' -Set $brokenMatrix -Snapshot $script:Snapshot
        $completePass = Invoke-TestSet -Mode 'docs-complete' -Set $script:Complete -Snapshot $script:Snapshot
        $completeFail = Invoke-TestSet -Mode 'docs-complete' -Set $denied -Snapshot $script:Snapshot

        # Assert
        foreach ($result in @($matrixPass, $matrixFail, $completePass, $completeFail)) {
            Get-TestReceiptFindingCount -Receipt $result.Receipt | Should -Be 0
            $result.Receipt['revision'] | Should -BeExactly $script:Revision
            $result.Receipt['inputs'].Count | Should -Be 5
            @($result.Receipt['inputs'] | ForEach-Object { $_['artifact_kind'] }) | Should -Be @('docs-coverage-ledger', 'docs-evidence-pin', 'docs-parity-matrix', 'docs-profile', 'surface-inventory-snapshot')
            $result.Receipt['counts']['elements_total'] | Should -Be 6
        }
        $matrixPass.Receipt['mode'] | Should -BeExactly 'matrix'
        $matrixPass.Receipt['validation_result'] | Should -BeExactly 'pass'
        $matrixFail.Receipt['validation_result'] | Should -BeExactly 'fail'
        (Get-TestCode -Finding $matrixFail.Findings -Code 'DOCS_MATRIX_PIN_UNKNOWN').Count | Should -Be 1
        $completePass.Receipt['mode'] | Should -BeExactly 'docs-complete'
        $completePass.Receipt['validation_result'] | Should -BeExactly 'pass'
        $completePass.Findings.Count | Should -Be 0
        $completeFail.Receipt['validation_result'] | Should -BeExactly 'fail'
        (Get-TestCode -Finding $completeFail.Findings -Code 'DOCS_DEFERRED_NOT_ALLOWED').Count | Should -Be 1
    }
}
