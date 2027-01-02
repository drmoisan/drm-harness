#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the pure lexical helpers of the UX write boundary command extraction, over both copies (issue #1327).

.DESCRIPTION
    Every command text and path is a synthetic fixture. The functions under test are pure: no
    command is run, and no file is created or read apart from the file under test, which is
    parsed for the two text checks. In a fixture text the token {N} stands for a line feed and
    {T} for a tab.
#>

BeforeDiscovery {
    $script:BodyForm = @(
        # L2: the body of a quoted substitution.
        @{ Form = 'a quoted $( )'; Text = 'FIXTURE="$(touch src/fixture.ts)"'; Expected = @('touch src/fixture.ts') }
        @{ Form = 'a quoted backtick pair'; Text = 'FIXTURE="`touch src/fixture.ts`"'; Expected = @('touch src/fixture.ts') }
        @{ Form = 'a body with a quoted string that holds an apostrophe'; Text = 'FIXTURE="$(echo "fixture''s"; touch src/fixture.ts)"'; Expected = @('echo "fixture''s"; touch src/fixture.ts') }
        @{ Form = 'a body with a case pattern'; Text = 'FIXTURE="$(case fixture in fixture) touch src/fixture.ts ;; esac)"'; Expected = @('case fixture in fixture) touch src/fixture.ts ;; esac') }
        @{ Form = 'a body with a comment that holds a closer'; Text = 'FIXTURE="$(true # fixture ){N}touch src/fixture.ts)"'; Expected = @('true # fixture ){N}touch src/fixture.ts') }
        @{ Form = 'a body with ${ } that holds a closer'; Text = 'FIXTURE="$(echo ${FIXTURE//)/}; touch src/fixture.ts)"'; Expected = @('echo ${FIXTURE//)/}; touch src/fixture.ts') }
        @{ Form = 'a body with a heredoc that holds a closer'; Text = 'FIXTURE="$(cat <<''FIXTURE''{N}fixture ){N}FIXTURE{N}touch src/fixture.ts)"'; Expected = @('cat <<''FIXTURE''{N}fixture ){N}FIXTURE{N}touch src/fixture.ts') }
        @{ Form = 'a body with a subshell'; Text = 'FIXTURE="$( (touch src/fixture.ts) )"'; Expected = @(' (touch src/fixture.ts) ') }
        @{ Form = 'two bodies in one string, in source order'; Text = 'echo "$(touch src/fixture-a.ts) and $(touch src/fixture-b.ts)"'; Expected = @('touch src/fixture-a.ts', 'touch src/fixture-b.ts') }
        @{ Form = 'a nested quoted $( ), as its outermost body only'; Text = 'echo "$(echo "$(touch src/fixture.ts)")"'; Expected = @('echo "$(touch src/fixture.ts)"') }
        # L3: an expanded heredoc body.
        @{ Form = 'a $( ) in an expanded heredoc body'; Text = 'cat <<FIXTURE{N}fixture $(touch src/fixture.ts) text{N}FIXTURE'; Expected = @('touch src/fixture.ts') }
        @{ Form = 'a backtick pair in an expanded heredoc body'; Text = 'cat <<FIXTURE{N}`touch src/fixture.ts`{N}FIXTURE'; Expected = @('touch src/fixture.ts') }
        # L4: backtick text.
        @{ Form = 'a quoted backtick body with escaped backticks, text without the backslashes'; Text = 'echo "`echo \`touch src/fixture.ts\``"'; Expected = @('echo `touch src/fixture.ts`') }
        @{ Form = 'an unquoted backtick body with escaped backticks'; Text = 'echo `echo \`touch src/fixture.ts\``'; Expected = @('echo `touch src/fixture.ts`') }
        @{ Form = 'a quoted backtick body with an escaped dollar and an escaped backslash'; Text = 'echo "`echo \$FIXTURE \\\\fixture`"'; Expected = @('echo $FIXTURE \\fixture') }
    )
    $script:NoBodyForm = @(
        @{ Form = 'a heredoc with a single-quoted delimiter'; Text = 'cat <<''FIXTURE''{N}$(touch src/fixture.ts){N}FIXTURE' }
        @{ Form = 'a heredoc with a backslash in the delimiter'; Text = 'cat <<\FIXTURE{N}$(touch src/fixture.ts){N}\FIXTURE' }
        @{ Form = 'single-quoted text'; Text = 'echo ''$(touch src/fixture.ts)''' }
        @{ Form = 'an escaped dollar in double quotes'; Text = 'echo "\$(touch src/fixture.ts)"' }
        @{ Form = 'an escaped backtick in double quotes'; Text = 'echo "\`touch src/fixture.ts\`"' }
        @{ Form = 'an unquoted $( )'; Text = 'echo $(touch src/fixture.ts)' }
        @{ Form = 'an unquoted backtick pair with no escaped backtick'; Text = 'echo `touch src/fixture.ts`' }
        @{ Form = 'an empty text'; Text = '' }
    )
}

Describe 'ux-write-boundary-command-scan.ps1 in <Copy>' -ForEach @(
    @{ Copy = '.claude/hooks' }
    @{ Copy = '.codex/hooks' }
) {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
        $script:ScanPath = Join-Path $script:RepoRoot "$Copy/ux-write-boundary-command-scan.ps1"
        . (Join-Path $script:RepoRoot "$Copy/hook-command-scanner.ps1")
        . $script:ScanPath
        . (Join-Path $script:RepoRoot "$Copy/ux-write-boundary-command-structure.ps1")

        function ConvertTo-FixtureText {
            <# .SYNOPSIS Return a fixture text with {N} as a line feed and {T} as a tab. #>
            param([AllowEmptyString()] [string] $Text)
            return $Text.Replace('{N}', "`n").Replace('{T}', "`t")
        }

        function Get-FixtureLexicalResult {
            <# .SYNOPSIS Return the result of the lexical pass for a fixture text. #>
            param([AllowEmptyString()] [string] $Text)
            return ConvertTo-UxWriteBoundaryCommandText -CommandText (ConvertTo-FixtureText -Text $Text)
        }

        function Get-FixtureUnitToken {
            <# .SYNOPSIS Return the unit tokens of the first scanner record of a fixture text. #>
            param([string] $Text)
            $record = @(Read-CommandLineSegment -CommandText (ConvertTo-FixtureText -Text $Text))
            return ConvertTo-UxWriteBoundaryCommandUnitToken -Record $record[0]
        }

        function Get-FixtureWrittenText {
            <# .SYNOPSIS Return the token-to-written-text record of a fixture text and the count of quoted bodies that no token held. #>
            param([string] $Text)
            $result = Get-FixtureLexicalResult -Text $Text
            $map = [System.Collections.Generic.Dictionary[string, string]]::new([System.StringComparer]::Ordinal)
            $queue = [System.Collections.Generic.Queue[object]]::new()
            foreach ($item in $result.Body) { if ($item.Quoted) { $queue.Enqueue($item) } }
            foreach ($record in @(Read-CommandLineSegment -CommandText $result.Text)) {
                Add-UxWriteBoundaryCommandOperandText -Map $map -Token (ConvertTo-UxWriteBoundaryCommandUnitToken -Record $record).Token -Body $queue
            }
            return @{ Map = $map; Left = $queue.Count }
        }

        function Get-FixtureCode {
            <# .SYNOPSIS Return the comment-stripped token text of the file under test. #>
            $token = $null
            $null = [System.Management.Automation.Language.Parser]::ParseFile($script:ScanPath, [ref] $token, [ref] $null)
            return (@($token | Where-Object { $_.Kind -ne [System.Management.Automation.Language.TokenKind]::Comment }) | ForEach-Object { $_.Text }) -join ' '
        }
    }

    Context 'comments (L1)' {
        It 'blanks <Form> and keeps the text length' -ForEach @(
            @{ Form = 'a trailing comment'; Text = 'rm src/fixture.ts # fixture note'; Expected = 'rm src/fixture.ts               ' }
            @{ Form = 'a whole-line comment'; Text = '# fixture note{N}touch src/fixture.ts'; Expected = '              {N}touch src/fixture.ts' }
            @{ Form = 'a comment that holds an apostrophe'; Text = 'true # fixture''s note{N}touch src/fixture.ts'; Expected = 'true                 {N}touch src/fixture.ts' }
            @{ Form = 'a comment after a semicolon with no space'; Text = 'true;# fixture note'; Expected = 'true;              ' }
        ) {
            $result = Get-FixtureLexicalResult -Text $Text

            $result.Text | Should -BeExactly (ConvertTo-FixtureText -Text $Expected)
            $result.Text.Length | Should -Be (ConvertTo-FixtureText -Text $Text).Length
            @($result.Body).Count | Should -Be 0
        }

        It 'keeps <Form> that is not a comment' -ForEach @(
            @{ Form = 'a hash inside a word'; Text = 'echo fixture#name' }
            @{ Form = 'the argument count $#'; Text = 'echo $#' }
            @{ Form = 'the length expansion ${#FIXTURE}'; Text = 'echo ${#FIXTURE}' }
            @{ Form = 'a hash after a blank inside ${ }'; Text = 'echo ${FIXTURE/a/ #b}' }
            @{ Form = 'a hash in double quotes'; Text = 'echo "fixture # text"' }
            @{ Form = 'a hash in single quotes'; Text = 'echo ''fixture # text''' }
            @{ Form = 'a hash in a heredoc body'; Text = 'cat <<FIXTURE{N}fixture # text{N}FIXTURE' }
            @{ Form = 'an escaped hash'; Text = 'echo \# fixture' }
        ) {
            $result = Get-FixtureLexicalResult -Text $Text

            $result.Text | Should -BeExactly (ConvertTo-FixtureText -Text $Text)
        }
    }

    Context 'bodies (L2 to L6)' {
        It 'returns the body of <Form>' -ForEach $script:BodyForm {
            $result = Get-FixtureLexicalResult -Text $Text

            @($result.Body | ForEach-Object { $_.Text }) | Should -BeExactly @($Expected | ForEach-Object { ConvertTo-FixtureText -Text $_ })
            @($result.Body | Where-Object { -not $_.Terminated }).Count | Should -Be 0 -Because 'each body has its closer'
            $result.Text.Length | Should -Be (ConvertTo-FixtureText -Text $Text).Length
        }

        It 'returns no body for <Form>' -ForEach $script:NoBodyForm {
            $result = Get-FixtureLexicalResult -Text $Text

            @($result.Body).Count | Should -Be 0
            $result.Text | Should -BeExactly (ConvertTo-FixtureText -Text $Text)
        }

        It 'blanks the interior of a quoted body and keeps line feeds' {
            $result = Get-FixtureLexicalResult -Text 'FIXTURE="$(echo fixture{N}touch src/fixture.ts)" && echo "`date`"'

            $result.Text | Should -BeExactly (ConvertTo-FixtureText -Text 'FIXTURE="$(            {N}                    )" && echo "`    `"')
            @($result.Body | ForEach-Object { $_.Text }) | Should -BeExactly @((ConvertTo-FixtureText -Text 'echo fixture{N}touch src/fixture.ts'), 'date')
        }

        It 'marks the body of <Form> as not terminated' -ForEach @(
            @{ Form = 'a missing closer'; Text = 'FIXTURE="$(touch src/fixture.ts'; Expected = 'touch src/fixture.ts' }
            @{ Form = 'the word case without esac'; Text = 'FIXTURE="$(echo case; touch src/fixture.ts)"'; Expected = 'echo case; touch src/fixture.ts)"' }
            @{ Form = 'an expanded heredoc body that ends inside a substitution'; Text = 'cat <<FIXTURE{N}fixture $(touch src/fixture.ts{N}FIXTURE{N}rm src/fixture-b.ts'; Expected = 'touch src/fixture.ts{N}FIXTURE{N}' }
            @{ Form = 'a quoted backtick with no second backtick'; Text = 'FIXTURE="`touch src/fixture.ts'; Expected = 'touch src/fixture.ts' }
        ) {
            $result = Get-FixtureLexicalResult -Text $Text

            @($result.Body).Count | Should -Be 1
            $result.Body[0].Terminated | Should -BeFalse
            $result.Body[0].Text | Should -BeExactly (ConvertTo-FixtureText -Text $Expected)
        }
    }

    Context 'the descriptor-join operator (L7)' {
        It 'replaces the ampersand of a descriptor-join operator before <Form>' -ForEach @(
            @{ Form = 'a $( )'; Text = 'echo fixture >&$(echo fixture-name)'; Expected = 'echo fixture > $(echo fixture-name)' }
            @{ Form = 'a blank and a $( )'; Text = 'echo fixture >& $(echo fixture-name)'; Expected = 'echo fixture >  $(echo fixture-name)' }
            @{ Form = 'a backtick'; Text = 'echo fixture >&`echo fixture-name`'; Expected = 'echo fixture > `echo fixture-name`' }
        ) {
            (Get-FixtureLexicalResult -Text $Text).Text | Should -BeExactly $Expected
        }

        It 'keeps the ampersand of <Form>' -ForEach @(
            @{ Form = 'a descriptor-join operator before a word'; Text = 'echo fixture >&out/fixture.log' }
            @{ Form = 'a descriptor duplication'; Text = 'echo fixture 2>&1' }
            @{ Form = 'a background operator before a substitution'; Text = 'true & $(echo fixture-name)' }
            @{ Form = 'an escaped operator before a substitution'; Text = 'echo fixture \>&$(echo fixture-name)' }
        ) {
            (Get-FixtureLexicalResult -Text $Text).Text | Should -BeExactly $Text
        }
    }

    Context 'unit tokens (rule T)' {
        It 'returns the tokens of <Form> as before the split' -ForEach @(
            @{ Form = 'an attached output operator'; Text = 'echo fixture>out/fixture.txt'; Expected = @('echo', 'fixture', '>', 'out/fixture.txt') }
            @{ Form = 'an input operator marker'; Text = 'cat <in/fixture.txt'; Expected = @('cat', [string] [char] 1, 'in/fixture.txt') }
            @{ Form = 'a line continuation'; Text = 'rm \{N} src/fixture.ts'; Expected = @('rm', 'src/fixture.ts') }
        ) {
            $result = Get-FixtureUnitToken -Text $Text

            @($result.Token) | Should -BeExactly $Expected
            $result.FailClosed | Should -BeFalse
        }

        It 'returns the tokens of a record without scan text with its fail-closed flag as before the split' {
            $result = ConvertTo-UxWriteBoundaryCommandUnitToken -Record ([pscustomobject]@{ Tokens = @('echo', 'fixture>out/fixture.txt'); Delimiter = '' })

            @($result.Token) | Should -BeExactly @('echo', 'fixture>out/fixture.txt')
            $result.FailClosed | Should -BeTrue
        }

        It 'keeps an operand whole across <Form>' -ForEach @(
            @{ Form = 'an escaped space'; Text = 'rm src/fixture\ file.ts' }
            @{ Form = 'an escaped tab'; Text = 'rm src/fixture\{T}file.ts' }
        ) {
            $result = Get-FixtureUnitToken -Text $Text

            @($result.Token) | Should -BeExactly @('rm', 'src/fixture file.ts')
            $result.FailClosed | Should -BeFalse
        }
    }

    Context 'hidden heredoc text (rule H)' {
        It 'returns the text that a heredoc without its delimiter line hides' {
            $record = @(Read-CommandLineSegment -CommandText (ConvertTo-FixtureText -Text 'echo $((1<<2)){N}rm src/fixture.ts')) | Where-Object { $_.Unbalanced }

            Get-UxWriteBoundaryCommandHiddenText -Record $record | Should -BeExactly (ConvertTo-FixtureText -Text '{N}rm src/fixture.ts')
        }

        It 'returns no hidden text for <Form>' -ForEach @(
            @{ Form = 'a record that is balanced'; Text = 'cat <<FIXTURE{N}rm src/fixture.ts{N}FIXTURE' }
            @{ Form = 'a record with an open quote and no heredoc'; Text = 'echo "fixture' }
        ) {
            foreach ($record in @(Read-CommandLineSegment -CommandText (ConvertTo-FixtureText -Text $Text))) {
                Get-UxWriteBoundaryCommandHiddenText -Record $record | Should -BeExactly ''
            }
        }

        It 'returns no hidden text for a record without scan text' {
            Get-UxWriteBoundaryCommandHiddenText -Record ([pscustomobject]@{ RawText = 'rm src/fixture.ts'; Unbalanced = $true }) | Should -BeExactly ''
        }
    }

    Context 'written operand text' {
        It 'records the written text of a token that holds <Form>' -ForEach @(
            @{ Form = 'a quoted $( )'; Text = 'rm "src/main/$(basename fixture-name)"'; Token = 'src/main/$(                     )'; Expected = 'src/main/$(basename fixture-name)' }
            @{ Form = 'a quoted backtick pair with an escaped backtick'; Text = 'rm "`echo fixture\`s`.ts"'; Token = '`               `.ts'; Expected = '`echo fixture\`s`.ts' }
            @{ Form = 'two quoted bodies'; Text = 'rm "$(echo fixture-a)/$(echo fixture-bb)"'; Token = '$(              )/$(               )'; Expected = '$(echo fixture-a)/$(echo fixture-bb)' }
            @{ Form = 'a quoted body with a line feed'; Text = 'rm "src/$(echo fixture{N}name).ts"'; Token = 'src/$(            {N}    ).ts'; Expected = 'src/$(echo fixture{N}name).ts' }
            @{ Form = 'a quoted body without its closer'; Text = 'rm "src/$(echo fixture-name'; Token = 'src/$(                 '; Expected = 'src/$(echo fixture-name' }
        ) {
            $written = Get-FixtureWrittenText -Text $Text

            $written.Map[(ConvertTo-FixtureText -Text $Token)] | Should -BeExactly (ConvertTo-FixtureText -Text $Expected)
            $written.Map.Count | Should -Be 1
            $written.Left | Should -Be 0
        }

        It 'records a token text that stands for two written texts as itself' {
            $written = Get-FixtureWrittenText -Text 'rm "$(echo fixture-a)" "$(echo fixture-b)"'

            $written.Map['$(              )'] | Should -BeExactly '$(              )'
            $written.Left | Should -Be 0
        }

        It 'records nothing for <Form>' -ForEach @(
            @{ Form = 'a text without a quoted body'; Text = 'rm src/fixture.ts' }
            @{ Form = 'a body in an expanded heredoc body, which no token holds'; Text = 'cat <<FIXTURE{N}fixture $(touch src/fixture.ts) text{N}FIXTURE' }
        ) {
            $written = Get-FixtureWrittenText -Text $Text

            $written.Map.Count | Should -Be 0
            $written.Left | Should -Be 0
        }
    }

    Context 'purity' {
        It 'imports nothing and performs no I/O' {
            $code = Get-FixtureCode
            foreach ($forbidden in 'Set-Content', 'Add-Content', 'Out-File', 'New-Item', 'WriteAllText', 'WriteAllBytes', 'Import-Module', 'Get-Content', 'ReadAllText') {
                $code.Contains($forbidden) | Should -BeFalse -Because "the scan file must not use $forbidden"
            }
            $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:ScanPath, [ref] $null, [ref] $null)
            $dotSource = @($ast.FindAll({
                        param($node)
                        $node -is [System.Management.Automation.Language.CommandAst] -and $node.InvocationOperator -eq [System.Management.Automation.Language.TokenKind]::Dot
                    }, $true))

            $dotSource.Count | Should -Be 0 -Because 'the scan file dot-sources nothing'
        }

        It 'reads no environment variable' {
            $code = Get-FixtureCode

            foreach ($forbidden in '$env:', 'Env:', 'GetEnvironmentVariable') {
                $code.Contains($forbidden) | Should -BeFalse -Because "the scan file must not read the environment ($forbidden)"
            }
        }
    }
}
