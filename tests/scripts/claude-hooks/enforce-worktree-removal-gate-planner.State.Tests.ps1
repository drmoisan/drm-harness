#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Nested worktrees and unreadable checkpoints for parallel planning records (issue #1298, F1 and F2).

.DESCRIPTION
    Each row starts from a clean, pushed planning worktree that one parallel record names and the
    planner branch allows, and adds one registered inner worktree or one defective checkpoint. The
    epic-record rows show that the same states leave an epic planner record unchanged. The adapter
    seams and the two state seams are mocked in memory. No row reads or writes a file or starts git,
    and every root is a synthetic forward-slash path.
#>

Describe 'enforce-worktree-removal-gate-planner.ps1 state checks' {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
        Import-Module (Join-Path $script:RepoRoot '.claude/lib/worktree-resolution/WorktreeRunRecordPath.psm1') -ErrorAction Stop
        Import-Module (Join-Path $script:RepoRoot '.claude/lib/worktree-resolution/WorktreeRunResolution.psm1') -ErrorAction Stop
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        . (Join-Path $script:RepoRoot '.claude/hooks/enforce-worktree-removal-gate-planner.ps1')
        Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' -Surface 'Claude'

        $script:Main = '/synthetic-worktrees/main'
        $script:Target = '/synthetic-worktrees/main/.claude/worktrees/plan-a'
        $script:Inner = "$($script:Target)/.claude/worktrees/agent-inner"
        $script:Folder = 'artifacts/orchestration'
        $script:Record = '{"planner_worktrees":[{"branch":"replan/item-a","path":".claude/worktrees/plan-a","purpose":"preparation","preparation_status":"prepared"}]}'
        $script:TargetState = "$($script:Target)/$($script:Folder)/orchestrator-state.json"

        function Get-StateFixture {
            # One result of the state seam.
            param([string] $Presence, [AllowNull()] $Text = $null)
            return [pscustomobject]@{ Presence = $Presence; Text = $Text }
        }

        function Use-PlannerStateScenario {
            # Install a named or detached parallel record, or an epic record, with its listing.
            param([ValidateSet('named', 'detached', 'epic')][string] $Kind = 'named', [string[]] $Extra = @())
            $script:RecordFile = if ($Kind -eq 'epic') { "$($script:Folder)/epic-planner-state.json" } else { "$($script:Folder)/parallel-planner-state.json" }
            $script:RecordText = if ($Kind -eq 'detached') { $script:Record.Replace('"replan/item-a"', 'null') } else { $script:Record }
            $head = if ($Kind -eq 'detached') { @('HEAD abc1234', 'detached') } else { @('branch refs/heads/replan/item-a') }
            $script:Listing = @('worktree /synthetic-worktrees/main', 'branch refs/heads/main', '', "worktree $($script:Target)") + $head + @('') + $Extra
        }

        function Get-PlannerStateDecision {
            # Decide the target with a plain command unless the row supplies another one.
            param([string] $CommandText = "git worktree remove $($script:Target)")
            return Get-PlannerWorktreeRemovalTargetDecision -WorktreePath $script:Target -SessionRoot $script:Main -CommandText $CommandText
        }
    }

    BeforeEach {
        Use-PlannerStateScenario
        $script:LiveRoot = @('/synthetic-worktrees/main', $script:Target)
        $script:State = @{}
        $script:Read = @()
        $script:GitCalls = [System.Collections.Generic.List[string]]::new()
        Mock Get-PlannerWorktreeCheckpointText {
            # The record, then the further reads of the row, as the real seam returns them.
            $reads = @([pscustomobject]@{ Root = '/synthetic-worktrees/main'; Text = $script:RecordText; RelativePath = $script:RecordFile }) + $script:Read
            @($reads | Where-Object { $_.RelativePath -ceq $RelativePath -or $AdditionalRelativePath -ccontains $_.RelativePath })
        }
        Mock Invoke-PlannerWorktreeGitExe {
            param([string[]] $GitArgs)
            $script:GitCalls.Add($GitArgs -join ' ')
            $lines = switch ($GitArgs[2]) { 'worktree' { $script:Listing } 'rev-parse' { 'abc1234' } default { @() } }
            [pscustomobject]@{ ExitCode = 0; Output = $lines }
        }
        Mock Get-RemovalGateLiveRoot { $script:LiveRoot }
        Mock Get-RemovalGateStateRead { if ($script:State.ContainsKey($Path)) { $script:State[$Path] } else { Get-StateFixture 'Absent' } }
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    Context 'registered worktrees inside the target' {
        It 'refuses IN_USE and names the inner worktree for a <Kind> record' -ForEach @(@{ Kind = 'named' }, @{ Kind = 'detached' }) {
            Use-PlannerStateScenario -Kind $Kind -Extra @("worktree $($script:Inner)", 'branch refs/heads/inner', '')
            $decision = Get-PlannerStateDecision
            $decision.Outcome | Should -BeExactly 'Refuse'
            $decision.Code | Should -BeExactly 'IN_USE'
            $decision.Detail | Should -BeExactly "the worktree contains the registered worktree '$($script:Inner)'"
        }
        It 'refuses for a <State> inner worktree' -ForEach @(
            @{ State = 'clean'; Lines = @('branch refs/heads/inner') }
            @{ State = 'locked'; Lines = @('branch refs/heads/inner', 'locked claude agent agent-inner (pid 4242 start 99)') }
            @{ State = 'prunable'; Lines = @('branch refs/heads/inner', 'prunable gitdir file points to non-existent location') }
            @{ State = 'bare'; Lines = @('bare') }
        ) {
            Use-PlannerStateScenario -Extra (@("worktree $($script:Inner)") + $Lines + @(''))
            $decision = Get-PlannerStateDecision
            $decision.Outcome | Should -BeExactly 'Refuse'
            $decision.Detail | Should -BeLike "*'$($script:Inner)'"
        }
        It 'allows a target with <Case>' -ForEach @(
            @{ Case = 'sibling worktrees only'; Lines = @('worktree /synthetic-worktrees/main/.claude/worktrees/agent-b', 'branch refs/heads/b', '', 'worktree /synthetic-worktrees/other', 'branch refs/heads/other', '') }
            @{ Case = 'a sibling that shares its name prefix'; Lines = @('worktree /synthetic-worktrees/main/.claude/worktrees/plan-a-2', 'branch refs/heads/a2', '') }
        ) {
            Use-PlannerStateScenario -Extra $Lines
            (Get-PlannerStateDecision).Outcome | Should -BeExactly 'Allow'
        }
    }

    Context 'checkpoints that cannot be read' {
        It 'refuses IN_USE for a truncated <File>' -ForEach @(@{ File = 'epic-orchestrator-state.json' }, @{ File = 'parallel-orchestrator-state.json' }, @{ File = 'epic-planner-state.json' }, @{ File = 'parallel-planner-state.json' }) {
            # The defective planner file lies below the second live root, so the record itself stays readable.
            $root = if ($File -like '*planner-state.json') { $script:Target } else { $script:Main }
            $path = "$root/$($script:Folder)/$File"
            $script:State[$path] = Get-StateFixture 'Present' '{"route_id":"parallel","items":[{"branch_name":"replan/item-a","merge_stat'
            $decision = Get-PlannerStateDecision
            $decision.Outcome | Should -BeExactly 'Refuse'
            $decision.Code | Should -BeExactly 'IN_USE'
            $decision.Detail | Should -BeExactly "the checkpoint '$path' cannot be read as a JSON object"
        }
        It 'refuses IN_USE for an unreadable <File>' -ForEach @(@{ File = 'epic-orchestrator-state.json' }, @{ File = 'parallel-orchestrator-state.json' }, @{ File = 'epic-planner-state.json' }, @{ File = 'parallel-planner-state.json' }) {
            $path = "$($script:Target)/$($script:Folder)/$File"
            $script:State[$path] = Get-StateFixture 'Present'
            $decision = Get-PlannerStateDecision
            $decision.Outcome | Should -BeExactly 'Refuse'
            $decision.Code | Should -BeExactly 'IN_USE'
            $decision.Detail | Should -BeExactly "the checkpoint '$path' cannot be read as a JSON object"
        }
        It 'refuses IN_USE for an unreadable target checkpoint' {
            $script:State[$script:TargetState] = Get-StateFixture 'Present'
            $decision = Get-PlannerStateDecision
            $decision.Outcome | Should -BeExactly 'Refuse'
            $decision.Code | Should -BeExactly 'IN_USE'
            $decision.Detail | Should -BeExactly "the checkpoint '$($script:TargetState)' cannot be read as a JSON object"
        }
        It 'refuses for a truncated checkpoint below the second live root' {
            $script:LiveRoot = @('/synthetic-worktrees/main', '/synthetic-worktrees/coord')
            $script:State["/synthetic-worktrees/coord/$($script:Folder)/parallel-orchestrator-state.json"] = Get-StateFixture 'Present' '{"route_id":'
            $decision = Get-PlannerStateDecision
            $decision.Outcome | Should -BeExactly 'Refuse'
            $decision.Code | Should -BeExactly 'IN_USE'
            $decision.Detail | Should -BeLike "*'/synthetic-worktrees/coord/artifacts/orchestration/parallel-orchestrator-state.json'*"
        }
        It 'refuses for a target checkpoint outside the live set' {
            # The file is valid, but no read below a live root examined it.
            $script:LiveRoot = @('/synthetic-worktrees/main')
            $script:State[$script:TargetState] = Get-StateFixture 'Present' '{"next_step":"S5_atomic_execution"}'
            $decision = Get-PlannerStateDecision
            $decision.Code | Should -BeExactly 'IN_USE'
            $decision.Detail | Should -BeExactly "the checkpoint '$($script:TargetState)' lies below a worktree root that the record queries did not examine"
        }
        It 'refuses IN_USE for a listed root outside the live set' {
            Use-PlannerStateScenario -Extra @('worktree /synthetic-worktrees/offline', 'branch refs/heads/offline', '')
            $path = "/synthetic-worktrees/offline/$($script:Folder)/parallel-orchestrator-state.json"
            $script:State[$path] = Get-StateFixture 'Present' '{"items":[]}'
            $decision = Get-PlannerStateDecision
            $decision.Code | Should -BeExactly 'IN_USE'
            $decision.Detail | Should -BeExactly "the checkpoint '$path' lies below a worktree root that the record queries did not examine"
        }
        It 'allows when every other checkpoint is absent' {
            (Get-PlannerStateDecision).Outcome | Should -BeExactly 'Allow'
            Should -Invoke Get-RemovalGateStateRead -ParameterFilter { $Path -ceq $script:TargetState } -Times 1 -Exactly
        }
        It 'allows with readable checkpoints that do not record the target' {
            foreach ($file in 'epic-orchestrator', 'parallel-orchestrator', 'epic-planner', 'parallel-planner') {
                $script:State["$($script:Main)/$($script:Folder)/$file-state.json"] = Get-StateFixture 'Present' '{"items":[],"planner_worktrees":[]}'
            }
            $script:State[$script:TargetState] = Get-StateFixture 'Present' '{"next_step":"S5_atomic_execution"}'
            (Get-PlannerStateDecision).Outcome | Should -BeExactly 'Allow'
        }
        It 'refuses IN_USE for <Case>' -ForEach @(
            @{ Case = 'an undetermined presence'; Roots = @('/synthetic-worktrees/main'); Presence = 'Unknown'; Detail = "the checkpoint '/synthetic-worktrees/main/artifacts/orchestration/epic-orchestrator-state.json' cannot be read as a JSON object" }
            @{ Case = 'an empty live-root listing'; Roots = @(); Presence = 'Absent'; Detail = 'the live worktree roots could not be listed' }
            @{ Case = 'a blank live-root listing'; Roots = @('', ' '); Presence = 'Absent'; Detail = 'the live worktree roots could not be listed' }
            @{ Case = 'a thrown live-root listing'; Roots = $null; Presence = 'Absent'; Detail = 'the live worktree roots could not be listed' }
        ) {
            $script:CaseRoots = $Roots
            $script:State["$($script:Main)/$($script:Folder)/epic-orchestrator-state.json"] = Get-StateFixture $Presence
            Mock Get-RemovalGateLiveRoot { if ($null -eq $script:CaseRoots) { throw 'git could not list the worktrees' } else { $script:CaseRoots } }
            $decision = Get-PlannerStateDecision
            $decision.Outcome | Should -BeExactly 'Refuse'
            $decision.Code | Should -BeExactly 'IN_USE'
            $decision.Detail | Should -BeExactly $Detail
        }
    }

    Context 'order and scope of the new checks' {
        It 'keeps the <Code> refusal before the new checks' -ForEach @(
            @{ Code = 'COMMAND_NOT_PLAIN'; Command = 'git worktree remove --force /synthetic-worktrees/main/.claude/worktrees/plan-a'; From = ''; To = ''; Lock = @() }
            @{ Code = 'NOT_ELIGIBLE'; Command = 'git worktree remove /synthetic-worktrees/main/.claude/worktrees/plan-a'; From = '"prepared"'; To = '"pending"'; Lock = @() }
            @{ Code = 'IN_USE'; Command = 'git worktree remove /synthetic-worktrees/main/.claude/worktrees/plan-a'; From = ''; To = ''; Lock = @('locked busy') }
        ) {
            # The same scenario without and with the new defects must give the same refusal text.
            if ($From) { $script:RecordText = $script:RecordText.Replace($From, $To) }
            $base = @($script:Listing | Select-Object -SkipLast 1) + $Lock + @('')
            $script:Listing = $base
            $before = Get-PlannerStateDecision -CommandText $Command
            $script:Listing = $base + @("worktree $($script:Inner)", 'branch refs/heads/inner', '')
            $script:State[$script:TargetState] = Get-StateFixture 'Unknown'
            $after = Get-PlannerStateDecision -CommandText $Command
            $before.Code | Should -BeExactly $Code
            $after.Code | Should -BeExactly $Code
            $after.Detail | Should -BeExactly $before.Detail
            Should -Invoke Get-RemovalGateStateRead -Times 0 -Exactly
        }
        It 'starts no git on the target for a new refusal' {
            $script:State[$script:TargetState] = Get-StateFixture 'Unknown'
            (Get-PlannerStateDecision).Code | Should -BeExactly 'IN_USE'
            Use-PlannerStateScenario -Extra @("worktree $($script:Inner)", 'branch refs/heads/inner', '')
            (Get-PlannerStateDecision).Code | Should -BeExactly 'IN_USE'
            @($script:GitCalls | Where-Object { $_ -notlike "-C $($script:Main) worktree list*" }).Count | Should -Be 0
            $script:GitCalls.Count | Should -Be 2
        }
        It 'leaves an epic record unchanged for <Case>' -ForEach @(
            @{ Case = 'an inner worktree'; File = $null }
            @{ Case = 'a truncated epic-orchestrator checkpoint'; File = 'epic-orchestrator-state.json' }
            @{ Case = 'a truncated parallel-orchestrator checkpoint'; File = 'parallel-orchestrator-state.json' }
            @{ Case = 'a truncated parallel-planner checkpoint'; File = 'parallel-planner-state.json' }
            @{ Case = 'a truncated second epic-planner checkpoint'; File = 'epic-planner-state.json' }
        ) {
            $extra = if ($File) { @() } else { @("worktree $($script:Inner)", 'branch refs/heads/inner', '') }
            Use-PlannerStateScenario -Kind epic -Extra $extra
            if ($File) {
                $root = if ($File -eq 'epic-planner-state.json') { $script:Target } else { $script:Main }
                $script:Read = @([pscustomobject]@{ Root = $root; Text = '{"route_id":'; RelativePath = "$($script:Folder)/$File" })
                $script:State["$root/$($script:Folder)/$File"] = Get-StateFixture 'Present' '{"route_id":'
            }
            (Get-PlannerStateDecision).Outcome | Should -BeExactly 'Allow'
            Should -Invoke Get-RemovalGateStateRead -Times 0 -Exactly
            Should -Invoke Get-RemovalGateLiveRoot -Times 0 -Exactly
        }
    }
}
