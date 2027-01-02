#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
    Issue #697 (AC-4.7, AC-4.8, AC-4.9): the PowerShell wrappers
    .codex/scripts/Resolve-CodexTopology.ps1 and Resolve-CodexDeployment.ps1 must
    reproduce the Python CLIs over the committed parity corpus. Each record is
    checked through pwsh -File (process level), through the wrapper functions in
    process (coverage-bearing), and, for a subset, through the wrappers' own entry
    blocks in process. Parity normalization: CRLF to LF, trailing whitespace
    stripped, byte-equal stdout, equal parsed objects, equal exit codes; error
    cases require empty stdout and, for exit 1, the Python message substring.
    Issue #980 adds all discovery rows to these same process and in-process
    populations. Exit 2 is parser rejection, not a resolver receipt. These are
    operational CLI compatibility controls; they never invoke Python or write
    fixture files. The separate resolver suites remain process-free unit tests.
    The deployment cases are in Resolve-CodexRouting.Parity.Deployment.Tests.ps1, and the shared
    functions are in CodexRoutingParity.Helpers.ps1 (issue #1376).
#>

BeforeDiscovery {
    $corpusRoot = Join-Path $PSScriptRoot '../../fixtures/codex_routing'
    $script:TopologyCases = @(Get-Content -Raw -LiteralPath (Join-Path $corpusRoot 'topology.json') | ConvertFrom-Json -AsHashtable)
    $entryTopologyIds = @('topo-standalone-small', 'topo-invalid-choice', 'topo-empty-language')
    $script:TopologyEntryCases = @($script:TopologyCases | Where-Object { $_.id -in $entryTopologyIds })
}

Describe 'Codex routing PowerShell wrappers match the Python CLI corpus (issue #697)' {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        $script:TopologyWrapper = Join-Path $script:RepoRoot '.codex/scripts/Resolve-CodexTopology.ps1'
        $script:PwshPath = (Get-Command pwsh -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
        $corpusRoot = Join-Path $script:RepoRoot 'tests/fixtures/codex_routing'
        $script:TopologyById = @{}
        foreach ($record in @(Get-Content -Raw -LiteralPath (Join-Path $corpusRoot 'topology.json') | ConvertFrom-Json -AsHashtable)) {
            $script:TopologyById[$record.id] = $record
        }

        . $script:TopologyWrapper

        . (Join-Path $PSScriptRoot 'CodexRoutingParity.Helpers.ps1')
    }

    It 'matches the Python CLI for topology case <id> through pwsh -File' -ForEach $script:TopologyCases {
        $result = Invoke-WrapperProcess -WrapperPath $script:TopologyWrapper -Argv ([string[]]$argv)

        Assert-CorpusOutcome -Record $_ -ExitCode $result.ExitCode -Stdout $result.Stdout -Stderr $result.Stderr
    }

    It 'matches the corpus in process for topology case <id>' -ForEach $script:TopologyCases {
        $result = Invoke-CodexTopologyCli -Arguments ([string[]]$argv)

        Assert-CorpusOutcome -Record $_ -ExitCode $result.ExitCode -Stdout $result.Stdout -Stderr $result.Stderr
    }

    It 'runs the Resolve-CodexTopology entry block in process for case <id>' -ForEach $script:TopologyEntryCases {
        $result = Invoke-WrapperEntryInProcess -WrapperPath $script:TopologyWrapper -Argv ([string[]]$argv)

        Assert-CorpusOutcome -Record $_ -ExitCode $result.ExitCode -Stdout $result.Stdout -Stderr $result.Stderr
    }

    It 'resolves modules through the .claude/lib fallback inside drm-harness' {
        Test-Path -LiteralPath (Join-Path $script:RepoRoot '.codex/lib') | Should -BeFalse
        $record = $script:TopologyById['topo-standalone-small']

        $result = Invoke-CodexTopologyCli -Arguments ([string[]]$record.argv)

        $result.ExitCode | Should -Be 0 -Because "stderr was '$($result.Stderr)'"
        Assert-CorpusOutcome -Record $record -ExitCode $result.ExitCode -Stdout $result.Stdout -Stderr $result.Stderr
    }

    It 'includes each frozen discovery row in both wrapper populations' {
        # The discovery-time case lists are not available at run time, so the
        # committed corpus is read again here through the run-scope repo root.
        $corpusRoot = Join-Path $script:RepoRoot 'tests/fixtures/codex_routing'
        $topologyRows = @(Get-Content -Raw -LiteralPath (Join-Path $corpusRoot 'topology.json') | ConvertFrom-Json -AsHashtable)
        $deploymentRows = @(Get-Content -Raw -LiteralPath (Join-Path $corpusRoot 'deployment.json') | ConvertFrom-Json -AsHashtable)
        $topologyRows.Count | Should -Be 43
        $deploymentRows.Count | Should -Be 33
        @($topologyRows.id | Sort-Object -Unique).Count | Should -Be 43
        @($deploymentRows.id | Sort-Object -Unique).Count | Should -Be 33
        @($topologyRows | Where-Object id -Like 'topo-discovery-*').Count | Should -Be 23
        @($deploymentRows | Where-Object id -Like 'dep-discovery-*').Count | Should -Be 24
    }
}
