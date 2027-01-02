<#
    Result format and scheduling functions of the BlastRadiusScheduling suites (issue #1376), moved from
    BlastRadiusScheduling.Tests.ps1. Functions only: the file sets no variable and runs no command when it
    is dot-sourced in BeforeAll. Invoke-SafetySchedule reads the script variable ConflictRelation that the
    caller sets.
#>

# Canonical one-line forms, so edge lists compare independently of key order.
function Format-TestEdge {
    param([object[]] $Edge)
    return @($Edge | ForEach-Object { '{0}-{1}|{2}|{3}|{4}|{5}' -f $_['a'], $_['b'], $_['reason'], $_['hard'], $_['cost'], $_['benefit'] })
}
function Format-TestTolerated {
    param([object[]] $Overlap)
    return @($Overlap | ForEach-Object { '{0}-{1}|{2}|{3}|{4}' -f $_['a'], $_['b'], (@($_['reasons']) -join ','), $_['cost'], $_['benefit'] })
}

# Schedule with no -Mode argument (null) or with the given mode.
function Invoke-SafetySchedule {
    param([object[]] $Item, [hashtable] $Config, [object] $ModeValue)
    if ($null -eq $ModeValue) { return Get-BlastRadiusConflictEdge -Item $Item -Config $Config -Relation $script:ConflictRelation }
    return Get-BlastRadiusConflictEdge -Item $Item -Config $Config -Relation $script:ConflictRelation -Mode $ModeValue
}

# Count the records of a result that carry a cost_class key.
function Get-CostClassCount {
    param([hashtable] $Result)
    return @(@($Result['edges']) + @($Result['tolerated_overlaps']) | Where-Object { $null -ne $_ -and $_.Contains('cost_class') }).Count
}
