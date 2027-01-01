#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Tests for the cost, output-key, and ticket-hash functions of the lock decision helper (issue #1339).

.DESCRIPTION
    Every case runs against both byte-identical copies under .claude/hooks and .codex/hooks. The functions
    are pure: no case touches a lock file, starts a process, or waits. The worker-formula case reads the
    function text of the committed PoshQC module.
#>

BeforeDiscovery {
    $script:DecisionCopies = @(
        @{ Copy = '.claude/hooks/test-execution-lock-decision.ps1' }
        @{ Copy = '.codex/hooks/test-execution-lock-decision.ps1' }
    )
}

Describe 'test-execution admission cost <Copy> (issue #1339)' -ForEach $script:DecisionCopies {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        . (Join-Path $script:RepoRoot $Copy)

        function Get-CaseCost {
            # Cost with full 60 and selection 15 on 8 logical CPUs (4 pester workers) unless a table is given.
            param([string] $Runner, [string[]] $Word = @(), $CpuPercent = @{ full = 60; selection = 15 }, [int] $Processor = 8)
            return (Get-TestExecutionCpuPercent -Runner $Runner -ArgumentList $Word -CpuPercent $CpuPercent -LogicalProcessorCount $Processor)
        }
    }

    Context 'pester' {
        It '<Id>: <Scenario>' -ForEach @(
            @{ Id = 'COST-PESTER-ONE-FILE'; Scenario = 'one file costs selection'; Word = @('-TestPath', 'tests/a.Tests.ps1'); Expected = 15 }
            @{ Id = 'COST-PESTER-FILES-BELOW-WORKERS'; Scenario = 'three files cost three selections'; Word = @('-TestPath', 'tests/a.Tests.ps1', 'tests/b.Tests.ps1', 'tests/c.Tests.ps1'); Expected = 45 }
            @{ Id = 'COST-PESTER-REPEATED-KEY'; Scenario = 'a repeated -TestPath adds its files'; Word = @('-TestPath', 'tests/a.Tests.ps1', '-TestPath', 'tests/b.Tests.ps1'); Expected = 30 }
            @{ Id = 'COST-PESTER-DUPLICATE-FILE'; Scenario = 'a file named twice counts once'; Word = @('-TestPath', 'tests/a.Tests.ps1', 'tests\a.Tests.ps1'); Expected = 15 }
            @{ Id = 'COST-PESTER-CASE'; Scenario = 'the parameter and the suffix ignore case'; Word = @('-testpath', 'tests/a.TESTS.PS1'); Expected = 15 }
            @{ Id = 'COST-PESTER-OTHER-KEY-VALUES'; Scenario = 'values of other keys are neither files nor a reason for full'; Word = @('-Tag', 'Unit', 'x.Tests.ps1', '-TestPath', 'tests/a.Tests.ps1', '-ExcludeTag', 'tests/folder', '*'); Expected = 15 }
            @{ Id = 'COST-PESTER-FOLDER'; Scenario = 'a folder costs full'; Word = @('-TestPath', 'tests/scripts'); Expected = 60 }
            @{ Id = 'COST-PESTER-MIXED'; Scenario = 'a file and a folder cost full'; Word = @('-TestPath', 'tests/a.Tests.ps1', 'tests/scripts'); Expected = 60 }
            @{ Id = 'COST-PESTER-MIXED'; Scenario = 'a value that starts with a hyphen and is no parameter word costs full'; Word = @('-TestPath', 'tests/a.Tests.ps1', '-integration.test.ts'); Expected = 60 }
            @{ Id = 'COST-PESTER-WILDCARD'; Scenario = 'an asterisk costs full'; Word = @('-TestPath', 'tests/*.Tests.ps1'); Expected = 60 }
            @{ Id = 'COST-PESTER-WILDCARD'; Scenario = 'a question mark costs full'; Word = @('-TestPath', 'tests/?.Tests.ps1'); Expected = 60 }
            @{ Id = 'COST-PESTER-WILDCARD'; Scenario = 'a bracket costs full'; Word = @('-TestPath', 'tests/[ab].Tests.ps1'); Expected = 60 }
            @{ Id = 'COST-PESTER-NO-TESTPATH'; Scenario = 'no words cost full'; Word = @(); Expected = 60 }
            @{ Id = 'COST-PESTER-NO-TESTPATH'; Scenario = 'a tag filter costs full'; Word = @('-Tag', 'Unit'); Expected = 60 }
            @{ Id = 'COST-PESTER-EMPTY-TESTPATH'; Scenario = '-TestPath without a value costs full'; Word = @('-TestPath'); Expected = 60 }
        ) {
            Get-CaseCost -Runner 'pester' -Word $Word | Should -Be $Expected
        }

        It 'COST-PESTER-CAPPED-AT-FULL: selection times files is at most full' {
            Get-CaseCost -Runner 'pester' -Word @('-TestPath', 'a.Tests.ps1', 'b.Tests.ps1', 'c.Tests.ps1') -CpuPercent @{ full = 40; selection = 15 } | Should -Be 40
        }

        It '<Id>: <Count> files on 4 workers cost full, although selection times files is lower' -ForEach @(
            @{ Id = 'COST-PESTER-FILES-EQUAL-WORKERS'; Count = 4 }
            @{ Id = 'COST-PESTER-FILES-ABOVE-WORKERS'; Count = 5 }
        ) {
            # Arrange
            $word = @('-TestPath') + @(1..$Count | ForEach-Object { "tests/f$_.Tests.ps1" })

            # Act / Assert
            Get-CaseCost -Runner 'pester' -Word $word -CpuPercent @{ full = 90; selection = 5 } | Should -Be 90
        }

        It 'COST-WORKERS-MATCH-POSHQC: file counts change to full at the PoshQC worker count for 1 to 32 logical CPUs' {
            # Arrange: load only the worker-count function of the committed module.
            $modulePath = Join-Path $script:RepoRoot 'scripts/powershell/PoshQC/PoshQC.Parallel.psm1'
            $ast = [System.Management.Automation.Language.Parser]::ParseFile($modulePath, [ref] $null, [ref] $null)
            $definition = $ast.Find({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq 'Get-PoshQCParallelWorkerCount' }, $false)
            . ([scriptblock]::Create($definition.Extent.Text))
            $table = @{ full = 100; selection = 1 }

            foreach ($processor in 1..32) {
                # Act
                $workers = Get-PoshQCParallelWorkerCount -LogicalProcessorCount $processor
                $below = @(1..$workers | Where-Object { $_ -lt $workers } | ForEach-Object { "tests/f$_.Tests.ps1" })
                $equal = @(1..$workers | ForEach-Object { "tests/f$_.Tests.ps1" })

                # Assert
                Get-CaseCost -Runner 'pester' -Word (@('-TestPath') + $equal) -CpuPercent $table -Processor $processor | Should -Be 100 -Because "$workers files fill $workers workers on $processor CPUs"
                if ($below.Count -gt 0) { Get-CaseCost -Runner 'pester' -Word (@('-TestPath') + $below) -CpuPercent $table -Processor $processor | Should -Be $below.Count -Because "$($below.Count) files are below $workers workers on $processor CPUs" }
            }
        }
    }

    Context 'pytest' {
        It '<Id>: the words <Word> cost <Expected>' -ForEach @(
            @{ Id = 'COST-PYTEST-FOUR-FILES'; Word = @('-v', 'tests/a.py', 'tests/b.py', 'tests/c.py', 'tests/d.py::test_one'); Expected = 15 }
            @{ Id = 'COST-PYTEST-NODES-SAME-FILE'; Word = @('tests/a.py::one', 'tests/a.py::two', 'tests/a.py::three', 'tests/a.py::four', 'tests/a.py::C::five'); Expected = 15 }
            @{ Id = 'COST-PYTEST-FIVE-FILES'; Word = @('a.py', 'b.py', 'c.py', 'd.py', 'e.py'); Expected = 60 }
            @{ Id = 'COST-PYTEST-NO-OPERAND'; Word = @(); Expected = 60 }
            @{ Id = 'COST-PYTEST-NO-OPERAND'; Word = @('--cov=scripts', '-q'); Expected = 60 }
            @{ Id = 'COST-PYTEST-FOLDER'; Word = @('tests/a.py', 'tests/scripts'); Expected = 60 }
            @{ Id = 'COST-PYTEST-OPTION-VALUE-WORD'; Word = @('-k', 'name', 'tests/a.py'); Expected = 60 }
            @{ Id = 'COST-PYTEST-DESELECT'; Word = @('tests/a.py', '--deselect', 'tests/a.py::one'); Expected = 60 }
            @{ Id = 'COST-PYTEST-DESELECT'; Word = @('tests/a.py', '--deselect=tests/a.py::one'); Expected = 60 }
            @{ Id = 'COST-PYTEST-IGNORE'; Word = @('tests/a.py', '--ignore', 'tests/b.py'); Expected = 60 }
            @{ Id = 'COST-PYTEST-IGNORE'; Word = @('tests/a.py', '--ignore=tests/b.py'); Expected = 60 }
            @{ Id = 'COST-PYTEST-IGNORE-GLOB'; Word = @('tests/a.py', '--ignore-glob', 'b.py'); Expected = 60 }
            @{ Id = 'COST-PYTEST-IGNORE-GLOB'; Word = @('tests/a.py', '--ignore-glob=*b.py'); Expected = 60 }
        ) {
            Get-CaseCost -Runner 'pytest' -Word $Word | Should -Be $Expected
        }
    }

    Context 'jest' {
        It '<Id>: the words <Word> cost <Expected>' -ForEach @(
            @{ Id = 'COST-JEST-FOUR-FILES'; Word = @('--coverage', 'test/a.test.ts', 'test/b.spec.js', 'test/c.test.tsx', 'test/d.spec.mjs'); Expected = 15 }
            @{ Id = 'COST-JEST-FIVE-FILES'; Word = @('a.test.ts', 'b.test.ts', 'c.test.ts', 'd.test.ts', 'e.test.ts'); Expected = 60 }
            @{ Id = 'COST-JEST-NO-OPERAND'; Word = @(); Expected = 60 }
            @{ Id = 'COST-JEST-NO-OPERAND'; Word = @('--coverage'); Expected = 60 }
            @{ Id = 'COST-JEST-OTHER-OPERAND'; Word = @('test/a.test.ts', 'test/lib'); Expected = 60 }
            @{ Id = 'COST-JEST-OTHER-OPERAND'; Word = @('test/.*\.test.ts'); Expected = 60 }
        ) {
            Get-CaseCost -Runner 'jest' -Word $Word | Should -Be $Expected
        }

        It 'COST-JEST-FILTER: the option <Option> costs full beside one test file' -ForEach @(
            '-t', '-t=name', '-o', '--onlyChanged', '--onlyChanged=true', '--changedSince', '--changedSince=main', '--findRelatedTests', '--findRelatedTests=true',
            '--testPathPattern', '--testPathPattern=x', '--testPathPatterns', '--testPathPatterns=x', '--testNamePattern', '--testNamePattern=x' | ForEach-Object { @{ Option = $_ } }
        ) {
            Get-CaseCost -Runner 'jest' -Word @($Option, 'test/a.test.ts') | Should -Be 60
        }
    }

    Context 'other runners and missing values' {
        It 'COST-OTHER-RUNNER-FULL: the <Runner> runner costs full for a file operand' -ForEach @(@{ Runner = 'bats' }, @{ Runner = 'mstest' }) {
            Get-CaseCost -Runner $Runner -Word @('tests/a.py', 'tests/a.test.ts') | Should -Be 60
        }

        It 'COST-UNDECLARED-100: <Runner> with the words <Word> and <Case> costs 100' -ForEach @(
            @{ Runner = 'pytest'; Word = @(); Case = 'no table'; Table = $null }
            @{ Runner = 'pytest'; Word = @('tests/a.py'); Case = 'no table'; Table = $null }
            @{ Runner = 'jest'; Word = @('a.test.ts'); Case = 'an empty table'; Table = @{} }
            @{ Runner = 'pytest'; Word = @('tests/a.py'); Case = 'selection without full'; Table = @{ selection = 10 } }
        ) {
            Get-CaseCost -Runner $Runner -Word $Word -CpuPercent $Table | Should -Be 100
        }

        It 'COST-UNDECLARED-PESTER-ONE-FILE: one file costs 100 with <Case>' -ForEach @(
            @{ Case = 'no table'; Table = $null }
            @{ Case = 'selection without full'; Table = @{ selection = 10 } }
        ) {
            Get-CaseCost -Runner 'pester' -Word @('-TestPath', 'tests/a.Tests.ps1') -CpuPercent $Table | Should -Be 100
        }

        It 'COST-SELECTION-DEFAULTS-TO-FULL: a <Runner> selection without a selection value costs full' -ForEach @(
            @{ Runner = 'pytest'; Word = @('tests/a.py') }
            @{ Runner = 'jest'; Word = @('a.test.ts') }
            @{ Runner = 'pester'; Word = @('-TestPath', 'a.Tests.ps1') }
        ) {
            Get-CaseCost -Runner $Runner -Word $Word -CpuPercent @{ full = 60 } | Should -Be 60
        }
    }

    Context 'output key' {
        It '<Id>: <Scenario>' -ForEach @(
            @{ Id = 'KEY-TRAILING-SEPARATOR'; Scenario = 'a trailing separator does not change the key'; First = '/repo/wt'; Second = '/repo/wt/'; Windows = $false; Equal = $true }
            @{ Id = 'KEY-RELATIVE-SEGMENTS'; Scenario = 'relative segments are resolved'; First = '/repo/wt'; Second = '/repo/other/.././wt'; Windows = $false; Equal = $true }
            @{ Id = 'KEY-CASE-WINDOWS'; Scenario = 'case is ignored on Windows'; First = '/repo/WT'; Second = '/Repo/wt'; Windows = $true; Equal = $true }
            @{ Id = 'KEY-CASE-OTHER'; Scenario = 'case separates roots elsewhere'; First = '/repo/WT'; Second = '/repo/wt'; Windows = $false; Equal = $false }
        ) {
            # Act
            $firstKey = Get-TestExecutionOutputKey -WorktreeRoot $First -Runner 'pester' -IsWindowsPlatform $Windows
            $secondKey = Get-TestExecutionOutputKey -WorktreeRoot $Second -Runner 'pester' -IsWindowsPlatform $Windows

            # Assert
            ($firstKey -ceq $secondKey) | Should -Be $Equal -Because "'$firstKey' is compared with '$secondKey'"
        }

        It 'KEY-RUNNER: two runners in one root have different keys' {
            $pester = Get-TestExecutionOutputKey -WorktreeRoot '/repo' -Runner 'pester' -IsWindowsPlatform $false
            Get-TestExecutionOutputKey -WorktreeRoot '/repo' -Runner 'pytest' -IsWindowsPlatform $false | Should -Not -BeExactly $pester
        }

        It 'KEY-SAME-RUNNER-TWO-SUITES: the key has no suite input, so two suites of one runner share it' {
            # Act
            $key = Get-TestExecutionOutputKey -WorktreeRoot '/repo' -Runner 'jest' -IsWindowsPlatform $false

            # Assert
            (Get-Command Get-TestExecutionOutputKey).Parameters.Keys | Should -Not -Contain 'Suite'
            $key.Replace('\', '/') | Should -BeLike 'jest|*/repo'
        }
    }

    Context 'ticket hash' {
        BeforeAll {
            function Get-CaseHash {
                param([string] $Root = '/repo/wt', [string] $Suite = 'pytest', [string[]] $Word = @('a', 'b'), [bool] $Windows = $false)
                return (Get-TestExecutionTicketHash -WorktreeRoot $Root -Suite $Suite -ArgumentList $Word -IsWindowsPlatform $Windows)
            }
        }

        It 'HASH-STABLE: the same command has the same 64-character lowercase hash' {
            Get-CaseHash | Should -BeExactly (Get-CaseHash)
            Get-CaseHash | Should -MatchExactly '^[0-9a-f]{64}$'
        }

        It '<Id>: <Scenario>' -ForEach @(
            @{ Id = 'HASH-ROOT'; Scenario = 'another root changes the hash'; Other = @{ Root = '/repo/other' }; Equal = $false }
            @{ Id = 'HASH-ROOT-NORMALIZED'; Scenario = 'two spellings of one root have the same hash'; Other = @{ Root = '/repo/x/../wt/' }; Equal = $true }
            @{ Id = 'HASH-SUITE'; Scenario = 'another suite changes the hash'; Other = @{ Suite = 'pester' }; Equal = $false }
            @{ Id = 'HASH-WORDS'; Scenario = 'another word changes the hash'; Other = @{ Word = @('a', 'c') }; Equal = $false }
            @{ Id = 'HASH-WORDS'; Scenario = 'no words differ from words'; Other = @{ Word = @() }; Equal = $false }
            @{ Id = 'HASH-WORD-BOUNDARY'; Scenario = 'one word with a space differs from two words'; Other = @{ Word = @('a b') }; Equal = $false }
        ) {
            ((Get-CaseHash @Other) -ceq (Get-CaseHash)) | Should -Be $Equal
        }
    }
}
