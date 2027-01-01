<#
.SYNOPSIS
    Planning fan-in route of the direct-merge leg of the epic merge gate (issue #1331).

.DESCRIPTION
    Dot-sourced by both epic merge gates directly after the direct-merge leg; this file is
    byte-identical in the Claude and Codex hook folders. During epic planning no epic-orchestrator
    checkpoint exists, so the leg denied the epic planner's own merge of a prepared child branch into
    the integration branch. Get-EpicMergeGateDirectPlannerDetail admits exactly that merge. The leg
    calls it at one point: no epic checkpoint resolves, the command holds a git merge or git pull, and
    the target branch matches the integration branch pattern. It returns $null to admit, and otherwise
    the unchanged stage T detail or one stage K detail.

    Order of evaluation; the first failure decides: 1 reader supplied (T), 2 a source that is not
    allowlisted (T), 3 exactly one live entry has the target root and the target branch, and every epic
    checkpoint is a JSON object that names another branch in plain text (T), 4 planner texts are JSON
    objects whose branch is plain text, blank, null, or missing (K1), 5 a planner checkpoint names the
    branch (T), 6 no second one names it, also not as a near match (K1), 7 next_step (K2), 8 command
    shape and operand (K3), 9 the target branch is checked out in the target root (K4), 10 no merge in
    progress (K4), 11 pushed head of the one planner_worktrees entry for its branch, which is prepared
    (K5), 12 the one features entry for its folder, prepared, cleared, and not recorded for another
    branch (K6), 13 its head_sha (K6), 14 one merge base, compared without trimming (K7), and
    15 changed paths (K8).

    Checked-out branch: the leg takes the target branch from git's worktree list. In a damaged, oddly
    named, or relinked folder, git -C can use another worktree than the listed one. Order 9 therefore
    asks git, in the folder in which it will merge, which branch HEAD names. Every later git call runs
    in the same folder.

    Shape check: in addition to the leg's stage S, the raw command text must match one anchored
    grammar, so that POSIX shells and PowerShell pass git the same words. Exactly one -C is required,
    and its value is absolute: without it, git uses the working directory of the shell, which the gate
    does not know. A bare word holds ASCII letters, digits, and a few plain characters, and does not
    start with a dash, an at sign, or an equals sign. A quoted word is not empty and holds no control
    character, backslash, double quote, typographic quote, or replacement character; a double-quoted
    word also holds no expansion character. A quoted --% is refused, because PowerShell drops it. A -C
    path with a .. segment is refused, because git resolves it through symbolic links and the gate
    does not.

    Ambiguous state denies. Get-EpicMergeGateDirectPlannerProperty compares property names by code
    unit. integration_branch and next_step must be plain text: trimmed, not blank, printable ASCII. A
    branch must not hold a character that git refuses, and next_step must not start with a terminal
    value in any case or with other separators. A near match is equal when case, invisible characters, and the slash form are ignored. It counts only
    as a further entry, so it can only add a denial. A malformed element beside a valid one denies.
    ConvertFrom-Json keeps the last value of a repeated name, so each text must also pass the strict
    parser System.Text.Json, and no object in it may repeat a name.

    Comparison rule: recorded strings, refs, and paths are compared by code unit. The -ceq and
    -ccontains operators compare by culture and ignore invisible characters, so they are used only on
    values that this file builds itself. The leg selects the target worktree with such an operator and
    normalizes backslashes, so order 3 compares the target root and branch again and refuses two entries
    with the same normalized root.

    Seams: the checkpoint texts arrive through scriptblocks, and every git call goes through
    Invoke-DocsOnlyGitExe: one symbolic-ref and one rev-parse for K4, one for-each-ref for K5, one
    merge-base for K7, and one diff-tree for K8. With the leg's worktree listing, an admitted merge
    uses six git calls. The route makes no gh call and never fetches. Recorded branch names are
    compared with git output and never become git arguments. An error, including a reader error that
    is not terminating, reaches the leg's catch and denies.

    Residual risks:
    1. This is a policy-level control, not a security control: the planner writes its own record, and
       any writer in the session can author one.
    2. The leg does not fetch, so a remote-tracking ref can be stale; head_sha still pins the commit.
    3. HEAD, the refs, or the checkpoint can change between the hook and the merge.
    4. K8 examines the net change: a commit that adds a file and a later commit that removes it are
       not listed, although the merged tree is unaffected.
    5. branch.<name>.mergeOptions and directory-rename settings can alter the real merge.

    Call-time dependencies loaded by the gate: the direct-merge leg, Invoke-DocsOnlyGitExe, the
    object-id function of the child CI helper, and the development-docs root module.
#>

function Get-EpicMergeGateDirectPlannerProperty {
    <#
    .SYNOPSIS
        Read a property of a parsed JSON object by its exact name, or $null when it is absent (pure).
    .DESCRIPTION
        Names are compared by code unit. An array value is returned as one array.
    #>
    [CmdletBinding()]
    [OutputType([object], [object[]])]
    param([AllowNull()] $InputObject, [Parameter(Mandatory)][string] $Name)

    if ($InputObject -isnot [System.Management.Automation.PSCustomObject]) { return $null }
    foreach ($property in $InputObject.PSObject.Properties) {
        if ([string]::Equals($property.Name, $Name, [System.StringComparison]::Ordinal)) { return , $property.Value }
    }
    return $null
}

function Test-EpicMergeGateDirectPlannerUniqueName {
    <#
    .SYNOPSIS
        True when a text is strict JSON in which no object repeats a property name (pure).
    .DESCRIPTION
        Names are compared by code unit, with escapes decoded. Any parse or decode error gives false.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory)][string] $Text)

    $document = $null
    try {
        $document = [System.Text.Json.JsonDocument]::Parse($Text)
        $pending = [System.Collections.Generic.Stack[System.Text.Json.JsonElement]]::new()
        $pending.Push($document.RootElement)
        while ($pending.Count -gt 0) {
            $element = $pending.Pop()
            if ($element.ValueKind -eq [System.Text.Json.JsonValueKind]::Array) { foreach ($item in $element.EnumerateArray()) { $pending.Push($item) } }
            if ($element.ValueKind -ne [System.Text.Json.JsonValueKind]::Object) { continue }
            $names = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
            foreach ($property in $element.EnumerateObject()) {
                if (-not $names.Add($property.Name)) { return $false }
                $pending.Push($property.Value)
            }
        }
        return $true
    }
    catch {
        # Text that the strict parser refuses is not a checkpoint; the caller denies.
        return $false
    }
    finally { if ($null -ne $document) { $document.Dispose() } }
}

function ConvertFrom-EpicMergeGateDirectPlannerJson {
    <#
    .SYNOPSIS
        Parse checkpoint text into a JSON object without array enumeration, or $null (pure).
    .DESCRIPTION
        An array root, including one that holds a single object, a scalar, null, blank text, text that
        is not strict JSON, and text with a repeated property name are not objects.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([AllowNull()] $Text)

    if ($Text -isnot [string] -or [string]::IsNullOrWhiteSpace($Text) -or -not (Test-EpicMergeGateDirectPlannerUniqueName -Text $Text)) { return $null }
    try {
        $value = ConvertFrom-Json -InputObject $Text -NoEnumerate -ErrorAction Stop
    }
    catch {
        # Text that is not JSON is not a checkpoint; the caller denies on $null.
        return $null
    }
    if ($value -isnot [System.Management.Automation.PSCustomObject]) { return $null }
    return $value
}

function Test-EpicMergeGateDirectPlannerText {
    <#
    .SYNOPSIS
        True when a recorded value is a string equal to the expected text by code unit (pure).
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] $Value, [Parameter(Mandatory)][AllowEmptyString()][string] $Expected)

    return ($Value -is [string] -and [string]::Equals($Value, $Expected, [System.StringComparison]::Ordinal))
}

function Test-EpicMergeGateDirectPlannerPlainText {
    <#
    .SYNOPSIS
        True when a value is a trimmed, non-blank string of the characters U+0020 to U+007E (pure).
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] $Value)

    return ($Value -is [string] -and [regex]::IsMatch($Value, '\A[\u0021-\u007E](?:[\u0020-\u007E]*[\u0021-\u007E])?\z'))
}

function Test-EpicMergeGateDirectPlannerReadableName {
    <#
    .SYNOPSIS
        True when a value is a trimmed, non-blank string without the replacement character (pure).
    .PARAMETER Ref
        Also refuse the characters that no git branch name can hold.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] $Value, [switch] $Ref)

    if ($Value -isnot [string] -or [string]::IsNullOrWhiteSpace($Value)) { return $false }
    if ($Ref -and $Value.IndexOfAny([char[]]' ~^:?*[') -ge 0) { return $false }
    return ([string]::Equals($Value, $Value.Trim(), [System.StringComparison]::Ordinal) -and $Value.IndexOf([char]0xFFFD) -lt 0)
}

function Test-EpicMergeGateDirectPlannerNearMatch {
    <#
    .SYNOPSIS
        True when a recorded value could be meant as the expected name (pure).
    .DESCRIPTION
        Ignores case, invisible characters, and the slash form. The result is used only to deny.
    .PARAMETER Part
        End compares the end of the value, Leaf its last segment, and Branch the whole value with or
        without a ref prefix.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] $Value, [Parameter(Mandatory)][string] $Expected, [Parameter(Mandatory)][ValidateSet('End', 'Leaf', 'Branch')][string] $Part)

    if ($Value -isnot [string]) { return $false }
    $rule = [System.StringComparison]::InvariantCultureIgnoreCase
    $text = [string](ConvertTo-EpicMergeGateDirectPath -Path $Value)
    if ($Part -eq 'End') { return $text.EndsWith($Expected, $rule) }
    if ($Part -eq 'Leaf') { return [string]::Equals($text.Substring($text.LastIndexOf('/') + 1).Trim(), $Expected, $rule) }
    foreach ($prefix in @('', 'refs/heads/', 'refs/remotes/origin/', 'origin/')) { if ([string]::Equals($text, "$prefix$Expected", $rule)) { return $true } }
    return $false
}

function Get-EpicMergeGateDirectPlannerOperand {
    <#
    .SYNOPSIS
        Order 8: return the object id of a canonical planning fan-in merge, or $null (pure).
    .DESCRIPTION
        The leg's stage S must accept the command, the raw text must match the anchored grammar of the
        file header with one absolute -C path that holds no .. segment, and the operand must be a full
        lowercase object id that both readings agree on.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)][AllowEmptyString()][string] $CommandText, [Parameter(Mandatory)][pscustomobject[]] $MergeLike)

    if ($MergeLike.Count -ne 1 -or $MergeLike[0].Sub -cne 'merge') { return $null }
    $operand = Get-EpicMergeGateDirectShapeOperand -CommandText $CommandText -Match $MergeLike[0].Match
    if (-not (Test-EpicMergeGateChildCiObjectId -Value $operand)) { return $null }

    $refused = '"\\\p{Cc}\u2018-\u201E\uFFFD'
    $word = "(?:[A-Za-z0-9_./][A-Za-z0-9_./:@%+=-]*|'(?!--%')[^'$refused]+'|`"(?!--%`")[^`$``!$refused]+`")"
    $absolute = '(?=[''"]?(?:/(?!/)|[A-Za-z]:/))'
    $option = "(?:[ \t]+(?:--no-ff|--no-edit|(?:-m|--message|-F|--file)[ \t]+$word))*"
    $shape = [regex]::Match($CommandText, "\A[ \t]*git[ \t]+-C[ \t]+$absolute(?<path>$word)[ \t]+merge$option[ \t]+(?<operand>[0-9a-f]+)$option[ \t\n]*\z", [System.Text.RegularExpressions.RegexOptions]::CultureInvariant)
    if (-not $shape.Success -or -not (Test-EpicMergeGateDirectPlannerText -Value $shape.Groups['operand'].Value -Expected $operand)) { return $null }
    if ([Array]::IndexOf($shape.Groups['path'].Value.Trim('''', '"').Split([char[]]@('/', [char]92)), '..') -ge 0) { return $null }
    return $operand
}

function Test-EpicMergeGateDirectPlannerFeatureFolder {
    <#
    .SYNOPSIS
        True when a value is one plain folder directly below an active development-docs root (pure).
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] $Value)

    if ($Value -isnot [string]) { return $false }
    foreach ($prefix in @(Get-DevelopmentDocsKnownRootPrefix -Area active)) {
        if ($Value.StartsWith($prefix, [System.StringComparison]::Ordinal) -and $Value.Substring($prefix.Length) -cmatch '\A[A-Za-z0-9][A-Za-z0-9._-]*\z') { return $true }
    }
    return $false
}

function ConvertFrom-EpicMergeGateDirectPlannerDiff {
    <#
    .SYNOPSIS
        Parse git diff-tree --raw -z output into entries (pure).
    .DESCRIPTION
        Each record is a header and a path, both terminated by NUL. A header that is not a file,
        symlink, or submodule record with status A, M, D, or T, a missing path, and a missing
        terminator make the whole list unreadable.
    .PARAMETER Text
        The diff-tree output.
    .OUTPUTS
        System.Collections.Specialized.OrderedDictionary with Readable and Entries (Path, Special).
    #>
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param([AllowNull()][AllowEmptyString()][string] $Text)

    $unreadable = [ordered]@{ Readable = $false; Entries = [pscustomobject[]]@() }
    if ([string]::IsNullOrEmpty($Text)) { return [ordered]@{ Readable = $true; Entries = [pscustomobject[]]@() } }
    $fields = $Text.Split([char]0)
    if ($fields.Count % 2 -ne 1 -or $fields[$fields.Count - 1].Length -ne 0) { return $unreadable }
    $entries = [System.Collections.Generic.List[pscustomobject]]::new()
    for ($index = 0; $index -lt $fields.Count - 1; $index += 2) {
        $mode = '(?:000000|100[0-7]{3}|120000|160000)'
        $header = [regex]::Match($fields[$index], "\A:(?<old>$mode) (?<new>$mode) [0-9a-f]{40,64} [0-9a-f]{40,64} [AMDT]\z")
        if (-not $header.Success -or $fields[$index + 1].Length -eq 0) { return $unreadable }
        $special = @('120000', '160000') -ccontains $header.Groups['old'].Value -or @('120000', '160000') -ccontains $header.Groups['new'].Value
        $entries.Add([pscustomobject]@{ Path = $fields[$index + 1]; Special = $special })
    }
    return [ordered]@{ Readable = $true; Entries = [pscustomobject[]]$entries.ToArray() }
}

function Get-EpicMergeGateDirectPlannerPathReason {
    <#
    .SYNOPSIS
        Order 15: return the path or reason that leaves the fan-in scope, or $null (pure).
    .PARAMETER Diff
        The git result of the diff-tree call, or $null.
    .PARAMETER FeatureFolder
        The validated feature folder of the matched planner_worktrees entry.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] $Diff, [Parameter(Mandatory)][string] $FeatureFolder)

    if ($null -eq $Diff -or $Diff.ExitCode -ne 0) { return 'an unreadable change list' }
    $changes = ConvertFrom-EpicMergeGateDirectPlannerDiff -Text ([string]$Diff.Output)
    if (-not $changes.Readable) { return 'an unreadable change list' }
    if ($changes.Entries.Count -eq 0) { return 'an empty change list' }
    $prefixes = @("$FeatureFolder/") + @(Get-DevelopmentDocsKnownRootPrefix -Area potential) + @('.claude/agent-memory/')
    foreach ($entry in $changes.Entries) {
        if ($entry.Special) { return "$($entry.Path) (symlink or submodule)" }
        $below = @($prefixes | Where-Object { $entry.Path.StartsWith($_, [System.StringComparison]::Ordinal) }).Count -gt 0
        $segments = $entry.Path.Split('/')
        if (-not $below -or [Array]::IndexOf($segments, '') -ge 0 -or [Array]::IndexOf($segments, '.') -ge 0 -or [Array]::IndexOf($segments, '..') -ge 0) { return $entry.Path }
    }
    return $null
}

function Get-EpicMergeGateDirectPlannerWorktree {
    <#
    .SYNOPSIS
        Order 11: return the one prepared planner_worktrees entry whose pushed head is the operand, or $null (pure).
    .DESCRIPTION
        Each element needs a readable branch. No second element, of any status, may record the match.
    .PARAMETER Checkpoint
        The planner checkpoint.
    .PARAMETER RefResult
        The git result of the for-each-ref call, or $null.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)][pscustomobject] $Checkpoint, [AllowNull()] $RefResult)

    if ($null -eq $RefResult -or $RefResult.ExitCode -ne 0) { return $null }
    $refs = [string[]]@(([string]$RefResult.Output).Split("`n") | ForEach-Object { $_.TrimEnd("`r") } | Where-Object { $_.Length -gt 0 })
    $worktrees = Get-EpicMergeGateDirectPlannerProperty -InputObject $Checkpoint -Name 'planner_worktrees'
    if ($worktrees -isnot [System.Array]) { return $null }
    foreach ($worktree in $worktrees) { if (-not (Test-EpicMergeGateDirectPlannerReadableName -Ref -Value (Get-EpicMergeGateDirectPlannerProperty -InputObject $worktree -Name 'branch'))) { return $null } }
    $found = @(foreach ($worktree in $worktrees) {
            $branch = Get-EpicMergeGateDirectPlannerProperty -InputObject $worktree -Name 'branch'
            $purpose = Get-EpicMergeGateDirectPlannerProperty -InputObject $worktree -Name 'purpose'
            $status = Get-EpicMergeGateDirectPlannerProperty -InputObject $worktree -Name 'preparation_status'
            if ([Array]::IndexOf($refs, "refs/remotes/origin/$branch") -ge 0 -and
                (Test-EpicMergeGateDirectPlannerText -Value $purpose -Expected 'preparation') -and (Test-EpicMergeGateDirectPlannerText -Value $status -Expected 'prepared')) { $worktree }
        })
    if ($found.Count -ne 1) { return $null }
    $matched = [string](Get-EpicMergeGateDirectPlannerProperty -InputObject $found[0] -Name 'branch')
    $near = @($worktrees | Where-Object { Test-EpicMergeGateDirectPlannerNearMatch -Value (Get-EpicMergeGateDirectPlannerProperty -InputObject $_ -Name 'branch') -Expected $matched -Part Branch })
    if ($near.Count -ne 1) { return $null }
    return $found[0]
}

function Get-EpicMergeGateDirectPlannerFeatureReason {
    <#
    .SYNOPSIS
        Orders 12 and 13: return the K6 detail of the matched entry's feature, or $null when it passes (pure).
    .DESCRIPTION
        Each element needs an absent, blank, or readable folder. Exactly one may record the feature
        folder, a near match included, and no other one may record the branch.
    .PARAMETER Checkpoint
        The planner checkpoint.
    .PARAMETER Worktree
        The matched planner_worktrees entry.
    .PARAMETER Operand
        The merge operand.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)][pscustomobject] $Checkpoint, [Parameter(Mandatory)][pscustomobject] $Worktree, [Parameter(Mandatory)][string] $Operand)

    $branch = [string](Get-EpicMergeGateDirectPlannerProperty -InputObject $Worktree -Name 'branch')
    $folder = Get-EpicMergeGateDirectPlannerProperty -InputObject $Worktree -Name 'feature_folder'
    $unprepared = "stage K6 (feature): the features[] entry of $branch is not prepared with PREFLIGHT: ALL CLEAR."
    $features = Get-EpicMergeGateDirectPlannerProperty -InputObject $Checkpoint -Name 'features'
    if (-not (Test-EpicMergeGateDirectPlannerFeatureFolder -Value $folder) -or $features -isnot [System.Array]) { return $unprepared }
    $leaf = $folder.Substring($folder.LastIndexOf('/') + 1)
    $found = [System.Collections.Generic.List[pscustomobject]]::new()
    foreach ($feature in $features) {
        if ($feature -isnot [System.Management.Automation.PSCustomObject]) { return $unprepared }
        $recorded = Get-EpicMergeGateDirectPlannerProperty -InputObject $feature -Name 'feature_folder'
        $unassigned = $null -eq $recorded -or ($recorded -is [string] -and [string]::IsNullOrWhiteSpace($recorded))
        if (-not $unassigned -and -not (Test-EpicMergeGateDirectPlannerReadableName -Value $recorded)) { return $unprepared }
        if (Test-EpicMergeGateDirectPlannerNearMatch -Value $recorded -Expected $leaf -Part Leaf) { $found.Add($feature); continue }
        $other = Get-EpicMergeGateDirectPlannerProperty -InputObject $feature -Name 'branch_name'
        if (($null -ne $other -and $other -isnot [string]) -or (Test-EpicMergeGateDirectPlannerNearMatch -Value $other -Expected $branch -Part Branch)) { return $unprepared }
    }
    if ($found.Count -ne 1 -or -not (Test-EpicMergeGateDirectPlannerText -Value (Get-EpicMergeGateDirectPlannerProperty -InputObject $found[0] -Name 'feature_folder') -Expected $folder)) { return $unprepared }
    $recordedBranch = Get-EpicMergeGateDirectPlannerProperty -InputObject $found[0] -Name 'branch_name'
    if ($null -ne $recordedBranch -and -not (Test-EpicMergeGateDirectPlannerText -Value $recordedBranch -Expected $branch)) { return $unprepared }
    $status = Get-EpicMergeGateDirectPlannerProperty -InputObject $found[0] -Name 'preparation_status'
    $preflight = Get-EpicMergeGateDirectPlannerProperty -InputObject $found[0] -Name 'preflight_status'
    if (-not ((Test-EpicMergeGateDirectPlannerText -Value $status -Expected 'prepared') -and (Test-EpicMergeGateDirectPlannerText -Value $preflight -Expected 'PREFLIGHT: ALL CLEAR'))) { return $unprepared }
    $head = Get-EpicMergeGateDirectPlannerProperty -InputObject $found[0] -Name 'head_sha'
    if (-not (Test-EpicMergeGateDirectPlannerText -Value $head -Expected $Operand)) { return "stage K6 (feature): the features[] entry of $branch does not record head_sha $Operand." }
    return $null
}

function Get-EpicMergeGateDirectPlannerDetail {
    <#
    .SYNOPSIS
        Decide a merge into an integration branch that no epic checkpoint names: $null admits.
    .DESCRIPTION
        Evaluates orders 1 to 15 of the file header. ErrorActionPreference is Stop in this function
        scope, so a checkpoint file that exists but cannot be read raises an error, which the leg
        turns into a denial, instead of reading as absent.
    .PARAMETER CommandText
        The command text.
    .PARAMETER MergeLike
        The merge and pull matches, each with Sub and Match.
    .PARAMETER Entries
        The live worktree entries.
    .PARAMETER TargetRoot
        The normalized target worktree root git runs in.
    .PARAMETER Branch
        The target branch.
    .PARAMETER ReadEpicCheckpointText
        The epic checkpoint reader.
    .PARAMETER ReadPlannerCheckpointText
        The epic planner checkpoint reader, or $null when the gate supplies none.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][AllowEmptyString()][string] $CommandText,
        [Parameter(Mandatory)][pscustomobject[]] $MergeLike,
        [Parameter(Mandatory)][pscustomobject[]] $Entries,
        [Parameter(Mandatory)][string] $TargetRoot,
        [Parameter(Mandatory)][string] $Branch,
        [Parameter(Mandatory)][scriptblock] $ReadEpicCheckpointText,
        [AllowNull()][scriptblock] $ReadPlannerCheckpointText
    )

    $ErrorActionPreference = 'Stop'
    $unresolved = "stage T (target): the target worktree is on $Branch, which matches the integration branch pattern, but no epic checkpoint resolves for it."

    # Orders 1 to 3: no planner reader, an allowlisted source, a target that is not one exact entry, or an epic checkpoint that does not clearly name another branch.
    if ($null -eq $ReadPlannerCheckpointText) { return $unresolved }
    if (@($MergeLike | Where-Object { -not (Test-EpicMergeGateDirectAllowlisted -Match $_.Match -Subcommand $_.Sub -Branch $Branch) }).Count -eq 0) { return $unresolved }
    $target = @($Entries | Where-Object { Test-EpicMergeGateDirectPlannerText -Value $_.Root -Expected $TargetRoot })
    if ($target.Count -ne 1 -or -not (Test-EpicMergeGateDirectPlannerText -Value $target[0].Branch -Expected $Branch)) { return $unresolved }
    foreach ($entry in $Entries) {
        $text = & $ReadEpicCheckpointText $entry.Root
        if ($null -eq $text) { continue }
        $epic = ConvertFrom-EpicMergeGateDirectPlannerJson -Text $text
        if ($null -eq $epic) { return $unresolved }
        $named = Get-EpicMergeGateDirectPlannerProperty -InputObject $epic -Name 'integration_branch'
        if (-not (Test-EpicMergeGateDirectPlannerPlainText -Value $named) -or -not (Test-EpicMergeGateDirectPlannerReadableName -Ref -Value $named) -or (Test-EpicMergeGateDirectPlannerNearMatch -Value $named -Expected $Branch -Part End)) { return $unresolved }
    }

    # Orders 4 to 7: the one planner checkpoint that names the branch, still in planning. A missing, null, or blank branch names none.
    $planners = [System.Collections.Generic.List[pscustomobject]]::new()
    foreach ($entry in $Entries) {
        $text = & $ReadPlannerCheckpointText $entry.Root
        if ($null -eq $text) { continue }
        $planner = ConvertFrom-EpicMergeGateDirectPlannerJson -Text $text
        $planned = Get-EpicMergeGateDirectPlannerProperty -InputObject $planner -Name 'integration_branch'
        $unnamed = $null -eq $planned -or ($planned -is [string] -and [string]::IsNullOrWhiteSpace($planned))
        if ($null -eq $planner -or -not ($unnamed -or ((Test-EpicMergeGateDirectPlannerPlainText -Value $planned) -and (Test-EpicMergeGateDirectPlannerReadableName -Ref -Value $planned)))) { return 'stage K1 (planner checkpoint): an epic planner checkpoint is not a readable JSON object.' }
        $planners.Add($planner)
    }
    $named = @($planners | Where-Object { Test-EpicMergeGateDirectPlannerText -Value (Get-EpicMergeGateDirectPlannerProperty -InputObject $_ -Name 'integration_branch') -Expected $Branch })
    if ($named.Count -eq 0) { return $unresolved }
    $near = @($planners | Where-Object { Test-EpicMergeGateDirectPlannerNearMatch -Value (Get-EpicMergeGateDirectPlannerProperty -InputObject $_ -Name 'integration_branch') -Expected $Branch -Part End })
    if ($near.Count -gt 1) { return "stage K1 (planner checkpoint): more than one epic planner checkpoint names $Branch." }
    $checkpoint = $named[0]
    $nextStep = Get-EpicMergeGateDirectPlannerProperty -InputObject $checkpoint -Name 'next_step'
    $terminal = [regex]::IsMatch([string]$nextStep, '\A[^A-Za-z]*(?:EPIC[^A-Za-z]*EXECUTION[^A-Za-z]*READY|NON[^A-Za-z]*EPIC[^A-Za-z]*RECOMMENDED)', 'IgnoreCase, CultureInvariant')
    if (-not (Test-EpicMergeGateDirectPlannerPlainText -Value $nextStep) -or $terminal) {
        $value = if ($nextStep -is [string]) { $nextStep } else { '(missing or not a string)' }
        return "stage K2 (planning state): next_step $value does not permit a planning fan-in merge."
    }

    # Order 8: the canonical command and its operand.
    $operand = Get-EpicMergeGateDirectPlannerOperand -CommandText $CommandText -MergeLike $MergeLike
    if ([string]::IsNullOrEmpty($operand)) { return 'stage K3 (shape): a planning fan-in merge is one command of the form git -C <absolute path> merge --no-ff [--no-edit] [-m <message> | -F <file>] <head_sha>.' }

    # Order 9: the folder git merges in has the target branch checked out. The seam removes one line end, so any other text differs.
    $headRef = Invoke-DocsOnlyGitExe -WorktreeRoot $TargetRoot -GitArgs @('symbolic-ref', '-q', 'HEAD')
    if ($null -eq $headRef -or $headRef.ExitCode -ne 0 -or -not (Test-EpicMergeGateDirectPlannerText -Value $headRef.Output -Expected "refs/heads/$Branch")) { return "stage K4 (checked-out branch): $Branch is not the branch checked out in the target worktree, or this could not be verified." }

    # Orders 10 and 11: no merge in progress, and the pushed head. Only exit code 1 proves that no merge is in progress.
    $mergeHead = Invoke-DocsOnlyGitExe -WorktreeRoot $TargetRoot -GitArgs @('rev-parse', '-q', '--verify', 'MERGE_HEAD')
    if ($null -eq $mergeHead -or $mergeHead.ExitCode -ne 1) { return 'stage K4 (merge state): a merge is in progress or could not be excluded.' }
    $refs = Invoke-DocsOnlyGitExe -WorktreeRoot $TargetRoot -GitArgs @('for-each-ref', "--points-at=$operand", '--format=%(refname)', 'refs/remotes/origin/')
    $worktree = Get-EpicMergeGateDirectPlannerWorktree -Checkpoint $checkpoint -RefResult $refs
    if ($null -eq $worktree) { return "stage K5 (pushed head): $operand is not the pushed head of exactly one prepared planner_worktrees branch." }

    # Orders 12 and 13: the feature is prepared, cleared, and pinned to the operand.
    $featureReason = Get-EpicMergeGateDirectPlannerFeatureReason -Checkpoint $checkpoint -Worktree $worktree -Operand $operand
    if (-not [string]::IsNullOrEmpty($featureReason)) { return $featureReason }

    # Orders 14 and 15: one merge base, whose output is exactly one object id, and a net change inside the planning fan-in scope.
    $mergeBase = Invoke-DocsOnlyGitExe -WorktreeRoot $TargetRoot -GitArgs @('merge-base', '--all', 'HEAD', $operand)
    $base = if ($null -ne $mergeBase -and $mergeBase.ExitCode -eq 0) { [string]$mergeBase.Output } else { '' }
    if (-not [regex]::IsMatch($base, '\A(?:[0-9a-f]{40}|[0-9a-f]{64})\z')) { return 'stage K7 (merge base): the merge base is missing or not unique.' }
    $diff = Invoke-DocsOnlyGitExe -WorktreeRoot $TargetRoot -GitArgs @('diff-tree', '-r', '--raw', '-z', '--no-renames', '--ignore-submodules=none', $base, $operand)
    $folder = [string](Get-EpicMergeGateDirectPlannerProperty -InputObject $worktree -Name 'feature_folder')
    $pathReason = Get-EpicMergeGateDirectPlannerPathReason -Diff $diff -FeatureFolder $folder
    if (-not [string]::IsNullOrEmpty($pathReason)) { return "stage K8 (changed paths): $pathReason is outside the planning fan-in scope." }
    return $null
}
