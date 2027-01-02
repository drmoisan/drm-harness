# Issue #1382: the shell reading of a command text. Every case runs against the Claude and the Codex copy.
# In the case tables, "`n" is LF and "`r`n" is CRLF. A case whose Reading equals its Text is a boundary case.

Describe 'hook-command-shell-reading (<Tree> copy)' -ForEach @(
    @{ Tree = 'Claude'; HooksPath = '.claude/hooks' }
    @{ Tree = 'Codex'; HooksPath = '.codex/hooks' }
) {
    BeforeAll {
        $repoRoot = Split-Path -Path (Split-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -Parent) -Parent
        $hooks = Join-Path -Path $repoRoot -ChildPath $HooksPath
        . (Join-Path -Path $hooks -ChildPath 'hook-command-scanner.ps1')
        . (Join-Path -Path $hooks -ChildPath 'hook-command-invocation.ps1')
        . (Join-Path -Path $hooks -ChildPath 'hook-command-shell-reading.ps1')
    }

    Context 'shell-reading text' {
        It 'rule 1: returns text without a backslash before a line break unchanged: <Case>' -ForEach @(
            @{ Case = 'empty'; Text = '' }
            @{ Case = 'no backslash'; Text = "echo a`necho b" }
            @{ Case = 'a run inside a line'; Text = "echo a\\b \c`necho b" }
            @{ Case = 'a run at the end of the text'; Text = 'echo a\\' }
            @{ Case = 'a run before a lone carriage return'; Text = "echo a\\`recho b" }
            @{ Case = 'a run, a blank, and a line break'; Text = "echo a\\ `necho b" }
        ) {
            ConvertTo-HookCommandShellReadingText -CommandText $Text | Should -BeExactly $Text
        }

        It 'returns an empty string for a null text' {
            ConvertTo-HookCommandShellReadingText -CommandText $null | Should -BeExactly ''
        }

        It 'rules 2 and 3: a run of <Length> before <Break> outside quotes <Result>' -ForEach @(
            foreach ($length in 0..4) {
                $run = '\' * $length
                $isJoin = $length -eq 0 -or $length % 2 -eq 1
                @{ Length = $length; Break = 'LF'; Result = $(if ($isJoin) { 'stays as it is' } else { 'breaks' }); Text = "echo a$run`necho b"; Reading = "echo a$run$(if ($isJoin) { '' } else { ' ' })`necho b" }
                @{ Length = $length; Break = 'CRLF'; Result = $(if ($length -eq 0) { 'stays as it is' } else { 'breaks' }); Text = "echo a$run`r`necho b"; Reading = "echo a$run$(if ($length -eq 0) { '' } else { ' ' })`r`necho b" }
            }
        ) {
            ConvertTo-HookCommandShellReadingText -CommandText $Text | Should -BeExactly $Reading
        }

        It 'rule <Rule>: <Case>' -ForEach @(
            # Rule 4.
            @{ Rule = 4; Case = 'an odd run that ends a comment breaks'; Text = "echo a # c\`necho b"; Reading = "echo a # c\ `necho b" }
            @{ Rule = 4; Case = 'an even run that ends a comment breaks'; Text = "echo a # c\\`necho b"; Reading = "echo a # c\\ `necho b" }
            @{ Rule = 4; Case = 'a run before CRLF that ends a comment breaks'; Text = "echo a # c\`r`necho b"; Reading = "echo a # c\ `r`necho b" }
            @{ Rule = 4; Case = 'a comment after a separator breaks'; Text = "echo a;# c\`necho b"; Reading = "echo a;# c\ `necho b" }
            @{ Rule = 4; Case = 'a comment at the start of the text breaks'; Text = "# c\`necho b"; Reading = "# c\ `necho b" }
            @{ Rule = 4; Case = 'quote, substitution, grouping, and separator characters become blanks'; Text = "echo a # '`"```$(){}<>;&|x\`necho b"; Reading = "echo a # $(' ' * 13)x\ `necho b" }
            @{ Rule = 4; Case = 'a quote in a comment opens no span'; Text = "echo a # it's`necho b\\`necho c"; Reading = "echo a # it's`necho b\\ `necho c" }
            @{ Rule = 4; Case = 'a comment that does not end in a run stays as it is'; Text = "echo a # c; 'd'`necho b\`n c"; Reading = "echo a # c; 'd'`necho b\`n c" }
            @{ Rule = 4; Case = 'a number sign inside a word is no comment'; Text = "echo a#c\`n b"; Reading = "echo a#c\`n b" }
            @{ Rule = 4; Case = 'a comment that ends the text stays as it is'; Text = "echo a\`n b # c\"; Reading = "echo a\`n b # c\" }
            # Rule 5.
            @{ Rule = 5; Case = 'an even run in double quotes breaks'; Text = "echo `"a\\`nb`""; Reading = "echo `"a\\ `nb`"" }
            @{ Rule = 5; Case = 'an odd run in double quotes joins'; Text = "echo `"a\`nb`""; Reading = "echo `"a\`nb`"" }
            @{ Rule = 5; Case = 'a run before CRLF in double quotes breaks'; Text = "echo `"a\`r`nb`""; Reading = "echo `"a\ `r`nb`"" }
            @{ Rule = 5; Case = 'other tokens in double quotes change no state'; Text = "echo `"# ' ; (`" a\\`necho b"; Reading = "echo `"# ' ; (`" a\\ `necho b" }
            # Rule 6.
            @{ Rule = 6; Case = 'a run of two in a payload of sh joins'; Text = "sh -c `"echo a\\`n b`""; Reading = "sh -c `"echo a\\`n b`"" }
            @{ Rule = 6; Case = 'a run of six in a payload of eval joins'; Text = "eval `"echo a\\\\\\`n b`""; Reading = "eval `"echo a\\\\\\`n b`"" }
            @{ Rule = 6; Case = 'a run of four in a payload of sh breaks'; Text = "sh -c `"echo a\\\\`n b`""; Reading = "sh -c `"echo a\\\\ `n b`"" }
            @{ Rule = 6; Case = 'a number sign in the span breaks'; Text = "sh -c `"echo a # c\\`n b`""; Reading = "sh -c `"echo a # c\\ `n b`"" }
            @{ Rule = 6; Case = 'a backtick in the span breaks'; Text = "sh -c `"echo ``c``\\`n b`""; Reading = "sh -c `"echo ``c``\\ `n b`"" }
            @{ Rule = 6; Case = 'a substitution in the span breaks'; Text = "sh -c `"echo `$(c)\\`n b`""; Reading = "sh -c `"echo `$(c)\\ `n b`"" }
            @{ Rule = 6; Case = 'a segment that another command leads breaks'; Text = "sh -c x; echo `"a\\`n b`""; Reading = "sh -c x; echo `"a\\ `n b`"" }
            # Rule 7.
            @{ Rule = 7; Case = 'an even run in single quotes breaks'; Text = "sh -c 'echo a\\`necho b'"; Reading = "sh -c 'echo a\\ `necho b'" }
            @{ Rule = 7; Case = 'an odd run in single quotes joins'; Text = "sh -c 'echo a\`n b'"; Reading = "sh -c 'echo a\`n b'" }
            @{ Rule = 7; Case = 'a comment in single quotes breaks'; Text = "sh -c 'echo a # c\`necho b'"; Reading = "sh -c 'echo a # c\ `necho b'" }
            @{ Rule = 7; Case = 'an unclosed single quote is rewritten to the end'; Text = "sh -c 'echo a\\`necho b"; Reading = "sh -c 'echo a\\ `necho b" }
            # Rule 8.
            @{ Rule = 8; Case = 'an odd run in a payload of pwsh breaks'; Text = "pwsh -Command 'Set-Location C:\`npoetry install'"; Reading = "pwsh -Command 'Set-Location C:\ `npoetry install'" }
            @{ Rule = 8; Case = 'an odd run in a payload of a powershell.exe path breaks'; Text = "/opt/PowerShell.exe -c 'a\`nb'"; Reading = "/opt/PowerShell.exe -c 'a\ `nb'" }
            @{ Rule = 8; Case = 'a word that only ends in pwsh does not lead a payload'; Text = "xpwsh -c 'a\`n b'"; Reading = "xpwsh -c 'a\`n b'" }
            @{ Rule = 8; Case = 'a payload after a pwsh segment is no PowerShell payload'; Text = "pwsh -v; sh -c 'a\`n b'"; Reading = "pwsh -v; sh -c 'a\`n b'" }
            # Rule 9.
            @{ Rule = 9; Case = 'an even run in a heredoc body breaks'; Text = "sh <<EOF`necho a\\`necho b`nEOF`necho c"; Reading = "sh <<EOF`necho a\\ `necho b`nEOF`necho c" }
            @{ Rule = 9; Case = 'an odd run in a heredoc body joins'; Text = "sh <<EOF`necho a\`n b`nEOF`necho c"; Reading = "sh <<EOF`necho a\`n b`nEOF`necho c" }
            @{ Rule = 9; Case = 'the terminator of an indented heredoc ends the body'; Text = "sh <<-EOF`n`techo it's`n`tEOF`necho a\\`necho b"; Reading = "sh <<-EOF`n`techo it's`n`tEOF`necho a\\ `necho b" }
            @{ Rule = 9; Case = 'an indented line does not end a plain heredoc'; Text = "sh <<EOF`n`tEOF`necho a\\`nEOF"; Reading = "sh <<EOF`n`tEOF`necho a\\ `nEOF" }
            @{ Rule = 9; Case = 'two heredocs on one line follow each other'; Text = "cat <<A <<'B'`nit's`nA`nx\`nB`necho a\\`necho b"; Reading = "cat <<A <<'B'`nit's`nA`nx\ `nB`necho a\\ `necho b" }
            @{ Rule = 9; Case = 'a body without a terminator is rewritten to the end'; Text = "sh <<EOF`necho a\\`necho b"; Reading = "sh <<EOF`necho a\\ `necho b" }
            @{ Rule = 9; Case = 'a heredoc whose line ends in an even run starts its body there'; Text = "sh <<EOF a\\`nit's`nEOF`necho b\\`necho c"; Reading = "sh <<EOF a\\ `nit's`nEOF`necho b\\ `necho c" }
            @{ Rule = 9; Case = 'a terminator line with CRLF ends the body'; Text = "sh <<EOF`r`nit's`r`nEOF`r`necho a\\`necho b"; Reading = "sh <<EOF`r`nit's`r`nEOF`r`necho a\\ `necho b" }
            @{ Rule = 9; Case = 'a here-string is no heredoc'; Text = "cat <<<EOF`necho 'a\\`nb'`nEOF"; Reading = "cat <<<EOF`necho 'a\\ `nb'`nEOF" }
            @{ Rule = 9; Case = 'a redirection is no heredoc'; Text = "cat <a\\`necho b"; Reading = "cat <a\\ `necho b" }
            # Rule 10.
            @{ Rule = 10; Case = 'the last body line of a quoted heredoc breaks'; Text = "sh <<'EOF'`necho a\`nEOF`necho b"; Reading = "sh <<'EOF'`necho a\ `nEOF`necho b" }
            @{ Rule = 10; Case = 'the last body line of a heredoc with an escaped delimiter breaks'; Text = "sh <<\EOF`necho a\`nEOF`necho b"; Reading = "sh <<\EOF`necho a\ `nEOF`necho b" }
            @{ Rule = 10; Case = 'the last body line of an unquoted heredoc joins'; Text = "sh <<EOF`necho a\`nEOF`necho b"; Reading = "sh <<EOF`necho a\`nEOF`necho b" }
            @{ Rule = 10; Case = 'an earlier body line of a quoted heredoc joins'; Text = "sh <<'EOF'`necho a\`n b`nEOF"; Reading = "sh <<'EOF'`necho a\`n b`nEOF" }
            # Rule 11.
            @{ Rule = 11; Case = 'an escaped single quote opens no span'; Text = "echo it\'s`necho a\\`necho b"; Reading = "echo it\'s`necho a\\ `necho b" }
            @{ Rule = 11; Case = 'an escaped double quote opens no span'; Text = "sh -c a\`"b\\`n c"; Reading = "sh -c a\`"b\\ `n c" }
            @{ Rule = 11; Case = 'an escaped number sign opens no comment'; Text = "echo \# a\`n b"; Reading = "echo \# a\`n b" }
            @{ Rule = 11; Case = 'an even run does not escape the next quote'; Text = "echo \\'a # b\`n c'"; Reading = "echo \\'a # b\ `n c'" }
        ) {
            ConvertTo-HookCommandShellReadingText -CommandText $Text | Should -BeExactly $Reading
        }

        It 'rewrites a single-quoted span at depth <Depth>: <IsRewritten>' -ForEach @(
            @{ Depth = 3; IsRewritten = $true }
            @{ Depth = 4; IsRewritten = $false }
        ) {
            $expected = if ($IsRewritten) { "sh -c 'a\\ `nb'" } else { "sh -c 'a\\`nb'" }
            ConvertTo-HookCommandShellReadingText -CommandText "sh -c 'a\\`nb'" -Depth $Depth | Should -BeExactly $expected
        }

        It 'rewrites a heredoc body at depth <Depth>: <IsRewritten>' -ForEach @(
            @{ Depth = 3; IsRewritten = $true }
            @{ Depth = 4; IsRewritten = $false }
        ) {
            $expected = if ($IsRewritten) { "sh <<E`na\\ `nb`nE" } else { "sh <<E`na\\`nb`nE" }
            ConvertTo-HookCommandShellReadingText -CommandText "sh <<E`na\\`nb`nE" -Depth $Depth | Should -BeExactly $expected
        }

        It 'gives the reader <Command> as its own command after <Form>' -ForEach @(
            foreach ($command in @(
                    'gh pr merge 12 --merge'
                    "git -C /int merge --no-ff $('a' * 40)"
                    'gh pr create'
                    'git -C /tmp/x commit -m x'
                    'git worktree remove /tmp/x'
                    'poetry install'
                    'pytest tests'
                    'gh -R o/r issue create'
                )) {
                @{ Form = 'an even run'; Command = $command; Text = "echo a\\`n$command" }
                @{ Form = 'a comment'; Command = $command; Text = "echo a # c\`n$command" }
                @{ Form = 'CRLF'; Command = $command; Text = "echo a\`r`n$command" }
                @{ Form = 'a pwsh line'; Command = $command; Text = "pwsh -Command 'Set-Location C:\`n$command'" }
            }
        ) {
            $before = @(Read-CommandLineInvocationSegment -CommandText $Text | ForEach-Object { $_.RawText.Trim() })
            $reading = ConvertTo-HookCommandShellReadingText -CommandText $Text
            $after = @(Read-CommandLineInvocationSegment -CommandText $reading | ForEach-Object { $_.RawText.Trim() })

            $before | Should -Not -Contain $Command
            $after | Should -Contain $Command
        }
    }

    Context 'shell-reading payload' {
        It 'returns an empty string for <Case>' -ForEach @(
            @{ Case = 'an empty payload'; Payload = '' }
            @{ Case = 'an unreadable payload'; Payload = '{"tool_name":"Bash"' }
            @{ Case = 'a payload that is no object'; Payload = '[1]' }
            @{ Case = 'another tool'; Payload = '{"tool_name":"Write","tool_input":{"command":"a\\\\\nb"}}' }
            @{ Case = 'a tool name in another letter case'; Payload = '{"tool_name":"bash","tool_input":{"command":"a\\\\\nb"}}' }
            @{ Case = 'a payload without a tool name'; Payload = '{"tool_input":{"command":"a\\\\\nb"}}' }
            @{ Case = 'a payload without a tool input'; Payload = '{"tool_name":"Bash"}' }
            @{ Case = 'a tool input without a command'; Payload = '{"tool_name":"Bash","tool_input":{"file_path":"a\\\\\nb"}}' }
            @{ Case = 'a number as the command'; Payload = '{"tool_name":"Bash","tool_input":{"command":7}}' }
            @{ Case = 'an array as the command'; Payload = '{"tool_name":"Bash","tool_input":{"command":["a\\\\\nb"]}}' }
            @{ Case = 'a command without a backslash before a line break'; Payload = '{"tool_name":"Bash","tool_input":{"command":"a\\\\b\nc"}}' }
            @{ Case = 'a command that equals its shell reading'; Payload = '{"tool_name":"Bash","tool_input":{"command":"a \\\n b"}}' }
        ) {
            ConvertTo-HookCommandShellReadingPayload -PayloadText $Payload -ToolNames 'Bash' | Should -BeExactly ''
        }

        It 'replaces only the command: <Case>' -ForEach @(
            @{ Case = 'ASCII'; Payload = '{"session_id":"s","tool_name":"Bash","tool_input":{"command":"a\\\\\nb","timeout":1.50}}'; Expected = '{"session_id":"s","tool_name":"Bash","tool_input":{"command":"a\\\\ \nb","timeout":1.50}}' }
            @{ Case = 'a second tool name'; Payload = '{"tool_name":"shell_command","tool_input":{"command":"a\\\\\nb"}}'; Expected = '{"tool_name":"shell_command","tool_input":{"command":"a\\\\ \nb"}}' }
            @{ Case = 'nested and large values'; Payload = '{"tool_name":"Bash","x":{"y":[1,null,12345678901234567890]},"tool_input":{"command":"a\\\\\nb"}}'; Expected = '{"tool_name":"Bash","x":{"y":[1,null,12345678901234567890]},"tool_input":{"command":"a\\\\ \nb"}}' }
        ) {
            ConvertTo-HookCommandShellReadingPayload -PayloadText $Payload -ToolNames 'Bash', 'shell_command' | Should -BeExactly $Expected
        }

        It 'keeps non-ASCII text in the command and in the other fields' {
            $name = [char]0x00E9 + [char]::ConvertFromUtf32(0x1F600) + ' <&>'
            $payload = @{ tool_name = 'Bash'; tool_input = @{ command = "echo $name\\`necho b"; description = $name } } | ConvertTo-Json -Compress

            $second = ConvertTo-HookCommandShellReadingPayload -PayloadText $payload -ToolNames 'Bash' | ConvertFrom-Json

            $second.tool_input.command | Should -BeExactly "echo $name\\ `necho b"
            $second.tool_input.description | Should -BeExactly $name
        }

        It 'removes a leading byte order mark, as the gates do' {
            $payload = [string][char]0xFEFF + '{"tool_name":"Bash","tool_input":{"command":"a\\\\\nb"}}'
            (ConvertTo-HookCommandShellReadingPayload -PayloadText $payload -ToolNames 'Bash' | ConvertFrom-Json).tool_input.command | Should -BeExactly "a\\ `nb"
        }

        It 'reads a lone surrogate in the command as the parser of the gates does' {
            $payload = '{"tool_name":"Bash","tool_input":{"command":"a\\\\\nb\ud800"}}'
            $gateReading = ($payload | ConvertFrom-Json).tool_input.command
            $second = ConvertTo-HookCommandShellReadingPayload -PayloadText $payload -ToolNames 'Bash'
            ($second | ConvertFrom-Json).tool_input.command | Should -BeExactly $gateReading.Replace("\\`n", "\\ `n")
        }

        It 'throws for <Case>, so the caller fails closed' -ForEach @(
            @{ Case = 'a duplicate command key'; Payload = '{"tool_name":"Bash","tool_input":{"command":"x","command":"a\\\\\nb"}}' }
            @{ Case = 'a duplicate key beside the command'; Payload = '{"tool_name":"Bash","x":1,"x":2,"tool_input":{"command":"a\\\\\nb"}}' }
            @{ Case = 'a key in another letter case'; Payload = '{"tool_name":"Bash","Tool_Input":{"command":"a\\\\\nb"}}' }
            @{ Case = 'a lone surrogate in another field'; Payload = '{"tool_name":"Bash","x":"\ud800","tool_input":{"command":"a\\\\\nb"}}' }
        ) {
            { ConvertTo-HookCommandShellReadingPayload -PayloadText $Payload -ToolNames 'Bash' } | Should -Throw
        }

        It 'passes a rewriter failure to the caller' {
            Mock ConvertTo-HookCommandShellReadingText { throw 'rewriter failed' }
            { ConvertTo-HookCommandShellReadingPayload -PayloadText '{"tool_name":"Bash","tool_input":{"command":"a\\\\\nb"}}' -ToolNames 'Bash' } | Should -Throw 'rewriter failed'
        }

        It 'throws when the read-back differs from the shell reading' {
            # A lone surrogate cannot be written, so the payload reads back with U+FFFD.
            Mock ConvertTo-HookCommandShellReadingText { 'a' + [char]0xD800 }
            { ConvertTo-HookCommandShellReadingPayload -PayloadText '{"tool_name":"Bash","tool_input":{"command":"a\\\\\nb"}}' -ToolNames 'Bash' } | Should -Throw '*read back*'
        }
    }
}
