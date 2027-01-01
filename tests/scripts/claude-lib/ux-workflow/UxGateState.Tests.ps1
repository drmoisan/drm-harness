#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Gate-state, state-reading, and invalidation tests of UxGateState.psm1 (issue #1326).
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-workflow/UxWorkflow.psm1') -Force -ErrorAction Stop
    . (Join-Path $PSScriptRoot 'UxWorkflow.Fixtures.ps1')
}

AfterAll {
    Remove-Module -Name UxWorkflow -Force -ErrorAction SilentlyContinue
}

Describe 'UxGateState' {
    Context 'gatestate' {
        It '<Id>' -ForEach @(
            @{ Id = 'scope-none-not-started'; Status = @{}; Scope = 'none'; Approved = @() }
            @{ Id = 'scope-none-G1-G2'; Status = @{ G1 = 'approved'; G2 = 'approved'; G3 = 'in_review' }; Scope = 'none'; Approved = @('G1', 'G2') }
            @{ Id = 'scope-preview'; Status = @{ G1 = 'approved'; G2 = 'approved'; G3 = 'approved'; G4 = 'in_review' }; Scope = 'preview'; Approved = @('G1', 'G2', 'G3') }
            @{ Id = 'scope-production'; Status = @{ G1 = 'approved'; G2 = 'approved'; G3 = 'approved'; G4 = 'approved' }; Scope = 'production'; Approved = @('G1', 'G2', 'G3', 'G4') }
            @{ Id = 'G3-stale-not-approved'; Status = @{ G1 = 'approved'; G2 = 'approved'; G3 = 'stale' }; Scope = 'none'; Approved = @('G1', 'G2') }
            @{ Id = 'G3-reopened-not-approved'; Status = @{ G1 = 'approved'; G2 = 'approved'; G3 = 'reopened' }; Scope = 'none'; Approved = @('G1', 'G2') }
            @{ Id = 'G4-stale-preview'; Status = @{ G1 = 'approved'; G2 = 'approved'; G3 = 'approved'; G4 = 'stale' }; Scope = 'preview'; Approved = @('G1', 'G2', 'G3') }
            @{ Id = 'G4-reopened-preview'; Status = @{ G1 = 'approved'; G2 = 'approved'; G3 = 'approved'; G4 = 'reopened' }; Scope = 'preview'; Approved = @('G1', 'G2', 'G3') }
            @{ Id = 'status-case-variant-not-approved'; Status = @{ G3 = 'Approved' }; Scope = 'none'; Approved = @() }
        ) {
            # Arrange
            $state = Get-UxFixtureState
            foreach ($gate in $Status.Keys) { $state.gates[$gate].status = $Status[$gate] }

            # Act
            $result = Get-UxGateState -State $state

            # Assert
            $result.PermittedScope | Should -BeExactly $Scope
            @($result.Gates.Keys) | Should -BeExactly @('G1', 'G2', 'G3', 'G4')
            @($result.Gates.Keys | Where-Object { $result.Gates[$_].Approved }) | Should -Be $Approved
            foreach ($gate in $Status.Keys) { $result.Gates[$gate].Status | Should -BeExactly $Status[$gate] }
        }

        It 'gate-filter-G2' {
            $state = Get-UxFixtureState
            foreach ($gate in 'G1', 'G2', 'G3') { $state.gates[$gate].status = 'approved' }
            $result = Get-UxGateState -State $state -Gate G2
            @($result.Gates.Keys) | Should -Be @('G2')
            $result.Gates['G2'].Approved | Should -BeTrue
            $result.PermittedScope | Should -BeExactly 'preview'
        }

        It 'gate-G5-throws' { { Get-UxGateState -State (Get-UxFixtureState) -Gate G5 } | Should -Throw -ExpectedMessage "*Gate*" }

        It 'state-without-gates-none' { (Get-UxGateState -State @{ fixture = $true }).PermittedScope | Should -BeExactly 'none' }
    }

    Context 'readstate' {
        BeforeAll { $script:StatePath = 'artifacts/orchestration/ux-state.json' }

        It 'valid-matches-get' {
            # Arrange
            $state = (Get-UxFixtureRun -Approved 'G1', 'G2', 'G3').State

            # Act
            $read = Read-UxGateState -StatePath $script:StatePath -ByteReader (Get-UxFixtureReader -File @{ $script:StatePath = $state })
            $get = Get-UxGateState -State $state

            # Assert
            $read.Found | Should -BeTrue
            $read.ReasonCode | Should -BeNullOrEmpty
            $read.PermittedScope | Should -BeExactly 'preview'
            $read.NextAction | Should -BeExactly $state.next_action
            ConvertTo-Json $read.Gates | Should -BeExactly (ConvertTo-Json $get.Gates)
        }

        It '<Id>' -ForEach @(
            @{ Id = 'state-missing'; Code = 'STATE_MISSING' }
            @{ Id = 'state-malformed-invalid-json'; Code = 'STATE_MALFORMED'; Text = '{"artifact_type": "ux-state",' }
            @{ Id = 'state-malformed-artifact-type'; Code = 'STATE_MALFORMED'; Edit = @{ artifact_type = 'orchestrator-state' } }
            @{ Id = 'state-malformed-gates-missing'; Code = 'STATE_MALFORMED'; Edit = @{ gates = '$REMOVED' } }
            @{ Id = 'state-malformed-gates-not-object'; Code = 'STATE_MALFORMED'; Edit = @{ gates = @('G1', 'G2', 'G3', 'G4') } }
            @{ Id = 'state-malformed-gate-value-not-object'; Code = 'STATE_MALFORMED'; Edit = @{ 'gates.G2' = 'approved' } }
            @{ Id = 'state-malformed-gates-missing-G3'; Code = 'STATE_MALFORMED'; Edit = @{ 'gates.G3' = '$REMOVED' } }
            @{ Id = 'state-malformed-gates-extra-G5'; Code = 'STATE_MALFORMED'; Edit = @{ 'gates.G5' = @{ status = 'approved' } } }
            @{ Id = 'state-malformed-status-done'; Code = 'STATE_MALFORMED'; Edit = @{ 'gates.G4.status' = 'done' } }
        ) {
            # Arrange: every gate is approved, so a wrong acceptance would permit production.
            $row = $_
            $state = (Get-UxFixtureRun -Approved 'G1', 'G2', 'G3', 'G4').State
            $file = @{}
            if ($row.ContainsKey('Text')) { $file[$script:StatePath] = $row.Text }
            if ($row.ContainsKey('Edit')) { $file[$script:StatePath] = Edit-UxFixture -InputObject $state -Edit $row.Edit }

            # Act
            $result = Read-UxGateState -StatePath $script:StatePath -ByteReader (Get-UxFixtureReader -File $file)

            # Assert
            $result.Found | Should -BeFalse
            $result.ReasonCode | Should -BeExactly $Code
            $null -eq $result.Gates | Should -BeTrue
            $result.PermittedScope | Should -BeExactly 'none'
            $result.NextAction | Should -Match ([regex]::Escape($script:StatePath))
        }

        It 'refusal-scope-none-next-action' {
            $result = Read-UxGateState -StatePath $script:StatePath -ByteReader { $null }
            $result.PermittedScope | Should -BeExactly 'none'
            $result.NextAction | Should -Match ([regex]::Escape($script:StatePath))
        }

        It 'gate-filter' {
            $reader = Get-UxFixtureReader -File @{ $script:StatePath = (Get-UxFixtureRun -Approved 'G1', 'G2', 'G3').State }
            $result = Read-UxGateState -StatePath $script:StatePath -ByteReader $reader -Gate G3
            @($result.Gates.Keys) | Should -Be @('G3')
            $result.PermittedScope | Should -BeExactly 'preview'
        }

        It 'reads-only-through-byte-reader' {
            $log = [System.Collections.Generic.List[string]]::new()
            $null = Read-UxGateState -StatePath $script:StatePath -ByteReader (Get-UxFixtureReader -File @{ $script:StatePath = Get-UxFixtureState } -Log $log)
            $log | Should -Be @($script:StatePath)
        }
    }

    Context 'invalidation' {
        BeforeAll {
            function Invoke-Invalidation {
                # Run the invalidation over a fixture run with the given changes.
                param([hashtable] $Run, [string[]] $Tag = @(), [string[]] $Path = @())
                return Get-UxInvalidatedGates -State $Run.State -ApprovalRecords @($Run.Record.Values) -ChangedInputTags $Tag -ChangedPaths $Path -ByteReader (Get-UxFixtureReader -File $Run.File)
            }
        }

        It 'UX-08' {
            # Arrange: only G3 depends on the tokens input.
            $run = Get-UxFixtureRun -Approved 'G1', 'G2', 'G3', 'G4' -DependsOn @{ G3 = 'input:tokens' }

            # Act
            $result = Invoke-Invalidation -Run $run -Tag 'tokens', 'footer-copy'

            # Assert
            $result.ReopenedGates | Should -Be @('G3', 'G4')
            @($result.StaleApprovals).Count | Should -Be 0
            @($result.Corrections).Count | Should -Be 1
            $result.Corrections[0].Value | Should -BeExactly 'footer-copy'
            $result.Corrections[0].Materiality | Should -BeExactly 'pending_review'

            # A changed evidence file makes its approval stale, with no tag involved.
            $stale = Invoke-Invalidation -Run $run -Path '.dev/ux/fixture-checkout/evidence/fixture-G4.md'
            $stale.StaleApprovals.Gate | Should -Be @('G4')
            $stale.ReopenedGates | Should -Be @('G4')
        }

        It 'two-step-closure' {
            $run = Get-UxFixtureRun -Approved 'G1', 'G2', 'G3', 'G4' -DependsOn @{ G2 = 'input:brief' }
            (Invoke-Invalidation -Run $run -Tag 'brief').ReopenedGates | Should -Be @('G2', 'G3', 'G4')
        }

        It 'untagged-tag-correction' {
            $result = Invoke-Invalidation -Run (Get-UxFixtureRun -Approved 'G1', 'G2') -Tag 'footer-copy'
            @($result.ReopenedGates).Count | Should -Be 0
            "$($result.Corrections.Kind) $($result.Corrections.Value) $($result.Corrections.Materiality)" | Should -BeExactly 'input footer-copy pending_review'
        }

        It 'untagged-path-correction' {
            $result = Invoke-Invalidation -Run (Get-UxFixtureRun -Approved 'G1', 'G2') -Path 'docs/unlisted.md'
            @($result.ReopenedGates).Count | Should -Be 0
            "$($result.Corrections.Kind) $($result.Corrections.Value) $($result.Corrections.Materiality)" | Should -BeExactly 'path docs/unlisted.md pending_review'
        }

        It '<Id>' -ForEach @(
            @{ Id = 'manifest-hash-recomputed-stale'; Text = 'changed' }
            @{ Id = 'unreadable-manifest-stale'; Text = $null }
        ) {
            # Arrange: the record and the state keep the same hash; only the manifest bytes differ.
            $run = Get-UxFixtureRun -Approved 'G1', 'G2'
            $run.Record.G2.manifest_sha256 | Should -BeExactly $run.State.gates.G2.manifest_sha256
            if ($null -eq $Text) { $run.File.Remove($run.ManifestPath.G2) } else { $run.File[$run.ManifestPath.G2] += $Text }

            # Act
            $result = Invoke-Invalidation -Run $run

            # Assert
            $result.StaleApprovals.Gate | Should -Be @('G2')
            $result.StaleApprovals.ManifestPath | Should -Be @($run.ManifestPath.G2)
            $result.ReopenedGates | Should -Be @('G2')
        }

        It 'penpot-export-path-stale' {
            $result = Invoke-Invalidation -Run (Get-UxFixtureRun -Approved 'G1', 'G2', 'G3' -WithPenpot) -Path '.dev/ux/fixture-checkout/evidence/fixture-G2.png'
            $result.StaleApprovals.Gate | Should -Be @('G2')
            $result.ReopenedGates | Should -Be @('G2', 'G3')
            @($result.Corrections).Count | Should -Be 0
        }

        It 'superseded-record-ignored' {
            # Arrange: an earlier G1 record has another hash, its own tag, and no manifest.
            $run = Get-UxFixtureRun -Approved 'G1'
            $superseded = Get-UxFixtureRecord -Gate G1 -ManifestSha256 ('d' * 64)
            $superseded.depends_on = @('input:old-brief')
            $run.Record.superseded = $superseded

            # Act
            $result = Invoke-Invalidation -Run $run -Tag 'old-brief'

            # Assert
            @($result.ReopenedGates).Count + @($result.StaleApprovals).Count | Should -Be 0
            $result.Corrections.Value | Should -Be @('old-brief')
        }

        It 'state-not-modified' {
            $run = Get-UxFixtureRun -Approved 'G1', 'G2' -DependsOn @{ G1 = 'input:brief' }
            $before = ConvertTo-Json -InputObject $run.State -Depth 12
            (Invoke-Invalidation -Run $run -Tag 'brief' -Path 'docs/unlisted.md').ReopenedGates | Should -Be @('G1', 'G2')
            ConvertTo-Json -InputObject $run.State -Depth 12 | Should -BeExactly $before
        }
    }
}
