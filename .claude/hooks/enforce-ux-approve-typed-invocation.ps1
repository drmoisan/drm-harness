<#
.SYNOPSIS
    Claude PreToolUse hook that denies a model-initiated Skill call of ux-approve (issue #1327, DD-13).

.DESCRIPTION
    A typed /ux-approve does not pass through PreToolUse: it fires UserPromptExpansion, where the
    capture hook writes the approval receipt. A PreToolUse event of the Skill tool therefore means
    that the model called the skill. This hook denies that call, so the command is reachable only
    through the typed path.

    The frontmatter key disable-model-invocation: true of the ux-approve skill is the first
    control. This hook is the second.

    Rule: the skill name is read from tool_input.skill. Surrounding whitespace is removed, then one
    leading /, then every character up to and including the last : (a plugin qualifier). The call
    is denied when tool_name is Skill and the normalized name equals ux-approve by ordinal
    comparison that ignores case. The deny does not depend on tool_input.args, on agent_id, or on
    any file. The deny is the PreToolUse deny decision JSON with exit 0, and its reason starts with
    UX_APPROVE_MODEL_INVOCATION_BLOCKED:.

    Every other envelope gives no output and exit 0: another skill name, a tool_name other than
    Skill, an absent tool_input, and a skill field that is absent, empty, or not a string. A
    run-time error after a clean load also gives no output. A dependency that fails to load denies.

    Limit statement (DD-12): the receipt prevents fabrication by assertion.
    It is not cryptographic authentication.
    A process that writes the store directly is not prevented.
    The controls are policy-level.

.NOTES
    Compatible with PowerShell 7+. The hook reads no file and no environment variable, and writes
    nothing. There is no Codex twin: Codex has no skill tool event for such a hook to match.
#>
[CmdletBinding()]
param()
$script:HookDependencyGuardLoadFailed = $false; try { . (Join-Path $PSScriptRoot 'hook-dependency-guard.ps1') } catch { $script:HookDependencyGuardLoadFailed = $true }

try { Import-Module (Join-Path $PSScriptRoot '../lib/hook-payload/HookPayload.psm1') -ErrorAction Stop } catch { Add-HookDependencyFailure -Name 'HookPayload.psm1' -ErrorRecord $_ }

function Invoke-UxApproveTypedInvocationDecision {
    <#
    .SYNOPSIS
        Decide one PreToolUse envelope and return the deny decision, or null for no output.
    .PARAMETER PayloadRaw
        The raw envelope text.
    .OUTPUTS
        An ordered dictionary with hookSpecificOutput (the deny decision), or null.
    #>
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param(
        [Parameter(Mandatory)] [AllowNull()] [AllowEmptyString()] [string] $PayloadRaw
    )

    $dependencyDecision = Get-HookDependencyFailureDecision -HookEvent PreToolUse -ReasonPrefix 'UX_APPROVE_MODEL_INVOCATION_BLOCKED:'
    if ($null -ne $dependencyDecision) { return $dependencyDecision }

    try {
        $envelope = ConvertFrom-Json -InputObject ([string] $PayloadRaw) -AsHashtable -DateKind String -ErrorAction Stop
        if ($envelope -isnot [System.Collections.IDictionary]) {
            return $null
        }
        if ($envelope['tool_name'] -isnot [string] -or $envelope['tool_name'] -cne 'Skill') {
            return $null
        }
        $toolInput = $envelope['tool_input']
        if ($toolInput -isnot [System.Collections.IDictionary] -or $toolInput['skill'] -isnot [string]) {
            return $null
        }

        # DD-13 order: surrounding whitespace, then one leading slash, then the plugin qualifier.
        $name = $toolInput['skill'].Trim()
        if ($name.StartsWith('/', [System.StringComparison]::Ordinal)) {
            $name = $name.Substring(1)
        }
        $qualifierEnd = $name.LastIndexOf(':')
        if ($qualifierEnd -ge 0) {
            $name = $name.Substring($qualifierEnd + 1)
        }
        if (-not [string]::Equals($name, 'ux-approve', [System.StringComparison]::OrdinalIgnoreCase)) {
            return $null
        }
    } catch {
        # A run-time error after a clean load gives no output (DD-13).
        return $null
    }

    $reason = 'UX_APPROVE_MODEL_INVOCATION_BLOCKED: the ux-approve skill cannot be called by the model. ' +
    'Only the owner can run the command, by typing /ux-approve <gate> <option> in the session. ' +
    'Ask the owner to type it; do not call the skill and do not write an approval receipt.'
    return [ordered]@{ hookSpecificOutput = [ordered]@{ hookEventName = 'PreToolUse'; permissionDecision = 'deny'; permissionDecisionReason = $reason } }
}

function Invoke-UxApproveTypedInvocationHook {
    <#
    .SYNOPSIS
        Run the decision for one envelope and return the exit code and the output text.
    .PARAMETER ReadPayload
        Scriptblock that returns the raw envelope text; the default reads it through the shared reader.
    .OUTPUTS
        PSCustomObject with ExitCode (always 0) and Output (the deny JSON, or null).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [scriptblock] $ReadPayload = { Read-ClaudeHookRawPayload }
    )

    $raw = $null
    try {
        $raw = [string] (& $ReadPayload)
    } catch {
        return [pscustomobject]@{ ExitCode = 0; Output = $null }
    }
    $output = Invoke-UxApproveTypedInvocationDecision -PayloadRaw $raw
    if ($null -eq $output) {
        return [pscustomobject]@{ ExitCode = 0; Output = $null }
    }
    return [pscustomobject]@{ ExitCode = 0; Output = ($output | ConvertTo-Json -Compress -Depth 5) }
}

# Guard allows dot-sourcing in tests without executing the entrypoint.
if ($MyInvocation.InvocationName -eq '.') {
    return
}
if ($script:HookDependencyGuardLoadFailed) { [Console]::Error.WriteLine('UX_APPROVE_MODEL_INVOCATION_BLOCKED: hook-dependency-guard.ps1 failed to load; the gate fails closed.'); exit 2 }
$dependencyDecision = Get-HookDependencyFailureDecision -HookEvent PreToolUse -ReasonPrefix 'UX_APPROVE_MODEL_INVOCATION_BLOCKED:'
if ($null -ne $dependencyDecision) { $dependencyDecision | ConvertTo-Json -Compress -Depth 5 | Write-Output; exit 0 }

$uxApproveTypedInvocationResult = Invoke-UxApproveTypedInvocationHook; if ($uxApproveTypedInvocationResult.Output) { $uxApproveTypedInvocationResult.Output | Write-Output }; exit ([int] $uxApproveTypedInvocationResult.ExitCode)
