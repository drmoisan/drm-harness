<#
.SYNOPSIS
    Tests of the Trial B rule of scripts/dev-tools/TaskTrial.psm1 (issue #1337). The signal cases
    come from the repository routing catalog.
#>

Describe 'TaskTrial routine rules' {
    BeforeAll {
        $script:Repo = Join-Path $PSScriptRoot '../../..'
        Import-Module (Join-Path $script:Repo 'scripts/dev-tools/TaskTrialPlan.psm1') -Force
        Import-Module (Join-Path $script:Repo 'scripts/dev-tools/TaskTrial.psm1') -Force
        function Read-Config([string] $Path) { ConvertFrom-Json -InputObject (Get-Content -Raw -LiteralPath (Join-Path $script:Repo $Path)) }
        $script:Routing = Read-Config 'config/orchestration-routing.json'
        $script:Matrix = Read-Config 'config/harness-parity-matrix.json'
        $script:Blast = Read-Config 'config/blast-radius.json'
        $script:Catalog = @($script:Routing.model_policy.complexity.signals)
        $script:Copy = 'extensions/drm-harness/resources/claude-customizations/.claude/skills/orchestrate/SKILL.md'

        # A checkpoint with every catalog signal recorded as false for P1-T1.
        function Get-Checkpoint([string] $Model = 'opus', [string] $Policy = 'available') {
            $signals = [ordered]@{}
            foreach ($signal in $script:Catalog) { $signals[$signal.name] = $false }
            [ordered]@{
                branch                 = 'feature/x-7'
                task_trials            = [ordered]@{ routine_model = $true; trial_branches = @(); task_signals = [ordered]@{ 'P1-T1' = $signals } }
                model_routing_receipts = @(
                    [ordered]@{ agent = 'atomic-executor'; phase = 'S5_atomic_execution'; model = 'haiku'; fable_policy = 'disabled'; complexity_band = 'C1' }
                    [ordered]@{ agent = 'atomic-executor'; phase = 'S5_atomic_execution'; model = $Model; fable_policy = $Policy; complexity_band = 'C3' }
                    [ordered]@{ agent = 'atomic-executor'; phase = 'S5_atomic_execution:P0-T1'; model = 'haiku'; fable_policy = 'available'; complexity_band = 'C1' }
                    [ordered]@{ agent = 'feature-review'; phase = 'S5_atomic_execution'; model = 'haiku'; fable_policy = 'available'; complexity_band = 'C1' })
            }
        }
        function Get-Plan([string[]] $Line, [string] $Tag = '', [string] $State = ' ', [string[]] $Before = @(), [string] $Phase = '1') {
            ConvertFrom-TaskTrialPlan -Text ((@('### Phase 0 - B', '- [x] [P0-T9] Record', "### Phase $Phase - W") + $Before + @("- [$State] [P$Phase-T1] ${Tag}Describe it") + $Line + @('### Phase 2 - F', '- [ ] [P2-T9] QA')) -join "`n")
        }
        # The decision for P1-T1; the checkpoint makes a JSON round trip so that its types are the real ones.
        function Get-Decision([object] $Plan, [object] $Checkpoint = (Get-Checkpoint), [string[]] $TaskId = @('P1-T1')) {
            Get-TaskTrialRoutineDecision -Plan $Plan -TaskId $TaskId -Checkpoint (ConvertFrom-Json (ConvertTo-Json $Checkpoint -Depth 9)) -Routing $script:Routing -Matrix $script:Matrix -BlastRadiusConfig $script:Blast -FeatureFolder '.dev/active/7-x'
        }
        $script:DocLines = @('  - Context:', '    - Edit: `docs/guide.md` | `## Use`', '    - Test: `tests/docs.Tests.ps1` | `it`')
    }

    It 'accepts a documentation task' {
        $decision = Get-Decision (Get-Plan $script:DocLines)
        $decision.code | Should -BeNullOrEmpty -Because $decision.detail
        $decision.allowed | Should -BeTrue
        $decision.tasks[0].model | Should -BeExactly 'haiku'
        $decision.tasks[0].band | Should -BeExactly 'C1'
        $decision.tasks[0].branch | Should -BeNullOrEmpty
        $decision.tasks[0].write_set -join '|' | Should -BeExactly 'docs/guide.md|tests/docs.Tests.ps1'
        (Get-Decision (Get-Plan '  - Edits `docs/guide.md` and `README.md`.')).allowed | Should -BeTrue -Because 'a documentation task needs no Context block'
    }

    It 'accepts a bundle copy with the repository configuration' {
        $lines = @('  - Context:', "    - Edit: ``$script:Copy`` | ``## Task``", '    - Match: `.claude/skills/orchestrate/SKILL.md` | `## Task`', '    - Test: `tests/t.Tests.ps1` | `it`')
        $decision = Get-Decision (Get-Plan $lines)
        $decision.code | Should -BeNullOrEmpty -Because $decision.detail
        $decision.tasks[0].write_set | Should -Contain $script:Copy
        $unnamed = $lines | Where-Object { $_ -notlike '*Match*' }
        (Get-Decision (Get-Plan $unnamed)).code | Should -BeExactly 'TRIAL_NOT_ROUTINE' -Because 'the source is not named in a Match row'
    }

    It 'applies routine eligibility and the group exception' {
        $plans = [ordered]@{
            'a checked task'            = Get-Plan $script:DocLines -State 'x'
            'a phase gate'              = Get-Plan $script:DocLines -Tag '[phase-gate] '
            'an expect-fail task'       = Get-Plan $script:DocLines -Tag '[expect-fail] '
            'an unchecked earlier task' = Get-Plan $script:DocLines -Before '- [ ] [P1-T0] Create it'
        }
        foreach ($case in $plans.Keys) { (Get-Decision $plans[$case]).code | Should -BeExactly 'TRIAL_TASK_NOT_ELIGIBLE' -Because $case }
        $plan = Get-Plan $script:DocLines
        foreach ($ids in @(, 'P2-T9'), @(, 'P7-T7'), @('P1-T1', 'P2-T9')) { (Get-Decision $plan -TaskId $ids).code | Should -BeExactly 'TRIAL_TASK_NOT_ELIGIBLE' -Because ($ids -join '+') }
        $zero = ConvertFrom-TaskTrialPlan -Text (@('### Phase 0 - B', '- [ ] [P0-T1] Edit `docs/a.md`', '### Phase 1 - F', '- [ ] [P1-T1] QA') -join "`n")
        (Get-Decision $zero -TaskId 'P0-T1').code | Should -BeExactly 'TRIAL_TASK_NOT_ELIGIBLE'

        $pair = Get-Plan $script:DocLines -Before '- [ ] [P1-T0] Create it'
        $checkpoint = Get-Checkpoint
        $checkpoint.task_trials.trial_branches = @('feature/x-7-trial-P1-T0', 'feature/x-7-trial-P1-T1')
        $decision = Get-Decision $pair $checkpoint
        $decision.allowed | Should -BeTrue -Because $decision.detail
        $decision.tasks[0].branch | Should -BeExactly 'feature/x-7-trial-P1-T1'
        foreach ($listed in @(, 'feature/x-7-trial-P1-T0'), @(, 'feature/x-7-trial-P1-T1')) {
            $checkpoint.task_trials.trial_branches = $listed
            (Get-Decision $pair $checkpoint).code | Should -BeExactly 'TRIAL_TASK_NOT_ELIGIBLE' -Because "only $listed is listed"
        }
        $outside = Get-Plan $script:DocLines -Before @('- [ ] [P1-T8] Other', '- [ ] [P1-T0] Create it')
        $checkpoint.task_trials.trial_branches = @('feature/x-7-trial-P1-T0', 'feature/x-7-trial-P1-T1')
        (Get-Decision $outside $checkpoint).code | Should -BeExactly 'TRIAL_TASK_NOT_ELIGIBLE' -Because 'P1-T8 is not in the group'
    }

    It 'refuses invalid task signals' {
        $plan = Get-Plan $script:DocLines
        $name = $script:Catalog[-1].name
        $change = [ordered]@{
            'a missing signal'      = { param($s) $s.Remove($name) }
            'an extra signal'       = { param($s) $s['extra'] = $false }
            'a case-variant signal' = { param($s) $s.Remove($name); $s[$name.ToUpperInvariant()] = $false }
            'a string'              = { param($s) $s[$name] = 'false' }
            'a number'              = { param($s) $s[$name] = 0 }
            'null'                  = { param($s) $s[$name] = $null }
        }
        foreach ($case in $change.Keys) {
            $checkpoint = Get-Checkpoint
            & $change[$case] $checkpoint.task_trials.task_signals['P1-T1']
            (Get-Decision $plan $checkpoint).code | Should -BeExactly 'TRIAL_SIGNALS_INVALID' -Because $case
        }
        foreach ($value in $null, 'x', @(), @{ 'P1-T2' = @{} }) {
            $checkpoint = Get-Checkpoint
            $checkpoint.task_trials.task_signals = $value
            (Get-Decision $plan $checkpoint).code | Should -BeExactly 'TRIAL_SIGNALS_INVALID'
        }
    }

    It 'refuses each catalog floor signal' {
        $plan = Get-Plan $script:DocLines
        $floor = @($script:Catalog | Where-Object { $_.floor })
        $floor.Count | Should -BeGreaterThan 0
        foreach ($signal in $script:Catalog) {
            $checkpoint = Get-Checkpoint
            $checkpoint.task_trials.task_signals['P1-T1'][$signal.name] = $true
            $decision = Get-Decision $plan $checkpoint
            if ($signal.floor) {
                $decision.code | Should -BeExactly 'TRIAL_FLOOR_SIGNAL' -Because $signal.name
                $decision.detail | Should -BeLike "*$($signal.name)*"
            } else {
                $decision.allowed | Should -BeTrue -Because $signal.name
            }
        }
    }

    It 'refuses a task that is not routine' {
        $edit = { param([string[]] $Path) @('  - Context:') + @($Path | ForEach-Object { "    - Edit: ``$_`` | ``x``" }) + '    - Test: `tests/t.Tests.ps1` | `it`' }
        $cases = [ordered]@{
            'a code task'                   = & $edit 'scripts/a.ps1'
            'a mixed task'                  = & $edit @('docs/a.md', 'scripts/a.ps1')
            'a skill document'              = & $edit '.claude/skills/orchestrate/SKILL.md'
            'a Codex skill document'        = & $edit '.agents/skills/a/SKILL.md'
            'a Copilot document'            = & $edit '.github/copilot-instructions.md'
            'a bundled document'            = & $edit 'extensions/drm-harness/resources/templates/a.md'
            'a generation source document'  = & $edit 'scripts/harness-generation/sources/a.md'
            'a documentation folder'        = & $edit 'docs/guides/'
            'no path'                       = '  - Behavior: none'
            'documentation and a copy'      = @('  - Context:', '    - Edit: `docs/a.md` | `x`', "    - Edit: ``$script:Copy`` | ``x``", '    - Match: `.claude/skills/orchestrate/SKILL.md` | `x`', '    - Test: `tests/t.Tests.ps1` | `it`')
            'a task that writes only tests' = @('  - Context:', '    - Edit: `tests/t.Tests.ps1` | `it`', '    - Test: `tests/t.Tests.ps1` | `it`')
        }
        foreach ($case in $cases.Keys) { (Get-Decision (Get-Plan $cases[$case])).code | Should -BeExactly 'TRIAL_NOT_ROUTINE' -Because $case }
    }

    It 'refuses a malformed Context block' {
        (Get-Decision (Get-Plan @('  - Context:', '    - Test: `tests/t.Tests.ps1` | `it`'))).code | Should -BeExactly 'TRIAL_INPUT_INVALID'
    }

    It 'refuses a routine task with a shared output' {
        $generated = '.claude/skills/execution-environment/SKILL.md'
        $lines = @('  - Context:', "    - Edit: ``extensions/drm-harness/resources/claude-customizations/$generated`` | ``x``", "    - Match: ``$generated`` | ``x``", '    - Test: `tests/t.Tests.ps1` | `it`')
        (Get-Decision (Get-Plan $lines)).code | Should -BeExactly 'TRIAL_SHARED_OUTPUT'
    }

    It 'refuses a model that is not faster' {
        $plan = Get-Plan $script:DocLines
        (Get-Decision $plan (Get-Checkpoint -Model 'haiku')).code | Should -BeExactly 'TRIAL_NOT_ROUTINE' -Because 'the models are equal'
        (Get-Decision $plan (Get-Checkpoint -Model 'sonnet')).allowed | Should -BeTrue
        # With the tier order reversed, the resolved model is the slowest one.
        $reversed = ConvertFrom-Json (ConvertTo-Json $script:Routing -Depth 20)
        [array]::Reverse($reversed.model_policy.tier_order)
        $arguments = @{ Plan = $plan; TaskId = 'P1-T1'; Checkpoint = ConvertFrom-Json (ConvertTo-Json (Get-Checkpoint) -Depth 9); Routing = $reversed; Matrix = $script:Matrix; BlastRadiusConfig = $script:Blast; FeatureFolder = '.dev/active/7-x' }
        $slower = Get-TaskTrialRoutineDecision @arguments
        $slower.code | Should -BeExactly 'TRIAL_NOT_ROUTINE'
        $slower.detail | Should -BeLike '*haiku is not faster than the normal model opus*'
    }

    It 'refuses when the S5 receipt is missing' {
        $plan = Get-Plan $script:DocLines
        $none = Get-Checkpoint
        $none.model_routing_receipts = @($none.model_routing_receipts[2], $none.model_routing_receipts[3])
        $checkpoints = [ordered]@{ 'no S5 receipt' = $none; 'an unknown model' = Get-Checkpoint -Model 'other'; 'an unknown policy' = Get-Checkpoint -Policy 'x' }
        $checkpoints['no receipts'] = Get-Checkpoint
        $checkpoints['no receipts'].Remove('model_routing_receipts')
        foreach ($case in $checkpoints.Keys) { (Get-Decision $plan $checkpoints[$case]).code | Should -BeExactly 'TRIAL_INPUT_INVALID' -Because $case }
    }

    It 'refuses a routing catalog without signals' {
        $arguments = @{ Plan = Get-Plan $script:DocLines; TaskId = 'P1-T1'; Checkpoint = ConvertFrom-Json (ConvertTo-Json (Get-Checkpoint) -Depth 9); Matrix = $script:Matrix; BlastRadiusConfig = $script:Blast; FeatureFolder = '.dev/active/7-x' }
        (Get-TaskTrialRoutineDecision @arguments -Routing (ConvertFrom-Json '{}')).code | Should -BeExactly 'TRIAL_INPUT_INVALID'
    }
}
