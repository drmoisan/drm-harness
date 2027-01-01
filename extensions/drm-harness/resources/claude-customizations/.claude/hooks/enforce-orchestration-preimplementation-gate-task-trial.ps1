<#
.SYNOPSIS
    Task trial allow leg of the Claude preimplementation gate (issue #1337).

.DESCRIPTION
    Dot-sourced by enforce-orchestration-preimplementation-gate.ps1. The gate calls
    Get-OrchestrationTaskTrialResult only where it would otherwise return its final
    PREIMPLEMENTATION_GATE_BLOCKED deny, directly after the parallel records leg, and appends the
    DenySuffix after the parallel records suffix. The leg lets an executor work in the worktree W of
    a parallel task trial, which holds no checkpoint. W is the worktree whose checkpoint the gate
    already tried to read.

    The leg declines with an empty DenySuffix, and lists no worktree, for a delegation, an injected
    checkpoint, and a branch of W without '-trial-'. A Write, an Edit, or a command is allowed when
    all of these hold:
      1. W holds no orchestrator-state checkpoint.
      2. Exactly one other live registered worktree holds an item checkpoint that passes
         Test-OrchestrationReady, has task_trials.parallel_tasks equal to JSON true, and lists W's
         branch in task_trials.trial_branches, an array of strings.
      3. W's branch starts with the 'branch' value of that checkpoint followed by '-trial-'.
      4. A file path lies in W. A command is one simple command in one of these forms, where <path>
         is absolute and lies in W:
           git -C <path> add|commit ...
           sh <W>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh <suite> ...
           poetry -C|--directory <path> run black|ruff|pyright ...
           npm --prefix <path> run <script> ..., with no npm option between <script> and '--'
         The last three may follow 'env -u VIRTUAL_ENV'.
         Plain-text rule: a command is read only when the shell and the word reader cannot split it
         differently. It has no control character (so no line break), backslash, backtick, or '$',
         in or out of quotes. Outside quotes it has only ASCII letters, digits, spaces, and the
         characters _ . / : = @ , + % -. Every quote is closed, and double quotes hold no '!'.
         Operand rule: no operand, quoted or not, has a '..' segment or an absolute path outside W,
         at its start or later in it. An unclear case is declined: write -o sub/x, not -osub/x. Only
         the value of -m, --message, -F, or --file of git commit before '--' is not an operand.

    When a live item checkpoint with a task_trials object lists W's branch, or when the branch has
    that item's prefix, a failed condition gives ' Task trial leg not applied: <CODE>: <detail>':
      TASK_TRIAL_CHECKPOINT_PRESENT     condition 1
      TASK_TRIAL_ITEM_NOT_ELIGIBLE      condition 2 or 3
      TASK_TRIAL_ITEM_AMBIGUOUS         more than one item qualifies
      TASK_TRIAL_COMMAND_NOT_ATTRIBUTED condition 4

.NOTES
    PowerShell 7+. Claude only; mirrored byte-identically under
    extensions/drm-harness/resources/claude-customizations/. The Codex gate has no equivalent leg.
    A policy-level control, not a security control: a process that can write the item checkpoint can
    enable it. Never throws. Call-time dependencies loaded by the gate:
    Get-OrchestrationGateBookkeepingWorktreeRoot (bookkeeping sibling);
    Get-OrchestrationCleanupListingRecord (cleanup sibling); Get-EpicScopeWorktreeHeadBranch
    (EpicScopeResolution.psm1); Get-WorktreeRunCheckpointPath and Get-WorktreeRunCheckpointText
    (WorktreeRunResolution.psm1); Get-HookTargetWorktreeRelativePath (HookTargetWorktree.psm1);
    ConvertTo-CommandLineToken (hook-command-scanner.ps1); and ConvertFrom-CheckpointJson,
    Test-OrchestrationReady, and $script:CheckpointPaths (the gate).
#>

$script:TaskTrialBranchInfix = '-trial-'
$script:TaskTrialLauncherPath = '.claude/skills/test-execution-policy/scripts/run-test-suite.sh'
# The plain-text rule for the whole command.
$script:TaskTrialPlainText = '^(?:[A-Za-z0-9 _./:=@,+%-]|''[^\p{Cc}\\`$'']*''|"[^\p{Cc}\\`$"!]*")*\z'
# Each place in an operand where a path outside W can start: a drive, a slash that continues no name,
# the first slash of a one-hyphen option without a separator before it, a tilde, and a parent segment.
$script:TaskTrialPathStart = '[A-Za-z]:/|(?<![\w.%+/-])/|(?<=^-(?!-)[^=,/]*)/|~|\.\.(?![\w.%+-])'

function Get-OrchestrationTaskTrialProperty {
    <#
    .SYNOPSIS
        Return the value of a checkpoint property with exactly this name, or $null. A list stays a list.
    .PARAMETER InputObject
        A parsed JSON value.
    .PARAMETER Name
        The property name, compared with case.
    .OUTPUTS
        System.Object
    #>
    [CmdletBinding()]
    [OutputType([object], [object[]])]
    param([AllowNull()][object] $InputObject, [Parameter(Mandatory)][string] $Name)

    if ($InputObject -isnot [System.Management.Automation.PSCustomObject]) { return $null }
    foreach ($property in $InputObject.PSObject.Properties) {
        if ($property.Name -ceq $Name) { return , $property.Value }
    }
    return $null
}

function Get-OrchestrationTaskTrialItem {
    <#
    .SYNOPSIS
        Return the item of one checkpoint text that recognizes a trial branch, or nothing.
    .DESCRIPTION
        Conditions 2 and 3 of the file header. Failure is '' when the item qualifies, and otherwise
        names the condition that failed. Invalid JSON is not an item.
    .PARAMETER Text
        The checkpoint text, or $null.
    .PARAMETER Branch
        The branch of the trial worktree.
    .PARAMETER Root
        The worktree root of the checkpoint, for the detail.
    .OUTPUTS
        System.Management.Automation.PSCustomObject with Failure.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([AllowNull()][AllowEmptyString()][string] $Text, [Parameter(Mandatory)][string] $Branch, [Parameter(Mandatory)][string] $Root)

    if ([string]::IsNullOrWhiteSpace($Text)) { return }
    try { $checkpoint = ConvertFrom-CheckpointJson -Json $Text } catch { return }
    $trials = Get-OrchestrationTaskTrialProperty -InputObject $checkpoint -Name 'task_trials'
    if ($trials -isnot [System.Management.Automation.PSCustomObject]) { return }

    $itemBranch = Get-OrchestrationTaskTrialProperty -InputObject $checkpoint -Name 'branch'
    $hasPrefix = $itemBranch -is [string] -and $itemBranch -and $Branch.StartsWith($itemBranch + $script:TaskTrialBranchInfix, [System.StringComparison]::Ordinal)
    $list = Get-OrchestrationTaskTrialProperty -InputObject $trials -Name 'trial_branches'
    $isListed = $list -is [array] -and $list -ccontains $Branch
    if (-not $hasPrefix -and -not $isListed) { return }

    $flag = Get-OrchestrationTaskTrialProperty -InputObject $trials -Name 'parallel_tasks'
    $failure = if (-not (Test-OrchestrationReady -Payload $checkpoint)) {
        'its checkpoint is not ready'
    } elseif ($flag -isnot [bool] -or -not $flag) {
        'its task_trials.parallel_tasks is not JSON true'
    } elseif ($list -isnot [array] -or @($list | Where-Object { $_ -isnot [string] }).Count -gt 0) {
        'its task_trials.trial_branches is not an array of strings'
    } elseif (-not $isListed) {
        "its task_trials.trial_branches does not list '$Branch'"
    } elseif (-not $hasPrefix) {
        "'$Branch' does not start with its branch value followed by $($script:TaskTrialBranchInfix)"
    } else { '' }
    return [pscustomobject]@{ Failure = $(if ($failure) { "the item at ${Root}: $failure" } else { '' }) }
}

function Test-OrchestrationTaskTrialPath {
    <#
    .SYNOPSIS
        Report whether a path lies in a worktree, which makes it absolute, and has no '..' segment.
    .PARAMETER Path
        The path.
    .PARAMETER Root
        The worktree root.
    .OUTPUTS
        System.Boolean
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowEmptyString()][string] $Path, [Parameter(Mandatory)][string] $Root)

    # The path reader trims white space, but the shell does not, so ' /x' is another path than '/x'.
    return ($Path.Trim().Length -eq $Path.Length -and @($Path -split '/') -cnotcontains '..' -and $null -ne (Get-HookTargetWorktreeRelativePath -Path $Path -WorktreeRoot $Root))
}

function Test-OrchestrationTaskTrialCommand {
    <#
    .SYNOPSIS
        Report whether a command is one simple command in an accepted form (condition 4).
    .PARAMETER Command
        The raw command text.
    .PARAMETER Root
        The trial worktree root.
    .OUTPUTS
        System.Boolean
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory)][string] $Command, [Parameter(Mandatory)][string] $Root)

    if ($Command -cnotmatch $script:TaskTrialPlainText) { return $false }
    # Words are compared with -cmatch, because -ceq ignores an invisible character such as U+200B.
    $words = [string[]]@(ConvertTo-CommandLineToken -Segment $Command)
    $hasEnv = $words.Count -gt 3 -and ($words[0..2] -join ' ') -cmatch '^env -u VIRTUAL_ENV\z'
    if ($hasEnv) { $words = [string[]]@($words | Select-Object -Skip 3) }
    if ($words.Count -lt 3) { return $false }

    # The index of the first word after the form, or 0 when the command has no accepted form.
    $rest = 0
    if ($words[0] -cmatch '^sh\z') {
        if ((Test-OrchestrationTaskTrialPath -Path $words[1] -Root $Root) -and [string]::Equals((Get-HookTargetWorktreeRelativePath -Path $words[1] -WorktreeRoot $Root), $script:TaskTrialLauncherPath) -and $words[2] -cmatch '^[a-z]') { $rest = 3 }
    } elseif ($words.Count -ge 4 -and (Test-OrchestrationTaskTrialPath -Path $words[2] -Root $Root)) {
        $form = "$($words[0]) $($words[1]) $($words[3])"
        if (-not $hasEnv -and $form -cmatch '^git -C (?:add|commit)\z') { $rest = 4 }
        if ($form -cmatch '^poetry (?:-C|--directory) run\z' -and $words.Count -ge 5 -and $words[4] -cmatch '^(?:black|ruff|pyright)\z') { $rest = 5 }
        if ($form -cmatch '^npm --prefix run\z' -and $words.Count -ge 5 -and $words[4] -cnotmatch '^-') { $rest = 5 }
    }
    if ($rest -eq 0) { return $false }

    $takesMessage = $words[0] -cmatch '^git\z' -and $words[3] -cmatch '^commit\z'
    $isNpm = $words[0] -cmatch '^npm\z'
    for ($index = $rest; $index -lt $words.Count; $index++) {
        $word = $words[$index]
        if ($word -cmatch '^--\z') { $takesMessage = $isNpm = $false }
        # A later -C, --prefix, --prefi, or -prefix would replace the working directory of npm.
        if ($isNpm -and $word -cmatch '^-') { return $false }
        if ($takesMessage -and $word -cmatch '^(?:-m|--message|-F|--file)\z') {
            $index++
            continue
        }
        foreach ($start in [regex]::Matches($word, $script:TaskTrialPathStart)) {
            if (-not (Test-OrchestrationTaskTrialPath -Path $word.Substring($start.Index) -Root $Root)) { return $false }
        }
    }
    return $true
}

function Get-OrchestrationTaskTrialResult {
    <#
    .SYNOPSIS
        Decide whether a call that the gate would deny is work in an active trial worktree.
    .DESCRIPTION
        Applies the conditions of the file header. Never throws: an error answers Allowed $false
        with an empty DenySuffix.
    .PARAMETER FilePath
        The Write or Edit file path; empty for a command or a delegation.
    .PARAMETER Command
        The command text; empty for a Write, an Edit, or a delegation.
    .PARAMETER CheckpointPath
        The Path of the gate's checkpoint read, or empty when the checkpoint text was injected.
    .OUTPUTS
        System.Management.Automation.PSCustomObject with Allowed and DenySuffix.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [AllowNull()][AllowEmptyString()][string] $FilePath,
        [AllowNull()][AllowEmptyString()][string] $Command,
        [AllowNull()][AllowEmptyString()][string] $CheckpointPath
    )

    $declined = [pscustomobject]@{ Allowed = $false; DenySuffix = '' }
    try {
        if ([string]::IsNullOrWhiteSpace($FilePath) -and [string]::IsNullOrWhiteSpace($Command)) { return $declined }
        $root = Get-OrchestrationGateBookkeepingWorktreeRoot -CheckpointPath $CheckpointPath -CheckpointSuffix ([string]@($script:CheckpointPaths)[0])
        if ($null -eq $root) { return $declined }
        $branch = [string](Get-EpicScopeWorktreeHeadBranch -WorktreeRoot $root)
        if (-not $branch.Contains($script:TaskTrialBranchInfix)) { return $declined }

        $items = @(foreach ($record in @(Get-OrchestrationCleanupListingRecord -SessionRoot (Get-Location).Path)) {
                if ($record.Prunable -or (Get-HookTargetWorktreeRelativePath -Path $record.Root -WorktreeRoot $root) -ceq '') { continue }
                Get-OrchestrationTaskTrialItem -Text (Get-WorktreeRunCheckpointText -Path (Get-WorktreeRunCheckpointPath -Kind item -WorktreeRoot $record.Root)) -Branch $branch -Root $record.Root
            })
        if ($items.Count -eq 0) { return $declined }

        $qualified = @($items | Where-Object { -not $_.Failure })
        $reason = if ($null -ne (Get-WorktreeRunCheckpointText -Path (Get-WorktreeRunCheckpointPath -Kind item -WorktreeRoot $root))) {
            'TASK_TRIAL_CHECKPOINT_PRESENT: the trial worktree holds its own checkpoint, so its readiness governs'
        } elseif ($qualified.Count -eq 0) {
            "TASK_TRIAL_ITEM_NOT_ELIGIBLE: $($items[0].Failure)"
        } elseif ($qualified.Count -gt 1) {
            "TASK_TRIAL_ITEM_AMBIGUOUS: $($qualified.Count) item checkpoints list '$branch'"
        } elseif (-not [string]::IsNullOrWhiteSpace($Command) -and -not (Test-OrchestrationTaskTrialCommand -Command $Command -Root $root)) {
            'TASK_TRIAL_COMMAND_NOT_ATTRIBUTED: issue one simple command for each call, with a literal absolute path in the trial worktree, as git -C <path> add|commit, sh <path>/run-test-suite.sh <suite>, poetry -C <path> run black|ruff|pyright, or npm --prefix <path> run <script>; for a message of several lines use git -C <path> commit -F <file>'
        } elseif (-not [string]::IsNullOrWhiteSpace($FilePath) -and @($FilePath -split '[\\/]') -ccontains '..') {
            'TASK_TRIAL_COMMAND_NOT_ATTRIBUTED: the file path has a parent segment; use the absolute path of the file'
        } else { '' }
        if ($reason) { return [pscustomobject]@{ Allowed = $false; DenySuffix = " Task trial leg not applied: $reason" } }
        return [pscustomobject]@{ Allowed = $true; DenySuffix = '' }
    } catch {
        Write-Debug "PREIMPL_TASK_TRIAL_LEG_ERROR: $($_.Exception.Message)"
        return $declined
    }
}
