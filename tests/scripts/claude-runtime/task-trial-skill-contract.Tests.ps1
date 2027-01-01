<#
.SYNOPSIS
    Contract of the section "Task Trials (issue #1337)" of the orchestrate skill. The tests read the
    committed skill text and its bundle copy.
#>

Describe 'Task trial skill contract' {
    BeforeAll {
        $script:Root = Join-Path $PSScriptRoot '../../..'
        $script:Relative = '.claude/skills/orchestrate/SKILL.md'
        $script:Skill = [System.IO.File]::ReadAllText((Join-Path $script:Root $script:Relative)).Replace("`r`n", "`n")
        $start = $script:Skill.IndexOf("## Task Trials (issue #1337)`n", [System.StringComparison]::Ordinal)
        $script:Section = if ($start -lt 0) { '' } else { $script:Skill.Substring($start, $script:Skill.IndexOf("`n## ", $start, [System.StringComparison]::Ordinal) - $start) }
        # Asserts that the section states each fragment, in this order.
        function Assert-Stated([string[]] $Fragment) {
            $position = 0
            foreach ($text in $Fragment) {
                $found = $script:Section.IndexOf($text, $position, [System.StringComparison]::Ordinal)
                $found | Should -BeGreaterOrEqual 0 -Because "the section must state, in order: $text"
                $position = $found + $text.Length
            }
        }
    }

    It 'limits the section to runs with the key' {
        Assert-Stated 'standalone large run', 'off by default', '`Parallel task trial: true.`', '`task_trials.parallel_tasks`', '`Routine model trial: true.`', '`task_trials.routine_model`', 'JSON `true`'
        Assert-Stated 'only when the checkpoint holds the key `task_trials`', 'call no trial command', 'Never add the key on resume', 'never add it in an epic child or a parallel item'
        Assert-Stated 'A missing command means that the trials are off'
    }

    It 'states the order of normal tasks and trials' {
        Assert-Stated 'Before each trial, run `Slice` for every unchecked task before the candidate', 'After each successful run of a normal slice, or of a Trial B task outside a Trial A group', 'this orchestrator marks the tasks `[x]` in the master plan and commits', 'A Trial A task is marked only after its merge', 'An executor never edits the master plan', 'every earlier phase gate is closed and `Invoke-PhaseGate.ps1 check` exits 0', 'After the last trial, delegate the master plan'
        Assert-Stated '**Trial B (one task):**', 'When the run of a task outside a Trial A group fails, the normal executor finishes the task', 'A task in a group', '`Settle` and the merge decide'
        $script:Section | Should -Not -Match 'After each successful run, this orchestrator|When that run fails' -Because 'an unlimited rule would mark a Trial A task before its merge'
    }

    It 'states the merge failure fallback' {
        Assert-Stated 'On any non-zero merge exit', 'run `git -C <item> merge --abort` only when `git -C <item> rev-parse -q --verify MERGE_HEAD` succeeds', 'merge no further branch', '`TRIAL_MERGE_CONFLICT`', 'completed in sequence', 'An earlier merge stays', 'stay on the kept trial branch'
    }

    It 'gives no destructive command' {
        $script:Section | Should -Match 'Use no reset, rebase, forced push, or branch deletion'
        $code = @([regex]::Matches($script:Section, '`[^`]+`').Value) -join "`n"
        $code | Should -Not -Match '\b(reset|rebase|push|branch -[dD]|worktree remove)\b|--force|--hard'
    }

    It 'states the delegation content' {
        Assert-Stated '`complexity_assessments`', '`model_routing_receipts`', '`S5_atomic_execution:<task id>`', '`branch: <item branch>` as its single `branch:` label', 'the slice as an absolute `plan-path`', 'names the trial worktree as the place of every edit and commit', 'without a label for the trial branch', 'one command for each call', '`git -C <trial>`', 'the absolute launcher path', 'evidence files named by task'
    }

    It 'states the record and report steps' {
        Assert-Stated 'write the record with the base and both trial branches', 'commit it before any worktree is created', 'create both trial worktrees'
        Assert-Stated 'after each S5 delegation, including a normal one, add its usage figures', 'queue and run time of each suite run', '`null`, never 0', 'run `Report`', 'evidence/other/task-trial-report.<timestamp>.md'
    }

    It 'states the recovery after an interruption' {
        Assert-Stated 'no trial executor is still running', '`Settle -Resume`', 'merges nothing', 'before any other work', 'check off the tasks that it reports as merged', 'every other task as a fallback with `TRIAL_INTERRUPTED`'
    }

    It 'keeps the section short and mirrored' {
        $script:Section | Should -Not -BeNullOrEmpty
        $script:Section.TrimEnd("`n").Split("`n").Count | Should -BeLessOrEqual 30
        $previous = $script:Skill.IndexOf('## Task Commit Cadence (issue #1274)', [System.StringComparison]::Ordinal)
        $next = $script:Skill.IndexOf('## Gate Denial Recording (issue #1274)', [System.StringComparison]::Ordinal)
        $at = $script:Skill.IndexOf($script:Section, [System.StringComparison]::Ordinal)
        ($previous -lt $at -and $at -lt $next) | Should -BeTrue -Because 'the section goes between the two issue #1274 sections'
        $source = [System.IO.File]::ReadAllBytes((Join-Path $script:Root $script:Relative))
        $copy = [System.IO.File]::ReadAllBytes((Join-Path $script:Root "extensions/drm-harness/resources/claude-customizations/$script:Relative"))
        [System.Linq.Enumerable]::SequenceEqual($source, $copy) | Should -BeTrue
    }
}
