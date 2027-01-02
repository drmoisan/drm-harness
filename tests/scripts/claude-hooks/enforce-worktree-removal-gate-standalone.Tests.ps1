#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Standalone adapter and combined recorded-branch decision, enforce-worktree-removal-gate-standalone.ps1 (issue #1298).

.DESCRIPTION
    The three adapter seams are mocked in memory. The seam-body rows mock the module function
    below the seam instead. No row reads a checkpoint file, writes a file, or starts git, and every
    root is a synthetic forward-slash path.
#>

Describe 'enforce-worktree-removal-gate-standalone.ps1' {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
        $script:AdapterFile = Join-Path $script:RepoRoot '.claude/hooks/enforce-worktree-removal-gate-standalone.ps1'
        $script:PlannerFile = Join-Path $script:RepoRoot '.claude/hooks/enforce-worktree-removal-gate-planner.ps1'
        Import-Module (Join-Path $script:RepoRoot '.claude/lib/worktree-resolution/WorktreeRunRecordPath.psm1') -ErrorAction Stop
        Import-Module (Join-Path $script:RepoRoot '.claude/lib/worktree-resolution/WorktreeRunResolution.psm1') -ErrorAction Stop
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        . $script:PlannerFile
        # The run seam is mocked directly: naming it in the helper would also mock the adapter seams under test.
        Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot' -Surface 'Claude'
        Mock Get-WorktreeRunCheckpointText -ModuleName WorktreeRunResolution -MockWith { $null }
        Mock Get-RemovalGateStateRead { [pscustomobject]@{ Presence = 'Absent'; Text = $null } }
        Mock Get-RemovalGateLiveRoot { '/synthetic-worktrees/main' }

        $script:Session = '/synthetic-worktrees/main'
        $script:Target = '/synthetic-worktrees/standalone-a'
        $script:Sha = 'a' * 40
        $script:Plain = "git worktree remove $($script:Target)"
        $script:Checkpoint = '{"pr_gate":{"pr_number":4321},"pr_merge":{"merge_commit_sha":"' + $script:Sha + '","target_branch":"main"}}'

        function Get-StandaloneRowDecision {
            # Decide the target with a plain command unless the row supplies another one.
            param([AllowNull()][AllowEmptyString()][string] $CommandText = $script:Plain)
            return Get-StandaloneWorktreeRemovalTargetDecision -WorktreePath $script:Target -SessionRoot $script:Session -CommandText $CommandText
        }
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    It 'mocks the standalone seam in every Claude suite that names a removal gate' {
        # Each suite that loads a Claude removal gate must intercept Get-StandaloneWorktreeCheckpointText, directly
        # or through the baseline helper. The Diagnostics suite is exempt: its target /wt/item-a is an absent
        # synthetic path, so the real seam returns $null there, and that suite must stay unedited (AC-34).
        $exempt = @('enforce-epic-worktree-removal-gate.Diagnostics.Tests.ps1')
        $suites = @(Get-ChildItem -LiteralPath $PSScriptRoot -Filter '*.Tests.ps1' -File | Where-Object {
                $text = Get-Content -Raw -LiteralPath $_.FullName
                $text.Contains('enforce-epic-worktree-removal-gate.ps1') -or $text.Contains('enforce-parallel-worktree-removal-gate.ps1')
            })
        $suites.Count | Should -BeGreaterThan 10
        $missing = @($suites | Where-Object {
                $text = Get-Content -Raw -LiteralPath $_.FullName
                -not ($text.Contains('Mock Get-StandaloneWorktreeCheckpointText') -or $text -match "Register-EpicStateBaselineMock[^\r\n]*Get-WorktreeRunCheckpointText[^\r\n]*-Surface 'Claude'")
            } | ForEach-Object { $_.Name })
        $missing | Should -Be $exempt -Because 'every other Claude removal-gate suite must intercept the standalone checkpoint read'
    }

    Context 'target decision' {
        BeforeEach {
            $script:Text = $script:Checkpoint
            $script:Exit = @{ worktree = 0; status = 0; merge = 0; head = 0 }
            $script:StatusLine = @()
            $script:GitCalls = [System.Collections.Generic.List[string]]::new()
            $script:Queries = [System.Collections.Generic.List[string]]::new()
            $script:QueryStatus = @{}
            Mock Get-StandaloneWorktreeCheckpointText { $script:Text }
            Mock Resolve-StandaloneWorktreeRunRecord {
                $script:Queries.Add("$Kind $RecordField $Value $SessionRoot")
                $status = $script:QueryStatus["$Kind $RecordField"]
                [pscustomobject]@{ Status = $(if ($status) { $status } else { 'NoTarget' }) }
            }
            Mock Invoke-StandaloneWorktreeGitExe {
                param([string[]] $GitArgs)
                $script:GitCalls.Add($GitArgs -join ' ')
                $key = $GitArgs[2]
                if ($key -eq 'merge-base') { $key = if ($GitArgs[4] -ceq 'HEAD') { 'head' } else { 'merge' } }
                $lines = switch ($key) { 'worktree' { 'worktree /synthetic-worktrees/main', 'branch refs/heads/main', '', "worktree $($script:Target)", 'branch refs/heads/feature/standalone-a', '' } 'status' { $script:StatusLine } default { @() } }
                [pscustomobject]@{ ExitCode = $script:Exit[$key]; Output = $lines }
            }
        }

        It 'starts no git for <Case>' -ForEach @(
            @{ Case = 'an absent checkpoint'; Text = $null; Flag = ''; Outcome = 'NoRecord'; Code = '' }
            @{ Case = 'an unparseable checkpoint'; Text = '{broken'; Flag = ''; Outcome = 'Refuse'; Code = 'CHECKPOINT_INVALID' }
            @{ Case = 'an epic child'; Text = '{"epic_mode":true}'; Flag = ''; Outcome = 'NoRecord'; Code = '' }
            @{ Case = 'a parallel child'; Text = '{"parallel_mode":true}'; Flag = ''; Outcome = 'NoRecord'; Code = '' }
            @{ Case = 'a missing PR number'; Text = '{}'; Flag = ''; Outcome = 'Refuse'; Code = 'PR_NUMBER_INVALID' }
            @{ Case = 'a missing merge record'; Text = '{"pr_gate":{"pr_number":4321}}'; Flag = ''; Outcome = 'Refuse'; Code = 'NOT_MERGED' }
            @{ Case = 'a command that is not plain'; Text = 'valid'; Flag = '--force '; Outcome = 'Refuse'; Code = 'COMMAND_NOT_PLAIN' }
        ) {
            $script:Text = if ($Text -ceq 'valid') { $script:Checkpoint } else { $Text }
            $decision = Get-StandaloneRowDecision -CommandText "git worktree remove $Flag$($script:Target)"
            $decision.Outcome | Should -BeExactly $Outcome
            $decision.Code | Should -BeExactly $Code
            $script:GitCalls.Count | Should -Be 0
            $script:Queries.Count | Should -Be 0
        }
        It 'reads the target checkpoint' {
            $null = Get-StandaloneRowDecision
            Should -Invoke Get-StandaloneWorktreeCheckpointText -Times 1 -Exactly
            Should -Invoke Get-StandaloneWorktreeCheckpointText -Times 1 -Exactly -ParameterFilter { $Path -ceq '/synthetic-worktrees/standalone-a/artifacts/orchestration/orchestrator-state.json' }
        }
        It 'refuses COMMAND_NOT_PLAIN for <Case> command text' -ForEach @(@{ Case = 'null'; Text = $null }, @{ Case = 'empty'; Text = '' }, @{ Case = 'blank'; Text = ' ' }) {
            (Get-StandaloneRowDecision -CommandText $Text).Code | Should -BeExactly 'COMMAND_NOT_PLAIN'
            (Get-StandaloneWorktreeRemovalTargetDecision -WorktreePath $script:Target -SessionRoot $script:Session).Code | Should -BeExactly 'COMMAND_NOT_PLAIN'
        }
        It 'issues the four run-record queries' {
            (Get-StandaloneRowDecision).Outcome | Should -BeExactly 'Allow'
            $script:Queries.Count | Should -Be 4
            @($script:Queries | Where-Object { $_ -ceq 'epic pr_number 4321 /synthetic-worktrees/main' }).Count | Should -Be 1 -Because 'the epic pr_number query runs once'
            @($script:Queries | Where-Object { $_ -ceq 'parallel pr_number 4321 /synthetic-worktrees/main' }).Count | Should -Be 1 -Because 'the parallel pr_number query runs once'
            @($script:Queries | Where-Object { $_ -ceq 'epic worktree_path /synthetic-worktrees/standalone-a /synthetic-worktrees/main' }).Count | Should -Be 1 -Because 'the epic worktree_path query runs once'
            @($script:Queries | Where-Object { $_ -ceq 'parallel worktree_path /synthetic-worktrees/standalone-a /synthetic-worktrees/main' }).Count | Should -Be 1 -Because 'the parallel worktree_path query runs once'
        }
        It 'refuses RUN_RECORDED when only the <Kind> <RecordField> query resolves' -ForEach @(
            @{ Kind = 'epic'; RecordField = 'pr_number' }, @{ Kind = 'parallel'; RecordField = 'pr_number' }, @{ Kind = 'epic'; RecordField = 'worktree_path' }, @{ Kind = 'parallel'; RecordField = 'worktree_path' }
        ) {
            $script:QueryStatus["$Kind $RecordField"] = 'OtherWorktree'
            (Get-StandaloneRowDecision).Code | Should -BeExactly 'RUN_RECORDED'
            $script:GitCalls.ToArray() | Should -Be @('-C /synthetic-worktrees/main worktree list --porcelain')
        }
        It 'refuses RUN_RECORDED for a <Case> query' -ForEach @(@{ Case = 'Ambiguous' }, @{ Case = 'null' }, @{ Case = 'thrown' }) {
            switch ($Case) {
                'Ambiguous' { $script:QueryStatus['parallel worktree_path'] = 'Ambiguous' }
                'null' { Mock Resolve-StandaloneWorktreeRunRecord { $null } }
                'thrown' { Mock Resolve-StandaloneWorktreeRunRecord { throw 'the run state cannot be read' } }
            }
            (Get-StandaloneRowDecision).Code | Should -BeExactly 'RUN_RECORDED'
            $script:GitCalls.Count | Should -Be 1
        }
        It 'runs four git calls in order for an allow' {
            $decision = Get-StandaloneRowDecision
            $decision.Outcome | Should -BeExactly 'Allow'
            $decision.Suffix | Should -BeExactly ''
            $script:GitCalls.ToArray() | Should -Be @(
                '-C /synthetic-worktrees/main worktree list --porcelain'
                "-C $($script:Target) status --porcelain=v1 --untracked-files=all"
                "-C $($script:Target) merge-base --is-ancestor $($script:Sha) refs/remotes/origin/main"
                "-C $($script:Target) merge-base --is-ancestor HEAD $($script:Sha)"
            )
        }
        It 'refuses <Code> with its suffix when <Step> fails' -ForEach @(
            @{ Code = 'DIRTY'; Step = 'the clean check'; Exit = @{}; Status = @('?? a.txt') }
            @{ Code = 'MERGE_NOT_ON_MAIN'; Step = 'the merge ancestry check'; Exit = @{ merge = 1 }; Status = @() }
            @{ Code = 'HEAD_AFTER_MERGE'; Step = 'the HEAD ancestry check'; Exit = @{ head = 1 }; Status = @() }
        ) {
            foreach ($key in $Exit.Keys) { $script:Exit[$key] = $Exit[$key] }
            $script:StatusLine = $Status
            (Get-StandaloneRowDecision).Suffix | Should -BeLike " Standalone worktree: STANDALONE_WORKTREE_$($Code): *."
        }
        It 'refuses GIT_FAILED when git cannot start' {
            $script:Exit.worktree = -1
            (Get-StandaloneRowDecision).Code | Should -BeExactly 'GIT_FAILED'
        }
    }

    Context 'recorded-branch decision' {
        It 'returns the planner allow without the standalone branch' {
            Mock Get-PlannerWorktreeRemovalTargetDecision { [pscustomobject]@{ Outcome = 'Allow'; Code = ''; Detail = 'from the planner'; Suffix = '' } }
            Mock Get-StandaloneWorktreeRemovalTargetDecision { throw 'the standalone branch must not run' }
            (Get-WorktreeRemovalRecordedBranchDecision -WorktreePath $script:Target -SessionRoot $script:Session -CommandText $script:Plain).Detail | Should -BeExactly 'from the planner'
            Should -Invoke Get-StandaloneWorktreeRemovalTargetDecision -Times 0 -Exactly
        }
        It 'passes the command text to both branches' {
            Mock Get-PlannerWorktreeRemovalTargetDecision { [pscustomobject]@{ Outcome = 'NoRecord'; Suffix = '' } }
            Mock Get-StandaloneWorktreeRemovalTargetDecision { [pscustomobject]@{ Outcome = 'NoRecord'; Suffix = '' } }
            $null = Get-WorktreeRemovalRecordedBranchDecision -WorktreePath $script:Target -SessionRoot $script:Session -CommandText 'git  worktree remove x'
            foreach ($name in 'Get-PlannerWorktreeRemovalTargetDecision', 'Get-StandaloneWorktreeRemovalTargetDecision') {
                Should -Invoke $name -Times 1 -Exactly -ParameterFilter { $WorktreePath -ceq '/synthetic-worktrees/standalone-a' -and $SessionRoot -ceq '/synthetic-worktrees/main' -and $CommandText -ceq 'git  worktree remove x' }
            }
        }
        It 'combines planner <P> with standalone <S>' -ForEach @(
            @{ P = 'NoRecord'; S = 'Allow'; Outcome = 'Allow'; Suffix = '' }
            @{ P = 'Refuse'; S = 'Allow'; Outcome = 'Allow'; Suffix = '' }
            @{ P = 'Refuse'; S = 'Refuse'; Outcome = 'Refuse'; Suffix = ' P. S.' }
            @{ P = 'NoRecord'; S = 'Refuse'; Outcome = 'Refuse'; Suffix = ' S.' }
            @{ P = 'Refuse'; S = 'NoRecord'; Outcome = 'Refuse'; Suffix = ' P.' }
            @{ P = 'NoRecord'; S = 'NoRecord'; Outcome = 'NoRecord'; Suffix = '' }
        ) {
            $script:PlannerResult = [pscustomobject]@{ Outcome = $P; Suffix = $(if ($P -eq 'Refuse') { ' P.' } else { '' }) }
            $script:StandaloneResult = [pscustomobject]@{ Outcome = $S; Suffix = $(if ($S -eq 'Refuse') { ' S.' } else { '' }) }
            Mock Get-PlannerWorktreeRemovalTargetDecision { $script:PlannerResult }
            Mock Get-StandaloneWorktreeRemovalTargetDecision { $script:StandaloneResult }
            $decision = Get-WorktreeRemovalRecordedBranchDecision -WorktreePath $script:Target -SessionRoot $script:Session -CommandText $script:Plain
            $decision.Outcome | Should -BeExactly $Outcome
            $decision.Suffix | Should -BeExactly $Suffix
        }
    }

    Context 'seam bodies' {
        It 'checkpoint seam returns <Expected> for <Case>' -ForEach @(@{ Case = 'an existing file'; Value = '{"a":1}'; Expected = '{"a":1}' }, @{ Case = 'an absent file'; Value = $null; Expected = $null }) {
            $script:FileText = $Value
            Mock Get-WorktreeRunCheckpointText { $script:FileText }
            $result = Get-StandaloneWorktreeCheckpointText -Path '/synthetic-worktrees/standalone-a/state.json'
            ($null -eq $result) | Should -Be ($null -eq $Expected)
            $result | Should -BeExactly $Expected
            Should -Invoke Get-WorktreeRunCheckpointText -Times 1 -Exactly -ParameterFilter { $Path -ceq '/synthetic-worktrees/standalone-a/state.json' }
        }
        It 'run-record seam passes its four values to the resolver' {
            Mock Resolve-WorktreeRunTargetByRecord { [pscustomobject]@{ Status = 'NoTarget' } }
            (Resolve-StandaloneWorktreeRunRecord -Kind epic -RecordField pr_number -Value '4321' -SessionRoot '/synthetic-worktrees/main').Status | Should -BeExactly 'NoTarget'
            Should -Invoke Resolve-WorktreeRunTargetByRecord -Times 1 -Exactly -ParameterFilter { $Kind -ceq 'epic' -and $RecordField -ceq 'pr_number' -and $Value -ceq '4321' -and $SessionRoot -ceq '/synthetic-worktrees/main' }
        }
    }

    Context 'adapter shape (AST)' {
        BeforeAll {
            function Get-FileAst {
                # Parse one hook file.
                param([string] $Path)
                $tokens = $null
                $errors = $null
                return [System.Management.Automation.Language.Parser]::ParseFile($Path, [ref] $tokens, [ref] $errors)
            }
            function Get-CommandCall {
                # The enclosing function name of every call of one command.
                param($Ast, [string] $Name)
                foreach ($call in @($Ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] }, $true) | Where-Object { $_.GetCommandName() -eq $Name })) {
                    $parent = $call.Parent
                    while ($null -ne $parent -and $parent -isnot [System.Management.Automation.Language.FunctionDefinitionAst]) { $parent = $parent.Parent }
                    [pscustomobject]@{ Function = $(if ($parent) { $parent.Name } else { '' }); Text = $call.Extent.Text }
                }
            }
            $script:AdapterAst = Get-FileAst -Path $script:AdapterFile
            $script:AdapterText = Get-Content -Raw -LiteralPath $script:AdapterFile
        }
        It 'guards the dot-source of <Dependency> in <Owner>' -ForEach @(
            @{ Owner = 'enforce-worktree-removal-gate-standalone.ps1'; Dependency = 'hook-standalone-worktree-removal.ps1' }
            @{ Owner = 'enforce-worktree-removal-gate-planner.ps1'; Dependency = 'enforce-worktree-removal-gate-standalone.ps1' }
        ) {
            $ast = Get-FileAst -Path (Join-Path $script:RepoRoot ".claude/hooks/$Owner")
            $tries = @($ast.EndBlock.Statements | Where-Object { $_ -is [System.Management.Automation.Language.TryStatementAst] -and $_.Body.Extent.Text.Contains("'$Dependency'") })
            $tries.Count | Should -Be 1
            @($tries[0].Body.Statements).Count | Should -Be 1
            $tries[0].CatchClauses[0].Body.Extent.Text.Contains("Add-HookDependencyFailure -Name '$Dependency'") | Should -BeTrue
        }
        It 'starts git only inside its seam and starts no gh' {
            $git = @(Get-CommandCall -Ast $script:AdapterAst -Name 'git')
            $git.Count | Should -Be 1
            $git[0].Function | Should -BeExactly 'Invoke-StandaloneWorktreeGitExe'
            $names = @($script:AdapterAst.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] }, $true) | ForEach-Object { $_.GetCommandName() })
            @($names | Where-Object { $_ -match '(^|-)gh(Exe)?$' }).Count | Should -Be 0
        }
        It 'calls the run-record resolver once with its four parameters' {
            $calls = @(Get-CommandCall -Ast $script:AdapterAst -Name 'Resolve-WorktreeRunTargetByRecord')
            $calls.Count | Should -Be 1
            $calls[0].Function | Should -BeExactly 'Resolve-StandaloneWorktreeRunRecord'
            foreach ($parameter in '-Kind $Kind', '-RecordField $RecordField', '-Value $Value', '-SessionRoot $SessionRoot') { $calls[0].Text.Contains($parameter) | Should -BeTrue -Because $parameter }
        }
        It 'holds no direct file read' { $script:AdapterText | Should -Not -Match 'Get-Content|ReadAllText|ReadAllLines' }
        It 'discloses the policy-level control' { ($script:AdapterText -split '#>', 2, 'SimpleMatch')[0] | Should -Match 'policy-level control' }
    }
}
