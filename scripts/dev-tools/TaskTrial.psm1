<#
.SYNOPSIS
    Rules of the task trials (issue #1337): flags, supported runs, slices, independence, and routine tasks.

.DESCRIPTION
    Pure functions over parsed objects; no function reads a file. Each decision has allowed, code,
    and detail. A refusal means that the tasks run in sequence on the normal model. The command
    scripts/dev-tools/Invoke-TaskTrial.ps1 evaluates the flag first, then the run, then the rule.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# TaskTrialPlan.psm1 is loaded first, because it loads the blast-radius modules in a safe order.
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath 'TaskTrialPlan.psm1') -ErrorAction Stop
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath '../../.claude/lib/blast-radius/BlastRadiusConflict.psm1') -ErrorAction Stop
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath '../../.claude/lib/blast-radius/BlastRadiusConfig.psm1') -ErrorAction Stop
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath '../../.claude/lib/model-routing/ModelRouting.psm1') -ErrorAction Stop
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath '../harness-generation/HarnessGeneration.psm1') -ErrorAction Stop

$script:FileLimit = 3
$script:ResourceRoot = 'extensions/drm-harness/resources/'
$script:GenerationSource = 'scripts/harness-generation/sources/'
$script:ExcludedTags = @('[phase-gate]', '[expect-fail]')
$script:CustomizationRoots = @('.claude/', '.agents/', '.codex/', '.github/', $script:GenerationSource, $script:ResourceRoot)
$script:FablePolicies = @('disabled', 'available', 'preferred')
$script:ExecutorPhase = 'S5_atomic_execution'

function Get-TaskTrialDecision {
    <# .SYNOPSIS Returns one decision object; a blank code means accepted. #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter()][string] $Code = '', [Parameter()][string] $Detail = '')
    return [pscustomobject]@{ allowed = $Code -ceq ''; code = $(if ($Code) { $Code } else { $null }); detail = $Detail }
}

function Get-TaskTrialProperty {
    <#
    .SYNOPSIS
        Returns the property of a parsed JSON object whose name matches by case, or $null.
    #>
    [CmdletBinding()]
    [OutputType([System.Management.Automation.PSPropertyInfo])]
    param([Parameter()][AllowNull()][object] $InputObject, [Parameter(Mandatory = $true)][string] $Name)
    if ($InputObject -isnot [System.Management.Automation.PSCustomObject]) { return $null }
    return ($InputObject.PSObject.Properties | Where-Object { $_.Name -ceq $Name } | Select-Object -First 1)
}

function Get-TaskTrialValue {
    <#
    .SYNOPSIS
        Returns the value of a property of a parsed JSON object, or $null when it is absent. A list
        is unrolled.
    .PARAMETER InputObject
        The parsed JSON object, or any other value, which has no properties.
    .PARAMETER Name
        The exact property name.
    #>
    [CmdletBinding()]
    [OutputType([object], [object[]])]
    param([Parameter()][AllowNull()][object] $InputObject, [Parameter(Mandatory = $true)][string] $Name)
    $property = Get-TaskTrialProperty -InputObject $InputObject -Name $Name
    if ($null -eq $property) { return $null }
    return $property.Value
}

function Get-TaskTrialFlagDecision {
    <#
    .SYNOPSIS
        Decides whether a trial is on. Only the JSON boolean true turns it on.
    .PARAMETER Checkpoint
        The parsed item checkpoint.
    .PARAMETER Trial
        parallel, routine, or any. 'any' accepts when at least one flag is true.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][AllowNull()][object] $Checkpoint,
        [Parameter(Mandatory = $true)][ValidateSet('parallel', 'routine', 'any')][string] $Trial
    )
    $container = Get-TaskTrialProperty -InputObject $Checkpoint -Name 'task_trials'
    if ($null -eq $container) { return (Get-TaskTrialDecision 'TRIAL_OFF' 'The checkpoint has no task_trials key.') }
    if ($container.Value -isnot [System.Management.Automation.PSCustomObject]) { return (Get-TaskTrialDecision 'TRIAL_FLAG_INVALID' 'task_trials is not a JSON object.') }
    $names = switch ($Trial) { 'parallel' { 'parallel_tasks' } 'routine' { 'routine_model' } default { 'parallel_tasks', 'routine_model' } }
    $invalid = @()
    foreach ($name in $names) {
        $flag = Get-TaskTrialProperty -InputObject $container.Value -Name $name
        if ($null -eq $flag) { continue }
        if ($flag.Value -isnot [bool]) { $invalid += $name } elseif ($flag.Value) { return (Get-TaskTrialDecision) }
    }
    if ($invalid.Count -gt 0) { return (Get-TaskTrialDecision 'TRIAL_FLAG_INVALID' "task_trials.$($invalid[0]) is not a JSON boolean.") }
    return (Get-TaskTrialDecision 'TRIAL_OFF' "$(@($names) -join ' and ') not set to true.")
}

function Get-TaskTrialRunDecision {
    <#
    .SYNOPSIS
        Decides whether the checkpoint describes a standalone large run in S5 that executes the named plan.
    .PARAMETER Checkpoint
        The parsed item checkpoint.
    .PARAMETER Item
        The absolute path of the worktree that holds the checkpoint, with forward slashes.
    .PARAMETER PlanPath
        The absolute path of the plan, with forward slashes.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][AllowNull()][object] $Checkpoint,
        [Parameter(Mandatory = $true)][string] $Item,
        [Parameter(Mandatory = $true)][string] $PlanPath
    )
    $expected = [ordered]@{ route_id = 'large'; path_selected = 'large'; next_step = $script:ExecutorPhase }
    foreach ($name in $expected.Keys) {
        $value = Get-TaskTrialValue -InputObject $Checkpoint -Name $name
        if ($value -isnot [string] -or $value -cne $expected[$name]) { return (Get-TaskTrialDecision 'TRIAL_RUN_NOT_SUPPORTED' "$name is not '$($expected[$name])'.") }
    }
    foreach ($name in 'epic_mode', 'parallel_mode') {
        $property = Get-TaskTrialProperty -InputObject $Checkpoint -Name $name
        if ($null -ne $property -and ($property.Value -isnot [bool] -or $property.Value)) { return (Get-TaskTrialDecision 'TRIAL_RUN_NOT_SUPPORTED' "$name is not false.") }
    }
    foreach ($name in 'epic_context', 'parallel_slug') {
        if ($null -ne (Get-TaskTrialValue -InputObject $Checkpoint -Name $name)) { return (Get-TaskTrialDecision 'TRIAL_RUN_NOT_SUPPORTED' "$name is set.") }
    }
    $recorded = Get-TaskTrialValue -InputObject $Checkpoint -Name 'plan-path'
    $recorded = if ($recorded -is [string]) { ConvertTo-TaskTrialPath -Path $recorded } else { '' }
    $root = $Item.TrimEnd('/') + '/'
    if (-not $PlanPath.StartsWith($root, [System.StringComparison]::Ordinal) -or $PlanPath -cnotin @("$root$recorded", $recorded)) { return (Get-TaskTrialDecision 'TRIAL_RUN_NOT_SUPPORTED' 'The plan is not the plan-path of the checkpoint.') }
    return (Get-TaskTrialDecision)
}

function Get-TaskTrialSliceDecision {
    <#
    .SYNOPSIS
        Decides whether a list of task IDs can run as one normal slice.
    .PARAMETER Plan
        The result of ConvertFrom-TaskTrialPlan.
    .PARAMETER TaskId
        The task IDs, in plan order.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory = $true)][pscustomobject] $Plan, [Parameter(Mandatory = $true)][string[]] $TaskId)
    $tasks = @($Plan.Tasks)
    foreach ($id in $TaskId) {
        $task = $tasks | Where-Object { $_.TaskId -ceq $id }
        $problem = if ($null -eq $task) { 'is not in the plan' } elseif ($task.Checked) { 'is already checked' } elseif ($task.Phase -eq $Plan.FinalPhase) { 'is in the final phase, which runs from the master plan' }
        if ($problem) { return (Get-TaskTrialDecision 'TRIAL_TASK_NOT_ELIGIBLE' "Task $id $problem.") }
    }
    # The list is valid exactly when it is the start of the list of unchecked tasks.
    $open = @($tasks | Where-Object { -not $_.Checked } | ForEach-Object { $_.TaskId })
    for ($i = 0; $i -lt $TaskId.Count; $i++) {
        if ($i -ge $open.Count -or $TaskId[$i] -cne $open[$i]) { return (Get-TaskTrialDecision 'TRIAL_TASK_NOT_ELIGIBLE' "The list must hold consecutive unchecked tasks from $($open[0]), in plan order.") }
    }
    return (Get-TaskTrialDecision)
}

function Get-TaskTrialPositionProblem {
    <# .SYNOPSIS Returns why a task cannot take part in a trial by its state, phase, or tags, or $null. #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory = $true)][pscustomobject] $Plan, [Parameter(Mandatory = $true)][pscustomobject] $Task)
    if ($Task.Checked) { return 'is already checked' }
    if ($Task.Phase -eq 0 -or $Task.Phase -eq $Plan.FinalPhase) { return 'is in Phase 0 or the final phase' }
    foreach ($tag in $script:ExcludedTags) { if ($Task.Tags -ccontains $tag) { return "has the tag $tag" } }
    return $null
}

function Get-TaskTrialSharedOutput {
    <#
    .SYNOPSIS
        Describes the first path of a write set that is a generator source, a generated target, a
        pack manifest, or a shared surface. Returns $null when there is none.
    .PARAMETER WriteSet
        The paths of one task. A folder or a glob counts for every path that it can contain.
    .PARAMETER Matrix
        The parsed config/harness-parity-matrix.json.
    .PARAMETER BlastRadiusConfig
        The parsed config/blast-radius.json.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]] $WriteSet,
        [Parameter(Mandatory = $true)][object] $Matrix, [Parameter(Mandatory = $true)][object] $BlastRadiusConfig
    )
    $sources = [System.Collections.Generic.List[string]]::new()
    $targets = [System.Collections.Generic.List[string]]::new()
    $sources.Add($script:GenerationSource)
    foreach ($feature in @(Get-TaskTrialValue -InputObject $Matrix -Name 'features')) {
        $from = Get-TaskTrialValue -InputObject $feature -Name 'generated_from'
        if ($from -is [string]) { $sources.Add($from) }
        if ((Get-TaskTrialValue -InputObject $feature -Name 'disposition') -cne 'generated') { continue }
        foreach ($target in @(Get-TaskTrialValue -InputObject $feature -Name 'target_paths')) {
            $targets.Add($target)
            $copy = Get-HarnessBundlePath -Path $target
            if ($copy) { $targets.Add($copy) }
        }
    }
    $pair = @(Get-OverlappingPathPair -PathA $WriteSet -PathB $sources.ToArray())
    if ($pair.Count -gt 0) { return "$($pair[0]['EntryA']) is a generator source" }
    $pair = @(Get-OverlappingPathPair -PathA $WriteSet -PathB $targets.ToArray())
    if ($pair.Count -gt 0) { return "$($pair[0]['EntryA']) is a generated target" }
    foreach ($path in $WriteSet) {
        $prefix = $path.Split('*')[0]
        $holdsManifest = ($prefix -cne $path -or $path.EndsWith('/')) -and ($script:ResourceRoot.StartsWith($prefix, [System.StringComparison]::Ordinal) -or $prefix -cmatch "^$([regex]::Escape($script:ResourceRoot))[^/]*/?$")
        if ($holdsManifest -or $path -cmatch "^$([regex]::Escape($script:ResourceRoot))(?:.*/)?pack-manifests/") { return "$path is or holds a pack manifest" }
    }
    $surface = @(Resolve-BlastRadiusSharedSurface -ConcretePath $WriteSet -Config $BlastRadiusConfig)
    if ($surface.Count -gt 0) { return "$($surface[0]) is a shared surface" }
    $wide = [string[]]@($WriteSet | Where-Object { $_.Contains('*') -or $_.EndsWith('/') })
    $listed = [string[]]@(@(Get-ConfigStringList -Config $BlastRadiusConfig -Key 'shared_surfaces') + @(Get-ConfigStringList -Config $BlastRadiusConfig -Key 'shared_surface_globs'))
    $pair = @(Get-OverlappingPathPair -PathA $wide -PathB $listed)
    if ($pair.Count -gt 0) { return "$($pair[0]['EntryA']) contains the shared surface $($pair[0]['EntryB'])" }
    return $null
}

function Get-TaskTrialFileLimitProblem {
    <#
    .SYNOPSIS
        Returns why a write set exceeds the production-file limit of one kind, or $null.
    .DESCRIPTION
        The kinds and the test-file rule are those of the batch-budget hooks. A folder or a glob that
        can hold production code exceeds the limit, because its number of files is not declared.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]] $WriteSet)
    $production = @($WriteSet | Where-Object { $_ -notmatch '^(tests|docs|\.dev)/' -and $_ -notmatch '(^|/)tests/.*\.(ps1|py)$' -and $_ -notmatch '\.Tests\.ps1$' -and $_ -notmatch '(^|/)test_[^/]+\.py$' })
    $open = @($production | Where-Object { $_.EndsWith('/') -or ($_.Contains('*') -and ($_ -match '\.(ps1|psm1|psd1|py)$' -or $_ -match '\*$')) })
    if ($open.Count -gt 0) { return "$($open[0]) does not declare how many production files it writes" }
    foreach ($kind in @(@('PowerShell', '\.(ps1|psm1|psd1)$'), @('Python', '\.py$'))) {
        $count = @($production | Where-Object { $_ -match $kind[1] }).Count
        if ($count -gt $script:FileLimit) { return "$count $($kind[0]) production files, counting bundle copies, are above the limit of $($script:FileLimit)" }
    }
    return $null
}

function Get-TaskTrialParallelDecision {
    <#
    .SYNOPSIS
        Applies the independence rule of Trial A to two tasks.
    .DESCRIPTION
        Reports the first failure in the order input, eligibility, Context: block, shared file,
        dependency, shared output, and file limit. The result also has tasks: task_id, branch, and
        write_set of each accepted task, in plan order.
    .PARAMETER Plan
        The result of ConvertFrom-TaskTrialPlan.
    .PARAMETER TaskId
        The two task IDs, in any order.
    .PARAMETER Checkpoint
        The parsed item checkpoint, which must name the item branch.
    .PARAMETER Matrix
        The parsed config/harness-parity-matrix.json.
    .PARAMETER BlastRadiusConfig
        The parsed config/blast-radius.json.
    .PARAMETER FeatureFolder
        The repository-relative feature folder.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][pscustomobject] $Plan, [Parameter(Mandatory = $true)][string[]] $TaskId,
        [Parameter(Mandatory = $true)][AllowNull()][object] $Checkpoint, [Parameter(Mandatory = $true)][object] $Matrix,
        [Parameter(Mandatory = $true)][object] $BlastRadiusConfig, [Parameter(Mandatory = $true)][string] $FeatureFolder
    )
    $refuse = { param([string] $Code, [string] $Detail) Get-TaskTrialDecision $Code $Detail | Add-Member -NotePropertyName tasks -NotePropertyValue @() -PassThru }
    $branch = Get-TaskTrialValue -InputObject $Checkpoint -Name 'branch'
    if ($branch -isnot [string] -or $branch -cnotmatch '^[A-Za-z0-9][A-Za-z0-9._/-]*$') { return (& $refuse 'TRIAL_INPUT_INVALID' 'The checkpoint does not name the item branch.') }

    $all = @($Plan.Tasks)
    $index = @(for ($i = 0; $i -lt $all.Count; $i++) { if ($TaskId -ccontains $all[$i].TaskId) { $i } })
    if ($TaskId.Count -ne 2 -or $index.Count -ne 2) { return (& $refuse 'TRIAL_TASK_NOT_ELIGIBLE' 'The group must name exactly two different tasks of the plan.') }
    $pair = @($all[$index[0]], $all[$index[1]])
    foreach ($task in $pair) {
        $problem = if ($task.Tags.Count -eq 0 -or $task.Tags[0] -cne '[independent]') { 'does not carry [independent] directly after its ID' } else { Get-TaskTrialPositionProblem -Plan $Plan -Task $task }
        if ($problem) { return (& $refuse 'TRIAL_TASK_NOT_ELIGIBLE' "Task $($task.TaskId) $problem.") }
    }
    if ($index[1] -ne $index[0] + 1 -or $pair[0].Phase -ne $pair[1].Phase) { return (& $refuse 'TRIAL_TASK_NOT_ELIGIBLE' 'The tasks are not adjacent in one phase.') }
    $earlier = @(for ($i = 0; $i -lt $index[0]; $i++) { if (-not $all[$i].Checked) { $all[$i].TaskId } })
    if ($earlier.Count -gt 0) { return (& $refuse 'TRIAL_TASK_NOT_ELIGIBLE' "The earlier task $($earlier[0]) is not checked.") }
    foreach ($task in $pair) {
        if ($task.Context.State -cne 'ok') { return (& $refuse 'TRIAL_INPUT_INVALID' "The Context: block of task $($task.TaskId) is $($task.Context.State).") }
    }

    $root = [string[]]@(Get-ConfigRootSurface -Config $BlastRadiusConfig)
    $sets = @($pair | ForEach-Object { Get-TaskTrialWriteSet -Task $_ -FeatureFolder $FeatureFolder -RootSurface $root })
    $shared = @(Get-OverlappingPathPair -PathA ([string[]]@($sets[0].WriteSet)) -PathB ([string[]]@($sets[1].WriteSet)))
    if ($shared.Count -gt 0) { return (& $refuse 'TRIAL_SHARED_FILE' "$($pair[0].TaskId) writes $($shared[0]['EntryA']) and $($pair[1].TaskId) writes $($shared[0]['EntryB']).") }
    foreach ($side in 0, 1) {
        $read = @(Get-OverlappingPathPair -PathA ([string[]]@($sets[$side].ReadSet)) -PathB ([string[]]@($sets[1 - $side].WriteSet)))
        if ($read.Count -gt 0) { return (& $refuse 'TRIAL_DEPENDENCY' "$($pair[$side].TaskId) reads $($read[0]['EntryA']), which $($pair[1 - $side].TaskId) writes.") }
    }
    foreach ($side in 0, 1) {
        $problem = Get-TaskTrialSharedOutput -WriteSet ([string[]]@($sets[$side].WriteSet)) -Matrix $Matrix -BlastRadiusConfig $BlastRadiusConfig
        if ($problem) { return (& $refuse 'TRIAL_SHARED_OUTPUT' "$($pair[$side].TaskId): $problem.") }
    }
    foreach ($side in 0, 1) {
        $problem = Get-TaskTrialFileLimitProblem -WriteSet ([string[]]@($sets[$side].WriteSet))
        if ($problem) { return (& $refuse 'TRIAL_FILE_LIMIT' "$($pair[$side].TaskId): $problem.") }
    }
    $accepted = @(foreach ($side in 0, 1) { [pscustomobject]@{ task_id = $pair[$side].TaskId; branch = Get-TaskTrialBranchName -ItemBranch $branch -TaskId $pair[$side].TaskId; write_set = @($sets[$side].WriteSet) } })
    return (Get-TaskTrialDecision | Add-Member -NotePropertyName tasks -NotePropertyValue $accepted -PassThru)
}

function Get-TaskTrialReceipt {
    <#
    .SYNOPSIS
        Returns the last routing receipt of the normal S5 atomic-executor delegation, or $null.
    .PARAMETER Checkpoint
        The parsed item checkpoint.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory = $true)][AllowNull()][object] $Checkpoint)
    return (@(Get-TaskTrialValue -InputObject $Checkpoint -Name 'model_routing_receipts') | Where-Object {
            (Get-TaskTrialValue -InputObject $_ -Name 'agent') -ceq 'atomic-executor' -and (Get-TaskTrialValue -InputObject $_ -Name 'phase') -ceq $script:ExecutorPhase
        } | Select-Object -Last 1)
}

function Get-TaskTrialRoutineType {
    <#
    .SYNOPSIS
        Returns 'documentation' or 'bundle-copy' when every core path of a task has that type, or $null.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]] $CoreSet, [Parameter(Mandatory = $true)][AllowEmptyCollection()][string[]] $Source)
    if ($CoreSet.Count -eq 0) { return $null }
    $copies = @($Source | ForEach-Object { Get-HarnessBundlePath -Path $_ })
    if (@($CoreSet | Where-Object { $copies -cnotcontains $_ }).Count -eq 0) { return 'bundle-copy' }
    $other = @($CoreSet | Where-Object {
            $path = $_
            $path -cnotmatch '\.md$' -or @($script:CustomizationRoots | Where-Object { $path.StartsWith($_, [System.StringComparison]::Ordinal) }).Count -gt 0
        })
    if ($other.Count -eq 0) { return 'documentation' }
    return $null
}

function Get-TaskTrialRoutineDecision {
    <#
    .SYNOPSIS
        Applies the routine rule of Trial B to one task.
    .DESCRIPTION
        Reports the first failure in the order input and conditions 1 to 6 of the spec. The result
        also has tasks: one entry with task_id, branch (only for a task of an accepted Trial A
        group), write_set, model, and band. The signal names, the floor flags, and the tier order
        come from the routing catalog.
    .PARAMETER Plan
        The result of ConvertFrom-TaskTrialPlan.
    .PARAMETER TaskId
        One task ID.
    .PARAMETER Checkpoint
        The parsed item checkpoint with task_trials and model_routing_receipts.
    .PARAMETER Routing
        The parsed config/orchestration-routing.json.
    .PARAMETER Matrix
        The parsed config/harness-parity-matrix.json.
    .PARAMETER BlastRadiusConfig
        The parsed config/blast-radius.json.
    .PARAMETER FeatureFolder
        The repository-relative feature folder.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)][pscustomobject] $Plan, [Parameter(Mandatory = $true)][string[]] $TaskId,
        [Parameter(Mandatory = $true)][AllowNull()][object] $Checkpoint, [Parameter(Mandatory = $true)][object] $Routing,
        [Parameter(Mandatory = $true)][object] $Matrix, [Parameter(Mandatory = $true)][object] $BlastRadiusConfig,
        [Parameter(Mandatory = $true)][string] $FeatureFolder
    )
    $refuse = { param([string] $Code, [string] $Detail) Get-TaskTrialDecision $Code $Detail | Add-Member -NotePropertyName tasks -NotePropertyValue @() -PassThru }
    $policy = Get-TaskTrialValue -InputObject $Routing -Name 'model_policy'
    $tiers = [string[]]@(Get-TaskTrialValue -InputObject $policy -Name 'tier_order')
    $catalog = @(Get-TaskTrialValue -InputObject (Get-TaskTrialValue -InputObject $policy -Name 'complexity') -Name 'signals' | Where-Object { $_ })
    if ($catalog.Count -eq 0) { return (& $refuse 'TRIAL_INPUT_INVALID' 'The routing catalog has no complexity signals.') }
    $receipt = Get-TaskTrialReceipt -Checkpoint $Checkpoint
    $normalModel = Get-TaskTrialValue -InputObject $receipt -Name 'model'
    $fablePolicy = Get-TaskTrialValue -InputObject $receipt -Name 'fable_policy'
    if ($tiers -cnotcontains $normalModel -or $script:FablePolicies -cnotcontains $fablePolicy) { return (& $refuse 'TRIAL_INPUT_INVALID' 'The checkpoint has no valid S5 atomic-executor routing receipt.') }

    $all = @($Plan.Tasks)
    $task = @($all | Where-Object { $TaskId -ccontains $_.TaskId })
    if ($TaskId.Count -ne 1 -or $task.Count -ne 1) { return (& $refuse 'TRIAL_TASK_NOT_ELIGIBLE' 'The trial takes exactly one task of the plan.') }
    $task = $task[0]
    if ($task.Context.State -ceq 'malformed') { return (& $refuse 'TRIAL_INPUT_INVALID' "The Context: block of task $($task.TaskId) is malformed.") }
    $problem = Get-TaskTrialPositionProblem -Plan $Plan -Task $task
    if ($problem) { return (& $refuse 'TRIAL_TASK_NOT_ELIGIBLE' "Task $($task.TaskId) $problem.") }

    $trials = Get-TaskTrialValue -InputObject $Checkpoint -Name 'task_trials'
    $listed = @(Get-TaskTrialValue -InputObject $trials -Name 'trial_branches')
    $itemBranch = Get-TaskTrialValue -InputObject $Checkpoint -Name 'branch'
    $branchOf = { param([string] $Id) if ($itemBranch -is [string] -and $itemBranch) { $name = Get-TaskTrialBranchName -ItemBranch $itemBranch -TaskId $Id; if ($listed -ccontains $name) { $name } } }
    $ownBranch = & $branchOf $task.TaskId
    foreach ($earlier in $all) {
        if ($earlier.TaskId -ceq $task.TaskId) { break }
        if (-not $earlier.Checked -and -not ($ownBranch -and (& $branchOf $earlier.TaskId))) { return (& $refuse 'TRIAL_TASK_NOT_ELIGIBLE' "The earlier task $($earlier.TaskId) is not checked and is not in the same accepted group.") }
    }

    $signals = Get-TaskTrialValue -InputObject (Get-TaskTrialValue -InputObject $trials -Name 'task_signals') -Name $task.TaskId
    $names = @($catalog | ForEach-Object { Get-TaskTrialValue -InputObject $_ -Name 'name' })
    $recorded = @(if ($signals -is [System.Management.Automation.PSCustomObject]) { $signals.PSObject.Properties })
    $wrong = @($names | Where-Object { @($recorded | ForEach-Object { $_.Name }) -cnotcontains $_ }) + @($recorded | Where-Object { $names -cnotcontains $_.Name -or $_.Value -isnot [bool] } | ForEach-Object { $_.Name })
    if ($wrong.Count -gt 0) { return (& $refuse 'TRIAL_SIGNALS_INVALID' "task_signals of $($task.TaskId) must record one boolean for each catalog signal; wrong: $($wrong -join ', ').") }
    $present = [string[]]@($recorded | Where-Object { $_.Value } | ForEach-Object { $_.Name })
    $floor = @($catalog | Where-Object { (Get-TaskTrialValue -InputObject $_ -Name 'floor') -is [bool] -and $_.floor -and $present -ccontains $_.name })
    if ($floor.Count -gt 0) { return (& $refuse 'TRIAL_FLOOR_SIGNAL' "The floor signal $($floor[0].name) applies to task $($task.TaskId).") }

    $set = Get-TaskTrialWriteSet -Task $task -FeatureFolder $FeatureFolder -RootSurface ([string[]]@(Get-ConfigRootSurface -Config $BlastRadiusConfig))
    if ($null -eq (Get-TaskTrialRoutineType -CoreSet ([string[]]@($set.CoreSet)) -Source ([string[]]@($set.ReadSet)))) { return (& $refuse 'TRIAL_NOT_ROUTINE' "Task $($task.TaskId) does not write only documentation or only bundle copies of its Match paths.") }
    $problem = Get-TaskTrialSharedOutput -WriteSet ([string[]]@($set.WriteSet)) -Matrix $Matrix -BlastRadiusConfig $BlastRadiusConfig
    if ($problem) { return (& $refuse 'TRIAL_SHARED_OUTPUT' "$($task.TaskId): $problem.") }

    $band = Get-ComplexityFloor -SignalsPresent $present
    $model = (Resolve-DelegationModel -Agent 'atomic-executor' -Band $band -FablePolicy $fablePolicy).model
    $rank = [array]::IndexOf($tiers, $model)
    if ($rank -lt 0 -or $rank -ge [array]::IndexOf($tiers, $normalModel)) { return (& $refuse 'TRIAL_NOT_ROUTINE' "The model $model is not faster than the normal model $normalModel.") }
    $entry = [pscustomobject]@{ task_id = $task.TaskId; branch = $ownBranch; write_set = @($set.WriteSet); model = $model; band = $band }
    return (Get-TaskTrialDecision | Add-Member -NotePropertyName tasks -NotePropertyValue @($entry) -PassThru)
}

Export-ModuleMember -Function Get-TaskTrialFlagDecision, Get-TaskTrialRunDecision, Get-TaskTrialSliceDecision, Get-TaskTrialParallelDecision, Get-TaskTrialRoutineDecision, Get-TaskTrialReceipt, Get-TaskTrialValue
