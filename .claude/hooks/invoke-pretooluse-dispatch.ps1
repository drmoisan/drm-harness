<#
.SYNOPSIS
    The single Claude Code PreToolUse registration: runs every registry hook that matches the tool
    name and emits one combined decision (issue #1159).

.DESCRIPTION
    Registered once in .claude/settings.json. The payload is read once through
    Read-ClaudeHookRawPayload (stdin, then the existing environment fallback) and no environment
    variable is written. Its stdin read is Read-PreToolUseDispatchStandardInput, which reads the
    bytes of standard input and decodes them as UTF-8, so the payload text does not depend on the
    console input code page (issue #1187). The registry pretooluse-dispatch.json beside this script
    lists the hook groups in the settings shape; the groups whose matcher admits the tool name run
    in registry order through Invoke-HookDispatchRunner, every one of them even after a deny, and
    their results combine by deny > defer > ask > allow > none into one JSON decision at exit 0.

    When that decision is no deny, the tool is Bash, and the command holds a backslash directly
    before a line break that a shell does not join, the same hooks run once more on the shell reading
    of the command (issue #1382). A deny of either run denies the call. There is at most one second
    run, and an error of this step is a deny whose reason starts with HOOK_DISPATCH_BLOCKED:.

    A missing, unreadable or invalid registry, a payload without a tool name, or a failed module
    load is a deny whose reason starts with HOOK_DISPATCH_BLOCKED:. A failure to load
    hook-dependency-guard.ps1 writes the reason to stderr and exits 2.

    Every JSON line the script writes (the combined decision, the dependency-failure deny, and the
    -PerHookTrace lines) uses ConvertTo-Json -EscapeHandling EscapeNonAscii, so the output is ASCII
    and does not depend on the console output encoding. The UTF-8 decode applies to the
    dispatcher's own stdin read: in the per-process isolation mode each hook process reads its
    payload from its own stdin, and that read is not covered by this fix.

.PARAMETER PerHookTrace
    Test aid: writes one JSON line per dispatched hook to stderr (hook, exit code, stdout, stderr,
    normalized decision, reason, additionalContext and the modules loaded or re-loaded while it ran).
    A line of the second run on the shell reading (issue #1382) also carries "reading":"shell".
#>
[CmdletBinding()]
param(
    [switch] $PerHookTrace
)
$script:HookDependencyGuardLoadFailed = $false; try { . (Join-Path $PSScriptRoot 'hook-dependency-guard.ps1') } catch { $script:HookDependencyGuardLoadFailed = $true }
try { . (Join-Path $PSScriptRoot 'hook-command-shell-reading.ps1') } catch { Add-HookDependencyFailure -Name 'hook-command-shell-reading.ps1' -ErrorRecord $_ }
try { Import-Module (Join-Path $PSScriptRoot '../lib/hook-payload/HookPayload.psm1') -ErrorAction Stop } catch { Add-HookDependencyFailure -Name 'HookPayload.psm1' -ErrorRecord $_ }
try { Import-Module (Join-Path $PSScriptRoot '../lib/hook-dispatch/HookDispatch.psm1') -ErrorAction Stop } catch { Add-HookDependencyFailure -Name 'HookDispatch.psm1' -ErrorRecord $_ }
try { Import-Module (Join-Path $PSScriptRoot '../lib/hook-dispatch/HookDispatchRunner.psm1') -ErrorAction Stop } catch { Add-HookDependencyFailure -Name 'HookDispatchRunner.psm1' -ErrorRecord $_ }

$script:PreToolUseDispatchRegistryPath = Join-Path $PSScriptRoot 'pretooluse-dispatch.json'
# The hooks directory the registry commands resolve against (beside this script).
$ScriptRoot = $PSScriptRoot
# The sentence added after the reason of a deny that only the second run gives (issue #1382).
$script:PreToolUseDispatchShellReadingNote = ' [Shell reading, issue #1382: this denial applies to the command as a shell reads it, with a line break kept where the shell does not join the lines.]'

function Read-PreToolUseDispatchStandardInput {
    <#
    .SYNOPSIS
        Reads standard input to its end as UTF-8 bytes and returns the decoded text (issue #1187).
    .DESCRIPTION
        The bytes are decoded with a UTF-8 decoder that removes a leading byte order mark and maps
        an invalid byte sequence to U+FFFD instead of throwing, so the text does not depend on the
        console input code page. The reader is disposed, which also disposes the stream. Codex
        hooks do not dot-source .claude files, so the Claude and Codex dispatchers each define this
        reader with an equal body.
    .PARAMETER OpenStream
        Stream seam; the default opens the process standard input.
    .OUTPUTS
        System.String
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [scriptblock] $OpenStream = { [Console]::OpenStandardInput() }
    )

    $stream = & $OpenStream
    $reader = [System.IO.StreamReader]::new($stream, [System.Text.UTF8Encoding]::new($false, $false), $true)
    try {
        return $reader.ReadToEnd()
    } finally {
        $reader.Dispose()
    }
}

function Invoke-PreToolUseDispatchShellReading {
    <#
    .SYNOPSIS
        Runs the hooks once more on the shell reading of the command, and returns the combined decision (issue #1382).
    .DESCRIPTION
        The hooks join a line that ends in a backslash to the next line, also where a shell does not.
        A first decision that is a deny is returned unchanged. Otherwise, when the tool is Bash
        and the shell reading of its command differs, the same hooks run once more on it. A deny,
        defer, or ask of that run is combined with the first results; its allow results and its
        additional context are dropped. Without such a result the first decision is returned
        unchanged. Any error of this step gives a HOOK_DISPATCH_BLOCKED: deny.
    .PARAMETER FirstDecision
        The combined decision of the first run, or $null.
    .PARAMETER FirstResult
        The per-hook results of the first run.
    .PARAMETER ResultSink
        Optional list that receives the unmodified results of the second run.
    .PARAMETER ShellReadingSink
        Optional list that receives the same results, so the trace can mark them.
    #>
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param(
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $PayloadText,
        [Parameter(Mandatory)] [pscustomobject] $Registry,
        [Parameter(Mandatory)] [string] $ToolName,
        [AllowNull()] [System.Collections.Specialized.OrderedDictionary] $FirstDecision,
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]] $FirstResult,
        [AllowNull()] [System.Collections.Generic.List[object]] $ResultSink,
        [AllowNull()] [System.Collections.Generic.List[object]] $ShellReadingSink
    )

    $ErrorActionPreference = 'Stop'
    try {
        if ($null -ne $FirstDecision -and $FirstDecision['hookSpecificOutput']['permissionDecision'] -eq 'deny') { return $FirstDecision }
        $secondPayload = ConvertTo-HookCommandShellReadingPayload -PayloadText $PayloadText -ToolNames @('Bash')
        if ([string]::IsNullOrEmpty($secondPayload)) { return $FirstDecision }

        $second = @(Invoke-HookDispatchRunner -PayloadText $secondPayload -Registry $Registry -ToolName $ToolName)
        foreach ($sink in @($ResultSink, $ShellReadingSink)) {
            if ($null -ne $sink) { foreach ($item in $second) { $sink.Add($item) } }
        }
        $kept = @(foreach ($item in $second) {
                if (@('deny', 'defer', 'ask') -notcontains $item.Decision) { continue }
                $copy = $item.PSObject.Copy()
                $copy.AdditionalContext = $null
                if ($copy.Decision -eq 'deny') {
                    $reason = if ([string]::IsNullOrEmpty($copy.Reason)) { "HOOK_DISPATCH_BLOCKED: $($copy.Hook) denied the command without a reason." } else { $copy.Reason }
                    $copy.Reason = $reason + $script:PreToolUseDispatchShellReadingNote
                }
                $copy
            })
        if ($kept.Count -eq 0) { return $FirstDecision }
        return (Join-HookDispatchDecision -Result @($FirstResult + $kept))
    } catch {
        return (Get-HookDispatchBlockDecision -Detail "the shell-reading step of issue #1382 failed ($($_.Exception.Message))")
    }
}

function Invoke-PreToolUseDispatchDecision {
    <#
    .SYNOPSIS
        Returns the combined decision object (or $null) for one payload; the per-hook results are
        added to ResultSink when one is supplied.
    .PARAMETER PayloadText
        The raw payload, already read once by the entry point.
    .PARAMETER RegistryText
        The registry JSON text, or $null when the registry could not be read.
    .PARAMETER ResultSink
        Optional list that receives one result object per dispatched hook, in registry order. The
        results of a second run on the shell reading follow (issue #1382).
    .PARAMETER ShellReadingSink
        Optional list that receives only the results of the second run.
    #>
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param(
        [AllowNull()] [AllowEmptyString()] [string] $PayloadText,
        [AllowNull()] [AllowEmptyString()] [string] $RegistryText,
        [AllowNull()] [System.Collections.Generic.List[object]] $ResultSink,
        [AllowNull()] [System.Collections.Generic.List[object]] $ShellReadingSink
    )
    $dependencyDecision = Get-HookDependencyFailureDecision -HookEvent PreToolUse -ReasonPrefix 'HOOK_DISPATCH_BLOCKED:'
    if ($null -ne $dependencyDecision) { return $dependencyDecision }

    $registry = Read-HookDispatchRegistry -RegistryText $RegistryText -HooksDirectory $ScriptRoot
    if (-not $registry.IsValid) { return $registry.Reason }

    $toolName = Get-HookDispatchToolName -PayloadText $PayloadText
    if ([string]::IsNullOrEmpty($toolName)) {
        return (Get-HookDispatchBlockDecision -Detail 'the PreToolUse payload carries no tool_name, so no hook group can be selected')
    }

    $results = @(Invoke-HookDispatchRunner -PayloadText $PayloadText -Registry $registry -ToolName $toolName)
    if ($null -ne $ResultSink) { foreach ($item in $results) { $ResultSink.Add($item) } }
    $decision = Join-HookDispatchDecision -Result $results
    return (Invoke-PreToolUseDispatchShellReading -PayloadText $PayloadText -Registry $registry -ToolName $toolName -FirstDecision $decision -FirstResult $results -ResultSink $ResultSink -ShellReadingSink $ShellReadingSink)
}

function Invoke-PreToolUseDispatchEntryPoint {
    <#
    .SYNOPSIS
        Reads the payload once, dispatches, and returns the decision JSON lines followed by the exit code.
    .PARAMETER ReadPayload
        Payload seam; the default is one Read-ClaudeHookRawPayload call whose stdin read is
        Read-PreToolUseDispatchStandardInput (UTF-8); its redirect probe and environment fallbacks
        are unchanged.
    .PARAMETER ReadRegistry
        Registry reader seam; returns the registry text or $null.
    .PARAMETER WriteTrace
        Trace writer seam used with -PerHookTrace; the default writes to [Console]::Error.
    .OUTPUTS
        The compact decision JSON (when there is a decision) and then the [int] exit code 0.
    #>
    [CmdletBinding()]
    [OutputType([string], [int])]
    param(
        [scriptblock] $ReadPayload = { Read-ClaudeHookRawPayload -ReadStandardInput { Read-PreToolUseDispatchStandardInput } },
        [scriptblock] $ReadRegistry = { if (Test-Path -LiteralPath $script:PreToolUseDispatchRegistryPath -PathType Leaf) { Get-Content -LiteralPath $script:PreToolUseDispatchRegistryPath -Raw } else { $null } },
        [switch] $PerHookTrace,
        [scriptblock] $WriteTrace = { param([string] $Line) [Console]::Error.WriteLine($Line) }
    )

    $payloadText = [string](& $ReadPayload)
    $registryText = $null
    try { $registryText = & $ReadRegistry } catch { $registryText = $null }
    $results = [System.Collections.Generic.List[object]]::new()
    $shellReading = [System.Collections.Generic.List[object]]::new()
    $decision = Invoke-PreToolUseDispatchDecision -PayloadText $payloadText -RegistryText $registryText -ResultSink $results -ShellReadingSink $shellReading
    if ($PerHookTrace) {
        foreach ($item in $results) {
            $trace = [ordered]@{ hook = $item.Hook; exitCode = $item.ExitCode; stdout = $item.Stdout; stderr = $item.Stderr; decision = $item.Decision; reason = $item.Reason; additionalContext = $item.AdditionalContext; error = $item.Error; modulesLoaded = @($item.ModulesLoaded) }
            if ($shellReading.Contains($item)) { $trace['reading'] = 'shell' }
            & $WriteTrace ($trace | ConvertTo-Json -Compress -Depth 5 -EscapeHandling EscapeNonAscii)
        }
    }
    if ($null -ne $decision) { $decision | ConvertTo-Json -Compress -Depth 5 -EscapeHandling EscapeNonAscii }
    return 0
}

# Guard allows dot-sourcing in tests without executing the entrypoint.
if ($MyInvocation.InvocationName -eq '.') {
    return
}
if ($script:HookDependencyGuardLoadFailed) { [Console]::Error.WriteLine('HOOK_DISPATCH_BLOCKED: hook-dependency-guard.ps1 failed to load; the gate fails closed.'); exit 2 }
$dependencyDecision = Get-HookDependencyFailureDecision -HookEvent PreToolUse -ReasonPrefix 'HOOK_DISPATCH_BLOCKED:'
if ($null -ne $dependencyDecision) { $dependencyDecision | ConvertTo-Json -Compress -Depth 5 -EscapeHandling EscapeNonAscii | Write-Output; exit 0 }

# The entry point returns its [int] exit code as the last pipeline element and the
# decision JSON before it, so the decision is written explicitly before the exit.
$entryPointResult = @(Invoke-PreToolUseDispatchEntryPoint -PerHookTrace:$PerHookTrace)
$entryPointResult | Select-Object -SkipLast 1 | Write-Output

exit ([int]$entryPointResult[-1])
