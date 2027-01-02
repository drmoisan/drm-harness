<#
.SYNOPSIS
    Speed-first pricing of one detected conflict (issue #1294).

.DESCRIPTION
    Destination-runtime PowerShell mirror of
    scripts/dev_tools/_blast_radius_speed_first.py. Each overlap element of a
    detected pair is placed in one class (read_only, mergeable, or remediation);
    every class present contributes its cost once, and the pair is an edge only
    when tolerance_percent is 0 or cost * 100 > benefit * tolerance_percent. No
    class is hard. BlastRadiusScheduling.psm1 dispatches here under the
    speed_first scheduling mode.

    Classification (first matching class wins within a row):
      - Overlapping path pair: read_only when EntryA matches A's read_paths or
        EntryB matches B's read_paths; mergeable when a concrete entry matches
        append_only_paths or speed_first.regenerated_paths, when both entries
        are declared separable on their own side, or when the pair is not two
        equal concrete entries; otherwise remediation.
      - Shared surface: read_only when it matches either item's read_paths;
        mergeable when it matches append_only_paths or regenerated_paths;
        otherwise remediation.
      - Shared module: read_only when one item has at least one path inside the
        module and every such path matches its read_paths; otherwise mergeable.
      - Shared contract identifier: always remediation.
    Matching uses Test-MergeablePath (exact entries and ** globs).

    Parity notes for maintainers:
      - The Python module is the reference implementation; the committed
        fixtures under tests/fixtures/blast_radius/speed_first bind the two
        runtimes, including the byte-identical reader error strings.
      - Every function is pure: no filesystem, subprocess, network, or clock
        access, and no input is mutated.
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path -Path $PSScriptRoot -ChildPath 'BlastRadiusGlob.psm1') -Force -ErrorAction Stop
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath 'BlastRadiusConfig.psm1') -Force -ErrorAction Stop
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath 'BlastRadiusConflict.psm1') -Force -ErrorAction Stop
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath 'BlastRadiusValidation.psm1') -Force -ErrorAction Stop
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath 'BlastRadiusNormalization.psm1') -Force -ErrorAction Stop

# The optional conflict_tolerance member and the label every reader error carries.
$script:SpeedFirstMember = 'speed_first'
$script:SpeedFirstLabel = 'config["conflict_tolerance"]["speed_first"]'
$script:SpeedFirstMemberName = @('merge_pass_minutes', 'remediation_minutes', 'regenerated_paths')

# Built-in defaults, applied per name when the name, the member, or the key is absent.
$script:MergePassMinutesDefault = 15
$script:RemediationMinutesDefault = 60

# tolerance_percent is a percentage of the benefit.
$script:SpeedFirstPercent = 100

# Return the defaults record.
function Get-SpeedFirstDefaultConfig {
    [CmdletBinding()]
    [OutputType([hashtable])]
    param()

    return @{ merge_pass_minutes = [long]$script:MergePassMinutesDefault; remediation_minutes = [long]$script:RemediationMinutesDefault; regenerated_paths = [string[]]@() }
}

# Read one optional integer name of at least 1; booleans and non-integers fail.
function Get-SpeedFirstMinute {
    [CmdletBinding()]
    [OutputType([long])]
    param(
        [Parameter(Mandatory = $true)]
        [System.Collections.IDictionary] $Member,
        [Parameter(Mandatory = $true)]
        [string] $Name,
        [Parameter(Mandatory = $true)]
        [long] $Default
    )

    if (-not $Member.Contains($Name)) { return $Default }
    $value = $Member[$Name]
    $isInteger = $value -is [int] -or $value -is [long] -or $value -is [int16] -or $value -is [byte]
    if ($value -is [bool] -or -not $isInteger -or $value -lt 1) {
        throw "$script:SpeedFirstLabel[""$Name""] must be an integer >= 1."
    }
    return [long]$value
}

# Read the optional pattern list, deduplicated and ordinally sorted.
function Get-SpeedFirstPattern {
    [CmdletBinding()]
    [OutputType([string[]])]
    param(
        [Parameter(Mandatory = $true)]
        [System.Collections.IDictionary] $Member
    )

    $name = 'regenerated_paths'
    if (-not $Member.Contains($name)) { return [string[]]@() }
    $value = $Member[$name]
    $message = "$script:SpeedFirstLabel[""$name""] must be a list of non-empty strings."
    if ($null -eq $value -or $value -is [string] -or $value -is [System.Collections.IDictionary] -or $value -isnot [System.Collections.IEnumerable]) { throw $message }
    foreach ($entry in $value) {
        if ($entry -isnot [string] -or [string]::IsNullOrWhiteSpace($entry)) { throw $message }
    }
    return [string[]]@(Get-OrdinalSortedEntry -Entry ([string[]]@($value)))
}

function Get-BlastRadiusSpeedFirstConfig {
    <#
    .SYNOPSIS
        Read and strictly validate the optional conflict_tolerance.speed_first member.

    .DESCRIPTION
        Port of speed_first_config. An absent conflict_tolerance key, an absent
        member, and each absent name read as the built-in defaults:
        merge_pass_minutes 15, remediation_minutes 60, and no regenerated paths.
        Any other name, a non-object member, a boolean or non-integer or
        below-1 minute value, and a non-list or blank-entry regenerated_paths
        throw an error naming the key, byte-identical to the Python reference.

    .PARAMETER Config
        Parsed config/blast-radius.json.

    .OUTPUTS
        System.Collections.Hashtable. Keys merge_pass_minutes,
        remediation_minutes, and regenerated_paths (ordinally sorted).
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param(
        [Parameter(Mandatory = $true)]
        [AllowNull()]
        [object] $Config
    )

    $mapping = Get-RequiredMapping -Value $Config -FieldName 'config'
    if (-not $mapping.ContainsKey('conflict_tolerance') -or $null -eq $mapping['conflict_tolerance']) { return Get-SpeedFirstDefaultConfig }
    $tolerance = Get-RequiredMapping -Value $mapping['conflict_tolerance'] -FieldName 'config["conflict_tolerance"]'
    if (-not $tolerance.ContainsKey($script:SpeedFirstMember)) { return Get-SpeedFirstDefaultConfig }

    # A dictionary and the PSCustomObject ConvertFrom-Json yields are objects; any
    # other value, including null, a list, and a scalar, is rejected.
    $raw = $tolerance[$script:SpeedFirstMember]
    if ($raw -isnot [System.Collections.IDictionary] -and $raw -isnot [System.Management.Automation.PSCustomObject]) { throw "$script:SpeedFirstLabel must be an object." }
    $member = Get-RequiredMapping -Value $raw -FieldName $script:SpeedFirstLabel
    $unknown = @(@($member.Keys | ForEach-Object { [string]$_ }) | Where-Object { $script:SpeedFirstMemberName -cnotcontains $_ })
    if ($unknown.Count -gt 0) {
        throw "$script:SpeedFirstLabel carries unknown members: $((Get-OrdinalSortedEntry -Entry ([string[]]$unknown)) -join ', ')."
    }

    return @{
        merge_pass_minutes  = Get-SpeedFirstMinute -Member $member -Name 'merge_pass_minutes' -Default $script:MergePassMinutesDefault
        remediation_minutes = Get-SpeedFirstMinute -Member $member -Name 'remediation_minutes' -Default $script:RemediationMinutesDefault
        regenerated_paths   = [string[]]@(Get-SpeedFirstPattern -Member $member)
    }
}

# Report whether one entry matches an access list of the item.
function Test-SpeedFirstAccessMatch {
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyString()]
        [string] $Entry,
        [AllowNull()]
        [System.Collections.IDictionary] $Access,
        [Parameter(Mandatory = $true)]
        [string] $Name
    )

    if ($null -eq $Access -or -not $Access.Contains($Name) -or $null -eq $Access[$Name]) { return $false }
    $pattern = [string[]]@($Access[$Name] | ForEach-Object { [string]$_ })
    if ($pattern.Count -eq 0) { return $false }
    return [bool](Test-MergeablePath -Entry $Entry -MergeablePath $pattern)
}

# Classify one overlapping path pair (first matching class wins).
function Get-SpeedFirstPathPairClass {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)][string] $EntryA,
        [Parameter(Mandatory = $true)][string] $EntryB,
        [AllowEmptyCollection()][string[]] $Pattern,
        [AllowNull()][System.Collections.IDictionary] $AccessA,
        [AllowNull()][System.Collections.IDictionary] $AccessB
    )

    if ((Test-SpeedFirstAccessMatch -Entry $EntryA -Access $AccessA -Name 'read_paths') -or (Test-SpeedFirstAccessMatch -Entry $EntryB -Access $AccessB -Name 'read_paths')) { return 'read_only' }
    $concrete = @(@($EntryA, $EntryB) | Where-Object { -not (Test-GlobEntry -Entry $_) })
    foreach ($entry in $concrete) {
        if ($Pattern.Count -gt 0 -and (Test-MergeablePath -Entry $entry -MergeablePath $Pattern)) { return 'mergeable' }
    }
    if ((Test-SpeedFirstAccessMatch -Entry $EntryA -Access $AccessA -Name 'separable_paths') -and (Test-SpeedFirstAccessMatch -Entry $EntryB -Access $AccessB -Name 'separable_paths')) { return 'mergeable' }
    if ($concrete.Count -eq 2 -and [string]::Equals($EntryA, $EntryB, [System.StringComparison]::Ordinal)) { return 'remediation' }
    return 'mergeable'
}

# Report whether the item has paths inside a module and only reads them.
# No path is resolved without a read_paths entry, and none after the first inside path that is not read (issue #1307).
function Test-SpeedFirstModuleReadOnly {
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory = $true)][hashtable] $Radius,
        [AllowNull()][System.Collections.IDictionary] $Access,
        [Parameter(Mandatory = $true)][string] $Module,
        [Parameter(Mandatory = $true)][AllowNull()][object] $Config
    )

    # An item without paths answers before the configuration is read.
    $paths = @($Radius['paths'])
    if ($paths.Count -eq 0) { return $false }

    # The module map is validated before the access list, so an invalid one is an error with and without a list.
    $null = @(Get-ConfigModuleEntry -Config $Config)
    if ($null -eq $Access -or -not $Access.Contains('read_paths') -or $null -eq $Access['read_paths'] -or @($Access['read_paths']).Count -eq 0) { return $false }

    $found = $false
    foreach ($path in $paths) {
        if (@(Resolve-BlastRadiusModule -PathEntry ([string[]]@($path)) -Config $Config) -cnotcontains $Module) { continue }
        if (-not (Test-SpeedFirstAccessMatch -Entry $path -Access $Access -Name 'read_paths')) { return $false }
        $found = $true
    }
    return $found
}

# Return the classes present among a pair's overlap elements, in class order.
function Get-SpeedFirstPairClass {
    [CmdletBinding()]
    [OutputType([string[]])]
    param(
        [Parameter(Mandatory = $true)][AllowNull()][object] $RadiusA,
        [Parameter(Mandatory = $true)][AllowNull()][object] $RadiusB,
        [Parameter(Mandatory = $true)][AllowNull()][object] $Config,
        [Parameter(Mandatory = $true)][hashtable] $Tolerance,
        [Parameter(Mandatory = $true)][hashtable] $SpeedFirst,
        [AllowNull()][System.Collections.IDictionary] $AccessA,
        [AllowNull()][System.Collections.IDictionary] $AccessB
    )

    $left = ConvertTo-NormalizedBlastRadius -Radius $RadiusA
    $right = ConvertTo-NormalizedBlastRadius -Radius $RadiusB
    $pattern = [string[]]@(@($Tolerance['append_only_paths']) + @($SpeedFirst['regenerated_paths']) | Where-Object { $null -ne $_ })
    $present = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)

    $mergeable = [string[]]@(Get-ConfigMergeablePath -Config $Config)
    $pathsA = @(Get-NonMergeablePathEntry -Entry ([string[]]@($left['paths'])) -MergeablePath $mergeable)
    $pathsB = @(Get-NonMergeablePathEntry -Entry ([string[]]@($right['paths'])) -MergeablePath $mergeable)
    foreach ($pair in @(Get-OverlappingPathPair -PathA $pathsA -PathB $pathsB)) {
        [void]$present.Add((Get-SpeedFirstPathPairClass -EntryA $pair['EntryA'] -EntryB $pair['EntryB'] -Pattern $pattern -AccessA $AccessA -AccessB $AccessB))
    }

    foreach ($surface in @(@($left['shared_surfaces']) | Where-Object { @($right['shared_surfaces']) -ccontains $_ })) {
        if ((Test-SpeedFirstAccessMatch -Entry $surface -Access $AccessA -Name 'read_paths') -or (Test-SpeedFirstAccessMatch -Entry $surface -Access $AccessB -Name 'read_paths')) {
            [void]$present.Add('read_only')
        } elseif ($pattern.Count -gt 0 -and (Test-MergeablePath -Entry $surface -MergeablePath $pattern)) {
            [void]$present.Add('mergeable')
        } else {
            [void]$present.Add('remediation')
        }
    }

    foreach ($module in @(@($left['modules']) | Where-Object { @($right['modules']) -ccontains $_ })) {
        $oneSideReads = (Test-SpeedFirstModuleReadOnly -Radius $left -Access $AccessA -Module $module -Config $Config) -or (Test-SpeedFirstModuleReadOnly -Radius $right -Access $AccessB -Module $module -Config $Config)
        [void]$present.Add($(if ($oneSideReads) { 'read_only' } else { 'mergeable' }))
    }

    if (@(@($left['contracts']) | Where-Object { @($right['contracts']) -ccontains $_ }).Count -gt 0) { [void]$present.Add('remediation') }

    return [string[]]@(@('read_only', 'mergeable', 'remediation') | Where-Object { $present.Contains($_) })
}

# Return an item's remaining minutes: its estimate, else its band duration.
function Get-SpeedFirstRemaining {
    [CmdletBinding()]
    [OutputType([long])]
    param(
        [AllowNull()][object] $Estimate,
        [AllowNull()][object] $Band,
        [Parameter(Mandatory = $true)][hashtable] $Tolerance
    )

    if ($null -ne $Estimate) { return [long]$Estimate }
    $resolved = if ($null -eq $Band) { $Tolerance['default_band'] } else { $Band }
    if ($resolved -isnot [string] -or -not $Tolerance['band_durations'].ContainsKey($resolved)) {
        throw "band '$resolved' must be one of C1, C2, C3, C4."
    }
    return [long]$Tolerance['band_durations'][$resolved]
}

function Get-BlastRadiusSpeedFirstPairDecision {
    <#
    .SYNOPSIS
        Decide one detected conflict under the speed-first rule.

    .DESCRIPTION
        Port of decide_pair_speed_first. Classifies the pair's overlap
        elements, prices each class present once (read_only 0, mergeable
        merge_pass_minutes, remediation the run's remediation minutes), takes
        the benefit as the smaller remaining time of the two items (an
        estimate, else the band duration, an absent band reading default_band),
        and applies edge iff tolerance_percent is 0 or
        cost * 100 > benefit * tolerance_percent. hard is always false.

    .PARAMETER RadiusA
        First radius record.

    .PARAMETER RadiusB
        Second radius record.

    .PARAMETER Config
        Parsed truth table carrying conflict_tolerance.

    .PARAMETER Tolerance
        A value returned by Get-ConfigConflictTolerance.

    .PARAMETER Reason
        The relation's reason kinds in canonical order; must be non-empty.

    .PARAMETER BandA
        First item's band, or null for default_band.

    .PARAMETER BandB
        Second item's band, or null for default_band.

    .PARAMETER EstimatedA
        First item's remaining minutes, or null.

    .PARAMETER EstimatedB
        Second item's remaining minutes, or null.

    .PARAMETER AccessA
        Optional access lists of the first item (read_paths, separable_paths).

    .PARAMETER AccessB
        Optional access lists of the second item (read_paths, separable_paths).

    .PARAMETER RemediationMinutes
        The run's remediation minutes; when null the config member (default 60) applies.

    .OUTPUTS
        System.Collections.Hashtable. Keys edge, hard, cost, benefit,
        cost_class, and reason.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param(
        [Parameter(Mandatory = $true)][AllowNull()][object] $RadiusA,
        [Parameter(Mandatory = $true)][AllowNull()][object] $RadiusB,
        [Parameter(Mandatory = $true)][AllowNull()][object] $Config,
        [Parameter(Mandatory = $true)][hashtable] $Tolerance,
        [AllowEmptyCollection()][string[]] $Reason = @(),
        [AllowNull()][object] $BandA,
        [AllowNull()][object] $BandB,
        [AllowNull()][object] $EstimatedA,
        [AllowNull()][object] $EstimatedB,
        [AllowNull()][System.Collections.IDictionary] $AccessA,
        [AllowNull()][System.Collections.IDictionary] $AccessB,
        [AllowNull()][object] $RemediationMinutes
    )

    if (@($Reason).Count -eq 0) { throw 'speed-first pricing needs a detected conflict.' }
    $speed = Get-BlastRadiusSpeedFirstConfig -Config $Config
    $class = @(Get-SpeedFirstPairClass -RadiusA $RadiusA -RadiusB $RadiusB -Config $Config -Tolerance $Tolerance -SpeedFirst $speed -AccessA $AccessA -AccessB $AccessB)
    $remediation = if ($null -eq $RemediationMinutes) { [long]$speed['remediation_minutes'] } else { [long]$RemediationMinutes }

    # Each class present is reconciled by one pass, so each is counted once.
    [long]$cost = 0
    foreach ($name in $class) {
        if ($name -ceq 'mergeable') { $cost += [long]$speed['merge_pass_minutes'] }
        elseif ($name -ceq 'remediation') { $cost += $remediation }
    }
    $benefit = [long]([System.Math]::Min((Get-SpeedFirstRemaining -Estimate $EstimatedA -Band $BandA -Tolerance $Tolerance), (Get-SpeedFirstRemaining -Estimate $EstimatedB -Band $BandB -Tolerance $Tolerance)))
    $percent = [long]$Tolerance['tolerance_percent']
    $edge = $percent -eq 0 -or ($cost * $script:SpeedFirstPercent -gt $benefit * $percent)
    $costClass = if ($class.Count -gt 0) { $class[-1] } else { 'read_only' }
    return @{ edge = $edge; hard = $false; cost = $cost; benefit = $benefit; cost_class = $costClass; reason = @($Reason)[0] }
}

Export-ModuleMember -Function `
    Get-BlastRadiusSpeedFirstConfig, `
    Get-BlastRadiusSpeedFirstPairDecision
