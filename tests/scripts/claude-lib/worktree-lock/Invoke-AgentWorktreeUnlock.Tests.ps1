#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Launcher of the agent worktree unlock helper, Invoke-AgentWorktreeUnlock.ps1 (issue #1298).

.DESCRIPTION
    Runs the launcher in process. Its module's git, process, and directory seams are mocked, and
    the output line is captured through the launcher's WriteLine seam. No git runs and no lock of
    this repository is touched.
#>

BeforeAll {
    # Resolve the repository root four levels up: worktree-lock -> claude-lib -> scripts -> tests.
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $script:Launcher = Join-Path $script:RepoRoot '.claude/lib/worktree-lock/Invoke-AgentWorktreeUnlock.ps1'
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/worktree-lock/AgentWorktreeLock.psm1') -ErrorAction Stop
    $script:Target = '/synthetic-worktrees/agent-a'
    $script:AgentReason = 'locked claude agent a1b2 (pid 4242)'

    function Invoke-LauncherUnderTest {
        # Run the launcher with an in-memory listing; return the exit code and the written lines.
        param([hashtable] $Argument = @{ WorktreePath = $script:Target; RepositoryRoot = '/synthetic-worktrees/main' }, [AllowNull()][string] $LockLine = $script:AgentReason, [string] $Root = $script:Target)
        $script:State.Listing = @('worktree /synthetic-worktrees/main', 'branch refs/heads/main', '', "worktree $Root", 'branch refs/heads/a') + @($LockLine | Where-Object { $_ }) + @('')
        $lines = [System.Collections.Generic.List[string]]::new()
        $write = { param([string] $Line) $lines.Add($Line) }.GetNewClosure()
        & $script:Launcher @Argument -WriteLine $write
        return [pscustomobject]@{ ExitCode = $LASTEXITCODE; Lines = $lines.ToArray() }
    }
}

AfterAll { Remove-Module -Name AgentWorktreeLock -Force -ErrorAction SilentlyContinue }

Describe 'Invoke-AgentWorktreeUnlock.ps1' {
    BeforeEach {
        # The launcher is a script of its own, so a mock that runs beneath it reads $State by name
        # through the caller scopes instead of through the script scope qualifier.
        $script:State = @{ ListExit = 0; UnlockExit = 0; Running = $false; Present = $true; Listing = @(); GitCalls = [System.Collections.Generic.List[string]]::new() }
        Mock Invoke-AgentWorktreeLockGitExe -ModuleName AgentWorktreeLock {
            $State.GitCalls.Add($GitArgs -join ' ')
            if ($GitArgs[3] -ceq 'list') { return [pscustomobject]@{ ExitCode = $State.ListExit; Output = [string[]] $State.Listing } }
            return [pscustomobject]@{ ExitCode = $State.UnlockExit; Output = [string[]] @() }
        }
        Mock Test-AgentWorktreeProcessRunning -ModuleName AgentWorktreeLock { $State.Running }
        Mock Test-AgentWorktreeDirectoryPresent -ModuleName AgentWorktreeLock { $State.Present }
    }

    It 'writes <Code> with exit 0' -ForEach @(
        @{ Code = 'UNLOCKED'; LockLine = 'locked claude agent a1b2 (pid 4242)' }
        @{ Code = 'NOT_LOCKED'; LockLine = '' }
    ) {
        $run = Invoke-LauncherUnderTest -LockLine $LockLine
        $run.Lines | Should -Be @("AGENT_LOCK_$($Code): /synthetic-worktrees/agent-a")
        $run.ExitCode | Should -Be 0
    }
    It 'writes <Code> with exit 1' -ForEach @(
        @{ Code = 'NOT_REGISTERED'; Root = '/synthetic-worktrees/agent-b'; LockLine = 'locked claude agent a1b2 (pid 4242)'; Present = $true; Running = $false; Detail = '' }
        @{ Code = 'NOT_LOCAL'; Root = '/synthetic-worktrees/agent-a'; LockLine = 'locked claude agent a1b2 (pid 4242)'; Present = $false; Running = $false; Detail = '' }
        @{ Code = 'FOREIGN_REASON'; Root = '/synthetic-worktrees/agent-a'; LockLine = 'locked held by the owner'; Present = $true; Running = $false; Detail = ': held by the owner' }
        @{ Code = 'PID_ALIVE'; Root = '/synthetic-worktrees/agent-a'; LockLine = 'locked claude agent a1b2 (pid 4242)'; Present = $true; Running = $true; Detail = ': pid 4242' }
    ) {
        $script:State.Present = $Present
        $script:State.Running = $Running
        $run = Invoke-LauncherUnderTest -LockLine $LockLine -Root $Root
        $run.Lines | Should -Be @("AGENT_LOCK_$($Code): /synthetic-worktrees/agent-a$Detail")
        $run.ExitCode | Should -Be 1
    }
    It 'writes GIT_FAILED for <Step>' -ForEach @(@{ Step = 'list' }, @{ Step = 'unlock' }) {
        if ($Step -eq 'list') { $script:State.ListExit = 128 } else { $script:State.UnlockExit = 128 }
        $run = Invoke-LauncherUnderTest
        $run.Lines | Should -Be @("AGENT_LOCK_GIT_FAILED: /synthetic-worktrees/agent-a: $Step exited 128")
        $run.ExitCode | Should -Be 1
    }
    It 'writes FOREIGN_REASON for an empty reason' {
        $run = Invoke-LauncherUnderTest -LockLine 'locked'
        $run.Lines | Should -Be @('AGENT_LOCK_FOREIGN_REASON: /synthetic-worktrees/agent-a: ')
        $run.ExitCode | Should -Be 1
    }
    It 'writes USAGE for a <Case> path' -ForEach @(
        @{ Case = 'missing'; Argument = @{} }
        @{ Case = 'null'; Argument = @{ WorktreePath = $null } }
        @{ Case = 'blank'; Argument = @{ WorktreePath = '  ' } }
        @{ Case = 'relative'; Argument = @{ WorktreePath = '.claude/worktrees/agent-a' } }
        @{ Case = 'drive-relative'; Argument = @{ WorktreePath = 'C:agent-a' } }
        @{ Case = 'two-line'; Argument = @{ WorktreePath = "/synthetic-worktrees/agent-a`nx" } }
    ) {
        $run = Invoke-LauncherUnderTest -Argument $Argument
        $run.Lines.Count | Should -Be 1
        $run.Lines[0] | Should -BeLike 'AGENT_LOCK_USAGE: *'
        $run.ExitCode | Should -Be 2
        $script:State.GitCalls.Count | Should -Be 0
    }
    It 'accepts the absolute path <Path>' -ForEach @(@{ Path = '/synthetic-worktrees/agent-a' }, @{ Path = 'C:\synthetic\agent-a' }, @{ Path = 'C:/synthetic/agent-a' }, @{ Path = '\\server\share\agent-a' }) {
        $run = Invoke-LauncherUnderTest -Argument @{ WorktreePath = $Path; RepositoryRoot = '/synthetic-worktrees/main' } -Root $Path
        $run.Lines | Should -Be @("AGENT_LOCK_UNLOCKED: $Path")
    }
    It 'writes exactly one line for <Code>' -ForEach @(
        @{ Code = 'UNLOCKED'; Setup = { } }
        @{ Code = 'NOT_LOCAL'; Setup = { $script:State.Present = $false } }
        @{ Code = 'PID_ALIVE'; Setup = { $script:State.Running = $true } }
        @{ Code = 'GIT_FAILED'; Setup = { $script:State.ListExit = -1 } }
    ) {
        . $Setup
        $run = Invoke-LauncherUnderTest
        $run.Lines.Count | Should -Be 1
        $run.Lines[0] | Should -BeLike "AGENT_LOCK_$($Code): *"
        $run.Lines[0] | Should -Not -Match '[\r\n]'
    }
    It 'writes its line to standard output by default' {
        $script:State.Listing = @("worktree $($script:Target)", '')
        $original = [Console]::Out
        $writer = [System.IO.StringWriter]::new()
        try {
            [Console]::SetOut($writer)
            & $script:Launcher -WorktreePath $script:Target -RepositoryRoot '/synthetic-worktrees/main'
        } finally { [Console]::SetOut($original) }
        $writer.ToString().TrimEnd([char[]] "`r`n") | Should -BeExactly 'AGENT_LOCK_NOT_LOCKED: /synthetic-worktrees/agent-a'
    }
    It 'resolves RepositoryRoot for <Case>' -ForEach @(@{ Case = 'the default'; Root = '' }, @{ Case = 'a supplied value'; Root = '/synthetic-worktrees/main' }) {
        $argument = @{ WorktreePath = $script:Target }
        if ($Root) { $argument.RepositoryRoot = $Root }
        $expected = if ($Root) { $Root } else { (Get-Location).Path }
        $null = Invoke-LauncherUnderTest -Argument $argument
        $script:State.GitCalls[0] | Should -BeExactly "-C $expected worktree list --porcelain"
    }
    It 'discloses the policy-level control' {
        ((Get-Content -Raw -LiteralPath $script:Launcher) -split '#>', 2, 'SimpleMatch')[0] | Should -Match 'policy-level control'
    }
}
