#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Deployment rows of the parity corpus through .codex/scripts/Resolve-CodexDeployment.ps1 (issues #697 and
    #1376).

.DESCRIPTION
    Divided from Resolve-CodexRouting.Parity.Tests.ps1, which describes the parity rules and holds the
    topology rows, the module fallback case, and the case that checks the frozen rows of both corpus files.
    No case invokes Python or writes a fixture file.
#>

BeforeDiscovery {
    $corpusRoot = Join-Path $PSScriptRoot '../../fixtures/codex_routing'
    $script:DeploymentCases = @(Get-Content -Raw -LiteralPath (Join-Path $corpusRoot 'deployment.json') | ConvertFrom-Json -AsHashtable)
    $entryDeploymentIds = @('dep-commit-steward', 'dep-invalid-choice', 'dep-unsupported-agent')
    $script:DeploymentEntryCases = @($script:DeploymentCases | Where-Object { $_.id -in $entryDeploymentIds })
}

Describe 'Codex routing PowerShell wrappers match the Python CLI corpus (issue #697)' {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        $script:DeploymentWrapper = Join-Path $script:RepoRoot '.codex/scripts/Resolve-CodexDeployment.ps1'
        $script:PwshPath = (Get-Command pwsh -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source

        . $script:DeploymentWrapper
        . (Join-Path $PSScriptRoot 'CodexRoutingParity.Helpers.ps1')
    }

    It 'matches the Python CLI for deployment case <id> through pwsh -File' -ForEach $script:DeploymentCases {
        $result = Invoke-WrapperProcess -WrapperPath $script:DeploymentWrapper -Argv ([string[]]$argv)

        Assert-CorpusOutcome -Record $_ -ExitCode $result.ExitCode -Stdout $result.Stdout -Stderr $result.Stderr
    }

    It 'matches the corpus in process for deployment case <id>' -ForEach $script:DeploymentCases {
        $result = Invoke-CodexDeploymentCli -Arguments ([string[]]$argv)

        Assert-CorpusOutcome -Record $_ -ExitCode $result.ExitCode -Stdout $result.Stdout -Stderr $result.Stderr
    }

    It 'runs the Resolve-CodexDeployment entry block in process for case <id>' -ForEach $script:DeploymentEntryCases {
        $result = Invoke-WrapperEntryInProcess -WrapperPath $script:DeploymentWrapper -Argv ([string[]]$argv)

        Assert-CorpusOutcome -Record $_ -ExitCode $result.ExitCode -Stdout $result.Stdout -Stderr $result.Stderr
    }
}
