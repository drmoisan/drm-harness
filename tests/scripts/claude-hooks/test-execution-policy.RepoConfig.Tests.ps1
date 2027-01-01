#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Contract tests for the committed config/test-execution-policy.json and the pytest lane
    markers in pyproject.toml (issue #1158), and for its CPU costs and budget (issue #1339).

.DESCRIPTION
    Reads only committed repository files. The policy helper validates the configuration,
    and the lane classifier confirms that the repository's integration-named test files are
    integration-lane names under the committed suffixes.
#>

Describe 'committed test-execution policy configuration (issue #1158)' {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        . (Join-Path $script:RepoRoot '.claude/hooks/test-execution-policy.ps1')
        $script:ConfigPath = Join-Path $script:RepoRoot 'config/test-execution-policy.json'
        $script:ConfigText = Get-Content -LiteralPath $script:ConfigPath -Raw
        $script:Policy = Get-TestExecutionPolicy -ReadText { $script:ConfigText }
    }

    It 'validates with no error' {
        # Arrange
        $document = ConvertFrom-Json -InputObject $script:ConfigText -AsHashtable

        # Act
        $errors = @(Test-TestExecutionPolicyDocument -Document $document)

        # Assert
        $errors.Count | Should -Be 0 -Because ($errors -join '; ')
    }

    It 'writes the version line exactly once' {
        # Act
        $lines = @(Get-Content -LiteralPath $script:ConfigPath | Where-Object { $_.Trim() -ceq '"version": 1,' })

        # Assert
        $lines.Count | Should -Be 1
    }

    It 'defines the jest-extension and bats suites' {
        # Act
        $jest = $script:Policy['suites']['jest-extension']
        $bats = $script:Policy['suites']['bats']

        # Assert
        $jest['workingDirectory'] | Should -BeExactly 'extensions/drm-harness'
        ($jest['command'] -join ' ') | Should -BeExactly 'node run-jest.cjs'
        $jest['runner'] | Should -BeExactly 'jest'
        ($bats['command'] -join ' ') | Should -BeExactly 'bash scripts/bash/shell-qc.sh test'
        $bats['runner'] | Should -BeExactly 'bats'
    }

    It 'classifies <Name> as an integration-lane name' -ForEach @(
        @{ Name = 'extensions/drm-harness/test/lib/pr-context/collector-integration.test.ts'; Runner = 'jest' }
        @{ Name = 'tests/scripts/claude-lib/docs/DocsCompleteIntegration.Tests.ps1'; Runner = 'pester' }
        @{ Name = 'tests/scripts/claude-lib/docs/DocsReferenceIntegration.Tests.ps1'; Runner = 'pester' }
        @{ Name = 'tests/scripts/codex-hooks/codex-pretooluse-integration.Tests.ps1'; Runner = 'pester' }
        @{ Name = 'tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.Integration.Tests.ps1'; Runner = 'pester' }
        @{ Name = 'tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Integration.Tests.ps1'; Runner = 'pester' }
        @{ Name = 'tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Integration.Tests.ps1'; Runner = 'pester' }
        @{ Name = 'tests/scripts/codex-hooks/hook-dispatch.Integration.Tests.ps1'; Runner = 'pester' }
        @{ Name = 'tests/scripts/dev-tools/Measure-HookProcessCost.Integration.Tests.ps1'; Runner = 'pester' }
    ) {
        # Act
        $lane = Get-TestExecutionLaneSelection -Policy $script:Policy -Runner $Runner -ArgumentList @($Name)

        # Assert
        $lane | Should -Be 'integration'
    }

    It 'registers the integration and golden markers in pyproject.toml' {
        # Arrange
        $text = Get-Content -LiteralPath (Join-Path $script:RepoRoot 'pyproject.toml') -Raw
        $section = [regex]::Match($text, '(?ms)^\[tool\.pytest\.ini_options\]\s*$(.*?)(?=^\[)').Groups[1].Value
        $markers = [regex]::Match($section, '(?ms)^markers\s*=\s*\[(.*?)\]').Groups[1].Value
        $entries = @([regex]::Matches($markers, '"([^"]*)"') | ForEach-Object { $_.Groups[1].Value })

        # Act / Assert
        @($entries | Where-Object { $_.StartsWith('integration:') }).Count | Should -Be 1
        @($entries | Where-Object { $_.StartsWith('golden:') }).Count | Should -Be 1
    }

    Context 'declared CPU costs and budget (issue #1339)' {
        # The values are the ones recorded in the newest cost-measurements evidence of the feature.
        BeforeAll {
            . (Join-Path $script:RepoRoot '.claude/hooks/test-execution-lock-decision.ps1')
            $script:Budget = $script:Policy['machineLock']['cpuBudgetPercent']

            function Get-RepoCost {
                # The cost of one run on 8 logical CPUs with the committed values.
                param([string] $Suite, [string[]] $ArgumentList = @())
                $entry = $script:Policy['suites'][$Suite]
                return Get-TestExecutionCpuPercent -Runner $entry['runner'] -ArgumentList $ArgumentList -CpuPercent $entry['cpuPercent'] -LogicalProcessorCount 8
            }

            function Get-RepoRun {
                param([string] $Worktree, [int] $Cost)
                $now = [datetime]::new(2026, 12, 31, 12, 0, 0, [System.DateTimeKind]::Utc)
                return [pscustomobject]@{ Readable = $true; Hash = $Worktree; OutputKey = "pester|/work/$Worktree"; CpuPercent = $Cost; BudgetPercent = $script:Budget; FirstSeenUtc = $now; LastSeenUtc = $now }
            }
        }

        It 'REPO-BUDGET: the budget is the derived value' {
            # Act / Assert
            $script:Budget | Should -Be 80
        }

        It 'REPO-COSTS: <Suite> declares full <Full>' -ForEach @(
            @{ Suite = 'pester'; Full = 65 }
            @{ Suite = 'pytest'; Full = 75 }
            @{ Suite = 'jest'; Full = 80 }
            @{ Suite = 'jest-extension'; Full = 90 }
            @{ Suite = 'bats'; Full = 10 }
        ) {
            # Act / Assert
            $script:Policy['suites'][$Suite]['cpuPercent']['full'] | Should -Be $Full
        }

        It 'REPO-COSTS: pester declares selection 15' {
            # Act / Assert
            $script:Policy['suites']['pester']['cpuPercent']['selection'] | Should -Be 15
        }

        It 'REPO-UNMEASURED-UNDECLARED: a suite or scope without a measured value has no key' {
            # Act
            $declared = @($script:Policy['suites'].Keys | ForEach-Object { $name = $_; $cost = $script:Policy['suites'][$name]['cpuPercent']; if ($cost) { $cost.Keys | ForEach-Object { "$name.$_" } } } | Sort-Object)

            # Assert
            ($declared -join ' ') | Should -BeExactly ((@('bats.full', 'jest-extension.full', 'jest.full', 'pester.full', 'pester.selection', 'pytest.full') | Sort-Object) -join ' ')
        }

        It 'REPO-MULTIPLE-OF-FIVE: the budget and every declared cost are multiples of 5' {
            # Act
            $values = @($script:Budget) + @($script:Policy['suites'].Values | ForEach-Object { if ($_['cpuPercent']) { $_['cpuPercent'].Values } })

            # Assert
            $values.Count | Should -Be 7
            @($values | Where-Object { $_ % 5 -ne 0 }).Count | Should -Be 0
        }

        It 'REPO-DECISION-MATCHES-SUM: <Name> is admitted beside a full pester run exactly when the sum fits' -ForEach @(
            @{ Name = 'a one-file pester selection of another worktree'; ArgumentList = @('-TestPath', 'tests/a.Tests.ps1') }
            @{ Name = 'a full pester run of another worktree'; ArgumentList = @() }
        ) {
            # Arrange
            $fullCost = Get-RepoCost -Suite 'pester'
            $newCost = Get-RepoCost -Suite 'pester' -ArgumentList $ArgumentList
            $expected = if ($fullCost + $newCost -le $script:Budget) { 'Admit' } else { 'Wait' }

            # Act
            $result = Get-TestExecutionAdmissionDecision -Run (Get-RepoRun -Worktree 'b' -Cost $newCost) -RunningSuite @(Get-RepoRun -Worktree 'a' -Cost $fullCost) -NowUtc ([datetime]::new(2026, 12, 31, 12, 0, 0, [System.DateTimeKind]::Utc))

            # Assert
            $result.Decision | Should -BeExactly $expected
        }
    }
}
