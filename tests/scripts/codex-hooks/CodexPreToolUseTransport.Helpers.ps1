<#
    Payload builder, process driver, and handler names of the codex-pretooluse-transport suites (issue
    #1376), moved from codex-pretooluse-transport.Tests.ps1. Functions only: the file sets no variable and
    runs no command when it is dot-sourced in BeforeAll. The caller sets the script variables RepoRoot,
    HookRoot, and PwshPath.
#>

function ConvertTo-CodexPreToolPayload {
    param(
        [Parameter(Mandatory)][string] $ToolName,
        [Parameter(Mandatory)][hashtable] $ToolInput
    )

    return [ordered]@{
        session_id      = 'native-hook-contract'
        transcript_path = $null
        cwd             = $script:RepoRoot
        hook_event_name = 'PreToolUse'
        model           = 'gpt-6.1-sol'
        permission_mode = 'default'
        turn_id         = 'turn-contract'
        tool_name       = $ToolName
        tool_use_id     = 'tool-contract'
        tool_input      = $ToolInput
    } | ConvertTo-Json -Compress -Depth 30
}

function Invoke-CodexHookProcess {
    <#
        Feeds one payload to a hook over stdin. Legacy Claude variables are
        poisoned on every invocation, so each case doubles as proof that no
        hook reads them.
    #>
    param(
        [Parameter(Mandatory)][string] $HookName,
        [Parameter(Mandatory)][AllowEmptyString()][string] $PayloadRaw
    )

    $startInfo = [System.Diagnostics.ProcessStartInfo]::new()
    $startInfo.FileName = $script:PwshPath
    $startInfo.ArgumentList.Add('-NoProfile')
    $startInfo.ArgumentList.Add('-File')
    $startInfo.ArgumentList.Add((Join-Path $script:HookRoot $HookName))
    $startInfo.WorkingDirectory = $script:RepoRoot
    $startInfo.RedirectStandardInput = $true
    $startInfo.RedirectStandardOutput = $true
    $startInfo.RedirectStandardError = $true
    $startInfo.UseShellExecute = $false
    $startInfo.Environment['CLAUDE_TOOL_INPUT'] = '{"command":"git reset --hard"}'
    $startInfo.Environment['CLAUDE_SESSION_ID'] = 'poisoned-legacy-session'

    $process = [System.Diagnostics.Process]::Start($startInfo)
    $process.StandardInput.Write($PayloadRaw)
    $process.StandardInput.Close()
    $stdout = $process.StandardOutput.ReadToEnd()
    $stderr = $process.StandardError.ReadToEnd()
    $process.WaitForExit()

    return [pscustomobject]@{
        ExitCode = $process.ExitCode
        Stdout   = $stdout.Trim()
        Stderr   = $stderr.Trim()
    }
}

function Get-CodexPreToolUseGroupHookName {
    # The nine handlers registered under the ^(apply_patch|Edit|Write)$ matcher.
    [OutputType([string[]])]
    param()
    return @(
        'check-python-test-purity.ps1',
        'enforce-python-batch-budget.ps1',
        'check-powershell-test-purity.ps1',
        'enforce-powershell-batch-budget.ps1',
        'enforce-evidence-locations.ps1',
        'enforce-file-size-limit.ps1',
        'enforce-orchestration-preimplementation-gate.ps1',
        'enforce-checkpoint-monotonic.ps1',
        'enforce-completion-consistency.ps1'
    )
}
