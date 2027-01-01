#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Parallel planning-worktree records in the Claude planner adapter (issue #1298).

.DESCRIPTION
    Drives Get-PlannerWorktreeRemovalTargetDecision with its two seams,
    Get-PlannerWorktreeCheckpointText and Invoke-PlannerWorktreeGitExe, mocked in memory. Git exit
    codes are keyed by the operation or by the ref of an ancestry check, so a row states exactly
    which check fails. No row reads a checkpoint file, writes a file, or starts git, and every root
    is a synthetic forward-slash path.
#>

Describe 'enforce-worktree-removal-gate-planner.ps1 parallel records' {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
        $script:AdapterFile = Join-Path $script:RepoRoot '.claude/hooks/enforce-worktree-removal-gate-planner.ps1'
        Import-Module (Join-Path $script:RepoRoot '.claude/lib/worktree-resolution/WorktreeRunRecordPath.psm1') -ErrorAction Stop
        Import-Module (Join-Path $script:RepoRoot '.claude/lib/worktree-resolution/WorktreeRunResolution.psm1') -ErrorAction Stop
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        . $script:AdapterFile
        # The run seam is mocked directly: naming it in the helper would also mock the adapter seam under test.
        Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot' -Surface 'Claude'
        Mock Get-WorktreeRunCheckpointText -ModuleName WorktreeRunResolution -MockWith { $null }
        Mock Get-RemovalGateStateRead { [pscustomobject]@{ Presence = 'Absent'; Text = $null } }
        Mock Get-RemovalGateLiveRoot { '/synthetic-worktrees/main' }

        $script:Main = '/synthetic-worktrees/main'
        $script:Target = '/synthetic-worktrees/main/.claude/worktrees/plan-a'
        $script:EpicPlannerPath = 'artifacts/orchestration/epic-planner-state.json'
        $script:ParallelPlannerPath = 'artifacts/orchestration/parallel-planner-state.json'
        $script:OrchestratorPath = 'artifacts/orchestration/orchestrator-state.json'
        $script:EpicPath = 'artifacts/orchestration/epic-orchestrator-state.json'
        $script:ParallelPath = 'artifacts/orchestration/parallel-orchestrator-state.json'
        $script:NamedText = '{"planner_worktrees":[{"branch":"replan/item-a","purpose":"preparation","preparation_status":"prepared","item_branch":"feature/item-a"}]}'
        $script:DetachedText = '{"planner_worktrees":[{"branch":null,"path":".claude/worktrees/plan-a","purpose":"preparation","preparation_status":"prepared","item_branch":"feature/item-a"}]}'
        $script:EpicText = '{"planner_worktrees":[{"branch":"replan/item-a","purpose":"preparation","preparation_status":"prepared"}]}'
        $script:MainStanza = @('worktree /synthetic-worktrees/main', 'branch refs/heads/main', '')
        $script:NamedStanza = @("worktree $($script:Target)", 'branch refs/heads/replan/item-a', '')
        $script:DetachedStanza = @("worktree $($script:Target)", 'HEAD abc1234', 'detached', '')
        # A second detached worktree that no record names.
        $script:OtherStanza = @('worktree /synthetic-worktrees/main/.claude/worktrees/plan-z', 'HEAD def5678', 'detached', '')
        $script:NamedLabel = "branch 'replan/item-a'"
        $script:DetachedLabel = "detached worktree '.claude/worktrees/plan-a'"

        function Get-ReadFixture {
            # One checkpoint read as the seam returns it.
            param([string] $RelativePath, [string] $Text, [string] $Root = '/synthetic-worktrees/main')
            return [pscustomobject]@{ Root = $Root; Text = $Text; RelativePath = $RelativePath }
        }

        function Use-ParallelScenario {
            # Install the reads, listing, and git exit codes of one row for a named or detached record.
            param(
                [ValidateSet('named', 'detached')][string] $Kind = 'named',
                [AllowNull()][object[]] $Read = $null,
                [object[]] $State = @(),
                [AllowNull()][string[]] $Listing = $null,
                [hashtable] $Exit = @{},
                [string[]] $Status = @()
            )
            if ($null -eq $Read) { $Read = @(Get-ReadFixture $script:ParallelPlannerPath $(if ($Kind -eq 'named') { $script:NamedText } else { $script:DetachedText })) }
            if ($null -eq $Listing) { $Listing = $script:MainStanza + $(if ($Kind -eq 'named') { $script:NamedStanza } else { $script:DetachedStanza }) + $script:OtherStanza }
            $script:Reads = @($Read) + @($State)
            $script:Listing = $Listing
            $script:StatusLine = $Status
            $script:ExitCode = @{ worktree = 0; status = 0; 'rev-parse' = 0; 'feature/item-a' = 0; 'replan/item-a' = 1; main = 1 }
            foreach ($key in $Exit.Keys) { $script:ExitCode[$key] = $Exit[$key] }
            $script:GitCalls = [System.Collections.Generic.List[string]]::new()
        }

        function Get-ParallelRowDecision {
            # Decide the target with a plain command unless the row supplies another one.
            param([string] $WorktreePath = $script:Target, [string] $SessionRoot = $script:Main, [AllowNull()][AllowEmptyString()][string] $CommandText = "git worktree remove $($script:Target)")
            return Get-PlannerWorktreeRemovalTargetDecision -WorktreePath $WorktreePath -SessionRoot $SessionRoot -CommandText $CommandText
        }

        function Get-TargetGitCall {
            # The recorded git calls after the worktree listing.
            return @($script:GitCalls | Where-Object { $_ -notlike '*worktree list --porcelain' })
        }
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    Context 'decision rows' {
        BeforeEach {
            Use-ParallelScenario
            Mock Get-PlannerWorktreeCheckpointText { @($script:Reads | Where-Object { $_.RelativePath -ceq $RelativePath -or $AdditionalRelativePath -ccontains $_.RelativePath }) }
            Mock Invoke-PlannerWorktreeGitExe {
                param([string[]] $GitArgs)
                $script:GitCalls.Add($GitArgs -join ' ')
                $operation = $GitArgs[2]
                $key = if ($operation -eq 'merge-base') { $GitArgs[-1].Substring('refs/remotes/origin/'.Length) } else { $operation }
                $lines = switch ($operation) { 'worktree' { $script:Listing } 'status' { $script:StatusLine } 'rev-parse' { 'abc1234' } default { @() } }
                [pscustomobject]@{ ExitCode = $script:ExitCode[$key]; Output = $lines }
            }
        }

        It 'allows a named record through item_branch' {
            (Get-ParallelRowDecision).Outcome | Should -BeExactly 'Allow'
            @($script:GitCalls | Where-Object { $_ -like '*merge-base*' }) | Should -Be @("-C $($script:Target) merge-base --is-ancestor abc1234 refs/remotes/origin/feature/item-a")
        }
        It 'allows a named record through its branch for <Case>' -ForEach @(
            @{ Case = 'an item ref exit 1'; ItemBranch = $true; Refs = @('feature/item-a', 'replan/item-a') }
            @{ Case = 'no item_branch'; ItemBranch = $false; Refs = @('replan/item-a') }
        ) {
            $text = if ($ItemBranch) { $script:NamedText } else { $script:NamedText.Replace(',"item_branch":"feature/item-a"', '') }
            Use-ParallelScenario -Read @(Get-ReadFixture $script:ParallelPlannerPath $text) -Exit @{ 'feature/item-a' = 1; 'replan/item-a' = 0 }
            (Get-ParallelRowDecision).Outcome | Should -BeExactly 'Allow'
            @($script:GitCalls | Where-Object { $_ -like '*merge-base*' } | ForEach-Object { $_.Split('refs/remotes/origin/')[1] }) | Should -Be $Refs
        }
        It 'allows a detached record through item_branch' {
            Use-ParallelScenario -Kind detached
            $decision = Get-ParallelRowDecision
            $decision.Outcome | Should -BeExactly 'Allow' -Because $decision.Detail
            $decision.Suffix | Should -BeExactly ''
        }
        It 'allows a detached record through main for <Case>' -ForEach @(
            @{ Case = 'an item ref exit 1'; ItemBranch = $true; Refs = @('feature/item-a', 'main') }
            @{ Case = 'no item_branch'; ItemBranch = $false; Refs = @('main') }
        ) {
            $text = if ($ItemBranch) { $script:DetachedText } else { $script:DetachedText.Replace(',"item_branch":"feature/item-a"', '') }
            Use-ParallelScenario -Kind detached -Read @(Get-ReadFixture $script:ParallelPlannerPath $text) -Exit @{ 'feature/item-a' = 1; main = 0 }
            (Get-ParallelRowDecision).Outcome | Should -BeExactly 'Allow'
            @($script:GitCalls | Where-Object { $_ -like '*merge-base*' } | ForEach-Object { $_.Split('refs/remotes/origin/')[1] }) | Should -Be $Refs
        }
        It 'runs the target git checks in order for <Kind>' -ForEach @(@{ Kind = 'named'; Second = 'replan/item-a' }, @{ Kind = 'detached'; Second = 'main' }) {
            Use-ParallelScenario -Kind $Kind -Exit @{ 'feature/item-a' = 1; $Second = 0 }
            (Get-ParallelRowDecision).Outcome | Should -BeExactly 'Allow'
            $script:GitCalls.ToArray() | Should -Be @(
                '-C /synthetic-worktrees/main worktree list --porcelain'
                "-C $($script:Target) status --porcelain=v1 --untracked-files=all"
                "-C $($script:Target) rev-parse --verify HEAD"
                "-C $($script:Target) merge-base --is-ancestor abc1234 refs/remotes/origin/feature/item-a"
                "-C $($script:Target) merge-base --is-ancestor abc1234 refs/remotes/origin/$Second"
            )
        }
        It 'refuses NOT_PUSHED for a detached record' {
            Use-ParallelScenario -Kind detached -Exit @{ 'feature/item-a' = 1; main = 1 }
            (Get-ParallelRowDecision).Suffix | Should -BeExactly " Planner worktree: PLANNER_WORKTREE_NOT_PUSHED: $($script:DetachedLabel) HEAD is on neither the integration nor the branch remote-tracking ref."
        }
        It 'does not fall through after an item ref error for <Kind>' -ForEach @(@{ Kind = 'named' }, @{ Kind = 'detached' }) {
            Use-ParallelScenario -Kind $Kind -Exit @{ 'feature/item-a' = 128; 'replan/item-a' = 0; main = 0 }
            (Get-ParallelRowDecision).Code | Should -BeExactly 'GIT_FAILED'
            @($script:GitCalls | Where-Object { $_ -like '*merge-base*' }).Count | Should -Be 1
        }
        It 'refuses <Code> for a parallel record' -ForEach @(
            @{ Code = 'DIRTY'; Status = @('?? notes.txt'); Exit = @{} }
            @{ Code = 'GIT_FAILED'; Status = @(); Exit = @{ status = 128 } }
            @{ Code = 'GIT_FAILED'; Status = @(); Exit = @{ 'rev-parse' = 128 } }
        ) {
            Use-ParallelScenario -Status $Status -Exit $Exit
            (Get-ParallelRowDecision).Code | Should -BeExactly $Code
        }
        It 'returns NoRecord without git when no candidate exists' -ForEach @(@{ Text = $null }, @{ Text = '{"planner_worktrees":[{"branch":null}]}' }, @{ Text = '{broken' }) {
            $read = @(if ($null -ne $Text) { Get-ReadFixture $script:ParallelPlannerPath $Text })
            Use-ParallelScenario -Read $read
            $decision = Get-ParallelRowDecision
            $decision.Outcome | Should -BeExactly 'NoRecord'
            $decision.Suffix | Should -BeExactly ''
            $script:GitCalls.Count | Should -Be 0
        }
        It 'refuses AMBIGUOUS across both checkpoints' {
            Use-ParallelScenario -Read @((Get-ReadFixture $script:EpicPlannerPath $script:EpicText), (Get-ReadFixture $script:ParallelPlannerPath $script:NamedText))
            (Get-ParallelRowDecision).Code | Should -BeExactly 'AMBIGUOUS'
            @(Get-TargetGitCall).Count | Should -Be 0
        }
        It 'refuses AMBIGUOUS across live roots for <Kind>' -ForEach @(@{ Kind = 'named' }, @{ Kind = 'detached' }) {
            $text = if ($Kind -eq 'named') { $script:NamedText } else { $script:DetachedText }
            Use-ParallelScenario -Kind $Kind -Read @((Get-ReadFixture $script:ParallelPlannerPath $text), (Get-ReadFixture $script:ParallelPlannerPath $text -Root '/synthetic-worktrees/coord'))
            (Get-ParallelRowDecision).Code | Should -BeExactly 'AMBIGUOUS'
        }
        It 'refuses AMBIGUOUS for two listed roots of <Kind>' -ForEach @(@{ Kind = 'named' }, @{ Kind = 'detached' }) {
            $second = if ($Kind -eq 'named') { @('worktree /synthetic-worktrees/copy', 'branch refs/heads/replan/item-a', '') } else { $script:DetachedStanza }
            $first = if ($Kind -eq 'named') { $script:NamedStanza } else { $script:DetachedStanza }
            Use-ParallelScenario -Kind $Kind -Listing ($script:MainStanza + $first + $second)
            $decision = Get-ParallelRowDecision
            $decision.Code | Should -BeExactly 'AMBIGUOUS'
            $decision.Detail | Should -BeLike '*1 matching planner records, 2 live roots*'
        }
        It 'returns NoRecord when the named path disagrees for <Case>' -ForEach @(
            @{ Case = 'an unsafe path'; Path = '.claude/../plan-a' }
            @{ Case = 'an absolute path'; Path = '/synthetic-worktrees/main/.claude/worktrees/plan-a' }
            @{ Case = 'another worktree'; Path = '.claude/worktrees/plan-z' }
        ) {
            Use-ParallelScenario -Read @(Get-ReadFixture $script:ParallelPlannerPath $script:NamedText.Replace('"purpose"', """path"":""$Path"",""purpose"""))
            (Get-ParallelRowDecision).Outcome | Should -BeExactly 'NoRecord'
        }
        It 'returns NoRecord for stanza case <Case>' -ForEach @(
            @{ Case = 'named branch checked out elsewhere'; Kind = 'named'; Branch = 'refs/heads/other'; Elsewhere = 'refs/heads/replan/item-a' }
            @{ Case = 'detached record with a branch at the target'; Kind = 'detached'; Branch = 'refs/heads/other'; Elsewhere = 'refs/heads/another' }
        ) {
            $listing = $script:MainStanza + @("worktree $($script:Target)", "branch $Branch", '', 'worktree /synthetic-worktrees/copy', "branch $Elsewhere", '')
            Use-ParallelScenario -Kind $Kind -Listing $listing
            (Get-ParallelRowDecision).Outcome | Should -BeExactly 'NoRecord'
            @(Get-TargetGitCall).Count | Should -Be 0
        }
        It 'returns NoRecord when a detached path resolves only at the planner checkpoint root' {
            $target = '/synthetic-worktrees/coord/.claude/worktrees/plan-a'
            Use-ParallelScenario -Kind detached -Read @(Get-ReadFixture $script:ParallelPlannerPath $script:DetachedText -Root '/synthetic-worktrees/coord') -Listing ($script:MainStanza + @("worktree $target", 'HEAD abc1234', 'detached', ''))
            (Get-ParallelRowDecision -WorktreePath $target -CommandText "git worktree remove $target").Outcome | Should -BeExactly 'NoRecord'
            $script:GitCalls.ToArray() | Should -Be @('-C /synthetic-worktrees/main worktree list --porcelain')
        }
        It 'returns NoRecord for a detached record when the listing names no main checkout' {
            Use-ParallelScenario -Kind detached -Listing (@('worktree /synthetic-worktrees/main', 'bare', '') + $script:DetachedStanza)
            (Get-ParallelRowDecision).Outcome | Should -BeExactly 'NoRecord'
        }
        It 'names every candidate when the listing fails for <Case>' -ForEach @(
            @{ Case = 'a named and a detached candidate'; Source = 'parallel'; Expected = "branch 'replan/item-a', '.claude/worktrees/plan-a': git worktree list exited 128" }
            @{ Case = 'epic candidates only'; Source = 'epic'; Expected = "branch 'replan/item-a', 'replan/item-a': git worktree list exited 128" }
        ) {
            $read = if ($Source -eq 'parallel') { @((Get-ReadFixture $script:ParallelPlannerPath $script:NamedText), (Get-ReadFixture $script:ParallelPlannerPath $script:DetachedText)) } else { @((Get-ReadFixture $script:EpicPlannerPath $script:EpicText), (Get-ReadFixture $script:EpicPlannerPath $script:EpicText -Root '/synthetic-worktrees/coord')) }
            Use-ParallelScenario -Read $read -Exit @{ worktree = 128 }
            $decision = Get-ParallelRowDecision
            $decision.Code | Should -BeExactly 'GIT_FAILED'
            $decision.Detail | Should -BeExactly $Expected
        }
        It 'reads both planner checkpoints in one call' {
            Use-ParallelScenario -Read @()
            $null = Get-ParallelRowDecision
            Should -Invoke Get-PlannerWorktreeCheckpointText -Times 1 -Exactly
            Should -Invoke Get-PlannerWorktreeCheckpointText -Times 1 -Exactly -ParameterFilter {
                $SessionRoot -ceq '/synthetic-worktrees/main' -and $RelativePath -ceq 'artifacts/orchestration/epic-planner-state.json' -and ($AdditionalRelativePath -join '|') -ceq 'artifacts/orchestration/parallel-planner-state.json'
            }
        }
        It 'skips null read entries' {
            Mock Get-PlannerWorktreeCheckpointText {
                if ($RelativePath -ceq 'artifacts/orchestration/epic-planner-state.json') { return @($null, $script:Reads[0], $null) }
                return , $null
            }
            (Get-ParallelRowDecision).Outcome | Should -BeExactly 'Allow'
        }

        It 'refuses COMMAND_NOT_PLAIN for a <Kind> record' -ForEach @(@{ Kind = 'named' }, @{ Kind = 'detached' }) {
            Use-ParallelScenario -Kind $Kind
            $label = if ($Kind -eq 'named') { $script:NamedLabel } else { $script:DetachedLabel }
            $decision = Get-ParallelRowDecision -CommandText "git worktree remove --force $($script:Target)"
            $decision.Outcome | Should -BeExactly 'Refuse'
            $decision.Code | Should -BeExactly 'COMMAND_NOT_PLAIN'
            $decision.Detail | Should -BeExactly "$label is removed only by a plain git worktree remove command"
        }
        It 'refuses COMMAND_NOT_PLAIN for <Case> command text' -ForEach @(@{ Case = 'missing'; Text = $null }, @{ Case = 'empty'; Text = '' }, @{ Case = 'blank'; Text = '   ' }) {
            (Get-ParallelRowDecision -CommandText $Text).Code | Should -BeExactly 'COMMAND_NOT_PLAIN'
            (Get-PlannerWorktreeRemovalTargetDecision -WorktreePath $script:Target -SessionRoot $script:Main).Code | Should -BeExactly 'COMMAND_NOT_PLAIN'
        }
        It 'COMMAND_NOT_PLAIN reads no in-use state' {
            $null = Get-ParallelRowDecision -CommandText "git worktree remove -f $($script:Target)"
            Should -Invoke Get-PlannerWorktreeCheckpointText -Times 1 -Exactly
            $script:GitCalls.ToArray() | Should -Be @('-C /synthetic-worktrees/main worktree list --porcelain')
        }
        It 'reports AMBIGUOUS before COMMAND_NOT_PLAIN' {
            Use-ParallelScenario -Read @((Get-ReadFixture $script:ParallelPlannerPath $script:NamedText), (Get-ReadFixture $script:ParallelPlannerPath $script:NamedText -Root '/synthetic-worktrees/coord'))
            (Get-ParallelRowDecision -CommandText 'git worktree remove --force x').Code | Should -BeExactly 'AMBIGUOUS'
        }
        It 'reports COMMAND_NOT_PLAIN before NOT_ELIGIBLE' {
            Use-ParallelScenario -Read @(Get-ReadFixture $script:ParallelPlannerPath $script:NamedText.Replace('feature/item-a', 'a..b'))
            (Get-ParallelRowDecision -CommandText "git worktree remove --force $($script:Target)").Code | Should -BeExactly 'COMMAND_NOT_PLAIN'
        }
        It 'ignores command text for an epic record <Case>' -ForEach @(
            @{ Case = 'that allows'; Exit = @{ 'replan/item-a' = 0 }; Status = @(); Outcome = 'Allow'; Code = '' }
            @{ Case = 'that is dirty'; Exit = @{}; Status = @('?? a.txt'); Outcome = 'Refuse'; Code = 'DIRTY' }
            @{ Case = 'that is not pushed'; Exit = @{}; Status = @(); Outcome = 'Refuse'; Code = 'NOT_PUSHED' }
        ) {
            Use-ParallelScenario -Read @(Get-ReadFixture $script:EpicPlannerPath $script:EpicText) -Exit $Exit -Status $Status
            $results = @(
                Get-PlannerWorktreeRemovalTargetDecision -WorktreePath $script:Target -SessionRoot $script:Main
                Get-ParallelRowDecision
                Get-ParallelRowDecision -CommandText "git worktree remove --force $($script:Target)"
            )
            $results[0].Outcome | Should -BeExactly $Outcome
            [string] $results[0].Code | Should -BeExactly $Code
            @($results | ForEach-Object { $_ | ConvertTo-Json -Compress } | Sort-Object -Unique -CaseSensitive).Count | Should -Be 1
        }
        It 'refuses NOT_ELIGIBLE for an invalid item_branch on a <Kind> record' -ForEach @(@{ Kind = 'named' }, @{ Kind = 'detached' }) {
            $text = if ($Kind -eq 'named') { $script:NamedText } else { $script:DetachedText }
            $label = if ($Kind -eq 'named') { $script:NamedLabel } else { $script:DetachedLabel }
            Use-ParallelScenario -Kind $Kind -Read @(Get-ReadFixture $script:ParallelPlannerPath $text.Replace('feature/item-a', 'a..b')) -Exit @{ 'replan/item-a' = 0; main = 0 }
            $decision = Get-ParallelRowDecision
            $decision.Code | Should -BeExactly 'NOT_ELIGIBLE'
            $decision.Detail | Should -BeExactly "$label has an invalid item_branch"
            @(Get-TargetGitCall).Count | Should -Be 0
        }
        It 'refuses NOT_ELIGIBLE for <Field> <Value>' -ForEach @(
            @{ Field = 'purpose'; Value = 'absent'; Old = '"purpose":"preparation",'; New = '' }
            @{ Field = 'purpose'; Value = 'Preparation'; Old = '"purpose":"preparation"'; New = '"purpose":"Preparation"' }
            @{ Field = 'preparation_status'; Value = 'absent'; Old = '"preparation_status":"prepared",'; New = '' }
            @{ Field = 'preparation_status'; Value = 'in_progress'; Old = '"prepared"'; New = '"in_progress"' }
            @{ Field = 'preparation_status'; Value = 'removed'; Old = '"prepared"'; New = '"removed"' }
            @{ Field = 'preparation_status'; Value = 'Prepared'; Old = '"prepared"'; New = '"Prepared"' }
        ) {
            Use-ParallelScenario -Read @(Get-ReadFixture $script:ParallelPlannerPath $script:NamedText.Replace($Old, $New))
            (Get-ParallelRowDecision).Code | Should -BeExactly 'NOT_ELIGIBLE'
        }
        It 'allows fanned_in' {
            Use-ParallelScenario -Read @(Get-ReadFixture $script:ParallelPlannerPath $script:NamedText.Replace('"prepared"', '"fanned_in"'))
            (Get-ParallelRowDecision).Outcome | Should -BeExactly 'Allow'
        }
    }

    Context 'in-use conditions' {
        BeforeEach {
            Use-ParallelScenario
            Mock Get-PlannerWorktreeCheckpointText { @($script:Reads | Where-Object { $_.RelativePath -ceq $RelativePath -or $AdditionalRelativePath -ccontains $_.RelativePath }) }
            Mock Invoke-PlannerWorktreeGitExe {
                param([string[]] $GitArgs)
                $script:GitCalls.Add($GitArgs -join ' ')
                $lines = switch ($GitArgs[2]) { 'worktree' { $script:Listing } 'rev-parse' { 'abc1234' } default { @() } }
                [pscustomobject]@{ ExitCode = 0; Output = $lines }
            }
        }

        It 'refuses U1 when the target <Case>' -ForEach @(
            @{ Case = 'equals the session root'; Session = '/synthetic-worktrees/main/.claude/worktrees/plan-a'; Root = '/synthetic-worktrees/main' }
            @{ Case = 'encloses the session root'; Session = '/synthetic-worktrees/main/.claude/worktrees/plan-a/src'; Root = '/synthetic-worktrees/main' }
            @{ Case = 'is the planner checkpoint root'; Session = '/synthetic-worktrees/main'; Root = '/synthetic-worktrees/main/.claude/worktrees/plan-a' }
        ) {
            Use-ParallelScenario -Read @(Get-ReadFixture $script:ParallelPlannerPath $script:NamedText -Root $Root)
            $decision = Get-ParallelRowDecision -SessionRoot $Session
            $decision.Code | Should -BeExactly 'IN_USE'
            $decision.Detail | Should -BeLike 'U1 *'
        }
        It 'refuses U2 for the main checkout' {
            Use-ParallelScenario -Listing @('worktree /synthetic-worktrees/main', 'branch refs/heads/replan/item-a', '') -Read @(Get-ReadFixture $script:ParallelPlannerPath $script:NamedText -Root '/synthetic-worktrees/coord')
            (Get-ParallelRowDecision -WorktreePath $script:Main -SessionRoot '/synthetic-worktrees/coord').Detail | Should -BeLike 'U2 *'
        }
        It 'refuses U3 for a locked <Kind> target' -ForEach @(@{ Kind = 'named' }, @{ Kind = 'detached' }) {
            $stanza = if ($Kind -eq 'named') { $script:NamedStanza } else { $script:DetachedStanza }
            Use-ParallelScenario -Kind $Kind -Listing ($script:MainStanza + @($stanza | Where-Object { $_ }) + @('locked', ''))
            (Get-ParallelRowDecision).Detail | Should -BeLike 'U3 *'
        }
        It 'evaluates U4 for <Case>' -ForEach @(
            @{ Case = 'an unparseable checkpoint'; Text = '{broken'; Refused = $true }
            @{ Case = 'another next_step'; Text = '{"next_step":"S7_pr_authoring"}'; Refused = $true }
            @{ Case = 'S5_atomic_execution'; Text = '{"next_step":"S5_atomic_execution"}'; Refused = $false }
        ) {
            Use-ParallelScenario -State @(Get-ReadFixture $script:OrchestratorPath $Text -Root $script:Target)
            $decision = Get-ParallelRowDecision
            if ($Refused) { $decision.Detail | Should -BeLike 'U4 *' } else { $decision.Outcome | Should -BeExactly 'Allow' }
        }
        It 'refuses U5 for <Kind> by <Match>' -ForEach @(
            @{ Kind = 'named'; Match = 'branch'; Feature = '{"branch_name":"replan/item-a","worktree_path":"/elsewhere"}' }
            @{ Kind = 'named'; Match = 'path'; Feature = '{"branch_name":"other","worktree_path":".claude/worktrees/plan-a"}' }
            @{ Kind = 'detached'; Match = 'path'; Feature = '{"branch_name":"other","worktree_path":".claude/worktrees/plan-a"}' }
        ) {
            Use-ParallelScenario -Kind $Kind -State @(Get-ReadFixture $script:EpicPath "{""route_id"":""epic"",""features"":[$Feature]}")
            (Get-ParallelRowDecision).Detail | Should -BeLike 'U5 *'
        }
        It 'U5 compares only the path for a detached record' {
            Use-ParallelScenario -Kind detached -State @(Get-ReadFixture $script:EpicPath '{"route_id":"epic","features":[{"branch_name":"","worktree_path":"/elsewhere"}]}')
            (Get-ParallelRowDecision).Outcome | Should -BeExactly 'Allow'
        }
        It 'refuses U6 for <Source> records' -ForEach @(@{ Source = 'epic' }, @{ Source = 'named parallel' }) {
            $read = if ($Source -eq 'epic') { Get-ReadFixture $script:EpicPlannerPath $script:EpicText } else { Get-ReadFixture $script:ParallelPlannerPath $script:NamedText }
            Use-ParallelScenario -Read @($read) -State @(Get-ReadFixture $script:ParallelPath '{"route_id":"parallel","items":[{"branch_name":"replan/item-a","worktree_path":"/elsewhere","merge_status":"ci_green"}]}')
            $decision = Get-ParallelRowDecision
            $decision.Code | Should -BeExactly 'IN_USE'
            $decision.Detail | Should -BeExactly "U6 a live parallel-orchestrator checkpoint records the worktree of $($script:NamedLabel) on an unfinished item"
            @(Get-TargetGitCall).Count | Should -Be 0
        }
        It 'refuses IN_USE for a detached parallel record named by an unfinished parallel item' {
            Use-ParallelScenario -Kind detached -State @(Get-ReadFixture $script:ParallelPath '{"route_id":"parallel","items":[{"branch_name":"feature/item-a","worktree_path":"/synthetic-worktrees/main/.claude/worktrees/plan-a"}]}')
            $decision = Get-ParallelRowDecision
            $decision.Code | Should -BeExactly 'IN_USE'
            $decision.Detail | Should -BeExactly "U6 a live parallel-orchestrator checkpoint records the worktree of detached worktree '.claude/worktrees/plan-a' on an unfinished item"
            Should -Invoke Get-PlannerWorktreeCheckpointText -Times 1 -Exactly -ParameterFilter { $RelativePath -ceq 'artifacts/orchestration/parallel-orchestrator-state.json' }
        }

        Context 'a relative item path and two checkpoint roots' {
            BeforeEach {
                $script:CoordTarget = '/synthetic-worktrees/coord/.claude/worktrees/plan-b'
                $script:CoordListing = $script:MainStanza + @('worktree /synthetic-worktrees/coord', 'branch refs/heads/coord', '', "worktree $($script:CoordTarget)", 'branch refs/heads/replan/item-a', '')
                $script:RelativeItem = '{"route_id":"parallel","items":[{"branch_name":"feature/other","worktree_path":".claude/worktrees/plan-b"}]}'
            }
            It 'refuses IN_USE when a parallel checkpoint at another root records the target relative to that root' {
                Use-ParallelScenario -Listing $script:CoordListing -State @(Get-ReadFixture $script:ParallelPath $script:RelativeItem -Root '/synthetic-worktrees/coord')
                $decision = Get-ParallelRowDecision -WorktreePath $script:CoordTarget -CommandText "git worktree remove $($script:CoordTarget)"
                $decision.Detail | Should -BeExactly "U6 a live parallel-orchestrator checkpoint records the worktree of branch 'replan/item-a' on an unfinished item"
            }
            It 'does not refuse U6 when the same relative record is read at the main root' {
                Use-ParallelScenario -Listing $script:CoordListing -State @(Get-ReadFixture $script:ParallelPath $script:RelativeItem -Root '/synthetic-worktrees/main')
                (Get-ParallelRowDecision -WorktreePath $script:CoordTarget -CommandText "git worktree remove $($script:CoordTarget)").Outcome | Should -BeExactly 'Allow'
            }
        }
        It 'refuses U6 for a path relative to the main root' {
            Use-ParallelScenario -State @(Get-ReadFixture $script:ParallelPath '{"route_id":"parallel","items":[{"branch_name":"feature/other","worktree_path":".claude/worktrees/plan-a"}]}' -Root '/synthetic-worktrees/coord')
            (Get-ParallelRowDecision).Detail | Should -BeLike 'U6 *'
        }
        It 'reads U6 state only under the in-use guard for <Case>' -ForEach @(
            @{ Case = 'AMBIGUOUS'; Session = '/synthetic-worktrees/main'; Target = '/synthetic-worktrees/main/.claude/worktrees/plan-a'; Reads = 0 }
            @{ Case = 'U1'; Session = '/synthetic-worktrees/main/.claude/worktrees/plan-a'; Target = '/synthetic-worktrees/main/.claude/worktrees/plan-a'; Reads = 0 }
            @{ Case = 'U2'; Session = '/synthetic-worktrees/coord'; Target = '/synthetic-worktrees/main'; Reads = 0 }
            @{ Case = 'U3'; Session = '/synthetic-worktrees/main'; Target = '/synthetic-worktrees/main/.claude/worktrees/plan-a'; Reads = 0 }
            @{ Case = 'an idle target'; Session = '/synthetic-worktrees/main'; Target = '/synthetic-worktrees/main/.claude/worktrees/plan-a'; Reads = 1 }
        ) {
            $read = Get-ReadFixture $script:ParallelPlannerPath $script:NamedText -Root '/synthetic-worktrees/coord'
            switch ($Case) {
                'AMBIGUOUS' { Use-ParallelScenario -Read @($read, $read) }
                'U2' { Use-ParallelScenario -Read @($read) -Listing @('worktree /synthetic-worktrees/main', 'branch refs/heads/replan/item-a', '') }
                'U3' { Use-ParallelScenario -Read @($read) -Listing ($script:MainStanza + @("worktree $Target", 'branch refs/heads/replan/item-a', 'locked', '')) }
                default { Use-ParallelScenario -Read @($read) }
            }
            $decision = Get-ParallelRowDecision -WorktreePath $Target -SessionRoot $Session
            if ($Reads -eq 1) { $decision.Outcome | Should -BeExactly 'Allow' } else { "$($decision.Code) $($decision.Detail)" | Should -BeLike "*$Case*" }
            Should -Invoke Get-PlannerWorktreeCheckpointText -Times $Reads -Exactly -ParameterFilter { $RelativePath -ceq 'artifacts/orchestration/parallel-orchestrator-state.json' }
        }
        It 'U6 does not refuse for <Case>' -ForEach @(
            @{ Case = 'a finished item'; Text = '{"route_id":"parallel","items":[{"branch_name":"replan/item-a","merge_status":"merged"}]}' }
            @{ Case = 'a withdrawn item'; Text = '{"route_id":"parallel","items":[{"branch_name":"replan/item-a","state":"withdrawn"}]}' }
        ) {
            Use-ParallelScenario -State @(Get-ReadFixture $script:ParallelPath $Text)
            (Get-ParallelRowDecision).Outcome | Should -BeExactly 'Allow'
        }
        It 'refuses an unparseable parallel-orchestrator checkpoint of a parallel record' {
            # This case was a row of 'U6 does not refuse for <Case>'. Finding F2 requires the adapter to refuse
            # a run checkpoint it cannot read, while the pure U6 fact stays false for unparseable text (AC-4).
            Use-ParallelScenario -State @(Get-ReadFixture $script:ParallelPath '{broken')
            Mock Get-RemovalGateStateRead -ParameterFilter { $Path -ceq '/synthetic-worktrees/main/artifacts/orchestration/parallel-orchestrator-state.json' } { [pscustomobject]@{ Presence = 'Present'; Text = '{broken' } }
            $decision = Get-ParallelRowDecision
            $decision.Outcome | Should -BeExactly 'Refuse'
            $decision.Code | Should -BeExactly 'IN_USE'
            $decision.Detail | Should -BeExactly "the checkpoint '/synthetic-worktrees/main/artifacts/orchestration/parallel-orchestrator-state.json' cannot be read as a JSON object"
            @(Get-TargetGitCall).Count | Should -Be 0
        }
    }

    It 'seam returns each relative path beneath each root' {
        Mock Get-WorktreeItemLiveRoot { , [string[]] @('/synthetic-worktrees/main', '/synthetic-worktrees/coord') }
        Mock Get-WorktreeRunCheckpointText { if ($Path -cne '/synthetic-worktrees/coord/a.json') { "text of $Path" } else { $null } }
        $reads = @(Get-PlannerWorktreeCheckpointText -SessionRoot '/synthetic-worktrees/main' -RelativePath 'a.json' -AdditionalRelativePath @('b.json'))
        @($reads | ForEach-Object { "$($_.Root) $($_.RelativePath) $($_.Text)" }) | Should -Be @(
            '/synthetic-worktrees/main a.json text of /synthetic-worktrees/main/a.json'
            '/synthetic-worktrees/main b.json text of /synthetic-worktrees/main/b.json'
            '/synthetic-worktrees/coord b.json text of /synthetic-worktrees/coord/b.json'
        )
    }

    Context 'adapter shape (AST)' {
        BeforeAll {
            $tokens = $null
            $errors = $null
            $script:Ast = [System.Management.Automation.Language.Parser]::ParseFile($script:AdapterFile, [ref] $tokens, [ref] $errors)
            $script:AdapterText = Get-Content -Raw -LiteralPath $script:AdapterFile
        }
        It 'starts no gh' {
            $names = @($script:Ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] }, $true) | ForEach-Object { $_.GetCommandName() })
            @($names | Where-Object { $_ -match '(^|-)gh(Exe)?$' }).Count | Should -Be 0
        }
        It 'dot-sources the parallel file in a guarded single-statement try' {
            $tries = @($script:Ast.EndBlock.Statements | Where-Object { $_ -is [System.Management.Automation.Language.TryStatementAst] -and $_.Body.Extent.Text -match "'hook-planner-worktree-removal-parallel\.ps1'" })
            $tries.Count | Should -Be 1
            @($tries[0].Body.Statements).Count | Should -Be 1
            $tries[0].CatchClauses[0].Body.Extent.Text | Should -Match "Add-HookDependencyFailure -Name 'hook-planner-worktree-removal-parallel\.ps1'"
        }
        It 'describes both planner checkpoints' {
            $help = ($script:AdapterText -split '#>', 2, 'SimpleMatch')[0]
            foreach ($token in 'epic-planner-state.json', 'parallel-planner-state.json', 'U1', 'U2', 'U3', 'U4', 'U5', 'U6') { $help | Should -Match ([regex]::Escape($token)) }
        }
    }

    It 'leaves the Codex adapter unchanged' {
        $text = Get-Content -Raw -LiteralPath (Join-Path $script:RepoRoot '.codex/hooks/enforce-epic-worktree-removal-gate-planner.ps1')
        foreach ($token in 'hook-planner-worktree-removal-parallel', 'parallel-planner-state.json', 'U6', 'Label', 'BranchRef') {
            $text | Should -Not -Match ([regex]::Escape($token))
        }
    }
}
