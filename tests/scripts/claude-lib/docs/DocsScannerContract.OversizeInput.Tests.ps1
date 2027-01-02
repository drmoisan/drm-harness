#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Cross-analyzer contract tests: oversize and undecodable inputs of the TypeScript analyzers and of
    extension-import (issue #1376).

.DESCRIPTION
    Divided from DocsScannerContract.Tests.ps1, which holds the same case for the .NET analyzers and all
    other contract cases. Every analyzer runs over in-memory fixtures. No file is written and no process is
    started.
#>

BeforeAll {
    $script:LibraryRoot = Join-Path -Path $PSScriptRoot -ChildPath '../../../../.claude/lib'
    $script:DocsRoot = [System.IO.Path]::GetFullPath((Join-Path -Path $script:LibraryRoot -ChildPath 'docs'))
    Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'Docs.ScannerTestSupport.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $script:DocsRoot -ChildPath 'DocsSurface.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $script:DocsRoot -ChildPath 'DocsScannerCommon.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $script:DocsRoot -ChildPath 'DocsAnalyzerRegistry.psm1') -Force -ErrorAction Stop
    foreach ($leaf in 'DocsAnalyzerTypeScriptCli', 'DocsAnalyzerTypeScriptHttp', 'DocsAnalyzerTypeScriptExports', 'DocsAnalyzerDotnetHttp', 'DocsAnalyzerDotnetConfig', 'DocsAnalyzerDotnetApi', 'DocsAnalyzerExtensionImport') {
        Import-Module -Name (Join-Path -Path $script:DocsRoot -ChildPath ($leaf + '.psm1')) -Force -ErrorAction Stop
    }
    . (Join-Path -Path $PSScriptRoot -ChildPath 'DocsScannerContract.Helpers.ps1')
}

AfterAll {
    Remove-Module -Name DocsAnalyzerExtensionImport, DocsExtensionShape, DocsAnalyzerDotnetApi, DocsCSharpMember, DocsAnalyzerDotnetConfig, DocsAnalyzerDotnetHttp, DocsCSharpSyntax, DocsCSharpTokens, DocsAnalyzerTypeScriptExports, DocsAnalyzerTypeScriptHttp, DocsTypeScriptHttpSupport, DocsTypeScriptHttpDeclaration, DocsAnalyzerTypeScriptCli, DocsTypeScriptCliSupport, DocsTypeScriptSyntax, DocsTypeScriptTokens, DocsScannerCommon, Docs.ScannerTestSupport, DocsAnalyzerRegistry, DocsSurface, DocsJson, DocsFinding, DiscoveryEncoding -Force -ErrorAction SilentlyContinue
}

Describe 'Scanner contract' {
    Context 'bounds' {
        It 'reports an oversize and an undecodable selected input for <Id> as blocking under its own identifier with no element from those paths' -ForEach @(
            @{ Id = 'typescript-cli'; Big = 'big.ts'; Bad = 'bad.ts' }
            @{ Id = 'typescript-http'; Big = 'big.ts'; Bad = 'bad.ts' }
            @{ Id = 'typescript-exports'; Big = 'big.ts'; Bad = 'bad.ts' }
        ) {
            # Arrange
            $fixture = Get-TestFixture -Id $Id
            $inputs = @($fixture['CapturedInput']) + @((New-DocsTestOversizeInput -Path $Big), (New-DocsTestUndecodableInput -Path $Bad))

            # Act
            $output = Invoke-TestAnalyzer -Id $Id -CapturedInput $inputs -Selection $fixture['Selection']

            # Assert
            @($output['Elements'] | Where-Object { [string] $_['path'] -ceq $Big -or [string] $_['path'] -ceq $Bad }).Count | Should -Be 0
            foreach ($case in @(@($Big, 'INPUT_OVER_BOUND'), @($Bad, 'INPUT_UNDECODABLE'))) {
                $found = @($output['Diagnostics'] | Where-Object { [string] $_['code'] -ceq $case[1] })
                $found.Count | Should -Be 1 -Because "exactly one $($case[1]) is expected"
                $found[0]['path'] | Should -Be $case[0]
                $found[0]['analyzer_id'] | Should -Be $Id
                $found[0]['blocking'] | Should -BeTrue
                $found[0]['severity'] | Should -Be 'error'
                $found[0]['extensions'].Contains('docs.precision-limit') | Should -BeFalse
            }
        }

        It 'does not select an oversize or undecodable JSON input for extension-import (no parsed manifest root) and emits nothing for it' {
            # Arrange
            $fixture = Get-TestFixture -Id 'extension-import'
            $inputs = @($fixture['CapturedInput']) + @((New-DocsTestOversizeInput -Path 'discovery/big.json'), (New-DocsTestUndecodableInput -Path 'discovery/bad.json'))

            # Act
            $output = Invoke-TestAnalyzer -Id 'extension-import' -CapturedInput $inputs -Selection $fixture['Selection']

            # Assert
            @($output['Diagnostics'] | Where-Object { [string] $_['path'] -clike 'discovery/b*.json' }).Count | Should -Be 0
            @($output['Elements']).Count | Should -Be 1
        }
    }
}
