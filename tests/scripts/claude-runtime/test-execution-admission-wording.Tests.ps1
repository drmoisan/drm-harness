#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Text contract of the CPU-cost admission of the machine test-suite lock (issue #1339).

.DESCRIPTION
    Reads committed files in place: every copy of the two skills, the launcher, the helpers, and the two
    hooks. Whitespace runs are collapsed before a phrase is compared. The suite writes nothing.
#>

BeforeDiscovery {
    $claude = 'extensions/drm-harness/resources/claude-customizations'
    $codex = 'extensions/drm-harness/resources/codex-and-agents-customizations'
    $skillRoots = @('.agents/skills', '.claude/skills', "$claude/.claude/skills", "$codex/.agents/skills")
    $hookRoots = @('.claude/hooks', '.codex/hooks', "$claude/.claude/hooks", "$codex/.codex/hooks")
    $script:PolicySkills = @($skillRoots | ForEach-Object { @{ Path = "$_/test-execution-policy/SKILL.md" } })
    $script:Launchers = @($skillRoots | ForEach-Object { @{ Path = "$_/test-execution-policy/scripts/Invoke-TestSuite.ps1" } })
    $script:Hooks = @($hookRoots | ForEach-Object { @{ Path = "$_/enforce-test-execution-policy.ps1"; Id = if ($_ -like '*.codex*') { 'TEXT-WORKER-TOKEN-CODEX-HOOK' } else { 'TEXT-WORKER-TOKEN-CLAUDE-HOOK' } } })
    $script:DecisionHelpers = @($hookRoots | ForEach-Object { @{ Path = "$_/test-execution-lock-decision.ps1" } })
    $others = @($skillRoots | ForEach-Object { @{ Path = "$_/execution-environment/SKILL.md" } }) +
    @(foreach ($root in $hookRoots) { foreach ($name in 'test-execution-lock.ps1', 'test-execution-policy.ps1') { @{ Path = "$root/$name" } } })
    $script:ChangedFiles = @($script:PolicySkills + $script:Launchers + $script:Hooks + $script:DecisionHelpers + $others)
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path

    function Get-AdmissionText {
        # The text of a repository file with every whitespace run collapsed to one space.
        param([Parameter(Mandatory)][string] $Path)
        return ((Get-Content -LiteralPath (Join-Path $script:RepoRoot $Path) -Raw) -replace '\s+', ' ')
    }

    function Get-AdmissionSection {
        # The body of a level-two section, with whitespace collapsed.
        param([Parameter(Mandatory)][string] $Path, [Parameter(Mandatory)][string] $Heading)
        $text = Get-Content -LiteralPath (Join-Path $script:RepoRoot $Path) -Raw
        return ([regex]::Match($text, "(?ms)^## $([regex]::Escape($Heading))\s*`$(.*?)(?=^## |\z)").Groups[1].Value -replace '\s+', ' ')
    }
}

Describe 'superseded lock text (issue #1339)' {
    It 'TEXT-NO-SINGLE-SUITE-CLAIM: <Path> does not say that one suite runs at a time' -ForEach $script:ChangedFiles {
        # Act
        $text = Get-AdmissionText -Path $Path

        # Assert
        foreach ($phrase in 'at most one suite runs', 'one suite at a time per machine', 'one suite per machine', 'serializes suites', 'the second launcher waits and exits 75') {
            $text.Contains($phrase, [System.StringComparison]::OrdinalIgnoreCase) | Should -BeFalse -Because "'$phrase' is superseded"
        }
    }
}

Describe 'lock messages (issue #1339)' {
    It 'TEXT-TIMEOUT-LINE: <Path> holds the timeout line of the specification' -ForEach $script:DecisionHelpers {
        (Get-AdmissionText -Path $Path).Contains('"TEST_EXECUTION_QUEUE_TIMEOUT: the machine test-suite lock had no room for this run; held by $HolderDescription; waited $WaitedMilliseconds ms; retry later."') | Should -BeTrue
    }

    It 'TEXT-WORKER-TOKEN-LAUNCHER: <Path> keeps the prefix, the token, and the refusal' -ForEach $script:Launchers {
        (Get-AdmissionText -Path $Path).Contains('TEST_EXECUTION_POLICY_BLOCKED: worker-reduction token ''$workerToken'' is not allowed for the $runner runner; the machine test-suite lock admits suites by CPU cost') | Should -BeTrue
    }

    It '<Id>: <Path> keeps the prefix, the token, and the refusal' -ForEach $script:Hooks {
        (Get-AdmissionText -Path $Path).Contains('TEST_EXECUTION_POLICY_BLOCKED: worker-reduction token ''$token'' is not allowed (test-execution policy); the machine test-suite lock admits suites by CPU cost') | Should -BeTrue
    }
}

Describe 'admission text of <Path> (issue #1339)' -ForEach $script:PolicySkills {
    It 'TEXT-CONFIG-KEYS: the configuration table states the range, default, and meaning of the three keys' {
        # Act
        $section = Get-AdmissionSection -Path $Path -Heading 'Configuration'

        # Assert
        foreach ($phrase in @(
                '| `machineLock.cpuBudgetPercent` | integer | `80` | 0 to 100 inclusive;'
                '| `suites.<name>.cpuPercent.full` | integer | `100` | 1 to 100 inclusive;'
                '| `suites.<name>.cpuPercent.selection` | integer | the value of `full` | 1 to 100 inclusive;'
                'pester: the cost of one selected test file, multiplied by the number of files, up to `full`, when there are fewer files than Pester workers |'
            )) {
            $section.Contains($phrase) | Should -BeTrue -Because "'$phrase' is part of the configuration table"
        }
    }

    It 'TEXT-LOCK-SECTION: the lock section names the four state files, the output key, and the reservation times' {
        # Act
        $section = Get-AdmissionSection -Path $Path -Heading 'Machine Test-Suite Lock'

        # Assert
        foreach ($phrase in '`test-suite.lock`', '`admission.lock`', '`run.<guid>.json`', '`wait.<hash>.json`', 'output key, which is the worktree root plus the `runner`', '5 minutes', '60 seconds', '30 minutes') {
            $section.Contains($phrase) | Should -BeTrue -Because "'$phrase' is part of the lock contract"
        }
    }

    It 'TEXT-LOCK-DIRECTORY: the lock section names the directory and says that XDG_STATE_HOME is not read' {
        # Act
        $section = Get-AdmissionSection -Path $Path -Heading 'Machine Test-Suite Lock'

        # Assert
        $section.Contains('`$HOME/.local/state` joined with `drm-copilot/test-execution`') | Should -BeTrue
        $section.Contains('`XDG_STATE_HOME` and `XDG_RUNTIME_DIR` are not read') | Should -BeTrue
    }
}
