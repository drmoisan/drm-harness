#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    String escape tests of .claude/lib/discovery-validation/DiscoveryEncoding.psm1 (issue #1307).

.DESCRIPTION
    Pins the output of ConvertTo-DiscoveryJsonString, which every canonical digest depends on: each
    escape class, adjacent escapes, an escape at either end, the empty string, text that stays
    literal, and a seeded comparison with a character-by-character reference held in this file. The
    function is not exported, so it is called in the module scope. Inputs are in memory; the copy
    check reads three committed files and writes none.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $script:ModulePath = Join-Path -Path $script:RepoRoot -ChildPath '.claude/lib/discovery-validation/DiscoveryEncoding.psm1'
    Import-Module -Name $script:ModulePath -Force -ErrorAction Stop

    function ConvertTo-EscapedText {
        param([Parameter(Mandatory)] [AllowEmptyString()] [string] $Value)
        return (& (Get-Module -Name DiscoveryEncoding) { param($Text) ConvertTo-DiscoveryJsonString -Value $Text } $Value)
    }

    function Get-ReferenceText {
        # The reference: one decision per character, by integer value.
        param([Parameter(Mandatory)] [AllowEmptyString()] [string] $Value)
        $short = @{ 34 = '\"'; 92 = '\\'; 8 = '\b'; 9 = '\t'; 10 = '\n'; 12 = '\f'; 13 = '\r' }
        $builder = [System.Text.StringBuilder]::new('"')
        foreach ($character in $Value.ToCharArray()) {
            $code = [int] $character
            if ($short.ContainsKey($code)) { [void] $builder.Append($short[$code]) }
            elseif ($code -lt 0x20) { [void] $builder.Append('\u00').Append($code.ToString('x2')) }
            else { [void] $builder.Append($character) }
        }
        return $builder.Append('"').ToString()
    }
}

AfterAll {
    Remove-Module -Name DiscoveryEncoding -Force -ErrorAction SilentlyContinue
}

Describe 'ConvertTo-DiscoveryJsonString escapes (issue #1307)' {
    It 'ENC-SHORT writes code <Code> as <Escape>' -ForEach @(
        @{ Code = 34; Escape = '\"' }
        @{ Code = 92; Escape = '\\' }
        @{ Code = 8; Escape = '\b' }
        @{ Code = 9; Escape = '\t' }
        @{ Code = 10; Escape = '\n' }
        @{ Code = 12; Escape = '\f' }
        @{ Code = 13; Escape = '\r' }
    ) {
        ConvertTo-EscapedText -Value "a$([char] $Code)b" | Should -BeExactly ('"a' + $Escape + 'b"')
    }

    It 'ENC-C0 writes every other C0 control as \u00xx with lowercase digits' {
        foreach ($code in @(0..31 | Where-Object { $_ -notin 8, 9, 10, 12, 13 })) {
            ConvertTo-EscapedText -Value "$([char] $code)" | Should -BeExactly ('"\u00' + ('{0:x2}' -f $code) + '"') -Because "code $code has no short form"
        }
    }

    It 'ENC-LITERAL keeps <Name> literal' -ForEach @(
        @{ Name = 'U+007F'; Text = "$([char] 0x7F)" }
        @{ Name = 'U+2028'; Text = "$([char] 0x2028)" }
        @{ Name = 'a surrogate pair'; Text = [char]::ConvertFromUtf32(0x1F600) }
        @{ Name = 'a lone high surrogate'; Text = "$([char] 0xD83D)" }
        @{ Name = 'a lone low surrogate'; Text = "$([char] 0xDE00)" }
        @{ Name = 'a solidus'; Text = '/' }
    ) {
        $actual = ConvertTo-EscapedText -Value $Text
        [string]::Equals($actual, '"' + $Text + '"', [System.StringComparison]::Ordinal) | Should -BeTrue
    }

    It 'ENC-ADJACENT writes adjacent escapes in order' {
        ConvertTo-EscapedText -Value "x`r`n`t`"\$([char] 1)y" | Should -BeExactly '"x\r\n\t\"\\\u0001y"'
    }

    It 'ENC-START writes an escape at the start' {
        ConvertTo-EscapedText -Value "`nabc" | Should -BeExactly '"\nabc"'
    }

    It 'ENC-END writes an escape at the end' {
        ConvertTo-EscapedText -Value 'abc"' | Should -BeExactly '"abc\""'
    }

    It 'ENC-EMPTY writes the empty string as two quotes' {
        ConvertTo-EscapedText -Value '' | Should -BeExactly '""'
    }

    It 'ENC-NON-ASCII keeps non-ASCII text around an escape' {
        $text = "$([char] 0xE9)$([char] 0x65E5)"
        ConvertTo-EscapedText -Value "$text`t$text" | Should -BeExactly ('"' + $text + '\t' + $text + '"')
    }

    It 'ENC-SEEDED equals the reference for 400 seeded strings' {
        # Arrange: half of the alphabet is escaped, so runs of every length occur.
        $seed = 1307
        $random = [System.Random]::new($seed)
        $alphabet = @(0..31) + @(34, 92, 32, 47, 65, 97, 122, 0x7F, 0xE9, 0x2028, 0xD83D, 0xDE00, 0xFFFF)

        # Act and assert
        foreach ($case in 1..400) {
            $value = -join @(for ($index = $random.Next(0, 60); $index -gt 0; $index--) { [char] $(if ($random.Next(0, 3) -eq 0) { $alphabet[$random.Next(0, $alphabet.Count)] } else { $random.Next(97, 123) }) })
            $equal = [string]::Equals((ConvertTo-EscapedText -Value $value), (Get-ReferenceText -Value $value), [System.StringComparison]::Ordinal)
            $equal | Should -BeTrue -Because "seed $seed, case $case, codes $(@($value.ToCharArray() | ForEach-Object { [int] $_ }) -join ' ')"
        }
    }

    It 'ENC-NOT-EXPORTED keeps the function private' {
        (Get-Module -Name DiscoveryEncoding).ExportedFunctions.Keys | Should -Not -Contain 'ConvertTo-DiscoveryJsonString'
    }

    It 'ENC-COPIES keeps <Copy> equal to the runtime module' -ForEach @(
        @{ Copy = 'extensions/drm-harness/resources/lib/discovery-validation/DiscoveryEncoding.psm1' }
        @{ Copy = 'extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryEncoding.psm1' }
    ) {
        $source = [System.IO.File]::ReadAllBytes($script:ModulePath)
        $bytes = [System.IO.File]::ReadAllBytes((Join-Path -Path $script:RepoRoot -ChildPath $Copy))
        [System.Convert]::ToHexString($bytes) -ceq [System.Convert]::ToHexString($source) | Should -BeTrue -Because "$Copy is a byte-identical copy"
    }
}
