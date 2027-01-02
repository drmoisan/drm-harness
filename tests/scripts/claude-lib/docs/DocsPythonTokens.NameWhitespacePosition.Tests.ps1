#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Position tests of NAME and WHITESPACE tokens of .claude/lib/docs/DocsPythonTokens.psm1 (issue #1307).

.DESCRIPTION
    Compares Type, Text, Line, Column, EndLine, and (for NAME tokens) IsKeyword of mixed NAME and
    WHITESPACE tokens across several lines and across the ends of the 1,024-character lexing window.
    DocsPythonTokens.Tests.ps1 covers the other token classes. The expected values of the window case
    are recorded while the input is built, so they do not come from the lexer. Inputs are in memory.
#>

BeforeAll {
    Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath '../../../../.claude/lib/docs/DocsPythonTokens.psm1') -Force -ErrorAction Stop

    function ConvertTo-TokenRecord {
        # One comparable text per token; control characters are shown as code numbers.
        param([Parameter(Mandatory)] [System.Collections.IDictionary] $Token)
        $keyword = if ($Token['Type'] -ceq 'NAME') { [string] $Token['IsKeyword'] } else { '-' }
        $text = $Token['Text'] -replace "`n", '<10>' -replace "`t", '<9>' -replace "`f", '<12>'
        return "$($Token['Type']) [$text] line $($Token['Line']) column $($Token['Column']) end $($Token['EndLine']) keyword $keyword"
    }
}

AfterAll {
    Remove-Module -Name DocsPythonTokens, DocsSourceText, DocsSurface, DocsFinding, DocsJson, DiscoveryEncoding -Force -ErrorAction SilentlyContinue
}

Describe 'Get-DocsPythonToken NAME and WHITESPACE positions (issue #1307)' {
    It 'NWP-LINES records the position of each token across lines' {
        # Act: a keyword, a case variant of a keyword, tabs, a form feed, and a line of whitespace only.
        $result = Get-DocsPythonToken -Text "def  alpha`n`t Return`n  `n`fclass x y_1 "

        # Assert
        $result.Diagnostics.Count | Should -Be 0
        @($result.Tokens | ForEach-Object { ConvertTo-TokenRecord -Token $_ }) | Should -BeExactly @(
            'NAME [def] line 1 column 0 end 1 keyword True'
            'WHITESPACE [  ] line 1 column 3 end 1 keyword -'
            'NAME [alpha] line 1 column 5 end 1 keyword False'
            'NEWLINE [<10>] line 1 column 10 end 1 keyword -'
            'WHITESPACE [<9> ] line 2 column 0 end 2 keyword -'
            'NAME [Return] line 2 column 2 end 2 keyword False'
            'NEWLINE [<10>] line 2 column 8 end 2 keyword -'
            'WHITESPACE [  ] line 3 column 0 end 3 keyword -'
            'NEWLINE [<10>] line 3 column 2 end 3 keyword -'
            'WHITESPACE [<12>] line 4 column 0 end 4 keyword -'
            'NAME [class] line 4 column 1 end 4 keyword True'
            'WHITESPACE [ ] line 4 column 6 end 4 keyword -'
            'NAME [x] line 4 column 7 end 4 keyword False'
            'WHITESPACE [ ] line 4 column 8 end 4 keyword -'
            'NAME [y_1] line 4 column 9 end 4 keyword False'
            'WHITESPACE [ ] line 4 column 12 end 4 keyword -'
        )
    }

    It 'NWP-WINDOW records the same positions when a window ends at shift <Shift>' -ForEach @(0..12 | ForEach-Object { @{ Shift = $_ } }) {
        # Arrange: about 3,000 characters in lines of 41 to 53, after a first name that moves every later token.
        $pieces = [System.Collections.Generic.List[object[]]]::new()
        $pieces.Add(@('NAME', ('n' * (1 + $Shift)), $false))
        $pieces.Add(@('NEWLINE', "`n"))
        foreach ($row in 1..60) {
            $pieces.Add(@('WHITESPACE', (' ' * (1 + ($row % 7)))))
            $pieces.Add(@('NAME', 'import', $true))
            $pieces.Add(@('WHITESPACE', "`t "))
            $pieces.Add(@('NAME', "item_$row", $false))
            $pieces.Add(@('WHITESPACE', '   '))
            $pieces.Add(@('NAME', 'as', $true))
            $pieces.Add(@('WHITESPACE', ' '))
            $pieces.Add(@('NAME', ('m' * (10 + ($row % 5))), $false))
            # The lexer normalizes the text first, which removes a newline at the end of the input.
            if ($row -lt 60) { $pieces.Add(@('NEWLINE', "`n")) }
        }
        $builder = [System.Text.StringBuilder]::new()
        $line = 1
        $column = 0
        $expected = foreach ($piece in $pieces) {
            [void] $builder.Append($piece[1])
            ConvertTo-TokenRecord -Token @{ Type = $piece[0]; Text = $piece[1]; Line = $line; Column = $column; EndLine = $line; IsKeyword = $(if ($piece.Count -gt 2) { $piece[2] }) }
            if ($piece[0] -ceq 'NEWLINE') { $line++; $column = 0 } else { $column += $piece[1].Length }
        }

        # Act
        $result = Get-DocsPythonToken -Text $builder.ToString()

        # Assert
        $builder.Length | Should -BeGreaterThan 2048 -Because 'the input must pass two window ends'
        $result.Diagnostics.Count | Should -Be 0
        (@($result.Tokens | ForEach-Object { ConvertTo-TokenRecord -Token $_ }) -join "`n") | Should -BeExactly ($expected -join "`n")
    }

    It 'NWP-LIMIT applies the token limit to <Case>' -ForEach @(
        @{ Case = 'a NAME token'; Text = "a`nb"; Limit = 2; Line = 2 }
        @{ Case = 'another token class'; Text = "a`n+"; Limit = 2; Line = 2 }
        @{ Case = 'no WHITESPACE token'; Text = 'a + '; Limit = 2; Line = $null }
    ) {
        # Arrange: a small limit, set in the module for this case only, replaces an input of 262,144 tokens.
        $module = Get-Module -Name DocsPythonTokens
        $previous = & $module { $script:DocsPythonTokenLimit }
        try {
            & $module { param($Value) $script:DocsPythonTokenLimit = $Value } $Limit

            # Act
            $result = Get-DocsPythonToken -Text $Text
        } finally {
            & $module { param($Value) $script:DocsPythonTokenLimit = $Value } $previous
        }

        # Assert
        if ($null -eq $Line) {
            $result.Diagnostics.Count | Should -Be 0
        } else {
            $result.Diagnostics.Count | Should -Be 1
            $result.Diagnostics[0]['Code'] | Should -BeExactly 'PYTHON_TOKEN_LIMIT'
            $result.Diagnostics[0]['Line'] | Should -Be $Line
        }
    }
}
