<#
.SYNOPSIS
    Release the git lock of one finished agent worktree (issue #1298).

.DESCRIPTION
    Thin launcher of AgentWorktreeLock.psm1. Writes exactly one line and exits with its code:

      - 0: AGENT_LOCK_UNLOCKED: <path> (the lock was an agent lock and its process has ended), or
        AGENT_LOCK_NOT_LOCKED: <path> (nothing to release). Removal of the worktree may follow.
      - 1: AGENT_LOCK_NOT_REGISTERED, AGENT_LOCK_FOREIGN_REASON, AGENT_LOCK_NOT_LOCAL,
        AGENT_LOCK_PID_ALIVE, or AGENT_LOCK_GIT_FAILED. The lock is unchanged, and the worktree
        stays in place.
      - 2: AGENT_LOCK_USAGE: <message> for a missing, blank, or relative WorktreePath.

    The helper removes no worktree and passes no force flag. It is a policy-level control, not a
    security control.

.PARAMETER WorktreePath
    The absolute path of the worktree.

.PARAMETER RepositoryRoot
    A directory of the repository that lists the worktree. Default: the current location.

.PARAMETER WriteLine
    Seam: called with the one result line. The default writes it to standard output.

.NOTES
    PowerShell 7+. Mirrored byte-identically.
#>
[CmdletBinding()]
param(
    [AllowNull()][AllowEmptyString()][string] $WorktreePath = '',
    [AllowNull()][AllowEmptyString()][string] $RepositoryRoot = '',
    [scriptblock] $WriteLine = { param([string] $Line) [Console]::Out.WriteLine($Line) }
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'AgentWorktreeLock.psm1') -ErrorAction Stop

if (-not (Test-AgentWorktreeAbsolutePath -Path $WorktreePath)) {
    & $WriteLine 'AGENT_LOCK_USAGE: -WorktreePath must be an absolute worktree path.'
    exit 2
}
if ([string]::IsNullOrWhiteSpace($RepositoryRoot)) { $RepositoryRoot = (Get-Location).Path }
$result = Invoke-AgentWorktreeUnlock -WorktreePath $WorktreePath -RepositoryRoot $RepositoryRoot
& $WriteLine $result.Line
exit $result.ExitCode
