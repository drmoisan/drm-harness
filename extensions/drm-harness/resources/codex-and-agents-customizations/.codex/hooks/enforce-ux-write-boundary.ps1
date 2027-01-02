<#
.SYNOPSIS
    Codex PreToolUse hook that enforces the write boundaries of the gated UX workflow (issue #1327).

.DESCRIPTION
    The hook extracts the write targets of one tool call, resolves the worktree of each target with
    Resolve-HookTargetWorktree, reads artifacts/orchestration/ux-state.json of that worktree once per
    call (through the -StateExists seam, Read-UxStateDocument, and Get-UxGateState), reads the
    application profile through Get-UxApplicationProfile, and returns one decision for the call from
    the pure policy in ux-write-boundary-policy.ps1.

    Covered tools: apply_patch (every touched file, and both sides of a rename), Edit, and Write
    through ConvertTo-CodexFileEditInput, and Bash and shell_command for the modelled write commands
    of ux-write-boundary-command.ps1 (output redirection, cp, mv, tee, sed -i, touch, mkdir, and rm
    with literal operands). A file tool that names no file gives no output. A hidden target, which is
    an operand that cannot be derived on a modelled write command, is denied while a run is active,
    until G1, G2, G3, and G4 each have the recorded status approved. Issue #1386 introduced this
    exception to AC-36 of issue #1327. The statuses are compared, and no hash is recomputed. The
    state that decides is the one of the session-root worktree, also for a hidden target in a
    sibling worktree.

    Outcomes: empty stdin, invalid JSON, and a missing or null tool_input give exit 2, empty stdout,
    and stderr that starts with UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_INTERNAL_ERROR:, at all times.
    A policy deny is exit 2 with the reason on stderr and empty stdout; the reason starts with
    UX_WRITE_BOUNDARY_BLOCKED: and a reason code. With no ux-state.json in the target worktree and no
    receipt-store target the hook exits 0 with empty stdout. A run-time error denies with
    UX_BOUNDARY_INTERNAL_ERROR while a run is active and gives no output otherwise. A recognized
    uncovered command form gives exit 0 with context JSON that starts with
    UX_WRITE_BOUNDARY_UNCOVERED: while a run is active. The hook writes no state. A dependency that
    fails to load denies at all times.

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

    Receipt-store operand of a command text outside the plain forms (rule S of
    ux-write-boundary-command-structure.ps1): the operand of each unresolvable record, and each
    word of the blind texts, is resolved against the envelope cwd and the profile path, and a path
    under the receipt store root is denied with and without a run. A text of plain forms in which a
    message heredoc hides an operand or an option name gives such records as well, and its literal
    operands stay exact targets, each judged by the gate state of its own worktree.
    A text that holds an operand that
    cannot be derived and names the parent folder of the store as a whole path segment, or directly
    after a variable, is denied as a store write in every state (issue #1386).
    A hidden target of a call whose working directory is the parent folder of the store or a folder
    below it is denied as a store write in every state, whatever the text names.
    Accepted cost: a text that only reads the store and also holds a target that cannot be derived is
    denied in every state, with no run too.
    Limits: the name rule does not recognize a path held wholly in a variable set elsewhere, a glob
    in the folder name, a script file, and the literal parent folder itself. The comparison of the
    name is case-sensitive, so on a file system that ignores case the folder name in another letter
    case is not recognized.
    The accepted cost applies to every text with a hidden target that names the folder, not only to
    one that reads the store, and to every call with a hidden target from such a working directory.
    A folder name that a variable, a brace expansion, or an escape sequence forms only in part is not
    recognized. The working directory is compared as text and with letter case, the drive letter
    included.

    Limit statement (DD-12): the receipt prevents fabrication by assertion.
    It is not cryptographic authentication.
    A process that writes the store directly is not prevented.
    The controls are policy-level.

    Limit (DD-9): editing ux-state.json alone can open a boundary. Receipt-backed gate state is
    not implemented: the boundary reads gate state from ux-state.json only.

.NOTES
    Compatible with PowerShell 7+. The hook reads no environment variable: the store root comes from
    Get-UxApprovalReceiptStoreRoot and the profile path from the profile seam.
#>
[CmdletBinding()]
param()
$script:HookDependencyGuardLoadFailed = $false; try { . (Join-Path $PSScriptRoot 'hook-dependency-guard.ps1') } catch { $script:HookDependencyGuardLoadFailed = $true }

try { . (Join-Path $PSScriptRoot 'codex-pretooluse-file-mapping.ps1') } catch { Add-HookDependencyFailure -Name 'codex-pretooluse-file-mapping.ps1' -ErrorRecord $_ }
try { . (Join-Path $PSScriptRoot 'hook-target-worktree.ps1') } catch { Add-HookDependencyFailure -Name 'hook-target-worktree.ps1' -ErrorRecord $_ }
# Library modules: the published .codex/lib copy first, the self-hosted .claude/lib copy otherwise.
if (Test-Path -LiteralPath (Join-Path $PSScriptRoot '../lib/ux-approval/UxApprovalReceipt.psm1') -PathType Leaf) {
    try { Import-Module (Join-Path $PSScriptRoot '../lib/ux-approval/UxApprovalReceipt.psm1') -ErrorAction Stop } catch { Add-HookDependencyFailure -Name 'UxApprovalReceipt.psm1' -ErrorRecord $_ }
} else {
    try { Import-Module (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) '.claude/lib/ux-approval/UxApprovalReceipt.psm1') -ErrorAction Stop } catch { Add-HookDependencyFailure -Name 'UxApprovalReceipt.psm1' -ErrorRecord $_ }
}
if (Test-Path -LiteralPath (Join-Path $PSScriptRoot '../lib/ux-workflow/UxWorkflow.psm1') -PathType Leaf) {
    try { Import-Module (Join-Path $PSScriptRoot '../lib/ux-workflow/UxWorkflow.psm1') -ErrorAction Stop } catch { Add-HookDependencyFailure -Name 'UxWorkflow.psm1' -ErrorRecord $_ }
} else {
    try { Import-Module (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) '.claude/lib/ux-workflow/UxWorkflow.psm1') -ErrorAction Stop } catch { Add-HookDependencyFailure -Name 'UxWorkflow.psm1' -ErrorRecord $_ }
}
if (Test-Path -LiteralPath (Join-Path $PSScriptRoot '../lib/ux-workflow/UxGateState.psm1') -PathType Leaf) {
    try { Import-Module (Join-Path $PSScriptRoot '../lib/ux-workflow/UxGateState.psm1') -ErrorAction Stop } catch { Add-HookDependencyFailure -Name 'UxGateState.psm1' -ErrorRecord $_ }
} else {
    try { Import-Module (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) '.claude/lib/ux-workflow/UxGateState.psm1') -ErrorAction Stop } catch { Add-HookDependencyFailure -Name 'UxGateState.psm1' -ErrorRecord $_ }
}
try { . (Join-Path $PSScriptRoot 'hook-command-scanner.ps1') } catch { Add-HookDependencyFailure -Name 'hook-command-scanner.ps1' -ErrorRecord $_ }
try { . (Join-Path $PSScriptRoot 'ux-write-boundary-command-scan.ps1') } catch { Add-HookDependencyFailure -Name 'ux-write-boundary-command-scan.ps1' -ErrorRecord $_ }
try { . (Join-Path $PSScriptRoot 'ux-write-boundary-command-structure.ps1') } catch { Add-HookDependencyFailure -Name 'ux-write-boundary-command-structure.ps1' -ErrorRecord $_ }
try { . (Join-Path $PSScriptRoot 'ux-write-boundary-policy.ps1') } catch { Add-HookDependencyFailure -Name 'ux-write-boundary-policy.ps1' -ErrorRecord $_ }
try { . (Join-Path $PSScriptRoot 'ux-write-boundary-command-words.ps1') } catch { Add-HookDependencyFailure -Name 'ux-write-boundary-command-words.ps1' -ErrorRecord $_ }
try { . (Join-Path $PSScriptRoot 'ux-write-boundary-command.ps1') } catch { Add-HookDependencyFailure -Name 'ux-write-boundary-command.ps1' -ErrorRecord $_ }

$script:UxWriteBoundaryEntryStatePath = 'artifacts/orchestration/ux-state.json'
$script:UxWriteBoundaryEntrySelectionPath = '.dev/ux/application-profile.json'
$script:UxWriteBoundaryEntrySlugPattern = '^[a-z0-9]+(?:-[a-z0-9]+)*\z'

function Get-UxWriteBoundaryEntryWorktreeState {
    <#
    .SYNOPSIS
        Return the gate state and the profile patterns of one worktree for the policy.
    .OUTPUTS
        Hashtable with StateStatus, PermittedScope, EveryGateApproved (G1 to G4 each have the
        recorded status approved), ProductionPattern, PreviewPattern, and ProfileUnreadable. The
        state file is read at most once.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param(
        [Parameter(Mandatory)] [string] $Root,
        [Parameter(Mandatory)] [scriptblock] $StateExists,
        [Parameter(Mandatory)] [scriptblock] $ByteReader,
        [AllowEmptyString()] [string] $ProfileRoot = ''
    )

    $result = @{ StateStatus = 'none'; PermittedScope = 'none'; EveryGateApproved = $false; ProductionPattern = @(); PreviewPattern = @(); ProfileUnreadable = $false }
    $statePath = $Root.TrimEnd('/', '\') + '/' + $script:UxWriteBoundaryEntryStatePath
    $present = $true
    try { $present = [bool] (& $StateExists $statePath) } catch { $present = $true }
    if (-not $present) { return $result }

    try {
        $read = Read-UxStateDocument -StatePath $statePath -ByteReader $ByteReader
        if ($null -eq $read.State) {
            $result.StateStatus = if ($read.ReasonCode -ceq 'STATE_MISSING') { 'unreadable' } else { 'invalid' }
        } else {
            $slug = $read.State['workflow_slug']
            if ($slug -isnot [string] -or $slug -cnotmatch $script:UxWriteBoundaryEntrySlugPattern) {
                $result.StateStatus = 'invalid'
            } else {
                $gateState = Get-UxGateState -State $read.State
                $gate = $gateState.Gates
                $result.PermittedScope = [string] $gateState.PermittedScope
                $result.EveryGateApproved = $gate.Count -eq 4 -and @('G1', 'G2', 'G3', 'G4' | Where-Object { $gate[$_].Status -ceq 'approved' }).Count -eq 4
                $result.StateStatus = 'active'
            }
        }
    } catch {
        $result.StateStatus = 'internal-error'
    }

    try {
        $selectionPath = $Root.TrimEnd('/', '\') + '/' + $script:UxWriteBoundaryEntrySelectionPath
        # The shipped profiles lie beside the loaded library, whichever copy of it this runtime imported.
        $shipped = if ([string]::IsNullOrEmpty($ProfileRoot)) { Join-Path (Get-Module -Name UxWorkflow | Select-Object -First 1).ModuleBase 'profiles' } else { $ProfileRoot }
        $selected = Get-UxApplicationProfile -SelectionPath $selectionPath -ProfileRoot $shipped -ByteReader $ByteReader
        if ($selected.Found) {
            $result.ProductionPattern = @($selected.Profile.production_paths)
            $result.PreviewPattern = @($selected.Profile.preview_paths)
        } else {
            $result.ProfileUnreadable = $true
        }
    } catch {
        $result.ProfileUnreadable = $true
    }
    return $result
}

function Resolve-UxWriteBoundaryEntryStoreOperand {
    <#
    .SYNOPSIS
        Resolve the operand of an unresolvable record, or a word of the blind texts, and test it against the receipt store root.
    .DESCRIPTION
        The operand is resolved against the envelope cwd and the profile path with no directory
        change. When the store root holds a blank or a tab, the blind texts split a path under it,
        so a resolved path equal to the part of the store root before the blank is the store root.
    .OUTPUTS
        PSCustomObject with Path (the absolute path, or empty) and InStore (the path is the store root or under it).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [AllowNull()] [AllowEmptyString()] [string] $Operand,
        [AllowNull()] [AllowEmptyString()] [string] $Cwd,
        [AllowNull()] [AllowEmptyString()] [string] $ProfilePath,
        [AllowNull()] [AllowEmptyString()] [string] $StoreRoot
    )

    $path = ''
    if (-not [string]::IsNullOrEmpty($Operand)) {
        $resolved = Resolve-UxWriteBoundaryCommandOperand -Operand $Operand -Cwd $Cwd -ProfilePath $ProfilePath -AfterDirectoryChange $false
        $path = Resolve-UxWriteBoundaryPathText -Path ([string] $resolved.Path)
    }
    $store = Resolve-UxWriteBoundaryPathText -Path $StoreRoot
    if ($path.Length -eq 0 -or $store.Length -eq 0) { return [pscustomobject]@{ Path = $path; InStore = $false } }
    $blank = $store.IndexOfAny([char[]] @(' ', "`t"))
    if ($blank -gt 0 -and [string]::Equals($path, $store.Substring(0, $blank), [System.StringComparison]::Ordinal)) { $path = $store }
    $inStore = [string]::Equals($path, $store, [System.StringComparison]::Ordinal) -or $path.StartsWith($store + '/', [System.StringComparison]::Ordinal)
    return [pscustomobject]@{ Path = $path; InStore = $inStore }
}

function Test-UxWriteBoundaryEntryStoreNamed {
    <#
    .SYNOPSIS
        Return true when a command text names the folder that holds the receipt store (issue #1386).
    .DESCRIPTION
        The name is the parent folder of the store root. Line continuations and quotes are removed,
        and two forms are tested: each backslash as a forward slash, and each backslash removed. The
        name matches with no letter, digit, dot, underscore, or hyphen directly before or after it. It
        also matches directly after a plain variable reference, which can end with a slash.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [AllowNull()] [AllowEmptyString()] [string] $CommandText,
        [AllowNull()] [AllowEmptyString()] [string] $StoreRoot
    )

    $segment = @((Resolve-UxWriteBoundaryPathText -Path $StoreRoot).Split('/') | Where-Object { $_.Length -gt 0 })
    if ($segment.Count -lt 2) { return $false }
    $pattern = '(?:(?<![\p{L}\p{Nd}._-])|(?<=\$[\p{L}\p{Nd}_]+))' + [regex]::Escape($segment[-2]) + '(?![\p{L}\p{Nd}._-])'
    $text = ([string] $CommandText) -creplace '\\\r?\n', '' -creplace '["'']', ''
    return (($text.Replace('\', '/') -cmatch $pattern) -or ($text.Replace('\', '') -cmatch $pattern))
}

function Test-UxWriteBoundaryEntryStoreCwd {
    <#
    .SYNOPSIS
        Return true when a working directory is the parent folder of the receipt store or a folder below it (issue #1386).
    .DESCRIPTION
        Both paths are resolved in the text only, and whole segments are compared with letter case.
        An empty working directory, an empty store root, and a store root with fewer than two
        segments give false.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [AllowNull()] [AllowEmptyString()] [string] $Cwd,
        [AllowNull()] [AllowEmptyString()] [string] $StoreRoot
    )

    $folder = Resolve-UxWriteBoundaryPathText -Path $Cwd
    $store = Resolve-UxWriteBoundaryPathText -Path $StoreRoot
    $cut = $store.LastIndexOf('/')
    if ($folder.Length -eq 0 -or $cut -lt 1) { return $false }
    return ($folder + '/').StartsWith($store.Substring(0, $cut + 1), [System.StringComparison]::Ordinal)
}

function Get-UxWriteBoundaryEntryTarget {
    <#
    .SYNOPSIS
        Return the targets of one tool call, before worktree resolution.
    .OUTPUTS
        PSCustomObject with Target (hashtables with Path, AbsolutePath, DirectoryCandidate, and,
        for a target that cannot be derived, ForcedCode) and Uncovered (the recognized uncovered forms).
        The targets of unresolvable records under the receipt store root stand after the exact
        targets and before the other unresolvable targets.
    .PARAMETER StoreRoot
        The receipt store root, or empty when it is unknown; an operand of an unresolvable record
        is resolved against it.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [object] $Payload,
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $Cwd,
        [AllowNull()] [AllowEmptyString()] [string] $ProfilePath,
        [AllowNull()] [AllowEmptyString()] [string] $StoreRoot
    )

    $code = $script:UxWriteBoundaryReasonCode
    $target = [System.Collections.Generic.List[hashtable]]::new()
    $uncovered = @()
    if ([string] $Payload.tool_name -cin @('Bash', 'shell_command')) {
        $command = [string] $Payload.tool_input.command
        if (-not [string]::IsNullOrWhiteSpace($command)) {
            $parsed = Get-UxWriteBoundaryCommandTarget -CommandText $command -Cwd $Cwd -ProfilePath $ProfilePath
            foreach ($item in @($parsed.Target)) {
                $target.Add(@{ Path = [string] $item.Operand; AbsolutePath = [string] $item.Path; DirectoryCandidate = [bool] $item.DirectoryCandidate })
            }
            # Rule S: the operand of an unresolvable record, and each word of the blind texts, is resolved against the receipt store.
            $storeTarget = [System.Collections.Generic.List[hashtable]]::new()
            $otherTarget = [System.Collections.Generic.List[hashtable]]::new()
            $operandList = @($parsed.Unresolvable | ForEach-Object { [string] $_.Operand })
            foreach ($item in @($parsed.Unresolvable)) {
                $label = if ([string]::IsNullOrEmpty([string] $item.Operand)) { "$($item.Command) operand ($($item.Kind))" } else { [string] $item.Operand }
                $absolute = Resolve-UxWriteBoundaryEntryStoreOperand -Operand ([string] $item.Operand) -Cwd $Cwd -ProfilePath $ProfilePath -StoreRoot $StoreRoot
                $entry = @{ Path = $label; AbsolutePath = $absolute.Path; ForcedCode = $code.TargetNotDerivable }
                if ($absolute.InStore) { $storeTarget.Add($entry) } else { $otherTarget.Add($entry) }
            }
            if ($operandList.Count -gt 0 -and $null -ne $parsed.PSObject.Properties['Word']) {
                foreach ($word in @($parsed.Word | Where-Object { $operandList -cnotcontains $_ })) {
                    $absolute = Resolve-UxWriteBoundaryEntryStoreOperand -Operand ([string] $word) -Cwd $Cwd -ProfilePath $ProfilePath -StoreRoot $StoreRoot
                    if ($absolute.InStore) { $storeTarget.Add(@{ Path = [string] $word; AbsolutePath = $absolute.Path; ForcedCode = $code.TargetNotDerivable }) }
                }
            }
            # An operand that cannot be derived is a store write in every state when the text names the store folder,
            # or when the working directory is that folder or lies below it (issue #1386).
            if ($operandList.Count -gt 0 -and $storeTarget.Count -eq 0) {
                $entry = @{ Path = ''; AbsolutePath = $StoreRoot; ForcedCode = $code.TargetNotDerivable }
                if (Test-UxWriteBoundaryEntryStoreNamed -CommandText $command -StoreRoot $StoreRoot) {
                    $entry.Path = 'the receipt store named in the command text'
                } elseif (Test-UxWriteBoundaryEntryStoreCwd -Cwd $Cwd -StoreRoot $StoreRoot) {
                    $entry.Path = 'the receipt store of the working directory'
                }
                if ($entry.Path) { $storeTarget.Add($entry) }
            }
            $target.AddRange($storeTarget)
            $target.AddRange($otherTarget)
            $uncovered = @($parsed.Uncovered)
        }
    } else {
        # apply_patch, Edit, and Write: every touched file and both sides of a rename; a relative path resolves against the envelope cwd.
        $seen = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
        foreach ($record in @(ConvertTo-CodexFileEditInput -Payload $Payload)) {
            foreach ($value in [string] $record.source_path, [string] $record.file_path) {
                if ([string]::IsNullOrWhiteSpace($value) -or -not $seen.Add($value)) { continue }
                $absolute = if ($value -cmatch '^(/|\\|[A-Za-z]:)') { $value } else { $Cwd.TrimEnd('/', '\') + '/' + $value }
                $target.Add(@{ Path = $value; AbsolutePath = $absolute; DirectoryCandidate = $false })
            }
        }
    }
    return [pscustomobject]@{ Target = $target.ToArray(); Uncovered = $uncovered }
}

function Invoke-UxWriteBoundaryDecision {
    <#
    .SYNOPSIS
        Decide one parsed PreToolUse envelope and return the hook output object, or null for no output.
    .PARAMETER Payload
        The envelope returned by ConvertFrom-CodexPreToolUsePayload.
    .PARAMETER SessionRoot
        The session root; the fallback worktree and the worktree of a target that cannot be derived.
    .PARAMETER StateExists
        Scriptblock that takes a state path and returns true when a file exists there.
    .PARAMETER ByteReader
        Scriptblock that takes a path and returns its raw bytes, or null when it is unreadable.
    .PARAMETER WorktreeListInvoker
        Scriptblock passed to Resolve-HookTargetWorktree; its default lists the git worktrees.
    .PARAMETER ProfileResolver
        Scriptblock that returns the user profile path.
    .PARAMETER ProfileRoot
        The folder that holds the shipped application profiles; by default the profiles folder beside the loaded library.
    .OUTPUTS
        An ordered dictionary with hookSpecificOutput (a deny decision, or context text), or null.
    #>
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param(
        [Parameter(Mandatory)] [AllowNull()] [object] $Payload,
        [Parameter(Mandatory)] [string] $SessionRoot,
        [scriptblock] $StateExists = { param($Path) Test-Path -LiteralPath $Path -PathType Leaf },
        [scriptblock] $ByteReader = { param($Path) try { return , [System.IO.File]::ReadAllBytes($Path) } catch { return $null } },
        [scriptblock] $WorktreeListInvoker,
        [scriptblock] $ProfileResolver = { [System.Environment]::GetFolderPath([System.Environment+SpecialFolder]::UserProfile) },
        [string] $ProfileRoot = ''
    )

    $dependencyDecision = Get-HookDependencyFailureDecision -HookEvent PreToolUse -ReasonPrefix 'UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_INTERNAL_ERROR:'
    if ($null -ne $dependencyDecision) { return $dependencyDecision }

    $session = (Resolve-UxWriteBoundaryPathText -Path $SessionRoot)
    $stateCache = @{}
    $stateArgument = @{ StateExists = $StateExists; ByteReader = $ByteReader; ProfileRoot = $ProfileRoot }
    $decision = $null
    $uncovered = @()
    try {
        $cwd = if (-not [string]::IsNullOrWhiteSpace([string] $Payload.cwd)) { [string] $Payload.cwd } else { $SessionRoot }

        $profilePath = ''
        $storeRoot = ''
        try { $profilePath = [string] (& $ProfileResolver) } catch { $profilePath = '' }
        try { $storeRoot = [string] (Get-UxApprovalReceiptStoreRoot -RepositoryRoot $SessionRoot -ProfileResolver $ProfileResolver) } catch { $storeRoot = '' }

        $extracted = Get-UxWriteBoundaryEntryTarget -Payload $Payload -Cwd $cwd -ProfilePath $profilePath -StoreRoot $storeRoot
        $uncovered = @($extracted.Uncovered)
        $decisionList = [System.Collections.Generic.List[object]]::new()
        foreach ($target in @($extracted.Target)) {
            $root = $session
            if (-not $target.ContainsKey('ForcedCode')) {
                $target.AbsolutePath = Resolve-UxWriteBoundaryPathText -Path $target.AbsolutePath
                $resolveArgument = @{ SessionRoot = $SessionRoot; FilePath = @($target.AbsolutePath) }
                if ($null -ne $WorktreeListInvoker) { $resolveArgument.WorktreeListInvoker = $WorktreeListInvoker }
                $resolvedRoot = (Resolve-HookTargetWorktree @resolveArgument).WorktreeRoot
                if (-not [string]::IsNullOrWhiteSpace($resolvedRoot)) { $root = Resolve-UxWriteBoundaryPathText -Path $resolvedRoot }
                if ([string]::Equals($target.AbsolutePath, $root, [System.StringComparison]::Ordinal)) {
                    $target.RelativePath = ''; $target.OutsideRoot = $false
                } elseif ($target.AbsolutePath.StartsWith($root + '/', [System.StringComparison]::Ordinal)) {
                    $target.RelativePath = $target.AbsolutePath.Substring($root.Length + 1); $target.OutsideRoot = $false
                } else {
                    $target.RelativePath = ''; $target.OutsideRoot = $true
                }
            }
            if (-not $stateCache.ContainsKey($root)) { $stateCache[$root] = Get-UxWriteBoundaryEntryWorktreeState -Root $root @stateArgument }
            $state = $stateCache[$root]
            $policyArgument = @{
                Target = @($target); StateStatus = $state.StateStatus; PermittedScope = $state.PermittedScope; StoreRoot = $storeRoot
                ProductionPattern = $state.ProductionPattern; PreviewPattern = $state.PreviewPattern; ProfileUnreadable = $state.ProfileUnreadable
                EveryGateApproved = $state.EveryGateApproved
            }
            $decisionList.Add((Get-UxWriteBoundaryDecision @policyArgument))
        }
        $decision = Join-UxWriteBoundaryDecision -Decision $decisionList.ToArray()
    } catch {
        # A run-time error denies while a run is active in the session-root worktree, and is silent otherwise.
        $active = $true
        try { $active = [bool] (& $StateExists ($session + '/' + $script:UxWriteBoundaryEntryStatePath)) } catch { $active = $true }
        if (-not $active) { return $null }
        $decision = Get-UxWriteBoundaryDecision -EveryGateApproved:$false -StateStatus 'internal-error' -Target @(@{ Path = 'the tool call'; AbsolutePath = ''; ForcedCode = $script:UxWriteBoundaryReasonCode.InternalError })
    }

    if ($decision.Decision -ceq 'deny') {
        return [ordered]@{ hookSpecificOutput = [ordered]@{ hookEventName = 'PreToolUse'; permissionDecision = 'deny'; permissionDecisionReason = $decision.Reason } }
    }
    if ($uncovered.Count -gt 0) {
        if (-not $stateCache.ContainsKey($session)) { $stateCache[$session] = Get-UxWriteBoundaryEntryWorktreeState -Root $session @stateArgument }
        if ($stateCache[$session].StateStatus -cne 'none') {
            $form = @($uncovered | ForEach-Object { "$($_.Form) ($($_.Text))" }) -join '; '
            $text = "UX_WRITE_BOUNDARY_UNCOVERED: the write boundary does not cover this command form while a UX run is active: $form. Record the event in the run record."
            return [ordered]@{ hookSpecificOutput = [ordered]@{ hookEventName = 'PreToolUse'; additionalContext = $text } }
        }
    }
    return $null
}

function Invoke-UxWriteBoundaryHook {
    <#
    .SYNOPSIS
        Run the hook for one raw stdin text and return the exit code, the stdout text, and the stderr text.
    .PARAMETER PayloadRaw
        The raw stdin text. Empty text, invalid JSON, and a missing or null tool_input give exit 2.
    .PARAMETER DecisionArgument
        Further arguments of Invoke-UxWriteBoundaryDecision (the seams).
    .OUTPUTS
        PSCustomObject with ExitCode, Stdout, and Stderr. A deny is exit 2 with the reason in Stderr.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [AllowNull()] [AllowEmptyString()] [string] $PayloadRaw,
        [Parameter(Mandatory)] [string] $SessionRoot,
        [hashtable] $DecisionArgument = @{}
    )

    try {
        $payload = ConvertFrom-CodexPreToolUsePayload -PayloadRaw $PayloadRaw -HookName 'enforce-ux-write-boundary'
    } catch {
        return [pscustomobject]@{ ExitCode = 2; Stdout = ''; Stderr = "UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_INTERNAL_ERROR: $_" }
    }
    $output = Invoke-UxWriteBoundaryDecision -Payload $payload -SessionRoot $SessionRoot @DecisionArgument
    if ($null -eq $output) { return [pscustomobject]@{ ExitCode = 0; Stdout = ''; Stderr = '' } }
    if ([string] $output.hookSpecificOutput['permissionDecision'] -ceq 'deny') {
        return [pscustomobject]@{ ExitCode = 2; Stdout = ''; Stderr = [string] $output.hookSpecificOutput['permissionDecisionReason'] }
    }
    return [pscustomobject]@{ ExitCode = 0; Stdout = ($output | ConvertTo-Json -Compress -Depth 5); Stderr = '' }
}

# Guard allows dot-sourcing in tests without executing the entrypoint.
if ($MyInvocation.InvocationName -eq '.') {
    return
}
if ($script:HookDependencyGuardLoadFailed) { [Console]::Error.WriteLine('UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_INTERNAL_ERROR: hook-dependency-guard.ps1 failed to load; the gate fails closed.'); exit 2 }
$dependencyDecision = Get-HookDependencyFailureDecision -HookEvent PreToolUse -ReasonPrefix 'UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_INTERNAL_ERROR:'
if ($null -ne $dependencyDecision) { $dependencyDecision | ConvertTo-Json -Compress -Depth 5 | Write-Output; exit 0 }

$uxWriteBoundaryResult = Invoke-UxWriteBoundaryHook -PayloadRaw ([Console]::In.ReadToEnd()) -SessionRoot (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent)
if ($uxWriteBoundaryResult.Stdout) { [Console]::Out.WriteLine($uxWriteBoundaryResult.Stdout) }
if ($uxWriteBoundaryResult.Stderr) { [Console]::Error.WriteLine($uxWriteBoundaryResult.Stderr) }
exit ([int] $uxWriteBoundaryResult.ExitCode)
