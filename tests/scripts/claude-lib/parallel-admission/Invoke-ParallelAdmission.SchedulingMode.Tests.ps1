<#
.SYNOPSIS
    Behavioral tests for the scheduling-mode subcommands of the parallel admission entry script (issue #1294).

.DESCRIPTION
    Covers the scheduling-mode and estimate-durations subcommands, the -Mode
    pass-through of reuse-edges and test-precedence, the scheduling_mode of the
    record subcommand, and the listing seam Get-ParallelAdmissionStageTimingFile
    of .claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1. The script is
    dot-sourced, so its guarded entry-point body does not run. The git, read,
    and docs-root seams are mocked; no git process is started and no file is
    created or written.

    Committed fixtures read in place, read-only:
    tests/fixtures/parallel_admission/seed-planner-state.json and
    tests/fixtures/parallel_admission/seed-scheduling-record.json (read as text),
    and tests/fixtures/parallel_admission/stage-timing-tree/ (enumerated by the
    unmocked listing seam; no location is changed).
#>

BeforeAll {
    # Resolve the repository root four levels up: parallel-admission -> claude-lib ->
    # scripts -> tests -> repo root.
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $script:EntryScriptPath = (Resolve-Path (Join-Path -Path $script:RepoRoot -ChildPath '.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1')).Path
    . $script:EntryScriptPath
    # D-P16 (issue #1035): no case reads the routing file.
    Mock Resolve-DevelopmentDocsRoot { [pscustomobject]@{ Succeeded = $true; Root = 'docs/features'; Reason = $null } }

    $script:UsagePrefix = 'parallel admission usage error: '
    $script:FailurePrefix = 'parallel admission failed: '
    $script:FixtureRoot = Join-Path -Path $script:RepoRoot -ChildPath 'tests/fixtures/parallel_admission'
    $script:TreeAbsolute = (Join-Path -Path $script:FixtureRoot -ChildPath 'stage-timing-tree').Replace('\', '/')
    $script:TreeRelative = [System.IO.Path]::GetRelativePath((Get-Location).Path, $script:TreeAbsolute).Replace('\', '/')
    $script:TreeSuffix = @(
        'active/sample-1/evidence/other/stage-timing.2026-12-01T10-00.json'
        'completed/sample-2/evidence/other/stage-timing.2026-12-01T10-00.json'
        'parallel/sample-run/evidence/other/stage-timing.2026-12-01T10-00.json'
    )

    # One object-root stage-timing document with an attempt-1 review of Minutes minutes.
    function Get-StageTimingText {
        param([long] $Issue, [long] $Minutes = 20)
        $ended = ([datetime]'2026-12-01T10:00:00Z').ToUniversalTime().AddMinutes($Minutes).ToString('yyyy-MM-ddTHH:mm:ssZ')
        return "{""issue"": $Issue, ""stage_timing"": [{""stage"": ""S7_feature_review"", ""attempt"": 1, ""started_at"": ""2026-12-01T10:00:00Z"", ""ended_at"": ""$ended""}]}"
    }

    # Parse an emitted JSON document for assertions.
    function ConvertFrom-EmittedJson {
        param([string] $Text)
        return [System.Text.Json.JsonDocument]::Parse($Text).RootElement
    }
}

AfterAll {
    Remove-Module -Name ParallelAdmission, ParallelAdmissionPrecedence, ParallelAdmissionJson, ParallelSchedulingInput -Force -ErrorAction SilentlyContinue
}

Describe 'scheduling-mode (AC-1)' {
    It 'prints <Mode> with source <Source> for <Label>' -ForEach @(
        @{ Label = 'no option'; Flag = ''; Directive = ''; Mode = 'speed_first'; Source = 'default' }
        @{ Label = '-Flag safety-first'; Flag = 'safety-first'; Directive = ''; Mode = 'safety_first'; Source = 'flag' }
        @{ Label = '-DirectiveMode safety_first -Flag speed-first'; Flag = 'speed-first'; Directive = 'safety_first'; Mode = 'safety_first'; Source = 'directive' }
    ) {
        $outcome = Invoke-ParallelAdmissionCli -Subcommand 'scheduling-mode' -Flag $Flag -DirectiveMode $Directive

        $outcome.ExitCode | Should -Be 0
        $json = ConvertFrom-EmittedJson $outcome.Stdout
        $json.GetProperty('scheduling_mode').GetString() | Should -BeExactly $Mode
        $json.GetProperty('source').GetString() | Should -BeExactly $Source
    }

    It 'exits 1 naming both flag values for <Label>' -ForEach @(
        @{ Label = '-Flag fast'; Flag = 'fast'; Directive = '' }
        @{ Label = '-DirectiveMode fast'; Flag = ''; Directive = 'fast' }
    ) {
        $outcome = Invoke-ParallelAdmissionCli -Subcommand 'scheduling-mode' -Flag $Flag -DirectiveMode $Directive

        $outcome.ExitCode | Should -Be 1
        $outcome.Stderr | Should -BeLike "$($script:FailurePrefix)*safety-first*"
        $outcome.Stderr | Should -BeLike '*speed-first*'
    }
}

Describe 'Usage errors' {
    It 'exits 2 for -Mode fast' {
        $outcome = Invoke-ParallelAdmissionCli -Subcommand 'estimate-durations' -Mode 'fast'

        $outcome.ExitCode | Should -Be 2
        $outcome.Stderr | Should -BeExactly "$($script:UsagePrefix)-Mode must be one of safety_first, speed_first; got 'fast'."
    }

    It 'exits 2 for a -PlanPath token without =' {
        $outcome = Invoke-ParallelAdmissionCli -Subcommand 'estimate-durations' -PlanPath 'plan.md'

        $outcome.ExitCode | Should -Be 2
        $outcome.Stderr | Should -BeExactly "$($script:UsagePrefix)-PlanPath entries must be <issue_num>=<path>; got 'plan.md'."
    }
}

Describe 'estimate-durations' {
    It 'prints the AC-13 shape with defaults and a -PlanPath item (seams mocked)' {
        Mock Get-ParallelAdmissionStageTimingFile { [string[]]@() }
        Mock Read-ParallelAdmissionJsonText { "- [ ] [P1-T1] First.`n- [x] [P1-T2] Second." }

        $outcome = Invoke-ParallelAdmissionCli -Subcommand 'estimate-durations' -PlanPath '1294=plan.md'

        $outcome.ExitCode | Should -Be 0
        $json = ConvertFrom-EmittedJson $outcome.Stdout
        $json.GetProperty('remediation_minutes').ValueKind | Should -Be 'Null'
        $json.GetProperty('remediation_source').GetString() | Should -BeExactly 'default'
        $json.GetProperty('stage_minutes').GetProperty('review').GetInt64() | Should -Be 14
        $json.GetProperty('stage_minutes').GetProperty('merge').GetInt64() | Should -Be 5
        $json.GetProperty('stage_sources').GetProperty('ci').GetString() | Should -BeExactly 'default'
        $item = $json.GetProperty('items').GetProperty('1294')
        $item.GetProperty('plan_task_count').GetInt64() | Should -Be 2
        # 5 x 2 tasks + review 14 + pr 3 + ci 17 + merge 5.
        $item.GetProperty('estimated_minutes').GetInt64() | Should -Be 49
    }

    It 'lists the docs root once and reads only the active and completed paths' {
        Mock Get-ParallelAdmissionDocsRoot { 'synthetic-root' }
        Mock Get-ParallelAdmissionStageTimingFile { [string[]]@($script:TreeSuffix | ForEach-Object { "synthetic-root/$_" }) }
        Mock Read-ParallelAdmissionJsonText { Get-StageTimingText -Issue 1 }

        $outcome = Invoke-ParallelAdmissionCli -Subcommand 'estimate-durations'

        $outcome.ExitCode | Should -Be 0
        Should -Invoke Get-ParallelAdmissionStageTimingFile -Times 1 -Exactly -ParameterFilter { $Root -ceq 'synthetic-root' }
        foreach ($suffix in $script:TreeSuffix[0..1]) {
            $expected = Resolve-ParallelAdmissionPath -Path "synthetic-root/$suffix"
            Should -Invoke Read-ParallelAdmissionJsonText -Times 1 -Exactly -ParameterFilter { $Path -ceq $expected }
        }
        $excluded = Resolve-ParallelAdmissionPath -Path "synthetic-root/$($script:TreeSuffix[2])"
        Should -Invoke Read-ParallelAdmissionJsonText -Times 0 -Exactly -ParameterFilter { $Path -ceq $excluded }
        Should -Invoke Read-ParallelAdmissionJsonText -Times 2 -Exactly
    }

    It 'uses only object-root files with an issue field as samples' {
        $paths = @(1..5 | ForEach-Object { "root/active/item-$_/evidence/other/stage-timing.2026-12-01T10-00.json" }) +
        @('root/active/array/evidence/other/stage-timing.2026-12-01T10-00.json', 'root/active/broken/evidence/other/stage-timing.2026-12-01T10-00.json')
        Mock Get-ParallelAdmissionDocsRoot { 'root' }
        Mock Get-ParallelAdmissionStageTimingFile { [string[]]$paths }
        Mock Read-ParallelAdmissionJsonText {
            param([string] $Path)
            if ($Path -like '*array*') { return '[{"stage": "S7_feature_review", "attempt": 1, "started_at": "2026-12-01T10:00:00Z", "ended_at": "2026-12-01T12:00:00Z"}]' }
            if ($Path -like '*broken*') { return '{ not json' }
            return Get-StageTimingText -Issue ([long]($Path -replace '^.*item-(\d+).*$', '$1')) -Minutes 20
        }

        $outcome = Invoke-ParallelAdmissionCli -Subcommand 'estimate-durations'

        $outcome.ExitCode | Should -Be 0
        $json = ConvertFrom-EmittedJson $outcome.Stdout
        $json.GetProperty('stage_sources').GetProperty('review').GetString() | Should -BeExactly 'measured'
        $json.GetProperty('stage_minutes').GetProperty('review').GetInt64() | Should -Be 20
    }
}

Describe 'Get-ParallelAdmissionStageTimingFile path form' {
    It 'returns paths under a relative root as the root value, then /, then the relative suffix' {
        $paths = @(Get-ParallelAdmissionStageTimingFile -Root $script:TreeRelative)

        $paths.Count | Should -Be 3
        foreach ($path in $paths) {
            $path.StartsWith("$($script:TreeRelative)/", [System.StringComparison]::Ordinal) | Should -BeTrue
            [System.IO.Path]::IsPathRooted($path) | Should -BeFalse
        }
        @($paths | ForEach-Object { $_.Substring($script:TreeRelative.Length + 1) }) | Should -Be $script:TreeSuffix
        @(Select-ParallelStageTimingPath -DocsRoot $script:TreeRelative -Path ([string[]]$paths)) | Should -Be @($paths[0], $paths[1])
    }

    It 'returns paths under an absolute root that start with that root' {
        $paths = @(Get-ParallelAdmissionStageTimingFile -Root $script:TreeAbsolute)

        $paths.Count | Should -Be 3
        foreach ($path in $paths) { $path.StartsWith("$($script:TreeAbsolute)/", [System.StringComparison]::Ordinal) | Should -BeTrue }
    }

    It 'returns no path for a root that does not exist' {
        @(Get-ParallelAdmissionStageTimingFile -Root "$($script:TreeRelative)/absent") | Should -BeNullOrEmpty
    }

    It 'reads exactly the active and completed files of the tree through estimate-durations' {
        Mock Get-ParallelAdmissionDocsRoot { $script:TreeRelative }
        Mock Read-ParallelAdmissionJsonText { Get-StageTimingText -Issue 1 }

        $outcome = Invoke-ParallelAdmissionCli -Subcommand 'estimate-durations'

        $outcome.ExitCode | Should -Be 0
        foreach ($suffix in $script:TreeSuffix[0..1]) {
            $expected = Resolve-ParallelAdmissionPath -Path "$($script:TreeRelative)/$suffix"
            Should -Invoke Read-ParallelAdmissionJsonText -Times 1 -Exactly -ParameterFilter { $Path -ceq $expected }
        }
        Should -Invoke Read-ParallelAdmissionJsonText -Times 2 -Exactly
    }
}

Describe 'record' {
    It 'records a top-level scheduling_mode carried by the entry' {
        $entry = '{"edges": [], "tolerated_overlaps": [], "precedence": [], "items": [], "scheduling_mode": "speed_first"}'

        $outcome = Invoke-ParallelAdmissionCli -Subcommand 'record' -RunFolder 'docs/features/parallel/admission-seed' -Entry $entry

        $outcome.ExitCode | Should -Be 0
        $json = ConvertFrom-EmittedJson $outcome.Stdout
        @($json.EnumerateObject() | ForEach-Object { $_.Name }) | Should -Be @('edges', 'items', 'parallel_slug', 'precedence', 'scheduling_mode', 'schema_version', 'tolerated_overlaps')
        $json.GetProperty('scheduling_mode').GetString() | Should -BeExactly 'speed_first'
    }

    It 'prints the committed seed record byte for byte for an entry without scheduling_mode' {
        $planner = ConvertFrom-ParallelAdmissionJson -Text (Get-Content -LiteralPath (Join-Path -Path $script:FixtureRoot -ChildPath 'seed-planner-state.json') -Raw)
        $expected = (Get-Content -LiteralPath (Join-Path -Path $script:FixtureRoot -ChildPath 'seed-scheduling-record.json') -Raw).Replace("`r`n", "`n").TrimEnd("`n")
        $recordInput = [ordered]@{ edges = $planner['conflict_edges']; tolerated_overlaps = $planner['tolerated_overlaps']; precedence = $planner['precedence']; items = $planner['items'] }

        $outcome = Invoke-ParallelAdmissionCli -Subcommand 'record' -RunFolder 'docs/features/parallel/admission-seed' -Entry (ConvertTo-ParallelAdmissionJson -Value $recordInput)

        $outcome.ExitCode | Should -Be 0
        $outcome.Stdout | Should -BeExactly $expected
    }
}

Describe '-Mode pass-through' {
    BeforeEach {
        Mock Invoke-ParallelAdmissionGit { [pscustomobject]@{ ExitCode = 0; Output = [string[]]@('{"items": []}'); Stderr = [string[]]@() } }
        Mock Get-ParallelSchedulingRecordReuse { [pscustomobject]@{ action = 'recompute'; reason = 'unknown_item'; edges = [object[]]@() } }
        Mock Read-ParallelAdmissionJsonText { '{}' }
        Mock Get-ConfigConflictTolerance { @{} }
        Mock Test-ParallelPrecedenceJustified { 0 }
    }

    It 'passes -Mode <Expected> to <Subcommand> for <Label>' -ForEach @(
        @{ Subcommand = 'reuse-edges'; Label = '-Mode speed_first'; Mode = 'speed_first'; Expected = 'speed_first' }
        @{ Subcommand = 'reuse-edges'; Label = 'no -Mode'; Mode = ''; Expected = 'safety_first' }
        @{ Subcommand = 'test-precedence'; Label = '-Mode speed_first'; Mode = 'speed_first'; Expected = 'speed_first' }
        @{ Subcommand = 'test-precedence'; Label = 'no -Mode'; Mode = ''; Expected = 'safety_first' }
    ) {
        $outcome = Invoke-ParallelAdmissionCli -Subcommand $Subcommand -Slug 'admission-seed' -IssueNum '1101' -PlanHash 'aaaa' -Entry '{"precedence": []}' -Mode $Mode

        $outcome.ExitCode | Should -Be 0
        if ($Subcommand -ceq 'reuse-edges') {
            Should -Invoke Get-ParallelSchedulingRecordReuse -Times 1 -Exactly -ParameterFilter { $Mode -ceq $Expected }
        } else {
            Should -Invoke Test-ParallelPrecedenceJustified -Times 1 -Exactly -ParameterFilter { $Mode -ceq $Expected }
        }
    }
}
