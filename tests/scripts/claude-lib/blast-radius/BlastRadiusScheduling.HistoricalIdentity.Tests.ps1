<#
.SYNOPSIS
    Scheduling mode identity over the historical parallel runs for the integration-cost scheduling layer
    (issues #1294 and #1376).

.DESCRIPTION
    Divided from BlastRadiusScheduling.Tests.ps1. Each run is scheduled once with no -Mode argument and once
    with -Mode safety_first, and both reproduce the pinned AFTER edges and tolerated overlaps with no
    cost_class field. The tests read only committed fixture files, create no temporary file, and start no
    external process.
#>

# Discovery-time case list. Pester runs the file body during discovery, so every generated It needs
# its case data here. Each mode case runs once with no -Mode argument and once with -Mode safety_first.
$fixtureDirectory = (Resolve-Path "$PSScriptRoot/../../../../tests/fixtures/blast_radius").Path
$modeCase = @(@{ ModeName = 'no -Mode'; ModeValue = $null }, @{ ModeName = '-Mode safety_first'; ModeValue = 'safety_first' })
$historicalCase = @('epic-655-followups', 'backlog-2026-09-26', 'followups-2026-09-27' | ForEach-Object {
        $run = $_
        foreach ($mode in $modeCase) { @{ Run = $run; RunPath = (Join-Path $fixtureDirectory "historical-runs/$run.json"); ModeName = $mode['ModeName']; ModeValue = $mode['ModeValue'] } }
    })

BeforeAll {
    # The facade is imported first and the scheduling module second, because the
    # facade re-imports its siblings with -Force; the reverse order leaves the
    # scheduling-only exports unresolvable in this scope.
    $facadePath = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/blast-radius/BlastRadius.psm1").Path
    $schedulingPath = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/blast-radius/BlastRadiusScheduling.psm1").Path
    Import-Module $facadePath -Force
    Import-Module $schedulingPath -Force
    # The relation is passed explicitly to every scheduling call, so no call
    # depends on command resolution inside the scheduling module.
    $script:ConflictRelation = ${function:Test-BlastRadiusConflict}

    . (Join-Path -Path $PSScriptRoot -ChildPath 'BlastRadiusScheduling.Helpers.ps1')
}

Describe 'BlastRadiusScheduling' {
    Context 'Scheduling mode identity (issue #1294, AC-3)' {
        foreach ($case in $historicalCase) {
            It "reproduces the AFTER output of $($case['Run']) with $($case['ModeName'])" -ForEach @($case) {
                $fixture = Get-Content -Path $RunPath -Raw | ConvertFrom-Json -AsHashtable -DateKind String
                $after = $fixture['after']
                $item = @($fixture['items'] | ForEach-Object {
                        @{ key = [int]$_['issue_num']; radius = (Get-NormalizedDeclaredRadius -Radius $_['radius'] -Config $after['config']); band = $_['complexity_band'] }
                    })

                $result = Invoke-SafetySchedule -Item $item -Config $after['config'] -ModeValue $ModeValue

                Format-TestEdge -Edge @($result['edges']) | Should -Be (Format-TestEdge -Edge @($after['edges'])) -Because $Run
                Format-TestTolerated -Overlap @($result['tolerated_overlaps']) | Should -Be (Format-TestTolerated -Overlap @($after['tolerated_overlaps'])) -Because $Run
                Get-CostClassCount -Result $result | Should -Be 0 -Because "$Run carries no cost_class"
            }
        }
    }
}
