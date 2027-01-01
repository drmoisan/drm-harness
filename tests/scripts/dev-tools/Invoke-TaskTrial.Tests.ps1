<#
.SYNOPSIS
    Tests of scripts/dev-tools/Invoke-TaskTrial.ps1 (issue #1337). Files are in-memory entries of an
    injected reader, and git is an injected process runner.
#>

Describe 'Invoke-TaskTrial' {
    BeforeAll {
        $script:Repo = Join-Path $PSScriptRoot '../../..'
        $script:Entry = Join-Path $script:Repo 'scripts/dev-tools/Invoke-TaskTrial.ps1'
        . $script:Entry
        $script:Plan = '/w/.dev/active/7-x/plan.md'
        $script:Checkpoint = '/w/artifacts/orchestration/orchestrator-state.json'
        $script:Record = '/w/.dev/active/7-x/evidence/other/task-trial.2027-01-01T10-00.json'
        $script:Folder = '/w/artifacts/orchestration/task-trials'
        $script:PlanText = @'
### Phase 0 - Base

- [x] [P0-T1] Record the baseline

### Phase 1 - Work

- [ ] [P1-T1] [independent] Create it
  - Context:
    - Edit: `scripts/a.ps1` | `Get-A`
    - Test: `tests/a.Tests.ps1` | `it`
- [ ] [P1-T2] [independent] Create it
  - Context:
    - Edit: `docs/b.md` | `## B`
    - Test: `tests/b.Tests.ps1` | `it`
- [ ] [P1-T3] [phase-gate] Run the gate

### Phase 2 - Final

- [ ] [P2-T1] QA
'@
        function Get-CheckpointText([hashtable] $Trials = @{ parallel_tasks = $true }) {
            ConvertTo-Json -Depth 9 ([ordered]@{
                    route_id = 'large'; path_selected = 'large'; next_step = 'S5_atomic_execution'; 'plan-path' = '.dev/active/7-x/plan.md'; branch = 'feature/x-7'; task_trials = $Trials
                    model_routing_receipts = @([ordered]@{ agent = 'atomic-executor'; phase = 'S5_atomic_execution'; model = 'opus'; fable_policy = 'available'; complexity_band = 'C3' })
                })
        }
        function Get-FileMap([hashtable] $Change = @{}) {
            $map = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)
            $map[$script:Checkpoint] = Get-CheckpointText
            $map[$script:Plan] = $script:PlanText
            foreach ($name in 'harness-parity-matrix', 'blast-radius', 'orchestration-routing') { $map["/w/config/$name.json"] = Get-Content -Raw -LiteralPath (Join-Path $script:Repo "config/$name.json") }
            foreach ($key in $Change.Keys) { $map[$key] = $Change[$key] }
            return $map
        }
        # Runs the entry with in-memory files and a scripted git; Written and Call record the effects.
        function Invoke-Trial([hashtable] $Argument, [object] $File = (Get-FileMap), [scriptblock] $Git = { throw 'git must not run' }) {
            $script:Written = [ordered]@{}
            $script:Call = [System.Collections.Generic.List[string]]::new()
            $script:File = $File
            $script:Git = $Git
            $result = Invoke-TaskTrialEntry -Argument $Argument -ReadText { param($Path) if ($null -eq $script:File[$Path]) { throw "missing $Path" }; $script:File[$Path] } -ListFile { $script:File.Keys } -WriteText { param($Path, $Text) $script:Written[$Path] = $Text } -RunProcess {
                param([string[]] $Word)
                $line = $Word -join ' '
                $script:Call.Add($line)
                & $script:Git $line
            }
            $json = if ($result.Output -and $Argument.Action -ne 'Report') { ConvertFrom-Json $result.Output } else { $null }
            [pscustomobject]@{ ExitCode = $result.ExitCode; Output = $result.Output; Message = $result.Message; Json = $json }
        }
        function Get-PlanArgument([string] $Action, [string[]] $TaskId, [string] $Trial) {
            $arguments = @{ Action = $Action; PlanPath = $script:Plan; CheckpointPath = $script:Checkpoint; TaskId = $TaskId }
            if ($Trial) { $arguments.Trial = $Trial }
            return $arguments
        }
        $script:Base = 'a' * 40
        function Get-RecordText([object] $EndedAt = $null) {
            $tasks = foreach ($id in 'P1-T1', 'P1-T2') { [ordered]@{ task_id = $id; branch = "b-$id"; head = $null; write_set = @("scripts/$id.ps1"); setup_seconds = 1; outcome = 'succeeded'; merged = $null; fallback_code = $null } }
            ConvertTo-Json -Depth 9 ([ordered]@{
                    schema_version = 1; 'issue-num' = '7'; trials = @{ parallel_tasks = $true }; refusals = @(); delegations = @(); suite_runs = @()
                    groups = @([ordered]@{ trial = 'parallel'; base = $script:Base; started_at = '2027-01-01T10:00:00Z'; ended_at = $EndedAt; tasks = @($tasks) })
                })
        }
        $script:Listing = "worktree /w`nHEAD 1`nbranch refs/heads/feature/x-7`n`nworktree /w-trial-P1-T1`nHEAD 2`nbranch refs/heads/b-P1-T1`n`nworktree /w-trial-P1-T2`nHEAD 3`nbranch refs/heads/b-P1-T2`n"
        # The git answers of two branches that can be merged; Change holds answers by command pattern.
        function Get-Git([System.Collections.Specialized.OrderedDictionary] $Change = ([ordered]@{})) {
            $default = [ordered]@{
                '* worktree list --porcelain'              = @(0, $script:Listing)
                '* rev-parse -q --verify MERGE_HEAD'       = @(1, '')
                '* rev-parse -q --verify refs/heads/*'     = @(0, 'abc')
                '* rev-list --count *'                     = @(0, '2')
                '* merge-base --is-ancestor *'             = @(1, '')
                '* status --porcelain'                     = @(0, '')
                '* diff --name-only --no-renames *b-P1-T1' = @(0, 'scripts/P1-T1.ps1')
                '* diff --name-only --no-renames *b-P1-T2' = @(0, "scripts/P1-T2.ps1`n.dev/active/7-x/evidence/other/c.md")
            }
            # The first matching pattern answers, so the changes come before the defaults.
            $answers = [ordered]@{}
            foreach ($source in $Change, $default) { foreach ($key in $source.Keys) { if (-not $answers.Contains($key)) { $answers[$key] = $source[$key] } } }
            return {
                param([string] $Line)
                foreach ($pattern in $answers.Keys) { if ($Line -clike $pattern) { return [pscustomobject]@{ ExitCode = $answers[$pattern][0]; Output = $answers[$pattern][1] } } }
                throw "unexpected git call: $Line"
            }.GetNewClosure()
        }
        function Invoke-Settle([scriptblock] $Git = (Get-Git), [object] $Text = (Get-RecordText), [switch] $Resume, [string] $Path = $script:Record) {
            $arguments = @{ Action = 'Settle'; RecordPath = $Path }
            if ($Resume) { $arguments.Resume = $true }
            Invoke-Trial $arguments -File (Get-FileMap @{ $Path = $Text }) -Git $Git
        }
        $script:ReadOnly = '^-C \S+ (worktree list --porcelain|rev-parse -q --verify (MERGE_HEAD|refs/heads/\S+)|rev-list --count \S+|merge-base --is-ancestor \S+ HEAD|status --porcelain|diff --name-only --no-renames \S+)$'
    }

    It 'loads the real modules together' {
        $calls = @{
            TaskTrialPlan   = 'Get-PathFromLine', 'Get-InlineCodeToken', 'Get-OrdinalSortedEntry', 'Test-PlaceholderMarker', 'ConvertTo-NormalizedLine', 'Get-HarnessBundlePath'
            TaskTrial       = 'Get-OverlappingPathPair', 'Resolve-BlastRadiusSharedSurface', 'Get-ConfigStringList', 'Get-ConfigRootSurface', 'Get-ComplexityFloor', 'Resolve-DelegationModel', 'Get-HarnessBundlePath', 'Get-TaskTrialWriteSet', 'Get-TaskTrialBranchName', 'ConvertTo-TaskTrialPath'
            TaskTrialRecord = 'Test-GlobMatch'
        }
        foreach ($module in $calls.Keys) {
            $loaded = Get-Module -Name $module
            $loaded | Should -Not -BeNullOrEmpty -Because $module
            foreach ($command in $calls[$module]) {
                & $loaded { param($Name) [bool](Get-Command -Name $Name -ErrorAction SilentlyContinue) } $command | Should -BeTrue -Because "$module calls $command"
            }
        }
        foreach ($command in 'ConvertFrom-TaskTrialPlan', 'Get-TaskTrialParallelDecision', 'Get-TaskTrialRoutineDecision', 'Get-TaskTrialSettlement', 'Get-StageTimingSummary', 'Get-ReviewFindingSet') {
            Get-Command -Name $command | Should -Not -BeNullOrEmpty
        }
    }

    It 'exits 3 and writes nothing when refused' {
        $checkpoints = [ordered]@{
            'an absent key'    = (Get-CheckpointText) -replace '"task_trials"', '"other"'
            'JSON false'       = Get-CheckpointText @{ parallel_tasks = $false; routine_model = $false }
            'null'             = Get-CheckpointText @{ parallel_tasks = $null; routine_model = $null }
            'a string'         = Get-CheckpointText @{ parallel_tasks = 'true'; routine_model = 'true' }
            'a number'         = Get-CheckpointText @{ parallel_tasks = 1; routine_model = 1 }
            'a malformed root' = (Get-CheckpointText) -replace '"task_trials":\s*\{[^}]*\}', '"task_trials": "on"'
        }
        foreach ($case in $checkpoints.Keys) {
            $file = Get-FileMap @{ $script:Checkpoint = $checkpoints[$case] }
            $code = if ($case -in 'an absent key', 'JSON false') { 'TRIAL_OFF' } else { 'TRIAL_FLAG_INVALID' }
            foreach ($arguments in @((Get-PlanArgument 'Check' @('P1-T1', 'P1-T2') -Trial 'parallel'), (Get-PlanArgument 'Check' 'P1-T2' -Trial 'routine'), (Get-PlanArgument 'Slice' 'P1-T1'))) {
                $result = Invoke-Trial $arguments -File $file
                $result.ExitCode | Should -Be 3 -Because $case
                $result.Json.allowed | Should -BeFalse
                $result.Json.code | Should -BeExactly $code -Because $case
                $script:Written.Count | Should -Be 0
            }
        }
        $epic = Get-FileMap @{ $script:Checkpoint = (Get-CheckpointText) -replace '"route_id": "large"', '"route_id": "epic"' }
        $result = Invoke-Trial (Get-PlanArgument 'Check' @('P1-T1', 'P1-T2') -Trial 'parallel') -File $epic
        $result.ExitCode | Should -Be 3
        $result.Json.code | Should -BeExactly 'TRIAL_RUN_NOT_SUPPORTED'
        $result = Invoke-Trial (Get-PlanArgument 'Check' @('P1-T2', 'P1-T3') -Trial 'parallel')
        $result.Json.code | Should -BeExactly 'TRIAL_TASK_NOT_ELIGIBLE'
        $result.Json.next[0] | Should -BeLike 'Treat the tasks P1-T2, P1-T3 as normal tasks.*'
        $script:Written.Count | Should -Be 0
    }

    It 'writes slices and returns the accepted result' {
        $result = Invoke-Trial (Get-PlanArgument 'Check' 'P1-T1,P1-T2' -Trial 'parallel')
        $result.ExitCode | Should -Be 0 -Because $result.Output
        $result.Json.allowed | Should -BeTrue
        $result.Json.code | Should -BeNullOrEmpty
        @($script:Written.Keys) -join '|' | Should -BeExactly "$script:Folder/slice.P1-T1.md|$script:Folder/slice.P1-T2.md"
        $script:Written["$script:Folder/slice.P1-T1.md"] | Should -BeLike '*.dev/active/7-x/plan.md*### Phase 1 - Work*`[P1-T1`]*'
        $script:Written["$script:Folder/slice.P1-T1.md"] | Should -Not -BeLike '*P1-T2*'
        $task = $result.Json.tasks[0]
        @($task.PSObject.Properties.Name) -join ',' | Should -BeExactly 'task_id,branch,write_set,slice_path,model,band'
        $task.branch | Should -BeExactly 'feature/x-7-trial-P1-T1'
        $task.write_set -join '|' | Should -BeExactly 'scripts/a.ps1|tests/a.Tests.ps1'
        $task.slice_path | Should -BeExactly "$script:Folder/slice.P1-T1.md"
        $task.model | Should -BeExactly 'opus'
        $task.band | Should -BeExactly 'C3'
        $result.Json.next -join ' ' | Should -BeLike '*git -C /w worktree add -b feature/x-7-trial-P1-T2 /w-trial-P1-T2*'

        $signals = @{}
        foreach ($signal in (ConvertFrom-Json (Get-FileMap)['/w/config/orchestration-routing.json']).model_policy.complexity.signals) { $signals[$signal.name] = $false }
        $both = @{ parallel_tasks = $true; routine_model = $true; trial_branches = @('feature/x-7-trial-P1-T1', 'feature/x-7-trial-P1-T2'); task_signals = @{ 'P1-T2' = $signals } }
        $result = Invoke-Trial (Get-PlanArgument 'Check' 'P1-T2' -Trial 'routine') -File (Get-FileMap @{ $script:Checkpoint = Get-CheckpointText $both })
        $result.ExitCode | Should -Be 0 -Because $result.Output
        $result.Json.tasks[0].model | Should -BeExactly 'haiku'
        $result.Json.tasks[0].band | Should -BeExactly 'C1'
        $result.Json.next -join ' ' | Should -BeLike '*with model haiku in the trial worktree of branch feature/x-7-trial-P1-T2*'
        @($script:Written.Keys) | Should -BeExactly "$script:Folder/slice.P1-T2.md"
    }

    It 'writes a normal slice or exits 3 without writing' {
        $result = Invoke-Trial (Get-PlanArgument 'Slice' 'P1-T1,P1-T2,P1-T3')
        $result.ExitCode | Should -Be 0 -Because $result.Output
        $path = "$script:Folder/slice.P1-T1.P1-T3.md"
        @($script:Written.Keys) | Should -BeExactly $path
        $script:Written[$path] | Should -BeLike '*(normal): P1-T1, P1-T2, P1-T3*`[P1-T1`]*`[P1-T2`]*`[P1-T3`]*'
        $result.Json.slice_path | Should -BeExactly $path
        $result.Json.task_ids -join ',' | Should -BeExactly 'P1-T1,P1-T2,P1-T3'
        $result.Json.next[0] | Should -BeLike "Delegate $path*"
        $result = Invoke-Trial (Get-PlanArgument 'Slice' 'P1-T1,P1-T3')
        $result.ExitCode | Should -Be 3
        $result.Json.code | Should -BeExactly 'TRIAL_TASK_NOT_ELIGIBLE'
        $result.Json.slice_path | Should -BeNullOrEmpty
        $script:Written.Count | Should -Be 0
    }

    It 'refuses unreadable input with TRIAL_INPUT_INVALID' {
        $routine = @{ $script:Checkpoint = Get-CheckpointText @{ parallel_tasks = $true; routine_model = $true } }
        foreach ($path in $script:Checkpoint, $script:Plan, '/w/config/harness-parity-matrix.json', '/w/config/blast-radius.json', '/w/config/orchestration-routing.json') {
            foreach ($text in $null, '[1]', '{') {
                $change = $routine.Clone()
                $change[$path] = $text
                $result = Invoke-Trial (Get-PlanArgument 'Check' 'P1-T1' -Trial 'routine') -File (Get-FileMap $change)
                $result.ExitCode | Should -Be 3 -Because "$path is '$text'"
                $result.Json.code | Should -BeExactly 'TRIAL_INPUT_INVALID' -Because "$path is '$text'"
                $script:Written.Count | Should -Be 0
            }
        }
        (Invoke-Trial (Get-PlanArgument 'Slice' 'P1-T1') -File (Get-FileMap @{ $script:Plan = '# no task' })).Json.code | Should -BeExactly 'TRIAL_INPUT_INVALID'
    }

    It 'settles with read-only git calls' {
        $result = Invoke-Settle
        $result.ExitCode | Should -Be 0 -Because $result.Message
        @($result.Json.merge) -join ',' | Should -BeExactly 'b-P1-T1,b-P1-T2'
        $result.Json.fallback | Should -BeNullOrEmpty
        $result.Json.merge_in_progress | Should -BeFalse
        $script:Call | Should -Contain '-C /w-trial-P1-T1 status --porcelain' -Because 'the status is read in the trial worktree'
        foreach ($line in $script:Call) {
            $line | Should -Match $script:ReadOnly
            if ($line -notlike '*status*' -and $line -notlike '*worktree list*') { $line | Should -BeLike '-C /w *' }
        }
        $result = Invoke-Settle -Git (Get-Git ([ordered]@{ '-C /w-trial-P1-T2 status *' = @(0, '?? x') }))
        $result.ExitCode | Should -Be 0
        $result.Json.merge | Should -BeExactly 'b-P1-T1'
        $result.Json.fallback[0].task_id | Should -BeExactly 'P1-T2'
        $result.Json.fallback[0].code | Should -BeExactly 'TRIAL_EXECUTOR_FAILED'
        @($result.Json.fallback[0].PSObject.Properties.Name) -join ',' | Should -BeExactly 'task_id,code,detail'
        $result.Json.next -join ' ' | Should -BeLike '*git -C /w merge --no-ff --no-edit b-P1-T1*P1-T2 falls back with TRIAL_EXECUTOR_FAILED*'

        $result = Invoke-Settle -Resume -Git (Get-Git ([ordered]@{ '* merge-base --is-ancestor b-P1-T1 HEAD' = @(0, '') }))
        $result.ExitCode | Should -Be 0
        $result.Json.merged | Should -BeExactly 'P1-T1'
        $result.Json.merge | Should -BeNullOrEmpty
        $result.Json.fallback[0].code | Should -BeExactly 'TRIAL_INTERRUPTED'
        foreach ($line in $script:Call) { $line | Should -Match $script:ReadOnly }
        $script:Written.Count | Should -Be 0
    }

    It 'lists changed paths without rename detection' {
        $result = Invoke-Settle -Git (Get-Git ([ordered]@{ '* diff --name-only --no-renames *b-P1-T1' = @(0, "scripts/P1-T1.ps1`nscripts/old-name.ps1") }))
        $script:Call | Should -Contain "-C /w diff --name-only --no-renames $($script:Base)..b-P1-T1"
        $result.Json.fallback[0].code | Should -BeExactly 'TRIAL_UNDECLARED_WRITE'
        $result.Json.fallback[0].detail | Should -BeLike '*scripts/old-name.ps1*'
    }

    It 'looks up a missing branch quietly and stops there' {
        $result = Invoke-Settle -Git (Get-Git ([ordered]@{ '* rev-parse -q --verify refs/heads/b-P1-T1' = @(1, '') }))
        $result.ExitCode | Should -Be 0
        $result.Json.fallback[0].task_id | Should -BeExactly 'P1-T1'
        @($script:Call | Where-Object { $_ -like '*b-P1-T1*' -or $_ -like '*w-trial-P1-T1*' }) | Should -BeExactly '-C /w rev-parse -q --verify refs/heads/b-P1-T1'
        $script:Call | Should -Contain '-C /w rev-parse -q --verify MERGE_HEAD'
    }

    It 'reports a merge in progress and a missing branch on resume' {
        $absent = [ordered]@{ '* rev-parse -q --verify refs/heads/*' = @(1, ''); '* worktree list *' = @(0, "worktree /w`nbranch refs/heads/feature/x-7`n") }
        $result = Invoke-Settle -Resume -Git (Get-Git $absent)
        $result.ExitCode | Should -Be 0
        $result.Json.merge_in_progress | Should -BeFalse
        @($result.Json.fallback.code) -join ',' | Should -BeExactly 'TRIAL_INTERRUPTED,TRIAL_INTERRUPTED'
        $result.Json.next -join ' ' | Should -Not -BeLike '*merge --abort*'
        $absent['* rev-parse -q --verify MERGE_HEAD'] = @(0, 'abc')
        $result = Invoke-Settle -Resume -Git (Get-Git $absent)
        $result.ExitCode | Should -Be 0
        $result.Json.merge_in_progress | Should -BeTrue
        $result.Json.next[0] | Should -BeExactly 'Before any other work, end the merge in progress: git -C /w merge --abort'
    }

    It 'treats a prunable trial worktree as unusable' {
        $listing = $script:Listing.TrimEnd() + "`nprunable gitdir file points to non-existent location`n"
        $result = Invoke-Settle -Git (Get-Git ([ordered]@{ '* worktree list *' = @(0, $listing) }))
        $result.Json.fallback[0].task_id | Should -BeExactly 'P1-T2'
        $result.Json.fallback[0].detail | Should -BeLike '*no usable worktree*'
    }

    It 'exits 1 when a process fails' {
        foreach ($pattern in '* worktree list *', '* rev-parse -q --verify MERGE_HEAD', '* rev-parse -q --verify refs/heads/*', '* rev-list *', '* merge-base *', '* status *', '* diff *') {
            $result = Invoke-Settle -Git (Get-Git ([ordered]@{ $pattern = @(128, 'fatal: broken') }))
            $result.ExitCode | Should -Be 1 -Because $pattern
            $result.Message | Should -BeLike '*exited with 128: fatal: broken*'
            $result.Output | Should -BeNullOrEmpty
        }
    }

    It 'exits 3 when the record cannot be used' {
        foreach ($text in $null, 'not json', '{}', (Get-RecordText '2027-01-01T11:00:00Z')) {
            $result = Invoke-Settle -Text $text
            $result.ExitCode | Should -Be 3
            $result.Json.code | Should -BeExactly 'TRIAL_INPUT_INVALID'
            $result.Json.next[0] | Should -BeLike 'Merge nothing.*'
            $script:Call.Count | Should -Be 0
        }
        foreach ($path in '/elsewhere/.dev/active/7-x/evidence/other/task-trial.1.json', '/w/task-trial.1.json') {
            $result = Invoke-Settle -Path $path
            $result.ExitCode | Should -Be 3 -Because $path
            $result.Json.code | Should -BeExactly 'TRIAL_INPUT_INVALID'
        }
    }

    It 'reports to standard output and exits 1 on unreadable input' {
        $older = $script:Record.Replace('T10-00', 'T09-00')
        $file = Get-FileMap @{
            $older                                                      = 'not json'
            $script:Record                                              = Get-RecordText
            '/w/.dev/active/7-x/evidence/other/stage-timing.1.json'     = '{"issue-num":"7","stage_timing":[{"stage":"S5_atomic_execution","attempt":1,"started_at":"2027-01-01T10:00:00Z","ended_at":"2027-01-01T10:01:00Z"}]}'
            '/w/.dev/active/7-x/remediation-inputs.2027-01-01T10-00.md' = "## F1 (Blocking) Pyright error`n`ntext"
        }
        $result = Invoke-Trial @{ Action = 'Report'; FeatureFolder = '\w\.dev\active\7-x' } -File $file
        $result.ExitCode | Should -Be 0 -Because $result.Message
        $result.Output | Should -BeLike '# Task trial report: issue #7*| S5, from the stage timing evidence | 60 |*Blocking review findings of the run: 1*## 6. Limits*'
        $script:Written.Count | Should -Be 0
        $script:Call.Count | Should -Be 0
        foreach ($change in @{ $script:Record = 'not json' }, @{}) {
            $result = Invoke-Trial @{ Action = 'Report'; FeatureFolder = '/w/.dev/active/7-x' } -File (Get-FileMap $change)
            $result.ExitCode | Should -Be 1
            $result.Output | Should -BeNullOrEmpty
            $result.Message | Should -Not -BeNullOrEmpty
        }
    }

    It 'exits 2 for invalid arguments' {
        $check = { Get-PlanArgument 'Check' @('P1-T1', 'P1-T2') -Trial 'parallel' }
        $cases = [ordered]@{
            'no action'             = @{}
            'an unknown action'     = @{ Action = 'Merge' }
            'a case-variant action' = @{ Action = 'check' }
            'no trial'              = Get-PlanArgument 'Check' 'P1-T1'
            'an unknown trial'      = (& $check) + @{}
            'a relative plan'       = (& $check) + @{}
            'a relative checkpoint' = (& $check) + @{}
            'another checkpoint'    = (& $check) + @{}
            'no task'               = (& $check) + @{}
            'a malformed task'      = (& $check) + @{}
            'a foreign argument'    = (& $check) + @{ RecordPath = $script:Record }
            'an unknown argument'   = (& $check) + @{ Rest = @('-Nope') }
            'a slice with a trial'  = Get-PlanArgument 'Slice' 'P1-T1' -Trial 'parallel'
            'a slice without tasks' = @{ Action = 'Slice'; PlanPath = $script:Plan; CheckpointPath = $script:Checkpoint }
            'no record'             = @{ Action = 'Settle' }
            'a relative record'     = @{ Action = 'Settle'; RecordPath = 'task-trial.1.json' }
            'no feature folder'     = @{ Action = 'Report' }
            'a relative folder'     = @{ Action = 'Report'; FeatureFolder = '.dev/active/7-x' }
        }
        $cases['an unknown trial'].Trial = 'both'
        $cases['a relative plan'].PlanPath = 'plan.md'
        $cases['a relative checkpoint'].CheckpointPath = 'artifacts/orchestration/orchestrator-state.json'
        $cases['another checkpoint'].CheckpointPath = '/w/other.json'
        $cases['no task'].TaskId = @('')
        $cases['a malformed task'].TaskId = @('P1-T1', 'T2')
        foreach ($case in $cases.Keys) {
            $result = Invoke-Trial $cases[$case]
            $result.ExitCode | Should -Be 2 -Because $case
            $result.Output | Should -BeNullOrEmpty
            $result.Message | Should -Not -BeNullOrEmpty
        }
    }

    Context 'the script itself' {
        It 'exits with the code of the entry and uses the default seams' {
            $message = @(& $script:Entry -Action Nope 2>&1)
            $LASTEXITCODE | Should -Be 2
            "$message" | Should -BeLike '*Action must be*'
            Mock Get-Content { '{"task_trials":{"parallel_tasks":false}}' } -ParameterFilter { $LiteralPath -like '/w/*' }
            $output = @(& $script:Entry -Action Check -Trial parallel -PlanPath $script:Plan -CheckpointPath $script:Checkpoint -TaskId 'P1-T1,P1-T2')
            $LASTEXITCODE | Should -Be 3
            (ConvertFrom-Json ($output -join "`n")).code | Should -BeExactly 'TRIAL_OFF'
        }

        It 'writes a slice and runs git through the default seams' {
            $script:File = Get-FileMap @{ $script:Record = Get-RecordText }
            Mock Get-Content { $script:File[$LiteralPath] } -ParameterFilter { $LiteralPath -like '/w/*' }
            Mock New-Item { }
            Mock Set-Content { }
            (Invoke-TaskTrialEntry -Argument (Get-PlanArgument 'Slice' 'P1-T1')).ExitCode | Should -Be 0
            Should -Invoke New-Item -Times 1 -Exactly -ParameterFilter { ($Path -replace '\\', '/') -ceq $script:Folder -and $Force }
            Should -Invoke Set-Content -Times 1 -Exactly -ParameterFilter { $LiteralPath -ceq "$script:Folder/slice.P1-T1.P1-T1.md" -and $NoNewline }

            Mock git { $global:LASTEXITCODE = 128; 'fatal: not a repository' }
            $result = Invoke-TaskTrialEntry -Argument @{ Action = 'Settle'; RecordPath = $script:Record }
            $result.ExitCode | Should -Be 1
            $result.Message | Should -BeLike '*fatal: not a repository*'
            Should -Invoke git -Times 1 -Exactly

            Mock Get-ChildItem { [pscustomobject]@{ FullName = $script:Record } }
            (Invoke-TaskTrialEntry -Argument @{ Action = 'Report'; FeatureFolder = '/w/.dev/active/7-x' }).ExitCode | Should -Be 0
        }
    }
}
