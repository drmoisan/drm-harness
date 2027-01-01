<#
.SYNOPSIS
    Tests of scripts/dev-tools/TaskTrialPlan.psm1 (issue #1337), with in-memory plan text.
#>

Describe 'TaskTrialPlan' {
    BeforeAll {
        Import-Module (Join-Path $PSScriptRoot '../../../scripts/dev-tools/TaskTrialPlan.psm1') -Force
        $script:Feature = '.dev/active/7-demo'
        $script:PlanText = @'
# demo plan

### Phase 0 - Baselines

- [x] [P0-T1] Record the baseline

### Phase 1 - Work

- [ ] [P1-T1] [independent] Create `scripts/a.ps1`
  - Context:
    - Edit: `scripts/a.ps1` | `Get-A`
    - Match: `scripts/shared.psm1` | `Get-Shared`
    - Test: `tests/scripts/a.Tests.ps1` | `Describe 'a'`
  - Behavior: also changes `.claude/hooks/b.ps1` and calls `scripts/shared.psm1`.

```text
- [ ] [P9-T9] fenced task
### Phase 9 - fenced
`scripts/fenced.ps1`
```
- [X] [P1-T2] [independent] [expect-fail] Edit text
- [ ] [P1-T3] [phase-gate] Run the gate

### Phase 2 - Final

- [ ] [P2-T1] Run QA

## Notes

- `scripts/after.ps1`
'@
        # A plan of one task with the given lines below its task line.
        function Get-OneTask([string[]] $Line, [string] $Title = 'Edit it') {
            (ConvertFrom-TaskTrialPlan -Text ("### Phase 1 - Work`n`n- [ ] [P1-T1] $Title`n" + ($Line -join "`n"))).Tasks[0]
        }
        $script:GoodBlock = @('  - Context:', '    - Edit: `scripts/a.ps1` | `Get-A`', '    - Match: `scripts/m.ps1` | `Get-M`', '    - Test: `tests/a.Tests.ps1` | `it`')
    }

    It 'reads tasks and ignores fenced text' {
        $plan = ConvertFrom-TaskTrialPlan -Text $script:PlanText
        @($plan.Tasks.TaskId) -join ',' | Should -BeExactly 'P0-T1,P1-T1,P1-T2,P1-T3,P2-T1'
        @($plan.Tasks.Phase) -join ',' | Should -BeExactly '0,1,1,1,2'
        @($plan.Tasks.Checked) -join ',' | Should -BeExactly 'True,False,True,False,False'
        $plan.Tasks[1].Tags | Should -BeExactly '[independent]'
        @($plan.Tasks[2].Tags) -join ' ' | Should -BeExactly '[independent] [expect-fail]'
        $plan.Tasks[1].PhaseHeading | Should -BeExactly '### Phase 1 - Work'
        $plan.Tasks[1].Text | Should -BeLike '*- `[ `] `[P9-T9`] fenced task*'
        $plan.Tasks[4].Text | Should -BeExactly '- [ ] [P2-T1] Run QA'
        $plan.FinalPhase | Should -Be 2
        (Get-TaskTrialWriteSet -Task $plan.Tasks[1] -FeatureFolder $script:Feature).WriteSet | Should -Not -Contain 'scripts/fenced.ps1'
        $dash = (ConvertFrom-TaskTrialPlan -Text $script:PlanText.Replace('Phase 1 -', "Phase 1 $([char]0x2014)")).Tasks[1]
        $dash.PhaseHeading | Should -BeExactly "### Phase 1 $([char]0x2014) Work"
        $crlf = ConvertFrom-TaskTrialPlan -Text $script:PlanText.Replace("`r`n", "`n").Replace("`n", "`r`n")
        $crlf.Tasks[1].Text | Should -BeExactly $plan.Tasks[1].Text
    }

    It 'does not count a tag that does not directly follow the ID' {
        (Get-OneTask -Title 'Create it [independent]').Tags | Should -BeNullOrEmpty
    }

    It 'rejects a plan without tasks or with a repeated ID' {
        { ConvertFrom-TaskTrialPlan -Text '# nothing' } | Should -Throw '*no task line*'
        { ConvertFrom-TaskTrialPlan -Text "- [ ] [P1-T1] a`n- [ ] [P1-T1] b" } | Should -Throw '*repeats task P1-T1*'
    }

    It 'marks a missing or malformed Context block' {
        (Get-OneTask -Line $script:GoodBlock).Context.State | Should -BeExactly 'ok'
        (Get-OneTask -Line '  - Behavior: none').Context.State | Should -BeExactly 'missing'
        $malformed = [ordered]@{
            'no Edit row'        = @('  - Context:', '    - Test: `tests/a.Tests.ps1` | `it`')
            'no row'             = @('  - Context:')
            'a malformed row'    = $script:GoodBlock + '    - Edit scripts/b.ps1'
            'a blank symbol'     = @('  - Context:', '    - Edit: `scripts/a.ps1` | ` `')
            'a space in a path'  = @('  - Context:', '    - Edit: `scripts/a b.ps1` | `Get-A`')
            'a placeholder path' = @('  - Context:', '    - Edit: `scripts/<name>.ps1` | `Get-A`')
            'a repeated block'   = $script:GoodBlock + $script:GoodBlock
            'seven rows'         = @('  - Context:') + @(1..7 | ForEach-Object { "    - Edit: ``scripts/a$_.ps1`` | ``Get-A``" })
        }
        foreach ($case in $malformed.Keys) { (Get-OneTask -Line $malformed[$case]).Context.State | Should -BeExactly 'malformed' -Because $case }
        (Get-OneTask -Line @('  - Context:', '```', '    - Edit: `scripts/a.ps1` | `Get-A`', '```')).Context.State | Should -BeExactly 'malformed' -Because 'a fenced row is not read'
    }

    It 'builds the write set with bundle copies' {
        $task = (ConvertFrom-TaskTrialPlan -Text $script:PlanText).Tasks[1]
        (Get-TaskTrialWriteSet -Task $task -FeatureFolder $script:Feature).WriteSet -join '|' | Should -BeExactly (@(
                '.claude/hooks/b.ps1', 'extensions/drm-harness/resources/claude-customizations/.claude/hooks/b.ps1', 'scripts/a.ps1', 'tests/scripts/a.Tests.ps1') -join '|')
        $roots = Get-OneTask -Line @('  - Edits `.agents/skills/x/SKILL.md`, `.codex/hooks/x.ps1`, and `.github/workflows/ci.yml:12`.')
        $set = (Get-TaskTrialWriteSet -Task $roots -FeatureFolder $script:Feature).WriteSet
        $set | Should -Contain 'extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/x/SKILL.md'
        $set | Should -Contain 'extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/x.ps1'
        $set | Should -Contain '.github/workflows/ci.yml'
        $set | Should -Contain 'extensions/drm-harness/resources/customizations/.github/workflows/ci.yml'
    }

    It 'separates reads from writes' {
        $block = @('  - Context:', '    - Edit: `scripts/both.ps1` | `Get-A`', '    - Match: `scripts/both.ps1` | `Get-B`', '    - Match: `scripts/read.ps1` | `Get-C`', '    - Test: `tests/t.Tests.ps1` | `it`')
        $set = Get-TaskTrialWriteSet -Task (Get-OneTask -Line ($block + '  - Reads `scripts/read.ps1` again.')) -FeatureFolder $script:Feature
        $set.WriteSet -join '|' | Should -BeExactly 'scripts/both.ps1|tests/t.Tests.ps1'
        $set.ReadSet -join '|' | Should -BeExactly 'scripts/read.ps1'
        $set.CoreSet -join '|' | Should -BeExactly 'scripts/both.ps1' -Because 'a path only in a Test row is not a core write'
    }

    It 'leaves feature-folder paths out of the write set' {
        $block = @('  - Context:', '    - Edit: `<FEATURE>/notes.md` | `text`', '    - Edit: `scripts/a.ps1` | `Get-A`')
        $task = Get-OneTask -Line ($block + "  - Writes ``$script:Feature/evidence/other/a.md``, ``$script:Feature/``, and ``<FEATURE>/evidence/other/b.md``.")
        $task.Context.State | Should -BeExactly 'ok'
        (Get-TaskTrialWriteSet -Task $task -FeatureFolder $script:Feature).WriteSet | Should -BeExactly 'scripts/a.ps1'
        $sibling = Get-OneTask -Line "  - Writes ``$($script:Feature)-two/a.md``."
        (Get-TaskTrialWriteSet -Task $sibling -FeatureFolder $script:Feature).WriteSet | Should -BeExactly "$($script:Feature)-two/a.md"
    }

    It 'includes folders and root-level files named in the text' {
        $task = Get-OneTask -Line @('  - Copies `scripts/tools/` and `poetry.lock`, not `other.lock`, `/abs/`, or `<x>/`.')
        (Get-TaskTrialWriteSet -Task $task -FeatureFolder $script:Feature -RootSurface 'poetry.lock').WriteSet -join '|' | Should -BeExactly 'poetry.lock|scripts/tools/'
    }

    It 'formats a slice with the preamble and the verbatim task' {
        $task = (ConvertFrom-TaskTrialPlan -Text $script:PlanText).Tasks[1]
        $slice = Format-TaskTrialSlice -Kind trial -PlanPath "$script:Feature/plan.md" -Task $task
        $slice | Should -BeLike "*$script:Feature/plan.md*has passed preflight*an execution run, not a preflight run*"
        $slice | Should -BeLike '*Do not edit the master plan or any acceptance criterion.*'
        $slice | Should -BeLike '*Final QA and the acceptance-criteria check-off belong to the master plan*'
        $slice | Should -BeLike '*Phase 0 and the phase gates are not part of this run.*'
        $slice | Should -BeLike '*plan-path*PASS or FAIL*AC Status Summary*unchanged*'
        $slice.EndsWith("`n### Phase 1 - Work`n`n$($task.Text)`n") | Should -BeTrue
        $again = ConvertFrom-TaskTrialPlan -Text $slice
        $again.Tasks.Count | Should -Be 1
        $again.Tasks[0].Text | Should -BeExactly $task.Text
    }

    It 'formats a normal slice across phases with its own preamble' {
        $tasks = (ConvertFrom-TaskTrialPlan -Text $script:PlanText).Tasks
        $slice = Format-TaskTrialSlice -Kind normal -PlanPath 'p.md' -Task @($tasks[0], $tasks[1], $tasks[3], $tasks[4])
        $slice | Should -BeLike '*including Phase 0 and phase-gate tasks*'
        $slice | Should -BeLike '*A phase gate covers all tasks of its phase in the master plan*including a concurrent one, is closed before the run ends.*'
        $slice | Should -Not -BeLike '*are not part of this run. The task*'
        @([regex]::Matches($slice, '(?m)^### Phase [012] .*$').Value) -join '|' | Should -BeExactly '### Phase 0 - Baselines|### Phase 1 - Work|### Phase 2 - Final'
        foreach ($i in 0, 1, 3, 4) { $slice.Contains($tasks[$i].Text) | Should -BeTrue }
    }

    It 'names the master plan rules in both preambles' {
        $task = (ConvertFrom-TaskTrialPlan -Text $script:PlanText).Tasks[1]
        foreach ($kind in 'trial', 'normal') {
            Format-TaskTrialSlice -Kind $kind -PlanPath 'p.md' -Task $task | Should -BeLike '*read the master plan for its rules for every task, its definitions, and the inventory rows of the listed tasks*'
        }
    }

    It 'returns the next steps for each result' {
        $pair = @(
            [pscustomobject]@{ task_id = 'P1-T1'; branch = 'feature/x-7-trial-P1-T1'; slice_path = '/w/s1.md'; model = 'haiku' }
            [pscustomobject]@{ task_id = 'P1-T2'; branch = 'feature/x-7-trial-P1-T2'; slice_path = '/w/s2.md'; model = $null })
        $single = [pscustomobject]@{ task_id = 'P1-T1'; branch = $null; slice_path = '/w/s1.md'; model = 'haiku' }
        $steps = @{
            parallel = Get-TaskTrialNextStep -Result parallel -Item '/w' -PlanPath 'p.md' -Task $pair
            both     = Get-TaskTrialNextStep -Result parallel -Item '/w' -PlanPath 'p.md' -Task $pair -RoutineEnabled
            routine  = Get-TaskTrialNextStep -Result routine -Item '/w' -PlanPath 'p.md' -Task $single
            grouped  = Get-TaskTrialNextStep -Result routine -Item '/w' -PlanPath 'p.md' -Task $pair[0]
            refused  = Get-TaskTrialNextStep -Result refused -Task $pair
            slice    = Get-TaskTrialNextStep -Result slice -Item '/w' -PlanPath 'p.md' -Task $single
            unusable = Get-TaskTrialNextStep -Result unusable -Item '/w'
            settled  = Get-TaskTrialNextStep -Result settled -Item '/w' -Merged 'P1-T0' -Merge $pair[0] -MergeInProgress -Fallback ([pscustomobject]@{ task_id = 'P1-T2'; code = 'TRIAL_EXECUTOR_FAILED'; branch = 'b2' })
        }
        # Trial A: steps 2 to 6 of the sequence, with the record committed before any worktree exists.
        $steps.parallel.Count | Should -Be 7
        $steps.parallel[0] | Should -BeLike '*git -C /w rev-parse HEAD*feature/x-7-trial-P1-T1 and feature/x-7-trial-P1-T2*commit it before anything is created*'
        $steps.parallel[1] | Should -BeLike '*task_trials.trial_branches*S5_atomic_execution:P1-T1 and S5_atomic_execution:P1-T2*'
        $steps.parallel[2] | Should -BeLike '*git -C /w worktree add -b feature/x-7-trial-P1-T1 /w-trial-P1-T1 <base>'
        $steps.parallel[3] | Should -BeLike '*git -C /w worktree add -b feature/x-7-trial-P1-T2 /w-trial-P1-T2 <base>'
        $steps.parallel[4] | Should -BeLike '*delegate neither task*TRIAL_EXECUTOR_FAILED*'
        $steps.parallel[5] | Should -BeLike '*at the same time*/w/s1.md and /w/s2.md*'
        $steps.parallel[6] | Should -BeLike 'Wait for both executors.*run Settle*'
        $steps.both[2] | Should -BeLike '*P1-T1, P1-T2*run Check with -Trial routine*'
        $steps.routine -join ' ' | Should -BeLike '*routine group for P1-T1*S5_atomic_execution:P1-T1*/w/s1.md*model haiku in /w.*mark P1-T1 as `[x`] in p.md*Set ended_at*'
        $steps.routine -join ' ' | Should -BeLike '*After a failed run, the normal atomic-executor finishes the task*TRIAL_EXECUTOR_FAILED*'
        # A task in both trials: Settle and the merge decide the check-off and any fallback.
        $steps.grouped.Count | Should -Be 5
        $steps.grouped[0] | Should -BeLike '*routine group for P1-T1*ended_at null*commit*'
        $steps.grouped[1] | Should -BeLike '*model_routing_receipts*S5_atomic_execution:P1-T1*model haiku*'
        $steps.grouped[2] | Should -BeLike '*/w/s1.md*with model haiku in the trial worktree of branch feature/x-7-trial-P1-T1*one Trial A delegation*not a second delegation*with trial both*'
        $steps.grouped[3] | Should -BeLike 'After the executor has finished*outcome*ended_at*routine group*fallback_code null*'
        $steps.grouped[4] | Should -BeLike '*Settle and the merge decide*check-off*fallback*Mark nothing in p.md before them*'
        $steps.grouped -join ' ' | Should -Not -Match '\[x\]|normal atomic-executor|finishes the task|TRIAL_EXECUTOR_FAILED'
        $steps.refused -join ' ' | Should -BeLike 'Treat the tasks P1-T1, P1-T2 as normal tasks.*'
        $steps.slice -join ' ' | Should -BeLike 'Delegate /w/s1.md*in /w.*mark P1-T1 as `[x`] in p.md and commit it*'
        $steps.unusable -join ' ' | Should -BeLike 'Merge nothing.*MERGE_HEAD*trial_branches to `[`]*'
        $steps.settled[0] | Should -BeExactly 'Before any other work, end the merge in progress: git -C /w merge --abort'
        $steps.settled[1] | Should -BeExactly 'Merge P1-T1: git -C /w merge --no-ff --no-edit feature/x-7-trial-P1-T1'
        $steps.settled[2] | Should -BeLike '*only when git -C /w rev-parse -q --verify MERGE_HEAD succeeds*Merge no further branch*TRIAL_MERGE_CONFLICT*'
        $steps.settled[3] | Should -BeLike '*P1-T0, P1-T1*'
        $steps.settled[4] | Should -BeExactly 'P1-T2 falls back with TRIAL_EXECUTOR_FAILED. Its commits stay on branch b2.'
        $steps.settled[5] | Should -BeLike 'Complete the group*ended_at*Commit the record and the master plan.'
        $steps.settled[6] | Should -BeLike '*trial_branches to `[`]*'
        $quiet = (Get-TaskTrialNextStep -Result settled -Item '/w' -Fallback ([pscustomobject]@{ task_id = 'P1-T2'; code = 'TRIAL_INTERRUPTED'; branch = 'b2' })) -join ' '
        $quiet | Should -Not -BeLike '*merge*abort*'
        foreach ($key in $steps.Keys) { $steps[$key] -join ' ' | Should -Not -Match 'git[^.]*(reset|rebase|--force|push|branch -[dD])' -Because $key }
    }
}
