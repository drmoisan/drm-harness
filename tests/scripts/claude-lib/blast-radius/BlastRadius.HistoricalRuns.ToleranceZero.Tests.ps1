<#
.SYNOPSIS
    Strict scheduling of the pinned historical parallel runs for the PowerShell scheduling layer (issues
    #722 and #1376).

.DESCRIPTION
    Divided from BlastRadius.HistoricalRuns.Tests.ps1. Strict scheduling (the conflict_tolerance key absent,
    or set to tolerance 0) through Get-BlastRadiusConflictEdge reproduces the pinned BEFORE edges of each
    committed fixture under tests/fixtures/blast_radius/historical-runs with no tolerated overlap.

    Every value is read from the committed fixtures. No test reads a remote ref, creates a temporary file,
    or starts an external process.
#>

# Discovery-time run list. Each generated It carries its run name in the It name.
$historicalDirectory = (Resolve-Path "$PSScriptRoot/../../../../tests/fixtures/blast_radius/historical-runs").Path
$runCase = @(
    'epic-655-followups', 'backlog-2026-09-26', 'followups-2026-09-27' | ForEach-Object {
        @{ Run = $_; RunPath = (Join-Path $historicalDirectory "$_.json") }
    }
)

BeforeAll {
    # Resolve the facade four levels up: blast-radius -> claude-lib -> scripts ->
    # tests -> repo root, then into .claude/lib/blast-radius.
    $facadePath = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/blast-radius/BlastRadius.psm1").Path
    Import-Module $facadePath -Force
    # The relation is passed explicitly to every scheduling call, so no call
    # depends on command resolution inside the scheduling module.
    $script:ConflictRelation = ${function:Test-BlastRadiusConflict}

    . (Join-Path -Path $PSScriptRoot -ChildPath 'BlastRadius.HistoricalRuns.Helpers.ps1')
}

Describe 'Blast-radius historical runs' {
    foreach ($case in $runCase) {
        It "matches detection at tolerance 0 for $($case['Run'])" -ForEach @($case) {
            # Arrange: the absent-key and tolerance-0 configurations, and one
            # scheduling item per recorded radius carrying its recorded band.
            $fixture = Read-HistoricalRun -Path $RunPath
            $before = $fixture['before']
            $absent = $before['config'].Clone()
            $absent.Remove('conflict_tolerance')
            $zero = $absent.Clone()
            $zero['conflict_tolerance'] = Get-ZeroToleranceMember
            $item = @($fixture['items'] | ForEach-Object {
                    @{ key = [int]$_['issue_num']; radius = $_['radius']; band = $_['complexity_band'] }
                })

            foreach ($config in @($absent, $zero)) {
                # Act
                $result = Get-BlastRadiusConflictEdge -Item $item -Config $config -Relation $script:ConflictRelation

                # Assert: the pinned edges with their reasons, and no tolerated pair.
                @($result['edges'] | ForEach-Object { '{0}-{1}|{2}' -f $_['a'], $_['b'], $_['reason'] }) |
                    Should -Be (Get-PinnedEdge -Before $before) -Because $Run
                @($result['tolerated_overlaps']).Count | Should -Be 0 -Because $Run
            }
        }
    }
}
