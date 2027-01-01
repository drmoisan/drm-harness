<#
.SYNOPSIS
    Behavioral tests for the speed-first pricing module (issue #1294, P1-T4).

.DESCRIPTION
    Mirrors tests/scripts/dev_tools/test_blast_radius_speed_first.py against
    .claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1. The committed corpus
    under tests/fixtures/blast_radius/speed_first is read in place, including
    the remediation-minutes order, the built-in defaults with speed_first
    absent, the shared-module read_only case, the first-match-wins case, and
    the reader error table, so both runtimes are held to the same pinned
    expectations and byte-identical error strings. Each It follows
    Arrange-Act-Assert. No temporary file is created and no process is started.
#>

# Discovery-time corpus enumeration: every generated It needs its case data here.
$speedFirstDirectory = (Resolve-Path "$PSScriptRoot/../../../../tests/fixtures/blast_radius/speed_first").Path
$fixtureCase = @(Get-ChildItem -Path $speedFirstDirectory -Filter '*.json' -File | Sort-Object -Property Name |
        Where-Object { $_.BaseName -cne 'speed-first-config-errors' } |
            ForEach-Object { @{ FixtureName = $_.BaseName; FixturePath = $_.FullName } })
$errorFixture = Get-Content -Path (Join-Path $speedFirstDirectory 'speed-first-config-errors.json') -Raw | ConvertFrom-Json -AsHashtable
$errorCase = @($errorFixture['cases'] | ForEach-Object { @{ Name = $_['name']; Index = [array]::IndexOf(@($errorFixture['cases']), $_) } })

BeforeAll {
    $facadePath = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/blast-radius/BlastRadius.psm1").Path
    $schedulingPath = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/blast-radius/BlastRadiusScheduling.psm1").Path
    $speedFirstPath = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1").Path
    Import-Module $facadePath -Force
    Import-Module $schedulingPath -Force
    Import-Module $speedFirstPath -Force
    $script:ConflictRelation = ${function:Test-BlastRadiusConflict}
    $script:SpeedFirstDirectory = (Resolve-Path "$PSScriptRoot/../../../../tests/fixtures/blast_radius/speed_first").Path

    function Read-TestFixture {
        param([string] $Path)
        return (Get-Content -Path $Path -Raw | ConvertFrom-Json -AsHashtable)
    }

    # Deep copy through JSON so a case can mutate its config without leaking.
    function Copy-TestValue {
        param([object] $Value)
        return (ConvertTo-Json -InputObject $Value -Depth 20 | ConvertFrom-Json -AsHashtable)
    }

    # Apply a case's overrides: a non-null tolerance_percent, and speed_first_member
    # (an object replaces the member, null removes it).
    function Get-ConfigForCase {
        param([hashtable] $Config, [hashtable] $Case)
        $copy = Copy-TestValue -Value $Config
        $tolerance = if ($copy.ContainsKey('conflict_tolerance')) { $copy['conflict_tolerance'] } else { $null }
        if ($null -ne $tolerance -and $null -ne $Case['tolerance_percent']) { $tolerance['tolerance_percent'] = $Case['tolerance_percent'] }
        if ($null -ne $tolerance -and $Case.ContainsKey('speed_first_member')) {
            if ($null -eq $Case['speed_first_member']) { $tolerance.Remove('speed_first') } else { $tolerance['speed_first'] = $Case['speed_first_member'] }
        }
        return $copy
    }

    function Get-TestAccess {
        param([hashtable] $Item)
        $access = @{}
        foreach ($name in @('read_paths', 'separable_paths')) {
            if ($Item.ContainsKey($name)) { $access[$name] = [string[]]@($Item[$name]) }
        }
        return $access
    }

    # Decide every detected pair with Get-BlastRadiusSpeedFirstPairDecision alone.
    function Get-PairwiseSpeedFirst {
        param([object[]] $Item, [hashtable] $Config, [object] $RemediationMinutes)
        $tolerance = Get-ConfigConflictTolerance -Config $Config
        $ordered = @($Item | Sort-Object -Property { $_['key'] })
        $edge = [System.Collections.Generic.List[string]]::new()
        $tolerated = [System.Collections.Generic.List[string]]::new()
        for ($i = 0; $i -lt $ordered.Count; $i++) {
            for ($j = $i + 1; $j -lt $ordered.Count; $j++) {
                $a = $ordered[$i]; $b = $ordered[$j]
                $result = Test-BlastRadiusConflict -RadiusA $a['radius'] -RadiusB $b['radius'] -Config $Config
                if (-not $result['conflict']) { continue }
                $reason = [string[]]@($result['reasons'] | ForEach-Object { $_['kind'] })
                $estimatedA = if ($a.ContainsKey('estimated_minutes')) { $a['estimated_minutes'] } else { $null }
                $estimatedB = if ($b.ContainsKey('estimated_minutes')) { $b['estimated_minutes'] } else { $null }
                $decision = Get-BlastRadiusSpeedFirstPairDecision -RadiusA $a['radius'] -RadiusB $b['radius'] -Config $Config -Tolerance $tolerance -Reason $reason `
                    -BandA $a['band'] -BandB $b['band'] -EstimatedA $estimatedA -EstimatedB $estimatedB -AccessA (Get-TestAccess -Item $a) -AccessB (Get-TestAccess -Item $b) -RemediationMinutes $RemediationMinutes
                if ($decision['edge']) {
                    $edge.Add(('{0}-{1}|{2}|{3}|{4}|{5}|{6}' -f $a['key'], $b['key'], $decision['reason'], $decision['hard'], $decision['cost'], $decision['benefit'], $decision['cost_class']))
                } else {
                    $tolerated.Add(('{0}-{1}|{2}|{3}|{4}|{5}' -f $a['key'], $b['key'], ($reason -join ','), $decision['cost'], $decision['benefit'], $decision['cost_class']))
                }
            }
        }
        return @{ edges = @($edge.ToArray()); tolerated = @($tolerated.ToArray()) }
    }

    function Format-ExpectedEdge {
        param([object[]] $Edge)
        return @($Edge | Where-Object { $null -ne $_ } | ForEach-Object { '{0}-{1}|{2}|{3}|{4}|{5}|{6}' -f $_['a'], $_['b'], $_['reason'], $_['hard'], $_['cost'], $_['benefit'], $_['cost_class'] })
    }

    function Format-ExpectedTolerated {
        param([object[]] $Overlap)
        return @($Overlap | Where-Object { $null -ne $_ } | ForEach-Object { '{0}-{1}|{2}|{3}|{4}|{5}' -f $_['a'], $_['b'], (@($_['reasons']) -join ','), $_['cost'], $_['benefit'], $_['cost_class'] })
    }

    function Get-BaseConfig {
        return Copy-TestValue -Value (Read-TestFixture -Path (Join-Path $script:SpeedFirstDirectory 'speed-first-ac5-surfaces-same-file-contract.json'))['config']
    }

    function Get-TestRadius {
        param([string[]] $Paths = @(), [string[]] $Modules = @(), [string[]] $SharedSurfaces = @(), [string[]] $Contracts = @())
        return @{ paths = $Paths; modules = $Modules; shared_surfaces = $SharedSurfaces; contracts = $Contracts; source = 'declared'; computed_at = '2026-12-30T00-00' }
    }
}

Describe 'BlastRadiusSpeedFirst' {
    Context 'Shared fixture corpus' {
        foreach ($case in $fixtureCase) {
            It "reproduces the pinned per-pair decisions for $($case['FixtureName'])" -ForEach @($case) {
                $fixture = Read-TestFixture -Path $FixturePath
                if ($fixture.ContainsKey('entry_point_only') -and $fixture['entry_point_only']) {
                    Set-ItResult -Skipped -Because 'the absent-key fixture is decided by the entry point (P1-T5)'
                    return
                }
                $index = 0
                foreach ($fixtureCase in $fixture['cases']) {
                    $remediation = if ($fixtureCase.ContainsKey('remediation_minutes')) { $fixtureCase['remediation_minutes'] } else { $null }
                    $result = Get-PairwiseSpeedFirst -Item @($fixture['items']) -Config (Get-ConfigForCase -Config $fixture['config'] -Case $fixtureCase) -RemediationMinutes $remediation
                    @($result['edges']) | Should -Be (Format-ExpectedEdge -Edge @($fixtureCase['expected_edges'])) -Because "$FixtureName case $index edges"
                    @($result['tolerated']) | Should -Be (Format-ExpectedTolerated -Overlap @($fixtureCase['expected_tolerated'])) -Because "$FixtureName case $index tolerated"
                    $index++
                }
            }
        }
    }

    Context 'Configuration reader' {
        It 'applies the built-in defaults when conflict_tolerance has no speed_first member (AC-10)' {
            $fixture = Read-TestFixture -Path (Join-Path $script:SpeedFirstDirectory 'speed-first-config-defaults.json')
            { Get-ConfigConflictTolerance -Config $fixture['config'] } | Should -Not -Throw
            $reading = Get-BlastRadiusSpeedFirstConfig -Config $fixture['config']
            $expected = $fixture['expected_speed_first_config']
            $reading['merge_pass_minutes'] | Should -Be $expected['merge_pass_minutes']
            $reading['remediation_minutes'] | Should -Be $expected['remediation_minutes']
            @($reading['regenerated_paths']).Count | Should -Be 0
            @($reading['merge_pass_minutes'], $reading['remediation_minutes']) | Should -Be @(15, 60)
        }

        It 'reads an absent key as the defaults and defaults the absent names of a partial member' {
            $config = Get-BaseConfig
            $config['conflict_tolerance']['speed_first'] = @{ merge_pass_minutes = 7; regenerated_paths = @('b', 'a', 'b') }
            $absent = Get-BlastRadiusSpeedFirstConfig -Config @{ version = 1 }
            $partial = Get-BlastRadiusSpeedFirstConfig -Config $config
            @($absent['merge_pass_minutes'], $absent['remediation_minutes']) | Should -Be @(15, 60)
            @($partial['merge_pass_minutes'], $partial['remediation_minutes']) | Should -Be @(7, 60)
            @($partial['regenerated_paths']) | Should -Be @('a', 'b')
        }

        foreach ($case in $errorCase) {
            It "rejects $($case['Name']) with the shared error text" -ForEach @($case) {
                $fixture = Read-TestFixture -Path (Join-Path $script:SpeedFirstDirectory 'speed-first-config-errors.json')
                $errorRow = @($fixture['cases'])[$Index]
                $tolerance = Copy-TestValue -Value $fixture['tolerance']
                $tolerance['speed_first'] = $errorRow['speed_first']
                $config = @{ version = 1; conflict_tolerance = $tolerance }
                $direct = $null
                $throughReader = $null
                try { Get-BlastRadiusSpeedFirstConfig -Config $config | Out-Null } catch { $direct = $_.Exception.Message }
                try { Get-ConfigConflictTolerance -Config $config | Out-Null } catch { $throughReader = $_.Exception.Message }
                $direct | Should -BeExactly $errorRow['expected_error']
                $throughReader | Should -BeExactly $errorRow['expected_error']
            }
        }

        It 'still rejects any other unknown conflict_tolerance member' {
            $config = Get-BaseConfig
            $config['conflict_tolerance']['speed_second'] = @{}
            { Get-ConfigConflictTolerance -Config $config } | Should -Throw -ExpectedMessage '*speed_second*'
        }
    }

    Context 'Pair decision' {
        It 'counts each class once and records the first reason' {
            $config = Get-BaseConfig
            $tolerance = Get-ConfigConflictTolerance -Config $config
            $mixed = Get-TestRadius -Paths 'a/CHANGELOG.md', 'src/x.py' -Contracts 'c'
            $decision = Get-BlastRadiusSpeedFirstPairDecision -RadiusA $mixed -RadiusB $mixed -Config $config -Tolerance $tolerance -Reason 'path_overlap', 'contract_dependency' -BandA 'C4' -BandB 'C4'
            @($decision['cost'], $decision['cost_class'], $decision['edge'], $decision['hard']) | Should -Be @(75, 'remediation', $false, $false)
            $decision['reason'] | Should -BeExactly 'path_overlap'
        }

        It 'classifies a module with no path inside it on either side as mergeable' {
            $config = Get-BaseConfig
            $tolerance = Get-ConfigConflictTolerance -Config $config
            $bare = Get-TestRadius -Modules 'config'
            $decision = Get-BlastRadiusSpeedFirstPairDecision -RadiusA $bare -RadiusB $bare -Config $config -Tolerance $tolerance -Reason 'module_overlap' -AccessA @{ read_paths = @('config/**') }
            @($decision['cost'], $decision['cost_class']) | Should -Be @(15, 'mergeable')
        }

        It 'costs a conflict with no classified element 0' {
            $config = Get-BaseConfig
            $tolerance = Get-ConfigConflictTolerance -Config $config
            $decision = Get-BlastRadiusSpeedFirstPairDecision -RadiusA (Get-TestRadius -Paths 'a.py') -RadiusB (Get-TestRadius -Paths 'b.py') -Config $config -Tolerance $tolerance -Reason 'path_overlap'
            @($decision['cost'], $decision['cost_class'], $decision['edge']) | Should -Be @(0, 'read_only', $false)
        }

        It 'fails fast without a detected conflict' {
            $config = Get-BaseConfig
            $tolerance = Get-ConfigConflictTolerance -Config $config
            { Get-BlastRadiusSpeedFirstPairDecision -RadiusA (Get-TestRadius) -RadiusB (Get-TestRadius) -Config $config -Tolerance $tolerance } | Should -Throw -ExpectedMessage '*detected conflict*'
        }

        It 'fails fast on an unconfigured band' {
            $config = Get-BaseConfig
            $tolerance = Get-ConfigConflictTolerance -Config $config
            $same = Get-TestRadius -Paths 'src/x.py'
            { Get-BlastRadiusSpeedFirstPairDecision -RadiusA $same -RadiusB $same -Config $config -Tolerance $tolerance -Reason 'path_overlap' -BandA 'C9' } | Should -Throw -ExpectedMessage '*band*'
        }
    }
}
