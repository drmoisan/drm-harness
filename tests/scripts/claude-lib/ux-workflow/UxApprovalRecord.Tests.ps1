#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Field-shape tests of Test-UxApprovalRecord (issue #1326, schema S3): each row breaks one rule.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-workflow/UxWorkflow.psm1') -Force -ErrorAction Stop
    . (Join-Path $PSScriptRoot 'UxWorkflow.Fixtures.ps1')
}

AfterAll {
    Remove-Module -Name UxWorkflow -Force -ErrorAction SilentlyContinue
}

Describe 'UxApprovalRecord shape' {
    Context 'shape' {
        # Each row edits one field of a valid fixture record; Match names the field in Detail.
        It '<Id>' -ForEach @(
            @{ Id = 'missing-schema_version'; Edit = @{ schema_version = '$REMOVED' }; Match = 'schema_version' }
            @{ Id = 'schema-version-2'; Edit = @{ schema_version = 2 }; Match = 'schema_version' }
            @{ Id = 'schema-version-string'; Edit = @{ schema_version = '1' }; Match = 'schema_version' }
            @{ Id = 'schema-version-bool'; Edit = @{ schema_version = $true }; Match = 'schema_version' }
            @{ Id = 'missing-gate'; Edit = @{ gate = '$REMOVED' }; Match = 'gate' }
            @{ Id = 'gate-G5'; Edit = @{ gate = 'G5' }; Match = 'gate' }
            @{ Id = 'gate-not-string'; Edit = @{ gate = 1 }; Match = 'gate' }
            @{ Id = 'gate-case-variant'; Edit = @{ gate = 'g1' }; Match = 'gate' }
            @{ Id = 'missing-scope'; Edit = @{ scope = '$REMOVED' }; Match = 'scope must' }
            @{ Id = 'scope-not-object'; Edit = @{ scope = 'fixture-owner/fixture-app' }; Match = 'scope must' }
            @{ Id = 'missing-scope.repository'; Edit = @{ 'scope.repository' = '$REMOVED' }; Match = 'scope.repository' }
            @{ Id = 'scope-repository-empty'; Edit = @{ 'scope.repository' = '' }; Match = 'scope.repository' }
            @{ Id = 'scope-repository-not-string'; Edit = @{ 'scope.repository' = 1 }; Match = 'scope.repository' }
            @{ Id = 'missing-scope.workflow_slug'; Edit = @{ 'scope.workflow_slug' = '$REMOVED' }; Match = 'scope.workflow_slug' }
            @{ Id = 'scope-workflow-slug-not-kebab'; Edit = @{ 'scope.workflow_slug' = 'Fixture_Checkout' }; Match = 'scope.workflow_slug' }
            @{ Id = 'scope-workflow-slug-not-string'; Edit = @{ 'scope.workflow_slug' = 1 }; Match = 'scope.workflow_slug' }
            @{ Id = 'missing-option'; Edit = @{ option = '$REMOVED' }; Match = 'option' }
            @{ Id = 'option-empty'; Edit = @{ option = '' }; Match = 'option' }
            @{ Id = 'option-whitespace'; Edit = @{ option = " `t`n" }; Match = 'option' }
            @{ Id = 'option-not-string'; Edit = @{ option = 2 }; Match = 'option' }
            @{ Id = 'candidate-lineage-not-list'; Edit = @{ candidate_lineage = 'fixture-option-a' }; Match = 'candidate_lineage' }
            @{ Id = 'candidate-lineage-empty-entry'; Edit = @{ candidate_lineage = @('fixture-option-a', '') }; Match = 'candidate_lineage' }
            @{ Id = 'candidate-lineage-entry-not-string'; Edit = @{ candidate_lineage = @(1) }; Match = 'candidate_lineage' }
            @{ Id = 'missing-manifest_sha256'; Edit = @{ manifest_sha256 = '$REMOVED' }; Match = 'manifest_sha256' }
            @{ Id = 'manifest-sha256-non-hex'; Edit = @{ manifest_sha256 = 'g' * 64 }; Match = 'manifest_sha256' }
            @{ Id = 'manifest-sha256-uppercase'; Edit = @{ manifest_sha256 = 'B' * 64 }; Match = 'manifest_sha256' }
            @{ Id = 'manifest-sha256-not-string'; Edit = @{ manifest_sha256 = 64 }; Match = 'manifest_sha256' }
            @{ Id = 'manifest-sha256-trailing-newline'; Edit = @{ manifest_sha256 = ('b' * 64) + "`n" }; Match = 'manifest_sha256' }
            @{ Id = 'receipt-not-object'; Edit = @{ receipt = 'fixture-receipt' }; Match = 'receipt must' }
            @{ Id = 'receipt-missing-receipt_sha256'; Edit = @{ 'receipt.receipt_sha256' = '$REMOVED' }; Match = 'receipt.receipt_sha256' }
            @{ Id = 'receipt-missing-session'; Edit = @{ 'receipt.session' = '$REMOVED' }; Match = 'receipt.session' }
            @{ Id = 'receipt-missing-recorded_at'; Edit = @{ 'receipt.recorded_at' = '$REMOVED' }; Match = 'receipt.recorded_at' }
            @{ Id = 'receipt-missing-expires_at'; Edit = @{ 'receipt.expires_at' = '$REMOVED' }; Match = 'receipt.expires_at' }
            @{ Id = 'receipt-sha256-non-hex'; Edit = @{ 'receipt.receipt_sha256' = 'g' * 64 }; Match = 'receipt.receipt_sha256' }
            @{ Id = 'receipt-sha256-uppercase'; Edit = @{ 'receipt.receipt_sha256' = 'A' * 64 }; Match = 'receipt.receipt_sha256' }
            @{ Id = 'receipt-sha256-not-string'; Edit = @{ 'receipt.receipt_sha256' = 1 }; Match = 'receipt.receipt_sha256' }
            @{ Id = 'receipt-sha256-trailing-newline'; Edit = @{ 'receipt.receipt_sha256' = ('1' * 64) + "`n" }; Match = 'receipt.receipt_sha256' }
            @{ Id = 'receipt-session-empty'; Edit = @{ 'receipt.session' = '' }; Match = 'receipt.session' }
            @{ Id = 'receipt-session-not-string'; Edit = @{ 'receipt.session' = 1 }; Match = 'receipt.session' }
            @{ Id = 'receipt-recorded-at-not-iso'; Edit = @{ 'receipt.recorded_at' = 'yesterday' }; Match = 'receipt.recorded_at' }
            @{ Id = 'receipt-recorded-at-not-string'; Edit = @{ 'receipt.recorded_at' = 1 }; Match = 'receipt.recorded_at' }
            @{ Id = 'receipt-expires-at-not-iso'; Edit = @{ 'receipt.expires_at' = '2026-02-30T00:00:00Z' }; Match = 'receipt.expires_at' }
            @{ Id = 'receipt-expires-at-not-string'; Edit = @{ 'receipt.expires_at' = 1 }; Match = 'receipt.expires_at' }
            @{ Id = 'expires-equal-recorded'; Edit = @{ 'receipt.expires_at' = '2026-12-31T00:00:00Z' }; Match = 'later than receipt.recorded_at' }
            @{ Id = 'expires-before-recorded'; Edit = @{ 'receipt.expires_at' = '2026-12-30T23:59:59Z' }; Match = 'later than receipt.recorded_at' }
            @{ Id = 'missing-approved_at'; Edit = @{ approved_at = '$REMOVED' }; Match = 'approved_at' }
            @{ Id = 'approved-at-not-iso'; Edit = @{ approved_at = '2026-12-31' }; Match = 'approved_at' }
            @{ Id = 'approved-at-not-string'; Edit = @{ approved_at = 1 }; Match = 'approved_at' }
            @{ Id = 'approved-at-non-utc-offset'; Edit = @{ approved_at = '2026-12-31T00:10:00+00:00' }; Match = 'approved_at' }
            @{ Id = 'approved-before-recorded'; Edit = @{ approved_at = '2026-12-30T23:59:59Z' }; Match = 'earlier than receipt.recorded_at' }
            @{ Id = 'missing-accepted_uncertainties'; Edit = @{ accepted_uncertainties = '$REMOVED' }; Match = 'accepted_uncertainties' }
            @{ Id = 'accepted-uncertainties-not-list'; Edit = @{ accepted_uncertainties = 'none' }; Match = 'accepted_uncertainties' }
            @{ Id = 'accepted-uncertainties-empty-entry'; Edit = @{ accepted_uncertainties = @('') }; Match = 'accepted_uncertainties' }
            @{ Id = 'accepted-uncertainties-entry-not-string'; Edit = @{ accepted_uncertainties = @(1) }; Match = 'accepted_uncertainties' }
            @{ Id = 'missing-next_permitted_scope'; Edit = @{ next_permitted_scope = '$REMOVED' }; Match = 'next_permitted_scope' }
            @{ Id = 'next-permitted-scope-not-string'; Edit = @{ next_permitted_scope = 0 }; Match = 'next_permitted_scope' }
            @{ Id = 'next-permitted-scope-case-variant'; Edit = @{ next_permitted_scope = 'None' }; Match = 'next_permitted_scope' }
            @{ Id = 'scope-G1-preview'; Edit = @{ next_permitted_scope = 'preview' }; Match = 'of G1 must be none' }
            @{ Id = 'scope-G2-production'; Gate = 'G2'; Edit = @{ next_permitted_scope = 'production' }; Match = 'of G2 must be none' }
            @{ Id = 'scope-G3-none'; Gate = 'G3'; Edit = @{ next_permitted_scope = 'none' }; Match = 'of G3 must be preview' }
            @{ Id = 'scope-G4-preview'; Gate = 'G4'; Edit = @{ next_permitted_scope = 'preview' }; Match = 'of G4 must be production' }
            @{ Id = 'missing-depends_on'; Edit = @{ depends_on = '$REMOVED' }; Match = 'depends_on' }
            @{ Id = 'depends-on-not-list'; Edit = @{ depends_on = 'input:brief' }; Match = 'depends_on must be a list' }
            @{ Id = 'depends-on-entry-not-string'; Edit = @{ depends_on = @(1) }; Match = 'depends_on entry' }
            @{ Id = 'depends-on-gate-G5'; Edit = @{ depends_on = @('gate:G5') }; Match = 'depends_on entry' }
            @{ Id = 'depends-on-empty-input'; Edit = @{ depends_on = @('input:') }; Match = 'depends_on entry' }
            @{ Id = 'G2-without-gate-G1'; Gate = 'G2'; Edit = @{ depends_on = @('input:brief') }; Match = 'must contain gate:G1' }
            @{ Id = 'G3-without-gate-G2'; Gate = 'G3'; Edit = @{ depends_on = @('gate:G1') }; Match = 'must contain gate:G2' }
            @{ Id = 'G4-without-gate-G3'; Gate = 'G4'; Edit = @{ depends_on = @('gate:G2') }; Match = 'must contain gate:G3' }
            @{ Id = 'reuses-not-list'; Edit = @{ reuses = 'fixture-foundation' }; Match = 'reuses must be a list' }
            @{ Id = 'reuse-entry-not-object'; Edit = @{ reuses = @('fixture-foundation') }; Match = 'reuses entry' }
            @{ Id = 'reuse-missing-workflow_slug'; Reuse = @{ workflow_slug = '$REMOVED' }; Match = 'reuses workflow_slug' }
            @{ Id = 'reuse-missing-gate'; Reuse = @{ gate = '$REMOVED' }; Match = 'reuses gate' }
            @{ Id = 'reuse-missing-approval_record_path'; Reuse = @{ approval_record_path = '$REMOVED' }; Match = 'reuses approval_record_path' }
            @{ Id = 'reuse-approval-record-path-empty'; Reuse = @{ approval_record_path = '' }; Match = 'reuses approval_record_path' }
            @{ Id = 'reuse-missing-manifest_sha256'; Reuse = @{ manifest_sha256 = '$REMOVED' }; Match = 'reuses manifest_sha256' }
            @{ Id = 'reuse-workflow-slug-not-kebab'; Reuse = @{ workflow_slug = 'Fixture Foundation' }; Match = 'reuses workflow_slug' }
            @{ Id = 'reuse-gate-G5'; Reuse = @{ gate = 'G5' }; Match = 'reuses gate' }
            @{ Id = 'reuse-manifest-sha256-uppercase'; Reuse = @{ manifest_sha256 = 'B' * 64 }; Match = 'reuses manifest_sha256' }
            @{ Id = 'missing-source'; Edit = @{ source = '$REMOVED' }; Match = 'source' }
            @{ Id = 'source-not-string'; Edit = @{ source = $true }; Match = 'source' }
            @{ Id = 'fixture-string-true'; Edit = @{ fixture = 'true' }; Match = 'fixture' }
        ) {
            # Arrange
            $row = $_
            $gate = if ($row.ContainsKey('Gate')) { $row.Gate } else { 'G1' }
            $run = Get-UxFixtureRun -Approved $gate
            if ($row.ContainsKey('Reuse')) {
                $entry = @{ workflow_slug = 'fixture-foundation'; gate = 'G3'; approval_record_path = '.dev/ux/fixture-foundation/approvals/G3-1.json'; manifest_sha256 = 'b' * 64 }
                $run.Record[$gate].reuses = @(Edit-UxFixture -InputObject $entry -Edit $row.Reuse)
            } else { $null = Edit-UxFixture -InputObject $run.Record[$gate] -Edit $row.Edit }

            # Act
            $result = Invoke-UxFixtureRecordCheck -Run $run -Gate $gate

            # Assert
            $result.Valid | Should -BeFalse
            $result.ReasonCode | Should -BeExactly 'RECORD_MALFORMED'
            $result.Detail | Should -MatchExactly ([regex]::Escape($Match))
        }

        It 'record-null' {
            $result = Invoke-UxFixtureRecordCheck -Run (Get-UxFixtureRun) -Override @{ Record = $null }
            $result.ReasonCode | Should -BeExactly 'RECORD_MALFORMED'
        }
    }
}
