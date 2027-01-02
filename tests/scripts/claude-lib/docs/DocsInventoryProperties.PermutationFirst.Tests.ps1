#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Inventory snapshot property: the first permuted ListFile order gives the same bytes (issue #1376).

.DESCRIPTION
    Divided from DocsInventoryProperties.Tests.ps1. The snapshot is built through
    Invoke-DocsInventoryCommand against the in-memory context with a fixed clock over both committed
    corpora, and is compared with a baseline build of the same inputs. The permuted order is iteration 0 of
    the generator with the seed 102260; PermutationSecond holds iteration 1.

.NOTES
    To reproduce a failure, re-run the failing It block with the seed printed in its failure
    message. The suite writes no files and depends on no other suite, so it runs in any order.
#>

BeforeAll {
    $script:LibraryRoot = Join-Path -Path $PSScriptRoot -ChildPath '../../../../.claude/lib'
    Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath 'docs/DocsJson.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath 'docs/DocsFinding.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath 'docs/DocsSurface.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath 'docs/DocsSchema.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath 'docs/DocsProfile.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath 'docs/DocsAnalyzerRegistry.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath 'docs/DocsSourceText.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath 'docs/DocsAnalyzerConfigFiles.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath 'docs/DocsInventory.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'Docs.TestSupport.psm1') -Force -ErrorAction Stop

    $script:ProfilePath = Get-DocsDefaultProfilePath

    . (Join-Path -Path $PSScriptRoot -ChildPath 'DocsInventoryProperties.Helpers.ps1')
    $script:PythonCorpus = Read-TestCorpus -Name 'python-surface-corpus.json'
    $script:ConfigCorpus = Read-TestCorpus -Name 'config-surface-corpus.json'
}

AfterAll {
    Remove-Module -Name DocsInventory, DocsAnalyzerPythonNative, DocsPythonNativeProtocol, DocsInventorySnapshot, DocsAnalyzerConfigFiles, DocsJsonSchemaKeys, DocsYamlKeys, DocsTomlKeys, DocsAnalyzerArchitecture, DocsAnalyzerPythonApi, DocsAnalyzerPythonHttp, DocsPythonHttpSites, DocsAnalyzerPythonCli, DocsPythonCliTyper, DocsPythonCliClick, DocsPythonCliArgparse, DocsPythonBindings, DocsPythonSyntax, DocsPythonTokens, DocsSourceText, DocsProfile, DocsAnalyzerRegistry, DocsSchema, DocsSchemaWalk, DocsSurface, DocsFinding, DocsJson, DiscoveryEncoding, Docs.TestSupport -Force -ErrorAction SilentlyContinue
}

Describe 'Inventory snapshot properties over both corpora' {
    BeforeAll {
        $script:Files = Get-TestCorpusFile
        $script:Baseline = Invoke-TestInventory -File $script:Files
        $script:Baseline.Result.ExitCode | Should -Be 1 -Because 'both corpora carry blocking diagnostics by design'
    }

    It 'property: the snapshot text is byte-identical under permuted ListFile order with a fixed clock: iteration 0 equals the baseline build' {
        $seed = 102260
        $random = [System.Random]::new($seed)

        $context = Get-TestPermutedContext -Context (New-DocsTestContext -File $script:Files).Context -Random $random
        $permuted = Invoke-TestInventory -File $script:Files -Context $context

        $permuted.Text | Should -BeExactly $script:Baseline.Text -Because "seed $seed, iteration 0"
    }
}
