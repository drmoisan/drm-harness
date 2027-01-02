<#
    Fixture functions of the BlastRadius.HistoricalRuns suites (issue #1376), moved from
    BlastRadius.HistoricalRuns.Tests.ps1. Functions only: the file sets no variable and runs no command when
    it is dot-sourced in BeforeAll.
#>

# The second strict configuration: tolerance 0 with the committed weights.
function Get-ZeroToleranceMember {
    return @{
        tolerance_percent = 0
        weights           = @{ same_file = 8; possible_overlap = 2; append_only = 1; module = 2; contract = 8 }
        band_durations    = @{ C1 = 1; C2 = 2; C3 = 4; C4 = 8 }
        default_band      = 'C1'
        append_only_paths = @('**/CHANGELOG.md')
    }
}

# -DateKind String keeps computed_at a string. The recorded radii carry real
# ISO-8601 instants, which ConvertFrom-Json otherwise materializes as
# [datetime]; the radius contract requires a string.
function Read-HistoricalRun {
    param([string] $Path)
    return (Get-Content -Path $Path -Raw | ConvertFrom-Json -AsHashtable -DateKind String)
}

# The pinned BEFORE edges in their one-line form a-b|reason, fixture order.
function Get-PinnedEdge {
    param([hashtable] $Before)
    return @($Before['edges'] | ForEach-Object { '{0}-{1}|{2}' -f $_['a'], $_['b'], $_['reason'] })
}
