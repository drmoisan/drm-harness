# Pester tests for the scripts/dev-tools/Get-ReviewFindingReport.ps1 entry (issue #1335). The entry
# runs in process, the disk read and the root resolver are mocked, and no test writes a file.

BeforeAll {
    $script:entryPath = (Resolve-Path -LiteralPath (Join-Path -Path $PSScriptRoot -ChildPath '../../../scripts/dev-tools/Get-ReviewFindingReport.ps1')).ProviderPath
    $script:modulePath = Join-Path -Path (Split-Path -Path $entryPath -Parent) -ChildPath 'ReviewFinding.psm1'
    $script:repositoryRoot = Split-Path -Path (Split-Path -Path (Split-Path -Path $entryPath -Parent) -Parent) -Parent
    # Both modules are loaded here so that their functions can be mocked before the entry runs.
    Import-Module -Name (Join-Path -Path $repositoryRoot -ChildPath '.claude/lib/development-docs/DevelopmentDocsRoot.psm1') -ErrorAction Stop
    Import-Module -Name $modulePath -ErrorAction Stop

    function Invoke-Entry {
        param([hashtable]$Parameter = @{})
        $all = @(& $entryPath @Parameter 2>&1)
        [pscustomobject]@{
            ExitCode = $LASTEXITCODE
            Output   = @($all | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] })
            Message  = @($all | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] } | ForEach-Object { $_.Exception.Message }) -join "`n"
        }
    }
}

AfterAll {
    Remove-Module -Name ReviewFinding -Force -ErrorAction SilentlyContinue
}

Describe 'Get-ReviewFindingReport.ps1 entry' {
    BeforeEach {
        Mock Resolve-DevelopmentDocsRoot { [pscustomobject]@{ Succeeded = $true; Root = 'docs/features'; Reason = $null } }
        Mock Read-ReviewFindingSource {
            foreach ($number in 1..41) { [pscustomobject]@{ RelativePath = "active/f$number/remediation-inputs.md"; Text = "## F$number (Blocking) Pyright" } }
        } -ParameterFilter { $PesterBoundParameters.ContainsKey('Root') }
        Mock Read-ReviewFindingSource { throw "File not found: $Path" } -ParameterFilter { $PesterBoundParameters.ContainsKey('Path') }
    }

    It 'RE-DEFAULT-ROOT reads the resolved root <DocsRoot>' -TestCases @(@{ DocsRoot = '.dev' }, @{ DocsRoot = 'docs/features' }) {
        param($DocsRoot)
        Mock Resolve-DevelopmentDocsRoot { [pscustomobject]@{ Succeeded = $true; Root = $DocsRoot; Reason = $null } }
        $script:expectedRoot = Join-Path -Path $repositoryRoot -ChildPath $DocsRoot

        (Invoke-Entry).ExitCode | Should -Be 0

        Should -Invoke Resolve-DevelopmentDocsRoot -Times 1 -Exactly -ParameterFilter { $WorkspaceRoot -ceq $repositoryRoot }
        Should -Invoke Read-ReviewFindingSource -Times 1 -Exactly -ParameterFilter { $Root -ceq $expectedRoot }
    }

    It 'RE-DEFAULT-ROOT fails when the root cannot be resolved' {
        Mock Resolve-DevelopmentDocsRoot { [pscustomobject]@{ Succeeded = $false; Root = $null; Reason = 'bad root' } }

        $result = Invoke-Entry

        $result.ExitCode | Should -Be 1
        $result.Message | Should -BeExactly 'bad root'
        $result.Output.Count | Should -Be 0
    }

    It 'RE-DEFAULT-ROOT does not call the resolver for an explicit root' {
        (Invoke-Entry @{ Root = 'given' }).ExitCode | Should -Be 0

        Should -Invoke Resolve-DevelopmentDocsRoot -Times 0 -Exactly
        Should -Invoke Read-ReviewFindingSource -Times 1 -Exactly -ParameterFilter { $Root -ceq 'given' }
    }

    It 'RE-REPORT prints the report' {
        $result = Invoke-Entry @{ Root = 'given' }

        $result.ExitCode | Should -Be 0
        $result.Output[0] | Should -BeExactly '# Review finding report'
        $result.Output | Should -Contain '| `static_analysis` | 41 | 41 | 0 | 0 | 41 | not sampled |'
    }

    It 'RE-SAMPLE prints a sample for seed <Seed> and reads no label file' -TestCases @(@{ Seed = 0 }, @{ Seed = 5 }) {
        param($Seed)
        $result = Invoke-Entry @{ Root = 'given'; SampleSeed = $Seed; LabelPath = 'labels.tsv' }

        $result.ExitCode | Should -Be 0
        $result.Output[0] | Should -BeExactly '# Blind sample of review findings'
        $result.Output | Should -Contain "- Seed: $Seed"
        Should -Invoke Read-ReviewFindingSource -Times 1 -Exactly
        Should -Invoke Read-ReviewFindingSource -Times 1 -Exactly -ParameterFilter { $Root -ceq 'given' }
    }

    It 'RE-DEFAULT-SIZE prints 40 findings by default and an explicit size otherwise' {
        $default = Invoke-Entry @{ Root = 'given'; SampleSeed = 1 }
        $explicit = Invoke-Entry @{ Root = 'given'; SampleSeed = 1; SampleSize = 3 }

        @($default.Output -match '^## S\d+$').Count | Should -Be 40
        @($explicit.Output -match '^## S\d+$').Count | Should -Be 3
    }

    It 'RE-EXCLUDE passes the exclusion file to the sample' {
        Mock Read-ReviewFindingSource { "active/f7/remediation-inputs.md`n" } -ParameterFilter { $Path -ceq 'exclude.txt' }

        $result = Invoke-Entry @{ Root = 'given'; SampleSeed = 1; ExcludePath = 'exclude.txt' }

        $result.ExitCode | Should -Be 0
        $result.Output | Should -Not -Contain '- Source: active/f7/remediation-inputs.md'
        @($result.Output -match '^## S\d+$').Count | Should -Be 40
    }

    It 'RE-LABEL passes the label file to the report' {
        Mock Read-ReviewFindingSource { "active/f7/remediation-inputs.md`tF7 (Blocking) Pyright`tstatic_analysis" } -ParameterFilter { $Path -ceq 'labels.tsv' }

        $result = Invoke-Entry @{ Root = 'given'; LabelPath = 'labels.tsv' }

        $result.ExitCode | Should -Be 0
        $result.Output | Should -Contain '| `static_analysis` | 41 | 41 | 0 | 0 | 41 | 1 / 1 / 1 |'
    }

    It 'RE-EMPTY prints a report with zero counts when no file matches' {
        Mock Read-ReviewFindingSource { } -ParameterFilter { $PesterBoundParameters.ContainsKey('Root') }

        $result = Invoke-Entry @{ Root = 'given' }

        $result.ExitCode | Should -Be 0
        $result.Output | Should -Contain '- Files read: 0'
        $result.Output | Should -Contain '| `coverage` | 0 | 0 | 0 | 0 | 0 | not sampled |'
    }

    It 'RE-ERRORS exits 1 without output for <Case>' -TestCases @(
        @{ Case = 'a missing root'; Parameter = @{ Root = 'missing' }; Message = 'Root folder not found: missing' }
        @{ Case = 'an unreadable file'; Parameter = @{ Root = 'unreadable' }; Message = 'Cannot read a.md: denied' }
        @{ Case = 'an unreadable label file'; Parameter = @{ Root = 'given'; LabelPath = 'x.tsv' }; Message = 'File not found: x.tsv' }
        @{ Case = 'an unreadable exclusion file'; Parameter = @{ Root = 'given'; SampleSeed = 1; ExcludePath = 'x.txt' }; Message = 'File not found: x.txt' }
        @{ Case = 'a label row that matches nothing'; Parameter = @{ Root = 'given'; LabelPath = 'bad.tsv' }; Message = 'Label row 1 does not select a single finding: active/f1/remediation-inputs.md' }
        @{ Case = 'an oversized sample'; Parameter = @{ Root = 'given'; SampleSeed = 1; SampleSize = 42 }; Message = 'The sample size 42 is larger than the 41 eligible findings.' }
    ) {
        param($Parameter, $Message)
        Mock Read-ReviewFindingSource { throw 'Root folder not found: missing' } -ParameterFilter { $Root -ceq 'missing' }
        Mock Read-ReviewFindingSource { throw 'Cannot read a.md: denied' } -ParameterFilter { $Root -ceq 'unreadable' }
        Mock Read-ReviewFindingSource { "active/f1/remediation-inputs.md`tother`tcoverage" } -ParameterFilter { $Path -ceq 'bad.tsv' }

        $result = Invoke-Entry $Parameter

        $result.ExitCode | Should -Be 1
        $result.Message | Should -BeExactly $Message
        $result.Output.Count | Should -Be 0
    }

    It 'RE-SURFACE has the five parameters and no function' {
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($entryPath, [ref]$null, [ref]$null)

        @($ast.ParamBlock.Parameters | ForEach-Object { $_.Name.VariablePath.UserPath }) | Should -Be @('Root', 'LabelPath', 'SampleSeed', 'SampleSize', 'ExcludePath')
        @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true)).Count | Should -Be 0
    }

    It 'RE-SURFACE uses disk commands only in Read-ReviewFindingSource' {
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($modulePath, [ref]$null, [ref]$null)
        $disk = 'Get-Content', 'Set-Content', 'Add-Content', 'Out-File', 'Get-ChildItem', 'Get-Item', 'Test-Path', 'Resolve-Path', 'New-Item', 'Remove-Item', 'Copy-Item', 'Move-Item', 'Import-Csv', 'Select-String'

        $users = foreach ($function in $ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true)) {
            if ($function.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] -and $node.GetCommandName() -in $disk }, $true)) { $function.Name }
        }

        $users | Should -Be @('Read-ReviewFindingSource')
        $ast.Extent.Text | Should -Not -Match '\[(?:System\.)?IO\.(?:File|Directory|StreamReader|StreamWriter)\]'
    }
}
