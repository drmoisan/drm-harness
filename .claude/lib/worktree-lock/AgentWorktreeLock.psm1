<#
.SYNOPSIS
    Release the git lock of a finished agent worktree, and of no other (issue #1298).

.DESCRIPTION
    Claude Code locks the worktree of an isolated agent with the reason
    'claude agent <id> (pid <n>)' or 'claude agent <id> (pid <n> start <digits>)' and can leave
    the lock behind when the agent ends. Invoke-AgentWorktreeUnlock lists the worktrees, decides
    from the listing, the lock reason, the worktree directory, and the process with the recorded
    pid, and calls git worktree unlock only when every check says that the agent has ended on this
    host. Every uncertain reading keeps the lock. No git command carries a force flag, and no
    worktree is removed here.

    This is a policy-level control, not a security control: a writer in the same session can lock
    a worktree with any reason. Two pid namespaces that share one absolute path cannot be told
    apart, so a lock written in the other namespace can read as finished.

.NOTES
    PowerShell 7+. Used by Invoke-AgentWorktreeUnlock.ps1. Mirrored byte-identically.
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot '../worktree-resolution/WorktreeRunRecordPath.psm1') -ErrorAction Stop

function Invoke-AgentWorktreeLockGitExe {
    <#
    .SYNOPSIS
        Run git with the given arguments (seam).
    .PARAMETER GitArgs
        The git arguments, including -C <directory>.
    .OUTPUTS
        PSCustomObject with ExitCode (-1 when git cannot start) and Output (the stdout lines).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)][string[]] $GitArgs)

    try {
        $output = @(& git @GitArgs 2>$null)
        return [pscustomobject]@{ ExitCode = $LASTEXITCODE; Output = [string[]] $output }
    } catch {
        return [pscustomobject]@{ ExitCode = -1; Output = [string[]] @() }
    }
}

function Test-AgentWorktreeProcessRunning {
    <#
    .SYNOPSIS
        Report whether a process with the given id may be running on this host (seam).
    .DESCRIPTION
        Returns $false only when the query fails with the specific "no process with this id"
        error. A found process, and every other error, return $true, so an unreadable process
        counts as running.
    .PARAMETER ProcessId
        The process id recorded in the lock reason.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory)][int] $ProcessId)

    try {
        $null = Get-Process -Id $ProcessId -ErrorAction Stop
        return $true
    } catch {
        return -not $_.FullyQualifiedErrorId.StartsWith('NoProcessFoundForGivenId', [System.StringComparison]::Ordinal)
    }
}

function Test-AgentWorktreeDirectoryPresent {
    <#
    .SYNOPSIS
        Report whether a directory exists on this host (seam).
    .PARAMETER Path
        The absolute directory path.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory)][string] $Path)

    return [bool](Test-Path -LiteralPath $Path -PathType Container)
}

function ConvertFrom-AgentWorktreeLockReason {
    <#
    .SYNOPSIS
        Parse the lock reason that Claude Code writes for an agent worktree.
    .DESCRIPTION
        Pure. The whole reason must match, with case, one of the two forms with and without
        'start', and the pid must be an Int32 above 0 without a leading zero. Any other reason
        gives $null. StartTime is returned for information and takes part in no decision.
    .PARAMETER Reason
        The text after 'locked ' in the porcelain listing.
    .OUTPUTS
        PSCustomObject with AgentId, ProcessId (Int32), and StartTime (a digit string or $null).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([AllowNull()][AllowEmptyString()][string] $Reason)

    if ($Reason -cnotmatch '\Aclaude agent (?<id>[A-Za-z0-9_-]+) \(pid (?<pid>[1-9][0-9]*)( start (?<start>[0-9]+))?\)\z') { return $null }
    $groups = $Matches
    $processId = 0
    if (-not [int]::TryParse($groups['pid'], [System.Globalization.NumberStyles]::None, [cultureinfo]::InvariantCulture, [ref] $processId)) { return $null }
    return [pscustomobject]@{
        AgentId   = $groups['id']
        ProcessId = $processId
        StartTime = if ($groups.ContainsKey('start')) { $groups['start'] } else { $null }
    }
}

function Get-AgentWorktreeLockStanza {
    <#
    .SYNOPSIS
        Read the lock state of one worktree from git worktree list --porcelain.
    .DESCRIPTION
        Pure. The stanza is the one whose worktree root equals the target, insensitive to
        separator style, ordinal for POSIX roots, and ordinal-ignore-case for drive-letter and
        UNC roots.
    .PARAMETER PorcelainText
        The output lines of the listing.
    .PARAMETER WorktreePath
        The absolute worktree path.
    .OUTPUTS
        PSCustomObject with Found, Locked, and LockReason ('' for a bare 'locked' line).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [AllowNull()][AllowEmptyCollection()][AllowEmptyString()][string[]] $PorcelainText,
        [Parameter(Mandatory)][string] $WorktreePath
    )

    $result = [pscustomobject]@{ Found = $false; Locked = $false; LockReason = '' }
    $inTarget = $false
    # A 'worktree ' line opens a stanza; the lock line of the target stanza settles the result.
    foreach ($line in @($PorcelainText)) {
        if ($null -eq $line) { continue }
        if ($line.StartsWith('worktree ', [System.StringComparison]::Ordinal)) {
            $inTarget = Test-WorktreeRunPathEqual -Left $line.Substring(9) -Right $WorktreePath
            if ($inTarget) { $result.Found = $true }
        } elseif ($inTarget -and ($line -ceq 'locked' -or $line.StartsWith('locked ', [System.StringComparison]::Ordinal))) {
            $result.Locked = $true
            $result.LockReason = if ($line.Length -gt 7) { $line.Substring(7) } else { '' }
        }
    }
    return $result
}

function Get-AgentWorktreeUnlockDecision {
    <#
    .SYNOPSIS
        Decide whether the lock of one worktree may be released.
    .DESCRIPTION
        Pure. The codes are evaluated in the order GIT_FAILED, NOT_REGISTERED, NOT_LOCKED,
        FOREIGN_REASON, NOT_LOCAL, PID_ALIVE, UNLOCK. A missing DirectoryPresent or
        ProcessRunning fact is reported as Pending, so the caller queries the directory and the
        process only when the earlier checks pass. A fact other than the expected Boolean keeps
        the lock.
    .PARAMETER Facts
        ListingExitCode, Found, Locked, LockReason, DirectoryPresent, and ProcessRunning.
    .OUTPUTS
        PSCustomObject with Code, Pending ('', 'Directory', or 'Process'), and ProcessId.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)][hashtable] $Facts)

    $decision = [pscustomobject]@{ Code = ''; Pending = ''; ProcessId = $null }
    if ($Facts['ListingExitCode'] -isnot [int] -or $Facts['ListingExitCode'] -ne 0) { $decision.Code = 'GIT_FAILED'; return $decision }
    if (-not $Facts['Found']) { $decision.Code = 'NOT_REGISTERED'; return $decision }
    if (-not $Facts['Locked']) { $decision.Code = 'NOT_LOCKED'; return $decision }
    $reason = ConvertFrom-AgentWorktreeLockReason -Reason $Facts['LockReason']
    if ($null -eq $reason) { $decision.Code = 'FOREIGN_REASON'; return $decision }
    $decision.ProcessId = $reason.ProcessId
    if ($null -eq $Facts['DirectoryPresent']) { $decision.Pending = 'Directory'; return $decision }
    if ($Facts['DirectoryPresent'] -isnot [bool] -or -not $Facts['DirectoryPresent']) { $decision.Code = 'NOT_LOCAL'; return $decision }
    if ($null -eq $Facts['ProcessRunning']) { $decision.Pending = 'Process'; return $decision }
    $decision.Code = if ($Facts['ProcessRunning'] -isnot [bool] -or $Facts['ProcessRunning']) { 'PID_ALIVE' } else { 'UNLOCK' }
    return $decision
}

function Test-AgentWorktreeAbsolutePath {
    <#
    .SYNOPSIS
        Report whether a path is absolute in POSIX, drive-letter, or UNC form.
    .DESCRIPTION
        Pure. Independent of the host, so a path of another operating system is accepted here and
        refused later by the listing or the directory check. A line break is never accepted,
        because the launcher writes one line.
    .PARAMETER Path
        The path to check.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()][AllowEmptyString()][string] $Path)

    return $Path -cmatch '\A(?:/|[A-Za-z]:[\\/]|\\\\)[^\r\n]*\z'
}

function Invoke-AgentWorktreeUnlock {
    <#
    .SYNOPSIS
        Release the lock of one finished agent worktree and report the result.
    .DESCRIPTION
        Runs git -C <RepositoryRoot> worktree list --porcelain, decides, and only for UNLOCK runs
        git -C <RepositoryRoot> worktree unlock <WorktreePath>. Every other decision makes no
        git write.
    .PARAMETER WorktreePath
        The absolute path of the locked worktree.
    .PARAMETER RepositoryRoot
        A directory of the repository that lists the worktree.
    .OUTPUTS
        PSCustomObject with Code, Line (the one result line), and ExitCode (0 or 1). With -WhatIf
        an UNLOCK decision returns nothing.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][string] $WorktreePath,
        [Parameter(Mandatory)][string] $RepositoryRoot
    )

    $listing = Invoke-AgentWorktreeLockGitExe -GitArgs @('-C', $RepositoryRoot, 'worktree', 'list', '--porcelain')
    $stanza = Get-AgentWorktreeLockStanza -PorcelainText $listing.Output -WorktreePath $WorktreePath
    $facts = @{ ListingExitCode = $listing.ExitCode; Found = $stanza.Found; Locked = $stanza.Locked; LockReason = $stanza.LockReason }
    $decision = Get-AgentWorktreeUnlockDecision -Facts $facts
    # Each pending fact is read once, in the order the decision asks for it.
    if ($decision.Pending -ceq 'Directory') {
        $facts.DirectoryPresent = [bool](Test-AgentWorktreeDirectoryPresent -Path $WorktreePath)
        $decision = Get-AgentWorktreeUnlockDecision -Facts $facts
    }
    if ($decision.Pending -ceq 'Process') {
        $facts.ProcessRunning = [bool](Test-AgentWorktreeProcessRunning -ProcessId $decision.ProcessId)
        $decision = Get-AgentWorktreeUnlockDecision -Facts $facts
    }

    $code = $decision.Code
    $detail = switch ($code) {
        'GIT_FAILED' { ": list exited $($listing.ExitCode)" }
        'FOREIGN_REASON' { ": $($stanza.LockReason)" }
        'PID_ALIVE' { ": pid $($decision.ProcessId)" }
        default { '' }
    }
    if ($code -ceq 'UNLOCK') {
        if (-not $PSCmdlet.ShouldProcess($WorktreePath, 'git worktree unlock')) { return }
        $unlock = Invoke-AgentWorktreeLockGitExe -GitArgs @('-C', $RepositoryRoot, 'worktree', 'unlock', $WorktreePath)
        if ($unlock.ExitCode -ne 0) {
            $code = 'GIT_FAILED'
            $detail = ": unlock exited $($unlock.ExitCode)"
        }
    }
    $label = if ($code -ceq 'UNLOCK') { 'UNLOCKED' } else { $code }
    return [pscustomobject]@{
        Code     = $code
        Line     = "AGENT_LOCK_$($label): $WorktreePath$detail"
        ExitCode = if (@('UNLOCK', 'NOT_LOCKED') -ccontains $code) { 0 } else { 1 }
    }
}

Export-ModuleMember -Function `
    'Invoke-AgentWorktreeLockGitExe', `
    'Test-AgentWorktreeProcessRunning', `
    'Test-AgentWorktreeDirectoryPresent', `
    'ConvertFrom-AgentWorktreeLockReason', `
    'Get-AgentWorktreeLockStanza', `
    'Get-AgentWorktreeUnlockDecision', `
    'Test-AgentWorktreeAbsolutePath', `
    'Invoke-AgentWorktreeUnlock'
