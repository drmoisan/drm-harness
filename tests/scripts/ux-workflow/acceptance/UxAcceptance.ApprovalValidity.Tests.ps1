#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Acceptance scenario UX-07 of the gated UX workflow (issue #1330).

.DESCRIPTION
    Each defect is put into the G4 approval of a run that is otherwise complete.
    Every approval, receipt, and Penpot response is a fixture, and every write goes to memory.
#>

BeforeAll {
    . (Join-Path $PSScriptRoot 'UxAcceptanceFixture.ps1')
}

AfterAll { Restore-UxAcceptanceModule }

Describe 'UX acceptance: approval validity' {
    It 'UX-07 rejects <Case> approval data (fixture)' -ForEach @(
        @{ Case = 'stale'; Code = 'MANIFEST_STALE'; Refusal = 'MANIFEST_HASH_MISMATCH'; Change = { param($Run) $Run.File['.dev/ux/sample/alternatives/states/index.html'] = 'changed after the approval' } }
        @{ Case = 'unrelated'; Code = 'SCOPE_MISMATCH'; Refusal = 'APPROVAL_RECORD_INVALID'; Change = { param($Run) $Run.Record.G4.scope.workflow_slug = 'other-flow' } }
        @{ Case = 'malformed'; Code = 'RECORD_MALFORMED'; Refusal = 'APPROVAL_RECORD_INVALID'; Change = { param($Run) $Run.Record.G4.Remove('option') } }
        @{ Case = 'unbound'; Code = 'RECEIPT_REFERENCE_MISSING'; Refusal = 'APPROVAL_RECORD_INVALID'; Change = { param($Run) $Run.Record.G4.receipt = $null } }
    ) {
        # Arrange
        $run = Get-UxAcceptanceRun
        (Get-UxAcceptanceApprovalCheck -Run $run -Gate 'G4').Valid | Should -BeTrue
        & $Change $run

        # Act
        $check = Get-UxAcceptanceApprovalCheck -Run $run -Gate 'G4'
        $handoff = Invoke-UxAcceptanceHandoff -Run $run

        # Assert: the validator and the handoff both reject the approval.
        $check.Valid | Should -BeFalse
        $check.ReasonCode | Should -BeExactly $Code
        $handoff.ExitCode | Should -Be 1
        $handoff.ErrorText.StartsWith("UX_HANDOFF_REFUSED: ${Refusal}: ", [System.StringComparison]::Ordinal) | Should -BeTrue -Because $handoff.ErrorText
    }

    It 'UX-07 rejects an approval without an owner decision: <Case> (fixture)' -ForEach @(
        @{ Case = 'agent recommendation'; Code = 'SOURCE_NOT_OWNER_RECEIPT'; Change = { param($Run) $Run.Record.G4.source = 'agent_recommendation' } }
        @{ Case = 'owner directive'; Code = 'SOURCE_NOT_OWNER_RECEIPT'; Change = { param($Run) $Run.Record.G4.source = 'owner_directive' } }
        @{ Case = 'receipt that the store does not hold'; Code = 'RECEIPT_NOT_FOUND'; Change = { param($Run) $Run.Receipt.Remove('G4') } }
        @{ Case = 'receipt of another gate'; Code = 'RECEIPT_MISMATCH'; Change = { param($Run) $Run.Receipt.G4.gate = 'G3' } }
    ) {
        # Arrange
        $run = Get-UxAcceptanceRun
        & $Change $run

        # Act and assert
        (Get-UxAcceptanceApprovalCheck -Run $run -Gate 'G4').ReasonCode | Should -BeExactly $Code
        (Invoke-UxAcceptanceHandoff -Run $run).ExitCode | Should -Be 1
    }
}
