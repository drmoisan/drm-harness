#Requires -Version 7.0
Set-StrictMode -Version Latest

<#
.SYNOPSIS
    Contract test for the CI-baseline and concurrent-gate wording of issue #1334.
.DESCRIPTION
    Each row names one behavior of the spec (A1 to A7, B1 to B8, or C), one surface, the heading that scopes
    it, and phrases that section must hold. Text is compared after whitespace is folded. Bundle copies are
    not read here, because the parity tests hold them equal to these files. The suite writes nothing.
#>

BeforeDiscovery {
    $contract = @('.claude/skills/atomic-plan-contract/SKILL.md', '.agents/skills/atomic-plan-contract/SKILL.md')
    $executor = @('scripts/harness-generation/sources/agents/atomic-executor.md', '.claude/agents/atomic-executor.md', '.codex/agents/atomic-executor.toml')
    $orchestrate = @('.claude/skills/orchestrate/SKILL.md')
    $review = @('.claude/skills/feature-review-workflow/SKILL.md', '.agents/skills/feature-review-workflow/SKILL.md')
    $evidence = @('.agents/skills/evidence-and-timestamp-conventions/SKILL.md', '.claude/skills/evidence-and-timestamp-conventions/SKILL.md')
    $brief = @('.agents/skills/execution-environment/SKILL.md', '.claude/skills/execution-environment/SKILL.md')
    $phase0 = '## Phase 0 Requirements'
    $s9 = 'Runtime-tier coverage gate (issue #1244):'
    $script:BaselineRow = @(
        @{ Rule = 'A1'; File = $contract; Heading = $phase0; Token = @('`Invoke-TestCadence.ps1 baseline` reports it', '`ci-merge-base` evidence is the baseline', '`local-fallback` requires one local run with the reason code recorded') }
        @{ Rule = 'A1'; File = $executor; Heading = '## Toolchain Commands'; Token = @('its `ci-merge-base` evidence from `Invoke-TestCadence.ps1 baseline`', 'one local run of its gate, with the reason recorded') }
        @{ Rule = 'A1'; File = $brief; Heading = '## Runtime-Tiered Test Cadence'; Token = @('At CURRENT the `Phase 0 baseline` of `pester` and `pytest` is the CI merge-base evidence when it is usable') }
        @{ Rule = 'A2'; File = $contract; Heading = $phase0; Token = @('`jest`, `jest-extension`, and `bats` keep the local run') }
        @{ Rule = 'A3'; File = $contract; Heading = $phase0; Token = @('the final gate judges a drop only against a local baseline', 'The final gate always requires zero failing tests, the thresholds, and tests for new behavior') }
        @{ Rule = 'A3'; File = $executor; Heading = '## Toolchain Commands'; Token = @('requires zero failing tests, the thresholds, and tests for new behavior', 'against a CI baseline it judges no drop') }
        @{ Rule = 'A3'; File = $review; Heading = '### Review artifact templates'; Token = @('S9 judges a drop by comparing CI with CI', 'a local figure below the CI figure is not a finding; the thresholds still apply') }
        @{ Rule = 'A4'; File = $contract; Heading = $phase0; Token = @('at CURRENT, S9 compares CI with CI for a CI baseline', 'no new failing test and no per-file or repo-wide coverage drop') }
        @{ Rule = 'A4'; File = $orchestrate; Heading = $s9; Token = @('records T6 for a suite', 'records CURRENT for a suite whose `evidence/baseline/` record has the source `ci-merge-base`', 'recorded in `ci_gate`', 'records step9_status as passed only when the compare command exits 0') }
        @{ Rule = 'A5'; File = $orchestrate; Heading = $s9; Token = @('When compare exits 1 and `origin/main` is ahead of the recorded merge base, first sync main, read the baseline for the new merge base, and compare the new PR run', 'the drop is a finding if it remains', 'has no usable CI baseline, the original result stands') }
        @{ Rule = 'A6'; File = $orchestrate; Heading = $s9; Token = @('because the head is docs-only', 'the newest run with a successful `CI full run` job at an ancestor', 'whose diff to the head lists only feature-folder paths') }
        @{ Rule = 'A7'; File = $contract; Heading = $phase0; Token = @('an orchestration without the S9 comparison (a Codex run, a `child_ci: integration_only` child, or a fast-mode child)') }
        @{ Rule = 'C'; File = $contract; Heading = $phase0; Token = @('and the elapsed seconds') }
        @{ Rule = 'C'; File = $evidence; Heading = '### Baseline Evidence Output Summary (Required)'; Token = @('For a suite whose baseline is read from CI', '`Duration seconds:`, the elapsed whole seconds from the clock') }
    ) | ForEach-Object { foreach ($path in $_.File) { @{ Rule = $_.Rule; File = $path; Heading = $_.Heading; Token = $_.Token } } }
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path -LiteralPath (Join-Path -Path $PSScriptRoot -ChildPath '../../..')).ProviderPath

    function Get-CbgScope {
        <#
        .SYNOPSIS
            Returns the section under a heading, or the one paragraph that starts with a label, with whitespace folded.
        #>
        [CmdletBinding()]
        [OutputType([string])]
        param([Parameter(Mandatory = $true)][string] $File, [Parameter(Mandatory = $true)][string] $Heading)

        $lines = (Get-Content -Raw -LiteralPath (Join-Path -Path $script:RepoRoot -ChildPath $File)).Replace("`r`n", "`n").Split("`n")
        if (-not $Heading.StartsWith('#')) {
            $scope = @($lines | Where-Object { $_.StartsWith($Heading, [System.StringComparison]::Ordinal) })
        } else {
            $level = $Heading.IndexOf(' ')
            $inside = $false
            $scope = @(foreach ($line in $lines) {
                    if ($line.TrimEnd() -ceq $Heading) { $inside = $true; continue }
                    if ($inside -and $line -cmatch "^#{1,$level} ") { break }
                    if ($inside) { $line }
                })
        }
        $scope.Count | Should -BeGreaterThan 0 -Because "$File holds '$Heading'"
        return (($scope -join ' ') -replace '\s+', ' ')
    }
}

Describe 'CI baseline wording (issue #1334)' {
    It 'CBG-WORDING-BASELINE <Rule> [<File>] states the rule under <Heading>' -ForEach $script:BaselineRow {
        # Act
        $scope = Get-CbgScope -File $File -Heading $Heading

        # Assert
        foreach ($phrase in $Token) { $scope.Contains($phrase, [System.StringComparison]::Ordinal) | Should -BeTrue -Because "$Rule needs '$phrase' under '$Heading' of $File" }
    }

    It 'CBG-WORDING-BASELINE covers A1 to A7 and C' -ForEach @(@{ Rules = @($script:BaselineRow | ForEach-Object { $_.Rule } | Sort-Object -Unique) }) {
        $Rules | Should -Be @('A1', 'A2', 'A3', 'A4', 'A5', 'A6', 'A7', 'C')
    }
}
