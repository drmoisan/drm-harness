#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of UxProfile.psm1 (issue #1326, schemas S5 and S6).
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-workflow/UxWorkflow.psm1') -Force -ErrorAction Stop
    . (Join-Path $PSScriptRoot 'UxWorkflow.Fixtures.ps1')
}

AfterAll {
    Remove-Module -Name UxWorkflow -Force -ErrorAction SilentlyContinue
}

Describe 'UxProfile' {
    BeforeAll {
        $script:Selection = '.dev/ux/application-profile.json'
        $script:ProfileDirectory = Join-Path $script:RepoRoot '.claude/lib/ux-workflow/profiles'

        function Get-ProfileContent {
            # Return a valid fixture profile.
            return @{
                schema_version       = 1
                profile_id           = 'fixture-profile'
                description          = 'Fixture profile.'
                production_paths     = @('src/**')
                preview_paths        = @('previews/**')
                boundary_checks      = @('http')
                capture_window_sizes = @(@{ name = 'desktop'; width = 1440; height = 900 })
                fixture              = $true
            }
        }

        function Invoke-ProfileRead {
            # Read the fixture selection and profile, each given as an object or as raw text.
            param([object] $Selection = @{ schema_version = 1; profile_id = 'fixture-profile'; fixture = $true }, [object] $Content = (Get-ProfileContent))
            $reader = Get-UxFixtureReader -File @{ $script:Selection = $Selection; 'profiles/fixture-profile.json' = $Content }
            return Get-UxApplicationProfile -SelectionPath $script:Selection -ProfileRoot 'profiles' -ByteReader $reader
        }

        function Read-ShippedProfile {
            # Read a shipped profile through its real repository bytes and a fixture selection.
            param([string] $ProfileId)
            $path = "$script:ProfileDirectory/$ProfileId.json"
            $file = @{ $script:Selection = @{ schema_version = 1; profile_id = $ProfileId; fixture = $true }; $path = [System.IO.File]::ReadAllBytes($path) }
            return Get-UxApplicationProfile -SelectionPath $script:Selection -ProfileRoot $script:ProfileDirectory -ByteReader (Get-UxFixtureReader -File $file)
        }
    }

    Context 'shipped' {
        It '<ProfileId>-<Field>' -ForEach @(
            @{ ProfileId = 'web-react'; Field = 'boundary_checks'; Expected = @('http') }
            @{ ProfileId = 'web-react'; Field = 'production_paths'; Expected = @('src/**') }
            @{ ProfileId = 'web-react'; Field = 'preview_paths'; Expected = @('previews/**', '.storybook/**', 'mocks/**') }
            @{ ProfileId = 'electron-react-sidecar'; Field = 'boundary_checks'; Expected = @('http', 'ipc', 'sidecar_lifecycle') }
            @{ ProfileId = 'electron-react-sidecar'; Field = 'production_paths'; Expected = @('src/main/**', 'src/preload/**', 'src/renderer/**', 'sidecar/**') }
            @{ ProfileId = 'electron-react-sidecar'; Field = 'preview_paths'; Expected = @('previews/**', '.storybook/**', 'mocks/**') }
        ) {
            (Read-ShippedProfile -ProfileId $ProfileId).Profile.$Field | Should -BeExactly $Expected
        }

        It '<_>-capture_window_sizes' -ForEach 'web-react', 'electron-react-sidecar' {
            $sizes = (Read-ShippedProfile -ProfileId $_).Profile.capture_window_sizes
            @($sizes | ForEach-Object { "$($_.name) $($_.width)x$($_.height)" }) | Should -BeExactly @('desktop 1440x900', 'narrow 390x844')
        }

        It '<_>-validates' -ForEach 'web-react', 'electron-react-sidecar' {
            $result = Read-ShippedProfile -ProfileId $_
            $result.Found | Should -BeTrue -Because $result.NextAction
            $result.Profile.profile_id | Should -BeExactly $_
        }

        It '<_>-paths-disjoint' -ForEach 'web-react', 'electron-react-sidecar' {
            $shipped = (Read-ShippedProfile -ProfileId $_).Profile
            @($shipped.production_paths | Where-Object { $shipped.preview_paths -ccontains $_ }) | Should -BeNullOrEmpty
        }

        It '<_>-evidence-viewports-absent' -ForEach 'web-react', 'electron-react-sidecar' {
            $shipped = (Read-ShippedProfile -ProfileId $_).Profile
            $shipped.PSObject.Properties.Name | Should -Contain 'evidence_viewports'
            $null -eq $shipped.evidence_viewports | Should -BeTrue
        }
    }

    Context 'read' {
        It 'selection-absent-not-selected' {
            $result = Get-UxApplicationProfile -SelectionPath $script:Selection -ProfileRoot 'profiles' -ByteReader { $null }
            $result.Found | Should -BeFalse
            $result.ReasonCode | Should -BeExactly 'PROFILE_NOT_SELECTED'
            $null -eq $result.Profile | Should -BeTrue
            $result.NextAction | Should -Match ([regex]::Escape($script:Selection))
        }

        It 'never-electron-without-selection' {
            # Every profile file is readable, and only the selection is absent.
            $file = @{}
            foreach ($id in 'web-react', 'electron-react-sidecar') { $file["profiles/$id.json"] = [System.IO.File]::ReadAllBytes("$script:ProfileDirectory/$id.json") }
            $result = Get-UxApplicationProfile -SelectionPath $script:Selection -ProfileRoot 'profiles' -ByteReader (Get-UxFixtureReader -File $file)
            $null -eq $result.Profile | Should -BeTrue
            $result.ReasonCode | Should -BeExactly 'PROFILE_NOT_SELECTED'
        }

        It 'reads-only-through-byte-reader' {
            $log = [System.Collections.Generic.List[string]]::new()
            $reader = Get-UxFixtureReader -Log $log -File @{ $script:Selection = @{ schema_version = 1; profile_id = 'fixture-profile' }; 'fixture-root/fixture-profile.json' = Get-ProfileContent }
            (Get-UxApplicationProfile -SelectionPath $script:Selection -ProfileRoot 'fixture-root' -ByteReader $reader).Found | Should -BeTrue
            $log | Should -Be @($script:Selection, 'fixture-root/fixture-profile.json')
        }

        It 'selection-production-override' {
            $result = Invoke-ProfileRead -Selection @{ schema_version = 1; profile_id = 'fixture-profile'; production_paths = @('app/**', 'lib/**') }
            $result.Profile.production_paths | Should -BeExactly @('app/**', 'lib/**')
            $result.Profile.preview_paths | Should -BeExactly @('previews/**')
        }

        It 'selection-preview-override' {
            $result = Invoke-ProfileRead -Selection @{ schema_version = 1; profile_id = 'fixture-profile'; preview_paths = @('demo/**') }
            $result.Profile.preview_paths | Should -BeExactly @('demo/**')
            $result.Profile.production_paths | Should -BeExactly @('src/**')
        }

        It 'profile-file-absent-unknown' {
            $result = Invoke-ProfileRead -Selection @{ schema_version = 1; profile_id = 'fixture-unknown' }
            $result.Found | Should -BeFalse
            $result.ReasonCode | Should -BeExactly 'PROFILE_UNKNOWN'
        }

        It 'next-action-on-every-refusal' {
            $refusal = @(
                Get-UxApplicationProfile -SelectionPath $script:Selection -ProfileRoot 'profiles' -ByteReader { $null }
                Invoke-ProfileRead -Selection '{'
                Invoke-ProfileRead -Selection @{ schema_version = 1; profile_id = 'fixture-unknown' }
                Invoke-ProfileRead -Content '{'
            )
            $refusal.ReasonCode | Should -BeExactly @('PROFILE_NOT_SELECTED', 'SELECTION_MALFORMED', 'PROFILE_UNKNOWN', 'PROFILE_MALFORMED')
            @($refusal | Where-Object { [string]::IsNullOrWhiteSpace($_.NextAction) }) | Should -BeNullOrEmpty
        }

        It 'valid-evidence-viewports' {
            $content = Get-ProfileContent
            $content.evidence_viewports = @(@{ name = 'wide-desktop'; width = 1920; height = 1080 }, @{ name = 'phone'; width = 390; height = 844 })
            $result = Invoke-ProfileRead -Content $content
            $result.Found | Should -BeTrue -Because $result.NextAction
            @($result.Profile.evidence_viewports | ForEach-Object { "$($_.name) $($_.width)x$($_.height)" }) | Should -BeExactly @('wide-desktop 1920x1080', 'phone 390x844')
        }

        It 'schema-version-one-point-zero' {
            $text = (ConvertTo-Json -InputObject (Get-ProfileContent) -Depth 5) -replace '"schema_version": 1\b', '"schema_version": 1.0'
            $text | Should -Match '1\.0'
            (Invoke-ProfileRead -Content $text).Found | Should -BeTrue
        }

        It 'selection-schema-version-one-point-zero' {
            (Invoke-ProfileRead -Selection '{"schema_version": 1.0, "profile_id": "fixture-profile"}').Found | Should -BeTrue
        }

        It 'description-no-break-space' {
            $content = Get-ProfileContent
            $content.description = "$([char]0xA0)"
            (Invoke-ProfileRead -Content $content).Found | Should -BeTrue
        }
    }

    Context 'selection' {
        It '<Id>' -ForEach @(
            @{ Id = 'not-json'; Text = '{"schema_version": 1' }
            @{ Id = 'schema-version-missing'; Edit = @{ schema_version = '$REMOVED' } }
            @{ Id = 'schema-version-2'; Edit = @{ schema_version = 2 } }
            @{ Id = 'schema-version-bool'; Edit = @{ schema_version = $true } }
            @{ Id = 'profile-id-missing'; Edit = @{ profile_id = '$REMOVED' } }
            @{ Id = 'profile-id-not-string'; Edit = @{ profile_id = 1 } }
            @{ Id = 'profile-id-not-kebab'; Edit = @{ profile_id = '../fixture-profile' } }
            @{ Id = 'production-paths-not-list'; Edit = @{ production_paths = 'app/**' } }
            @{ Id = 'production-paths-empty'; Edit = @{ production_paths = @() } }
            @{ Id = 'production-paths-empty-entry'; Edit = @{ production_paths = @('app/**', '') } }
            @{ Id = 'preview-paths-not-list'; Edit = @{ preview_paths = 'demo/**' } }
            @{ Id = 'preview-paths-empty'; Edit = @{ preview_paths = @() } }
            @{ Id = 'preview-paths-empty-entry'; Edit = @{ preview_paths = @('') } }
            @{ Id = 'preview-paths-whitespace-entry'; Edit = @{ preview_paths = @(" `t") } }
            @{ Id = 'override-overlap'; Edit = @{ production_paths = @('previews/**') } }
        ) {
            # Arrange
            $selection = if ($_.ContainsKey('Text')) { $_.Text } else { Edit-UxFixture -InputObject @{ schema_version = 1; profile_id = 'fixture-profile'; fixture = $true } -Edit $_.Edit }

            # Act
            $result = Invoke-ProfileRead -Selection $selection

            # Assert
            $result.Found | Should -BeFalse
            $result.ReasonCode | Should -BeExactly 'SELECTION_MALFORMED'
            $null -eq $result.Profile | Should -BeTrue
        }
    }

    Context 'profile' {
        It '<Id>' -ForEach @(
            @{ Id = 'not-json'; Text = '{"schema_version": 1' }
            @{ Id = 'schema-version-missing'; Edit = @{ schema_version = '$REMOVED' }; Match = 'schema_version' }
            @{ Id = 'schema-version-2'; Edit = @{ schema_version = 2 }; Match = 'schema_version' }
            @{ Id = 'schema-version-bool'; Edit = @{ schema_version = $true }; Match = 'schema_version' }
            @{ Id = 'profile-id-missing'; Edit = @{ profile_id = '$REMOVED' }; Match = 'profile_id' }
            @{ Id = 'profile-id-not-kebab'; Edit = @{ profile_id = 'Fixture_Profile' }; Match = 'profile_id' }
            @{ Id = 'profile-id-not-base-name'; Edit = @{ profile_id = 'fixture-other' }; Match = 'profile_id' }
            @{ Id = 'description-missing'; Edit = @{ description = '$REMOVED' }; Match = 'description' }
            @{ Id = 'description-empty'; Edit = @{ description = '' }; Match = 'description' }
            @{ Id = 'description-whitespace'; Edit = @{ description = " `n" }; Match = 'description' }
            @{ Id = 'production-paths-missing'; Edit = @{ production_paths = '$REMOVED' }; Match = 'production_paths' }
            @{ Id = 'production-paths-empty'; Edit = @{ production_paths = @() }; Match = 'production_paths' }
            @{ Id = 'production-paths-not-list'; Edit = @{ production_paths = 'src/**' }; Match = 'production_paths' }
            @{ Id = 'preview-paths-missing'; Edit = @{ preview_paths = '$REMOVED' }; Match = 'preview_paths' }
            @{ Id = 'preview-paths-empty'; Edit = @{ preview_paths = @() }; Match = 'preview_paths' }
            @{ Id = 'preview-paths-not-list'; Edit = @{ preview_paths = 'previews/**' }; Match = 'preview_paths' }
            @{ Id = 'empty-pattern-production'; Edit = @{ production_paths = @('src/**', '') }; Match = 'production_paths' }
            @{ Id = 'empty-pattern-preview'; Edit = @{ preview_paths = @('') }; Match = 'preview_paths' }
            @{ Id = 'production-path-leading-slash'; Edit = @{ production_paths = @('/src/**') }; Match = 'production_paths' }
            @{ Id = 'preview-path-drive-prefix'; Edit = @{ preview_paths = @('C:/previews/**') }; Match = 'preview_paths' }
            @{ Id = 'pattern-in-both'; Edit = @{ preview_paths = @('previews/**', 'src/**') }; Match = 'both path lists' }
            @{ Id = 'boundary-checks-missing'; Edit = @{ boundary_checks = '$REMOVED' }; Match = 'boundary_checks' }
            @{ Id = 'boundary-check-unknown'; Edit = @{ boundary_checks = @('http', 'grpc') }; Match = 'boundary_checks' }
            @{ Id = 'boundary-checks-not-list'; Edit = @{ boundary_checks = 'http' }; Match = 'boundary_checks' }
            @{ Id = 'capture-sizes-missing'; Edit = @{ capture_window_sizes = '$REMOVED' }; Match = 'capture_window_sizes' }
            @{ Id = 'capture-sizes-not-list'; Edit = @{ capture_window_sizes = @{ name = 'desktop'; width = 1; height = 1 } }; Match = 'capture_window_sizes' }
            @{ Id = 'capture-size-entry-not-object'; Edit = @{ capture_window_sizes = @('desktop') }; Match = 'capture_window_sizes' }
            @{ Id = 'capture-sizes-empty'; Edit = @{ capture_window_sizes = @() }; Match = 'capture_window_sizes' }
            @{ Id = 'capture-width-zero'; Edit = @{ capture_window_sizes = @(@{ name = 'desktop'; width = 0; height = 900 }) }; Match = 'width' }
            @{ Id = 'capture-height-negative'; Edit = @{ capture_window_sizes = @(@{ name = 'desktop'; width = 1440; height = -1 }) }; Match = 'height' }
            @{ Id = 'capture-width-not-integer'; Edit = @{ capture_window_sizes = @(@{ name = 'desktop'; width = 1440.5; height = 900 }) }; Match = 'width' }
            @{ Id = 'capture-width-above-int32'; Edit = @{ capture_window_sizes = @(@{ name = 'desktop'; width = 3000000000; height = 900 }) }; Match = 'width' }
            @{ Id = 'capture-name-repeated'; Edit = @{ capture_window_sizes = @(@{ name = 'desktop'; width = 1; height = 1 }, @{ name = 'desktop'; width = 2; height = 2 }) }; Match = 'repeated' }
            @{ Id = 'capture-name-missing'; Edit = @{ capture_window_sizes = @(@{ width = 1440; height = 900 }) }; Match = 'name' }
            @{ Id = 'viewports-not-list'; Edit = @{ evidence_viewports = @{ name = 'phone'; width = 1; height = 1 } }; Match = 'evidence_viewports' }
            @{ Id = 'viewports-null'; Edit = @{ evidence_viewports = $null }; Match = 'evidence_viewports' }
            @{ Id = 'viewports-empty'; Edit = @{ evidence_viewports = @() }; Match = 'evidence_viewports' }
            @{ Id = 'viewport-width-zero'; Edit = @{ evidence_viewports = @(@{ name = 'phone'; width = 0; height = 1 }) }; Match = 'width' }
            @{ Id = 'viewport-height-not-integer'; Edit = @{ evidence_viewports = @(@{ name = 'phone'; width = 1; height = '1' }) }; Match = 'height' }
            @{ Id = 'viewport-name-repeated'; Edit = @{ evidence_viewports = @(@{ name = 'phone'; width = 1; height = 1 }, @{ name = 'phone'; width = 2; height = 2 }) }; Match = 'repeated' }
            @{ Id = 'viewport-name-not-kebab'; Edit = @{ evidence_viewports = @(@{ name = 'Wide Desktop'; width = 1; height = 1 }) }; Match = 'kebab-case' }
            @{ Id = 'viewport-extra-key'; Edit = @{ evidence_viewports = @(@{ name = 'phone'; width = 1; height = 1; scale = 2 }) }; Match = 'only name, width, and height' }
            @{ Id = 'viewport-missing-name'; Edit = @{ evidence_viewports = @(@{ width = 1; height = 1 }) }; Match = 'name' }
            @{ Id = 'viewport-missing-width'; Edit = @{ evidence_viewports = @(@{ name = 'phone'; height = 1 }) }; Match = 'width' }
            @{ Id = 'viewport-missing-height'; Edit = @{ evidence_viewports = @(@{ name = 'phone'; width = 1 }) }; Match = 'height' }
        ) {
            # Arrange
            $content = if ($_.ContainsKey('Text')) { $_.Text } else { Edit-UxFixture -InputObject (Get-ProfileContent) -Edit $_.Edit }
            $expected = if ($_.ContainsKey('Match')) { $_.Match } else { 'not a JSON object' }

            # Act
            $result = Invoke-ProfileRead -Content $content

            # Assert
            $result.Found | Should -BeFalse
            $result.ReasonCode | Should -BeExactly 'PROFILE_MALFORMED'
            $result.NextAction | Should -Match ([regex]::Escape($expected))
        }
    }
}
