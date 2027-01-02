#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Acceptance scenarios UX-08, UX-09, and UX-10 of the gated UX workflow (issue #1330).

.DESCRIPTION
    The run is changed, interrupted, or left incomplete in memory.
    Every approval, receipt, and Penpot response is a fixture, and every write goes to memory.
#>

BeforeAll {
    . (Join-Path $PSScriptRoot 'UxAcceptanceFixture.ps1')

    function Get-FixtureInvalidation {
        # Returns the gates that one change reopens.
        param([hashtable] $Run, [string[]] $Tag = @(), [string[]] $Path = @())
        return Get-UxInvalidatedGates -State $Run.State -ApprovalRecords @($Run.Record.Values) -ChangedInputTags $Tag -ChangedPaths $Path -ByteReader (Get-UxFixtureReader -File $Run.File)
    }
    function Get-FixtureReport {
        # Returns the resumption report of a run.
        param([hashtable] $Run)
        return Get-UxResumptionReport -StatePath $script:AcceptanceStatePath -ByteReader (Get-UxFixtureReader -File $Run.File) -Clock (Get-UxFixtureClock) -ReceiptLookup (Get-UxFixtureLookup -Receipt @($Run.Receipt.Values)) -AllowFixture
    }
}

AfterAll { Restore-UxAcceptanceModule }

Describe 'UX acceptance: invalidation and resumption' {
    It 'UX-08 a change invalidates affected approvals only (fixture)' {
        # Arrange
        $run = Get-UxAcceptanceRun
        $expected = [ordered]@{ 'user-roles' = 'G1', 'G2', 'G3', 'G4'; 'navigation' = 'G2', 'G3', 'G4'; 'visual-rules' = 'G3', 'G4'; 'service-contract' = @('G4') }

        # Act and assert: each input reopens the gates that depend on it, and no earlier gate.
        foreach ($tag in $expected.Keys) { (Get-FixtureInvalidation -Run $run -Tag $tag).ReopenedGates | Should -BeExactly $expected[$tag] -Because "$tag changed" }
        $unused = Get-FixtureInvalidation -Run $run -Tag 'copyright-year'
        $unused.ReopenedGates | Should -BeNullOrEmpty
        $unused.Corrections.Value | Should -BeExactly 'copyright-year'

        # Act and assert: a changed brief makes its approval stale, and the handoff refuses the run.
        $run.File['.dev/ux/sample/brief.md'] = 'changed after the approval'
        $change = Get-FixtureInvalidation -Run $run -Path '.dev/ux/sample/brief.md'
        @($change.StaleApprovals.Gate) | Should -BeExactly @('G1')
        (Get-UxAcceptanceApprovalCheck -Run $run -Gate 'G2').Valid | Should -BeTrue
        $handoff = Invoke-UxAcceptanceHandoff -Run $run
        $handoff.ExitCode | Should -Be 1
        $handoff.ErrorText | Should -MatchExactly '^UX_HANDOFF_REFUSED: [A-Z_]+: .*G1'
    }

    It 'UX-09 resume recovers state and detects changed evidence (fixture)' {
        # Arrange: the run stopped at G3 with an open question and a pending decision.
        $run = Get-UxAcceptanceRun -Through 'G2'
        $run.State.pending_decision = @{ gate = 'G3'; question = 'Which visual direction?'; options = @('visual-quiet', 'visual-dense') }
        $run.State.blocked_reason = 'human_decision_required'
        $run.State.gates.G3.status = 'in_review'

        # Act
        $resumed = Get-FixtureReport -Run $run
        $run.File['.dev/ux/sample/alternatives/structure-combined/index.html'] = 'changed while the run was stopped'
        $run.File.Remove('.dev/ux/sample/evidence/structure-combined/index.narrow.png')
        $changed = Get-FixtureReport -Run $run

        # Assert: stage, decisions, questions, targets, and blocker come back from the files.
        $resumed.Stage | Should -BeExactly 'visual'
        @($resumed.Decisions | ForEach-Object { "$($_.Gate) $($_.Option) $($_.Valid)" }) | Should -BeExactly @('G1 brief-first True', 'G2 structure-combined True')
        $resumed.RemainingQuestions | Should -BeExactly @('Which error texts does support need?')
        $resumed.TargetRefs | Should -BeExactly @('src/renderer/ImportPanel.tsx')
        $resumed.PendingDecision.gate | Should -BeExactly 'G3'
        $resumed.Blockers.BlockedReason | Should -BeExactly 'human_decision_required'
        $resumed.StaleGates | Should -BeNullOrEmpty
        # Assert: changed and missing evidence is named, and its decision no longer counts.
        $changed.ChangedPaths | Should -BeExactly @('.dev/ux/sample/alternatives/structure-combined/index.html')
        $changed.MissingPaths | Should -BeExactly @('.dev/ux/sample/evidence/structure-combined/index.narrow.png')
        $changed.StaleGates | Should -BeExactly @('G2')
        @($changed.Decisions.Valid) | Should -BeExactly @($true, $false)
    }

    It 'UX-10 missing material or blocking finding blocks readiness (fixture)' {
        # Arrange
        $run = Get-UxAcceptanceRun
        $application = (Get-UxApplicationProfile -SelectionPath '.dev/ux/application-profile.json' -ProfileRoot '.claude/lib/ux-workflow/profiles' -ByteReader (Get-UxFixtureReader -File $run.File)).Profile
        $argument = @{ State = $run.State; Gate = 'G4'; ManifestPath = $run.ManifestPath.G4; Profile = $application }

        # Act
        $complete = Test-UxGateReadiness @argument -ByteReader (Get-UxFixtureReader -File $run.File)
        $run.State.blocking_findings = @(@{ id = 'F-1'; gate = 'G4'; disposition = 'open' })
        $finding = Test-UxGateReadiness @argument -ByteReader (Get-UxFixtureReader -File $run.File)
        $findingHandoff = Invoke-UxAcceptanceHandoff -Run $run
        $run.State.blocking_findings = @()
        $run.File.Remove('.dev/ux/sample/alternatives/states/index.html')
        $missing = Test-UxGateReadiness @argument -ByteReader (Get-UxFixtureReader -File $run.File)
        $missingHandoff = Invoke-UxAcceptanceHandoff -Run $run

        # Assert
        $complete.Ready | Should -BeTrue -Because $complete.NextAction
        $finding.ReasonCodes | Should -BeExactly @('BLOCKING_FINDING_OPEN')
        $finding.NextAction | Should -MatchExactly 'F-1'
        $findingHandoff.ErrorText.StartsWith('UX_HANDOFF_REFUSED: BLOCKING_FINDING_OPEN: ', [System.StringComparison]::Ordinal) | Should -BeTrue -Because $findingHandoff.ErrorText
        $missing.ReasonCodes | Should -BeExactly @('REVIEW_MATERIAL_MISSING')
        $missing.NextAction.Contains('.dev/ux/sample/alternatives/states/index.html') | Should -BeTrue
        $missingHandoff.ErrorText.StartsWith('UX_HANDOFF_REFUSED: MANIFEST_HASH_MISMATCH: ', [System.StringComparison]::Ordinal) | Should -BeTrue -Because $missingHandoff.ErrorText
    }
}
