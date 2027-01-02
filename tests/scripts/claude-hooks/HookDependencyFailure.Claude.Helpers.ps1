<#
    Row selection, hook driver, and the bodies of cases B1, B2, and B3 of the hook-dependency-failure.Claude
    suites (issue #1376), moved from hook-dependency-failure.Claude.Tests.ps1. Functions only: the file sets
    no variable and runs no command when it is dot-sourced.

    A suite dot-sources this file before EpicStateIsolation.Baseline.Helpers.ps1 and registers its baseline
    mocks after that, because the isolation guard uses the last helper dot-source as its anchor.

    Ranges by the ordinal order of the hook leaf name: First has the names below enforce-orchestration,
    Later has the names from there to below validate-, and Validators has the names from validate-. Every
    present or future hook is in exactly one range.
#>

function Test-HookDependencyRange {
    # Return whether the leaf name of a hook is in the named range.
    [OutputType([bool])]
    param([Parameter(Mandatory)][string] $Hook, [Parameter(Mandatory)][ValidateSet('First', 'Later', 'Validators')][string] $Range)
    $leaf = $Hook.Substring($Hook.LastIndexOf('/') + 1)
    $actual = if ([string]::CompareOrdinal($leaf, 'enforce-orchestration') -lt 0) { 'First' } elseif ([string]::CompareOrdinal($leaf, 'validate-') -lt 0) { 'Later' } else { 'Validators' }
    return $actual -ceq $Range
}

function Get-HookDependencyRow {
    # Return the registration rows and the direct edge rows of one range. The caller dot-sources the two claude-runtime helpers first.
    param([Parameter(Mandatory)][string] $RepoRoot, [Parameter(Mandatory)][string] $Range)
    $exemptions = @(Get-HookImportFailureExemption)
    $registrations = @(Get-HookRegistration -ClaudeRoot $RepoRoot -CodexRoot $RepoRoot | Where-Object { $_.Surface -eq 'claude' -and $_.Hook -ne 'INLINE' -and (Test-HookDependencyRange -Hook $_.Hook -Range $Range) })
    $edgeRows = foreach ($r in $registrations) {
        $text = Get-Content -LiteralPath (Join-HookGraphPath -Left $RepoRoot -Right $r.Hook) -Raw
        $listed = @($exemptions | Where-Object { $_.Kind -eq 'Handler' -and $_.HandlerFile -eq $r.Hook } | ForEach-Object { $_.Leaf })
        foreach ($edge in @(Get-HookScriptEdge -ScriptText $text -SourcePath $r.Hook | Where-Object { -not $_.Runtime -and -not $_.Conditional -and $_.Leaf -ne 'hook-dependency-guard.ps1' -and $listed -notcontains $_.Leaf })) {
            $child = if ($edge.ChildPathLiteral -and $edge.ChildPathLiteral -ne 'VARIABLE') { $edge.ChildPathLiteral } else { $edge.Leaf }
            @{ Event = $r.Event; Hook = $r.Hook; Dependency = $edge.Leaf; Kind = $edge.Kind; ChildPath = $child }
        }
    }
    return @{
        Hook = @($registrations | ForEach-Object { @{ Event = $_.Event; Hook = $_.Hook } })
        Edge = @($edgeRows)
    }
}

function Invoke-HookProcess {
    # Drives one hook through the & route with stdin and stderr redirected; both restored in finally. A hook exception propagates to the It.
    param([string] $Hook, [string] $HookEvent)
    $stdin = if ($HookEvent -eq 'SubagentStop') { '{"session_id":"b-786","hook_event_name":"SubagentStop"}' } else { '{"session_id":"b-786","hook_event_name":"PreToolUse","tool_name":"Read","tool_input":{"file_path":"README.md"}}' }
    $priorIn = [System.Console]::In
    $priorError = [System.Console]::Error
    $errorWriter = [System.IO.StringWriter]::new()
    $stdout = @()
    try {
        [System.Console]::SetIn([System.IO.StringReader]::new($stdin))
        [System.Console]::SetError($errorWriter)
        $global:LASTEXITCODE = 0
        $stdout = @(& (Get-HookInvocationPath -Left $script:RepoRoot -Right $Hook))
        $exitCode = $LASTEXITCODE
    }
    finally {
        [System.Console]::SetIn($priorIn)
        [System.Console]::SetError($priorError)
    }
    return [pscustomobject]@{ Stdout = (@($stdout | ForEach-Object { [string]$_ }) -join "`n"); Stderr = $errorWriter.ToString(); ExitCode = $exitCode }
}

function Initialize-HookDependencyState {
    $script:HookDependencyFailures = [System.Collections.Generic.List[object]]::new()
    $script:HookDependencyGuardLoadFailed = $false
}

function Assert-HookEdgeFailure {
    # B1: fail one direct edge, drive the hook, and check that it blocks with its token and names the dependency.
    param([string] $HookEvent, [string] $Hook, [string] $Dependency, [string] $Kind, [string] $ChildPath, [string] $ReasonPrefix)
    # Arrange: fail only this edge; every other import is a no-op.
    Mock Import-Module { }
    # The mock bodies are literal scriptblocks that read the row through these locals; scriptblocks built with
    # [scriptblock]::Create stop the coverage tracer from recording later containers in a full run.
    $failedDependency = $Dependency
    $failedChildPath = $ChildPath
    if ($Kind -eq 'Module') { Mock Import-Module { throw "simulated load failure: $failedDependency" } -ParameterFilter { $Name -like "*$failedDependency" } }
    else { $originalJoinPath = Get-Command Join-Path -CommandType Cmdlet
        Mock Join-Path {
            # Only the selected dependency fails; other path joins retain native semantics.
            if ($ChildPath -eq $failedChildPath) { throw "simulated load failure: $failedDependency"; return }
            & $originalJoinPath @PesterBoundParameters
        } }
    Mock Read-ClaudeHookRawPayload { '' }
    Mock Resolve-ClaudeHookToolInput { [pscustomobject]@{ IsValid = $false; Anomaly = 'Empty'; Value = $null } }
    # Act
    try { $result = Invoke-HookProcess -Hook $Hook -HookEvent $HookEvent }
    finally { Initialize-HookDependencyState }
    # Assert
    if ($HookEvent -eq 'PreToolUse') {
        $result.ExitCode | Should -Be 0
        $reason = ($result.Stdout | ConvertFrom-Json).hookSpecificOutput
        $reason.permissionDecision | Should -Be 'deny'
        $reason.permissionDecisionReason.StartsWith($ReasonPrefix, [System.StringComparison]::Ordinal) | Should -BeTrue -Because $reason.permissionDecisionReason
        $reason.permissionDecisionReason.Contains($Dependency) | Should -BeTrue -Because $reason.permissionDecisionReason
        Should -Invoke Read-ClaudeHookRawPayload -Times 0 -Exactly
        Should -Invoke Resolve-ClaudeHookToolInput -Times 0 -Exactly
    }
    else {
        $result.ExitCode | Should -Be 2
        $result.Stderr.StartsWith($ReasonPrefix, [System.StringComparison]::Ordinal) | Should -BeTrue -Because $result.Stderr
        $result.Stderr.Contains($Dependency) | Should -BeTrue -Because $result.Stderr
    }
}

function Assert-HookBootstrapFlag {
    # B2: fail the helper dot-source, dot-source the hook, and check the bootstrap flag.
    param([string] $Hook)
    # Arrange: no helper function is defined in the test scope, and the helper dot-source fails.
    foreach ($name in 'Add-HookDependencyFailure', 'Test-HookDependencyFailure', 'Get-HookDependencyFailureReason', 'Get-HookDependencyFailureDecision') { Remove-Item -LiteralPath "function:$name" -ErrorAction SilentlyContinue }
    Mock Import-Module { }
    $originalJoinPath = Get-Command Join-Path -CommandType Cmdlet
    Mock Join-Path {
        # Only the selected dependency fails; other path joins retain native semantics.
        if ($ChildPath -eq 'hook-dependency-guard.ps1') { throw 'simulated load failure: hook-dependency-guard.ps1'; return }
        & $originalJoinPath @PesterBoundParameters
    }
    # Act
    try {
        . (Get-HookInvocationPath -Left $script:RepoRoot -Right $Hook)
        $flag = $script:HookDependencyGuardLoadFailed
        $helperDefined = [bool](Get-Command -Name Add-HookDependencyFailure -CommandType Function -ErrorAction SilentlyContinue)
    }
    finally { Initialize-HookDependencyState }
    # Assert
    $flag | Should -BeTrue
    $helperDefined | Should -BeFalse
}

function Assert-HookBootstrapExit {
    # B3: fail the helper dot-source, drive the hook, and check exit 2 and the bootstrap reason.
    param([string] $HookEvent, [string] $Hook, [string] $ReasonPrefix)
    Mock Import-Module { }
    $originalJoinPath = Get-Command Join-Path -CommandType Cmdlet
    Mock Join-Path {
        # Only the selected dependency fails; other path joins retain native semantics.
        if ($ChildPath -eq 'hook-dependency-guard.ps1') { throw 'simulated load failure: hook-dependency-guard.ps1'; return }
        & $originalJoinPath @PesterBoundParameters
    }
    try { $result = Invoke-HookProcess -Hook $Hook -HookEvent $HookEvent }
    finally { Initialize-HookDependencyState }
    $result.ExitCode | Should -Be 2
    $result.Stderr.StartsWith("$ReasonPrefix hook-dependency-guard.ps1 failed to load", [System.StringComparison]::Ordinal) | Should -BeTrue -Because $result.Stderr
}
