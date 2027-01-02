#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of UxResumption.psm1 (issue #1326).
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-workflow/UxWorkflow.psm1') -Force -ErrorAction Stop
    . (Join-Path $PSScriptRoot 'UxWorkflow.Fixtures.ps1')
}

AfterAll {
    Remove-Module -Name UxWorkflow -Force -ErrorAction SilentlyContinue
}

Describe 'UxResumption' {
    BeforeAll {
        $script:StatePath = 'artifacts/orchestration/ux-state.json'

        function Invoke-Resumption {
            # Report on a fixture run; -Lookup replaces the receipt lookup.
            param([hashtable] $Run, [scriptblock] $Lookup = (Get-UxFixtureLookup -Receipt @($Run.Receipt.Values)), [bool] $AllowFixture = $true, [System.Collections.Generic.List[string]] $Log = [System.Collections.Generic.List[string]]::new())
            $Run.File[$script:StatePath] = $Run.State
            return Get-UxResumptionReport -StatePath $script:StatePath -ByteReader (Get-UxFixtureReader -File $Run.File -Log $Log) -Clock (Get-UxFixtureClock) -ReceiptLookup $Lookup -AllowFixture:$AllowFixture
        }
    }

    Context 'resumption' {
        It 'UX-09' {
            # Arrange: G1 and G2 are approved, a decision is pending, and G2 evidence is absent.
            $run = Get-UxFixtureRun -Approved 'G1', 'G2'
            $run.State.stage = 'visual'
            $run.State.blocked_reason = 'human_decision_required'
            $run.State.blocker_detail = 'The owner has two directions to compare.'
            $run.State.pending_decision = @{ gate = 'G3'; question = 'Which direction is approved?'; options = @('fixture-option-a', 'fixture-option-b') }
            $run.File.Remove('.dev/ux/fixture-checkout/evidence/fixture-G2.md')

            # Act
            $report = Invoke-Resumption -Run $run

            # Assert
            $report.Stage | Should -BeExactly 'visual'
            $report.Decisions.Gate | Should -Be @('G1', 'G2')
            $report.Decisions.RecordPath | Should -Be @('.dev/ux/fixture-checkout/approvals/G1-1.json', '.dev/ux/fixture-checkout/approvals/G2-1.json')
            $report.Decisions.Option | Should -Be @('fixture-option-b', 'fixture-option-b')
            $report.Decisions.Valid | Should -Be @($true, $false)
            $report.Decisions[1].ReasonCode | Should -BeExactly 'MANIFEST_STALE'
            $report.RemainingQuestions | Should -Be @('Which widths are in scope?')
            $report.TargetRefs | Should -Be @('src/checkout')
            $report.PendingDecision.question | Should -BeExactly 'Which direction is approved?'
            @($report.Blockers).Count | Should -Be 1
            $report.Blockers[0].BlockedReason | Should -BeExactly 'human_decision_required'
            $report.Blockers[0].Classification | Should -BeExactly 'waiting_for_human'
            $report.Blockers[0].Detail | Should -BeExactly 'The owner has two directions to compare.'
            $report.MissingPaths | Should -Be @('.dev/ux/fixture-checkout/evidence/fixture-G2.md')
            @($report.ChangedPaths).Count | Should -Be 0
            $report.StaleGates | Should -Be @('G2')
        }

        It 'changed-path' {
            $run = Get-UxFixtureRun -WithPenpot
            $run.File['.dev/ux/fixture-checkout/evidence/fixture-G1.md'] = 'changed'
            $run.File['.dev/ux/fixture-checkout/evidence/fixture-G1.png'] = 'changed'
            $report = Invoke-Resumption -Run $run
            $report.ChangedPaths | Should -Be @('.dev/ux/fixture-checkout/evidence/fixture-G1.md', '.dev/ux/fixture-checkout/evidence/fixture-G1.png')
            @($report.MissingPaths).Count | Should -Be 0
            $report.StaleGates | Should -Be @('G1')
        }

        It 'stale-gate' {
            # A gate that the state already marks stale is reported without a decision.
            $run = Get-UxFixtureRun -Approved 'G1', 'G2'
            $run.State.gates.G2.status = 'stale'
            $report = Invoke-Resumption -Run $run
            $report.StaleGates | Should -Be @('G2')
            $report.Decisions.Gate | Should -Be @('G1')
        }

        It 'receipt-not-found' {
            $report = Invoke-Resumption -Run (Get-UxFixtureRun) -Lookup { $null }
            $report.Decisions[0].Valid | Should -BeFalse
            $report.Decisions[0].ReasonCode | Should -BeExactly 'RECEIPT_NOT_FOUND'
            @($report.StaleGates).Count | Should -Be 0
        }

        It 'record-file-absent' {
            $run = Get-UxFixtureRun
            $run.File.Remove('.dev/ux/fixture-checkout/approvals/G1-1.json')
            $report = Invoke-Resumption -Run $run
            $report.Decisions[0].Valid | Should -BeFalse
            $report.Decisions[0].ReasonCode | Should -BeExactly 'RECORD_MALFORMED'
            $report.MissingPaths | Should -Be @('.dev/ux/fixture-checkout/approvals/G1-1.json')
        }

        It 'record-file-unparseable' {
            $run = Get-UxFixtureRun
            $run.File['.dev/ux/fixture-checkout/approvals/G1-1.json'] = '{'
            $report = Invoke-Resumption -Run $run
            $report.Decisions[0].Valid | Should -BeFalse
            $report.Decisions[0].ReasonCode | Should -BeExactly 'RECORD_MALFORMED'
            @($report.MissingPaths).Count | Should -Be 0
        }

        It 'fixture-not-allowed' {
            (Invoke-Resumption -Run (Get-UxFixtureRun) -AllowFixture $false).Decisions[0].ReasonCode | Should -BeExactly 'FIXTURE_NOT_ALLOWED'
        }

        It 'allow-fixture-passed-through' {
            $decision = (Invoke-Resumption -Run (Get-UxFixtureRun)).Decisions[0]
            $decision.Valid | Should -BeTrue
            $decision.ReasonCode | Should -BeNullOrEmpty
        }

        It '<Id>' -ForEach @(
            @{ Id = 'validator-failed-technical'; Reason = 'validator_failed'; Classification = 'technical_failure' }
            @{ Id = 'none-not-blocked'; Reason = 'none'; Classification = 'not_blocked' }
            @{ Id = 'external-dependency'; Reason = 'external_dependency'; Classification = 'external_dependency' }
        ) {
            $run = Get-UxFixtureRun
            $run.State.blocked_reason = $Reason
            $report = Invoke-Resumption -Run $run
            $report.Blockers[0].BlockedReason | Should -BeExactly $Reason
            $report.Blockers[0].Classification | Should -BeExactly $Classification
        }

        It 'next-action-from-state' {
            $run = Get-UxFixtureRun
            $run.State.next_action = 'Compare the two visual directions.'
            (Invoke-Resumption -Run $run).NextAction | Should -BeExactly 'Compare the two visual directions.'
        }

        It 'manifest-path-derived-from-record-path' {
            $log = [System.Collections.Generic.List[string]]::new()
            $null = Invoke-Resumption -Run (Get-UxFixtureRun) -Log $log
            $log | Should -Contain '.dev/ux/fixture-checkout/approvals/G1-1.manifest.json'
            @($log | Where-Object { $_ -clike '*.manifest.json' } | Select-Object -Unique).Count | Should -Be 1
        }

        It 'missing-state-throws' {
            { Get-UxResumptionReport -StatePath $script:StatePath -ByteReader { $null } -Clock (Get-UxFixtureClock) -ReceiptLookup { $null } } | Should -Throw -ExpectedMessage "*$script:StatePath*"
        }

        It 'invalid-state-throws' {
            $reader = Get-UxFixtureReader -File @{ $script:StatePath = '{' }
            { Get-UxResumptionReport -StatePath $script:StatePath -ByteReader $reader -Clock (Get-UxFixtureClock) -ReceiptLookup { $null } } | Should -Throw -ExpectedMessage "*$script:StatePath*"
        }

        It 'invalid-state-field-throws-<Field>' -ForEach @(
            @{ Field = 'next_action'; Value = '' }
            @{ Field = 'target_refs'; Value = 'src/checkout' }
        ) {
            $run = Get-UxFixtureRun
            $run.State[$Field] = $Value
            { Invoke-Resumption -Run $run } | Should -Throw -ExpectedMessage "*$Field of $script:StatePath*"
        }
    }
}
