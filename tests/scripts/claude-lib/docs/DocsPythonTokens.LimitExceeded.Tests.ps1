#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Token limit of .claude/lib/docs/DocsPythonTokens.psm1: a text of more than 262,144 tokens yields
    PYTHON_TOKEN_LIMIT (issue #1376).

.DESCRIPTION
    Divided from DocsPythonTokens.Tests.ps1. The text of 262,145 NAME tokens is built in test code and stays
    in memory. DocsPythonTokens.LimitAccepted.Tests.ps1 holds the case at the limit.
#>

BeforeAll {
    $script:LibraryRoot = Join-Path -Path $PSScriptRoot -ChildPath '../../../../.claude/lib'
    Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath 'docs/DocsPythonTokens.psm1') -Force -ErrorAction Stop
}

AfterAll {
    Remove-Module -Name DocsPythonTokens, DocsSourceText, DocsSurface, DocsFinding, DocsJson, DiscoveryEncoding -Force -ErrorAction SilentlyContinue
}

Describe 'Get-DocsPythonToken diagnostics' {
    It 'reports PYTHON_TOKEN_LIMIT above 262,144 tokens (built in test code, below 1,048,576 bytes)' {
        # Arrange: NAME tokens separated by one space; whitespace is not counted.
        $exceeded = [string]::Join(' ', [System.Linq.Enumerable]::Repeat('a', 262144)) + ' a'
        $exceeded.Length | Should -BeLessThan 1048576

        # Act
        $limit = Get-DocsPythonToken -Text $exceeded

        # Assert
        $limit.Diagnostics.Count | Should -Be 1
        $limit.Diagnostics[0]['Code'] | Should -BeExactly 'PYTHON_TOKEN_LIMIT'
        $limit.Diagnostics[0]['Severity'] | Should -BeExactly 'error'
        $limit.Diagnostics[0]['Blocking'] | Should -BeTrue
    }
}
