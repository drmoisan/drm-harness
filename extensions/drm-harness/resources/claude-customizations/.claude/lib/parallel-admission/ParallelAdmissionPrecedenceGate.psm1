<#
.SYNOPSIS
    Precedence gate: an ordering must pass the parallel scheduling rule (issue #1164).

.DESCRIPTION
    Two items run sequentially if and only if the expected merge time exceeds
    the expected time gained by running them in parallel. An operator --after
    flag or a planner-proposed ordering serializes a pair, so each recorded
    precedence[] entry of kind "cost" must name a pair that the scheduling entry
    point returned as an edge (hard, or merge time greater than gain). An entry
    of kind "correctness" is accepted without a cost test when it carries a
    non-empty reason. An entry without kind is a legacy entry and is honoured
    unchanged without a test (spec B6.4).

    Under -Mode speed_first (issue #1294) an edge is an edge only when the
    speed-first rule makes it one: no reason class is hard, so a recorded hard
    edge whose estimates do not meet the rule is not an edge, and a rejection
    reports the pair's speed-first estimates from
    Get-BlastRadiusSpeedFirstPairDecision when the entry items carry
    blast_radius and -Config is supplied, else the recorded estimates.

    A rejection throws "precedence_not_justified: <detail>", which the admission
    entry script turns into exit 1 and one PARALLEL_ADMISSION_REJECTED line.
    The module is pure: no filesystem, subprocess, network, or clock access, and
    no input is mutated.
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path -Path $PSScriptRoot -ChildPath '../blast-radius/BlastRadiusScheduling.psm1') -Force -ErrorAction Stop
# The scheduling module loads the speed-first module; this import binds it into this scope without reloading it.
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath '../blast-radius/BlastRadiusSpeedFirst.psm1') -ErrorAction Stop

# The rejection code; it is listed in $script:AdmissionRejectionCode of Invoke-ParallelAdmission.ps1.
$script:PrecedenceNotJustified = 'precedence_not_justified'
# The two scheduling modes (issue #1294) and the percent scale of the rule.
$script:GateSpeedFirstMode = 'speed_first'
$script:GatePercent = [long]100

function Get-PrecedenceGateValue {
    <#
    .SYNOPSIS
        Return a dictionary value, or null when the map is not a dictionary or lacks the key.
    .PARAMETER Map
        The candidate dictionary, as deserialized.
    .PARAMETER Key
        The key to read.
    .OUTPUTS
        System.Object. The value, or null.
    #>
    [CmdletBinding()]
    [OutputType([object])]
    param([AllowNull()][object] $Map, [string] $Key)

    if ($Map -isnot [System.Collections.IDictionary] -or -not $Map.Contains($Key)) { return $null }
    return $Map[$Key]
}

function Find-PrecedenceGatePairRecord {
    <#
    .SYNOPSIS
        Find the record of a list whose unordered {a, b} pair equals the given pair, or null.
    .PARAMETER Record
        The edge or tolerated-overlap records to search.
    .PARAMETER First
        One issue_num of the pair.
    .PARAMETER Second
        The other issue_num of the pair.
    .OUTPUTS
        System.Object. The first matching record, or null.
    #>
    [CmdletBinding()]
    [OutputType([object])]
    param([AllowNull()][AllowEmptyCollection()][object[]] $Record = @(), [long] $First, [long] $Second)

    # Return the first record whose endpoints match in either order; skip incomplete records.
    foreach ($entry in @($Record)) {
        $a = Get-PrecedenceGateValue -Map $entry -Key 'a'
        $b = Get-PrecedenceGateValue -Map $entry -Key 'b'
        if ($null -eq $a -or $null -eq $b) { continue }
        if (([long]$a -eq $First -and [long]$b -eq $Second) -or ([long]$a -eq $Second -and [long]$b -eq $First)) { return $entry }
    }
    return $null
}

function Get-PrecedenceGateItem {
    <#
    .SYNOPSIS
        Return the item of the entry's items with one issue_num, or null.
    .PARAMETER Item
        The entry's items.
    .PARAMETER IssueNum
        The item key to find.
    .OUTPUTS
        System.Object. The first item with the key, or null when it is absent.
    #>
    [CmdletBinding()]
    [OutputType([object])]
    param([AllowNull()][AllowEmptyCollection()][object[]] $Item = @(), [long] $IssueNum)

    # Return the first item with the key; issue numbers are unique.
    foreach ($entry in @($Item)) {
        $key = Get-PrecedenceGateValue -Map $entry -Key 'issue_num'
        if ($null -ne $key -and [long]$key -eq $IssueNum) { return $entry }
    }
    return $null
}

function Get-PrecedenceGateItemBand {
    <#
    .SYNOPSIS
        Read the complexity band of one item key from the entry's items, or null.
    .PARAMETER Item
        The entry's items (issue_num and complexity_band).
    .PARAMETER IssueNum
        The item key whose band is read.
    .OUTPUTS
        System.Object. The complexity_band value, or null when the item is absent.
    #>
    [CmdletBinding()]
    [OutputType([object])]
    param([AllowNull()][AllowEmptyCollection()][object[]] $Item = @(), [long] $IssueNum)

    return Get-PrecedenceGateValue -Map (Get-PrecedenceGateItem -Item $Item -IssueNum $IssueNum) -Key 'complexity_band'
}

function Get-PrecedenceGateRemaining {
    <#
    .SYNOPSIS
        Return one item's remaining minutes under speed_first: its estimated_minutes, else its band duration.
    .PARAMETER Item
        The item, or null when the entry does not list it (the default band applies).
    .PARAMETER Tolerance
        A value returned by Get-ConfigConflictTolerance, for the band durations.
    .OUTPUTS
        System.Int64. The remaining minutes.
    #>
    [CmdletBinding()]
    [OutputType([long])]
    param([AllowNull()][object] $Item, [Parameter(Mandatory = $true)][hashtable] $Tolerance)

    $estimate = Get-PrecedenceGateValue -Map $Item -Key 'estimated_minutes'
    if ($null -ne $estimate) { return [long]$estimate }
    $band = Get-PrecedenceGateValue -Map $Item -Key 'complexity_band'
    return [long](Get-BlastRadiusPairBenefit -BandA $band -BandB $band -Tolerance $Tolerance)
}

function Get-PrecedenceGateSpeedFirstDecision {
    <#
    .SYNOPSIS
        Price one detected conflict under speed_first, or return null when the entry cannot be repriced.
    .DESCRIPTION
        Calls Get-BlastRadiusSpeedFirstPairDecision with both items' blast_radius,
        bands, estimated_minutes, and access lists, and the entry's
        duration_estimates.remediation_minutes. Returns null when -Config is
        null, the pair has no reason, or either item lacks blast_radius.
    .PARAMETER Entry
        The scheduling result.
    .PARAMETER First
        One issue_num of the pair.
    .PARAMETER Second
        The other issue_num of the pair.
    .PARAMETER Reason
        The pair's recorded reason kinds.
    .PARAMETER Tolerance
        A value returned by Get-ConfigConflictTolerance.
    .PARAMETER Config
        The parsed blast-radius truth table, or null.
    .OUTPUTS
        System.Object. The decision hashtable, or null.
    #>
    [CmdletBinding()]
    [OutputType([object])]
    param(
        [Parameter(Mandatory = $true)][System.Collections.IDictionary] $Entry,
        [long] $First,
        [long] $Second,
        [AllowEmptyCollection()][string[]] $Reason = @(),
        [Parameter(Mandatory = $true)][hashtable] $Tolerance,
        [AllowNull()][object] $Config
    )

    $items = @(Get-PrecedenceGateValue -Map $Entry -Key 'items')
    $itemA = Get-PrecedenceGateItem -Item $items -IssueNum $First
    $itemB = Get-PrecedenceGateItem -Item $items -IssueNum $Second
    $radiusA = Get-PrecedenceGateValue -Map $itemA -Key 'blast_radius'
    $radiusB = Get-PrecedenceGateValue -Map $itemB -Key 'blast_radius'
    if ($null -eq $Config -or @($Reason).Count -eq 0 -or $null -eq $radiusA -or $null -eq $radiusB) { return $null }
    $remediation = Get-PrecedenceGateValue -Map (Get-PrecedenceGateValue -Map $Entry -Key 'duration_estimates') -Key 'remediation_minutes'
    return Get-BlastRadiusSpeedFirstPairDecision -RadiusA $radiusA -RadiusB $radiusB -Config $Config -Tolerance $Tolerance -Reason $Reason `
        -BandA (Get-PrecedenceGateValue -Map $itemA -Key 'complexity_band') -BandB (Get-PrecedenceGateValue -Map $itemB -Key 'complexity_band') `
        -EstimatedA (Get-PrecedenceGateValue -Map $itemA -Key 'estimated_minutes') -EstimatedB (Get-PrecedenceGateValue -Map $itemB -Key 'estimated_minutes') `
        -AccessA $itemA -AccessB $itemB -RemediationMinutes $remediation
}

function Test-PrecedenceGateSpeedFirstEdge {
    <#
    .SYNOPSIS
        Report whether recorded estimates make a pair an edge under the speed-first rule (no class is hard).
    .PARAMETER Record
        The edge record, with cost and benefit.
    .PARAMETER Tolerance
        A value returned by Get-ConfigConflictTolerance, for tolerance_percent.
    .OUTPUTS
        System.Boolean. True when tolerance_percent is 0 or cost * 100 > benefit * tolerance_percent.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()][object] $Record, [Parameter(Mandatory = $true)][hashtable] $Tolerance)

    $percent = [long]$Tolerance['tolerance_percent']
    if ($percent -eq 0) { return $true }
    $cost = Get-PrecedenceGateValue -Map $Record -Key 'cost'
    $benefit = Get-PrecedenceGateValue -Map $Record -Key 'benefit'
    if ($null -eq $cost -or $null -eq $benefit) { return $false }
    return ([long]$cost * $script:GatePercent) -gt ([long]$benefit * $percent)
}

function Test-ParallelPrecedenceJustified {
    <#
    .SYNOPSIS
        Throw precedence_not_justified for an ordering that fails the scheduling rule.
    .DESCRIPTION
        For each precedence entry of kind "cost", the unordered pair {before,
        after} is accepted when it is a returned edge. Otherwise the entry is
        rejected with the pair's recorded estimates: the tolerated overlap's cost
        and benefit, or merge time 0 and the pair's gain (the shorter of the two
        items' band durations, Get-BlastRadiusPairBenefit) when the pair is not a
        detected conflict. A "correctness" entry whose reason is blank or
        whitespace is rejected. An entry without kind is skipped. Entries are
        tested in order and the first rejection is thrown. Under -Mode
        speed_first (issue #1294) a recorded edge with hard true counts only
        when the speed-first rule makes the pair an edge, and the reported
        estimates are the speed-first ones: the pair repriced by
        Get-BlastRadiusSpeedFirstPairDecision when the items carry
        blast_radius and -Config is supplied, else the recorded estimates,
        or merge time 0 and the shorter remaining time (estimated_minutes,
        else the band duration) for a pair that is not a detected conflict.
    .PARAMETER Entry
        The scheduling result: precedence, edges, tolerated_overlaps, and items
        (issue_num and complexity_band).
    .PARAMETER Tolerance
        A value returned by Get-ConfigConflictTolerance, for the band durations.
    .PARAMETER Mode
        safety_first (default; the rule unchanged) or speed_first.
    .PARAMETER Config
        The parsed blast-radius truth table, read only by speed_first to reprice a pair; null uses the recorded estimates.
    .OUTPUTS
        System.Int32. The number of tested "cost" entries.
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param(
        [Parameter(Mandatory = $true)][System.Collections.IDictionary] $Entry,
        [Parameter(Mandatory = $true)][hashtable] $Tolerance,
        [ValidateSet('safety_first', 'speed_first')][string] $Mode = 'safety_first',
        [AllowNull()][object] $Config = $null
    )

    $edges = @(Get-PrecedenceGateValue -Map $Entry -Key 'edges')
    $tolerated = @(Get-PrecedenceGateValue -Map $Entry -Key 'tolerated_overlaps')
    $items = @(Get-PrecedenceGateValue -Map $Entry -Key 'items')
    $checked = 0
    $speedFirst = $Mode -ceq $script:GateSpeedFirstMode
    # Test the entries in recorded order; the first rejection is thrown.
    foreach ($precedence in @(Get-PrecedenceGateValue -Map $Entry -Key 'precedence')) {
        $kind = Get-PrecedenceGateValue -Map $precedence -Key 'kind'
        if ($null -eq $kind) { continue }
        $before = [long](Get-PrecedenceGateValue -Map $precedence -Key 'before')
        $after = [long](Get-PrecedenceGateValue -Map $precedence -Key 'after')
        $flag = "--after ${after}:${before}"
        if ($kind -ceq 'correctness') {
            if ([string]::IsNullOrWhiteSpace([string](Get-PrecedenceGateValue -Map $precedence -Key 'reason'))) {
                throw "$($script:PrecedenceNotJustified): $flag is marked as a correctness ordering with an empty reason"
            }
            continue
        }
        $checked++
        $edge = Find-PrecedenceGatePairRecord -Record $edges -First $before -Second $after
        # Under speed_first no class is hard, so a hard edge counts only when its estimates meet the rule.
        $hardOnly = $speedFirst -and $null -ne $edge -and $true -eq (Get-PrecedenceGateValue -Map $edge -Key 'hard') -and
        -not (Test-PrecedenceGateSpeedFirstEdge -Record $edge -Tolerance $Tolerance)
        if ($null -ne $edge -and -not $hardOnly) { continue }
        $overlap = if ($null -ne $edge) { $edge } else { Find-PrecedenceGatePairRecord -Record $tolerated -First $before -Second $after }
        $repriced = $null
        if ($speedFirst -and $null -ne $overlap) {
            $reason = if ($null -ne $edge) { @(Get-PrecedenceGateValue -Map $edge -Key 'reason') } else { @(Get-PrecedenceGateValue -Map $overlap -Key 'reasons') }
            $repriced = Get-PrecedenceGateSpeedFirstDecision -Entry $Entry -First $before -Second $after -Reason ([string[]]@($reason | Where-Object { $null -ne $_ })) -Tolerance $Tolerance -Config $Config
            if ($null -ne $repriced -and $repriced['edge']) { continue }
        }
        if ($null -ne $repriced) {
            $cost = [long]$repriced['cost']
            $benefit = [long]$repriced['benefit']
        } elseif ($null -ne $overlap -and (-not $speedFirst -or $null -ne (Get-PrecedenceGateValue -Map $overlap -Key 'benefit'))) {
            $cost = [long](Get-PrecedenceGateValue -Map $overlap -Key 'cost')
            $benefit = [long](Get-PrecedenceGateValue -Map $overlap -Key 'benefit')
        } elseif ($speedFirst) {
            # A pair that is not a detected conflict, or a record without a benefit: the shorter remaining time.
            $cost = [long](Get-PrecedenceGateValue -Map $overlap -Key 'cost')
            $benefit = [long]([System.Math]::Min((Get-PrecedenceGateRemaining -Item (Get-PrecedenceGateItem -Item $items -IssueNum $before) -Tolerance $Tolerance),
                    (Get-PrecedenceGateRemaining -Item (Get-PrecedenceGateItem -Item $items -IssueNum $after) -Tolerance $Tolerance)))
        } else {
            $cost = [long]0
            $benefit = Get-BlastRadiusPairBenefit -BandA (Get-PrecedenceGateItemBand -Item $items -IssueNum $before) `
                -BandB (Get-PrecedenceGateItemBand -Item $items -IssueNum $after) -Tolerance $Tolerance
        }
        throw "$($script:PrecedenceNotJustified): $flag fails the parallel scheduling rule (merge time $cost min does not exceed parallel gain $benefit min); add --reason `"<text>`" to record a correctness ordering"
    }
    return $checked
}

Export-ModuleMember -Function Test-ParallelPrecedenceJustified
