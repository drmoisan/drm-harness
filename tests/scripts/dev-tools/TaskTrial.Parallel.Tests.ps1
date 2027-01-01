<#
.SYNOPSIS
    Tests of the flag, run, slice, and Trial A rules of scripts/dev-tools/TaskTrial.psm1 (issue
    #1337), with in-memory objects.
#>

Describe 'TaskTrial parallel rules' {
    BeforeAll {
        $script:Repo = Join-Path $PSScriptRoot '../../..'
        Import-Module (Join-Path $script:Repo 'scripts/dev-tools/TaskTrialPlan.psm1') -Force
        Import-Module (Join-Path $script:Repo 'scripts/dev-tools/TaskTrial.psm1') -Force
        $script:Matrix = ConvertFrom-Json '{"features":[{"disposition":"native","source_path":".claude/skills/native/SKILL.md"},{"disposition":"generated","generated_from":".agents/skills/gen/SKILL.md","target_paths":[".claude/skills/gen/SKILL.md"]}]}'
        $script:Blast = ConvertFrom-Json '{"shared_surfaces":["poetry.lock","config/shared.json"],"shared_surface_globs":["scripts/dev_tools/validate_*.py"]}'

        function Get-Checkpoint([string] $Json) { ConvertFrom-Json -InputObject $Json -NoEnumerate }
        # The text of one task; Path is written as Edit rows and Match as Match rows.
        function Format-Task([string] $Id, [string[]] $Path, [string[]] $Match = @(), [string] $Tag = '[independent] ', [string] $State = ' ', [string] $Test = "tests/$Id.Tests.ps1") {
            $rows = @($Path | ForEach-Object { "    - Edit: ``$_`` | ``x``" }) + @($Match | ForEach-Object { "    - Match: ``$_`` | ``x``" }) + "    - Test: ``$Test`` | ``it``"
            (@("- [$State] [$Id] ${Tag}Create it", '  - Context:') + $rows) -join "`n"
        }
        # A plan with the given task texts in Phase 1 between a checked Phase 0 and a final Phase 2.
        function Get-Plan([string[]] $Task) {
            ConvertFrom-TaskTrialPlan -Text ((@('### Phase 0 - B', '- [x] [P0-T1] Record', '### Phase 1 - W') + $Task + @('### Phase 2 - F', '- [ ] [P2-T1] [independent] QA')) -join "`n")
        }
        function Get-Decision([object] $Plan, [string[]] $TaskId = @('P1-T1', 'P1-T2'), [object] $Checkpoint = (Get-Checkpoint '{"branch":"feature/x-7"}')) {
            Get-TaskTrialParallelDecision -Plan $Plan -TaskId $TaskId -Checkpoint $Checkpoint -Matrix $script:Matrix -BlastRadiusConfig $script:Blast -FeatureFolder '.dev/active/7-x'
        }
        # The decision for two tasks that write the given paths.
        function Get-PairDecision([string[]] $First, [string[]] $Second = @('scripts/second.ps1'), [string[]] $FirstMatch = @(), [string[]] $SecondMatch = @()) {
            Get-Decision (Get-Plan @((Format-Task 'P1-T1' -Path $First -Match $FirstMatch), (Format-Task 'P1-T2' -Path $Second -Match $SecondMatch)))
        }
        $script:ReadyJson = '{"route_id":"large","path_selected":"large","next_step":"S5_atomic_execution","plan-path":".dev/active/7-x/plan.md"}'
    }

    It 'refuses an absent or false flag with TRIAL_OFF' {
        foreach ($json in '{}', '{"task_trials":{}}', '{"task_trials":{"parallel_tasks":false,"routine_model":false}}', '{"Task_Trials":{"parallel_tasks":true}}', '{"task_trials":{"Parallel_Tasks":true,"Routine_Model":true}}') {
            foreach ($trial in 'parallel', 'routine', 'any') {
                $decision = Get-TaskTrialFlagDecision -Checkpoint (Get-Checkpoint $json) -Trial $trial
                $decision.allowed | Should -BeFalse
                $decision.code | Should -BeExactly 'TRIAL_OFF' -Because "$trial with $json"
            }
        }
    }

    It 'refuses every non-boolean flag with TRIAL_FLAG_INVALID' {
        $json = @('null', '"true"', '1', '[]', '{}', '[true]' | ForEach-Object { "{`"task_trials`":{`"parallel_tasks`":$_,`"routine_model`":$_}}" }) + @('null', '"on"', '1', '[]', '[{"parallel_tasks":true}]', 'true' | ForEach-Object { "{`"task_trials`":$_}" })
        foreach ($item in $json) {
            foreach ($trial in 'parallel', 'routine', 'any') {
                $decision = Get-TaskTrialFlagDecision -Checkpoint (Get-Checkpoint $item) -Trial $trial
                $decision.allowed | Should -BeFalse
                $decision.code | Should -BeExactly 'TRIAL_FLAG_INVALID' -Because "$trial with $item"
            }
        }
    }

    It 'accepts only the flag that is JSON true' {
        $checkpoint = Get-Checkpoint '{"task_trials":{"parallel_tasks":true}}'
        (Get-TaskTrialFlagDecision -Checkpoint $checkpoint -Trial parallel).allowed | Should -BeTrue
        (Get-TaskTrialFlagDecision -Checkpoint $checkpoint -Trial any).allowed | Should -BeTrue
        (Get-TaskTrialFlagDecision -Checkpoint $checkpoint -Trial routine).code | Should -BeExactly 'TRIAL_OFF'
    }

    It 'refuses each unsupported run fact' {
        $arguments = @{ Item = '/w'; PlanPath = '/w/.dev/active/7-x/plan.md' }
        (Get-TaskTrialRunDecision -Checkpoint (Get-Checkpoint $script:ReadyJson) @arguments).allowed | Should -BeTrue
        $allowed = $script:ReadyJson.TrimEnd('}') + ',"epic_mode":false,"epic_context":null,"parallel_mode":false,"parallel_slug":null}'
        (Get-TaskTrialRunDecision -Checkpoint (Get-Checkpoint $allowed) @arguments).allowed | Should -BeTrue
        $cases = @(
            foreach ($route in 'small', 'remediation', 'preparation', 'parallel', 'epic', 'Large') { @{ 'route_id' = $route }; @{ 'path_selected' = $route } }
            @{ 'route_id' = $null }; @{ 'epic_mode' = $true }; @{ 'epic_mode' = 'false' }; @{ 'epic_mode' = $null }; @{ 'epic_context' = @{ a = 1 } }
            @{ 'parallel_mode' = $true }; @{ 'parallel_mode' = 1 }; @{ 'parallel_slug' = 'open-bugs' }
        )
        foreach ($case in $cases) {
            $checkpoint = Get-Checkpoint $script:ReadyJson
            $key = @($case.Keys)[0]
            $checkpoint | Add-Member -NotePropertyName $key -NotePropertyValue $case[$key] -Force
            (Get-TaskTrialRunDecision -Checkpoint $checkpoint @arguments).code | Should -BeExactly 'TRIAL_RUN_NOT_SUPPORTED' -Because "$key is '$($case[$key])'"
        }
        (Get-TaskTrialRunDecision -Checkpoint (Get-Checkpoint '{}') @arguments).code | Should -BeExactly 'TRIAL_RUN_NOT_SUPPORTED'
    }

    It 'refuses a remediation step and a different plan' {
        $plan = '/w/.dev/active/7-x/plan.md'
        foreach ($step in 'remediation.cycle_1.R3', 'S4_preflight', 'S7_feature_review') {
            $checkpoint = Get-Checkpoint $script:ReadyJson.Replace('S5_atomic_execution', $step)
            (Get-TaskTrialRunDecision -Checkpoint $checkpoint -Item '/w' -PlanPath $plan).code | Should -BeExactly 'TRIAL_RUN_NOT_SUPPORTED' -Because $step
        }
        $checkpoint = Get-Checkpoint $script:ReadyJson
        foreach ($other in '/w/.dev/active/7-x/remediation-plan.md', '/other/.dev/active/7-x/plan.md', '/w-2/.dev/active/7-x/plan.md') {
            (Get-TaskTrialRunDecision -Checkpoint $checkpoint -Item '/w' -PlanPath $other).code | Should -BeExactly 'TRIAL_RUN_NOT_SUPPORTED' -Because $other
        }
        $absolute = Get-Checkpoint $script:ReadyJson.Replace('.dev/active', '/w/.dev/active')
        (Get-TaskTrialRunDecision -Checkpoint $absolute -Item '/w' -PlanPath $plan).allowed | Should -BeTrue
        $outside = Get-Checkpoint $script:ReadyJson.Replace('.dev/active', '/other/.dev/active')
        (Get-TaskTrialRunDecision -Checkpoint $outside -Item '/w' -PlanPath '/other/.dev/active/7-x/plan.md').code | Should -BeExactly 'TRIAL_RUN_NOT_SUPPORTED'
    }

    It 'accepts two independent tasks' {
        $decision = Get-PairDecision -First '.claude/hooks/a.ps1' -FirstMatch 'scripts/read.ps1' -SecondMatch 'scripts/read.ps1'
        $decision.allowed | Should -BeTrue
        $decision.code | Should -BeNullOrEmpty
        @($decision.tasks.task_id) -join ',' | Should -BeExactly 'P1-T1,P1-T2'
        @($decision.tasks.branch) -join ',' | Should -BeExactly 'feature/x-7-trial-P1-T1,feature/x-7-trial-P1-T2'
        $decision.tasks[0].write_set -join '|' | Should -BeExactly '.claude/hooks/a.ps1|extensions/drm-harness/resources/claude-customizations/.claude/hooks/a.ps1|tests/P1-T1.Tests.ps1'
        $decision.tasks[1].write_set -join '|' | Should -BeExactly 'scripts/second.ps1|tests/P1-T2.Tests.ps1'
        $plan = Get-Plan @((Format-Task 'P1-T1' 'scripts/a.ps1'), (Format-Task 'P1-T2' 'scripts/b.ps1'))
        @((Get-Decision $plan -TaskId 'P1-T2', 'P1-T1').tasks.task_id) -join ',' | Should -BeExactly 'P1-T1,P1-T2' -Because 'the result is in plan order'
    }

    It 'refuses a group that does not have two tasks' {
        $plan = Get-Plan @((Format-Task 'P1-T1' 'scripts/a.ps1'), (Format-Task 'P1-T2' 'scripts/b.ps1'), (Format-Task 'P1-T3' 'scripts/c.ps1'))
        foreach ($group in @(, 'P1-T1'), @('P1-T1', 'P1-T2', 'P1-T3'), @('P1-T1', 'P1-T1'), @('P1-T1', 'P1-T9')) {
            $decision = Get-Decision $plan -TaskId $group
            $decision.code | Should -BeExactly 'TRIAL_TASK_NOT_ELIGIBLE' -Because ($group -join '+')
            $decision.tasks | Should -BeNullOrEmpty
        }
    }

    It 'refuses a missing or excluded tag' {
        foreach ($tag in '', '[expect-fail] [independent] ', '[independent] [phase-gate] ', '[independent] [expect-fail] ', '[Independent] ') {
            $plan = Get-Plan @((Format-Task 'P1-T1' 'scripts/a.ps1'), (Format-Task 'P1-T2' 'scripts/b.ps1' -Tag $tag))
            (Get-Decision $plan).code | Should -BeExactly 'TRIAL_TASK_NOT_ELIGIBLE' -Because "tag '$tag'"
        }
        $late = (Format-Task 'P1-T2' 'scripts/b.ps1' -Tag '').Replace('Create it', 'Create it [independent]')
        (Get-Decision (Get-Plan @((Format-Task 'P1-T1' 'scripts/a.ps1'), $late))).code | Should -BeExactly 'TRIAL_TASK_NOT_ELIGIBLE'
    }

    It 'refuses each ineligible task position' {
        $a = Format-Task 'P1-T1' 'scripts/a.ps1'
        $b = Format-Task 'P1-T2' 'scripts/b.ps1'
        $c = Format-Task 'P1-T3' 'scripts/c.ps1'
        $cases = [ordered]@{
            'a checked task'             = Get-Decision (Get-Plan @($a, (Format-Task 'P1-T2' 'scripts/b.ps1' -State 'x')))
            'non-adjacent tasks'         = Get-Decision (Get-Plan @($a, $b, $c)) -TaskId 'P1-T1', 'P1-T3'
            'an unchecked earlier task'  = Get-Decision (Get-Plan @($a, $b, $c)) -TaskId 'P1-T2', 'P1-T3'
            'an unchecked earlier gate'  = Get-Decision (Get-Plan @('- [ ] [P1-T0] [phase-gate] Run the gate', $a, $b))
            'tasks of the final phase'   = Get-Decision (Get-Plan @($a, $b)) -TaskId 'P1-T2', 'P2-T1'
            'tasks of two middle phases' = Get-Decision (ConvertFrom-TaskTrialPlan -Text (@('### Phase 1 - A', $a, '### Phase 2 - B', (Format-Task 'P2-T1' 'scripts/b.ps1'), '### Phase 3 - F', '- [ ] [P3-T1] QA') -join "`n")) -TaskId 'P1-T1', 'P2-T1'
            'tasks of Phase 0'           = Get-Decision (ConvertFrom-TaskTrialPlan -Text (@('### Phase 0 - A', (Format-Task 'P0-T1' 'scripts/a.ps1'), (Format-Task 'P0-T2' 'scripts/b.ps1'), '### Phase 1 - F', '- [ ] [P1-T1] QA') -join "`n")) -TaskId 'P0-T1', 'P0-T2'
        }
        foreach ($case in $cases.Keys) { $cases[$case].code | Should -BeExactly 'TRIAL_TASK_NOT_ELIGIBLE' -Because $case }
    }

    It 'refuses a malformed Context block or a missing branch with TRIAL_INPUT_INVALID' {
        $a = Format-Task 'P1-T1' 'scripts/a.ps1'
        (Get-Decision (Get-Plan @($a, '- [ ] [P1-T2] [independent] Create `scripts/b.ps1`'))).code | Should -BeExactly 'TRIAL_INPUT_INVALID' -Because 'the block is missing'
        (Get-Decision (Get-Plan @($a, "- [ ] [P1-T2] [independent] Create it`n  - Context:`n    - Edit scripts/b.ps1"))).code | Should -BeExactly 'TRIAL_INPUT_INVALID' -Because 'the block is malformed'
        $plan = Get-Plan @($a, (Format-Task 'P1-T2' 'scripts/b.ps1'))
        foreach ($json in '{}', '{"branch":null}', '{"branch":""}', '{"branch":7}', '{"branch":"a b"}') {
            (Get-Decision $plan -Checkpoint (Get-Checkpoint $json)).code | Should -BeExactly 'TRIAL_INPUT_INVALID' -Because $json
        }
    }

    It 'refuses overlapping write sets' {
        $cases = [ordered]@{
            'the same file'           = Get-PairDecision 'scripts/a.ps1' 'scripts/a.ps1'
            'a folder with the file'  = Get-PairDecision 'scripts/tools/' 'scripts/tools/b.ps1'
            'a glob'                  = Get-PairDecision 'docs/*.md' 'docs/b.md'
            'a mirrored bundle copy'  = Get-PairDecision '.claude/hooks/a.ps1' 'extensions/drm-harness/resources/claude-customizations/.claude/hooks/a.ps1'
            'a mergeable path'        = Get-PairDecision 'src/a.csproj' 'src/a.csproj'
            'an append-only path'     = Get-PairDecision 'docs/CHANGELOG.md' 'docs/CHANGELOG.md'
            'a shared test'           = Get-Decision (Get-Plan @((Format-Task 'P1-T1' 'scripts/a.ps1' -Test 'tests/one.Tests.ps1'), (Format-Task 'P1-T2' 'scripts/b.ps1' -Test 'tests/one.Tests.ps1')))
            'a file named in a title' = Get-Decision (Get-Plan @((Format-Task 'P1-T1' 'scripts/a.ps1'), (Format-Task 'P1-T2' 'scripts/b.ps1').Replace('Create it', 'Create `scripts/a.ps1`')))
        }
        foreach ($case in $cases.Keys) { $cases[$case].code | Should -BeExactly 'TRIAL_SHARED_FILE' -Because $case }
    }

    It 'refuses a declared dependency in either direction' {
        (Get-PairDecision 'scripts/a.ps1' 'scripts/b.ps1' -FirstMatch 'scripts/b.ps1').code | Should -BeExactly 'TRIAL_DEPENDENCY'
        (Get-PairDecision 'scripts/a.ps1' 'scripts/b.ps1' -SecondMatch 'scripts/a.ps1').code | Should -BeExactly 'TRIAL_DEPENDENCY'
        (Get-PairDecision '.claude/hooks/a.ps1' 'scripts/b.ps1' -SecondMatch 'extensions/drm-harness/resources/claude-customizations/.claude/hooks/a.ps1').code | Should -BeExactly 'TRIAL_DEPENDENCY'
    }

    It 'refuses each shared output class' {
        $paths = [ordered]@{
            '.agents/skills/gen/SKILL.md'                                                        = 'generator source'
            'scripts/harness-generation/sources/rules/a.json'                                    = 'generator source'
            '.claude/skills/gen/SKILL.md'                                                        = 'generated target'
            '.claude/skills/gen/'                                                                = 'generated target'
            'extensions/drm-harness/resources/claude-customizations/.claude/skills/gen/SKILL.md' = 'generated target'
            'extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json'    = 'pack manifest'
            'extensions/drm-harness/resources/customizations/'                                   = 'pack manifest'
            'extensions/drm-harness/resources/custom*'                                           = 'pack manifest'
            'poetry.lock'                                                                        = 'shared surface'
            'config/shared.json'                                                                 = 'shared surface'
            'scripts/dev_tools/validate_plan.py'                                                 = 'shared surface'
            'config/'                                                                            = 'shared surface'
        }
        foreach ($path in $paths.Keys) {
            foreach ($decision in @((Get-PairDecision $path), (Get-PairDecision 'scripts/first.ps1' $path))) {
                $decision.code | Should -BeExactly 'TRIAL_SHARED_OUTPUT' -Because $path
                $decision.detail | Should -BeLike "*$($paths[$path])*"
            }
        }
        (Get-PairDecision '.claude/skills/native/SKILL.md').allowed | Should -BeTrue -Because 'a native file and its bundle copy are not generated'
    }

    It 'applies the production file limit at three and four' {
        (Get-PairDecision @('scripts/a.ps1', 'scripts/b.psm1', 'scripts/c.psd1')).allowed | Should -BeTrue
        $four = Get-PairDecision 'scripts/one.ps1' @('scripts/a.ps1', 'scripts/b.psm1', 'scripts/c.psd1', 'scripts/d.ps1')
        $four.code | Should -BeExactly 'TRIAL_FILE_LIMIT'
        $four.detail | Should -BeLike 'P1-T2: 4 PowerShell*'
        (Get-PairDecision @('.claude/hooks/a.ps1', 'scripts/b.ps1')).allowed | Should -BeTrue -Because 'two sources and one copy are three files'
        (Get-PairDecision @('.claude/hooks/a.ps1', '.claude/hooks/b.ps1')).code | Should -BeExactly 'TRIAL_FILE_LIMIT' -Because 'two sources and two copies are four files'
        (Get-PairDecision @('scripts/a.py', 'scripts/b.py', 'scripts/c.py', 'scripts/d.py')).code | Should -BeExactly 'TRIAL_FILE_LIMIT'
        (Get-PairDecision @('scripts/a.ps1', 'scripts/b.ps1', 'scripts/c.ps1', 'scripts/a.py', 'packages/p/tests/Get-X.ps1')).allowed | Should -BeTrue -Because 'each kind is counted on its own and tests are not counted'
        foreach ($open in 'scripts/tools/', 'scripts/tools/*.ps1', 'scripts/tools/**') { (Get-PairDecision $open).code | Should -BeExactly 'TRIAL_FILE_LIMIT' -Because $open }
        (Get-PairDecision 'docs/guides/').allowed | Should -BeTrue
    }

    It 'reports the first failing condition' {
        # Each task pair also has every later failure, so the code shows which condition is read first.
        $many = @('poetry.lock', '.claude/hooks/a.ps1', '.claude/hooks/b.ps1')
        $none = Get-Checkpoint '{}'
        $untagged = Get-Plan @((Format-Task 'P1-T1' $many -Tag ''), '- [ ] [P1-T2] Create `poetry.lock`')
        (Get-Decision $untagged -Checkpoint $none).code | Should -BeExactly 'TRIAL_INPUT_INVALID'
        (Get-Decision $untagged).code | Should -BeExactly 'TRIAL_TASK_NOT_ELIGIBLE'
        (Get-Decision (Get-Plan @((Format-Task 'P1-T1' $many), '- [ ] [P1-T2] [independent] Create `poetry.lock`'))).code | Should -BeExactly 'TRIAL_INPUT_INVALID'
        (Get-PairDecision $many @('poetry.lock', 'scripts/e.ps1') -FirstMatch 'scripts/e.ps1').code | Should -BeExactly 'TRIAL_SHARED_FILE'
        (Get-PairDecision $many 'scripts/e.ps1' -FirstMatch 'scripts/e.ps1').code | Should -BeExactly 'TRIAL_DEPENDENCY'
        (Get-PairDecision $many 'scripts/e.ps1').code | Should -BeExactly 'TRIAL_SHARED_OUTPUT'
    }

    Context 'normal slices' {
        BeforeAll {
            $script:SlicePlan = ConvertFrom-TaskTrialPlan -Text (@(
                    '### Phase 0 - B', '- [ ] [P0-T1] Record', '### Phase 1 - W', '- [x] [P1-T1] Merged trial task', '- [ ] [P1-T2] [expect-fail] Test', '- [ ] [P1-T3] [phase-gate] Gate', '### Phase 2 - F', '- [ ] [P2-T1] QA') -join "`n")
        }

        It 'accepts a normal slice list' {
            foreach ($list in @(, 'P0-T1'), @('P0-T1', 'P1-T2'), @('P0-T1', 'P1-T2', 'P1-T3')) {
                (Get-TaskTrialSliceDecision -Plan $script:SlicePlan -TaskId $list).allowed | Should -BeTrue -Because ($list -join '+')
            }
            foreach ($json in '{"parallel_tasks":true}', '{"routine_model":true}', '{"parallel_tasks":true,"routine_model":"x"}', '{"parallel_tasks":true,"routine_model":true}') {
                (Get-TaskTrialFlagDecision -Checkpoint (Get-Checkpoint "{`"task_trials`":$json}") -Trial any).allowed | Should -BeTrue -Because $json
            }
        }

        It 'refuses each invalid slice list' {
            $cases = [ordered]@{
                'an omitted task'    = @('P0-T1', 'P1-T3')
                'a wrong order'      = @('P1-T2', 'P0-T1')
                'an unknown task'    = @('P0-T1', 'P7-T1')
                'a checked task'     = @('P0-T1', 'P1-T1')
                'a later start'      = @(, 'P1-T2')
                'a repeated task'    = @('P0-T1', 'P0-T1')
                'a final-phase task' = @('P0-T1', 'P1-T2', 'P1-T3', 'P2-T1')
            }
            foreach ($case in $cases.Keys) {
                (Get-TaskTrialSliceDecision -Plan $script:SlicePlan -TaskId $cases[$case]).code | Should -BeExactly 'TRIAL_TASK_NOT_ELIGIBLE' -Because $case
            }
        }

        It 'refuses a slice without an enabled trial or supported run' {
            (Get-TaskTrialFlagDecision -Checkpoint (Get-Checkpoint '{"task_trials":{"parallel_tasks":false,"routine_model":false}}') -Trial any).code | Should -BeExactly 'TRIAL_OFF'
            (Get-TaskTrialFlagDecision -Checkpoint (Get-Checkpoint '{"task_trials":{"parallel_tasks":false,"routine_model":"true"}}') -Trial any).code | Should -BeExactly 'TRIAL_FLAG_INVALID'
            (Get-TaskTrialRunDecision -Checkpoint (Get-Checkpoint $script:ReadyJson.Replace('"route_id":"large"', '"route_id":"small"')) -Item '/w' -PlanPath '/w/.dev/active/7-x/plan.md').code | Should -BeExactly 'TRIAL_RUN_NOT_SUPPORTED'
        }
    }
}
