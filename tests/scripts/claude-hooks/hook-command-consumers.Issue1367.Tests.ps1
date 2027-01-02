#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Gate behavior for a command on the line after an escaped backslash (issue #1367, rows GC-01 to GC-13).

.DESCRIPTION
    A POSIX shell runs the line after 'echo a \\' as its own command. Each gate that reads
    commands through the shared reader must therefore recognize a governed command there. Every
    gate has the faulty text (GC-01, GC-04, GC-05, GC-07), a control with one real continuation
    (GC-02, GC-06, GC-09, GC-10), and a control without a governed command (GC-03). GC-08, GC-11,
    and GC-12 are heredoc texts that the gates deny before and after the fix. GC-13 is a text with
    runs before CRLF and LF that keeps its recognition because its lines are joined as before.

    The spellings are ones that the gates admitted before the fix. Each hook is dot-sourced only
    in the BeforeAll of the Describe that holds its rows, and its mocks follow the dot-source.

    Determinism: pure string decisions; checkpoint content arrives only through mocked read
    seams. No temporary file, no child process, and no live executable. Each line break is
    composed as an escape sequence.
#>

BeforeDiscovery {
    $script:Runtimes = @(
        @{ Runtime = 'claude'; HookRoot = '.claude/hooks' }
        @{ Runtime = 'codex'; HookRoot = '.codex/hooks' }
    )
}

BeforeAll {
    # Baseline isolation of the shared read seams for every Describe. No hook is loaded here, so the
    # seams that a hook defines are mocked again in the BeforeAll that loads the hook.
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
    Register-EpicStateBaselineMock -Seam 'Get-EpicScopeCheckpointText', 'Get-OrchestratorStateCheckpoint', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText', 'Get-CleanupWorktreeManifestContent' -Surface 'Claude'
    if (Get-Command Get-PrAuthorCheckpointContent -ErrorAction SilentlyContinue) { Mock Get-PrAuthorCheckpointContent { $null } }
    if (Get-Command Get-PrAuthorReceiptContent -ErrorAction SilentlyContinue) { Mock Get-PrAuthorReceiptContent { $null } }
    if (Get-Command Get-ParallelWorktreeRemovalGateCheckpointContent -ErrorAction SilentlyContinue) { Mock Get-ParallelWorktreeRemovalGateCheckpointContent { $null } }
    if (Get-Command Get-ParallelWorktreeRemovalGateEpicCheckpointContent -ErrorAction SilentlyContinue) { Mock Get-ParallelWorktreeRemovalGateEpicCheckpointContent { $null } }
}

Describe 'pr-author skill gate, claude copy (issue #1367)' {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        . (Join-Path $script:RepoRoot '.claude/hooks/enforce-pr-author-skill.ps1')
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        Register-EpicStateBaselineMock -Seam 'Get-EpicScopeCheckpointText', 'Get-OrchestratorStateCheckpoint', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText', 'Get-CleanupWorktreeManifestContent' -Surface 'Claude'
        Mock Get-PrAuthorCheckpointContent { $null }
        Mock Get-PrAuthorReceiptContent { $null }
        Mock Get-PrContextArtifactExistence { $true }
        Mock Resolve-PrAuthorWorktreeTarget {
            [pscustomobject]@{ Status = 'SessionRoot'; WorktreeRoot = '/session'; ReasonCode = $null; Detail = 'session root' }
        }
        Mock Invoke-OrchestratorStatePreflight { @{ HasErrors = $false; ErrorText = '' } }

        function Test-GateRecognition {
            <# Report whether the gate denies one command. #>
            param([Parameter(Mandatory)][string] $Command)
            $envelope = @{ tool_name = 'Bash'; tool_input = @{ command = $Command } } | ConvertTo-Json -Compress -Depth 5
            return (Invoke-PrAuthorSkillDecision -ToolInputRaw $envelope).hookSpecificOutput.permissionDecision -eq 'deny'
        }
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    It 'GC-01 recognizes the governed command after an escaped backslash' {
        Test-GateRecognition -Command "echo a \\`ngh pr create" | Should -BeTrue
    }

    It 'GC-02 recognizes the governed command with a continuation inside it' {
        Test-GateRecognition -Command "gh pr \`ncreate" | Should -BeTrue
    }

    It 'GC-03 does not recognize an ungoverned command after an escaped backslash' {
        Test-GateRecognition -Command "echo a \\`ngit status" | Should -BeFalse
    }
}

Describe 'pre-implementation gate, <Runtime> copy (issue #1367)' -ForEach $script:Runtimes {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        . (Join-Path $script:RepoRoot "$HookRoot/enforce-orchestration-preimplementation-gate.ps1")
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        Register-EpicStateBaselineMock -Seam 'Get-EpicScopeCheckpointText', 'Get-OrchestratorStateCheckpoint', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText', 'Get-CleanupWorktreeManifestContent' -Surface 'Claude'
        if ($Runtime -eq 'claude') {
            Mock Get-EpicScopeCheckpointText -ModuleName EpicScopeResolution { $null }
        } else {
            Mock Get-EpicScopeCheckpointText { $null }
        }
    }

    It 'GC-01 recognizes the governed command after an escaped backslash' {
        Test-ImplementationCommand -Command "echo a \\`ngit -C /tmp/x commit -m x" | Should -BeTrue
    }

    It 'GC-02 recognizes the governed command with a continuation inside it' {
        Test-ImplementationCommand -Command "git -C /tmp/x \`ncommit -m x" | Should -BeTrue
    }

    It 'GC-03 does not recognize an ungoverned command after an escaped backslash' {
        Test-ImplementationCommand -Command "echo a \\`ngit status" | Should -BeFalse
    }

    It 'GC-13 recognizes the governed command in text with runs before CRLF and before LF' {
        Test-ImplementationCommand -Command "git -C /tmp/w\\`r`ncommit \`r`ngit -C /tmp/w commit -m x\\`ncommit" | Should -BeTrue
    }
}

Describe 'epic merge gate with its direct and review helpers, <Runtime> copy (issue #1367)' -ForEach $script:Runtimes {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        . (Join-Path $script:RepoRoot "$HookRoot/enforce-epic-merge-gate.ps1")
        Mock Invoke-DocsOnlyGhExe { [pscustomobject]@{ ExitCode = 1; Output = '' } }
        Mock Invoke-DocsOnlyGitExe { [pscustomobject]@{ ExitCode = 1; Output = '' } }
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        Register-EpicStateBaselineMock -Seam 'Get-EpicScopeCheckpointText', 'Get-OrchestratorStateCheckpoint', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText', 'Get-CleanupWorktreeManifestContent' -Surface 'Claude'
    }

    Context 'merge command scope' {
        It 'GC-01 recognizes the governed command after an escaped backslash' {
            Test-EpicMergeGateCommandInScope -CommandText "echo a \\`ngh pr merge 12 --merge" | Should -BeTrue
        }

        It 'GC-02 recognizes the governed command with a continuation inside it' {
            Test-EpicMergeGateCommandInScope -CommandText "gh pr \`nmerge 12 --merge" | Should -BeTrue
        }

        It 'GC-03 does not recognize an ungoverned command after an escaped backslash' {
            Test-EpicMergeGateCommandInScope -CommandText "echo a \\`ngit status" | Should -BeFalse
        }

        It 'GC-06 recognizes a continued governed command after <Name> that holds an apostrophe' -ForEach @(
            @{ Name = 'a heredoc body'; Prefix = "cat <<'EOF'`nit's`nEOF`n" }
            @{ Name = 'a comment'; Prefix = "echo a # it's`n" }
        ) {
            Test-EpicMergeGateCommandInScope -CommandText ($Prefix + "gh pr \`nmerge 12 --merge --body 'x'") | Should -BeTrue
        }

        It 'GC-08 recognizes the governed command after a heredoc that ends in an escaped backslash' {
            Test-EpicMergeGateCommandInScope -CommandText "cat <<'EOF'`nbody \\`nEOF`ngh pr merge 12 --merge" | Should -BeTrue
        }
    }

    Context 'direct merge' {
        It 'GC-02 finds one direct merge with a continuation inside it' {
            @(Get-EpicMergeGateDirectGitWord -CommandText "git -C /tmp/x \`nmerge child" -Subcommand 'merge').Count | Should -Be 1
        }

        It 'GC-03 finds no direct merge in an ungoverned command after an escaped backslash' {
            @(Get-EpicMergeGateDirectGitWord -CommandText "echo a \\`ngit status" -Subcommand 'merge').Count | Should -Be 0
        }

        It 'GC-04 finds one direct merge after an escaped backslash' {
            @(Get-EpicMergeGateDirectGitWord -CommandText "echo a \\`ngit -C /tmp/x merge child" -Subcommand 'merge').Count | Should -Be 1
        }
    }

    Context 'review binding' {
        It 'GC-05 binds no number that stands on the line after an escaped backslash' {
            Get-EpicMergeGateReviewBoundPrNumber -CommandText "gh pr merge --merge --body x\\`n42" | Should -BeNullOrEmpty
        }

        It 'GC-09 binds the number of a continued merge' {
            Get-EpicMergeGateReviewBoundPrNumber -CommandText "gh pr merge 42 \`n--merge" | Should -Be 42
        }

        It 'GC-09 binds no number of an ungoverned command' {
            Get-EpicMergeGateReviewBoundPrNumber -CommandText 'gh pr view 42' | Should -BeNullOrEmpty
        }
    }
}

Describe 'epic worktree-removal gate, <Runtime> copy (issue #1367)' -ForEach $script:Runtimes {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        . (Join-Path $script:RepoRoot "$HookRoot/enforce-epic-worktree-removal-gate.ps1")
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        Register-EpicStateBaselineMock -Seam 'Get-CleanupWorktreeManifestContent', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' -Surface 'Claude'
        # No main checkout root is modelled, so no row reads the real repository (issue #995).
        Mock Get-WorktreeRunMainCheckoutRoot -ModuleName WorktreeRunResolution { $null }
        if (Get-Command Get-EpicWorktreeGateCheckpointContent -ErrorAction SilentlyContinue) { Mock Get-EpicWorktreeGateCheckpointContent { $null } }
        if (Get-Command Get-EpicWorktreeGateParallelCheckpointContent -ErrorAction SilentlyContinue) { Mock Get-EpicWorktreeGateParallelCheckpointContent { $null } }
        if ($Runtime -eq 'claude') {
            Mock Get-WorktreeRunMainCheckoutRoot { $null }
            Mock Resolve-EpicWorktreeGateRunTarget { [pscustomobject]@{ Status = 'SessionRoot'; WorktreeRoot = '/synthetic-worktrees/default-session'; ReasonCode = $null; Detail = 'synthetic SessionRoot target' } }
            Mock Test-CleanupWorktreeManifestAuthorizesRemoval { $false }
        }
        $script:CurrentRuntime = $Runtime
        $script:SyntheticRoot = if ($IsWindows) { 'C:/repo' } else { '/repo' }

        function Test-GateRecognition {
            <# Report whether the gate of the current runtime denies one command. #>
            param([Parameter(Mandatory)][string] $Command)
            $payload = [ordered]@{ cwd = $script:SyntheticRoot; hook_event_name = 'PreToolUse'; tool_name = 'Bash'; tool_input = @{ command = $Command } } | ConvertTo-Json -Compress -Depth 5
            if ($script:CurrentRuntime -eq 'claude') {
                return (Invoke-EpicWorktreeRemovalGateDecision -ToolInputRaw $payload).hookSpecificOutput.permissionDecision -eq 'deny'
            }
            return $null -ne (Invoke-CodexWorktreeRemovalDecision -PayloadRaw $payload -EpicCheckpointRaw '')
        }
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    It 'GC-01 recognizes the governed command after an escaped backslash' {
        Test-GateRecognition -Command "echo a \\`ngit worktree remove /tmp/x" | Should -BeTrue
    }

    It 'GC-02 recognizes the governed command with a continuation inside it' {
        Test-GateRecognition -Command "git worktree \`nremove /tmp/x" | Should -BeTrue
    }

    It 'GC-03 does not recognize an ungoverned command after an escaped backslash' {
        Test-GateRecognition -Command "echo a \\`ngit status" | Should -BeFalse
    }
}

Describe 'parallel worktree-removal gate, claude copy (issue #1367)' {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        . (Join-Path $script:RepoRoot '.claude/hooks/enforce-parallel-worktree-removal-gate.ps1')
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        Register-EpicStateBaselineMock -Seam 'Get-CleanupWorktreeManifestContent', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' -Surface 'Claude'
        # No main checkout root is modelled, so no row reads the real repository (issue #995).
        Mock Get-WorktreeRunMainCheckoutRoot { $null }
        Mock Get-WorktreeRunMainCheckoutRoot -ModuleName WorktreeRunResolution { $null }
        Mock Resolve-ParallelWorktreeGateRunTarget { [pscustomobject]@{ Status = 'SessionRoot'; WorktreeRoot = '/synthetic-worktrees/default-session'; ReasonCode = $null; Detail = 'synthetic SessionRoot target' } }
        Mock Get-ParallelWorktreeRemovalGateCheckpointContent { $null }
        Mock Get-ParallelWorktreeRemovalGateEpicCheckpointContent { $null }
        Mock Test-CleanupWorktreeManifestAuthorizesRemoval { $false }

        function Test-GateRecognition {
            <# Report whether the gate denies one command. #>
            param([Parameter(Mandatory)][string] $Command)
            $envelope = @{ tool_name = 'Bash'; tool_input = @{ command = $Command } } | ConvertTo-Json -Compress -Depth 5
            return (Invoke-ParallelWorktreeRemovalGateDecision -ToolInputRaw $envelope).hookSpecificOutput.permissionDecision -eq 'deny'
        }
    }

    It 'GC-01 recognizes the governed command after an escaped backslash' {
        Test-GateRecognition -Command "echo a \\`ngit worktree remove /tmp/x" | Should -BeTrue
    }

    It 'GC-02 recognizes the governed command with a continuation inside it' {
        Test-GateRecognition -Command "git worktree \`nremove /tmp/x" | Should -BeTrue
    }

    It 'GC-03 does not recognize an ungoverned command after an escaped backslash' {
        Test-GateRecognition -Command "echo a \\`ngit status" | Should -BeFalse
    }
}

Describe 'worktree Poetry gate, <Runtime> copy (issue #1367)' -ForEach $script:Runtimes {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        . (Join-Path $script:RepoRoot "$HookRoot/enforce-worktree-poetry-venv.ps1")

        function Get-DenyReason {
            <# Return the deny reason of one command for a VIRTUAL_ENV outside the project. #>
            param([Parameter(Mandatory)][string] $Command)
            return Get-WorktreePoetryVenvDenyReason -CommandText $Command -Cwd '/repo' -VirtualEnv '/outside/.venv'
        }
    }

    It 'GC-01 recognizes the governed command after an escaped backslash' {
        Get-DenyReason -Command "echo a \\`npoetry install" | Should -Not -BeNullOrEmpty
    }

    It 'GC-02 recognizes the governed command with a continuation inside it' {
        Get-DenyReason -Command "poetry \`ninstall" | Should -Not -BeNullOrEmpty
    }

    It 'GC-03 does not recognize an ungoverned command after an escaped backslash' {
        Get-DenyReason -Command "echo a \\`ngit status" | Should -BeNullOrEmpty
    }

    It 'GC-07 recognizes the second statement of a single-quoted PowerShell payload' {
        Get-DenyReason -Command "pwsh -NoProfile -Command 'Set-Location C:\`npoetry install'" | Should -Not -BeNullOrEmpty
    }

    It 'GC-10 recognizes a continued command in a double-quoted PowerShell payload' {
        Get-DenyReason -Command "pwsh -NoProfile -Command `"poetry \`ninstall`"" | Should -Not -BeNullOrEmpty
    }

    It 'GC-11 recognizes the governed command with a run after <Name>' -ForEach @(
        @{ Name = 'a quoted heredoc delimiter'; Command = "poetry install <<'EOF'\\`nx`nEOF\" }
        @{ Name = 'an unquoted heredoc delimiter'; Command = "poetry install <<EOF\\`nx`nEOF\" }
    ) {
        Get-DenyReason -Command $Command | Should -Not -BeNullOrEmpty
    }
}

Describe 'test-execution gate, <Runtime> copy (issue #1367)' -ForEach $script:Runtimes {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        . (Join-Path $script:RepoRoot "$HookRoot/enforce-test-execution-policy.ps1")

        function Get-RunnerName {
            <# Return the distinct runner names that the command records of one text start. #>
            param([Parameter(Mandatory)][string] $Command)
            $names = foreach ($entry in @(Get-TestExecutionCommandRecord -CommandText $Command)) { Get-TestExecutionRunnerMatch -Form $entry.Form -CommandText $Command }
            return (@($names | Where-Object { $_ } | Select-Object -Unique) -join ',')
        }
    }

    It 'GC-01 recognizes the governed command after an escaped backslash' {
        Get-RunnerName -Command "echo a \\`npytest tests" | Should -BeExactly 'pytest'
    }

    It 'GC-02 recognizes the governed command with a continuation inside it' {
        Get-RunnerName -Command "pytest \`ntests" | Should -BeExactly 'pytest'
    }

    It 'GC-03 does not recognize an ungoverned command after an escaped backslash' {
        Get-RunnerName -Command "echo a \\`ngit status" | Should -BeNullOrEmpty
    }

    It 'GC-07 recognizes the second statement of a single-quoted PowerShell payload' {
        Get-RunnerName -Command "pwsh -NoProfile -Command 'Set-Location C:\`npytest tests'" | Should -BeExactly 'pytest'
    }
}

Describe 'promotion gate, <Runtime> copy (issue #1367)' -ForEach $script:Runtimes {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        . (Join-Path $script:RepoRoot "$HookRoot/enforce-promotion-mcp-only.ps1")
    }

    It 'GC-01 recognizes the governed command after an escaped backslash' {
        Get-PromotionBypassReason -CommandText "echo a \\`ngh -R o/r issue create" | Should -Not -BeNullOrEmpty
    }

    It 'GC-02 recognizes the governed command with a continuation inside it' {
        Get-PromotionBypassReason -CommandText "gh -R o/r issue \`ncreate" | Should -Not -BeNullOrEmpty
    }

    It 'GC-03 does not recognize an ungoverned command after an escaped backslash' {
        Get-PromotionBypassReason -CommandText "echo a \\`ngit status" | Should -BeNullOrEmpty
    }

    It 'GC-12 recognizes the governed command with an attached heredoc whose body ends in an escaped backslash' {
        Get-PromotionBypassReason -CommandText "gh issue create<<-`"EOF`"`nx\\`nEOF" | Should -Not -BeNullOrEmpty
    }
}
