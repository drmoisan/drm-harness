#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the structure reader of the Bash write-target extraction of the UX write boundary, over both copies (issue #1327).

.DESCRIPTION
    The structure reader decides whether a command text holds plain forms only, and writes the
    three quote-blind texts of a text that does not. Every command text, path, and name is a
    synthetic fixture. In a text, {N} is a line feed, {T} a tab, {R} a carriage return, {U} the
    character U+0001, {S} a no-break space (U+00A0), and {E} the letter e with an acute accent.
    The functions under test are pure: no command is run, and no file is created or read apart
    from the file under test and the command file, which are parsed for the text checks.
#>

Describe 'ux-write-boundary-command-structure.ps1 in <Copy>' -ForEach @(
    @{ Copy = '.claude/hooks' }
    @{ Copy = '.codex/hooks' }
) {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
        $script:StructurePath = Join-Path $script:RepoRoot "$Copy/ux-write-boundary-command-structure.ps1"
        . (Join-Path $script:RepoRoot "$Copy/hook-command-scanner.ps1")
        . $script:StructurePath

        function ConvertTo-FixtureText {
            <# .SYNOPSIS Return a fixture text with its placeholders written as characters. #>
            param([AllowEmptyString()] [string] $Text)
            return $Text.Replace('{N}', "`n").Replace('{T}', "`t").Replace('{R}', "`r").Replace('{U}', [string] [char] 1).Replace('{S}', [string] [char] 0xA0).Replace('{E}', [string] [char] 0xE9)
        }

        function Get-FixtureStructure {
            <# .SYNOPSIS Return the structure of a fixture text. #>
            param([AllowEmptyString()] [string] $Text)
            return Read-UxWriteBoundaryCommandStructure -CommandText (ConvertTo-FixtureText -Text $Text)
        }

        function Get-FixtureAst {
            <# .SYNOPSIS Return the syntax tree of a script file. #>
            param([string] $Path)
            return [System.Management.Automation.Language.Parser]::ParseFile($Path, [ref] $null, [ref] $null)
        }
    }

    Context 'plain forms' {
        It 'resolves <Form>' -ForEach @(
            @{ Form = 'characters: a tab, a line feed, and printable ASCII'; Text = 'echo fixture{T}text{N}echo fixture~' }
            @{ Form = 'word: a word with punctuation that is no operator'; Text = 'echo fixture-a_b.c,d:e=f+g%h@i/j^k!l?m*n [o]' }
            @{ Form = 'operator: ;'; Text = 'true ; echo fixture' }
            @{ Form = 'operator: &'; Text = 'true & echo fixture' }
            @{ Form = 'operator: &&'; Text = 'true && echo fixture' }
            @{ Form = 'operator: a pipe'; Text = 'true | cat' }
            @{ Form = 'operator: ||'; Text = 'false || echo fixture' }
            @{ Form = 'operator: >'; Text = 'echo fixture > out/fixture.log' }
            @{ Form = 'operator: >>'; Text = 'echo fixture >> out/fixture.log' }
            @{ Form = 'operator: <'; Text = 'cat < fixture-in.txt' }
            @{ Form = 'operator: <>'; Text = 'cat 3<> out/fixture.log' }
            @{ Form = 'operator: <<<'; Text = 'cat <<< fixture' }
            @{ Form = 'operator: >&'; Text = 'echo fixture 2>&1' }
            @{ Form = 'operator: <&'; Text = 'cat <&3' }
            @{ Form = 'operator: &>'; Text = 'echo fixture &> out/fixture.log' }
            @{ Form = 'operator: &>>'; Text = 'echo fixture &>> out/fixture.log' }
            @{ Form = 'comment: at the start of the text'; Text = '# fixture note{N}echo fixture' }
            @{ Form = 'comment: after a line feed'; Text = 'echo fixture{N}# fixture''s "note" $( `{N}echo fixture' }
            @{ Form = 'comment: after a tab'; Text = 'echo fixture{T}# fixture note' }
            @{ Form = 'comment: a non-ASCII letter'; Text = 'echo fixture # fixtur{E}' }
            @{ Form = 'single-quoted: a span with operators and a non-ASCII letter'; Text = 'echo ''fixture; $(text) `x` > #y fixtur{E}''' }
            @{ Form = 'double-quoted: a span with a backslash pair and a non-ASCII letter'; Text = 'echo "fixture; \$(text) > #y \n fixtur{E}"' }
            @{ Form = 'double-quoted: a $ before the closing quote'; Text = 'grep "fixture$" fixture-notes.txt' }
            @{ Form = 'dollar: a variable as an argument'; Text = 'echo $FIXTURE ${FIXTURE} "$FIXTURE" $? $$ $! $@ $* $1 $' }
            @{ Form = 'dollar: a variable in an assignment word'; Text = 'FIXTURE=$HOME/fixture FIXTURE+="$HOME" echo fixture' }
            @{ Form = 'dollar: a variable as the operand of a redirection'; Text = '>$FIXTURE echo fixture 2> "$FIXTURE"' }
            @{ Form = 'backslash-pair: an escaped blank before a letter'; Text = 'echo fixture\ name fixture\{T}name' }
            @{ Form = 'parentheses: a subshell'; Text = '(echo fixture; echo fixture) | cat' }
            @{ Form = 'parentheses: a command substitution'; Text = 'FIXTURE=$(echo fixture) echo $(echo fixture)' }
            @{ Form = 'parentheses: a command substitution where a command word can stand'; Text = '$(echo fixture-tool) fixture' }
            @{ Form = 'parentheses: nested plain parentheses'; Text = 'echo $(echo $( (echo fixture) ))' }
            @{ Form = 'parentheses: a case statement with parenthesized patterns and no ;;'; Text = 'case fixture in (fixture) echo fixture; esac' }
            @{ Form = 'word: a [[ ]] test without =~'; Text = '[[ -n fixture && fixture == fix* ]] && echo fixture' }
            @{ Form = 'heredoc: a bare delimiter'; Text = 'cat <<FIXTURE{N}fixture $FIXTURE $ ''text" fixtur{E}{N}FIXTURE{N}echo fixture' }
            @{ Form = 'heredoc: a single-quoted delimiter'; Text = 'cat <<''FIXTURE'' > out/fixture.log{N}fixture $(text) `text` \{N}FIXTURE' }
            @{ Form = 'heredoc: the <<- operator'; Text = 'cat <<-FIXTURE{N}{T}fixture text{N}{T}FIXTURE{N}echo fixture' }
            @{ Form = 'message-heredoc: a body that holds a parenthesis and a quote character'; Text = 'git commit -m "$(cat <<''FIXTURE''{N}fixture (note) "text" ''s `x`{N}FIXTURE{N})"; echo fixture' }
        ) {
            $structure = Get-FixtureStructure -Text $Text

            $structure.Reason | Should -BeExactly '' -Because 'every character is accounted for by a plain form'
            $structure.Resolved | Should -BeTrue
        }

        It 'reports <Form> as outside the plain forms with the reason <Reason>' -ForEach @(
            @{ Reason = 'quote'; Form = 'an ANSI-C string'; Text = 'echo $''fixture\''s''' }
            @{ Reason = 'quote'; Form = 'a locale string'; Text = 'echo $"fixture"' }
            @{ Reason = 'quote'; Form = 'an unterminated single-quoted span'; Text = 'echo ''fixture' }
            @{ Reason = 'quote'; Form = 'an unterminated double-quoted span'; Text = 'echo "fixture' }
            @{ Reason = 'backtick'; Form = 'a backtick substitution'; Text = 'echo `date`' }
            @{ Reason = 'backtick'; Form = 'a backtick in a double-quoted span'; Text = 'echo "`date`"' }
            @{ Reason = 'dollar'; Form = 'an arithmetic expansion'; Text = 'echo $((1 + 2))' }
            @{ Reason = 'dollar'; Form = 'arithmetic brackets'; Text = 'echo $[1 + 2]' }
            @{ Reason = 'dollar'; Form = 'an expansion with a default'; Text = 'echo ${FIXTURE:-fixture}' }
            @{ Reason = 'dollar'; Form = 'a substitution in a double-quoted span'; Text = 'echo "$(date)"' }
            @{ Reason = 'dollar'; Form = 'a hash after a dollar sign'; Text = 'echo $#' }
            @{ Reason = 'dollar'; Form = 'a variable as the first word'; Text = '$FIXTURE --version' }
            @{ Reason = 'dollar'; Form = 'a braced variable after an assignment word'; Text = 'FIXTURE=1 ${FIXTURE} fixture' }
            @{ Reason = 'dollar'; Form = 'a quoted variable after a prefix word and an option'; Text = 'sudo -n "$FIXTURE" fixture' }
            @{ Reason = 'dollar'; Form = 'a variable with a following path as the first word after a pipe'; Text = 'true | $FIXTURE/bin/fixture' }
            @{ Reason = 'dollar'; Form = 'a variable before a substitution where a command word can stand'; Text = '$FIXTURE$(echo fixture-tool) fixture' }
            @{ Reason = 'dollar'; Form = 'a double-quoted span that holds a message heredoc and one more character'; Text = 'git commit -m "$(cat <<''FIXTURE''{N}fixture{N}FIXTURE{N}) "' }
            @{ Reason = 'brace'; Form = 'a live brace'; Text = '{ true; }' }
            @{ Reason = 'operator'; Form = 'the ;; operator'; Text = 'case fixture in (fixture) true ;; esac' }
            @{ Reason = 'operator'; Form = 'the |& operator'; Text = 'true |& cat' }
            @{ Reason = 'operator'; Form = 'the >| operator'; Text = 'echo fixture >| out/fixture.log' }
            @{ Reason = 'hash'; Form = 'a hash after ;'; Text = 'true ;# fixture' }
            @{ Reason = 'hash'; Form = 'a hash after )'; Text = '(true)# fixture' }
            @{ Reason = 'hash'; Form = 'a hash inside a word'; Text = 'echo fixture#name' }
            @{ Reason = 'backslash'; Form = 'a hash after an escaped blank'; Text = 'echo fixture\ #name' }
            @{ Reason = 'character'; Form = 'a live no-break space'; Text = 'echo fixture{S}name' }
            @{ Reason = 'character'; Form = 'a carriage return in a comment'; Text = 'true # fixture{R}{N}echo fixture' }
            @{ Reason = 'character'; Form = 'the character U+0001'; Text = 'echo fixture{U}name' }
            @{ Reason = 'character'; Form = 'a subscript after a name'; Text = 'fixture[1]=fixture' }
            @{ Reason = 'character'; Form = 'the word =~'; Text = '[[ fixture =~ fix ]]' }
            @{ Reason = 'backslash'; Form = 'a backslash before a letter at the start of a word'; Text = '\fixture' }
            @{ Reason = 'backslash'; Form = 'a backslash before a letter inside a word'; Text = 'echo fix\ture' }
            @{ Reason = 'backslash'; Form = 'a backslash before /'; Text = 'echo src\/fixture' }
            @{ Reason = 'backslash'; Form = 'a backslash before ;'; Text = 'echo fixture\; true' }
            @{ Reason = 'backslash'; Form = 'a backslash before >'; Text = 'echo fixture\>name' }
            @{ Reason = 'backslash'; Form = 'a backslash before a quote character'; Text = 'echo fixture\''s' }
            @{ Reason = 'backslash'; Form = 'an escaped backslash'; Text = 'echo fixture\\name' }
            @{ Reason = 'backslash'; Form = 'an escaped blank before a redirection operator'; Text = 'echo fixture\ > out/fixture.log' }
            @{ Reason = 'backslash'; Form = 'an escaped blank before a digit'; Text = 'echo fixture\ 1' }
            @{ Reason = 'backslash'; Form = 'an escaped blank at the end of a word'; Text = 'echo fixture\  name' }
            @{ Reason = 'backslash'; Form = 'a double-quoted span with an escaped quote'; Text = 'echo "fixture \" text"' }
            @{ Reason = 'backslash'; Form = 'a backslash at the end'; Text = 'echo fixture\' }
            @{ Reason = 'continuation'; Form = 'a line continuation'; Text = 'echo fixture \{N}name' }
            @{ Reason = 'continuation'; Form = 'a line continuation in a double-quoted span'; Text = 'echo "fixture \{N}name"' }
            @{ Reason = 'parenthesis'; Form = 'a ( after a word'; Text = 'fixture_fn() true' }
            @{ Reason = 'parenthesis'; Form = 'a ( after <'; Text = 'cat <(date)' }
            @{ Reason = 'parenthesis'; Form = 'a ( before ('; Text = '((1 + 2))' }
            @{ Reason = 'parenthesis'; Form = 'a ) without its opener'; Text = 'case fixture in fixture) true; esac' }
            @{ Reason = 'parenthesis'; Form = 'a ( without its closer'; Text = '(echo fixture' }
            @{ Reason = 'heredoc'; Form = 'a heredoc operator inside parentheses'; Text = '(cat <<FIXTURE{N}fixture{N}FIXTURE{N})' }
            @{ Reason = 'heredoc'; Form = 'two heredoc operators on one line'; Text = 'cat <<FIXTURE <<FIXTURE_B{N}fixture{N}FIXTURE{N}fixture{N}FIXTURE_B' }
            @{ Reason = 'heredoc'; Form = 'a heredoc without its delimiter line'; Text = 'cat <<FIXTURE{N}fixture text' }
            @{ Reason = 'heredoc'; Form = 'a heredoc delimiter written with a backslash'; Text = 'cat <<\FIXTURE{N}fixture{N}FIXTURE' }
            @{ Reason = 'heredoc'; Form = 'a heredoc delimiter between double quotes'; Text = 'cat <<"FIXTURE"{N}fixture{N}FIXTURE' }
            @{ Reason = 'heredoc'; Form = 'a bare-delimiter body with $('; Text = 'cat <<FIXTURE{N}fixture $(date){N}FIXTURE' }
            @{ Reason = 'heredoc'; Form = 'a bare-delimiter body with a backtick'; Text = 'cat <<FIXTURE{N}fixture `date`{N}FIXTURE' }
            @{ Reason = 'heredoc'; Form = 'a bare-delimiter body with a trailing backslash'; Text = 'cat <<FIXTURE{N}fixture \{N}FIXTURE{N}FIXTURE' }
            @{ Reason = 'heredoc'; Form = 'a quoted span that crosses the line feed of a heredoc header'; Text = 'cat <<FIXTURE "fixture{N}text"{N}fixture{N}FIXTURE' }
            @{ Reason = 'heredoc'; Form = 'a $( that stays open at the line feed of a heredoc header'; Text = 'cat <<FIXTURE $(echo fixture{N}){N}fixture{N}FIXTURE' }
            @{ Reason = 'heredoc'; Form = 'a ( that stays open at the line feed of a heredoc header'; Text = 'cat <<FIXTURE; (echo fixture{N}){N}fixture{N}FIXTURE' }
        ) {
            $structure = Get-FixtureStructure -Text $Text

            $structure.Resolved | Should -BeFalse -Because 'the text holds a form outside the plain forms'
            $structure.Shape | Should -BeExactly 'outside-plain-forms'
            $structure.Reason | Should -BeExactly $Reason -Because 'the reason names the first character that no plain form accounts for'
        }

        It 'holds the reserved words and the prefix words of the command file' {
            . (Join-Path $script:RepoRoot "$Copy/ux-write-boundary-command-scan.ps1")
            . (Join-Path $script:RepoRoot "$Copy/ux-write-boundary-command-words.ps1")
            . (Join-Path $script:RepoRoot "$Copy/ux-write-boundary-command.ps1")

            $script:UxWriteBoundaryStructureReservedWord | Should -Be $script:UxWriteBoundaryCommandReservedWord
            $script:UxWriteBoundaryStructurePrefixWord | Should -Be $script:UxWriteBoundaryCommandPrefixWord
        }
    }

    Context 'structure entry' {
        It 'returns <Field> for <Form>' -ForEach @(
            @{ Field = 'Resolved, an empty Shape, and Text'; Form = 'a plain text'; Text = 'echo fixture > out/fixture.log'; Resolved = $true; Shape = ''; Reason = ''; Blind = 0 }
            @{ Field = 'Resolved false, the shape outside-plain-forms, a Reason, and Blind'; Form = 'an ANSI-C string'; Text = 'echo $''fixture'''; Resolved = $false; Shape = 'outside-plain-forms'; Reason = 'quote'; Blind = 3 }
        ) {
            $structure = Get-FixtureStructure -Text $Text

            @($structure.PSObject.Properties.Name) | Should -Be @('Resolved', 'Shape', 'Reason', 'Text', 'Blind')
            $structure.Resolved | Should -Be $Resolved
            $structure.Shape | Should -BeExactly $Shape
            $structure.Reason | Should -BeExactly $Reason
            $structure.Text | Should -BeExactly $Text
            @($structure.Blind).Count | Should -Be $Blind
        }

        It 'writes the span of a message heredoc as one quoted word of the same length' {
            $span = ConvertTo-FixtureText -Text '$(cat <<''FIXTURE''{N}rm (fixture) "text"{N}FIXTURE{N})'
            $text = 'git commit -m "' + $span + '" && echo fixture'

            $structure = Read-UxWriteBoundaryCommandStructure -CommandText $text

            $structure.Resolved | Should -BeTrue
            $structure.Text.Length | Should -Be $text.Length
            $structure.Text | Should -BeExactly ('git commit -m "' + ('$' * $span.Length) + '" && echo fixture')
        }

        It 'imports nothing and performs no I/O' {
            $ast = Get-FixtureAst -Path $script:StructurePath

            $command = @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] }, $true))
            $member = @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.InvokeMemberExpressionAst] -and $node.Expression -is [System.Management.Automation.Language.TypeExpressionAst] }, $true) | ForEach-Object { $_.Expression.TypeName.FullName })
            @($command | Where-Object { $_.InvocationOperator -ne [System.Management.Automation.Language.TokenKind]::Unknown }).Count | Should -Be 0 -Because 'the file dot-sources nothing and calls no script'
            @($command | ForEach-Object { $_.GetCommandName() } | Sort-Object -Unique) | Should -Be @('ConvertTo-UxWriteBoundaryCommandBlindText') -Because 'the only command the file calls is its own function'
            @($member | Where-Object { $_ -cmatch 'IO\.|Console|Process|Net\.|Environment' }).Count | Should -Be 0
        }

        It 'reads no environment variable' {
            $text = [System.IO.File]::ReadAllText($script:StructurePath)

            foreach ($forbidden in '$env:', 'Env:', 'GetEnvironmentVariable') { $text.Contains($forbidden) | Should -BeFalse -Because "the structure file must not read the environment ($forbidden)" }
        }

        It 'states <Item> in the help block' -ForEach @(
            @{ Item = 'the plain form characters'; Text = '- characters:' }
            @{ Item = 'the plain form word'; Text = '- word:' }
            @{ Item = 'the plain form operator'; Text = '- operator:' }
            @{ Item = 'the plain form comment'; Text = '- comment:' }
            @{ Item = 'the plain form single-quoted'; Text = '- single-quoted:' }
            @{ Item = 'the plain form double-quoted'; Text = '- double-quoted:' }
            @{ Item = 'the plain form dollar'; Text = '- dollar:' }
            @{ Item = 'the plain form backslash-pair'; Text = '- backslash-pair:' }
            @{ Item = 'the plain form parentheses'; Text = '- parentheses:' }
            @{ Item = 'the plain form heredoc'; Text = '- heredoc:' }
            @{ Item = 'the plain form message-heredoc'; Text = '- message-heredoc:' }
            @{ Item = 'the shape name'; Text = 'outside-plain-forms' }
            @{ Item = 'rule Q'; Text = 'Rule Q (quote-blind read):' }
            @{ Item = 'rule S'; Text = 'Rule S (receipt-store operand):' }
            @{ Item = 'rule M'; Text = 'Rule M (message-heredoc operand):' }
            @{ Item = 'the limit of a text that a shell runs'; Text = 'sh -c, bash -c, and eval' }
            @{ Item = 'the name rule of rule M'; Text = '- Name rule:' }
            @{ Item = 'the old-form rule of rule M'; Text = '- Old-form rule:' }
        ) {
            $help = (Get-FixtureAst -Path $script:StructurePath).GetHelpContent()

            ($help.Description + $help.Notes).Contains($Text) | Should -BeTrue -Because "the help block states $Item"
        }
    }

    Context 'span positions' {
        BeforeAll {
            . (Join-Path $script:RepoRoot "$Copy/ux-write-boundary-command-scan.ps1")
            . (Join-Path $script:RepoRoot "$Copy/ux-write-boundary-command-words.ps1")
            . (Join-Path $script:RepoRoot "$Copy/ux-write-boundary-command.ps1")
            $script:FixtureValueOption = $script:UxWriteBoundaryCommandValueOption
        }

        # {M} is the run of $ that stands for a message-heredoc span.
        It 'decides <Position> as <Expected>' -ForEach @(
            @{ Position = 'an operand of rm'; Word = 'rm'; Argument = @('{M}'); Expected = $true }
            @{ Position = 'a part of an operand of rm'; Word = 'rm'; Argument = @('src/{M}'); Expected = $true }
            @{ Position = 'an operand after an option'; Word = 'rm'; Argument = @('-f', 'docs/fixture.md', '{M}'); Expected = $true }
            @{ Position = 'an operand after --'; Word = 'rm'; Argument = @('--', '-{M}'); Expected = $true }
            @{ Position = 'an operand of RM'; Word = 'RM'; Argument = @('{M}'); Expected = $true }
            @{ Position = 'an operand of tee'; Word = 'tee'; Argument = @('-a', '{M}'); Expected = $true }
            @{ Position = 'an operand of touch after an option value'; Word = 'touch'; Argument = @('-d', 'now', '{M}'); Expected = $true }
            @{ Position = 'an operand of mkdir'; Word = 'mkdir'; Argument = @('-p', '{M}'); Expected = $true }
            @{ Position = 'the source of cp'; Word = 'cp'; Argument = @('{M}', 'docs/fixture.md'); Expected = $true }
            @{ Position = 'the destination of cp'; Word = 'cp'; Argument = @('docs/fixture.md', '{M}'); Expected = $true }
            @{ Position = 'the source of mv'; Word = 'mv'; Argument = @('{M}', 'docs/fixture.md'); Expected = $true }
            @{ Position = 'the separate target directory -t of cp'; Word = 'cp'; Argument = @('-t', '{M}', 'docs/fixture.md'); Expected = $true }
            @{ Position = 'the attached target directory -t of mv'; Word = 'mv'; Argument = @('-t{M}', 'docs/fixture.md'); Expected = $true }
            @{ Position = 'the clustered target directory -rt of cp'; Word = 'cp'; Argument = @('-rt', '{M}', 'docs/fixture.md'); Expected = $true }
            @{ Position = 'the inline target directory of cp'; Word = 'cp'; Argument = @('--target-directory={M}', 'docs/fixture.md'); Expected = $true }
            @{ Position = 'the separate long target directory of mv'; Word = 'mv'; Argument = @('--target-directory', '{M}', 'docs/fixture.md'); Expected = $true }
            @{ Position = 'the abbreviated target directory of cp'; Word = 'cp'; Argument = @('--target={M}', 'docs/fixture.md'); Expected = $true }
            @{ Position = 'the file of sed -i'; Word = 'sed'; Argument = @('-i', 's/a/b/', '{M}'); Expected = $true }
            @{ Position = 'the file of sed -i after a script option'; Word = 'sed'; Argument = @('-i', '-e', 's/a/b/', '{M}'); Expected = $true }
            @{ Position = 'the file of sed --in-place after an inline script option'; Word = 'sed'; Argument = @('--in-place', '--expression=s/a/b/', '{M}'); Expected = $true }
            @{ Position = 'the operand of an output redirection'; Word = 'echo'; Argument = @('fixture'); Redirect = @('{M}'); Expected = $true }
            @{ Position = 'a part of the operand of an output redirection'; Word = 'echo'; Redirect = @('docs/fixture.md', 'src/{M}'); Expected = $true }
            @{ Position = 'a command word'; Word = '{M}'; Expected = $true }
            @{ Position = 'a part of a command word'; Word = 'r{M}'; Argument = @('docs/fixture.md'); Expected = $true }
            @{ Position = 'an argument after a prefix word with an option that is not modelled'; Argument = @('fixture-tool', '{M}'); PrefixWord = 'sudo'; Expected = $true }
            # Issue #1385: a span in an option name of cp, mv, or sed, and the option values that stay outside rule M.
            @{ Position = 'a span before t in a cluster of cp'; Word = 'cp'; Argument = @('-{M}t', 'docs/out', 'docs/fixture.md'); Expected = $true }
            @{ Position = 'a span before t in a cluster of mv with an attached folder'; Word = 'mv'; Argument = @('-f{M}tdocs/out', 'docs/fixture.md'); Expected = $true }
            @{ Position = 'a span as a whole short option of cp'; Word = 'cp'; Argument = @('-{M}', 'docs/out', 'docs/fixture.md'); Expected = $true }
            @{ Position = 'a span as the name of a long option of cp'; Word = 'cp'; Argument = @('--{M}=docs/out', 'docs/fixture.md'); Expected = $true }
            @{ Position = 'a span in the name of a long option of mv'; Word = 'mv'; Argument = @('--target-{M}', 'docs/out', 'docs/fixture.md'); Expected = $true }
            @{ Position = 'a span in the option-like token after a separate -S of cp'; Word = 'cp'; Argument = @('-S', '-{M}t', 'docs/out', 'docs/fixture.md'); Expected = $true }
            @{ Position = 'a span before i in a cluster of sed'; Word = 'sed'; Argument = @('-{M}i', 's/a/b/', 'docs/fixture.md'); Expected = $true }
            @{ Position = 'a span in the name of a long option of sed'; Word = 'sed'; Argument = @('--in-{M}', 's/a/b/', 'docs/fixture.md'); Expected = $true }
            @{ Position = 'a span between e and i in one token of sed'; Word = 'sed'; Argument = @('-e{M}i', 'docs/fixture.md'); Expected = $true }
            @{ Position = 'a span in an option-like token of sed after --'; Word = 'sed'; Argument = @('s/a/b/', 'docs/fixture.md', '--', '-{M}i'); Expected = $true }
            @{ Position = 'a span in an option-like script of sed -i after --'; Word = 'sed'; Argument = @('-i', '--', '-{M}es/a/b/', 'docs/fixture.md'); Expected = $true }
            @{ Position = 'the value attached to -S of cp'; Word = 'cp'; Argument = @('-S{M}', 'docs/fixture-a.md', 'docs/fixture-b.md'); Expected = $false }
            @{ Position = 'the value attached to --suffix= of mv'; Word = 'mv'; Argument = @('--suffix={M}', 'docs/fixture-a.md'); Expected = $false }
            @{ Position = 'the script attached to -e of sed -i'; Word = 'sed'; Argument = @('-i', '-e{M}', 'docs/fixture.md'); Expected = $false }
            @{ Position = 'the script attached to -e of sed without an in-place option'; Word = 'sed'; Argument = @('-e{M}', 'docs/fixture.md'); Expected = $false }
            @{ Position = 'the script of sed -n'; Word = 'sed'; Argument = @('-n', '{M}', 'docs/fixture.md'); Expected = $false }
            @{ Position = 'the value of --expression= of sed -i'; Word = 'sed'; Argument = @('-i', '--expression={M}', 'docs/fixture.md'); Expected = $false }
            @{ Position = 'the script of sed -i'; Word = 'sed'; Argument = @('-i', '{M}', 'docs/fixture.md'); Expected = $false }
            @{ Position = 'the script of sed -i after -e'; Word = 'sed'; Argument = @('-i', '-e', '{M}', 'docs/fixture.md'); Expected = $false }
            @{ Position = 'the file of sed without an in-place option'; Word = 'sed'; Argument = @('-n', 's/a/b/p', '{M}'); Expected = $false }
            @{ Position = 'the value of touch -d'; Word = 'touch'; Argument = @('-d', '{M}', 'docs/fixture.md'); Expected = $false }
            @{ Position = 'the value of touch -r'; Word = 'touch'; Argument = @('-r', '{M}', 'docs/fixture.md'); Expected = $false }
            @{ Position = 'the value of mkdir -m'; Word = 'mkdir'; Argument = @('-m', '{M}', 'docs/fixture'); Expected = $false }
            @{ Position = 'the value of cp -S'; Word = 'cp'; Argument = @('-S', '{M}', 'docs/fixture-a.md', 'docs/fixture-b.md'); Expected = $false }
            @{ Position = 'an argument of a command that is not modelled'; Word = 'git'; Argument = @('commit', '-m', '{M}'); Expected = $false }
            @{ Position = 'an ordinary variable as the operand of rm'; Word = 'rm'; Argument = @('$NAME'); Expected = $false }
            @{ Position = 'a command without arguments'; Word = 'rm'; Expected = $false }
        ) {
            $mark = '$' * 15
            $decision = @{
                Word        = ([string] $Word).Replace('{M}', $mark)
                Argument    = [string[]] @($Argument | Where-Object { $null -ne $_ } | ForEach-Object { ([string] $_).Replace('{M}', $mark) })
                Redirect    = [string[]] @($Redirect | Where-Object { $null -ne $_ } | ForEach-Object { ([string] $_).Replace('{M}', $mark) })
                PrefixWord  = $PrefixWord
                ValueOption = $script:FixtureValueOption
            }

            Test-UxWriteBoundaryCommandSpanOperand @decision | Should -Be $Expected -Because "$Position is $(if ($Expected) { 'a counted' } else { 'not a counted' }) position of rule M"
        }
    }

    Context 'blind texts' {
        It 'writes <Form> in the blind texts' -ForEach @(
            @{ Form = 'a word split by quote characters as joined in texts 1 and 3'; Text = 'r''m'' "fix"ture'; Expected = @('rm fixture', 'r;m; ;fix;ture', 'rm fixture') }
            @{ Form = 'a command after a quoted assignment value at a command position in text 2'; Text = 'FIXTURE="a b" rm fixture'; Expected = @('FIXTURE=a b rm fixture', 'FIXTURE=;a b; rm fixture', 'FIXTURE=a b rm fixture') }
            @{ Form = 'a bracket as ; in texts 1 and 2 and a blank in text 3'; Text = '(a){b}'; Expected = @(';a;;b;', ';a;;b;', ' a  b ') }
            @{ Form = '$( and ${ as one unit'; Text = 'a$(b)${c}'; Expected = @('a;b;;c;', 'a;b;;c;', 'a b  c ') }
            @{ Form = 'a backtick as a unit'; Text = 'a`b`'; Expected = @('a;b;', 'a;b;', 'a b ') }
            @{ Form = 'a line continuation as removed in texts 1 and 3'; Text = 'r\{N}m fixture'; Expected = @('rm fixture', 'r {N}m fixture', 'rm fixture') }
            @{ Form = 'a backslash before a line feed as a blank before a kept line feed in text 2'; Text = 'true \{N}fixture'; Expected = @('true fixture', 'true  {N}fixture', 'true fixture') }
            @{ Form = 'a backslash before a line feed after a # at the start of a line and after a blank as kept apart in text 3'; Text = '# a\{N}b #c\{N}d'; Expected = @('# ab #cd', '# a {N}b #c {N}d', '# a {N}b #c {N}d') }
            @{ Form = 'a backslash before a line feed after a # inside a word as removed in text 3'; Text = 'a#b\{N}c'; Expected = @('a#bc', 'a#b {N}c', 'a#bc') }
            @{ Form = 'a backslash before a letter as removed'; Text = '\rm fix\ture \1'; Expected = @('rm fixture 1', 'rm fixture 1', 'rm fixture 1') }
            @{ Form = 'a backslash before a space and before a tab as removed with the blank kept'; Text = 'a\ b\{T}c'; Expected = @('a b{T}c', 'a b{T}c', 'a b{T}c') }
            @{ Form = 'an escaped backslash as kept'; Text = 'a\\b\/c'; Expected = @('a\\b\/c', 'a\\b\/c', 'a\\b\/c') }
            @{ Form = 'a backslash before a quote character as removed with the quote character read'; Text = 'a\''b\"c'; Expected = @('abc', 'a;b;c', 'abc') }
            @{ Form = 'a run of < as one <'; Text = 'cat <<FIXTURE <<< fixture <<-X < y'; Expected = @('cat <FIXTURE < fixture <-X < y', 'cat <FIXTURE < fixture <-X < y', 'cat <FIXTURE < fixture <-X < y') }
            @{ Form = 'U+0001, U+0002, U+0003, a carriage return, and U+007F as blanks'; Text = "a{U}b$([char] 2)c$([char] 3)d{R}e$([char] 0x7F)f"; Expected = @('a b c d e f', 'a b c d e f', 'a b c d e f') }
            @{ Form = 'a subscript with a blank and a hash before its assignment as removed in text 2 and kept in texts 1 and 3'; Text = 'fixture[1 #]=a rm b'; Expected = @('fixture[1 #]=a rm b', 'fixture=a rm b', 'fixture[1 #]=a rm b') }
            @{ Form = 'a subscript before an appending assignment as removed in text 2'; Text = 'fixture[a]+=b c[d] e'; Expected = @('fixture[a]+=b c[d] e', 'fixture+=b c[d] e', 'fixture[a]+=b c[d] e') }
        ) {
            $blind = @(ConvertTo-UxWriteBoundaryCommandBlindText -CommandText (ConvertTo-FixtureText -Text $Text))

            $blind.Count | Should -Be 3
            for ($index = 0; $index -lt 3; $index++) { $blind[$index] | Should -BeExactly (ConvertTo-FixtureText -Text $Expected[$index]) -Because "text $($index + 1) is written by its rule" }
        }

        It 'returns three texts that the scanner reads with no unbalanced record' {
            $text = ConvertTo-FixtureText -Text 'echo "fixture $(cat <<FIXTURE{N}`a ''b{N}FIXTURE{N}) ${c:-"d} ''e\'' $''f\''g'' (h {i <<-J'

            $blind = @(ConvertTo-UxWriteBoundaryCommandBlindText -CommandText $text)

            foreach ($item in $blind) {
                $item | Should -Not -Match '[''"`(){}]|<<' -Because 'a blind text holds no quote character, no backtick, no bracket, and no heredoc operator'
                @(Read-CommandLineSegment -CommandText $item | Where-Object { $_.Unbalanced }).Count | Should -Be 0
            }
        }

        It 'returns three empty texts for <Case>' -ForEach @(
            @{ Case = 'an empty text'; Text = '' }
            @{ Case = 'no text'; Text = $null }
        ) {
            @(ConvertTo-UxWriteBoundaryCommandBlindText -CommandText $Text) | Should -Be @('', '', '')
            (Read-UxWriteBoundaryCommandStructure -CommandText $Text).Resolved | Should -BeTrue
        }
    }
}
