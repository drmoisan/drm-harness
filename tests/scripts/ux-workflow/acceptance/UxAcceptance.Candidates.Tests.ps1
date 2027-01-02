#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Acceptance scenario UX-04 of the gated UX workflow (issue #1330).

.DESCRIPTION
    The fixture combines two structures into a third candidate, which needs its own approval.
    Every approval, receipt, and Penpot response is a fixture, and every write goes to memory.
#>

BeforeAll {
    . (Join-Path $PSScriptRoot 'UxAcceptanceFixture.ps1')
}

AfterAll { Restore-UxAcceptanceModule }

Describe 'UX acceptance: candidates' {
    It 'UX-04 approval does not transfer to a revised or combined candidate (fixture)' {
        # Arrange: the owner approved the candidate structure-steps, and the combined one is under review.
        $run = Get-UxAcceptanceRun -Through 'G1'
        $combined = $run.Data.approvals | Where-Object { $_.gate -ceq 'G2' }
        $earlier = $combined.Clone()
        $earlier.Remove('candidate_lineage')
        $earlier.option = 'structure-steps'
        $earlier.evidence = @($combined.evidence | ForEach-Object { $_.Replace('structure-combined', 'structure-steps') })
        Add-UxAcceptanceApproval -Run $run -Gate 'G2' -Approval $earlier
        $reader = Get-UxFixtureReader -File $run.File
        $material = New-UxApprovalManifest -Gate 'G2' -WorkflowSlug 'sample' -EvidencePaths $combined.evidence -ByteReader $reader
        $run.File['.dev/ux/sample/approvals/G2-2.manifest.json'] = $material.Text

        # Act: the earlier approval is tried for the combined candidate, in each form.
        $transfer = @{
            Own      = Get-UxAcceptanceApprovalCheck -Run $run -Gate 'G2' -Override @{ ExpectedOption = 'structure-steps' }
            Option   = Get-UxAcceptanceApprovalCheck -Run $run -Gate 'G2'
            Material = Get-UxAcceptanceApprovalCheck -Run $run -Gate 'G2' -Override @{ ExpectedOption = 'structure-steps'; ManifestPath = '.dev/ux/sample/approvals/G2-2.manifest.json' }
        }
        $run.Record.G2.candidate_lineage = @('structure-combined', 'structure-hub')
        $transfer.Lineage = Get-UxAcceptanceApprovalCheck -Run $run -Gate 'G2'

        # Assert
        $transfer.Own.Valid | Should -BeTrue -Because $transfer.Own.Detail
        $transfer.Option.ReasonCode | Should -BeExactly 'OPTION_MISMATCH'
        $transfer.Material.ReasonCode | Should -BeExactly 'MANIFEST_HASH_MISMATCH'
        $transfer.Lineage.ReasonCode | Should -BeExactly 'OPTION_MISMATCH'
    }

    It 'UX-04 a combined candidate is presented with its own material (fixture)' {
        # Arrange
        $run = Get-UxAcceptanceRun -Through 'G1'
        $combined = $run.Data.approvals | Where-Object { $_.gate -ceq 'G2' }
        $manifestPath = '.dev/ux/sample/approvals/G2-1.manifest.json'
        $run.File[$manifestPath] = (New-UxApprovalManifest -Gate 'G2' -WorkflowSlug 'sample' -EvidencePaths $combined.evidence -ByteReader (Get-UxFixtureReader -File $run.File)).Text
        $capture = $combined.evidence | Where-Object { $_.EndsWith('.png') } | Select-Object -First 1

        # Act
        $presented = Test-UxGateReadiness -State $run.State -Gate 'G2' -ManifestPath $manifestPath -ByteReader (Get-UxFixtureReader -File $run.File)
        $run.File.Remove($capture)
        $described = Test-UxGateReadiness -State $run.State -Gate 'G2' -ManifestPath $manifestPath -ByteReader (Get-UxFixtureReader -File $run.File)

        # Assert
        $presented.Ready | Should -BeTrue -Because $presented.NextAction
        $described.Ready | Should -BeFalse
        $described.ReasonCodes | Should -BeExactly @('REVIEW_MATERIAL_MISSING')
        $described.NextAction.Contains($capture) | Should -BeTrue -Because $described.NextAction
    }

    It 'UX-04 handoff cites the combined fixture candidate and not its sources' {
        # Act
        $result = Invoke-UxAcceptanceHandoff -Run (Get-UxAcceptanceRun)

        # Assert
        $result.ExitCode | Should -Be 0 -Because $result.ErrorText
        $entry = [System.Text.Encoding]::UTF8.GetString($result.EntryByte)
        $entry.Contains('structure-combined') | Should -BeTrue
        foreach ($source in 'structure-steps', 'structure-hub') { $entry.Contains($source) | Should -BeFalse -Because "$source was not approved" }
    }
}
