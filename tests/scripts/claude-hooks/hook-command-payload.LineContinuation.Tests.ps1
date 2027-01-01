#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Line-continuation reading of the shared command reader (issue #1367, rows LC-01 to LC-21).

.DESCRIPTION
    Drives ConvertTo-CommandLineNormalizedText and Read-CommandLineInvocationSegment from
    hook-command-payload.ps1, loaded through hook-command-invocation.ps1. A run is the maximal
    sequence of backslashes directly before a line break:

    - R1: an odd run joins the lines with one space, and an even run leaves the text unchanged;
    - R2: a closed single-quoted span is copied unchanged;
    - R3: text that holds '<<', or a backslash directly before CRLF anywhere, keeps the join that
      the reader had before issue #1367, for every run length and quoting. In other text, a
      word-start '#' anywhere, or an unclosed quote up to the end of the text, applies R1 inside
      single quotes as well.

    The rows of R1, R2, and the fallback therefore use LF only. LC-20 holds the same contexts with
    CRLF, and LC-21 holds texts with one run before LF and one run before CRLF.

    Every row runs against the Claude and the Codex copy. Each line break is composed as an
    escape sequence, so checkout line endings cannot change a case. Pure string cases: no
    temporary file, no child process, no live executable.
#>

BeforeDiscovery {
    $script:Runtimes = @(
        @{ Runtime = 'claude'; HookRoot = '.claude/hooks' }
        @{ Runtime = 'codex'; HookRoot = '.codex/hooks' }
    )
    $breaks = @(
        @{ Name = 'LF'; Text = "`n" }
        @{ Name = 'CRLF'; Text = "`r`n" }
    )

    # Rows of one context: the text before and after a run, for each run length and line break.
    # Joined states whether the run loses its last backslash and its break becomes one space.
    $newRow = {
        param([string] $Name, [string] $Before, [string] $After, [int[]] $Count, [bool] $Joined, [string[]] $BreakName = @('LF'))
        foreach ($length in $Count) {
            foreach ($break in @($breaks | Where-Object { $BreakName -ccontains $_.Name })) {
                $expected = if ($Joined) { $Before + ('\' * ($length - 1)) + ' ' + $After } else { $Before + ('\' * $length) + $break.Text + $After }
                @{
                    Case     = "$Name, $length before $($break.Name)"
                    Text     = $Before + ('\' * $length) + $break.Text + $After
                    Expected = $expected
                }
            }
        }
    }

    # Rows of one context with two runs, for each pair of run lengths and both orders of the breaks.
    # Every run loses its last backslash and its break becomes one space.
    $newMixedRow = {
        param([string] $Name, [string] $Before, [string] $After)
        foreach ($order in @(0, 1), @(1, 0)) {
            foreach ($first in 1..4) {
                foreach ($second in 1..4) {
                    @{
                        Case     = "$Name, $first before $($breaks[$order[0]].Name) and $second before $($breaks[$order[1]].Name)"
                        Text     = $Before + ('\' * $first) + $breaks[$order[0]].Text + 'm' + ('\' * $second) + $breaks[$order[1]].Text + $After
                        Expected = $Before + ('\' * ($first - 1)) + ' m' + ('\' * ($second - 1)) + ' ' + $After
                    }
                }
            }
        }
    }

    $unquoted = @{ Name = 'unquoted'; Before = 'echo a'; After = 'b' }
    $doubleQuoted = @{ Name = 'double-quoted'; Before = 'echo "a'; After = 'b" c' }
    $notOpened = @(
        @{ Name = 'after an apostrophe in double quotes'; Before = 'echo "it''s" a'; After = 'b ''c''' }
        @{ Name = 'in the double quotes of an apostrophe'; Before = 'echo "it''s a'; After = 'b" ''c''' }
        @{ Name = 'after an escaped single quote'; Before = 'echo it\''s a'; After = 'b ''c''' }
    )
    $singleQuoted = @(
        @{ Name = 'single-quoted'; Before = 'echo ''a'; After = 'b'' c' }
        @{ Name = 'single-quoted after a double-quoted apostrophe'; Before = 'echo "it''s" ''a'; After = 'b''' }
    )
    $insideWord = @(
        @{ Name = 'hash inside a word'; Before = 'echo a#b ''c'; After = 'd''' }
        @{ Name = 'hash inside a quoted word'; Before = 'echo "a#b" ''c'; After = 'd''' }
    )
    $unclosed = @(
        @{ Name = 'after an unclosed single quote'; Before = 'echo ''a'; After = 'b' }
        @{ Name = 'after an unclosed double quote'; Before = 'echo "a'; After = 'b' }
        @{ Name = 'single-quoted after an unclosed double quote'; Before = 'echo "a ''b'; After = 'c''' }
    )
    $closedFirst = @(
        @{ Name = 'span before an unclosed single quote'; Before = 'echo ''a'; After = 'b'' ''c' }
        @{ Name = 'span before an unclosed double quote'; Before = 'echo ''a'; After = 'b'' "c' }
    )

    # Each trigger text selects the fallback and ends before the command that holds the run.
    # No fallback row holds '<<', because that text follows its own rule.
    $triggers = @(
        @{ Name = 'hash at the text start'; Text = "# note`n" }
        @{ Name = 'hash after a space'; Text = "echo a # note`n" }
        @{ Name = 'hash after a tab'; Text = "echo a`t# note`n" }
        @{ Name = 'hash after a line break'; Text = "echo a`n# note`n" }
        @{ Name = 'hash after a semicolon'; Text = "echo a;# note`n" }
        @{ Name = 'hash after an ampersand'; Text = "echo a &# note`n" }
        @{ Name = 'hash after a pipe'; Text = "echo a |# note`n" }
        @{ Name = 'hash after an opening parenthesis'; Text = "(# note`necho a)`n" }
        @{ Name = 'hash after a closing parenthesis'; Text = "(echo a)# note`n" }
        @{ Name = 'hash at a word start in quotes'; Text = "echo `"a #b`"`n" }
    )
    $fallback = @(
        foreach ($trigger in $triggers) {
            @{ Name = "$($trigger.Name), outside quotes"; Before = $trigger.Text + 'echo a'; After = 'b' }
            @{ Name = "$($trigger.Name), inside single quotes"; Before = $trigger.Text + 'echo ''a'; After = 'b''' }
        }
        @{ Name = 'end of a comment'; Before = 'echo a # it''s'; After = 'echo b' }
        @{ Name = 'single quotes before the trigger'; Before = 'echo ''a'; After = "b' # note" }
    )

    # Text that holds '<<': each run length is joined, outside and inside single quotes.
    $heredocQuoted = "cat <<'EOF'`nit's`nEOF`n"
    $heredocUnquoted = "cat <<EOF`nbody`nEOF`n"
    $operatorTexts = @(
        @{ Name = 'heredoc with a quoted delimiter'; Text = $heredocQuoted }
        @{ Name = 'heredoc with a quoted delimiter and a hash'; Text = $heredocQuoted + "# note`n" }
        @{ Name = 'heredoc with an unquoted delimiter'; Text = $heredocUnquoted }
        @{ Name = 'heredoc with an unquoted delimiter and a hash'; Text = $heredocUnquoted + "# note`n" }
        @{ Name = 'here-string'; Text = "cat <<< word`n" }
        @{ Name = 'less-than pair in double quotes'; Text = "echo `"a << b`"`n" }
        @{ Name = 'shift'; Text = "echo `$((1 << 2))`n" }
    )
    $operator = @(
        foreach ($entry in $operatorTexts) {
            @{ Name = "$($entry.Name), outside quotes"; Before = $entry.Text + 'echo a'; After = 'b' }
            @{ Name = "$($entry.Name), inside single quotes"; Before = $entry.Text + 'echo ''a'; After = 'b''' }
        }
        @{ Name = 'body of a heredoc with a quoted delimiter'; Before = "cat <<'EOF'`nit's"; After = "more`nEOF" }
        @{ Name = 'body of a heredoc with an unquoted delimiter'; Before = "cat <<EOF`nit's"; After = "more`nEOF" }
        @{ Name = 'directly after a quoted delimiter word'; Before = "cat <<'EOF'"; After = "body`nEOF" }
        @{ Name = 'directly after an unquoted delimiter word'; Before = 'cat <<EOF'; After = "body`nEOF" }
        @{ Name = 'before the operator'; Before = 'echo a'; After = "cat <<EOF`nbody`nEOF" }
    )

    $script:OddUnquoted = @(& $newRow @unquoted -Count 1, 3 -Joined $true)
    $script:EvenUnquoted = @(& $newRow @unquoted -Count 2, 4 -Joined $false)
    $script:OddDoubleQuoted = @(& $newRow @doubleQuoted -Count 1, 3 -Joined $true)
    $script:EvenDoubleQuoted = @(& $newRow @doubleQuoted -Count 2, 4 -Joined $false)
    $script:SingleQuoted = @(foreach ($context in $singleQuoted) { & $newRow @context -Count 1, 2, 3, 4 -Joined $false })
    $script:NotOpened = @(foreach ($context in $notOpened) { & $newRow @context -Count 1, 3 -Joined $true })
    $script:OddFallback = @(foreach ($context in $fallback) { & $newRow @context -Count 1, 3 -Joined $true })
    $script:EvenFallback = @(foreach ($context in $fallback) { & $newRow @context -Count 2, 4 -Joined $false })
    $script:HashInsideWord = @(foreach ($context in $insideWord) { & $newRow @context -Count 1, 2, 3, 4 -Joined $false })
    $script:OddUnclosed = @(foreach ($context in $unclosed) { & $newRow @context -Count 1, 3 -Joined $true })
    $script:EvenUnclosed = @(foreach ($context in $unclosed) { & $newRow @context -Count 2, 4 -Joined $false })
    $script:ClosedFirst = @(foreach ($context in $closedFirst) { & $newRow @context -Count 1, 2, 3, 4 -Joined $false })
    $script:OperatorRows = @(foreach ($context in $operator) { & $newRow @context -Count 1, 2, 3, 4 -Joined $true -BreakName 'LF', 'CRLF' })
    $carriage = @($unquoted; $doubleQuoted) + $notOpened + $singleQuoted + $insideWord + $unclosed + $closedFirst + $fallback + @(
        @{ Name = 'next command'; Before = 'echo a'; After = 'git status' }
        @{ Name = 'sh -c payload'; Before = 'sh -c ''echo a '; After = 'git status''' }
    )
    $script:CarriageRows = @(foreach ($context in $carriage) { & $newRow @context -Count 1, 2, 3, 4 -Joined $true -BreakName 'CRLF' })
    $mixed = @($unquoted; $doubleQuoted; $singleQuoted[0]; $unclosed) + @($fallback | Where-Object { $_.Name -like 'hash after a line break*' })
    $script:MixedRows = @(foreach ($context in $mixed) { & $newMixedRow @context })
    $script:AllRows = @(
        $script:OddUnquoted + $script:EvenUnquoted + $script:OddDoubleQuoted + $script:EvenDoubleQuoted + $script:SingleQuoted +
        $script:NotOpened + $script:OddFallback + $script:EvenFallback + $script:HashInsideWord + $script:OddUnclosed +
        $script:EvenUnclosed + $script:ClosedFirst + $script:OperatorRows + $script:CarriageRows + $script:MixedRows
    )

    $script:SecondCommand = @(& $newRow -Name 'next command' -Before 'echo a' -After 'git status' -Count 2, 4 -Joined $false)
    $script:NestedOdd = @(& $newRow -Name 'sh -c payload' -Before 'sh -c ''echo a ' -After 'b''' -Count 1 -Joined $true -BreakName 'LF', 'CRLF')
    $script:NestedEven = @(& $newRow -Name 'sh -c payload' -Before 'sh -c ''echo a ' -After 'git status''' -Count 2 -Joined $false)

    $script:UnaffectedRows = @(
        @{ Case = 'null'; Text = $null; Expected = '' }
        @{ Case = 'empty text'; Text = ''; Expected = '' }
        @{ Case = 'LF without a backslash'; Text = "echo a`necho b"; Expected = "echo a`necho b" }
        @{ Case = 'CRLF without a backslash'; Text = "echo 'a`r`nb'"; Expected = "echo 'a`r`nb'" }
        @{ Case = 'backslash not before a break'; Text = "echo a\b`necho \c"; Expected = "echo a\b`necho \c" }
        @{ Case = 'placeholder alone'; Text = '{}'; Expected = "'{}'" }
        @{ Case = 'placeholder words'; Text = 'xargs -I {} echo {}'; Expected = "xargs -I '{}' echo '{}'" }
        @{ Case = 'placeholder directly before a continuation'; Text = "echo {}\`nb"; Expected = "echo '{}' b" }
        @{ Case = 'placeholder one blank before a continuation'; Text = "echo {} \`nb"; Expected = "echo '{}'  b" }
        @{ Case = 'placeholder one blank before a two-backslash run in heredoc text'; Text = "echo {} \\`nb <<E"; Expected = "echo '{}' \ b <<E" }
    )
}

Describe 'hook-command-payload line continuation, <Runtime> copy (issue #1367)' -ForEach $script:Runtimes {
    BeforeAll {
        $repoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        . (Join-Path $repoRoot "$HookRoot/hook-command-invocation.ps1")
    }

    Context 'R1 parity outside single quotes' {
        It 'LC-01 joins an odd unquoted run: <Case>' -ForEach $script:OddUnquoted {
            ConvertTo-CommandLineNormalizedText -CommandText $Text | Should -BeExactly $Expected
        }

        It 'LC-02 returns an even unquoted run unchanged: <Case>' -ForEach $script:EvenUnquoted {
            ConvertTo-CommandLineNormalizedText -CommandText $Text | Should -BeExactly $Expected
        }

        It 'LC-03 reports the line after an even unquoted run as its own record: <Case>' -ForEach $script:SecondCommand {
            $records = @(Read-CommandLineInvocationSegment -CommandText $Text)

            $records.Count | Should -Be 2
            $records[0].CommandWord | Should -BeExactly 'echo'
            $records[1].Tokens -join '|' | Should -BeExactly 'git|status'
        }

        It 'LC-04 joins an odd run inside double quotes: <Case>' -ForEach $script:OddDoubleQuoted {
            ConvertTo-CommandLineNormalizedText -CommandText $Text | Should -BeExactly $Expected
        }

        It 'LC-05 returns an even run inside double quotes unchanged: <Case>' -ForEach $script:EvenDoubleQuoted {
            ConvertTo-CommandLineNormalizedText -CommandText $Text | Should -BeExactly $Expected
        }
    }

    Context 'R2 closed single-quoted spans' {
        It 'LC-06 returns a closed single-quoted span unchanged: <Case>' -ForEach $script:SingleQuoted {
            ConvertTo-CommandLineNormalizedText -CommandText $Text | Should -BeExactly $Expected
        }

        It 'LC-07 joins an odd run where a single quote opens no span: <Case>' -ForEach $script:NotOpened {
            ConvertTo-CommandLineNormalizedText -CommandText $Text | Should -BeExactly $Expected
        }

        It 'LC-10 keeps a single-quoted span unchanged when a hash is only inside a word: <Case>' -ForEach $script:HashInsideWord {
            ConvertTo-CommandLineNormalizedText -CommandText $Text | Should -BeExactly $Expected
        }

        It 'LC-13 keeps a closed single-quoted span unchanged before an unclosed quote: <Case>' -ForEach $script:ClosedFirst {
            ConvertTo-CommandLineNormalizedText -CommandText $Text | Should -BeExactly $Expected
        }
    }

    Context 'R3 heredoc text and fallback to parity before LF' {
        It 'LC-08 joins an odd run under a fallback trigger: <Case>' -ForEach $script:OddFallback {
            ConvertTo-CommandLineNormalizedText -CommandText $Text | Should -BeExactly $Expected
        }

        It 'LC-09 returns an even run unchanged under a fallback trigger: <Case>' -ForEach $script:EvenFallback {
            ConvertTo-CommandLineNormalizedText -CommandText $Text | Should -BeExactly $Expected
        }

        It 'LC-11 joins an odd run after an unclosed quote: <Case>' -ForEach $script:OddUnclosed {
            ConvertTo-CommandLineNormalizedText -CommandText $Text | Should -BeExactly $Expected
        }

        It 'LC-12 returns an even run unchanged after an unclosed quote: <Case>' -ForEach $script:EvenUnclosed {
            ConvertTo-CommandLineNormalizedText -CommandText $Text | Should -BeExactly $Expected
        }

        It 'LC-16 reads a quoted-delimiter heredoc that ends in an escaped backslash as one unbalanced record' {
            $records = @(Read-CommandLineInvocationSegment -CommandText "cat <<'EOF'`nbody \\`nEOF`ngit status")

            $records.Count | Should -Be 1
            $records[0].CommandWord | Should -BeExactly 'cat'
            $records[0].Unbalanced | Should -BeTrue
        }

        It 'LC-19 joins every run in text that holds a heredoc operator or a shift: <Case>' -ForEach $script:OperatorRows {
            ConvertTo-CommandLineNormalizedText -CommandText $Text | Should -BeExactly $Expected
        }
    }

    Context 'R3 and R4 text with a backslash directly before CRLF' {
        It 'LC-20 keeps the earlier join of every run before CRLF: <Case>' -ForEach $script:CarriageRows {
            ConvertTo-CommandLineNormalizedText -CommandText $Text | Should -BeExactly $Expected
        }

        It 'LC-21 keeps the earlier join of every run in text with LF and CRLF runs: <Case>' -ForEach $script:MixedRows {
            ConvertTo-CommandLineNormalizedText -CommandText $Text | Should -BeExactly $Expected
        }
    }

    Context 'invariants' {
        It 'LC-14 returns the same text when applied to its own output: <Case>' -ForEach $script:AllRows {
            $once = ConvertTo-CommandLineNormalizedText -CommandText $Text

            ConvertTo-CommandLineNormalizedText -CommandText $once | Should -BeExactly $once
        }

        It 'LC-15 returns the literal expected text: <Case>' -ForEach $script:UnaffectedRows {
            ConvertTo-CommandLineNormalizedText -CommandText $Text | Should -BeExactly $Expected
        }
    }

    Context 'nested single-quoted shell payloads' {
        It 'LC-17 joins a one-backslash continuation when the payload is expanded: <Case>' -ForEach $script:NestedOdd {
            $records = @(Read-CommandLineInvocationSegment -CommandText $Text)

            $records.Count | Should -Be 2
            $records[1].Tokens -join '|' | Should -BeExactly 'echo|a|b'
        }

        It 'LC-18 reports the line after a two-backslash run in the payload as its own record: <Case>' -ForEach $script:NestedEven {
            $records = @(Read-CommandLineInvocationSegment -CommandText $Text)

            $records.Count | Should -Be 3
            $records[2].Tokens -join '|' | Should -BeExactly 'git|status'
        }
    }
}
