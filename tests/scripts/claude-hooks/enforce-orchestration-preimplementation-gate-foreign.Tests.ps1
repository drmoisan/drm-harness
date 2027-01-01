#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Foreign-repository predicate rows for the Claude preimplementation gate (issue #1292).

.DESCRIPTION
    Drives Test-OrchestrationGateForeignRepositoryCommand and the common-directory seam of
    .claude/hooks/enforce-orchestration-preimplementation-gate-foreign.ps1. The F rows cover conditions 1
    to 5, the A rows cover the command shape of condition 3 (nested-command options, environment
    assignments, and shell-divergent selectors), the S rows cover the seam, and the H rows cover the
    baseline helper. The Codex suite carries the same rows.

    Unless a row states otherwise, the listing names the session root and two synthetic worktrees,
    and every path outside the session root reads a distinct common directory, so a rejected command
    would be foreign without the check under test. In a command, `<o>` is the foreign repository,
    `<s>` the session root, and `<i>` a registered worktree. No row creates a file, reads a clock,
    or starts git.
#>

BeforeAll {
    . (Resolve-Path "$PSScriptRoot/../../../.claude/hooks/enforce-orchestration-preimplementation-gate.ps1").Path
    # Captured before the first baseline call, which replaces the seam name with a mock.
    $script:RealCommonDirSeam = ${function:Get-OrchestrationGateRepositoryCommonDir}
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
    Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-EpicScopeCheckpointText', 'Get-WorktreeRunCheckpointText' -Surface 'Claude'
    Register-EpicStateBaselineMock -Seam 'Get-CheckpointContent', 'Get-EpicCheckpointContent', 'Get-ParallelCheckpointContent', 'Get-WorktreeResolutionGitFileText' -Surface 'Codex'

    $script:Session = ConvertTo-HookTargetWorktreeNormalizedPath -Path (Get-Location).Path
    $script:Listing = "worktree $($script:Session)`nbranch refs/heads/main`n`nworktree /synthetic-worktrees/registered-item`nbranch refs/heads/feature/item`n`nworktree /synthetic-worktrees/stale-item`nbranch refs/heads/feature/stale`nprunable gitdir file points to non-existent location`n"

    # Register the listing and the common-directory mocks. Each filter compares the forward-slash form.
    function Set-ForeignFixture {
        [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Registers Pester mocks for one test only; it changes no system state.')]
        param([AllowNull()][object] $TargetCommonDir = '/synthetic-repos/other/.git', [AllowNull()][object] $SessionCommonDir = "$($script:Session)/.git")
        $listing = $script:Listing
        $targetValue = $TargetCommonDir
        $sessionValue = $SessionCommonDir
        Mock Get-OrchestrationGateWorktreeList { $listing }.GetNewClosure()
        Mock Get-OrchestrationGateRepositoryCommonDir { $targetValue }.GetNewClosure()
        Mock Get-OrchestrationGateRepositoryCommonDir { $sessionValue }.GetNewClosure() -ParameterFilter { $Path.Replace('\', '/') -eq $script:Session }
    }

    function Resolve-ForeignCommand {
        param([string] $Command)
        return $Command.Replace('<o>', '/synthetic-repos/other').Replace('<s>', $script:Session).Replace('<i>', '/synthetic-worktrees/registered-item')
    }

    # Evaluate one command and assert the result and the exact listing and common-directory call counts.
    function Assert-ForeignResult {
        param([string] $Command, [bool] $Expected, [int] $ListingCall, [int] $CommonDirCall)
        $text = Resolve-ForeignCommand -Command $Command
        $actual = Test-OrchestrationGateForeignRepositoryCommand -Command $text
        $actual | Should -BeOfType [bool]
        $actual | Should -Be $Expected -Because "the command is: $text"
        Should -Invoke Get-OrchestrationGateWorktreeList -Times $ListingCall -Exactly
        Should -Invoke Get-OrchestrationGateRepositoryCommonDir -Times $CommonDirCall -Exactly
    }
}

Describe 'Claude foreign-repository predicate (issue #1292)' {
    BeforeEach { Set-ForeignFixture }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    Context 'commands that are foreign' {
        It 'F1 returns true for a git -C add aimed at a repository outside the session root and every registered worktree' {
            Assert-ForeignResult -Command 'git -C <o> add -- f' -Expected $true -ListingCall 1 -CommonDirCall 2
        }

        It 'F2 returns true for a chained add and commit that carry the same foreign selector' {
            Assert-ForeignResult -Command 'git -C <o> add -- f && git -C <o> commit -m m' -Expected $true -ListingCall 1 -CommonDirCall 2
        }

        It 'F27 returns true for a foreign commit with a literal message' {
            Assert-ForeignResult -Command 'git -C <o> commit -m "a literal message"' -Expected $true -ListingCall 1 -CommonDirCall 2
        }

        It 'F29 returns true for a sibling path that shares the textual prefix of a registered root' {
            Assert-ForeignResult -Command 'git -C <i>-2 add f' -Expected $true -ListingCall 1 -CommonDirCall 2
        }

        It 'F30 reads the common directory once per distinct target and once for the session root' {
            Assert-ForeignResult -Command 'git -C <o> add f && git -C <o> commit -m m && git -C /synthetic-repos/second add f' -Expected $true -ListingCall 1 -CommonDirCall 3
        }

        It 'F32 returns true for an absolute add operand inside the foreign repository' {
            Assert-ForeignResult -Command 'git -C <o> add <o>/src/f' -Expected $true -ListingCall 1 -CommonDirCall 2
        }

        It 'F35 returns true for <Form>' -ForEach @(
            @{ Form = 'a commit whose single-quoted message holds special characters'; Command = "git -C <o> commit -m '<a@b.c> (x)'" }
            @{ Form = 'an add and a commit chained with a semicolon'; Command = 'git -C <o> add f; git -C <o> commit -m m' }
            @{ Form = 'an add and a commit chained with a line feed'; Command = "git -C <o> add f`ngit -C <o> commit -m m" }
            @{ Form = 'an add and a commit chained with a carriage return and line feed'; Command = "git -C <o> add f`r`ngit -C <o> commit -m m" }
        ) {
            Assert-ForeignResult -Command $Command -Expected $true -ListingCall 1 -CommonDirCall 2
        }

        It 'A1 returns true for <Form>' -ForEach @(
            @{ Form = 'a selector quoted as a whole that holds a space'; Command = "git -C '/synthetic-repos/with space' add f" }
            @{ Form = 'repeated spaces between the words'; Command = 'git   -C   <o>   add   f' }
        ) {
            Assert-ForeignResult -Command $Command -Expected $true -ListingCall 1 -CommonDirCall 2
        }
    }

    Context 'conditions 1 and 2: every segment resolves to a target outside the session root' {
        It 'F7 returns false for a variable selector' {
            Assert-ForeignResult -Command 'git -C $W add f' -Expected $false -ListingCall 0 -CommonDirCall 0
        }

        It 'F8 returns false for a <Form> selector' -ForEach @(
            @{ Form = 'relative'; Command = 'git -C ../other add f' }
            @{ Form = 'backslash'; Command = "git -C '\synthetic-repos\other' add f" }
            @{ Form = 'dot-segment'; Command = 'git -C /synthetic-repos/../other add f' }
            @{ Form = 'missing value'; Command = 'git -C' }
        ) {
            Assert-ForeignResult -Command $Command -Expected $false -ListingCall 0 -CommonDirCall 0
        }

        It 'F11 returns false for <Form>' -ForEach @(
            @{ Form = 'GIT_DIR='; Command = 'GIT_DIR=/synthetic-repos/x/.git git -C <o> add f' }
            @{ Form = 'GIT_WORK_TREE='; Command = 'GIT_WORK_TREE=/synthetic-repos/x git -C <o> add f' }
            @{ Form = 'GIT_COMMON_DIR='; Command = 'GIT_COMMON_DIR=/synthetic-repos/x/.git git -C <o> add f' }
            @{ Form = 'GIT_INDEX_FILE='; Command = 'GIT_INDEX_FILE=/synthetic-repos/x/index git -C <o> add f' }
            @{ Form = '--git-dir='; Command = 'git --git-dir=/synthetic-repos/x/.git -C <o> add f' }
            @{ Form = '--work-tree='; Command = 'git --work-tree=/synthetic-repos/x -C <o> add f' }
            @{ Form = '-c core.worktree='; Command = 'git -c core.worktree=/synthetic-repos/x -C <o> add f' }
            @{ Form = 'a directory change'; Command = 'cd <o> && git -C <o> add f' }
            @{ Form = 'an unmodelled git option'; Command = 'git --unmodelled-option -C <o> add f' }
            @{ Form = 'a wrapper-led git'; Command = 'env git -C <o> add f' }
        ) {
            Assert-ForeignResult -Command $Command -Expected $false -ListingCall 0 -CommonDirCall 0
        }

        It 'F3 returns false for a selector equal to the session root' {
            Assert-ForeignResult -Command 'git -C <s> add f' -Expected $false -ListingCall 0 -CommonDirCall 0
        }

        It 'F10 returns false for a foreign add chained with a non-git segment' {
            Assert-ForeignResult -Command 'git -C <o> add -- f && pytest' -Expected $false -ListingCall 0 -CommonDirCall 0
        }

        It 'F33 returns false for a foreign add chained with a git segment that has no selector' {
            Assert-ForeignResult -Command 'git -C <o> add f && git add g' -Expected $false -ListingCall 0 -CommonDirCall 0
        }

        It 'F24 returns false for two absolute selectors where the <Position> names the session root' -ForEach @(
            @{ Position = 'first'; Command = 'git -C <s> -C <o> add f' }
            @{ Position = 'second'; Command = 'git -C <o> -C <s> add f' }
        ) {
            Assert-ForeignResult -Command $Command -Expected $false -ListingCall 0 -CommonDirCall 0
        }
    }

    Context 'condition 3: the command text is literal and read the same way by every shell' {
        It 'F9 returns false for a selector holding <Character>' -ForEach @(
            '*', '?', '[', ']', '{', '}', '~' | ForEach-Object { @{ Character = $_ } }
        ) {
            Assert-ForeignResult -Command "git -C '/synthetic-repos/o${Character}r' add f" -Expected $false -ListingCall 0 -CommonDirCall 0
        }

        It 'F18 returns false for a literal absolute selector holding a variable' {
            Assert-ForeignResult -Command 'git -C /synthetic-repos/$X add f' -Expected $false -ListingCall 0 -CommonDirCall 0
        }

        It 'F19 returns false for an unresolved add operand' {
            Assert-ForeignResult -Command 'git -C <o> add <o>/$F' -Expected $false -ListingCall 0 -CommonDirCall 0
        }

        It 'F34 returns false for a command whose text is not read the same way by every shell or redirects (<Form>)' -ForEach @(
            @{ Form = 'unquoted here-document holding a substitution'; Command = "git -C <o> commit -F - <<EOF`n`$(git add x)`nEOF" }
            @{ Form = 'file redirection'; Command = 'git -C <o> add f > s.ps1' }
            @{ Form = 'backslash before a closing double quote'; Command = 'git -C <o> commit -m "a\" ; git add g #"' }
            @{ Form = 'typographic quote'; Command = "git -C <o> commit -m `"a$([char]0x201C)`" ; git add g #`"" }
            @{ Form = 'lone carriage return'; Command = "git -C <o> add f`rgit add g" }
        ) {
            Assert-ForeignResult -Command $Command -Expected $false -ListingCall 0 -CommonDirCall 0
        }

        It 'F26 returns false for a command holding a <Form> substitution' -ForEach @(
            @{ Form = 'quoted message'; Command = 'git -C <o> commit -m "$(date)"' }
            @{ Form = 'unquoted message'; Command = 'git -C <o> commit -m $(date)' }
            @{ Form = 'unquoted operand'; Command = 'git -C <o> add $(git -C <o> ls-files)' }
        ) {
            Assert-ForeignResult -Command $Command -Expected $false -ListingCall 0 -CommonDirCall 0
        }

        It 'F17 starts no listing call and no common-dir read for a command that fails a textual condition' {
            Assert-ForeignResult -Command 'git -C <o> add f > s.ps1 && git -C ../other add f' -Expected $false -ListingCall 0 -CommonDirCall 0
        }
    }

    Context 'condition 3: no segment can run a nested command in this repository' {
        It 'A2 returns false for the git option form <Form>' -ForEach @(
            @{ Form = '-c core.editor after the selector'; Command = "git -C <o> -c core.editor='git add g' commit" }
            @{ Form = '-c core.editor before the selector'; Command = "git -c core.editor='git add g' -C <o> commit" }
            @{ Form = '-c with another key'; Command = "git -C <o> -c core.hooksPath=/synthetic-hooks commit -m m" }
            @{ Form = '--exec-path='; Command = 'git -C <o> --exec-path=/synthetic-bin commit -m m' }
            @{ Form = '--namespace='; Command = 'git -C <o> --namespace=n commit -m m' }
            @{ Form = '-p'; Command = 'git -C <o> -p commit -m m' }
        ) {
            Assert-ForeignResult -Command $Command -Expected $false -ListingCall 0 -CommonDirCall 0
        }

        It 'A3 returns false for <Form> even when the target resolver accepts the option' -ForEach @(
            @{ Form = '--config-env=<x>'; Command = 'git -C <o> --config-env=core.editor=E commit' }
            @{ Form = '--config-env <x>'; Command = 'git -C <o> --config-env core.editor=E commit' }
        ) {
            # The resolver rejects this option today; the mock accepts it, so only the shape check rejects.
            Mock Get-OrchestrationCommandTarget { [pscustomobject]@{ Resolved = $true; Targets = [string[]]@('/synthetic-repos/other'); ReasonCode = ''; Detail = '' } }
            Assert-ForeignResult -Command $Command -Expected $false -ListingCall 0 -CommonDirCall 0
        }

        It 'A4 returns false for a leading <Name>= assignment' -ForEach @(
            'GIT_EDITOR', 'GIT_SEQUENCE_EDITOR', 'GIT_PAGER', 'GIT_SSH_COMMAND', 'GIT_CONFIG_COUNT', 'EDITOR', 'VISUAL', 'PAGER', 'PATH', 'UNRELATED' | ForEach-Object { @{ Name = $_ } }
        ) {
            Assert-ForeignResult -Command "${Name}='git add g' git -C <o> commit" -Expected $false -ListingCall 0 -CommonDirCall 0
        }

        It 'A5 returns false for a PowerShell stop-parsing token' {
            Assert-ForeignResult -Command "git -C <o> commit --% -m 'a | git add g #'" -Expected $false -ListingCall 0 -CommonDirCall 0
        }

        It 'A6 returns false for the foreign subcommand form <Form>' -ForEach @(
            @{ Form = 'rebase --exec'; Command = "git -C <o> rebase --exec 'git add g' main" }
            @{ Form = 'submodule foreach chained after an add'; Command = "git -C <o> add f && git -C <o> submodule foreach 'git add g'" }
            @{ Form = 'bisect run'; Command = 'git -C <o> bisect run git add g' }
            @{ Form = 'archive into the session root'; Command = 'git -C <o> add f && git -C <o> archive -o <s>/x.ps1 main' }
            @{ Form = 'commit-tree'; Command = 'git -C <o> commit-tree abc -m m' }
        ) {
            Assert-ForeignResult -Command $Command -Expected $false -ListingCall 0 -CommonDirCall 0
        }

        It 'A7 returns false for a selector that <Form>' -ForEach @(
            @{ Form = 'PowerShell ends at a closing quote'; Command = "git -C '<o>'add commit" }
            @{ Form = 'is quoted in part'; Command = "git -C <o>'x' add f" }
            @{ Form = 'holds a no-break space outside quotes'; Command = "git -C <o>$([char]0xA0)add commit" }
        ) {
            Assert-ForeignResult -Command $Command -Expected $false -ListingCall 0 -CommonDirCall 0
        }
    }

    Context 'condition 4: containment against the session root and every registered root' {
        It 'F4 returns false for a selector naming a registered worktree root' {
            Assert-ForeignResult -Command 'git -C <i> add f' -Expected $false -ListingCall 1 -CommonDirCall 0
        }

        It 'F5 returns false for a selector that is the <Ancestor> of the session root' -ForEach @(
            @{ Ancestor = 'parent directory' }
            @{ Ancestor = 'filesystem root' }
        ) {
            $ancestorPath = if ($Ancestor -eq 'parent directory') { Split-Path -Path $script:Session -Parent } else { [System.IO.Path]::GetPathRoot($script:Session) }
            Assert-ForeignResult -Command "git -C '$($ancestorPath.Replace('\', '/'))' add f" -Expected $false -ListingCall 1 -CommonDirCall 0
        }

        It 'F6 returns false for a selector under the session root' {
            Assert-ForeignResult -Command 'git -C <s>/docs add f' -Expected $false -ListingCall 1 -CommonDirCall 0
        }

        It 'F12 returns false when the worktree listing throws' {
            # Arrange
            Mock Get-OrchestrationGateWorktreeList { throw 'simulated listing failure (issue #1292)' }
            $script:OrchestrationGateWorktreeListFailed = 'unchanged'
            try {
                # Act and Assert
                Assert-ForeignResult -Command 'git -C <o> add f' -Expected $false -ListingCall 1 -CommonDirCall 0
                $script:OrchestrationGateWorktreeListFailed | Should -Be 'unchanged'
            } finally {
                $script:OrchestrationGateWorktreeListFailed = $false
            }
        }

        It 'F13 returns false when the worktree listing names no worktree' {
            Mock Get-OrchestrationGateWorktreeList { '' }
            Assert-ForeignResult -Command 'git -C <o> add f' -Expected $false -ListingCall 1 -CommonDirCall 0
        }

        It 'F20 returns false for an absolute add operand under the session root' {
            Assert-ForeignResult -Command 'git -C <o> add <s>/f' -Expected $false -ListingCall 1 -CommonDirCall 0
        }

        It 'F21 returns false for a selector under a registered worktree root' {
            Assert-ForeignResult -Command 'git -C <i>/src add f' -Expected $false -ListingCall 1 -CommonDirCall 0
        }

        It 'F22 returns false for a selector that is an ancestor of a registered worktree root' {
            Assert-ForeignResult -Command 'git -C /synthetic-worktrees add f' -Expected $false -ListingCall 1 -CommonDirCall 0
        }

        It 'F23 returns false for a selector naming a prunable registered root' {
            Assert-ForeignResult -Command 'git -C /synthetic-worktrees/stale-item add f' -Expected $false -ListingCall 1 -CommonDirCall 0
        }

        It 'F25 returns false for two absolute selectors where the <Position> names a registered worktree' -ForEach @(
            @{ Position = 'first'; Command = 'git -C <i> -C <o> add f' }
            @{ Position = 'second'; Command = 'git -C <o> -C <i> add f' }
        ) {
            Assert-ForeignResult -Command $Command -Expected $false -ListingCall 1 -CommonDirCall 0
        }

        It 'F28 returns false for a <Spelling>' -ForEach @(
            @{ Spelling = 'trailing-slash spelling of the session root'; ListingCall = 1 }
            @{ Spelling = 'case variant of the session root'; ListingCall = 0 }
            @{ Spelling = 'case variant of the registered worktree root'; ListingCall = 1 }
        ) {
            $selector = switch -Wildcard ($Spelling) {
                'trailing-slash*' { "$($script:Session)/"; break }
                '*the session root' { $script:Session.ToUpperInvariant(); break }
                default { '/SYNTHETIC-WORKTREES/Registered-Item' }
            }
            Assert-ForeignResult -Command "git -C $selector add f" -Expected $false -ListingCall $ListingCall -CommonDirCall 0
        }

        It 'F31 returns false for an absolute add operand under a registered worktree root' {
            Assert-ForeignResult -Command 'git -C <o> add <i>/f' -Expected $false -ListingCall 1 -CommonDirCall 0
        }
    }

    Context 'condition 5: a different common directory' {
        It 'F14 returns false when the common directory of the target cannot be read' {
            Set-ForeignFixture -TargetCommonDir $null
            Assert-ForeignResult -Command 'git -C <o> add f' -Expected $false -ListingCall 1 -CommonDirCall 2
        }

        It 'F15 returns false when the common directory of the session root cannot be read' {
            Set-ForeignFixture -SessionCommonDir $null
            Assert-ForeignResult -Command 'git -C <o> add f' -Expected $false -ListingCall 1 -CommonDirCall 1
        }

        It 'F16 returns false when the target shares the session common directory through <Spelling>' -ForEach @(
            @{ Spelling = 'an identical value' }
            @{ Spelling = 'a case variant' }
            @{ Spelling = 'backslash separators' }
        ) {
            $shared = "$($script:Session)/.git"
            $value = switch ($Spelling) { 'a case variant' { $shared.ToUpperInvariant() } 'backslash separators' { $shared.Replace('/', '\') } default { $shared } }
            Set-ForeignFixture -TargetCommonDir $value
            Assert-ForeignResult -Command 'git -C <o> add f' -Expected $false -ListingCall 1 -CommonDirCall 2
        }
    }

    Context 'the common-directory seam' {
        It 'S1 the common-dir seam returns the normalized path when the git wrapper exits 0' {
            Mock Invoke-OrchestrationGateForeignGitExe { [pscustomobject]@{ ExitCode = 0; Output = "C:\synthetic\repo\.git`r`n" } }
            & $script:RealCommonDirSeam -Path '/synthetic-repos/other' | Should -Be 'C:/synthetic/repo/.git'
            Should -Invoke Invoke-OrchestrationGateForeignGitExe -Times 1 -Exactly -ParameterFilter {
                ($GitArgs -join '|') -ceq '-C|/synthetic-repos/other|rev-parse|--path-format=absolute|--git-common-dir'
            }
        }

        It 'S2 the common-dir seam returns null on a non-zero exit' {
            Mock Invoke-OrchestrationGateForeignGitExe { [pscustomobject]@{ ExitCode = 128; Output = '/synthetic-repos/other/.git' } }
            & $script:RealCommonDirSeam -Path '/synthetic-repos/other' | Should -BeNullOrEmpty
            Should -Invoke Invoke-OrchestrationGateForeignGitExe -Times 1 -Exactly
        }

        It 'S3 the common-dir seam returns null when the git wrapper throws' {
            Mock Invoke-OrchestrationGateForeignGitExe { throw 'simulated start failure (issue #1292)' }
            & $script:RealCommonDirSeam -Path '/synthetic-repos/other' | Should -BeNullOrEmpty
            Should -Invoke Invoke-OrchestrationGateForeignGitExe -Times 1 -Exactly
        }

        It 'S4 the common-dir seam returns null on empty output' {
            Mock Invoke-OrchestrationGateForeignGitExe { [pscustomobject]@{ ExitCode = 0; Output = " `n" } }
            & $script:RealCommonDirSeam -Path '/synthetic-repos/other' | Should -BeNullOrEmpty
            Should -Invoke Invoke-OrchestrationGateForeignGitExe -Times 1 -Exactly
        }
    }
}

Describe 'Claude baseline helper mocks of the foreign-repository exit (issue #1292)' {
    It 'H1 the baseline helper mocks the common-dir seam to null' {
        Mock Invoke-OrchestrationGateForeignGitExe { throw 'the seam body must not run' }
        Get-OrchestrationGateRepositoryCommonDir -Path '/synthetic-repos/other' | Should -BeNullOrEmpty
        Should -Invoke Get-OrchestrationGateRepositoryCommonDir -Times 1 -Exactly
        Should -Invoke Invoke-OrchestrationGateForeignGitExe -Times 0 -Exactly
    }

    It 'H2 the baseline helper mocks the worktree listing to an empty string when no call requests Get-CheckpointContent' {
        # Arrange: loading the helper again resets its seam flag.
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        Register-EpicStateBaselineMock -Seam 'Get-EpicCheckpointContent' -Surface 'Codex'

        # Act and Assert
        Get-OrchestrationGateWorktreeList -SessionRoot $script:Session | Should -BeExactly ''
        Assert-ForeignResult -Command 'git -C <o> add -- f' -Expected $false -ListingCall 2 -CommonDirCall 0
    }

    It 'H3 the baseline helper keeps the session-root listing when a later call omits Get-CheckpointContent' {
        # Arrange: loading the helper again resets its seam flag.
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        Register-EpicStateBaselineMock -Seam 'Get-CheckpointContent' -Surface 'Codex'
        Register-EpicStateBaselineMock -Seam 'Get-EpicCheckpointContent' -Surface 'Codex'

        # Act and Assert
        Get-OrchestrationGateWorktreeList -SessionRoot $script:Session | Should -Be "worktree $((Get-Location).Path.Replace('\', '/'))"
    }
}
