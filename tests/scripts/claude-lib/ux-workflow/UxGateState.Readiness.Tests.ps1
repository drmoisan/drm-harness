#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Readiness tests of Test-UxGateReadiness (issue #1326).
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-workflow/UxWorkflow.psm1') -Force -ErrorAction Stop
    . (Join-Path $PSScriptRoot 'UxWorkflow.Fixtures.ps1')
}

AfterAll {
    Remove-Module -Name UxWorkflow -Force -ErrorAction SilentlyContinue
}

Describe 'UxGateState readiness' {
    BeforeAll {
        function Get-ReviewRun {
            # Return a run in which the gates before -Gate are approved and -Gate is in review.
            param([string] $Gate = 'G2')
            $order = 'G1', 'G2', 'G3', 'G4'
            $run = Get-UxFixtureRun -Approved @($order[0..[array]::IndexOf($order, $Gate)]) -WithPenpot
            $run.State.gates[$Gate].status = 'in_review'
            return $run
        }

        function Invoke-Readiness {
            # Check the readiness of a gate; a fixture profile is supplied unless -NoProfile is set.
            param([hashtable] $Run, [string] $Gate = 'G2', [string] $ManifestPath = $Run.ManifestPath[$Gate], [switch] $NoProfile)
            $arguments = @{ State = $Run.State; Gate = $Gate; ManifestPath = $ManifestPath; ByteReader = (Get-UxFixtureReader -File $Run.File) }
            if (-not $NoProfile) { $arguments.Profile = [pscustomobject]@{ profile_id = 'fixture-profile' } }
            $result = Test-UxGateReadiness @arguments
            $result.NextAction | Should -Match '\S' -Because 'every result states a next action'
            return $result
        }
    }

    Context 'readiness' {
        It 'upstream-not-approved' {
            $run = Get-ReviewRun -Gate G3
            $run.State.gates.G2.status = 'stale'
            $result = Invoke-Readiness -Run $run -Gate G3
            $result.Ready | Should -BeFalse
            $result.ReasonCodes | Should -Be @('UPSTREAM_NOT_APPROVED')
            $result.NextAction | Should -Match 'G2'
        }

        It '<Id>' -ForEach @(
            @{ Id = 'material-missing-manifest'; Path = '.dev/ux/fixture-checkout/approvals/G2-1.manifest.json'; Content = $null; Code = 'REVIEW_MATERIAL_MISSING' }
            @{ Id = 'material-entry-missing'; Path = '.dev/ux/fixture-checkout/evidence/fixture-G2.md'; Content = $null; Code = 'REVIEW_MATERIAL_MISSING' }
            @{ Id = 'material-penpot-export-missing'; Path = '.dev/ux/fixture-checkout/evidence/fixture-G2.png'; Content = $null; Code = 'REVIEW_MATERIAL_MISSING' }
            @{ Id = 'material-changed'; Path = '.dev/ux/fixture-checkout/evidence/fixture-G2.md'; Content = 'changed'; Code = 'REVIEW_MATERIAL_CHANGED' }
            @{ Id = 'material-penpot-export-changed'; Path = '.dev/ux/fixture-checkout/evidence/fixture-G2.png'; Content = 'changed'; Code = 'REVIEW_MATERIAL_CHANGED' }
        ) {
            # Arrange
            $run = Get-ReviewRun
            if ($null -eq $Content) { $run.File.Remove($Path) } else { $run.File[$Path] = $Content }

            # Act
            $result = Invoke-Readiness -Run $run

            # Assert
            $result.Ready | Should -BeFalse
            $result.ReasonCodes | Should -Be @($Code)
            $result.NextAction | Should -Match ([regex]::Escape($Path))
        }

        It '<ManifestId>' -ForEach @(
            @{ ManifestId = 'material-empty-manifest'; Text = '{"schema_version": 1, "gate": "G2", "workflow_slug": "fixture-checkout", "entries": []}' }
            @{ ManifestId = 'material-malformed-manifest'; Text = '{' }
        ) {
            $run = Get-ReviewRun
            $run.File[$run.ManifestPath.G2] = $Text
            $result = Invoke-Readiness -Run $run
            $result.ReasonCodes | Should -Be @('REVIEW_MATERIAL_MISSING')
            $result.NextAction | Should -Match ([regex]::Escape($run.ManifestPath.G2))
        }

        It 'material-state-hash-differs' {
            $run = Get-ReviewRun
            $run.State.gates.G2.manifest_sha256 = 'd' * 64
            (Invoke-Readiness -Run $run).ReasonCodes | Should -Be @('REVIEW_MATERIAL_CHANGED')
        }

        It 'material-null-state-hash-ready' {
            $run = Get-ReviewRun
            $run.State.gates.G2.manifest_sha256 = $null
            (Invoke-Readiness -Run $run).Ready | Should -BeTrue

            # With a null state hash, an unreadable manifest is still missing material.
            $run.File.Remove($run.ManifestPath.G2)
            (Invoke-Readiness -Run $run).ReasonCodes | Should -Be @('REVIEW_MATERIAL_MISSING')
        }

        It '<FindingId>' -ForEach @(
            @{ FindingId = 'finding-open'; Gate = 'G2'; Disposition = 'open'; Code = @('BLOCKING_FINDING_OPEN') }
            @{ FindingId = 'finding-resolved-ignored'; Gate = 'G2'; Disposition = 'resolved'; Code = @() }
            @{ FindingId = 'finding-accepted-ignored'; Gate = 'G2'; Disposition = 'accepted'; Code = @() }
            @{ FindingId = 'finding-other-gate-ignored'; Gate = 'G3'; Disposition = 'open'; Code = @() }
        ) {
            $run = Get-ReviewRun
            $run.State.blocking_findings = @(@{ id = 'fixture-finding-1'; gate = $Gate; disposition = $Disposition })
            $result = Invoke-Readiness -Run $run
            @($result.ReasonCodes) | Should -Be $Code
            $result.Ready | Should -Be ($Code.Count -eq 0)
            if ($Code) { $result.NextAction | Should -Match 'fixture-finding-1' }
        }

        It 'profile-not-selected-<_>' -ForEach 'G3', 'G4' {
            $run = Get-ReviewRun -Gate $_
            (Invoke-Readiness -Run $run -Gate $_ -NoProfile).ReasonCodes | Should -Be @('PROFILE_NOT_SELECTED')
            (Invoke-Readiness -Run $run -Gate $_).Ready | Should -BeTrue
        }

        It '<_>-no-profile-ready' -ForEach 'G1', 'G2' {
            (Invoke-Readiness -Run (Get-ReviewRun -Gate $_) -Gate $_ -NoProfile).Ready | Should -BeTrue
        }

        It 'refused-profile-result-not-selected' {
            # The whole refusal object of Get-UxApplicationProfile is not a profile.
            $run = Get-ReviewRun -Gate G3
            $refusal = Get-UxApplicationProfile -SelectionPath 'fixture-absent' -ProfileRoot 'fixture-root' -ByteReader { $null }
            (Test-UxGateReadiness -State $run.State -Gate G3 -ManifestPath $run.ManifestPath.G3 -ByteReader (Get-UxFixtureReader -File $run.File) -Profile $refusal).ReasonCodes | Should -Be @('PROFILE_NOT_SELECTED')
        }

        It 'ready-next-action' {
            $result = Invoke-Readiness -Run (Get-ReviewRun)
            $result.Ready | Should -BeTrue
            @($result.ReasonCodes).Count | Should -Be 0
            $result.NextAction | Should -Match 'G2'
        }

        It 'UX-10' {
            # Arrange: every refusal condition holds at once for G3.
            $run = Get-ReviewRun -Gate G3
            $run.State.gates.G1.status = 'reopened'
            $run.File.Remove('.dev/ux/fixture-checkout/evidence/fixture-G3.md')
            $run.File['.dev/ux/fixture-checkout/evidence/fixture-G3.png'] = 'changed'
            $run.State.blocking_findings = @(@{ id = 'fixture-finding-1'; gate = 'G3'; disposition = 'open' })

            # Act
            $result = Invoke-Readiness -Run $run -Gate G3 -NoProfile

            # Assert
            $result.Ready | Should -BeFalse
            $result.ReasonCodes | Should -Be @('UPSTREAM_NOT_APPROVED', 'REVIEW_MATERIAL_MISSING', 'REVIEW_MATERIAL_CHANGED', 'BLOCKING_FINDING_OPEN', 'PROFILE_NOT_SELECTED')
        }
    }
}
