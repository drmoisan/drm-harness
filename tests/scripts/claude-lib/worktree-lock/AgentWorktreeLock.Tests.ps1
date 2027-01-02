#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Agent worktree lock helper, AgentWorktreeLock.psm1 (issue #1298).

.DESCRIPTION
    Pure functions take in-memory values. The unlock rows mock the git, process, and directory
    seams in module scope, and the seam rows mock the cmdlet below the seam. No git runs, and no
    lock of this repository is touched.
#>

BeforeAll {
    # Resolve the repository root four levels up: worktree-lock -> claude-lib -> scripts -> tests.
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $script:ModuleFile = Join-Path $script:RepoRoot '.claude/lib/worktree-lock/AgentWorktreeLock.psm1'
    Import-Module $script:ModuleFile -ErrorAction Stop
    $script:Target = '/synthetic-worktrees/agent-a'
    $script:Main = '/synthetic-worktrees/main'
    $script:Reason = 'claude agent a1b2-c_3 (pid 4242)'

    function Get-UnlockFactFixture {
        # Facts that decide UNLOCK; each row overrides facts.
        param([hashtable] $Override = @{})
        $facts = @{ ListingExitCode = 0; Found = $true; Locked = $true; LockReason = $script:Reason; DirectoryPresent = $true; ProcessRunning = $false }
        foreach ($key in $Override.Keys) { $facts[$key] = $Override[$key] }
        return $facts
    }
}

AfterAll { Remove-Module -Name AgentWorktreeLock -Force -ErrorAction SilentlyContinue }

Describe 'ConvertFrom-AgentWorktreeLockReason' {
    It 'parses a reason without start' {
        $parsed = ConvertFrom-AgentWorktreeLockReason -Reason 'claude agent a1b2-c_3 (pid 4242)'
        $parsed.AgentId | Should -BeExactly 'a1b2-c_3'
        $parsed.ProcessId | Should -BeOfType [int]
        $parsed.ProcessId | Should -Be 4242
        $null -eq $parsed.StartTime | Should -BeTrue
    }
    It 'parses a reason with start' {
        $parsed = ConvertFrom-AgentWorktreeLockReason -Reason 'claude agent agent-a1b2 (pid 4242 start 987654)'
        $parsed.AgentId | Should -BeExactly 'agent-a1b2'
        $parsed.StartTime | Should -BeOfType [string]
        $parsed.StartTime | Should -BeExactly '987654'
    }
    It 'rejects surrounding text <Case>' -ForEach @(
        @{ Case = 'empty'; Reason = '' }
        @{ Case = 'null'; Reason = $null }
        @{ Case = 'leading text'; Reason = 'x claude agent a1b2 (pid 4242)' }
        @{ Case = 'trailing text'; Reason = 'claude agent a1b2 (pid 4242) x' }
        @{ Case = 'trailing LF'; Reason = "claude agent a1b2 (pid 4242)`n" }
    ) {
        ConvertFrom-AgentWorktreeLockReason -Reason $Reason | Should -BeNullOrEmpty
    }
    It 'rejects form <Case>' -ForEach @(
        @{ Case = 'another case'; Reason = 'Claude agent a1b2 (pid 4242)' }
        @{ Case = 'a quoted reason'; Reason = '"claude agent a1b2 (pid 4242)"' }
        @{ Case = 'an agent id with a dot'; Reason = 'claude agent a.b (pid 4242)' }
    ) {
        ConvertFrom-AgentWorktreeLockReason -Reason $Reason | Should -BeNullOrEmpty
    }
    It 'handles pid boundary <Value>' -ForEach @(@{ Value = '0'; Accepted = $false }, @{ Value = '04242'; Accepted = $false }, @{ Value = '-4242'; Accepted = $false }, @{ Value = '2147483648'; Accepted = $false }, @{ Value = '2147483647'; Accepted = $true }) {
        $parsed = ConvertFrom-AgentWorktreeLockReason -Reason "claude agent a1b2 (pid $Value)"
        ($null -ne $parsed) | Should -Be $Accepted
        if ($Accepted) { $parsed.ProcessId | Should -Be ([int]::MaxValue) }
    }
    It 'rejects start form <Case>' -ForEach @(@{ Case = 'without digits'; Tail = ' start ' }, @{ Case = 'with letters'; Tail = ' start 12ab' }, @{ Case = 'with two spaces'; Tail = '  start 12' }) {
        ConvertFrom-AgentWorktreeLockReason -Reason "claude agent a1b2 (pid 4242$Tail)" | Should -BeNullOrEmpty
    }
}

Describe 'seams' {
    It 'reports not running for no such process' {
        Mock Get-Process -ModuleName AgentWorktreeLock { throw [System.Management.Automation.ErrorRecord]::new([System.InvalidOperationException]::new('no such process'), 'NoProcessFoundForGivenId,Microsoft.PowerShell.Commands.GetProcessCommand', 'ObjectNotFound', $Id) }
        Test-AgentWorktreeProcessRunning -ProcessId 4242 | Should -BeFalse
        Should -Invoke Get-Process -ModuleName AgentWorktreeLock -Times 1 -Exactly -ParameterFilter { $Id -eq 4242 }
    }
    It 'reports running for <Case>' -ForEach @(@{ Case = 'a found process'; ErrorId = '' }, @{ Case = 'another error'; ErrorId = 'AccessDenied' }) {
        $script:ErrorId = $ErrorId
        Mock Get-Process -ModuleName AgentWorktreeLock {
            if ($script:ErrorId) { throw [System.Management.Automation.ErrorRecord]::new([System.InvalidOperationException]::new('the query failed'), $script:ErrorId, 'PermissionDenied', $Id) }
            [pscustomobject]@{ Id = 4242 }
        }
        Test-AgentWorktreeProcessRunning -ProcessId 4242 | Should -BeTrue
    }
    It 'reports directory presence <Case>' -ForEach @(@{ Case = 'present'; Present = $true }, @{ Case = 'absent'; Present = $false }) {
        $script:Present = $Present
        Mock Test-Path -ModuleName AgentWorktreeLock { $script:Present }
        Test-AgentWorktreeDirectoryPresent -Path $script:Target | Should -Be $Present
        Should -Invoke Test-Path -ModuleName AgentWorktreeLock -Times 1 -Exactly -ParameterFilter { $LiteralPath -eq '/synthetic-worktrees/agent-a' -and $PathType -eq 'Container' }
    }
}

Describe 'Get-AgentWorktreeLockStanza' {
    It 'reads the lock stanza for <Case>' -ForEach @(
        @{ Case = 'a reason'; Lines = @('worktree /synthetic-worktrees/agent-a', 'branch refs/heads/a', 'locked claude agent a1b2 (pid 4242)', ''); Found = $true; Locked = $true; Reason = 'claude agent a1b2 (pid 4242)' }
        @{ Case = 'a bare locked line'; Lines = @('worktree /synthetic-worktrees/agent-a', 'locked', ''); Found = $true; Locked = $true; Reason = '' }
        @{ Case = 'no locked line'; Lines = @('worktree /synthetic-worktrees/agent-a', 'branch refs/heads/locked', ''); Found = $true; Locked = $false; Reason = '' }
        @{ Case = 'a lock on another worktree'; Lines = @('worktree /synthetic-worktrees/agent-a', '', 'worktree /synthetic-worktrees/agent-b', 'locked x', ''); Found = $true; Locked = $false; Reason = '' }
        @{ Case = 'no stanza'; Lines = @('worktree /synthetic-worktrees/agent-b', 'locked x', ''); Found = $false; Locked = $false; Reason = '' }
        @{ Case = 'an empty listing'; Lines = @(); Found = $false; Locked = $false; Reason = '' }
    ) {
        $stanza = Get-AgentWorktreeLockStanza -PorcelainText $Lines -WorktreePath $script:Target
        $stanza.Found | Should -Be $Found
        $stanza.Locked | Should -Be $Locked
        $stanza.LockReason | Should -BeExactly $Reason
    }
    It 'compares roots for <Case>' -ForEach @(
        @{ Case = 'separator style'; Root = 'C:/synthetic/agent-a'; Path = 'C:\synthetic\agent-a'; Equal = $true }
        @{ Case = 'POSIX case'; Root = '/synthetic-worktrees/Agent-A'; Path = '/synthetic-worktrees/agent-a'; Equal = $false }
        @{ Case = 'drive-letter case'; Root = 'c:/Synthetic/agent-a'; Path = 'C:/synthetic/agent-a'; Equal = $true }
        @{ Case = 'UNC case'; Root = '//Server/share/agent-a'; Path = '\\server\share\agent-a'; Equal = $true }
        @{ Case = 'a longer root'; Root = '/synthetic-worktrees/agent-ab'; Path = '/synthetic-worktrees/agent-a'; Equal = $false }
    ) {
        (Get-AgentWorktreeLockStanza -PorcelainText @("worktree $Root", '') -WorktreePath $Path).Found | Should -Be $Equal
    }
}

Describe 'Get-AgentWorktreeUnlockDecision' {
    It 'decides <Code>' -ForEach @(
        @{ Code = 'UNLOCK'; Override = @{} }
        @{ Code = 'NOT_LOCKED'; Override = @{ Locked = $false } }
        @{ Code = 'NOT_REGISTERED'; Override = @{ Found = $false } }
        @{ Code = 'FOREIGN_REASON'; Override = @{ LockReason = 'held by the owner' } }
        @{ Code = 'NOT_LOCAL'; Override = @{ DirectoryPresent = $false } }
        @{ Code = 'PID_ALIVE'; Override = @{ ProcessRunning = $true } }
        @{ Code = 'GIT_FAILED'; Override = @{ ListingExitCode = 128 } }
    ) {
        (Get-AgentWorktreeUnlockDecision -Facts (Get-UnlockFactFixture $Override)).Code | Should -BeExactly $Code
    }
    It 'reports <Code> before later codes' -ForEach @(
        @{ Code = 'GIT_FAILED'; First = 0 }, @{ Code = 'NOT_REGISTERED'; First = 1 }, @{ Code = 'NOT_LOCKED'; First = 2 }, @{ Code = 'FOREIGN_REASON'; First = 3 }, @{ Code = 'NOT_LOCAL'; First = 4 }, @{ Code = 'PID_ALIVE'; First = 5 }
    ) {
        # Apply the condition of this code and of every later code.
        $conditions = @(@{ ListingExitCode = 128 }, @{ Found = $false }, @{ Locked = $false }, @{ LockReason = '' }, @{ DirectoryPresent = $false }, @{ ProcessRunning = $true })
        $override = @{}
        for ($index = $First; $index -lt $conditions.Count; $index++) { $override += $conditions[$index] }
        (Get-AgentWorktreeUnlockDecision -Facts (Get-UnlockFactFixture $override)).Code | Should -BeExactly $Code
    }
    It 'reports NOT_LOCAL when the pid is <Case>' -ForEach @(@{ Case = 'running'; Running = $true }, @{ Case = 'absent'; Running = $false }) {
        (Get-AgentWorktreeUnlockDecision -Facts (Get-UnlockFactFixture @{ DirectoryPresent = $false; ProcessRunning = $Running })).Code | Should -BeExactly 'NOT_LOCAL'
    }
    It 'reports PID_ALIVE for start <Case>' -ForEach @(@{ Case = 'absent'; Tail = '' }, @{ Case = 'of another process'; Tail = ' start 1' }) {
        (Get-AgentWorktreeUnlockDecision -Facts (Get-UnlockFactFixture @{ ProcessRunning = $true; LockReason = "claude agent a1b2 (pid 4242$Tail)" })).Code | Should -BeExactly 'PID_ALIVE'
    }
    It 'keeps the lock for an unreadable <Fact> fact' -ForEach @(@{ Fact = 'ListingExitCode'; Code = 'GIT_FAILED' }, @{ Fact = 'DirectoryPresent'; Code = 'NOT_LOCAL' }, @{ Fact = 'ProcessRunning'; Code = 'PID_ALIVE' }) {
        (Get-AgentWorktreeUnlockDecision -Facts (Get-UnlockFactFixture @{ $Fact = 'unknown' })).Code | Should -BeExactly $Code
    }
    It 'asks for the <Pending> fact when it is missing' -ForEach @(@{ Pending = 'Directory'; Override = @{ DirectoryPresent = $null; ProcessRunning = $null } }, @{ Pending = 'Process'; Override = @{ ProcessRunning = $null } }) {
        $decision = Get-AgentWorktreeUnlockDecision -Facts (Get-UnlockFactFixture $Override)
        $decision.Code | Should -BeExactly ''
        $decision.Pending | Should -BeExactly $Pending
    }
}

Describe 'Invoke-AgentWorktreeUnlock' {
    BeforeAll {
        # The state that leads to each decision other than UNLOCK.
        $script:Setup = @{
            GIT_FAILED     = { $script:ListExit = 128 }
            NOT_REGISTERED = { $script:Listing = @('worktree /synthetic-worktrees/main', '') }
            NOT_LOCKED     = { $script:Listing = @('worktree /synthetic-worktrees/agent-a', '') }
            FOREIGN_REASON = { $script:Listing = @('worktree /synthetic-worktrees/agent-a', 'locked held by the owner', '') }
            NOT_LOCAL      = { $script:Present = $false }
            PID_ALIVE      = { $script:Running = $true }
            UNLOCK         = { }
        }
    }
    BeforeEach {
        $script:ListExit = 0
        $script:UnlockExit = 0
        $script:Running = $false
        $script:Present = $true
        $script:Listing = @("worktree $($script:Main)", 'branch refs/heads/main', '', "worktree $($script:Target)", 'branch refs/heads/a', "locked $($script:Reason)", '')
        $script:GitCalls = [System.Collections.Generic.List[string]]::new()
        Mock Invoke-AgentWorktreeLockGitExe -ModuleName AgentWorktreeLock {
            $script:GitCalls.Add($GitArgs -join ' ')
            if ($GitArgs[3] -ceq 'list') { return [pscustomobject]@{ ExitCode = $script:ListExit; Output = [string[]] $script:Listing } }
            return [pscustomobject]@{ ExitCode = $script:UnlockExit; Output = [string[]] @() }
        }
        Mock Test-AgentWorktreeProcessRunning -ModuleName AgentWorktreeLock { $script:Running }
        Mock Test-AgentWorktreeDirectoryPresent -ModuleName AgentWorktreeLock { $script:Present }
    }

    It 'lists and unlocks with exact arguments' {
        $result = Invoke-AgentWorktreeUnlock -WorktreePath $script:Target -RepositoryRoot $script:Main
        $result.Code | Should -BeExactly 'UNLOCK'
        $result.ExitCode | Should -Be 0
        $script:GitCalls.ToArray() | Should -Be @(
            '-C /synthetic-worktrees/main worktree list --porcelain'
            '-C /synthetic-worktrees/main worktree unlock /synthetic-worktrees/agent-a'
        )
        Should -Invoke Test-AgentWorktreeProcessRunning -ModuleName AgentWorktreeLock -Times 1 -Exactly -ParameterFilter { $ProcessId -eq 4242 }
        Should -Invoke Test-AgentWorktreeDirectoryPresent -ModuleName AgentWorktreeLock -Times 1 -Exactly -ParameterFilter { $Path -ceq '/synthetic-worktrees/agent-a' }
    }
    It 'does not query a process for <Code>' -ForEach @(@{ Code = 'GIT_FAILED' }, @{ Code = 'NOT_REGISTERED' }, @{ Code = 'NOT_LOCKED' }, @{ Code = 'FOREIGN_REASON' }, @{ Code = 'NOT_LOCAL' }) {
        . $script:Setup[$Code]
        (Invoke-AgentWorktreeUnlock -WorktreePath $script:Target -RepositoryRoot $script:Main).Code | Should -BeExactly $Code
        Should -Invoke Test-AgentWorktreeProcessRunning -ModuleName AgentWorktreeLock -Times 0 -Exactly
    }
    It 'never unlocks for <Code>' -ForEach @(@{ Code = 'GIT_FAILED' }, @{ Code = 'NOT_REGISTERED' }, @{ Code = 'NOT_LOCKED' }, @{ Code = 'FOREIGN_REASON' }, @{ Code = 'NOT_LOCAL' }, @{ Code = 'PID_ALIVE' }) {
        . $script:Setup[$Code]
        (Invoke-AgentWorktreeUnlock -WorktreePath $script:Target -RepositoryRoot $script:Main).Code | Should -BeExactly $Code
        $script:GitCalls.ToArray() | Should -Be @('-C /synthetic-worktrees/main worktree list --porcelain')
    }
    It 'never passes a force flag' {
        foreach ($code in $script:Setup.Keys) {
            . $script:Setup[$code]
            $null = Invoke-AgentWorktreeUnlock -WorktreePath $script:Target -RepositoryRoot $script:Main
        }
        $script:GitCalls.Count | Should -BeGreaterOrEqual $script:Setup.Count
        @($script:GitCalls | Where-Object { @($_ -split ' ') -ccontains '--force' -or @($_ -split ' ') -ccontains '-f' }).Count | Should -Be 0
        Get-Content -Raw -LiteralPath $script:ModuleFile | Should -Not -Match "'(--force|-f)'"
    }
    It 'reports GIT_FAILED for <Step> exit <Code>' -ForEach @(@{ Step = 'list'; Code = 128 }, @{ Step = 'list'; Code = -1 }, @{ Step = 'unlock'; Code = 128 }, @{ Step = 'unlock'; Code = -1 }) {
        if ($Step -eq 'list') { $script:ListExit = $Code } else { $script:UnlockExit = $Code }
        $result = Invoke-AgentWorktreeUnlock -WorktreePath $script:Target -RepositoryRoot $script:Main
        $result.Code | Should -BeExactly 'GIT_FAILED'
        $result.Line | Should -BeExactly "AGENT_LOCK_GIT_FAILED: /synthetic-worktrees/agent-a: $Step exited $Code"
        $result.ExitCode | Should -Be 1
    }
    It 'honors WhatIf' {
        Invoke-AgentWorktreeUnlock -WorktreePath $script:Target -RepositoryRoot $script:Main -WhatIf | Should -BeNullOrEmpty
        $script:GitCalls.ToArray() | Should -Be @('-C /synthetic-worktrees/main worktree list --porcelain')
    }
    It 'discloses the policy-level control' {
        ((Get-Content -Raw -LiteralPath $script:ModuleFile) -split '#>', 2, 'SimpleMatch')[0] | Should -Match 'policy-level control'
    }
}
