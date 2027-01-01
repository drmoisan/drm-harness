<#
.SYNOPSIS
    Tests of the record reader and the settlement rule of scripts/dev-tools/TaskTrialRecord.psm1
    (issue #1337), with in-memory records and Git facts.
#>

Describe 'TaskTrialRecord settlement' {
    BeforeAll {
        Import-Module (Join-Path $PSScriptRoot '../../../scripts/dev-tools/TaskTrialRecord.psm1') -Force
        $script:Base = 'a' * 40
        function Get-TaskEntry([string] $Id, [object] $Outcome = 'succeeded') {
            [ordered]@{ task_id = $Id; branch = "b-$Id"; head = $null; write_set = @("scripts/$Id.ps1", 'docs/', 'lib/x*.psm1'); setup_seconds = 2; outcome = $Outcome; merged = $null; fallback_code = $null }
        }
        function Get-GroupEntry([object[]] $Task, [object] $EndedAt = $null, [string] $Trial = 'parallel') {
            [ordered]@{ trial = $Trial; base = $script:Base; started_at = '2027-01-01T10:00:00Z'; ended_at = $EndedAt; tasks = @($Task) }
        }
        function Get-RecordEntry([object[]] $Group) {
            [ordered]@{ schema_version = 1; 'issue-num' = '7'; trials = [ordered]@{ parallel_tasks = $true; routine_model = $false }; groups = @($Group); refusals = @(); delegations = @(); suite_runs = @() }
        }
        function ConvertTo-Record([object] $Entry) { ConvertFrom-TaskTrialRecord -Text (ConvertTo-Json -InputObject $Entry -Depth 9) }
        # The facts of a branch that can be merged; Change replaces single facts.
        function Get-Fact([string] $Id, [hashtable] $Change = @{}) {
            $fact = @{ Branch = "b-$Id"; Exists = $true; IsAncestor = $false; CommitCount = 1; StatusText = ''; ChangedPath = @("scripts/$Id.ps1") }
            foreach ($key in $Change.Keys) { $fact[$key] = $Change[$key] }
            [pscustomobject]$fact
        }
        $script:Pair = ConvertTo-Record (Get-RecordEntry (Get-GroupEntry @((Get-TaskEntry 'P1-T10'), (Get-TaskEntry 'P1-T9'))))
        function Get-Result([object[]] $Fact, [object] $Record = $script:Pair, [switch] $Resume) {
            Get-TaskTrialSettlement -Record $Record -Fact $Fact -EvidenceRoot '.dev/active/7-x/evidence' -Resume:$Resume
        }
    }

    It 'merges the successful branch when the other executor failed' {
        foreach ($outcome in 'failed', $null) {
            $record = ConvertTo-Record (Get-RecordEntry (Get-GroupEntry @((Get-TaskEntry 'P1-T1'), (Get-TaskEntry 'P1-T2' $outcome))))
            $result = Get-Result -Record $record -Fact @((Get-Fact 'P1-T1'), (Get-Fact 'P1-T2'))
            $result.allowed | Should -BeTrue
            $result.merge.branch | Should -BeExactly 'b-P1-T1'
            $result.fallback.Count | Should -Be 1
            $result.fallback[0].task_id | Should -BeExactly 'P1-T2'
            $result.fallback[0].code | Should -BeExactly 'TRIAL_EXECUTOR_FAILED'
            $result.merged | Should -BeNullOrEmpty
        }
    }

    It 'falls back for a dirty worktree and an empty branch' {
        $changes = [ordered]@{
            'a dirty worktree'   = @{ StatusText = ' M scripts/a.ps1' }
            'an untracked file'  = @{ StatusText = '?? new.txt' }
            'an empty branch'    = @{ CommitCount = 0; IsAncestor = $true; ChangedPath = @() }
            'a missing branch'   = @{ Exists = $false; CommitCount = 0; StatusText = $null; ChangedPath = @() }
            'a missing worktree' = @{ StatusText = $null; ChangedPath = @() }
        }
        foreach ($case in $changes.Keys) {
            $result = Get-Result -Fact @((Get-Fact 'P1-T9' $changes[$case]), (Get-Fact 'P1-T10'))
            $result.fallback.code | Should -BeExactly 'TRIAL_EXECUTOR_FAILED' -Because $case
            $result.fallback.task_id | Should -BeExactly 'P1-T9' -Because $case
            $result.merge.task_id | Should -BeExactly 'P1-T10' -Because $case
        }
        (Get-Result -Fact @()).fallback.Count | Should -Be 2 -Because 'no fact is known'
    }

    It 'falls back for an undeclared write and exempts evidence' {
        foreach ($path in 'scripts/other.ps1', 'Scripts/P1-T9.ps1', 'docs', 'lib/y.psm1', '.dev/active/7-x/spec.md', '.dev/active/7-x/evidence.md') {
            $result = Get-Result -Fact @((Get-Fact 'P1-T9' @{ ChangedPath = @('scripts/P1-T9.ps1', $path) }), (Get-Fact 'P1-T10'))
            $result.fallback.code | Should -BeExactly 'TRIAL_UNDECLARED_WRITE' -Because $path
            $result.fallback.detail | Should -BeLike "*$path*"
        }
        $declared = Get-Fact 'P1-T9' @{ ChangedPath = @('scripts/P1-T9.ps1', 'docs/a/b.md', 'lib/xa.psm1', '.dev/active/7-x/evidence/other/task-check.md') }
        (Get-Result -Fact @($declared, (Get-Fact 'P1-T10'))).fallback | Should -BeNullOrEmpty
    }

    It 'lists merges in plan order' {
        $result = Get-Result -Fact @((Get-Fact 'P1-T10'), (Get-Fact 'P1-T9'))
        $result.merge.task_id -join ',' | Should -BeExactly 'P1-T9,P1-T10'
        $result.fallback | Should -BeNullOrEmpty
    }

    It 'decides merged tasks from Git facts' {
        $entry = Get-RecordEntry (Get-GroupEntry @((Get-TaskEntry 'P1-T9' 'failed'), (Get-TaskEntry 'P1-T10')))
        $entry.groups[0].tasks[1].merged = $true
        $result = Get-Result -Record (ConvertTo-Record $entry) -Fact @((Get-Fact 'P1-T9' @{ IsAncestor = $true }), (Get-Fact 'P1-T10'))
        $result.merged | Should -BeExactly 'P1-T9'
        $result.merge.task_id | Should -BeExactly 'P1-T10' -Because 'the record alone does not make a task merged'
    }

    It 'resumes with fallbacks for every unmerged task' {
        foreach ($outcome in 'succeeded', 'failed', $null) {
            $record = ConvertTo-Record (Get-RecordEntry (Get-GroupEntry @((Get-TaskEntry 'P1-T9' $outcome), (Get-TaskEntry 'P1-T10' $outcome))))
            foreach ($facts in @(, @()), @(, @((Get-Fact 'P1-T9'), (Get-Fact 'P1-T10' @{ Exists = $false; CommitCount = 0 })))) {
                $result = Get-Result -Record $record -Fact $facts[0] -Resume
                $result.allowed | Should -BeTrue
                $result.merge | Should -BeNullOrEmpty
                $result.fallback.code -join ',' | Should -BeExactly 'TRIAL_INTERRUPTED,TRIAL_INTERRUPTED'
            }
        }
        $half = Get-Result -Resume -Fact @((Get-Fact 'P1-T9' @{ IsAncestor = $true }), (Get-Fact 'P1-T10'))
        $half.merged | Should -BeExactly 'P1-T9'
        $half.fallback.task_id | Should -BeExactly 'P1-T10'
    }

    It 'selects the last open group' {
        $groups = @(
            (Get-GroupEntry (Get-TaskEntry 'P1-T1')), (Get-GroupEntry (Get-TaskEntry 'P2-T1')),
            (Get-GroupEntry (Get-TaskEntry 'P3-T1') -EndedAt '2027-01-01T11:00:00Z'), (Get-GroupEntry (Get-TaskEntry 'P4-T1') -Trial 'routine'))
        (Get-Result -Record (ConvertTo-Record (Get-RecordEntry $groups)) -Fact (Get-Fact 'P2-T1')).merge.task_id | Should -BeExactly 'P2-T1'
        foreach ($none in @(, @()), @(, @($groups[2], $groups[3]))) {
            $result = Get-Result -Record (ConvertTo-Record (Get-RecordEntry $none[0])) -Fact @()
            $result.allowed | Should -BeFalse
            $result.code | Should -BeExactly 'TRIAL_INPUT_INVALID'
            $result.detail | Should -BeLike '*no open parallel group*'
        }
    }

    It 'rejects an invalid record' {
        { ConvertFrom-TaskTrialRecord -Text 'not json' } | Should -Throw
        { ConvertFrom-TaskTrialRecord -Text '[]' } | Should -Throw '*not a JSON object*'
        foreach ($version in 2, '1', $null, 1.5) {
            $entry = Get-RecordEntry (Get-GroupEntry (Get-TaskEntry 'P1-T1'))
            $entry.schema_version = $version
            { ConvertTo-Record $entry } | Should -Throw '*schema_version*'
        }
        foreach ($key in @((Get-RecordEntry @()).Keys)) {
            $entry = Get-RecordEntry (Get-GroupEntry (Get-TaskEntry 'P1-T1'))
            $entry.Remove($key)
            { ConvertTo-Record $entry } | Should -Throw "*no key '$key'*"
        }
        foreach ($key in @((Get-GroupEntry @()).Keys)) {
            $entry = Get-RecordEntry (Get-GroupEntry (Get-TaskEntry 'P1-T1'))
            $entry.groups[0].Remove($key)
            { ConvertTo-Record $entry } | Should -Throw "*no key '$key'*"
        }
        foreach ($key in @((Get-TaskEntry 'P1-T1').Keys)) {
            $entry = Get-RecordEntry (Get-GroupEntry (Get-TaskEntry 'P1-T1'))
            $entry.groups[0].tasks[0].Remove($key)
            { ConvertTo-Record $entry } | Should -Throw "*no key '$key'*"
        }
        $invalid = @(
            { param($e) $e.groups = 'x' }, { param($e) $e.refusals = $null }, { param($e) $e.trials = @() }, { param($e) $e.groups[0].trial = 'other' }
            { param($e) $e.groups[0].base = 'abc' }, { param($e) $e.groups[0].tasks = @() }, { param($e) $e.groups[0].tasks[0].task_id = 'x' }
            { param($e) $e.groups[0].tasks[0].branch = '--all' }, { param($e) $e.groups[0].tasks[0].branch = $null }, { param($e) $e.groups[0].tasks[0].write_set = 'a' })
        foreach ($change in $invalid) {
            $entry = Get-RecordEntry (Get-GroupEntry (Get-TaskEntry 'P1-T1'))
            & $change $entry
            { ConvertTo-Record $entry } | Should -Throw -Because "$change"
        }
    }
}
