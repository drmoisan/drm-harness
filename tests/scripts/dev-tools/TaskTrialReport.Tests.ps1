<#
.SYNOPSIS
    Tests of Format-TaskTrialReport of scripts/dev-tools/TaskTrialRecord.psm1 (issue #1337), with
    in-memory records.
#>

Describe 'TaskTrialRecord report' {
    BeforeAll {
        $script:Tools = Join-Path $PSScriptRoot '../../../scripts/dev-tools'
        foreach ($name in 'TaskTrialRecord', 'StageTiming', 'ReviewFinding') { Import-Module (Join-Path $script:Tools "$name.psm1") -Force }
        $script:Full = @'
{
  "schema_version": 1, "issue-num": "7", "trials": { "parallel_tasks": true, "routine_model": true },
  "groups": [
    { "trial": "parallel", "base": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa", "started_at": "2027-01-01T10:00:00Z", "ended_at": "2027-01-01T10:10:00Z", "tasks": [
      { "task_id": "P1-T1", "branch": "x-trial-P1-T1", "head": "h1", "write_set": ["a.ps1"], "setup_seconds": 3, "outcome": "succeeded", "merged": true, "fallback_code": null },
      { "task_id": "P1-T2", "branch": "x-trial-P1-T2", "head": "h2", "write_set": ["b.ps1"], "setup_seconds": 4, "outcome": "succeeded", "merged": false, "fallback_code": "TRIAL_MERGE_CONFLICT" } ] },
    { "trial": "routine", "base": null, "started_at": "2027-01-01T11:00:00Z", "ended_at": "2027-01-01T11:02:00Z", "tasks": [
      { "task_id": "P2-T1", "branch": null, "head": null, "write_set": ["docs/a.md"], "setup_seconds": null, "outcome": "failed", "merged": null, "fallback_code": "TRIAL_EXECUTOR_FAILED" } ] } ],
  "refusals": [ { "trial": "parallel", "task_ids": ["P3-T1", "P3-T2"], "code": "TRIAL_SHARED_FILE", "detail": "x" }, { "trial": "routine", "task_ids": ["P3-T3"], "code": "TRIAL_FLOOR_SIGNAL", "detail": "x" } ],
  "delegations": [
    { "task_ids": ["P0-T1", "P0-T2"], "trial": "none", "model": "opus", "band": "C3", "tokens": 900, "tool_calls": 9, "duration_seconds": 90 },
    { "task_ids": ["P1-T1"], "trial": "parallel", "model": "opus", "band": "C3", "tokens": 100, "tool_calls": 1, "duration_seconds": 400 },
    { "task_ids": ["P1-T2"], "trial": "both", "model": "haiku", "band": "C1", "tokens": 200, "tool_calls": 2, "duration_seconds": 500.5 },
    { "task_ids": ["P2-T1"], "trial": "routine", "model": "haiku", "band": "C1", "tokens": null, "tool_calls": 3, "duration_seconds": 60 } ],
  "suite_runs": [
    { "task_id": "P1-T1", "suite": "pester", "queue_seconds": 30, "run_seconds": 20 },
    { "task_id": null, "phase": "P1", "suite": "pytest", "queue_seconds": 0, "run_seconds": 5 } ]
}
'@
        $script:NoTiming = Get-StageTimingSummary -Evidence @()
        $script:NoFinding = Get-ReviewFindingSet -Source @()
        function Get-Report([object] $Record, [object] $Timing = $script:NoTiming, [object] $Finding = $script:NoFinding) {
            (Format-TaskTrialReport -Record (ConvertFrom-TaskTrialRecord -Text (ConvertTo-Json $Record -Depth 9)) -StageTiming $Timing -FindingSet $Finding) -join "`n"
        }
        function Get-Full { ConvertFrom-Json -InputObject $script:Full -DateKind String }
        $script:Sections = '## 1. Result|## 2. Time|## 3. Usage|## 4. Conflicts and fallbacks|## 5. Rework|## 6. Limits'
    }

    It 'renders the six sections for each trial' {
        $parallel = Get-Full
        $parallel.groups = @($parallel.groups[0])
        $parallel.trials.routine_model = $false
        $routine = Get-Full
        $routine.groups = @($routine.groups[1])
        $routine.trials.parallel_tasks = $false
        $reports = @{ parallel = Get-Report $parallel; routine = Get-Report $routine }
        foreach ($name in $reports.Keys) {
            @([regex]::Matches($reports[$name], '(?m)^## .*$').Value) -join '|' | Should -BeExactly $script:Sections
            $reports[$name] | Should -BeLike '# Task trial report: issue #7*'
            $reports[$name] | Should -BeLike '*| P0-T1, P0-T2 | none | opus | C3 | 900 | 9 | 90 |*' -Because 'a non-trial delegation is compared'
        }
        $reports.parallel | Should -BeLike '*| parallel | yes | P1-T1, P1-T2 |*| routine | no | none |*'
        $reports.routine | Should -BeLike '*| parallel | no | none |*| routine | yes | P2-T1 |*'
        $reports.parallel | Should -BeLike '*| TRIAL_FLOOR_SIGNAL | 1 | P3-T3 |*| TRIAL_SHARED_FILE | 1 | P3-T1+P3-T2 |*'
        $reports.parallel | Should -BeLike '*Group 1, parallel, P1-T1 and P1-T2: elapsed | 600 |*sum of executor times | 900.5 |*worktree setup | 7 |*'
        $reports.routine | Should -BeLike '*Group 1, routine, P2-T1: elapsed | 120 |*sum of executor times | 60 |*worktree setup | not recorded |*'
    }

    It 'shows missing figures as not recorded' {
        $record = Get-Full
        $record.groups[0].ended_at = $null
        $record.groups[0].tasks[0].setup_seconds = $null
        $record.delegations[1].duration_seconds = $null
        $record.suite_runs[0].queue_seconds = $null
        $record.suite_runs[1].run_seconds = 'x'
        $report = Get-Report $record
        $report | Should -BeLike '*: elapsed | not recorded |*sum of executor times | not recorded |*worktree setup | not recorded |*'
        $report | Should -BeLike '*| Queue time of all suite runs | not recorded |*| Run time of all suite runs | not recorded |*'
        $report | Should -BeLike '*| P1-T1 | pester | not recorded | 20 |*'
        $report | Should -BeLike '*| P2-T1 | routine | haiku | C1 | not recorded | 3 | 60 |*'
        $report | Should -BeLike '*Blocking review findings of the run: not recorded.*'
        $report | Should -Not -Match '\| 0 \|.*\| 0 \|'

        $record = Get-Full
        $record.delegations = @($record.delegations[0])
        $record.suite_runs = @()
        $record.groups[0].started_at = 'x'
        $report = Get-Report $record
        $report | Should -BeLike '*elapsed | not recorded |*sum of executor times | not recorded |*' -Because 'no delegation of the group is recorded'
        $report | Should -BeLike '*| Queue time of all suite runs | not recorded |*'
        $record.delegations = @()
        Get-Report $record | Should -BeLike '*Delegations: not recorded.*'
    }

    It 'reports queue time separately and keeps zero' {
        $report = Get-Report (Get-Full)
        $report | Should -BeLike '*| Queue time of all suite runs | 30 |*| Run time of all suite runs | 25 |*'
        $report | Should -BeLike '*| P1-T1 | pester | 30 | 20 |*| P1 | pytest | 0 | 5 |*'
        $record = Get-Full
        $record.suite_runs[0].queue_seconds = 0
        Get-Report $record | Should -BeLike '*| Queue time of all suite runs | 0 |*'
    }

    It 'reports conflicts, fallbacks, and rework' {
        $finding = Get-ReviewFindingSet -Source ([pscustomobject]@{ RelativePath = 'remediation-inputs.2027-01-01T10-00.md'; Text = "## F1 (Blocking) Pyright error`n`ntext" })
        $finding.Findings.Count | Should -Be 1
        $report = Get-Report (Get-Full) -Finding $finding
        $report | Should -BeLike '*## 4.*| P1-T2 | TRIAL_MERGE_CONFLICT | x-trial-P1-T2 | h2 |*| P2-T1 | TRIAL_EXECUTOR_FAILED | not recorded | not recorded |*## 5.*'
        $report | Should -BeLike '*Tasks completed in sequence after a fallback: P1-T2, P2-T1.*'
        $report | Should -BeLike "*Blocking review findings of the run: 1, from 1 remediation-inputs file(s).*$($finding.Findings[0].Title) (cause: $($finding.Findings[0].Cause))*"
        $clean = Get-Full
        foreach ($group in $clean.groups) { foreach ($task in $group.tasks) { $task.fallback_code = $null } }
        $clean.refusals = @()
        $report = Get-Report $clean
        $report | Should -BeLike '*Refusals: none.*## 4. Conflicts and fallbacks*None.*after a fallback: none.*'
    }

    It 'reads S5 time from stage timing' {
        $text = { param([string] $End) '{"issue-num":"7","stage_timing":[{"stage":"S5_atomic_execution","attempt":1,"started_at":"2027-01-01T10:00:00Z","ended_at":"2027-01-01T11:00:00Z"},{"stage":"S5_atomic_execution","attempt":2,"started_at":"2027-01-01T12:00:00Z","ended_at":' + $End + '}]}' }
        $closed = Get-StageTimingSummary -Evidence ([pscustomobject]@{ Name = 'stage-timing.1.json'; Text = & $text '"2027-01-01T12:01:00Z"' })
        $open = Get-StageTimingSummary -Evidence ([pscustomobject]@{ Name = 'stage-timing.1.json'; Text = & $text 'null' })
        Get-Report (Get-Full) -Timing $closed | Should -BeLike '*| S5, from the stage timing evidence | 3660 |*'
        Get-Report (Get-Full) -Timing $open | Should -BeLike '*| S5, from the stage timing evidence | not recorded |*'
        Get-Report (Get-Full) | Should -BeLike '*| S5, from the stage timing evidence | not recorded |*'
    }

    It 'states the comparison limits' {
        $limits = (Get-Report (Get-Full)).Split('## 6. Limits')[1]
        $limits | Should -BeLike '*machine lock*Queue time*'
        $limits | Should -BeLike '*does not prove cause*'
        $limits | Should -BeLike '*small sample*'
    }

    It 'escapes a table separator in a recorded value' {
        $record = Get-Full
        $record.groups[0].tasks[1].head = 'a|b'
        Get-Report $record | Should -BeLike '*| a\|b |*'
    }
}
