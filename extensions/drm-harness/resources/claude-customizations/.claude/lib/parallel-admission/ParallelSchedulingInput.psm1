<#
.SYNOPSIS
    Scheduling-mode resolution and duration estimates for parallel planning (issue #1294).

.DESCRIPTION
    Pure functions behind the scheduling-mode and estimate-durations subcommands
    of Invoke-ParallelAdmission.ps1:
      - Resolve-ParallelSchedulingMode: directive > flag > speed_first.
      - Get-ParallelRecordedSchedulingMode: a checkpoint's recorded mode; absent reads safety_first.
      - Get-ParallelPlanTaskCount: distinct [P<n>-T<m>] IDs at the start of checklist lines.
      - Get-ParallelStageMedian: the median, an even count rounded up to a whole minute.
      - Get-ParallelDurationEstimate: per-stage medians over parsed stage-timing records.
      - Select-ParallelStageTimingPath: keeps active/ and completed/ evidence/other/ stage-timing files.
      - Invoke-ParallelSchedulingModeCommand and Invoke-ParallelDurationEstimateCommand:
        the subcommand bodies; every file access goes through injected list and read seams.
    Every function is pure: no filesystem, subprocess, network, or clock access.
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path -Path $PSScriptRoot -ChildPath 'ParallelAdmissionJson.psm1') -Force -ErrorAction Stop

# Recorded mode values use underscores; flag values use hyphens.
$script:SafetyFirst = 'safety_first'
$script:SpeedFirst = 'speed_first'
$script:FlagMode = @{ 'safety-first' = 'safety_first'; 'speed-first' = 'speed_first' }
$script:ModeError = 'scheduling mode must be safety-first or speed-first (recorded as safety_first or speed_first), got'

# Stated defaults (decision D5 of Resolve-EpicProgressStepDefault), in minutes.
$script:ExecutionMinutesPerTask = 5
$script:StageDefault = [ordered]@{ review = 14; pr = 3; ci = 17; merge = 5 }

# The exact stage names read; older names (feature_review, pr, ci) are not counted.
$script:StageName = [ordered]@{ review = 'S7_feature_review'; pr = 'S8_create_pr'; ci = 'S9_ci_green' }
$script:RemediationStage = 'remediation_cycle_1'

# A stage median is used only with at least this many distinct issues.
$script:MinimumIssueCount = 5

# A plan task ID at the start of a checklist line.
$script:TaskIdPattern = '^- \[[ x]\] \[(P\d+-T\d+)\]'

# A stage-timing file relative to the docs root (separators already written as /).
$script:StageTimingPattern = '^(active|completed)/(?:[^/]+/)*evidence/other/stage-timing\.[^/]+\.json$'

function Resolve-ParallelSchedulingMode {
    <#
    .SYNOPSIS
        Resolve a run's scheduling mode: a directive mode, else a flag, else speed_first.

    .PARAMETER DirectiveMode
        The mode named by a recorded owner directive of class scheduling (safety_first or speed_first), or empty.

    .PARAMETER Flag
        The /parallel-plan --scheduling value (safety-first or speed-first), or empty.

    .OUTPUTS
        System.Collections.Specialized.OrderedDictionary. Keys scheduling_mode and source (directive, flag, or default).
    #>
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param(
        [AllowNull()][AllowEmptyString()][string] $DirectiveMode,
        [AllowNull()][AllowEmptyString()][string] $Flag
    )

    # Validate both inputs before precedence, so an invalid value never passes silently.
    $hasDirective = -not [string]::IsNullOrEmpty($DirectiveMode)
    $hasFlag = -not [string]::IsNullOrEmpty($Flag)
    if ($hasDirective -and @($script:SafetyFirst, $script:SpeedFirst) -cnotcontains $DirectiveMode) { throw "$script:ModeError '$DirectiveMode'." }
    if ($hasFlag -and @($script:FlagMode.Keys) -cnotcontains $Flag) { throw "$script:ModeError '$Flag'." }

    if ($hasDirective) { return [ordered]@{ scheduling_mode = $DirectiveMode; source = 'directive' } }
    if ($hasFlag) { return [ordered]@{ scheduling_mode = $script:FlagMode[$Flag]; source = 'flag' } }
    return [ordered]@{ scheduling_mode = $script:SpeedFirst; source = 'default' }
}

function Get-ParallelRecordedSchedulingMode {
    <#
    .SYNOPSIS
        Read the scheduling_mode a checkpoint or record carries; an absent key reads safety_first.

    .PARAMETER Record
        The parsed checkpoint, manifest, or durable record.

    .OUTPUTS
        System.String. safety_first or speed_first; any other recorded value throws.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory = $true)][System.Collections.IDictionary] $Record)

    if (-not $Record.Contains('scheduling_mode') -or $null -eq $Record['scheduling_mode']) { return $script:SafetyFirst }
    $value = $Record['scheduling_mode']
    if ($value -isnot [string] -or @($script:SafetyFirst, $script:SpeedFirst) -cnotcontains $value) { throw "$script:ModeError '$value'." }
    return $value
}

function Get-ParallelPlanTaskCount {
    <#
    .SYNOPSIS
        Count the distinct [P<n>-T<m>] task IDs at the start of - [ ] [P and - [x] [P checklist lines.

    .PARAMETER PlanText
        The plan file text; an empty text has no task.

    .OUTPUTS
        System.Int64. The number of distinct task IDs.
    #>
    [CmdletBinding()]
    [OutputType([long])]
    param([AllowNull()][AllowEmptyString()][string] $PlanText)

    if ([string]::IsNullOrEmpty($PlanText)) { return [long]0 }
    $seen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    foreach ($line in ($PlanText -split "`r?`n")) {
        $match = [regex]::Match($line, $script:TaskIdPattern)
        if ($match.Success) { [void]$seen.Add($match.Groups[1].Value) }
    }
    return [long]$seen.Count
}

function Get-ParallelStageMedian {
    <#
    .SYNOPSIS
        Return the median of whole-minute samples; an even count takes the mean of the middle pair, rounded up.

    .PARAMETER Value
        One or more samples.

    .OUTPUTS
        System.Int64. The median.
    #>
    [CmdletBinding()]
    [OutputType([long])]
    param([Parameter(Mandatory = $true)][long[]] $Value)

    if ($Value.Count -eq 0) { throw 'a median needs at least one sample.' }
    $sorted = [long[]]@($Value | Sort-Object)
    $middle = [int][System.Math]::Floor($sorted.Count / 2)
    if ($sorted.Count % 2 -eq 1) { return $sorted[$middle] }
    return [long][System.Math]::Ceiling(($sorted[$middle - 1] + $sorted[$middle]) / 2.0)
}

# Parse one ISO 8601 timestamp; return $null when it is missing or unparseable.
function ConvertTo-ParallelStageInstant {
    [CmdletBinding()]
    [OutputType([System.DateTimeOffset])]
    param([AllowNull()][object] $Value)

    if ($Value -is [System.DateTimeOffset]) { return $Value }
    if ($Value -is [datetime]) { return [System.DateTimeOffset]::new($Value.ToUniversalTime()) }
    if ($Value -isnot [string] -or [string]::IsNullOrWhiteSpace($Value)) { return $null }
    $parsed = [System.DateTimeOffset]::MinValue
    $style = [System.Globalization.DateTimeStyles]::AssumeUniversal
    if ([System.DateTimeOffset]::TryParse($Value, [System.Globalization.CultureInfo]::InvariantCulture, $style, [ref]$parsed)) { return $parsed }
    return $null
}

# Read the issue of a parsed stage-timing record from issue or issue-num; $null when absent.
function Get-ParallelStageTimingIssue {
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory = $true)][System.Collections.IDictionary] $Record)

    foreach ($name in @('issue', 'issue-num')) {
        if (-not $Record.Contains($name)) { continue }
        $value = $Record[$name]
        $isInteger = $value -is [int] -or $value -is [long]
        if (($value -is [string] -and -not [string]::IsNullOrWhiteSpace($value)) -or $isInteger) { return ([string]$value).Trim() }
    }
    return $null
}

# Return the whole-minute duration of the attempt-1 entry of a stage, or $null.
function Get-ParallelStageSample {
    [CmdletBinding()]
    [OutputType([long])]
    param([Parameter(Mandatory = $true)][System.Collections.IDictionary] $Record, [Parameter(Mandatory = $true)][string] $Stage)

    if (-not $Record.Contains('stage_timing')) { return $null }
    foreach ($entry in @($Record['stage_timing'])) {
        if ($entry -isnot [System.Collections.IDictionary]) { continue }
        $attempt = if ($entry.Contains('attempt')) { $entry['attempt'] } else { $null }
        $isFirst = ($attempt -is [int] -or $attempt -is [long]) -and $attempt -eq 1
        if (-not $entry.Contains('stage') -or $entry['stage'] -cne $Stage -or -not $isFirst) { continue }
        $started = ConvertTo-ParallelStageInstant -Value $(if ($entry.Contains('started_at')) { $entry['started_at'] } else { $null })
        $ended = ConvertTo-ParallelStageInstant -Value $(if ($entry.Contains('ended_at')) { $entry['ended_at'] } else { $null })
        if ($null -eq $started -or $null -eq $ended -or $ended -lt $started) { return $null }
        return [long][System.Math]::Ceiling(($ended - $started).TotalSeconds / 60.0)
    }
    return $null
}

function Get-ParallelDurationEstimate {
    <#
    .SYNOPSIS
        Compute the stage medians, the remediation median, and each item's remaining minutes.

    .DESCRIPTION
        One sample per issue per stage, from the issue's file with the latest
        stamp in its file name and that file's attempt-1 entry. A median is used
        when at least 5 distinct issues supply a sample, else the stated default
        (review 14, pr 3, ci 17; merge is always 5). remediation_minutes is the
        remediation_cycle_1 median when measured and null otherwise. An item's
        estimated_minutes is 5 x plan_task_count + review + pr + ci + merge, and
        null when its plan text is absent or has no task ID.

    .PARAMETER StageTimingFile
        Parsed stage-timing files: records with Name (the file path or name) and Content (the parsed object).

    .PARAMETER PlanText
        Item plan texts keyed by issue number; a null value is an item with no plan.

    .OUTPUTS
        System.Collections.Specialized.OrderedDictionary. Keys remediation_minutes, remediation_source,
        stage_minutes, stage_sources, and items.
    #>
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param(
        [AllowEmptyCollection()][object[]] $StageTimingFile = @(),
        [AllowNull()][System.Collections.IDictionary] $PlanText
    )

    # Keep the latest-stamped file per issue; the stamp sorts ordinally in yyyy-MM-ddTHH-mm form.
    $latest = [System.Collections.Generic.Dictionary[string, object]]::new([StringComparer]::Ordinal)
    foreach ($file in $StageTimingFile) {
        $content = $file['Content']
        if ($content -isnot [System.Collections.IDictionary]) { continue }
        $issue = Get-ParallelStageTimingIssue -Record $content
        if ($null -eq $issue) { continue }
        $slashed = ([string]$file['Name']) -replace '\\', '/'
        $name = $slashed.Substring($slashed.LastIndexOf('/') + 1)
        if (-not $latest.ContainsKey($issue) -or [string]::CompareOrdinal($name, $latest[$issue]['Name']) -gt 0) {
            $latest[$issue] = @{ Name = $name; Content = $content }
        }
    }

    $stageMinutes = [ordered]@{}
    $stageSources = [ordered]@{}
    foreach ($key in $script:StageName.Keys) {
        $sample = [long[]]@($latest.Values | ForEach-Object { Get-ParallelStageSample -Record $_['Content'] -Stage $script:StageName[$key] } | Where-Object { $null -ne $_ })
        $measured = $sample.Count -ge $script:MinimumIssueCount
        $stageMinutes[$key] = if ($measured) { Get-ParallelStageMedian -Value $sample } else { [long]$script:StageDefault[$key] }
        $stageSources[$key] = if ($measured) { 'measured' } else { 'default' }
    }
    $stageMinutes['merge'] = [long]$script:StageDefault['merge']
    $stageSources['merge'] = 'default'

    $remediation = [long[]]@($latest.Values | ForEach-Object { Get-ParallelStageSample -Record $_['Content'] -Stage $script:RemediationStage } | Where-Object { $null -ne $_ })
    $remediationMeasured = $remediation.Count -ge $script:MinimumIssueCount

    $items = [ordered]@{}
    if ($null -ne $PlanText) {
        foreach ($issue in @($PlanText.Keys | ForEach-Object { [string]$_ } | Sort-Object { [long]$_ })) {
            $count = Get-ParallelPlanTaskCount -PlanText $PlanText[$issue]
            $estimate = if ($count -gt 0) { $script:ExecutionMinutesPerTask * $count + $stageMinutes['review'] + $stageMinutes['pr'] + $stageMinutes['ci'] + $stageMinutes['merge'] } else { $null }
            $items[$issue] = [ordered]@{ estimated_minutes = $estimate; plan_task_count = $count }
        }
    }

    return [ordered]@{
        remediation_minutes = if ($remediationMeasured) { Get-ParallelStageMedian -Value $remediation } else { $null }
        remediation_source  = if ($remediationMeasured) { 'measured' } else { 'default' }
        stage_minutes       = $stageMinutes
        stage_sources       = $stageSources
        items               = $items
    }
}

function Select-ParallelStageTimingPath {
    <#
    .SYNOPSIS
        Keep, in input order, each stage-timing file under active/ or completed/ evidence/other/ of the docs root.

    .DESCRIPTION
        Each path is read with \ as / and compared ordinally. A kept path is the
        docs root, then /, then active/ or completed/, then zero or more folder
        segments, then evidence/other/stage-timing.<name>.json. Every other path,
        including one outside the docs root, is dropped.

    .PARAMETER DocsRoot
        The development-docs root, in the same form as the listed paths.

    .PARAMETER Path
        The listed paths.

    .OUTPUTS
        System.String[]. The kept paths, unchanged.
    #>
    [CmdletBinding()]
    [OutputType([string[]])]
    param(
        [Parameter(Mandatory = $true)][string] $DocsRoot,
        [AllowEmptyCollection()][string[]] $Path = @()
    )

    $root = ($DocsRoot -replace '\\', '/').TrimEnd('/') + '/'
    $kept = foreach ($candidate in $Path) {
        $normalized = $candidate -replace '\\', '/'
        if (-not $normalized.StartsWith($root, [System.StringComparison]::Ordinal)) { continue }
        if ($normalized.Substring($root.Length) -cmatch $script:StageTimingPattern) { $candidate }
    }
    return [string[]]@($kept)
}

function Invoke-ParallelSchedulingModeCommand {
    <#
    .SYNOPSIS
        scheduling-mode: resolve the mode and return it as JSON text.

    .PARAMETER Flag
        The --scheduling flag value, or empty.

    .PARAMETER DirectiveMode
        The owner-directive mode, or empty.

    .OUTPUTS
        System.String. {"scheduling_mode": ..., "source": ...} with ordinally sorted keys.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [AllowNull()][AllowEmptyString()][string] $Flag,
        [AllowNull()][AllowEmptyString()][string] $DirectiveMode
    )

    return ConvertTo-ParallelAdmissionJson -Value (Resolve-ParallelSchedulingMode -DirectiveMode $DirectiveMode -Flag $Flag)
}

function Invoke-ParallelDurationEstimateCommand {
    <#
    .SYNOPSIS
        estimate-durations: list, filter, read, and parse stage-timing files, then estimate.

    .DESCRIPTION
        The list seam's output passes through Select-ParallelStageTimingPath
        before any read, so the read seam is called only for kept paths and
        for each -PlanPath plan. A file that fails to parse, whose root is not a
        JSON object, or that has neither issue nor issue-num is skipped.

    .PARAMETER DocsRoot
        The development-docs root passed to the list seam and the path filter.

    .PARAMETER PlanPath
        Tokens of the form <issue_num>=<path>, split at the first =.

    .PARAMETER ListFile
        Scriptblock taking -Root and returning the stage-timing paths under it.

    .PARAMETER ReadText
        Scriptblock taking -Path and returning the file text.

    .OUTPUTS
        System.String. The estimate as JSON text with ordinally sorted keys.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)][string] $DocsRoot,
        [AllowNull()][AllowEmptyCollection()][string[]] $PlanPath = @(),
        [Parameter(Mandatory = $true)][scriptblock] $ListFile,
        [Parameter(Mandatory = $true)][scriptblock] $ReadText
    )

    $planText = [ordered]@{}
    foreach ($token in @($PlanPath | Where-Object { -not [string]::IsNullOrEmpty($_) })) {
        $split = $token.IndexOf('=')
        if ($split -lt 1 -or $split -eq $token.Length - 1 -or $token.Substring(0, $split) -notmatch '^\d+$') { throw "-PlanPath token must be <issue_num>=<path>, got '$token'." }
        $planText[$token.Substring(0, $split)] = [string](& $ReadText -Path $token.Substring($split + 1))
    }

    $file = foreach ($path in @(Select-ParallelStageTimingPath -DocsRoot $DocsRoot -Path ([string[]]@(& $ListFile -Root $DocsRoot)))) {
        $content = $null
        try { $content = ConvertFrom-ParallelAdmissionJson -Text ([string](& $ReadText -Path $path)) } catch { continue }
        if ($content -isnot [System.Collections.IDictionary] -or $null -eq (Get-ParallelStageTimingIssue -Record $content)) { continue }
        @{ Name = $path; Content = $content }
    }

    return ConvertTo-ParallelAdmissionJson -Value (Get-ParallelDurationEstimate -StageTimingFile @($file) -PlanText $planText)
}

Export-ModuleMember -Function `
    Resolve-ParallelSchedulingMode, `
    Get-ParallelRecordedSchedulingMode, `
    Get-ParallelPlanTaskCount, `
    Get-ParallelStageMedian, `
    Get-ParallelDurationEstimate, `
    Select-ParallelStageTimingPath, `
    Invoke-ParallelSchedulingModeCommand, `
    Invoke-ParallelDurationEstimateCommand
