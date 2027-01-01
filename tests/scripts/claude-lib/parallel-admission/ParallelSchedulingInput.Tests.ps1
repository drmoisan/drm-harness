<#
.SYNOPSIS
    Pester tests for the scheduling-mode and duration-estimate functions (issue #1294).

.DESCRIPTION
    Covers .claude/lib/parallel-admission/ParallelSchedulingInput.psm1: mode
    resolution precedence and its errors (AC-1), the recorded-mode reader, plan
    task counting, the median, the duration estimate (AC-11, AC-12), the
    stage-timing path filter, the estimate-durations body with injected list and
    read seams, and the AC-14 admission case through Get-BlastRadiusConflictEdge.
    Every record is built in memory; no file is read or created, and no process
    is started. Each It follows Arrange-Act-Assert.
#>

BeforeAll {
    $script:InputPath = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/parallel-admission/ParallelSchedulingInput.psm1").Path
    $script:FacadePath = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/blast-radius/BlastRadius.psm1").Path
    $script:SchedulingPath = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/blast-radius/BlastRadiusScheduling.psm1").Path
    Import-Module $script:InputPath -Force
    Import-Module $script:FacadePath -Force
    Import-Module $script:SchedulingPath -Force
    $script:ConflictRelation = ${function:Test-BlastRadiusConflict}

    # One stage-timing entry; Minutes is the whole duration in minutes.
    function Get-StageEntry {
        param([string] $Stage, [long] $Minutes, [long] $Attempt = 1, [string] $Start = '2026-12-01T10:00:00Z')
        $started = [System.DateTimeOffset]::Parse($Start, [System.Globalization.CultureInfo]::InvariantCulture)
        return @{ stage = $Stage; attempt = $Attempt; started_at = $Start; ended_at = $started.AddMinutes($Minutes).ToString('yyyy-MM-ddTHH:mm:ssZ') }
    }

    # One parsed stage-timing file for an issue, stamped Stamp.
    function Get-StageFile {
        param([string] $Issue, [object[]] $Entry, [string] $Stamp = '2026-12-01T10-00', [string] $IssueKey = 'issue')
        return @{ Name = "active/$Issue-x/evidence/other/stage-timing.$Stamp.json"; Content = @{ $IssueKey = $Issue; stage_timing = @($Entry) } }
    }

    # Files for Count issues, each with the three measured stages of the given minutes.
    function Get-MeasuredFile {
        param([long] $Count, [long] $Review = 20, [long] $Pr = 4, [long] $Ci = 30, [long] $Remediation = 0)
        return @(1..$Count | ForEach-Object {
                $entry = @((Get-StageEntry -Stage 'S7_feature_review' -Minutes $Review), (Get-StageEntry -Stage 'S8_create_pr' -Minutes $Pr), (Get-StageEntry -Stage 'S9_ci_green' -Minutes $Ci))
                if ($Remediation -gt 0) { $entry += Get-StageEntry -Stage 'remediation_cycle_1' -Minutes $Remediation }
                Get-StageFile -Issue ([string](1000 + $_)) -Entry $entry
            })
    }
}

Describe 'ParallelSchedulingInput' {
    Context 'Resolve-ParallelSchedulingMode (AC-1)' {
        It 'defaults to speed_first with source default' {
            $result = Resolve-ParallelSchedulingMode
            @($result['scheduling_mode'], $result['source']) | Should -Be @('speed_first', 'default')
        }

        It 'reads a hyphenated flag with source flag' {
            $result = Resolve-ParallelSchedulingMode -Flag 'safety-first'
            @($result['scheduling_mode'], $result['source']) | Should -Be @('safety_first', 'flag')
            (Resolve-ParallelSchedulingMode -Flag 'speed-first')['scheduling_mode'] | Should -BeExactly 'speed_first'
        }

        It 'prefers the directive mode over a conflicting flag' {
            $result = Resolve-ParallelSchedulingMode -DirectiveMode 'safety_first' -Flag 'speed-first'
            @($result['scheduling_mode'], $result['source']) | Should -Be @('safety_first', 'directive')
        }

        It 'throws naming safety-first and speed-first for an invalid flag or directive' {
            { Resolve-ParallelSchedulingMode -Flag 'fast' } | Should -Throw -ExpectedMessage '*safety-first*speed-first*'
            { Resolve-ParallelSchedulingMode -Flag 'Speed-First' } | Should -Throw -ExpectedMessage '*safety-first*speed-first*'
            { Resolve-ParallelSchedulingMode -DirectiveMode 'fast' } | Should -Throw -ExpectedMessage '*safety-first*speed-first*'
            { Resolve-ParallelSchedulingMode -DirectiveMode 'fast' -Flag 'speed-first' } | Should -Throw -ExpectedMessage '*safety-first*speed-first*'
        }

        It 'returns the mode as JSON through the subcommand body' {
            $json = Invoke-ParallelSchedulingModeCommand -Flag 'safety-first' | ConvertFrom-Json -AsHashtable
            @($json['scheduling_mode'], $json['source']) | Should -Be @('safety_first', 'flag')
        }
    }

    Context 'Get-ParallelRecordedSchedulingMode' {
        It 'reads an absent or null key as safety_first and returns a recorded value' {
            Get-ParallelRecordedSchedulingMode -Record @{} | Should -BeExactly 'safety_first'
            Get-ParallelRecordedSchedulingMode -Record @{ scheduling_mode = $null } | Should -BeExactly 'safety_first'
            Get-ParallelRecordedSchedulingMode -Record @{ scheduling_mode = 'speed_first' } | Should -BeExactly 'speed_first'
        }

        It 'throws for an out-of-enum recorded value' {
            { Get-ParallelRecordedSchedulingMode -Record @{ scheduling_mode = 'fast' } } | Should -Throw -ExpectedMessage '*safety-first*'
            { Get-ParallelRecordedSchedulingMode -Record @{ scheduling_mode = 1 } } | Should -Throw
        }
    }

    Context 'Get-ParallelPlanTaskCount' {
        It 'counts distinct IDs on unchecked and checked lines only at the start of a checklist line' {
            $plan = @(
                '- [ ] [P0-T1] first', '- [x] [P0-T2] second', '- [ ] [P0-T1] repeated',
                'text naming [P9-T9] inline', '  - [ ] [P8-T8] indented', '- [ ] P7-T7 no bracket', "- [x] [P1-T1] crlf`r"
            ) -join "`n"
            Get-ParallelPlanTaskCount -PlanText $plan | Should -Be 3
        }

        It 'counts zero for an empty or absent text' {
            Get-ParallelPlanTaskCount -PlanText '' | Should -Be 0
            Get-ParallelPlanTaskCount -PlanText $null | Should -Be 0
        }
    }

    Context 'Get-ParallelStageMedian' {
        It 'takes the middle of an odd count and the rounded-up mean of an even count' {
            Get-ParallelStageMedian -Value @(9, 1, 5) | Should -Be 5
            Get-ParallelStageMedian -Value @(1, 2, 4, 9) | Should -Be 3
            Get-ParallelStageMedian -Value @(2, 4) | Should -Be 3
            Get-ParallelStageMedian -Value @(7) | Should -Be 7
        }

        It 'rejects an empty sample' {
            { Get-ParallelStageMedian -Value ([long[]]@()) } | Should -Throw
        }
    }

    Context 'Get-ParallelDurationEstimate (AC-11, AC-12)' {
        It 'uses measured medians with 5 issues and the formula for an item with tasks' {
            $plan = @{ '42' = "- [ ] [P0-T1] a`n- [ ] [P0-T2] b`n- [x] [P1-T1] c" }
            $result = Get-ParallelDurationEstimate -StageTimingFile (Get-MeasuredFile -Count 5 -Remediation 50) -PlanText $plan
            @($result['stage_minutes']['review'], $result['stage_minutes']['pr'], $result['stage_minutes']['ci'], $result['stage_minutes']['merge']) | Should -Be @(20, 4, 30, 5)
            @($result['stage_sources']['review'], $result['stage_sources']['pr'], $result['stage_sources']['ci'], $result['stage_sources']['merge']) | Should -Be @('measured', 'measured', 'measured', 'default')
            @($result['remediation_minutes'], $result['remediation_source']) | Should -Be @(50, 'measured')
            $result['items']['42']['plan_task_count'] | Should -Be 3
            $result['items']['42']['estimated_minutes'] | Should -Be (5 * 3 + 20 + 4 + 30 + 5)
        }

        It 'uses the defaults with only 4 distinct issues and reports remediation null' {
            $result = Get-ParallelDurationEstimate -StageTimingFile (Get-MeasuredFile -Count 4 -Remediation 50) -PlanText @{ '7' = '- [ ] [P0-T1] a' }
            @($result['stage_minutes']['review'], $result['stage_minutes']['pr'], $result['stage_minutes']['ci']) | Should -Be @(14, 3, 17)
            @($result['stage_sources']['review'], $result['stage_sources']['ci']) | Should -Be @('default', 'default')
            $result['remediation_minutes'] | Should -BeNullOrEmpty
            $result['remediation_source'] | Should -BeExactly 'default'
            $result['items']['7']['estimated_minutes'] | Should -Be (5 + 14 + 3 + 17 + 5)
        }

        It 'returns no estimate for an item without a plan or without task IDs' {
            $result = Get-ParallelDurationEstimate -PlanText @{ '1' = $null; '2' = 'no tasks here' }
            $result['items']['1']['estimated_minutes'] | Should -BeNullOrEmpty
            $result['items']['2']['estimated_minutes'] | Should -BeNullOrEmpty
            $result['items']['2']['plan_task_count'] | Should -Be 0
        }

        It 'uses only the latest-stamped file per issue' {
            $files = @(Get-MeasuredFile -Count 5 -Review 20)
            $files += Get-StageFile -Issue '1001' -Stamp '2026-12-02T10-00' -Entry @(Get-StageEntry -Stage 'S7_feature_review' -Minutes 100)
            $files += Get-StageFile -Issue '1002' -Stamp '2026-11-01T10-00' -Entry @(Get-StageEntry -Stage 'S7_feature_review' -Minutes 900)
            # Samples: 100 (1001, latest), 20 (1002, older file ignored), 20, 20, 20; median 20.
            $result = Get-ParallelDurationEstimate -StageTimingFile $files
            $result['stage_minutes']['review'] | Should -Be 20
            $result['stage_sources']['pr'] | Should -BeExactly 'default'
        }

        It 'reads attempt 1 only, rounds 61 seconds up to 2 minutes, and reads issue and issue-num' {
            $files = @(1..5 | ForEach-Object {
                    $key = if ($_ % 2 -eq 0) { 'issue-num' } else { 'issue' }
                    Get-StageFile -Issue ([string]$_) -IssueKey $key -Entry @(
                        @{ stage = 'S8_create_pr'; attempt = 1; started_at = '2026-12-01T10:00:00Z'; ended_at = '2026-12-01T10:01:01Z' },
                        @{ stage = 'S8_create_pr'; attempt = 2; started_at = '2026-12-01T10:00:00Z'; ended_at = '2026-12-01T12:00:00Z' })
                })
            $result = Get-ParallelDurationEstimate -StageTimingFile $files
            @($result['stage_minutes']['pr'], $result['stage_sources']['pr']) | Should -Be @(2, 'measured')
        }

        It 'skips missing, unparseable, and reversed timestamps, older stage names, and unusable files' {
            $files = @(Get-MeasuredFile -Count 4 -Ci 30)
            $files += Get-StageFile -Issue '9001' -Entry @(@{ stage = 'S9_ci_green'; attempt = 1; started_at = '2026-12-01T10:00:00Z'; ended_at = $null })
            $files += Get-StageFile -Issue '9002' -Entry @(@{ stage = 'S9_ci_green'; attempt = 1; started_at = 'not a time'; ended_at = '2026-12-01T10:00:00Z' })
            $files += Get-StageFile -Issue '9003' -Entry @(@{ stage = 'S9_ci_green'; attempt = 1; started_at = '2026-12-01T11:00:00Z'; ended_at = '2026-12-01T10:00:00Z' })
            $files += Get-StageFile -Issue '9004' -Entry @(Get-StageEntry -Stage 'ci' -Minutes 30)
            $files += @{ Name = 'active/x/evidence/other/stage-timing.2026-12-01T10-00.json'; Content = @{ stage_timing = @(Get-StageEntry -Stage 'S9_ci_green' -Minutes 30) } }
            $files += @{ Name = 'active/y/evidence/other/stage-timing.2026-12-01T10-00.json'; Content = @(1, 2) }
            $result = Get-ParallelDurationEstimate -StageTimingFile $files
            $result['stage_sources']['ci'] | Should -BeExactly 'default'
            $result['stage_minutes']['ci'] | Should -Be 17
        }

        It 'counts no sample from the older feature_review, pr, and ci names' {
            $files = @(1..5 | ForEach-Object {
                    Get-StageFile -Issue ([string]$_) -Entry @((Get-StageEntry -Stage 'feature_review' -Minutes 9), (Get-StageEntry -Stage 'pr' -Minutes 9), (Get-StageEntry -Stage 'ci' -Minutes 9))
                })
            $result = Get-ParallelDurationEstimate -StageTimingFile $files
            @($result['stage_sources']['review'], $result['stage_sources']['pr'], $result['stage_sources']['ci']) | Should -Be @('default', 'default', 'default')
        }
    }

    Context 'Select-ParallelStageTimingPath' {
        It 'keeps active and completed evidence/other stage-timing files, in input order' {
            $path = @(
                'root/completed/f2/evidence/other/stage-timing.2026-12-01T10-00.json',
                'root/parallel/run/evidence/other/stage-timing.2026-12-01T10-00.json',
                'root/active/f1/evidence/other/stage-timing.2026-12-01T10-00.json',
                'root\active\f3\evidence\other\stage-timing.2026-12-01T10-00.json',
                'root/archive/f4/evidence/other/stage-timing.2026-12-01T10-00.json',
                'root/active/f5/evidence/baseline/stage-timing.2026-12-01T10-00.json',
                'other/active/f6/evidence/other/stage-timing.2026-12-01T10-00.json',
                'root/active/f7/evidence/other/notes.stage-timing.json',
                'root/active/evidence/other/stage-timing.x.json'
            )
            $kept = Select-ParallelStageTimingPath -DocsRoot 'root' -Path $path
            $kept | Should -Be @(
                'root/completed/f2/evidence/other/stage-timing.2026-12-01T10-00.json',
                'root/active/f1/evidence/other/stage-timing.2026-12-01T10-00.json',
                'root\active\f3\evidence\other\stage-timing.2026-12-01T10-00.json',
                'root/active/evidence/other/stage-timing.x.json'
            )
        }

        It 'accepts a backslash docs root and returns nothing for an empty list' {
            @(Select-ParallelStageTimingPath -DocsRoot 'docs\features\' -Path @('docs/features/active/a/evidence/other/stage-timing.s.json')).Count | Should -Be 1
            @(Select-ParallelStageTimingPath -DocsRoot 'root' -Path @()).Count | Should -Be 0
        }
    }

    Context 'Invoke-ParallelDurationEstimateCommand' {
        BeforeAll {
            $script:InScope = @(1..5 | ForEach-Object { "root/active/f$_/evidence/other/stage-timing.2026-12-01T10-00.json" })
            $script:OutOfScope = 'root/parallel/run/evidence/other/stage-timing.2026-12-01T10-00.json'
        }

        It 'reads only the filtered paths and the plan, and prints the documented JSON shape (AC-13)' {
            $listed = [System.Collections.Generic.List[string]]::new()
            $read = [System.Collections.Generic.List[string]]::new()
            $inScope = $script:InScope
            $outOfScope = $script:OutOfScope
            $list = { param([string] $Root) $listed.Add($Root); return @($inScope) + $outOfScope }.GetNewClosure()
            $readText = {
                param([string] $Path)
                $read.Add($Path)
                if ($Path -eq 'plan.md') { return "- [ ] [P0-T1] a`n- [ ] [P0-T2] b" }
                $issue = [regex]::Match($Path, 'f(\d)').Groups[1].Value
                return (@{ issue = $issue; stage_timing = @(@{ stage = 'S7_feature_review'; attempt = 1; started_at = '2026-12-01T10:00:00Z'; ended_at = '2026-12-01T10:10:00Z' }) } | ConvertTo-Json -Depth 5)
            }.GetNewClosure()

            $json = Invoke-ParallelDurationEstimateCommand -DocsRoot 'root' -PlanPath @('1294=plan.md') -ListFile $list -ReadText $readText | ConvertFrom-Json -AsHashtable

            @($listed) | Should -Be @('root')
            @($read | Where-Object { $_ -ne 'plan.md' }) | Should -Be $script:InScope
            @($read) | Should -Not -Contain $script:OutOfScope
            @($json.Keys | Sort-Object) | Should -Be @('items', 'remediation_minutes', 'remediation_source', 'stage_minutes', 'stage_sources')
            @($json['stage_minutes']['review'], $json['stage_sources']['review']) | Should -Be @(10, 'measured')
            $json['remediation_minutes'] | Should -BeNullOrEmpty
            $json['remediation_source'] | Should -BeExactly 'default'
            $json['items']['1294']['plan_task_count'] | Should -Be 2
            $json['items']['1294']['estimated_minutes'] | Should -Be (10 + 10 + 3 + 17 + 5)
        }

        It 'skips an unparseable text, an array root, and an object with no issue field' {
            $texts = @{
                'root/active/a/evidence/other/stage-timing.1.json' = '{ not json'
                'root/active/b/evidence/other/stage-timing.1.json' = '[{"stage":"S7_feature_review"}]'
                'root/active/c/evidence/other/stage-timing.1.json' = '{"stage_timing":[{"stage":"S7_feature_review","attempt":1,"started_at":"2026-12-01T10:00:00Z","ended_at":"2026-12-01T10:05:00Z"}]}'
            }
            $list = { param([string] $Root) return @($texts.Keys | Where-Object { $_.StartsWith($Root) }) }.GetNewClosure()
            $readText = { param([string] $Path) return $texts[$Path] }.GetNewClosure()

            $json = Invoke-ParallelDurationEstimateCommand -DocsRoot 'root' -ListFile $list -ReadText $readText | ConvertFrom-Json -AsHashtable

            $json['stage_sources']['review'] | Should -BeExactly 'default'
            $json['items'].Count | Should -Be 0
        }

        It 'rejects a -PlanPath token that is not <issue_num>=<path>' {
            $list = { param([string] $Root) return @($Root | Where-Object { $false }) }
            $readText = { param([string] $Path) return "plan text of $Path" }
            { Invoke-ParallelDurationEstimateCommand -DocsRoot 'root' -PlanPath @('plan.md') -ListFile $list -ReadText $readText } | Should -Throw -ExpectedMessage '*<issue_num>=<path>*'
            { Invoke-ParallelDurationEstimateCommand -DocsRoot 'root' -PlanPath @('x=plan.md') -ListFile $list -ReadText $readText } | Should -Throw -ExpectedMessage '*<issue_num>=<path>*'
        }
    }

    Context 'AC-14 admission over a recorded mode' {
        BeforeAll {
            $script:Config = @{
                version            = 1
                shared_surfaces    = @('poetry.lock')
                conflict_tolerance = @{
                    tolerance_percent = 100
                    weights           = @{ same_file = 90; possible_overlap = 20; append_only = 10; module = 10; contract = 90 }
                    band_durations    = @{ C1 = 30; C2 = 45; C3 = 90; C4 = 180 }
                    default_band      = 'C1'
                    append_only_paths = @('**/CHANGELOG.md')
                }
            }
            # Item 1 only reads the shared surface; item 2 writes it.
            $script:Item = @(
                @{ key = 1; band = 'C2'; read_paths = @('poetry.lock'); radius = @{ paths = @('src/a.py'); modules = @(); shared_surfaces = @('poetry.lock'); contracts = @(); source = 'declared'; computed_at = '2026-12-30T00-00' } },
                @{ key = 2; band = 'C2'; radius = @{ paths = @('src/b.py'); modules = @(); shared_surfaces = @('poetry.lock'); contracts = @(); source = 'declared'; computed_at = '2026-12-30T00-00' } }
            )
        }

        It 'tolerates the read-only shared surface for a speed_first checkpoint and records an edge without a mode' {
            $fast = Get-BlastRadiusConflictEdge -Item $script:Item -Config $script:Config -Relation $script:ConflictRelation -Mode (Get-ParallelRecordedSchedulingMode -Record @{ scheduling_mode = 'speed_first' })
            $safe = Get-BlastRadiusConflictEdge -Item $script:Item -Config $script:Config -Relation $script:ConflictRelation -Mode (Get-ParallelRecordedSchedulingMode -Record @{})

            @($fast['edges']).Count | Should -Be 0
            @($fast['tolerated_overlaps']).Count | Should -Be 1
            @($fast['tolerated_overlaps'])[0]['cost_class'] | Should -BeExactly 'read_only'
            @($safe['edges']).Count | Should -Be 1
            @($safe['edges'])[0]['hard'] | Should -BeTrue
        }
    }
}
