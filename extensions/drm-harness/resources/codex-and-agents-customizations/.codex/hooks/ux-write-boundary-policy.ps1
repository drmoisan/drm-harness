<#
.SYNOPSIS
    Pure policy of the UX write boundary: path matching, path classes, and the deny decision (issue #1327).

.DESCRIPTION
    Functions-only file, dot-sourced by enforce-ux-write-boundary.ps1 on each runtime. It imports
    nothing, performs no I/O, and reads no environment variable: the entry file passes the gate
    state, the profile patterns, the receipt store root, and the targets as parameters. The copies
    under .claude/hooks, .codex/hooks, and both bundles are byte-identical.

    Test-UxWriteBoundaryPathMatch applies the DD-16 rule. Backslashes become forward slashes in the
    path and in the pattern. A pattern that ends in / is read as that pattern followed by **. The
    match is anchored on whole segments. ** as a whole segment matches zero or more whole segments.
    * inside a segment matches within that segment, and adjacent * characters act as one. Every
    other character is literal. Comparison is ordinal and case-sensitive on every platform. An
    empty path, and a path with an empty, ., or .. segment, matches no pattern.

    Get-UxWriteBoundaryDecision applies the DD-8 table to every target of one call:

      State of the target worktree              Preview   Production   Other
      no ux-state.json                          none      none         none
      run active, G3 not approved               deny      deny         none
      G3 approved, G4 not approved              allow     deny         none
      G4 approved                               allow     allow        none
      state unreadable or invalid               deny      deny         none
      internal error while a run is active      deny      deny         none

    A target that cannot be derived from the command text is denied while a run is active, until G1,
    G2, G3, and G4 each have the recorded status approved. Issue #1386 introduced this exception to
    AC-36 of issue #1327. It drops no other code, and it does not apply with an unreadable profile
    or state. A hidden target in a sibling worktree is judged by the state of the session worktree.
    The receipt store stays denied in every state.

    A path in both classes is a production path. A target under the receipt store root is denied at
    all times. When the profile is unreadable, or holds a malformed pattern, while a run is active,
    every target inside the worktree is denied. The deny text starts with UX_WRITE_BOUNDARY_BLOCKED:
    followed by the code of the first denied target in call order and lists every denied path with
    its own code.

    Covered tools: Claude Write, Edit, and NotebookEdit; Codex apply_patch, Edit, and Write; and, on
    both runtimes, Bash output redirection (> and >>), cp, mv, tee, sed -i, touch, mkdir, and rm with
    literal operands.

    Uncovered classes (listed apart from the covered tools):
      - Bash targets not visible in command text: variables, substitutions, and shell-expanded
        globs outside modelled commands. On a modelled write command such an operand is denied
        while a run is active, until all four gates are approved (issue #1386).
      - Recognized command forms, reported while a run is active and never denied: script files,
        interpreters with inline programs, xargs, find -exec, git checkout and git apply, package
        scripts, and formatters with a write option.
      - Tools outside the hook surface: MCP tools that write files, subprocesses of allowed
        commands, a human edit outside the agent, and Copilot, which has no PreToolUse twin.
      - On a file system that ignores case, a path spelled in another case.

    Limit statement (DD-12): the receipt prevents fabrication by assertion.
    It is not cryptographic authentication.
    A process that writes the store directly is not prevented.
    The controls are policy-level.

    Limit (DD-9): editing ux-state.json alone can open a boundary. Receipt-backed gate state is
    not implemented: the boundary reads gate state from ux-state.json only.

.NOTES
    Compatible with PowerShell 7+.
#>

$script:UxWriteBoundaryDenyPrefix = 'UX_WRITE_BOUNDARY_BLOCKED:'
$script:UxWriteBoundaryStateFile = 'artifacts/orchestration/ux-state.json'
$script:UxWriteBoundaryReasonCode = [ordered]@{
    PreviewBeforeG3    = 'UX_BOUNDARY_PREVIEW_BEFORE_G3'
    ProductionBeforeG4 = 'UX_BOUNDARY_PRODUCTION_BEFORE_G4'
    StateUnreadable    = 'UX_BOUNDARY_STATE_UNREADABLE'
    InternalError      = 'UX_BOUNDARY_INTERNAL_ERROR'
    PathFieldMissing   = 'UX_BOUNDARY_PATH_FIELD_MISSING'
    TargetNotDerivable = 'UX_BOUNDARY_TARGET_NOT_DERIVABLE'
    ReceiptStoreWrite  = 'UX_BOUNDARY_RECEIPT_STORE_WRITE'
}

function Get-UxWriteBoundaryPatternSegment {
    <#
    .SYNOPSIS
        Return the segments of a pattern after normalization, or null when the pattern is malformed.
    .DESCRIPTION
        Malformed: an empty pattern, a leading / or drive prefix, and an empty, ., or .. segment. A
        pattern that ends in / is read as that pattern followed by **.
    #>
    [CmdletBinding()]
    [OutputType([string[]], [object[]])]
    param([AllowNull()] [AllowEmptyString()] [string] $Pattern)

    if ([string]::IsNullOrEmpty($Pattern)) { return $null }
    $text = $Pattern.Replace('\', '/')
    if ($text.StartsWith('/', [System.StringComparison]::Ordinal)) { return $null }
    if ($text -cmatch '^[A-Za-z]:') { return $null }
    if ($text.EndsWith('/', [System.StringComparison]::Ordinal)) { $text += '**' }
    $segment = $text.Split('/')
    foreach ($part in $segment) {
        if ($part.Length -ceq 0 -or $part -ceq '.' -or $part -ceq '..') { return $null }
    }
    return , [string[]] $segment
}

function Test-UxWriteBoundaryPatternMalformed {
    <#
    .SYNOPSIS
        Return true when a profile pattern is malformed under the DD-16 rule.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] [AllowEmptyString()] [string] $Pattern)

    return ($null -eq (Get-UxWriteBoundaryPatternSegment -Pattern $Pattern))
}

function Test-UxWriteBoundarySegmentMatch {
    <#
    .SYNOPSIS
        Return true when one path segment matches one pattern segment in which * matches within the segment.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $Segment,
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $PatternSegment
    )

    $ordinal = [System.StringComparison]::Ordinal
    if ($PatternSegment.IndexOf('*', $ordinal) -lt 0) { return [string]::Equals($Segment, $PatternSegment, $ordinal) }
    # Adjacent stars act as one: empty pieces between stars are dropped, and the ends are kept.
    $piece = $PatternSegment.Split('*')
    $first = $piece[0]
    $last = $piece[$piece.Length - 1]
    if (-not $Segment.StartsWith($first, $ordinal)) { return $false }
    $position = $first.Length
    for ($index = 1; $index -lt $piece.Length - 1; $index++) {
        if ($piece[$index].Length -ceq 0) { continue }
        $found = $Segment.IndexOf($piece[$index], $position, $ordinal)
        if ($found -lt 0) { return $false }
        $position = $found + $piece[$index].Length
    }
    if ($Segment.Length - $position -lt $last.Length) { return $false }
    return $Segment.EndsWith($last, $ordinal)
}

function Test-UxWriteBoundaryPathMatch {
    <#
    .SYNOPSIS
        Return true when a worktree-relative path matches a profile pattern under the DD-16 rule.
    .PARAMETER Path
        The path, relative to the worktree root. Backslashes are read as forward slashes.
    .PARAMETER Pattern
        The profile pattern. A malformed pattern matches nothing.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [AllowNull()] [AllowEmptyString()] [string] $Path,
        [Parameter(Mandatory)] [AllowNull()] [AllowEmptyString()] [string] $Pattern
    )

    if ([string]::IsNullOrEmpty($Path)) { return $false }
    $patternSegment = Get-UxWriteBoundaryPatternSegment -Pattern $Pattern
    if ($null -ceq $patternSegment) { return $false }
    $pathSegment = $Path.Replace('\', '/').Split('/')
    foreach ($part in $pathSegment) {
        if ($part.Length -ceq 0 -or $part -ceq '.' -or $part -ceq '..') { return $false }
    }

    # reach[p] is true when the pattern segments consumed so far can end at path segment index p.
    $reach = [bool[]]::new($pathSegment.Length + 1)
    $reach[0] = $true
    foreach ($current in $patternSegment) {
        $next = [bool[]]::new($pathSegment.Length + 1)
        if ($current -ceq '**') {
            $open = $false
            for ($index = 0; $index -le $pathSegment.Length; $index++) {
                if ($reach[$index]) { $open = $true }
                $next[$index] = $open
            }
        } else {
            for ($index = 0; $index -lt $pathSegment.Length; $index++) {
                if ($reach[$index] -and (Test-UxWriteBoundarySegmentMatch -Segment $pathSegment[$index] -PatternSegment $current)) { $next[$index + 1] = $true }
            }
        }
        $reach = $next
    }
    return $reach[$pathSegment.Length]
}

function Test-UxWriteBoundaryPatternPrefix {
    <#
    .SYNOPSIS
        Return true when a path is a proper prefix of the literal leading segments of a pattern.
    .DESCRIPTION
        The directory-candidate rule: a command such as rm or mv on a folder reaches every file
        below it, so a folder above a governed pattern takes that pattern's class.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $Path,
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $Pattern
    )

    $patternSegment = Get-UxWriteBoundaryPatternSegment -Pattern $Pattern
    if ($null -eq $patternSegment -or [string]::IsNullOrEmpty($Path)) { return $false }
    $literal = [System.Collections.Generic.List[string]]::new()
    foreach ($part in $patternSegment) {
        if ($part.Contains('*')) { break }
        $literal.Add($part)
    }
    $pathSegment = $Path.Replace('\', '/').Split('/')
    if ($pathSegment.Length -ge $literal.Count) { return $false }
    for ($index = 0; $index -lt $pathSegment.Length; $index++) {
        if (-not [string]::Equals($pathSegment[$index], $literal[$index], [System.StringComparison]::Ordinal)) { return $false }
    }
    return $true
}

function Resolve-UxWriteBoundaryPathText {
    <#
    .SYNOPSIS
        Return an absolute path with backslashes converted and . and .. segments resolved in the text.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] [AllowEmptyString()] [string] $Path)

    if ([string]::IsNullOrEmpty($Path)) { return '' }
    $text = $Path.Replace('\', '/')
    $kept = [System.Collections.Generic.List[string]]::new()
    foreach ($part in $text.Split('/')) {
        if ($part.Length -eq 0 -or $part -ceq '.') { continue }
        if ($part -ceq '..') {
            if ($kept.Count -gt 0) { $kept.RemoveAt($kept.Count - 1) }
            continue
        }
        $kept.Add($part)
    }
    $lead = if ($text.StartsWith('/', [System.StringComparison]::Ordinal)) { '/' } else { '' }
    return $lead + ($kept -join '/')
}

function Get-UxWriteBoundaryTargetValue {
    <#
    .SYNOPSIS
        Return one named value of a target given as a dictionary or as an object, or null.
    #>
    [CmdletBinding()]
    [OutputType([object])]
    param([AllowNull()] [object] $Target, [Parameter(Mandatory)] [string] $Name)

    if ($Target -is [System.Collections.IDictionary]) {
        if ($Target.Contains($Name)) { return $Target[$Name] }
        return $null
    }
    if ($null -eq $Target) { return $null }
    $property = $Target.PSObject.Properties[$Name]
    if ($null -eq $property) { return $null }
    return $property.Value
}

function Get-UxWriteBoundaryPathClass {
    <#
    .SYNOPSIS
        Return the class of one target: receipt-store, production, preview, or other.
    .PARAMETER Path
        The target path relative to its worktree root, with . and .. segments already collapsed.
    .PARAMETER AbsolutePath
        The absolute target path, used only for the receipt-store test.
    .PARAMETER OutsideRoot
        The outside-root marker: the target lies outside its resolved worktree and matches no pattern.
    .PARAMETER DirectoryCandidate
        The target may be a folder (mkdir, rm, cp, mv): a proper prefix of a pattern takes its class.
    .PARAMETER StoreRoot
        The receipt store root, or empty when it is unknown.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [AllowNull()] [AllowEmptyString()] [string] $Path,
        [AllowNull()] [AllowEmptyString()] [string] $AbsolutePath,
        [switch] $OutsideRoot,
        [switch] $DirectoryCandidate,
        [AllowNull()] [AllowEmptyCollection()] [string[]] $ProductionPattern = @(),
        [AllowNull()] [AllowEmptyCollection()] [string[]] $PreviewPattern = @(),
        [AllowNull()] [AllowEmptyString()] [string] $StoreRoot
    )

    $store = Resolve-UxWriteBoundaryPathText -Path $StoreRoot
    $absolute = Resolve-UxWriteBoundaryPathText -Path $AbsolutePath
    if ($store.Length -gt 0 -and $absolute.Length -gt 0) {
        if ([string]::Equals($absolute, $store, [System.StringComparison]::Ordinal) -or $absolute.StartsWith($store + '/', [System.StringComparison]::Ordinal)) { return 'receipt-store' }
    }
    if ($OutsideRoot) { return 'other' }
    if ([string]::IsNullOrEmpty($Path)) {
        # The worktree root itself as a directory candidate is above every pattern.
        if ($DirectoryCandidate -and $absolute.Length -gt 0) {
            if (@($ProductionPattern).Count -gt 0) { return 'production' }
            if (@($PreviewPattern).Count -gt 0) { return 'preview' }
        }
        return 'other'
    }
    $relative = $Path.Replace('\', '/')
    foreach ($class in 'production', 'preview') {
        $patternList = if ($class -ceq 'production') { $ProductionPattern } else { $PreviewPattern }
        foreach ($pattern in @($patternList)) {
            if (Test-UxWriteBoundaryPathMatch -Path $relative -Pattern $pattern) { return $class }
            if ($DirectoryCandidate -and (Test-UxWriteBoundaryPatternPrefix -Path $relative -Pattern $pattern)) { return $class }
        }
    }
    return 'other'
}

function Get-UxWriteBoundaryTargetCode {
    <#
    .SYNOPSIS
        Return the reason code that denies one target, or null when the target is not denied.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [AllowNull()] [object] $Target,
        [Parameter(Mandatory)] [string] $StateStatus,
        [Parameter(Mandatory)] [string] $PermittedScope,
        [Parameter(Mandatory)] [bool] $ProfileUnreadable,
        [AllowNull()] [AllowEmptyCollection()] [string[]] $ProductionPattern,
        [AllowNull()] [AllowEmptyCollection()] [string[]] $PreviewPattern,
        [AllowNull()] [AllowEmptyString()] [string] $StoreRoot,
        [bool] $EveryGateApproved = $false
    )

    $code = $script:UxWriteBoundaryReasonCode
    $outside = [bool] (Get-UxWriteBoundaryTargetValue -Target $Target -Name 'OutsideRoot')
    $classArgument = @{
        Path               = [string] (Get-UxWriteBoundaryTargetValue -Target $Target -Name 'RelativePath')
        AbsolutePath       = [string] (Get-UxWriteBoundaryTargetValue -Target $Target -Name 'AbsolutePath')
        OutsideRoot        = $outside
        DirectoryCandidate = [bool] (Get-UxWriteBoundaryTargetValue -Target $Target -Name 'DirectoryCandidate')
        StoreRoot          = $StoreRoot
        ProductionPattern  = if ($ProfileUnreadable) { @() } else { $ProductionPattern }
        PreviewPattern     = if ($ProfileUnreadable) { @() } else { $PreviewPattern }
    }
    $class = Get-UxWriteBoundaryPathClass @classArgument
    if ($class -ceq 'receipt-store') { return $code.ReceiptStoreWrite }
    if ($StateStatus -ceq 'none') { return $null }

    # A code the entry file assigned (a missing path field, or an operand that cannot be derived).
    $forced = [string] (Get-UxWriteBoundaryTargetValue -Target $Target -Name 'ForcedCode')
    # With every gate approved no write is withheld, so only the code of a hidden target is dropped (issue #1386).
    if ($EveryGateApproved -and $forced -ceq $code.TargetNotDerivable -and $StateStatus -ceq 'active' -and -not $ProfileUnreadable) { return $null }
    if ($forced.Length -gt 0) { return $forced }
    if ($outside) { return $null }

    $stateCode = switch -CaseSensitive ($StateStatus) {
        'unreadable' { $code.StateUnreadable }
        'invalid' { $code.StateUnreadable }
        'internal-error' { $code.InternalError }
        default { $null }
    }
    if ($ProfileUnreadable) {
        if ($null -ne $stateCode) { return $stateCode }
        return $code.StateUnreadable
    }
    if ($class -ceq 'other') { return $null }
    if ($null -ne $stateCode) { return $stateCode }
    if ($class -ceq 'production') {
        if ($PermittedScope -ceq 'production') { return $null }
        return $code.ProductionBeforeG4
    }
    if ($PermittedScope -ceq 'none') { return $code.PreviewBeforeG3 }
    return $null
}

function Get-UxWriteBoundaryDecision {
    <#
    .SYNOPSIS
        Apply the DD-8 table to every target of one call and return the decision.
    .PARAMETER Target
        The targets in call order. Each is a dictionary or an object with Path (the text shown in the
        deny reason), AbsolutePath, RelativePath, OutsideRoot, DirectoryCandidate, and, optionally,
        ForcedCode (a reason code that applies while a run is active; the code of a hidden target
        is dropped with EveryGateApproved).
    .PARAMETER StateStatus
        none (no ux-state.json), active, unreadable, invalid, or internal-error.
    .PARAMETER PermittedScope
        The permitted scope of an active run: none (G3 not approved), preview, or production.
    .PARAMETER ProductionPattern
        The production_paths of the application profile.
    .PARAMETER PreviewPattern
        The preview_paths of the application profile.
    .PARAMETER ProfileUnreadable
        The profile could not be read. A malformed pattern has the same effect.
    .PARAMETER StoreRoot
        The receipt store root, or empty when it is unknown.
    .PARAMETER EveryGateApproved
        G1, G2, G3, and G4 each have the recorded status approved; no hash is recomputed.
    .OUTPUTS
        PSCustomObject with Decision (deny, or none), Reason (the deny text, or null), and Denied
        (one object with Path and Code per denied target, in call order).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [AllowNull()] [AllowEmptyCollection()] [object[]] $Target = @(),
        [ValidateSet('none', 'active', 'unreadable', 'invalid', 'internal-error')] [string] $StateStatus = 'none',
        [ValidateSet('none', 'preview', 'production')] [string] $PermittedScope = 'none',
        [AllowNull()] [AllowEmptyCollection()] [string[]] $ProductionPattern = @(),
        [AllowNull()] [AllowEmptyCollection()] [string[]] $PreviewPattern = @(),
        [switch] $ProfileUnreadable,
        [AllowNull()] [AllowEmptyString()] [string] $StoreRoot,
        [switch] $EveryGateApproved
    )

    $unreadable = [bool] $ProfileUnreadable
    foreach ($pattern in @($ProductionPattern) + @($PreviewPattern)) {
        if (Test-UxWriteBoundaryPatternMalformed -Pattern $pattern) { $unreadable = $true }
    }

    $denied = [System.Collections.Generic.List[object]]::new()
    foreach ($item in @($Target)) {
        $codeArgument = @{
            Target            = $item
            StateStatus       = $StateStatus
            PermittedScope    = $PermittedScope
            ProfileUnreadable = $unreadable
            ProductionPattern = $ProductionPattern
            PreviewPattern    = $PreviewPattern
            StoreRoot         = $StoreRoot
            EveryGateApproved = [bool] $EveryGateApproved
        }
        $targetCode = Get-UxWriteBoundaryTargetCode @codeArgument
        if ($null -ne $targetCode) {
            $denied.Add([pscustomobject]@{ Path = [string] (Get-UxWriteBoundaryTargetValue -Target $item -Name 'Path'); Code = $targetCode })
        }
    }
    if ($denied.Count -eq 0) { return [pscustomobject]@{ Decision = 'none'; Reason = $null; Denied = @() } }

    $code = $script:UxWriteBoundaryReasonCode
    $firstCode = $denied[0].Code
    $stateText = if ($StateStatus -ceq 'active') { 'the application profile is unreadable or holds a malformed path pattern, so no path can be classified.' } else { "$($script:UxWriteBoundaryStateFile) is unreadable or invalid." }
    $explanationByCode = @{
        $code.PreviewBeforeG3    = 'a preview path is written before gate G3 is approved.'
        $code.ProductionBeforeG4 = 'a production path is written before gate G4 is approved.'
        $code.StateUnreadable    = $stateText
        $code.InternalError      = 'the write boundary failed while a UX run is active.'
        $code.PathFieldMissing   = 'the path field of the file tool is absent or empty while a UX run is active.'
        $code.TargetNotDerivable = 'the target of a write command cannot be derived while a UX run is active.'
        $code.ReceiptStoreWrite  = 'the approval receipt store is written only by the approval capture hook.'
    }
    $explanation = if ($explanationByCode.ContainsKey($firstCode)) { $explanationByCode[$firstCode] } else { 'the write is denied.' }
    $list = @($denied | ForEach-Object { "$($_.Path) ($($_.Code))" }) -join '; '
    $reason = "$($script:UxWriteBoundaryDenyPrefix) $($firstCode): $explanation Denied: $list"
    return [pscustomobject]@{ Decision = 'deny'; Reason = $reason; Denied = $denied.ToArray() }
}

function Join-UxWriteBoundaryDecision {
    <#
    .SYNOPSIS
        Merge the decisions of one call, given in call order, into one decision.
    .DESCRIPTION
        A call can name targets in several worktrees, each with its own gate state. The entry file
        asks for one decision per target and merges them here: the merged reason keeps the prefix,
        the code, and the explanation of the first denied target and lists every denied path.
    .PARAMETER Decision
        The results of Get-UxWriteBoundaryDecision, in call order.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([AllowNull()] [AllowEmptyCollection()] [object[]] $Decision = @())

    $denied = [System.Collections.Generic.List[object]]::new()
    $head = $null
    foreach ($item in @($Decision)) {
        if ($null -eq $item -or $item.Decision -cne 'deny') { continue }
        if ($null -eq $head) { $head = $item.Reason.Substring(0, $item.Reason.IndexOf(' Denied: ', [System.StringComparison]::Ordinal)) }
        foreach ($entry in @($item.Denied)) { $denied.Add($entry) }
    }
    if ($denied.Count -eq 0) { return [pscustomobject]@{ Decision = 'none'; Reason = $null; Denied = @() } }
    $list = @($denied | ForEach-Object { "$($_.Path) ($($_.Code))" }) -join '; '
    return [pscustomobject]@{ Decision = 'deny'; Reason = "$head Denied: $list"; Denied = $denied.ToArray() }
}
