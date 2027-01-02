#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the text rules of the UX implementation handoff document module (issue #1330).

.DESCRIPTION
    Pure functions over in-memory values. The writer tests of UxImplementationHandoff.Render.Tests.ps1
    cover the citation list and the entry shape.
#>

BeforeAll {
    $script:LibraryRoot = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/ux-workflow").Path
    Import-Module (Join-Path $script:LibraryRoot 'UxHandoffDocument.psm1') -Force -ErrorAction Stop
}

AfterAll {
    Remove-Module -Name UxHandoffDocument -Force -ErrorAction SilentlyContinue
}

Describe 'UxHandoffDocument' {
    Context 'ConvertTo-UxHandoffAscii' {
        It 'renders <Case>' -ForEach @(
            @{ Case = 'a null text as an empty text'; Text = $null; Expected = '' }
            @{ Case = 'CRLF and a lone CR as LF'; Text = "a`r`nb`rc"; Expected = "a`nb`nc" }
            @{ Case = 'a tab as written'; Text = "a`tb"; Expected = "a`tb" }
            @{ Case = 'a form feed as its code'; Text = "a$([char]0x0C)b"; Expected = 'aU+000Cb' }
            @{ Case = 'the delete character as its code'; Text = "a$([char]0x7F)"; Expected = 'aU+007F' }
            @{ Case = 'a surrogate pair as one code point'; Text = [char]::ConvertFromUtf32(0x1F600); Expected = 'U+1F600' }
            @{ Case = 'an unpaired surrogate as its code'; Text = "$([char]0xD83D)x"; Expected = 'U+D83Dx' }
        ) {
            ConvertTo-UxHandoffAscii -Text $Text | Should -BeExactly $Expected
        }

        It 'renders one line with Inline' {
            ConvertTo-UxHandoffAscii -Text "a`r`n`tb`nc" -Inline | Should -BeExactly 'a b c'
        }
    }

    Context 'ConvertTo-UxHandoffBlock' {
        It 'renders <Case>' -ForEach @(
            @{ Case = 'null'; Value = $null; Expected = @('none') }
            @{ Case = 'a number in the invariant culture'; Value = 1.5; Expected = @('1.5') }
            @{ Case = 'a boolean'; Value = $true; Expected = @('true') }
            @{ Case = 'a text without its outer line ends'; Value = "`na`n`nb`n"; Expected = @('a', '', 'b') }
            @{ Case = 'a multi-line list item with an indent'; Value = @("a`n## b", 'c'); Expected = @('- a', '   ## b', '- c') }
            @{ Case = 'object members in ordinal order'; Value = 'replaced below'; Expected = $null }
            @{ Case = 'an object in a list'; Value = @(, @{ k = @{ n = 2 } }); Expected = @('- - k:', '    - n: 2') }
        ) {
            if ($null -eq $Expected) {
                # A case-sensitive table, as the JSON reader of the library returns it.
                $Value = ConvertFrom-Json -InputObject '{ "b": "x", "B": "y", "a": ["p", "q"] }' -AsHashtable
                $Expected = @('- B: y', '- a:', '  - p', '  - q', '- b: x')
            }

            $line = & (Get-Module UxHandoffDocument) { param($Item) ConvertTo-UxHandoffBlock -Value $Item } $Value

            @($line) | Should -BeExactly $Expected
        }
    }

    Context 'Get-UxHandoffInputDefect' {
        It 'returns the first missing member of an empty input' {
            Get-UxHandoffInputDefect -WorkflowSlug 'sample' -SliceNumber 1 -InputObject @{} | Should -BeExactly 'the member workflow_slug is missing or empty'
        }
    }
}
