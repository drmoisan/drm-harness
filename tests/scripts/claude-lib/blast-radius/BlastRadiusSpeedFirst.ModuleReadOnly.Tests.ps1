#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the read-only module check of the speed-first pricing (issue #1307, CR-2).

.DESCRIPTION
    Proves the class of a shared module for each state of the access list, and that the check resolves no
    path that cannot change the class. Classes and errors are observed through
    Get-BlastRadiusSpeedFirstPairDecision, and the work by mocks of the two configuration functions in the
    scope of BlastRadiusSpeedFirst. Every radius and configuration is in memory.
#>

BeforeAll {
    $library = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/blast-radius").Path
    Import-Module (Join-Path $library 'BlastRadius.psm1') -Force
    Import-Module (Join-Path $library 'BlastRadiusScheduling.psm1') -Force
    Import-Module (Join-Path $library 'BlastRadiusSpeedFirst.psm1') -Force

    function Get-FixtureConfig {
        # A configuration with two modules; the tolerance uses the built-in speed-first defaults.
        return @{
            modules            = @{ config = @('config/**'); docs = @('docs/**') }
            conflict_tolerance = @{
                tolerance_percent = 100
                weights           = @{ same_file = 90; possible_overlap = 20; append_only = 10; module = 10; separable = 15; contract = 90 }
                band_durations    = @{ C1 = 30; C2 = 45; C3 = 90; C4 = 180 }
                default_band      = 'C1'
                append_only_paths = @()
            }
        }
    }

    function Get-FixtureRadius {
        # A radius in the module config with the given paths.
        param([AllowEmptyCollection()] [string[]] $Path = @())
        return @{ paths = $Path; modules = @('config'); shared_surfaces = @(); contracts = @(); source = 'declared'; computed_at = '2026-12-30T00-00' }
    }

    function Get-FixtureClass {
        # The class of the pair (A, B), whose only common element is the module config.
        param([string[]] $PathA = @(), [string[]] $PathB = @(), [object] $AccessA, [object] $AccessB, [hashtable] $Config = (Get-FixtureConfig))
        $tolerance = Get-ConfigConflictTolerance -Config (Get-FixtureConfig)
        $decision = Get-BlastRadiusSpeedFirstPairDecision -RadiusA (Get-FixtureRadius -Path $PathA) -RadiusB (Get-FixtureRadius -Path $PathB) -Config $Config -Tolerance $tolerance -Reason 'module_overlap' -AccessA $AccessA -AccessB $AccessB
        return $decision['cost_class']
    }

    function Add-ResolverMock {
        # Count the path resolutions; a path below config/ is in the module config.
        Mock Resolve-BlastRadiusModule -ModuleName BlastRadiusSpeedFirst { if ($PathEntry[0] -clike 'config/*') { 'config' } }
    }
}

Describe 'Read-only module check of the speed-first pricing (issue #1307)' {
    It 'SMR-NO-ACCESS is mergeable and resolves no path without an access list' {
        # Arrange
        Add-ResolverMock

        # Act
        $class = Get-FixtureClass -PathA 'config/a.json', 'config/b.json' -PathB 'config/c.json'

        # Assert
        $class | Should -BeExactly 'mergeable'
        Should -Invoke Resolve-BlastRadiusModule -ModuleName BlastRadiusSpeedFirst -Times 0 -Exactly
    }

    It 'SMR-EMPTY-READ-PATHS is mergeable and resolves no path when read_paths is <Case>' -ForEach @(
        @{ Case = 'absent'; Access = @{ separable_paths = @('config/a.json') } }
        @{ Case = 'null'; Access = @{ read_paths = $null } }
        @{ Case = 'empty'; Access = @{ read_paths = @() } }
    ) {
        # Arrange
        Add-ResolverMock

        # Act
        $class = Get-FixtureClass -PathA 'config/a.json' -PathB 'config/c.json' -AccessA $Access -AccessB $Access

        # Assert
        $class | Should -BeExactly 'mergeable'
        Should -Invoke Resolve-BlastRadiusModule -ModuleName BlastRadiusSpeedFirst -Times 0 -Exactly
    }

    It 'SMR-ALL-INSIDE-READ is read_only when side <Side> only reads its paths in the module' -ForEach @(
        @{ Side = 'A'; AccessA = @{ read_paths = @('config/a.json', 'config/b.json') }; AccessB = $null }
        @{ Side = 'B'; AccessA = $null; AccessB = @{ read_paths = @('config/c.json') } }
    ) {
        # Act: the path outside the module is not read and does not count.
        $class = Get-FixtureClass -PathA 'config/a.json', 'config/b.json', 'docs/x.md' -PathB 'config/c.json', 'docs/y.md' -AccessA $AccessA -AccessB $AccessB

        # Assert
        $class | Should -BeExactly 'read_only'
    }

    It 'SMR-ONE-INSIDE-NOT-READ is mergeable when one path in the module is not read' {
        # Act
        $class = Get-FixtureClass -PathA 'config/a.json', 'config/b.json' -PathB 'config/c.json' -AccessA @{ read_paths = @('config/a.json') }

        # Assert
        $class | Should -BeExactly 'mergeable'
    }

    It 'SMR-STOPS-AT-FIRST resolves no path after the first path in the module that is not read' {
        # Arrange
        Add-ResolverMock

        # Act
        $class = Get-FixtureClass -PathA 'config/a.json', 'config/b.json', 'config/d.json' -PathB @() -AccessA @{ read_paths = @('config/b.json', 'config/d.json') }

        # Assert
        $class | Should -BeExactly 'mergeable'
        Should -Invoke Resolve-BlastRadiusModule -ModuleName BlastRadiusSpeedFirst -Times 1 -Exactly
    }

    It 'SMR-NO-INSIDE-PATH is mergeable when no path is in the module' {
        # Act
        $class = Get-FixtureClass -PathA 'docs/a.md' -PathB 'docs/b.md' -AccessA @{ read_paths = @('docs/a.md', 'config/a.json') }

        # Assert
        $class | Should -BeExactly 'mergeable'
    }

    It 'SMR-INVALID-CONFIG raises the configuration error <Case>' -ForEach @(
        @{ Case = 'with an access list'; Access = @{ read_paths = @('config/a.json') } }
        @{ Case = 'without an access list'; Access = $null }
    ) {
        # Arrange: a module whose globs are not a list.
        $config = Get-FixtureConfig
        $config['modules']['docs'] = 7

        # Act
        $message = try { Get-FixtureClass -PathA 'config/a.json' -PathB 'config/c.json' -AccessA $Access -Config $config } catch { $_.Exception.Message }

        # Assert
        $message | Should -BeExactly 'config["modules"][docs] must be a list or tuple, got Int32.'
    }

    It 'SMR-NO-PATH is mergeable without a configuration read when neither side has a path' {
        # Arrange
        Mock Get-ConfigModuleEntry -ModuleName BlastRadiusSpeedFirst { }

        # Act
        $class = Get-FixtureClass -AccessA @{ read_paths = @('config/a.json') }

        # Assert
        $class | Should -BeExactly 'mergeable'
        Should -Invoke Get-ConfigModuleEntry -ModuleName BlastRadiusSpeedFirst -Times 0 -Exactly
    }

    It 'SMR-CONFIG-ONCE reads the module map once per call of the check' {
        # Arrange: only side A has paths, so only its call reads the map.
        Mock Get-ConfigModuleEntry -ModuleName BlastRadiusSpeedFirst { }

        # Act
        $class = Get-FixtureClass -PathA 'config/a.json', 'config/b.json' -PathB @() -AccessA @{ read_paths = @('config/**') }

        # Assert
        $class | Should -BeExactly 'read_only'
        Should -Invoke Get-ConfigModuleEntry -ModuleName BlastRadiusSpeedFirst -Times 1 -Exactly
    }
}
