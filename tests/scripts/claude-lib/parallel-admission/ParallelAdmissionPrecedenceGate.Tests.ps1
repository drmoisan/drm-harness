<#
.SYNOPSIS
    Pester tests for the precedence gate of issue #1164.

.DESCRIPTION
    Covers Test-ParallelPrecedenceJustified in
    .claude/lib/parallel-admission/ParallelAdmissionPrecedenceGate.psm1 (spec
    B6.3, B6.4): a "cost" ordering must name a returned edge, a "correctness"
    ordering needs a non-empty reason, and a legacy entry without kind is not
    tested. Under -Mode speed_first (issue #1294, AC-14) a pair is an edge only
    under the speed-first rule and a rejection reports the speed-first gain.
    Every scheduling result is built in memory; no file is read or created.
#>

BeforeAll {
    $script:GatePath = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/parallel-admission/ParallelAdmissionPrecedenceGate.psm1").Path
    $script:SchedulingPath = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/blast-radius/BlastRadiusScheduling.psm1").Path
    # The gate is imported first: it re-imports the scheduling module with
    # -Force, which would otherwise remove this scope's scheduling import.
    Import-Module $script:GatePath -Force
    Import-Module $script:SchedulingPath -Force

    # The recalibrated committed minutes.
    $script:Tolerance = Get-ConfigConflictTolerance -Config @{
        conflict_tolerance = @{
            tolerance_percent = 100
            weights           = @{ same_file = 90; possible_overlap = 20; append_only = 10; module = 10; separable = 15; contract = 90 }
            band_durations    = @{ C1 = 30; C2 = 45; C3 = 90; C4 = 180 }
            default_band      = 'C1'
            append_only_paths = @('**/CHANGELOG.md')
        }
    }

    # A scheduling result for items 1 (C2), 2 (C2), 3 (C3), 4 (C3), and 5 (C4)
    # with one precedence entry; Override replaces any member.
    function Get-GateEntry {
        param([hashtable] $Precedence, [hashtable] $Override = @{})
        $entry = @{
            edges              = @(
                @{ a = 1; b = 2; reason = 'path_overlap'; hard = $false; cost = 90; benefit = 45 },
                @{ a = 2; b = 5; reason = 'contract_dependency'; hard = $true; cost = 90; benefit = 45 }
            )
            tolerated_overlaps = @(@{ a = 3; b = 4; reasons = @('path_overlap'); cost = 90; benefit = 90 })
            items              = @(
                @{ issue_num = 1; complexity_band = 'C2' }, @{ issue_num = 2; complexity_band = 'C2' },
                @{ issue_num = 3; complexity_band = 'C3' }, @{ issue_num = 4; complexity_band = 'C3' },
                @{ issue_num = 5; complexity_band = 'C4' }
            )
            precedence         = @($Precedence)
        }
        foreach ($name in $Override.Keys) { $entry[$name] = $Override[$name] }
        return $entry
    }
}

Describe 'Test-ParallelPrecedenceJustified' {
    It 'accepts a cost entry on a cost edge' {
        $entry = Get-GateEntry -Precedence @{ before = 1; after = 2; source = 'operator'; kind = 'cost' }

        Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $script:Tolerance | Should -Be 1
    }

    It 'accepts a cost entry on a hard edge' {
        $entry = Get-GateEntry -Precedence @{ before = 5; after = 2; source = 'planner'; kind = 'cost' }

        Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $script:Tolerance | Should -Be 1
    }

    It 'rejects a cost entry on a tolerated overlap with its estimates' {
        $entry = Get-GateEntry -Precedence @{ before = 3; after = 4; source = 'operator'; kind = 'cost' } -Override @{
            tolerated_overlaps = @(@{ a = 3; b = 4; reasons = @('path_overlap'); cost = 10; benefit = 90 })
        }

        { Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $script:Tolerance } |
            Should -Throw -ExpectedMessage 'precedence_not_justified: --after 4:3 fails the parallel scheduling rule (merge time 10 min does not exceed parallel gain 90 min); add --reason "<text>" to record a correctness ordering'
    }

    It 'rejects a tie at 90 against 90' {
        $entry = Get-GateEntry -Precedence @{ before = 3; after = 4; source = 'operator'; kind = 'cost' }

        { Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $script:Tolerance } |
            Should -Throw -ExpectedMessage '*--after 4:3 fails the parallel scheduling rule (merge time 90 min does not exceed parallel gain 90 min)*'
    }

    It 'rejects a cost entry on a non-conflicting pair with merge time 0 and the gain' {
        $entry = Get-GateEntry -Precedence @{ before = 1; after = 3; source = 'operator'; kind = 'cost' }

        # Items 1 (C2) and 3 (C3) do not conflict: merge time 0, gain min(45, 90) = 45.
        { Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $script:Tolerance } |
            Should -Throw -ExpectedMessage '*--after 3:1 fails the parallel scheduling rule (merge time 0 min does not exceed parallel gain 45 min)*'
    }

    It 'rejects a cost entry naming an item absent from items with the default-band gain' {
        $entry = Get-GateEntry -Precedence @{ before = 5; after = 9; source = 'operator'; kind = 'cost' }

        # Item 9 is absent from items, so its band is the default C1: gain min(180, 30) = 30.
        { Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $script:Tolerance } |
            Should -Throw -ExpectedMessage '*--after 9:5 fails the parallel scheduling rule (merge time 0 min does not exceed parallel gain 30 min)*'
    }

    It 'accepts a correctness entry with a reason' {
        $entry = Get-GateEntry -Precedence @{ before = 3; after = 4; source = 'operator'; kind = 'correctness'; reason = 'item 4 consumes the schema item 3 adds' }

        Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $script:Tolerance | Should -Be 0
    }

    It 'rejects a correctness entry with an empty reason' {
        $entry = Get-GateEntry -Precedence @{ before = 3; after = 4; source = 'operator'; kind = 'correctness'; reason = '' }

        { Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $script:Tolerance } |
            Should -Throw -ExpectedMessage 'precedence_not_justified: --after 4:3 is marked as a correctness ordering with an empty reason'
    }

    It 'rejects a correctness entry with a whitespace reason' {
        $entry = Get-GateEntry -Precedence @{ before = 3; after = 4; source = 'operator'; kind = 'correctness'; reason = "  `t" }

        { Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $script:Tolerance } |
            Should -Throw -ExpectedMessage '*is marked as a correctness ordering with an empty reason'
    }

    It 'skips a legacy entry without kind' {
        $entry = Get-GateEntry -Precedence @{ before = 1; after = 3; source = 'operator'; recorded_at = '2026-11-03T10-00' }

        Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $script:Tolerance | Should -Be 0
    }
}

Describe 'Test-ParallelPrecedenceJustified -Mode speed_first (issue #1294)' {
    BeforeAll {
        # The AC-14 configuration: one shared surface, the committed minutes, and no speed_first member (defaults 15 and 60).
        $script:SpeedConfig = @{
            version            = 1
            shared_surfaces    = @('poetry.lock')
            conflict_tolerance = @{
                tolerance_percent = 100
                weights           = @{ same_file = 90; possible_overlap = 20; append_only = 10; module = 10; contract = 90 }
                band_durations    = @{ C1 = 30; C2 = 45; C3 = 90; C4 = 180 }
                default_band      = 'C1'
                append_only_paths = @('**/CHANGELOG.md')
            }
        }
        $script:SpeedTolerance = Get-ConfigConflictTolerance -Config $script:SpeedConfig

        # Items 1 and 2 share poetry.lock; ReadOnly makes item 1 only read it. Estimate sets item 1's estimated_minutes.
        function Get-SpeedEntry {
            param([hashtable] $Precedence, [switch] $ReadOnly, [object] $Estimate = $null, [hashtable] $Override = @{})
            $first = @{ issue_num = 1; complexity_band = 'C2'; blast_radius = @{ paths = @('src/a.py'); modules = @(); shared_surfaces = @('poetry.lock'); contracts = @(); source = 'declared'; computed_at = '2026-12-30T00-00' } }
            if ($ReadOnly) { $first['read_paths'] = @('poetry.lock') }
            if ($null -ne $Estimate) { $first['estimated_minutes'] = $Estimate }
            $entry = @{
                edges              = @()
                # The recorded estimates differ from the repriced ones, so a message shows which were reported.
                tolerated_overlaps = @(@{ a = 1; b = 2; reasons = @('shared_surface_overlap'); cost = 7; benefit = 8 })
                items              = @(
                    $first,
                    @{ issue_num = 2; complexity_band = 'C2'; blast_radius = @{ paths = @('src/b.py'); modules = @(); shared_surfaces = @('poetry.lock'); contracts = @(); source = 'declared'; computed_at = '2026-12-30T00-00' } },
                    @{ issue_num = 3; complexity_band = 'C3' }
                )
                precedence         = @($Precedence)
            }
            foreach ($name in $Override.Keys) { $entry[$name] = $Override[$name] }
            return $entry
        }
        $script:CostEntry = @{ before = 1; after = 2; source = 'operator'; kind = 'cost' }
    }

    It 'rejects a cost entry on the AC-14 read-only tolerated pair and reports the speed-first gain' {
        $entry = Get-SpeedEntry -Precedence $script:CostEntry -ReadOnly -Estimate 20

        # read_only costs 0; the gain is min(20 estimated, 45 for C2) = 20.
        { Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $script:SpeedTolerance -Mode 'speed_first' -Config $script:SpeedConfig } |
            Should -Throw -ExpectedMessage 'precedence_not_justified: --after 2:1 fails the parallel scheduling rule (merge time 0 min does not exceed parallel gain 20 min); add --reason "<text>" to record a correctness ordering'
    }

    It 'accepts a cost entry on a tolerated pair that the speed-first rule makes an edge' {
        $entry = Get-SpeedEntry -Precedence $script:CostEntry

        # Both items write poetry.lock: remediation 60 exceeds the gain 45.
        Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $script:SpeedTolerance -Mode 'speed_first' -Config $script:SpeedConfig | Should -Be 1
    }

    It 'prices the remediation class at the entry duration_estimates.remediation_minutes' {
        $entry = Get-SpeedEntry -Precedence $script:CostEntry -Override @{ duration_estimates = @{ remediation_minutes = 30; remediation_source = 'measured' } }

        { Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $script:SpeedTolerance -Mode 'speed_first' -Config $script:SpeedConfig } |
            Should -Throw -ExpectedMessage '*(merge time 30 min does not exceed parallel gain 45 min)*'
    }

    It 'reports the recorded estimates of a tolerated pair when no config is supplied' {
        $entry = Get-SpeedEntry -Precedence $script:CostEntry -ReadOnly

        { Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $script:SpeedTolerance -Mode 'speed_first' } |
            Should -Throw -ExpectedMessage '*(merge time 7 min does not exceed parallel gain 8 min)*'
    }

    It 'rejects a recorded hard edge whose estimates do not meet the rule under speed_first and accepts it under safety_first' {
        $entry = Get-SpeedEntry -Precedence $script:CostEntry -ReadOnly -Override @{
            edges              = @(@{ a = 1; b = 2; reason = 'shared_surface_overlap'; hard = $true; cost = 10; benefit = 45 })
            tolerated_overlaps = @()
        }

        Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $script:SpeedTolerance | Should -Be 1
        { Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $script:SpeedTolerance -Mode 'speed_first' -Config $script:SpeedConfig } |
            Should -Throw -ExpectedMessage '*(merge time 0 min does not exceed parallel gain 45 min)*'
    }

    It 'accepts a hard edge whose recorded estimates meet the rule under speed_first' {
        $entry = Get-SpeedEntry -Precedence $script:CostEntry -Override @{ edges = @(@{ a = 1; b = 2; reason = 'shared_surface_overlap'; hard = $true; cost = 90; benefit = 45 }) }

        Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $script:SpeedTolerance -Mode 'speed_first' | Should -Be 1
    }

    It 'accepts a hard edge without estimates under speed_first at tolerance_percent 0' {
        $strict = Get-ConfigConflictTolerance -Config @{ conflict_tolerance = @{ tolerance_percent = 0; weights = @{ same_file = 90; possible_overlap = 20; append_only = 10; module = 10; contract = 90 }; band_durations = @{ C1 = 30; C2 = 45; C3 = 90; C4 = 180 }; default_band = 'C1'; append_only_paths = @() } }
        $entry = Get-SpeedEntry -Precedence $script:CostEntry -Override @{ edges = @(@{ a = 1; b = 2; reason = 'shared_surface_overlap'; hard = $true }) }

        Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $strict -Mode 'speed_first' | Should -Be 1
    }

    It 'rejects a hard edge without estimates under speed_first and no config with the shorter remaining time' {
        $entry = Get-SpeedEntry -Precedence $script:CostEntry -Estimate 25 -Override @{ edges = @(@{ a = 1; b = 2; reason = 'shared_surface_overlap'; hard = $true }) }

        # No cost is recorded (0); the gain is min(25 estimated, 45 for C2) = 25.
        { Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $script:SpeedTolerance -Mode 'speed_first' } |
            Should -Throw -ExpectedMessage '*(merge time 0 min does not exceed parallel gain 25 min)*'
    }

    It 'reports the shorter remaining time for a non-conflicting pair under speed_first' {
        $entry = Get-SpeedEntry -Precedence @{ before = 1; after = 3; source = 'operator'; kind = 'cost' } -Estimate 12

        # Item 1 estimates 12 minutes; item 3 is C3 (90).
        { Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $script:SpeedTolerance -Mode 'speed_first' -Config $script:SpeedConfig } |
            Should -Throw -ExpectedMessage '*--after 3:1 fails the parallel scheduling rule (merge time 0 min does not exceed parallel gain 12 min)*'
    }

    It 'reads the default band for an item absent from items under speed_first' {
        $entry = Get-SpeedEntry -Precedence @{ before = 3; after = 9; source = 'operator'; kind = 'cost' }

        { Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $script:SpeedTolerance -Mode 'speed_first' } |
            Should -Throw -ExpectedMessage '*(merge time 0 min does not exceed parallel gain 30 min)*'
    }

    It 'rejects a mode outside the two modes' {
        $entry = Get-SpeedEntry -Precedence $script:CostEntry

        { Test-ParallelPrecedenceJustified -Entry $entry -Tolerance $script:SpeedTolerance -Mode 'fast' } | Should -Throw
    }
}
