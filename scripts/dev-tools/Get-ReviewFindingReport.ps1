<#
.SYNOPSIS
    Prints the report of recorded review findings by cause, or a blind sample (issue #1335).

.DESCRIPTION
    Reads every remediation-inputs*.md file below the root and writes Markdown to standard output.
    The logic is in ReviewFinding.psm1. The exit code is 0 when the output was written, including
    when no file matches, and 1 after an error, whose message goes to the error stream.

.PARAMETER Root
    The folder searched recursively. The default is the development-docs root that
    Resolve-DevelopmentDocsRoot resolves for the repository root.

.PARAMETER LabelPath
    A tab-separated file of hand labels: source path, title, label. It adds the agreement figures
    to the report and is not read in sample mode.

.PARAMETER SampleSeed
    Prints a blind sample drawn with this seed instead of the report. Seed 0 is a seed.

.PARAMETER SampleSize
    The sample size.

.PARAMETER ExcludePath
    A file of source paths, one per line, that the sample must not use.

.EXAMPLE
    pwsh -NoProfile -File scripts/dev-tools/Get-ReviewFindingReport.ps1 -SampleSeed 1 -SampleSize 40
#>
[CmdletBinding()]
param(
    [Parameter()] [string]$Root,
    [Parameter()] [string]$LabelPath,
    [Parameter()] [int]$SampleSeed,
    [Parameter()] [int]$SampleSize = 40,
    [Parameter()] [string]$ExcludePath
)

$ErrorActionPreference = 'Stop'

try {
    # The default is resolved here rather than in the param block, so the line is measured by coverage.
    if (-not $PSBoundParameters.ContainsKey('Root')) {
        Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath '../../.claude/lib/development-docs/DevelopmentDocsRoot.psm1') -ErrorAction Stop
        $repositoryRoot = Split-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -Parent
        $resolution = Resolve-DevelopmentDocsRoot -WorkspaceRoot $repositoryRoot
        if (-not $resolution.Succeeded) { throw $resolution.Reason }
        $Root = Join-Path -Path $repositoryRoot -ChildPath $resolution.Root
    }
    Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'ReviewFinding.psm1') -Force

    $findingSet = Get-ReviewFindingSet -Source @(Read-ReviewFindingSource -Root $Root)
    # The output is complete before any of it is written, so an error leaves standard output empty.
    if ($PSBoundParameters.ContainsKey('SampleSeed')) {
        $excludeText = if ($ExcludePath) { Read-ReviewFindingSource -Path $ExcludePath } else { '' }
        $sample = @(Get-ReviewFindingSample -Finding $findingSet.Findings -Seed $SampleSeed -Size $SampleSize -ExcludeText $excludeText)
        $output = @(Format-ReviewFindingSample -Sample $sample -Seed $SampleSeed)
    } else {
        $agreement = if ($LabelPath) { Get-ReviewFindingAgreement -Finding $findingSet.Findings -LabelText (Read-ReviewFindingSource -Path $LabelPath) }
        $output = @(Format-ReviewFindingReport -FindingSet $findingSet -Agreement $agreement)
    }
    $output
} catch {
    Write-Error -Message $_.Exception.Message -ErrorAction Continue
    exit 1
}
exit 0
