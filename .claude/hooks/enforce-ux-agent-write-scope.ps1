<#
.SYNOPSIS
    PreToolUse hook that restricts the writes and shell calls of the three UX agents (issue #1328).

.DESCRIPTION
    Registered on the matcher Write|Edit|MultiEdit|NotebookEdit|Bash. The hook acts only when the
    payload agent_type is ux-brief-facilitator, ux-designer, or ux-reviewer. It limits which role
    may write a file; enforce-ux-write-boundary.ps1 limits when application code may change.

    Rules, in the order in which they are evaluated:
      U6  a dependency of the hook failed to load: deny every call (fail closed); a dependency that
          fails while a call of a UX agent is evaluated denies that call;
      U0  no agent_type, or another agent type: no output, before tool_input is read;
      U1  ux-reviewer and Bash: deny;
      U3  a file tool and a protected target: deny;
      U2  ux-reviewer, a file tool, and a target outside .dev/ux/<workflow-slug>/review/: deny;
      U4  ux-brief-facilitator or ux-designer, and a Bash text that names ux-state.json, a path
          with a segment 'approvals', or the receipt store, also as a relative name: deny;
      U5  any other call: no output, other hooks decide.

    Protected paths: every file under .dev/ux/<workflow-slug>/approvals/, the run state
    artifacts/orchestration/ux-state.json, and the receipt store. When the store root cannot be
    derived, a call that reaches the store check is denied.

    U2 compares ordinally and case-sensitively on forward-slash paths. U3 compares the fixed segments
    of an approval path and of the run state on forward-slash paths without regard to letter case,
    and one or more trailing dots of such a segment are accepted, because Windows ignores both. The
    receipt-store comparison of U3 is ordinal and case-sensitive. U3 judges the resolved path, so a
    '..' segment cannot hide a protected file, and it finds a protected path below any folder, so a
    record of another worktree is protected as well. U2 judges the path as written: a '..', '.', or
    empty segment lies outside the findings path. Resolution is lexical and follows no link.

    U4 judges the command text as written, before '.' and '..' segments are collapsed, because a
    command can change the directory and then use a relative name. Quotes and backslash line
    continuations are removed first. The two names compare without regard to letter case, and one
    backslash before any character of a name is accepted. A name counts only when no word character,
    '.', or '-' stands directly before it and no word character or '-' follows it, directly or after
    dots. One or more trailing dots therefore end the name, because Windows removes a trailing dot of
    a path segment, and 'approvals.md' stays another name. Directly after a one-letter option such as
    -C a name counts as well. No command form that names such a file is admitted; the agents read
    with Read.

.NOTES
    U4 reads literal text only. These forms stay outside it, as decisions D14 and D18 state for the
    other command readers: globs, brace lists, variables, and names built at run time.

    U4 has two consequences. A text that names an 'approvals' segment elsewhere, for example under
    evidence/, is denied, although U3 admits the file write. A workflow slug that is exactly
    'approvals' is not usable with the capture command.

    The repository root comes from the seam Get-UxAgentWriteScopeRepositoryRoot (payload cwd) and the
    store root from the seam Get-UxAgentWriteScopeStoreRoot (injectable profile resolver).
    Byte-identical bundled mirror at
    extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-ux-agent-write-scope.ps1.
#>
[CmdletBinding()]
param()
$script:HookDependencyGuardLoadFailed = $false; try { . (Join-Path $PSScriptRoot 'hook-dependency-guard.ps1') } catch { $script:HookDependencyGuardLoadFailed = $true }
try { Import-Module (Join-Path $PSScriptRoot '../lib/hook-payload/HookPayload.psm1') -ErrorAction Stop } catch { Add-HookDependencyFailure -Name 'HookPayload.psm1' -ErrorRecord $_ }
try { Import-Module (Join-Path $PSScriptRoot '../lib/ux-approval/UxApprovalReceipt.psm1') -ErrorAction Stop } catch { Add-HookDependencyFailure -Name 'UxApprovalReceipt.psm1' -ErrorRecord $_ }

$script:UxAgentWriteScopeReviewer = 'ux-reviewer'
$script:UxAgentWriteScopeAgents = @('ux-brief-facilitator', 'ux-designer', $script:UxAgentWriteScopeReviewer)
$script:UxAgentWriteScopeFileTools = @('Write', 'Edit', 'MultiEdit', 'NotebookEdit')
$script:UxAgentWriteScopeDependencyPrefix = 'UX_AGENT_WRITE_SCOPE_BLOCKED: rule U6 -'
# The shell removes one backslash before any character, so each character of a name may follow one.
$script:UxAgentWriteScopeProtectedName = '(?:(?<![\w.-])|(?<=(?<![\w.-])-[a-z]))(?:{0})(?!\.*[\w-])' -f (@('ux-state.json', 'approvals' | ForEach-Object { @($_.ToCharArray() | ForEach-Object { '\\?' + [regex]::Escape([string] $_) }) -join '' }) -join '|')
# Fixed segments of a protected path in any letter case, each with the trailing dots that Windows removes.
$script:UxAgentWriteScopeProtectedPath = '/\.dev\.*/ux\.*/[^/]+/approvals\.*/|/artifacts\.*/orchestration\.*/ux-state\.json\.*$'

function Get-UxAgentWriteScopeRepositoryRoot {
    <#
    .SYNOPSIS
        Root seam: returns the payload cwd, or the current location when the payload carries none.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] [object] $HookInput)

    $cwd = [string](Get-ClaudeHookEnvelopeValue -Envelope $HookInput -Name 'cwd')
    if ([string]::IsNullOrWhiteSpace($cwd)) { return (Get-Location).ProviderPath }
    return $cwd
}

function Get-UxAgentWriteScopeStoreRoot {
    <#
    .SYNOPSIS
        Store seam: returns the receipt store root in forward-slash form, or $null when it cannot be derived.
    .PARAMETER ProfileResolver
        Scriptblock that returns the user profile path; the library default applies when it is absent.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [string] $RepositoryRoot, [AllowNull()] [scriptblock] $ProfileResolver)

    $argument = @{ RepositoryRoot = $RepositoryRoot }
    if ($null -ne $ProfileResolver) { $argument['ProfileResolver'] = $ProfileResolver }
    try { $root = [string](Get-UxApprovalReceiptStoreRoot @argument) } catch { return $null }
    if ([string]::IsNullOrWhiteSpace($root)) { return $null }
    return $root.Replace('\', '/').TrimEnd('/')
}

function Get-UxAgentWriteScopeDenyDecision {
    # Builds the PreToolUse deny decision for one rule.
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param([Parameter(Mandatory)] [string] $Rule, [Parameter(Mandatory)] [string] $Detail)

    return [ordered]@{
        hookSpecificOutput = [ordered]@{
            hookEventName            = 'PreToolUse'
            permissionDecision       = 'deny'
            permissionDecisionReason = "UX_AGENT_WRITE_SCOPE_BLOCKED: rule $Rule - $Detail"
        }
    }
}

function Resolve-UxAgentWriteScopeTarget {
    <#
    .SYNOPSIS
        Returns the absolute forward-slash form of a target, with '.', '..', and empty segments resolved lexically.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [string] $Target, [Parameter(Mandatory)] [string] $RepositoryRoot)

    $text = $Target.Replace('\', '/')
    if ($text -notmatch '^(/|[A-Za-z]:/)') { $text = $RepositoryRoot.Replace('\', '/') + '/' + $text }
    $kept = [System.Collections.Generic.List[string]]::new()
    foreach ($segment in $text.Split('/')) {
        if ($segment -in '', '.') { continue }
        if ($segment -cne '..') { $kept.Add($segment) } elseif ($kept.Count -gt 0) { $kept.RemoveAt($kept.Count - 1) }
    }
    return $(if ($text.StartsWith('/')) { '/' } else { '' }) + ($kept -join '/')
}

function Get-UxAgentWriteScopeReviewerShellDecision {
    # Rule U1: ux-reviewer runs no shell command.
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param([Parameter(Mandatory)] [string] $Agent, [Parameter(Mandatory)] [string] $ToolName)

    if ($Agent -cne $script:UxAgentWriteScopeReviewer -or $ToolName -cne 'Bash') { return $null }
    return Get-UxAgentWriteScopeDenyDecision -Rule 'U1' -Detail 'ux-reviewer may not run Bash; it reads with Read, Grep, and Glob, and writes findings with Write.'
}

function Get-UxAgentWriteScopeProtectedTargetDecision {
    # Rule U3: no UX agent writes an approval record, the run state, or the receipt store.
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param([Parameter(Mandatory)] [string] $Agent, [Parameter(Mandatory)] [string] $Target, [Parameter(Mandatory)] [string] $RepositoryRoot, [AllowNull()] [scriptblock] $ProfileResolver)

    $resolved = Resolve-UxAgentWriteScopeTarget -Target $Target -RepositoryRoot $RepositoryRoot
    if ([regex]::IsMatch($resolved, $script:UxAgentWriteScopeProtectedPath, 'IgnoreCase, CultureInvariant')) {
        return Get-UxAgentWriteScopeDenyDecision -Rule 'U3' -Detail "$Agent may not write '$Target'; only the ux-orchestrate coordinator writes approval records and the run state."
    }
    $store = Get-UxAgentWriteScopeStoreRoot -RepositoryRoot $RepositoryRoot -ProfileResolver $ProfileResolver
    if (-not $store) { return Get-UxAgentWriteScopeDenyDecision -Rule 'U3' -Detail "the receipt store root could not be derived, so the write of $Agent to '$Target' cannot be checked; the gate fails closed." }
    # A file tool may expand a leading '~/', so that spelling is compared under the profile of the store.
    $storeRoot = Resolve-UxAgentWriteScopeTarget -Target $store -RepositoryRoot $RepositoryRoot
    if ($Target.Replace('\', '/').StartsWith('~/', [System.StringComparison]::Ordinal)) { $resolved = Resolve-UxAgentWriteScopeTarget -Target ($storeRoot + '/../../' + $Target.Substring(2)) -RepositoryRoot $RepositoryRoot }
    if (($resolved + '/').StartsWith($storeRoot + '/', [System.StringComparison]::Ordinal)) {
        return Get-UxAgentWriteScopeDenyDecision -Rule 'U3' -Detail "$Agent may not write '$Target' in the receipt store; only the typed /ux-approve command of the owner creates a receipt."
    }
    return $null
}

function Get-UxAgentWriteScopeFindingsDecision {
    # Rule U2: ux-reviewer writes only below .dev/ux/<workflow-slug>/review/, judged on the path as written.
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param([Parameter(Mandatory)] [string] $Agent, [AllowEmptyString()] [string] $Target, [Parameter(Mandatory)] [string] $RepositoryRoot)

    if ($Agent -cne $script:UxAgentWriteScopeReviewer) { return $null }
    if ([string]::IsNullOrWhiteSpace($Target)) { return Get-UxAgentWriteScopeDenyDecision -Rule 'U2' -Detail 'the ux-reviewer write names no target path, so the hook cannot place it in the findings path.' }
    $relative = $Target.Replace('\', '/')
    $prefix = $RepositoryRoot.Replace('\', '/').TrimEnd('/') + '/'
    if ($relative.StartsWith($prefix, [System.StringComparison]::Ordinal)) { $relative = $relative.Substring($prefix.Length) }
    $segment = $relative.Split('/')
    $irregular = @($segment | Where-Object { $_ -in '', '.', '..' }).Count -gt 0
    if (-not $irregular -and $relative -cmatch '^\.dev/ux/[^/]+/review/') { return $null }
    return Get-UxAgentWriteScopeDenyDecision -Rule 'U2' -Detail "ux-reviewer may write only files below .dev/ux/<workflow-slug>/review/; '$Target' is outside that path."
}

function Get-UxAgentWriteScopeCommandDecision {
    # Rule U4: a shell command of the facilitator or the designer names no protected file as literal text.
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param([Parameter(Mandatory)] [string] $Agent, [AllowEmptyString()] [string] $Command, [Parameter(Mandatory)] [string] $RepositoryRoot, [AllowNull()] [scriptblock] $ProfileResolver)

    # The names are judged before the segments are collapsed, which would drop the name in 'approvals/../x'.
    $written = $Command -replace '[''"]', '' -replace '\\\r?\n', ''
    if ([regex]::IsMatch($written, $script:UxAgentWriteScopeProtectedName, 'IgnoreCase, CultureInvariant')) {
        return Get-UxAgentWriteScopeDenyDecision -Rule 'U4' -Detail "the Bash command of $Agent names an approval record or the run state; only the ux-orchestrate coordinator writes these files."
    }
    $store = Get-UxAgentWriteScopeStoreRoot -RepositoryRoot $RepositoryRoot -ProfileResolver $ProfileResolver
    if (-not $store) { return Get-UxAgentWriteScopeDenyDecision -Rule 'U4' -Detail "the receipt store root could not be derived, so the Bash command of $Agent cannot be checked; the gate fails closed." }
    # Quotes inside a path, repeated slashes, and '.' and '..' segments spell the same path.
    $text = (($Command -replace '[''"]', '').Replace('\', '/') -replace '/(\./)+', '/') -replace '/{2,}', '/'
    do { $before = $text; $text = $text -creplace '(?<![^\s=;|&<>()/])(?!\.\.?/)[^\s=;|&<>()/]+/\.\./', '' } while ($text -cne $before)
    # The absolute root and its '~/' spelling both end in the last two segments of the root.
    if ($text.Contains($store.Split('/')[-2..-1] -join '/')) {
        return Get-UxAgentWriteScopeDenyDecision -Rule 'U4' -Detail "the Bash command of $Agent names the receipt store; only the typed /ux-approve command of the owner creates a receipt."
    }
    return $null
}

function Invoke-UxAgentWriteScopeDecision {
    <#
    .SYNOPSIS
        Parses the PreToolUse envelope and returns a deny decision for a UX agent, or $null for no output.
    .PARAMETER HookInputRaw
        The raw PreToolUse envelope JSON acquired by Read-ClaudeHookRawPayload.
    .PARAMETER ProfileResolver
        Scriptblock that returns the user profile path of the receipt store.
    .OUTPUTS
        System.Collections.Specialized.OrderedDictionary or $null.
    #>
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param([AllowNull()] [AllowEmptyString()] [string] $HookInputRaw, [AllowNull()] [scriptblock] $ProfileResolver)

    $dependencyDecision = Get-HookDependencyFailureDecision -HookEvent PreToolUse -ReasonPrefix $script:UxAgentWriteScopeDependencyPrefix
    if ($null -ne $dependencyDecision) { return $dependencyDecision }

    $parsed = ConvertFrom-ClaudeHookEnvelope -Raw $HookInputRaw
    $hookInput = if ($parsed.IsValid) { $parsed.Value } else { $null }
    $agent = [string](Get-ClaudeHookEnvelopeValue -Envelope $hookInput -Name 'agent_type')
    if ($script:UxAgentWriteScopeAgents -cnotcontains $agent) { return $null }

    $toolName = [string](Get-ClaudeHookEnvelopeValue -Envelope $hookInput -Name 'tool_name')
    if ($toolName -cne 'Bash' -and $script:UxAgentWriteScopeFileTools -cnotcontains $toolName) { return $null }
    $decision = Get-UxAgentWriteScopeReviewerShellDecision -Agent $agent -ToolName $toolName
    if ($null -ne $decision) { return $decision }

    try {
        $toolInput = (Get-ClaudeHookToolInput -Envelope $hookInput).Value
        $shared = @{ Agent = $agent; RepositoryRoot = (Get-UxAgentWriteScopeRepositoryRoot -HookInput $hookInput) }
        if ($toolName -ceq 'Bash') {
            return Get-UxAgentWriteScopeCommandDecision @shared -Command (Get-ClaudeHookToolInputString -ToolInput $toolInput -Name 'command') -ProfileResolver $ProfileResolver
        }
        # Each tool writes the one path that its own key names, so another key is not read in its place.
        $target = Get-ClaudeHookToolInputString -ToolInput $toolInput -Name $(if ($toolName -ceq 'NotebookEdit') { 'notebook_path' } else { 'file_path' })
        if (-not [string]::IsNullOrWhiteSpace($target)) {
            $decision = Get-UxAgentWriteScopeProtectedTargetDecision @shared -Target $target -ProfileResolver $ProfileResolver
            if ($null -ne $decision) { return $decision }
        }
        return Get-UxAgentWriteScopeFindingsDecision @shared -Target $target
    } catch {
        # An uncaught error would end the hook without a decision, which lets the call run.
        return Get-UxAgentWriteScopeDenyDecision -Rule 'U6' -Detail "the call of $agent could not be evaluated ($($_.Exception.Message)); the gate fails closed."
    }
}

# Guard allows dot-sourcing in tests without executing the entrypoint.
if ($MyInvocation.InvocationName -eq '.') {
    return
}
if ($script:HookDependencyGuardLoadFailed) { [Console]::Error.WriteLine("$script:UxAgentWriteScopeDependencyPrefix hook-dependency-guard.ps1 failed to load; the gate fails closed."); exit 2 }
$dependencyDecision = Get-HookDependencyFailureDecision -HookEvent PreToolUse -ReasonPrefix $script:UxAgentWriteScopeDependencyPrefix
if ($null -ne $dependencyDecision) { $dependencyDecision | ConvertTo-Json -Compress -Depth 5 | Write-Output; exit 0 }

$decision = Invoke-UxAgentWriteScopeDecision -HookInputRaw (Read-ClaudeHookRawPayload)
if ($null -ne $decision) { $decision | ConvertTo-Json -Compress -Depth 5 | Write-Output }
exit 0
