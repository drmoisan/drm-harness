#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Token limit of .claude/lib/docs/DocsPythonTokens.psm1: a text of exactly 262,144 tokens is accepted
    (issue #1376).

.DESCRIPTION
    Divided from DocsPythonTokens.Tests.ps1. The text is built in test code and stays in memory.
    DocsPythonTokens.LimitExceeded.Tests.ps1 holds the case above the limit.
#>

BeforeAll {
    $script:LibraryRoot = Join-Path -Path $PSScriptRoot -ChildPath '../../../../.claude/lib'
    Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath 'docs/DocsPythonTokens.psm1') -Force -ErrorAction Stop
}

AfterAll {
    Remove-Module -Name DocsPythonTokens, DocsSourceText, DocsSurface, DocsFinding, DocsJson, DiscoveryEncoding -Force -ErrorAction SilentlyContinue
}

Describe 'Get-DocsPythonToken diagnostics' {
    It 'accepts exactly 262,144 tokens (built in test code, below 1,048,576 bytes)' {
        # Arrange: NAME tokens separated by one space; whitespace is not counted.
        $accepted = [string]::Join(' ', [System.Linq.Enumerable]::Repeat('a', 262144))

        # Act
        $ok = Get-DocsPythonToken -Text $accepted

        # Assert: the count uses a foreach statement, which is faster than a pipeline over this many tokens.
        $nameCount = 0
        foreach ($token in $ok.Tokens) { if ($token['Type'] -ceq 'NAME') { $nameCount++ } }
        $ok.Diagnostics.Count | Should -Be 0
        $nameCount | Should -Be 262144
    }
}
