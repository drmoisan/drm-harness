#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Task trial leg of the Claude preimplementation gate (issue #1337).

.DESCRIPTION
    Drives Invoke-OrchestrationPreimplementationGateDecision for calls into a trial worktree that
    holds no checkpoint. The worktree listing, the HEAD branch, and every checkpoint text are
    in-memory values behind mocks, so no row creates a file or starts a process.
#>

Describe 'Task trial leg' {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        $script:HookRoot = Join-Path $script:RepoRoot '.claude'
        . (Join-Path $script:HookRoot 'hooks/enforce-orchestration-preimplementation-gate.ps1')
        Mock Get-OrchestrationRecordsOnlyResult { [pscustomobject]@{ Allowed = $false; DenySuffix = '' } } # Records-only leg not applicable (issue #1296).
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        if (Get-Command Get-WorktreeResolutionGitFileText -ErrorAction SilentlyContinue) { Mock Get-WorktreeResolutionGitFileText { $null } }
        Register-EpicStateBaselineMock -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' -Surface 'Claude'
        Register-EpicStateBaselineMock -Seam 'Get-CheckpointContent', 'Get-EpicCheckpointContent', 'Get-ParallelCheckpointContent' -Surface 'Codex'

        $script:Blocked = 'PREIMPLEMENTATION_GATE_BLOCKED: Implementation operations require artifacts/orchestration/orchestrator-state.json to contain issue number, feature folder, route metadata, lifecycle readiness, and checkpoint state before implementation begins.'
        $script:Session = ConvertTo-HookTargetWorktreeNormalizedPath -Path (Get-Location).Path
        $script:Item = '/synthetic-worktrees/item'
        $script:Trial = '/synthetic-worktrees/item-trial-P1-T1'
        $script:Other = '/synthetic-worktrees/other'
        $script:TrialBranch = 'feature/x-7-trial-P1-T1'
        $script:Launcher = "$($script:Trial)/.claude/skills/test-execution-policy/scripts/run-test-suite.sh"

        # A ready item checkpoint; Change replaces top-level keys and Remove drops them.
        function Get-ItemText([hashtable] $Change = @{}, [string[]] $Remove = @()) {
            $checkpoint = [ordered]@{
                'issue-num' = '7'; 'feature-folder' = '.dev/active/7-x'; route_id = 'large'; lifecycle_ready = $true; branch = 'feature/x-7'
                task_trials = [ordered]@{ parallel_tasks = $true; trial_branches = @($script:TrialBranch, 'feature/x-7-trial-P1-T2') }
            }
            foreach ($key in $Change.Keys) { $checkpoint[$key] = $Change[$key] }
            foreach ($key in $Remove) { $checkpoint.Remove($key) }
            ConvertTo-Json -InputObject $checkpoint -Depth 6 -Compress
        }
        # Registers the in-memory worktrees; Text maps a worktree root to its item checkpoint text.
        function Register-TrialFixture([hashtable] $Text = @{ $script:Item = (Get-ItemText) }, [string] $Branch = $script:TrialBranch, [string] $ItemNote = '') {
            $script:Listing = "worktree $($script:Session)`nbranch refs/heads/main`n`nworktree $($script:Item)`nbranch refs/heads/feature/x-7`n$ItemNote`nworktree $($script:Trial)`nbranch refs/heads/$Branch`n`nworktree $($script:Other)`nbranch refs/heads/other`n"
            $script:Text = $Text
            $script:HeadBranch = $Branch
            # These mocks read script variables, because a closure cannot see the parameters of the mocked call.
            Mock Get-OrchestrationGateWorktreeList { $script:Listing }
            Mock Test-OrchestrationDocsEstateCheckpointPresent { $true }
            Mock Get-EpicScopeWorktreeHeadBranch { if ($WorktreeRoot -eq $script:Trial) { $script:HeadBranch } else { 'main' } }
            Mock Get-WorktreeRunCheckpointText { $script:Text[([string]$Path -replace '\\', '/').Replace('/artifacts/orchestration/orchestrator-state.json', '')] }
        }
        function Get-Decision([string] $Command, [string] $FilePath, [string] $Tool = $(if ($Command) { 'Bash' } else { 'Write' })) {
            $toolInput = if ($Command) { @{ command = $Command } } elseif ($Tool -eq 'Edit') { @{ file_path = $FilePath; old_string = 'a'; new_string = 'b' } } else { @{ file_path = $FilePath; content = 'x' } }
            $output = (Invoke-OrchestrationPreimplementationGateDecision -ToolInputRaw (@{ tool_name = $Tool; tool_input = $toolInput } | ConvertTo-Json -Compress -Depth 5)).hookSpecificOutput
            [pscustomobject]@{ Decision = $output.permissionDecision; Reason = [string]$output['permissionDecisionReason'] }
        }
        $script:Write = @{ FilePath = "$($script:Trial)/scripts/x.ps1" }
    }

    AfterAll {
        # Remove the functions of the dot-sourced gate and of the new leg.
        foreach ($name in 'enforce-orchestration-preimplementation-gate.ps1', 'enforce-orchestration-preimplementation-gate-task-trial.ps1') {
            $ast = [System.Management.Automation.Language.Parser]::ParseFile((Join-Path $script:HookRoot "hooks/$name"), [ref]$null, [ref]$null)
            foreach ($definition in $ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false)) { Remove-Item -LiteralPath "Function:\$($definition.Name)" -ErrorAction SilentlyContinue }
        }
    }

    BeforeEach { Register-TrialFixture }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    It 'allows each call type in a listed trial worktree' {
        foreach ($call in $script:Write, @{ FilePath = $script:Write.FilePath; Tool = 'Edit' }) {
            $result = Get-Decision @call
            $result.Decision | Should -Be 'allow' -Because $result.Reason
        }
        $commands = @(
            "git -C $($script:Trial) add -- scripts/a.ps1 tests/a.Tests.ps1"
            "git -C $($script:Trial) add -- $($script:Trial)/scripts/a.ps1"
            "git -C $($script:Trial) commit -m 'feat: add x'"
        ) + @(
            "sh $($script:Launcher) pester -TestPath tests/a.Tests.ps1,tests/b.Tests.ps1"
            "sh $($script:Launcher) pytest tests/test_a.py"
            "poetry -C $($script:Trial) run ruff check scripts/a.py"
            "poetry --directory $($script:Trial) run black --check ."
            "poetry -C $($script:Trial) run ruff check -o$($script:Trial)/x.txt scripts/a.py"
            "poetry -C $($script:Trial) run pyright"
            "npm --prefix $($script:Trial) run lint"
            "npm --prefix $($script:Trial)/extensions/drm-harness run lint -- --fix src/a.ts" | ForEach-Object { $_; "env -u VIRTUAL_ENV $_" })
        foreach ($command in $commands) {
            $result = Get-Decision -Command $command
            $result.Decision | Should -Be 'allow' -Because "$command gave $($result.Reason)"
            (Get-OrchestrationTaskTrialResult -Command $command -CheckpointPath "$($script:Trial)/artifacts/orchestration/orchestrator-state.json").Allowed | Should -BeTrue -Because $command
        }
    }

    It 'allows a commit message with angle brackets and a message file' {
        foreach ($tail in "-m 'fix: a < b and c -> d'", '-m "Co-Authored-By: A <a@example.com>"', "-m 'see /etc/x and ../y'", '-F /tmp/scratch/msg.txt', "-m 'one' -m 'two'", "--allow-empty --message 'x'", "-m 'feat!: x'", "-m 'caf$([char]0xE9) $([char]0x2192) x/y'") {
            $result = Get-Decision -Command "git -C $($script:Trial) commit $tail"
            $result.Decision | Should -Be 'allow' -Because "$tail gave $($result.Reason)"
        }
    }

    It 'denies a command with a second segment in each order' {
        $own = "git -C $($script:Trial) add a.ps1"
        foreach ($command in "git add b.ps1 && $own", "$own && git add b.ps1", "$own; git add b.ps1", "$own`ngit add b.ps1", "$own | cat", "$own & git add b.ps1", "git -C $($script:Trial) commit -m `"`$(git add b.ps1)`"", "git -C $($script:Trial) add `$(git add b.ps1)", "bash -c '$own'") {
            $result = Get-Decision -Command $command
            $result.Decision | Should -Be 'deny' -Because $command
            $result.Reason | Should -Match 'TASK_TRIAL_COMMAND_NOT_ATTRIBUTED|TARGET_WORKTREE' -Because $command
        }
        (Get-Decision -Command "$own && git add b.ps1").Reason | Should -BeLike "$($script:Blocked) Task trial leg not applied: TASK_TRIAL_COMMAND_NOT_ATTRIBUTED: issue one simple command*"
    }

    It 'denies each command outside the accepted forms' {
        $git = "git -C $($script:Trial)"
        $ruff = "poetry -C $($script:Trial) run ruff check"
        $commands = @(
            'git add a.ps1', 'git -C item-trial add a.ps1', "$git -c core.hooksPath=x commit -m y", "git -c a=b -C $($script:Trial) add a.ps1", "$git --no-pager add a.ps1", "$git push origin x", "$git reset --hard"
            "GIT_DIR=/x $git add a.ps1", "env -u VIRTUAL_ENV $git add a.ps1", "env A=b poetry -C $($script:Trial) run ruff check .", "env -i poetry -C $($script:Trial) run ruff check .", "sudo $git add a.ps1", "! $git add a.ps1"
            "$git commit -m x > out.txt", "$git commit -m x >out.txt", "$git commit -m x>out.txt", "$git commit -m > out.txt", "$git commit -F - <<E`nx`nE", "$git add a.ps1 2>err.txt"
            "$git add ../other/a.ps1", "git -C $($script:Trial)/../item add a.ps1", "$git add $($script:Other)/a.ps1", "$git add --pathspec-from-file=$($script:Other)/list", "$git add ~/a.ps1", "$git add `"`$X`""
            "npx --prefix $($script:Trial) eslint .", "npm --prefix $($script:Trial) exec eslint", "npm --prefix $($script:Trial) run lint --prefix sub", "npm --prefix $($script:Trial) run", "npm --silent --prefix $($script:Trial) run lint"
            "poetry -C $($script:Trial) run pytest", "poetry -C $($script:Trial) run python x.py", "poetry -C $($script:Trial) install", "poetry -q -C $($script:Trial) run ruff check ."
            "sh $($script:Trial)/scripts/x.sh a", "sh -x $($script:Launcher) pytest", "bash $($script:Launcher) pytest", "sh $($script:Launcher)", "sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest", "sh $($script:Launcher) pytest $($script:Other)/tests/a.py"
            "sh $($script:Launcher) pytest `"unterminated"
            # A quoted bracket does not make an unquoted one text, and a quote in a comment hides a second line.
            "$git commit -m 'x>out.txt' -m x>out.txt", "$git commit -m 'x>$($script:Other)/p' -m x>$($script:Other)/p", "$git commit -m `"x>out.txt`" -F x>out.txt", "$git commit -m '>' -m > out.txt"
            "$git commit -m x # -m '`n > out.txt #'"
            # An absolute path that is attached to a short option.
            "$git commit -m x -o$($script:Other)/a.ps1", "poetry -C $($script:Trial) run ruff check -o$($script:Other)/x.txt a.py"
            # A backslash and a line break, which the shell and a word reader can split differently (finding F3).
            "$git commit -m x\\`ngit add b.ps1", "$ruff -o \$($script:Other)/x a.py", "$ruff -o \`" $($script:Other)/x \`" a.py", "$ruff -o `"\`"`" $($script:Other)/x `"\`"`" a.py", "$git commit -m 'one`n`ntwo'"
            # A quoted or attached operand that names a path outside the worktree.
            "$git add '$($script:Other)/a.ps1'", "$git add `"x $($script:Other)/a`"", "$ruff -qo$($script:Other)/x a.py", "$ruff -o../item/x a.py", "$ruff @$($script:Other)/args", "$ruff --config `"cache-dir='$($script:Other)'`" a.py"
            "$git commit -- -m $($script:Other)/a.ps1", "$ruff -o$($script:Other)/a=b a.py", "$ruff --exclude=..,b a.py", "$ruff -osub/x a.py"
            # npm reads an abbreviated option or one hyphen as --prefix, which would replace its working directory.
            "npm --prefix $($script:Trial) run lint --prefi .", "npm --prefix $($script:Trial) run lint -prefix .", "npm --prefix $($script:Trial) run lint --silent"
            # White space at an end of a quoted path belongs to the path.
            "git -C ' $($script:Trial)' add a.ps1", "git -C '$($script:Trial) ' add a.ps1", "$git add '$($script:Trial) '", "sh '$($script:Launcher) ' pytest"
            # An invisible character makes another option word, so the next word is an operand.
            "$git commit `"-m$([char]0x200B)`" $($script:Other)/a.ps1"
        )
        $path = "$($script:Trial)/artifacts/orchestration/orchestrator-state.json"
        foreach ($command in $commands) {
            $leg = Get-OrchestrationTaskTrialResult -Command $command -CheckpointPath $path
            $leg.Allowed | Should -BeFalse -Because $command
            $leg.DenySuffix | Should -BeLike ' Task trial leg not applied: TASK_TRIAL_COMMAND_NOT_ATTRIBUTED: *' -Because $command
        }
        (Get-OrchestrationTaskTrialResult -FilePath "$($script:Trial)/../item/scripts/a.ps1" -CheckpointPath $path).DenySuffix | Should -BeLike '*TASK_TRIAL_COMMAND_NOT_ATTRIBUTED: the file path has a parent segment*'
        (Get-Decision -FilePath "$($script:Trial)/../item/scripts/a.ps1").Decision | Should -Be 'deny'
    }

    It 'declines each character outside the allowlist' {
        $git = "git -C $($script:Trial)"
        $allowed = [char[]]'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 _./:=@,+%-'
        foreach ($code in 0..127) {
            $expected = $allowed -ccontains [char]$code
            Test-OrchestrationTaskTrialCommand -Command "$git add a$([char]$code)b.ps1" -Root $script:Trial | Should -Be $expected -Because "character $code is not quoted"
        }
        Test-OrchestrationTaskTrialCommand -Command "$git add a.ps1`n" -Root $script:Trial | Should -BeFalse -Because 'a final line feed is a line break'

        foreach ($quote in "'", '"') {
            Test-OrchestrationTaskTrialCommand -Command "$git add ${quote}a b${quote}" -Root $script:Trial | Should -BeTrue -Because "quoted text in $quote is accepted"
            foreach ($code in @(0..31) + @(127..159) + [int][char]'\' + [int][char]'`' + [int][char]'$') {
                Test-OrchestrationTaskTrialCommand -Command "$git add ${quote}a$([char]$code)b${quote}" -Root $script:Trial | Should -BeFalse -Because "character $code is inside $quote"
            }
        }
        Test-OrchestrationTaskTrialCommand -Command "$git add `"a!b`"" -Root $script:Trial | Should -BeFalse -Because 'an interactive shell expands it'
        Test-OrchestrationTaskTrialCommand -Command "$git add 'a!b'" -Root $script:Trial | Should -BeTrue -Because 'it is text in single quotes'
    }

    It 'accepts the four forms with quoted text and a drive path' {
        # The other functions of the leg cannot join a drive path on Linux, so the predicate is called directly.
        $root = 'C:/work/trial'
        $launcher = "$root/.claude/skills/test-execution-policy/scripts/run-test-suite.sh"
        $commands = @(
            "git -C $root add a.ps1", "git -C `"$root`" add -- '$root/a b.ps1'", "git -C $root commit -m 'x > y'"
        ) + @(
            "sh $launcher pester -TestPath 'tests/a b.Tests.ps1'", "poetry -C $root run ruff check -o$root/x.txt `"$root/a b.py`"", "poetry --directory $root run black --check ."
            "npm --prefix $root run lint -- 'src/a b.ts'" | ForEach-Object { $_; "env -u VIRTUAL_ENV $_" })
        foreach ($command in $commands) { Test-OrchestrationTaskTrialCommand -Command $command -Root $root | Should -BeTrue -Because $command }
        foreach ($command in "git -C $root add C:/work/other/a.ps1", "git -C $root add 'x C:/work/other/a.ps1'", "poetry -C $root run ruff check -oC:/work/other/x a.py", "git -C C:/work/other add a.ps1") {
            Test-OrchestrationTaskTrialCommand -Command $command -Root $root | Should -BeFalse -Because $command
        }
    }

    It 'denies when the trial worktree holds a checkpoint' {
        Register-TrialFixture -Text @{ $script:Item = (Get-ItemText); $script:Trial = '{}' }
        $result = Get-Decision @script:Write
        $result.Decision | Should -Be 'deny'
        $result.Reason | Should -BeLike "$($script:Blocked) Task trial leg not applied: TASK_TRIAL_CHECKPOINT_PRESENT: *"
    }

    It 'denies each ineligible item condition' {
        $listed = @($script:TrialBranch)
        $cases = @(
            @{ Text = Get-ItemText -Remove 'lifecycle_ready'; Detail = 'is not ready' }
            @{ Text = Get-ItemText -Change @{ task_trials = @{ trial_branches = $listed } }; Detail = 'parallel_tasks is not JSON true' }
            @{ Text = Get-ItemText -Change @{ task_trials = @{ parallel_tasks = $false; trial_branches = $listed } }; Detail = 'parallel_tasks is not JSON true' }
            @{ Text = Get-ItemText -Change @{ task_trials = @{ parallel_tasks = $true; trial_branches = @('feature/x-7-trial-P1-T2') } }; Detail = 'does not list' }
            @{ Text = Get-ItemText -Change @{ task_trials = @{ parallel_tasks = $true } }; Detail = 'is not an array of strings' }
            @{ Text = Get-ItemText -Change @{ task_trials = @{ parallel_tasks = $true; trial_branches = $script:TrialBranch } }; Detail = 'is not an array of strings' }
            @{ Text = Get-ItemText -Change @{ task_trials = @{ parallel_tasks = $true; trial_branches = @($script:TrialBranch, 7) } }; Detail = 'is not an array of strings' }
            @{ Text = Get-ItemText -Change @{ branch = 'feature/y-8' }; Detail = 'does not start with its branch value' }
            @{ Text = Get-ItemText -Remove 'branch'; Detail = 'does not start with its branch value' }
        )
        foreach ($case in $cases) {
            Register-TrialFixture -Text @{ $script:Item = $case.Text }
            $result = Get-Decision @script:Write
            $result.Decision | Should -Be 'deny' -Because $case.Text
            $result.Reason | Should -BeLike "$($script:Blocked) Task trial leg not applied: TASK_TRIAL_ITEM_NOT_ELIGIBLE: the item at $($script:Item): *$($case.Detail)*" -Because $case.Text
        }
    }

    It 'denies an ambiguous item' {
        Register-TrialFixture -Text @{ $script:Item = (Get-ItemText); $script:Other = (Get-ItemText) }
        $result = Get-Decision @script:Write
        $result.Decision | Should -Be 'deny'
        $result.Reason | Should -BeLike "$($script:Blocked) Task trial leg not applied: TASK_TRIAL_ITEM_AMBIGUOUS: 2 item checkpoints*"
        Register-TrialFixture -Text @{ $script:Item = (Get-ItemText); $script:Other = (Get-ItemText -Remove 'lifecycle_ready') }
        (Get-Decision @script:Write).Decision | Should -Be 'allow' -Because 'only one item qualifies'
    }

    It 'keeps the decision and deny text without an active trial' {
        foreach ($text in (Get-ItemText -Remove 'task_trials'), (Get-ItemText -Change @{ task_trials = $null }), (Get-ItemText -Change @{ task_trials = 'on' }), (Get-ItemText -Change @{ task_trials = @{} ; branch = 'feature/y-8' }), (Get-ItemText).Replace('"task_trials"', '"Task_Trials"')) {
            Register-TrialFixture -Text @{ $script:Item = $text }
            foreach ($call in $script:Write, @{ Command = "git -C $($script:Trial) add a.ps1" }) {
                $result = Get-Decision @call
                $result.Decision | Should -Be 'deny'
                $result.Reason | Should -BeExactly $script:Blocked -Because $text
            }
        }
        foreach ($flag in $false, $null, 'true', 1, @($true), @{}) {
            Register-TrialFixture -Text @{ $script:Item = (Get-ItemText -Change @{ task_trials = @{ parallel_tasks = $flag; trial_branches = @($script:TrialBranch) } }) }
            (Get-Decision @script:Write).Decision | Should -Be 'deny' -Because "the flag is '$flag'"
        }
    }

    It 'keeps the deny text after a reader error' {
        foreach ($text in '{', '[1]', '7', '') {
            Register-TrialFixture -Text @{ $script:Item = $text }
            (Get-Decision @script:Write).Reason | Should -BeExactly $script:Blocked -Because "the text is '$text'"
        }
        foreach ($seam in 'Get-WorktreeRunCheckpointText', 'Get-EpicScopeWorktreeHeadBranch') {
            Register-TrialFixture
            Mock $seam { throw [System.IO.IOException]::new('locked') }
            (Get-Decision @script:Write).Reason | Should -BeExactly $script:Blocked -Because "$seam fails"
        }
    }

    It 'declines early without listing worktrees' {
        $path = "$($script:Trial)/artifacts/orchestration/orchestrator-state.json"
        $calls = @(
            @{ CheckpointPath = $path }
            @{ FilePath = $script:Write.FilePath; CheckpointPath = '' }
            @{ FilePath = $script:Write.FilePath; CheckpointPath = "$($script:Item)/artifacts/orchestration/orchestrator-state.json" }
        )
        foreach ($call in $calls) {
            $leg = Get-OrchestrationTaskTrialResult @call
            $leg.Allowed | Should -BeFalse
            $leg.DenySuffix | Should -BeExactly ''
        }
        # A listed branch without the infix can never meet condition 3.
        Register-TrialFixture -Branch 'feature/listed' -Text @{ $script:Item = (Get-ItemText -Change @{ task_trials = @{ parallel_tasks = $true; trial_branches = @('feature/listed') } }) }
        (Get-OrchestrationTaskTrialResult -FilePath $script:Write.FilePath -CheckpointPath $path).DenySuffix | Should -BeExactly ''
        Should -Invoke Get-OrchestrationGateWorktreeList -Times 0 -Exactly
        Should -Invoke Get-WorktreeRunCheckpointText -Times 0 -Exactly
    }

    It 'ignores prunable worktrees and the target itself' {
        Register-TrialFixture -ItemNote "prunable gitdir file points to non-existent location`n"
        (Get-Decision @script:Write).Reason | Should -BeExactly $script:Blocked
        Register-TrialFixture -Text @{ $script:Trial = (Get-ItemText -Remove 'lifecycle_ready') }
        (Get-Decision @script:Write).Reason | Should -BeExactly $script:Blocked
    }

    It 'places the leg and suffix after parallel records' {
        $script:Order = [System.Collections.Generic.List[string]]::new()
        Mock Get-OrchestrationParallelRecordsResult { $script:Order.Add('parallel'); [pscustomobject]@{ Allowed = $false; DenySuffix = ' P' } }
        Mock Get-OrchestrationTaskTrialResult { $script:Order.Add('trial'); [pscustomobject]@{ Allowed = $false; DenySuffix = ' T' } }
        Mock Get-OrchestrationReleaseReceiptResult { $script:Order.Add('receipt'); [pscustomobject]@{ Allowed = $false; DenySuffix = ' R' } }
        (Get-Decision @script:Write).Reason | Should -BeExactly "$($script:Blocked) P T R"
        $script:Order -join ',' | Should -BeExactly 'parallel,trial,receipt'
    }

    It 'matches the bundle copies and the manifest' {
        $bundle = Join-Path $script:RepoRoot 'extensions/drm-harness/resources/claude-customizations'
        foreach ($name in 'enforce-orchestration-preimplementation-gate.ps1', 'enforce-orchestration-preimplementation-gate-task-trial.ps1') {
            $source = [System.IO.File]::ReadAllBytes((Join-Path $script:HookRoot "hooks/$name"))
            $copy = [System.IO.File]::ReadAllBytes((Join-Path $bundle ".claude/hooks/$name"))
            [System.Linq.Enumerable]::SequenceEqual($source, $copy) | Should -BeTrue -Because $name
        }
        [System.IO.File]::ReadAllText((Join-Path $bundle 'pack-manifests/core.json')) | Should -BeLike '*".claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1"*'
    }
}
