<#
    Case helper of ux-write-boundary-command.ProbeTable.Tests.ps1 (issue #1327). Functions only:
    the file sets no variable and runs no command when it is dot-sourced, once at discovery and
    once at run time.

    The probe table is generated. A row is one write command or one read-only command, one
    wrapper, and one path; its text is the wrapper template with {C} replaced by the command text
    and {P} by the path. The expected result of a row follows from the mode of its wrapper and
    from the records that the wrapper itself adds, so no expected result is written by hand. Every
    command text, path, and name is a synthetic fixture. {N} in a template is a line feed.

    The form rows (Get-UxBoundaryProbeFormRow) are generated in the same way for the plain forms of
    the structure reader and for the forms outside them: one wrapper per plain form, and one
    fragment per excluded form in the positions before, around, and beside.
#>

function Get-UxBoundaryProbeWriteCommand {
    <# .SYNOPSIS Return the modelled write commands: kind, label, the name in a record, the text, and the targets in order. #>
    return @(
        @{ Kind = 'operator'; Label = 'write-redirection'; Name = 'redirection'; Text = 'echo fixture > {P}'; Target = @('{P}') }
        @{ Kind = 'operator'; Label = 'append-redirection'; Name = 'redirection'; Text = 'echo fixture >> {P}'; Target = @('{P}') }
        @{ Kind = 'word'; Label = 'cp'; Name = 'cp'; Text = 'cp fixture-in.txt {P}'; Target = @('{P}') }
        @{ Kind = 'word'; Label = 'mv'; Name = 'mv'; Text = 'mv {P} fixture-out.txt'; Target = @('{P}', 'fixture-out.txt') }
        @{ Kind = 'word'; Label = 'tee'; Name = 'tee'; Text = 'tee -a {P}'; Target = @('{P}') }
        @{ Kind = 'word'; Label = 'sed'; Name = 'sed'; Text = 'sed -i s/fixture-a/fixture-b/ {P}'; Target = @('{P}') }
        @{ Kind = 'word'; Label = 'touch'; Name = 'touch'; Text = 'touch {P}'; Target = @('{P}') }
        @{ Kind = 'word'; Label = 'mkdir'; Name = 'mkdir'; Text = 'mkdir -p {P}'; Target = @('{P}') }
        @{ Kind = 'word'; Label = 'rm'; Name = 'rm'; Text = 'rm -f {P}'; Target = @('{P}') }
    )
}

function Get-UxBoundaryProbeReadCommand {
    <# .SYNOPSIS Return the read-only commands, which add no record under any wrapper. #>
    return @(
        @{ Kind = 'read'; Label = 'read-cat'; Name = ''; Text = 'cat {P}'; Target = @() }
        @{ Kind = 'read'; Label = 'read-grep'; Name = ''; Text = 'grep -n fixture {P}'; Target = @() }
        @{ Kind = 'read'; Label = 'read-ls'; Name = ''; Text = 'ls {P}'; Target = @() }
        @{ Kind = 'read'; Label = 'read-sed'; Name = ''; Text = 'sed s/fixture-a/fixture-b/ {P}'; Target = @() }
        @{ Kind = 'read'; Label = 'read-test'; Name = ''; Text = 'test -f {P}'; Target = @() }
        @{ Kind = 'read'; Label = 'read-echo'; Name = ''; Text = 'echo {P}'; Target = @() }
        @{ Kind = 'read'; Label = 'read-revision'; Name = ''; Text = 'git rev-parse HEAD'; Target = @() }
        @{ Kind = 'read'; Label = 'read-date'; Name = ''; Text = 'date'; Target = @() }
    )
}

function Get-UxBoundaryProbePath {
    <# .SYNOPSIS Return the two fixture paths: one under the production pattern of the fixture profile and one outside it. #>
    return @(
        @{ Label = 'governed'; Path = 'src/main/fixture.ts' }
        @{ Label = 'other'; Path = 'docs/fixture.md' }
    )
}

function Get-UxBoundaryProbeWrapper {
    <#
    .SYNOPSIS
        Return the wrappers: label, template, mode, and the records the wrapper itself adds.
    .DESCRIPTION
        Each entry is label, template, mode, own targets, and own unresolvable records (command
        and kind). The modes are exact, inert, after-cd, closed, and open. A closed wrapper holds
        a form outside the plain forms of the structure reader, so its text is read fail closed.
    #>
    $redirection = @('redirection/substitution')
    $table = @(
        # Command position.
        , @('plain', '{C}', 'exact')
        , @('if-then', 'if true; then {C}; fi', 'exact')
        , @('while-do', 'while true; do {C}; done', 'exact')
        , @('negation', '! {C}', 'exact')
        , @('env-prefix', 'env FIXTURE=1 {C}', 'exact')
        , @('sudo-prefix', 'sudo -u fixture-user {C}', 'exact')
        , @('assignment-prefix', 'FIXTURE=1 {C}', 'exact')
        , @('leading-redirection', '2>out/fixture.log {C}', 'exact', @('out/fixture.log'))
        , @('pipe-target', 'echo fixture | {C}', 'exact')
        , @('pipe-source', '{C} | cat', 'exact')
        , @('and-list', 'true && {C}', 'exact')
        , @('next-line', 'true{N}{C}', 'exact')
        , @('background', '{C} &', 'exact')
        , @('subshell', '({C})', 'exact')
        , @('group', '{ {C}; }', 'closed')
        , @('function-body', 'fixture_fn() { {C}; }', 'closed')
        , @('case-arm', 'case fixture in fixture) {C} ;; esac', 'closed')
        # Unquoted substitution.
        , @('unquoted-assignment', 'FIXTURE=$({C})', 'exact')
        , @('unquoted-argument', 'echo $({C})', 'exact')
        , @('process-input', 'cat <({C})', 'closed')
        , @('process-output', 'cat >({C})', 'closed', @(), $redirection)
        , @('unquoted-nested', 'echo $(echo $({C}))', 'exact')
        , @('unquoted-redirection-operand', 'echo fixture > $({C})', 'exact', @(), $redirection)
        , @('backtick-argument', 'echo `{C}`', 'closed')
        , @('backtick-assignment', 'FIXTURE=`{C}`', 'closed')
        # Quoted substitution.
        , @('quoted-assignment', 'FIXTURE="$({C})"', 'closed')
        , @('quoted-argument', 'echo "fixture $({C}) text"', 'closed')
        , @('quoted-argument-before-list', 'echo "$({C})" && true', 'closed')
        , @('here-string', 'cat <<< "$({C})"', 'closed')
        , @('quoted-if-condition', 'if [ -n "$({C})" ]; then true; fi', 'closed')
        , @('quoted-after-then', 'if true; then FIXTURE="$({C})"; fi', 'closed')
        , @('quoted-backtick-argument', 'echo "`{C}`"', 'closed')
        , @('quoted-backtick-assignment', 'FIXTURE="`{C}`"', 'closed')
        , @('quoted-redirection-operand', 'echo fixture > "$({C})"', 'closed', @(), $redirection)
        , @('descriptor-join', 'echo fixture >&$({C})', 'exact', @(), $redirection)
        , @('quoted-rm-operand', 'rm "fixture-$({C})"', 'closed', @(), @('rm/substitution', 'rm/substitution'))
        , @('quoted-beside-redirection', 'echo "$({C})" > out/fixture.log', 'closed', @(), $redirection)
        # Nested.
        , @('nested-quoted', 'echo "$(echo "$({C})")"', 'closed')
        , @('nested-in-unquoted', 'FIXTURE=$(echo "$({C})")', 'closed')
        , @('nested-backtick-in-quoted', 'echo "$(echo `{C}`)"', 'closed')
        , @('nested-escaped-backtick', 'echo "`echo \`{C}\``"', 'closed')
        # Body content.
        , @('body-pipe', 'echo "$(echo fixture | {C})"', 'closed')
        , @('body-list', 'echo "$(true && {C})"', 'closed')
        , @('body-subshell', 'echo "$( ({C}) )"', 'closed')
        , @('body-group', 'echo "$({ {C}; })"', 'closed')
        , @('body-after-apostrophe', 'FIXTURE="$(echo "fixture''s"; {C})"', 'closed')
        , @('after-body-with-apostrophe', 'FIXTURE="$(echo "fixture''s")"; {C}', 'closed')
        , @('body-case-arm', 'FIXTURE="$(case fixture in fixture) {C} ;; esac)"', 'closed')
        , @('body-after-comment', 'FIXTURE="$(true # fixture ){N}{C})"', 'closed')
        , @('body-after-expansion', 'FIXTURE="$(echo ${FIXTURE//)/}; {C})"', 'closed')
        , @('body-after-heredoc', 'FIXTURE="$(cat <<''FIXTURE''{N}fixture ){N}FIXTURE{N}{C})"', 'closed')
        # Expanded heredoc body.
        , @('heredoc-substitution', 'cat <<FIXTURE{N}fixture $({C}) text{N}FIXTURE', 'closed')
        , @('heredoc-backtick', 'cat <<FIXTURE{N}`{C}`{N}FIXTURE', 'closed')
        # Directory change.
        , @('cd-in-quoted-body', 'FIXTURE="$(cd fixture-folder && {C})"', 'closed')
        , @('cd-in-unquoted-body', 'FIXTURE=$(cd fixture-folder && {C})', 'after-cd')
        , @('cd-before-quoted-body', 'cd fixture-folder && FIXTURE="$({C})"', 'closed')
        # Scanner state before a later command.
        , @('after-comment-with-apostrophe', 'true # fixture''s note{N}{C}', 'exact')
        , @('after-expansion', 'echo ${FIXTURE}; {C}', 'exact')
        , @('after-default-expansion', 'echo ${FIXTURE:-fixture}; {C}', 'closed')
        , @('after-length-expansion', 'echo ${#FIXTURE}; {C}', 'closed')
        , @('after-array-expansion', 'echo ${FIXTURE[@]}; {C}', 'closed')
        , @('after-escaped-quote', 'echo \"; {C}', 'closed')
        , @('after-hash-in-word', 'echo fixture#name; {C}', 'closed')
        , @('after-quoted-text', 'echo "fixture text" ''fixture text''; {C}', 'exact')
        , @('after-shift-same-line', 'echo $((1<<2)); {C}', 'closed')
        , @('after-shift-next-line', 'echo $((1<<2)){N}{C}', 'closed')
        # Inert.
        , @('single-quoted', 'echo ''$({C})''', 'inert')
        , @('escaped-dollar', 'echo "\$({C})"', 'inert')
        , @('double-quoted-text', 'echo "{C}"', 'inert')
        , @('comment-text', 'true # {C}', 'inert')
        , @('quoted-heredoc-body', 'cat <<''FIXTURE''{N}$({C}){N}FIXTURE', 'inert')
        , @('message-heredoc', 'git commit -m "$(cat <<''FIXTURE''{N}{C}{N}FIXTURE{N})"', 'inert')
    )
    return @(foreach ($entry in $table) {
            @{
                Label           = $entry[0]
                Template        = $entry[1].Replace('{N}', "`n")
                Mode            = $entry[2]
                OwnTarget       = @(if ($entry.Count -gt 3) { $entry[3] })
                OwnUnresolvable = @(if ($entry.Count -gt 4) { $entry[4] })
            }
        })
}

function Get-UxBoundaryProbeRegressionId {
    <#
    .SYNOPSIS
        Return the id of every row that differed in a run of the table; each is kept as a named case.
    .DESCRIPTION
        Cycle 3 of issue #1327: the 36 rows of each write command under the two wrappers that hold
        a double-quoted string with an apostrophe inside a quoted body. They differed in a run of
        the table against a draft of the lexical pass in which a quoted span inside a body was read
        as command text.
    #>
    return @(foreach ($wrapper in 'body-after-apostrophe', 'after-body-with-apostrophe') {
            foreach ($command in Get-UxBoundaryProbeWriteCommand) { foreach ($path in Get-UxBoundaryProbePath) { "$wrapper.$($command.Label).$($path.Label)" } }
        })
}

function ConvertTo-UxBoundaryProbeRow {
    <#
    .SYNOPSIS
        Return one row: the wrapper template with the command and the path, and the result derived from the mode.
    .DESCRIPTION
        A row holds Id, Text, Mode, Name (the command name of an unresolvable record), Target
        (the expected operands in order), Unresolvable (the expected command and kind pairs in
        order), AtLeast (the row expects no target and at least one unresolvable record of
        Name, in place of an exact unresolvable list), and OwnOnly (a read-only command under a
        closed wrapper with own records: no target and one or more records, each with a command
        of the wrapper's own records).
    #>
    param([Parameter(Mandatory)] [hashtable] $Wrapper, [Parameter(Mandatory)] [hashtable] $Command, [Parameter(Mandatory)] [hashtable] $Path)
    $commandTarget = @($Command.Target | ForEach-Object { $_.Replace('{P}', $Path.Path) })
    $mode = $Wrapper.Mode
    if ($mode -ceq 'open') { $mode = if ($Command.Kind -ceq 'word') { 'closed' } else { 'exact' } }
    # A read-only command adds no command of its own: a closed wrapper with own records keeps records of those commands only.
    $ownOnly = @()
    if ($Command.Kind -ceq 'read' -and $mode -ceq 'closed' -and $Wrapper.OwnUnresolvable.Count -gt 0) { $ownOnly = @($Wrapper.OwnUnresolvable | ForEach-Object { $_.Substring(0, $_.IndexOf('/')) }) }
    elseif ($Command.Kind -ceq 'read' -and $mode -cne 'inert') { $mode = 'exact' }
    $target = @()
    $unresolvable = @()
    if ($mode -ceq 'exact') { $target = @($Wrapper.OwnTarget) + $commandTarget; $unresolvable = @($Wrapper.OwnUnresolvable) }
    elseif ($mode -ceq 'after-cd') {
        # A path that starts at the profile folder or at the root does not depend on the directory.
        $target = @($Wrapper.OwnTarget) + @($commandTarget | Where-Object { $_ -cmatch '^[~/]' })
        $unresolvable = @($Wrapper.OwnUnresolvable) + @($commandTarget | Where-Object { $_ -cnotmatch '^[~/]' } | ForEach-Object { "$($Command.Name)/relative-after-cd" })
    }
    return @{
        Id           = "$($Wrapper.Label).$($Command.Label).$($Path.Label)"
        Text         = $Wrapper.Template.Replace('{C}', $Command.Text.Replace('{P}', $Path.Path))
        Mode         = $mode
        Name         = $Command.Name
        Target       = $target
        Unresolvable = $unresolvable
        AtLeast      = $mode -ceq 'closed' -and $ownOnly.Count -eq 0
        OwnOnly      = $ownOnly
    }
}

function Get-UxBoundaryProbeRow {
    <# .SYNOPSIS Return every row of the probe table with its derived expected result. #>
    $commandList = @(Get-UxBoundaryProbeWriteCommand) + @(Get-UxBoundaryProbeReadCommand)
    $pathList = @(Get-UxBoundaryProbePath)
    return @(foreach ($wrapper in Get-UxBoundaryProbeWrapper) {
            foreach ($command in $commandList) { foreach ($path in $pathList) { ConvertTo-UxBoundaryProbeRow -Wrapper $wrapper -Command $command -Path $path } }
        })
}

function Get-UxBoundaryProbePlainWrapper {
    <#
    .SYNOPSIS
        Return one wrapper per plain form of the structure reader, in the shape of Get-UxBoundaryProbeWrapper.
    .DESCRIPTION
        The 23 wrappers of the table that hold plain forms only, and one wrapper for each further
        plain form. {T} in a template is a tab.
    #>
    $kept = @(
        'plain', 'if-then', 'while-do', 'negation', 'env-prefix', 'sudo-prefix', 'assignment-prefix', 'leading-redirection', 'pipe-target', 'pipe-source', 'and-list', 'next-line', 'background', 'subshell'
        'unquoted-assignment', 'unquoted-argument', 'unquoted-nested', 'unquoted-redirection-operand', 'descriptor-join', 'cd-in-unquoted-body', 'after-comment-with-apostrophe', 'after-expansion', 'after-quoted-text'
    )
    $log = @('out/fixture.log')
    $table = @(
        , @('form-single-quoted-word', 'echo ''fixture text''; {C}')
        , @('form-double-quoted-word', 'echo "fixture $FIXTURE ${FIXTURE} text"; {C}')
        , @('form-escaped-blank', 'echo fixture\ name; {C}')
        , @('form-case-parenthesized', 'case fixture in (fixture) {C}; esac')
        , @('form-test-brackets', '[[ -n fixture ]] && {C}')
        , @('form-operator-semicolon', 'true ; {C}')
        , @('form-operator-ampersand', 'true & {C}')
        , @('form-operator-and', 'true && {C}')
        , @('form-operator-pipe', 'true | {C}')
        , @('form-operator-or', 'false || {C}')
        , @('form-operator-write', 'true > out/fixture.log; {C}', $log)
        , @('form-operator-append', 'true >> out/fixture.log; {C}', $log)
        , @('form-operator-input', 'true < fixture-in.txt; {C}')
        , @('form-operator-read-write', 'true 3<> out/fixture.log; {C}', $log)
        , @('form-operator-here-string', 'cat <<< fixture; {C}')
        , @('form-operator-output-join', 'true >& out/fixture.log; {C}', $log)
        , @('form-operator-input-join', 'true <&0; {C}')
        , @('form-operator-both', 'true &> out/fixture.log; {C}', $log)
        , @('form-operator-both-append', 'true &>> out/fixture.log; {C}', $log)
        , @('form-comment-line', '# fixture note{N}{C}')
        , @('form-heredoc-bare', 'cat <<FIXTURE{N}fixture $FIXTURE text{N}FIXTURE{N}{C}')
        , @('form-heredoc-single-quoted', 'cat <<''FIXTURE''{N}fixture $(text) `text`{N}FIXTURE{N}{C}')
        , @('form-heredoc-tab-stripped', 'cat <<-FIXTURE{N}{T}fixture text{N}{T}FIXTURE{N}{C}')
        , @('form-here-string-quoted', 'cat <<< ''fixture text''{N}{C}')
        , @('form-message-heredoc', 'git commit -m "$(cat <<''FIXTURE''{N}fixture (note) "text"{N}FIXTURE{N})"; {C}')
    )
    return @(
        Get-UxBoundaryProbeWrapper | Where-Object { $kept -ccontains $_.Label }
        foreach ($entry in $table) {
            @{ Label = $entry[0]; Template = $entry[1].Replace('{N}', "`n").Replace('{T}', "`t"); Mode = 'exact'; OwnTarget = @(if ($entry.Count -gt 2) { $entry[2] }); OwnUnresolvable = @() }
        }
    )
}

function Get-UxBoundaryProbeExcludedForm {
    <#
    .SYNOPSIS
        Return one fragment per form outside the plain forms: label and text.
    .DESCRIPTION
        No fragment holds a modelled write word or an output operator, so every record of a row comes
        from the command beside the fragment. Once marks a fragment that has no around row: a second
        copy of an unterminated span closes the first, and the text is then a plain quoted word.
    #>
    $lineFeed = "`n"
    return @(
        @{ Label = 'ansi-c-string'; Text = '$''fixture\''s''' }
        @{ Label = 'locale-string'; Text = '$"fixture text"' }
        @{ Label = 'backtick-substitution'; Text = '`date`' }
        @{ Label = 'arithmetic-expansion'; Text = '$((1 + 2))' }
        @{ Label = 'arithmetic-brackets'; Text = '$[1 + 2]' }
        @{ Label = 'default-expansion'; Text = '${FIXTURE:-fixture}' }
        @{ Label = 'quoted-substitution'; Text = '"$(date)"' }
        @{ Label = 'line-continuation'; Text = 'fixture \' + $lineFeed + 'name' }
        @{ Label = 'hash-in-word'; Text = 'fixture#name' }
        @{ Label = 'hash-after-escaped-blank'; Text = 'fixture\ #name' }
        @{ Label = 'control-character'; Text = 'fixture' + [char] 1 + 'name' }
        @{ Label = 'carriage-return'; Text = 'fixture' + [char] 13 }
        @{ Label = 'live-no-break-space'; Text = 'fixture' + [char] 0xA0 + 'name' }
        @{ Label = 'case-statement'; Text = 'case fixture in fixture) true ;; esac' }
        @{ Label = 'extended-glob'; Text = 'fixture-@(a|b)' }
        @{ Label = 'process-substitution'; Text = '<(date)' }
        @{ Label = 'brace-group'; Text = '{ true; }' }
        @{ Label = 'heredoc-backslash-delimiter'; Text = '<<\FIXTURE' + $lineFeed + 'fixture text' + $lineFeed + 'FIXTURE' + $lineFeed + 'true' }
        @{ Label = 'unterminated-double-quote'; Text = '"fixture text'; Once = $true }
        @{ Label = 'live-escaped-quote'; Text = 'fixture\''s' }
        @{ Label = 'quoted-escaped-quote'; Text = '"fixture \" text"' }
        @{ Label = 'backslash-before-letter'; Text = '\fixture' }
        @{ Label = 'escaped-blank-at-word-end'; Text = 'fixture\ ' }
        @{ Label = 'subscript-after-name'; Text = 'fixture[1]' }
        @{ Label = 'regex-test'; Text = '[[ fixture =~ fix ]]' }
    )
}

function Get-UxBoundaryProbeFormRow {
    <#
    .SYNOPSIS
        Return the form rows: the plain rows and the excluded rows, each with Set and its derived expected result.
    .DESCRIPTION
        Plain rows: each plain wrapper with each command and each of three paths (the two of the
        table and a path under the fixture receipt store) gives the exact result of its mode.
        Excluded rows: each fragment {E} in the positions before (echo {E}; {C}), around
        (echo {E}; {C}; echo {E}), and beside (echo {E} > {P}). A write row expects no target and
        one or more records of its command, one of them with the path as its Operand; a beside row
        expects the same for redirection; a read-only row in before and around expects no record.
    #>
    $commandList = @(Get-UxBoundaryProbeWriteCommand) + @(Get-UxBoundaryProbeReadCommand) + @(@{ Kind = 'read'; Label = 'read-grep-case'; Name = ''; Text = 'grep -c case {P}'; Target = @() })
    $pathList = @(Get-UxBoundaryProbePath) + @(@{ Label = 'store'; Path = '~/.drm-harness/ux-approval/fixture-record.json' })
    $beside = @{ Kind = 'operator'; Label = 'beside'; Name = 'redirection'; Text = '{P}'; Target = @('{P}') }
    return @(
        foreach ($wrapper in Get-UxBoundaryProbePlainWrapper) {
            foreach ($command in $commandList) {
                foreach ($path in $pathList) {
                    $row = ConvertTo-UxBoundaryProbeRow -Wrapper $wrapper -Command $command -Path $path
                    $row.Id = "plain:$($row.Id)"
                    $row.Set = 'plain'
                    $row
                }
            }
        }
        foreach ($form in Get-UxBoundaryProbeExcludedForm) {
            $position = @(
                @{ Label = "$($form.Label).before"; Template = "echo $($form.Text); {C}"; Mode = 'closed'; OwnTarget = @(); OwnUnresolvable = @() }
                if (-not $form.ContainsKey('Once')) { @{ Label = "$($form.Label).around"; Template = "echo $($form.Text); {C}; echo $($form.Text)"; Mode = 'closed'; OwnTarget = @(); OwnUnresolvable = @() } }
            )
            foreach ($path in $pathList) {
                foreach ($wrapper in $position) {
                    foreach ($command in $commandList) {
                        $row = ConvertTo-UxBoundaryProbeRow -Wrapper $wrapper -Command $command -Path $path
                        $row.Id = "excluded:$($row.Id)"
                        $row.Set = 'excluded'
                        if ($command.Kind -cne 'read') { $row.Operand = $path.Path }
                        $row
                    }
                }
                $row = ConvertTo-UxBoundaryProbeRow -Wrapper @{ Label = $form.Label; Template = "echo $($form.Text) > {C}"; Mode = 'closed'; OwnTarget = @(); OwnUnresolvable = @() } -Command $beside -Path $path
                $row.Id = "excluded:$($row.Id)"
                $row.Set = 'excluded'
                $row.Operand = $path.Path
                $row
            }
        }
    )
}

function Get-UxBoundaryProbeObserved {
    <# .SYNOPSIS Return the compared parts of a parser result: the operands, the command and kind pairs, the command and operand pairs, and the uncovered count. #>
    param([Parameter(Mandatory)] [object] $Result)
    return @{
        Target       = @($Result.Target | ForEach-Object { [string] $_.Operand })
        Unresolvable = @($Result.Unresolvable | ForEach-Object { "$($_.Command)/$($_.Kind)" })
        Operand      = @($Result.Unresolvable | ForEach-Object { "$($_.Command)/$($_.Operand)" })
        Uncovered    = @($Result.Uncovered).Count
    }
}

function Test-UxBoundaryProbeRow {
    <# .SYNOPSIS Return true when the observed parts of a result are the expected result of the row. #>
    param([Parameter(Mandatory)] [hashtable] $Row, [Parameter(Mandatory)] [hashtable] $Observed)
    if ($Observed.Uncovered -ne 0) { return $false }
    # A form row of a write command also names the operand that one record of the command carries.
    if ($Row.ContainsKey('Operand') -and $Observed.Operand -cnotcontains "$($Row.Name)/$($Row.Operand)") { return $false }
    if ($Row.AtLeast) { return $Observed.Target.Count -eq 0 -and @($Observed.Unresolvable | Where-Object { $_.StartsWith("$($Row.Name)/", [System.StringComparison]::Ordinal) }).Count -gt 0 }
    if ($Row.OwnOnly.Count -gt 0) { return $Observed.Target.Count -eq 0 -and $Observed.Unresolvable.Count -gt 0 -and @($Observed.Unresolvable | Where-Object { $Row.OwnOnly -cnotcontains $_.Substring(0, $_.IndexOf('/')) }).Count -eq 0 }
    return ($Observed.Target -join "`n") -ceq ($Row.Target -join "`n") -and ($Observed.Unresolvable -join "`n") -ceq ($Row.Unresolvable -join "`n")
}

function Format-UxBoundaryProbeResult {
    <# .SYNOPSIS Return one line for an expected or observed result. #>
    param([Parameter(Mandatory)] [hashtable] $Part, [switch] $AtLeast, [string] $Name = '')
    if ($AtLeast) { return "T[] U[at least one $Name]" }
    if ($Part.ContainsKey('OwnOnly') -and $Part.OwnOnly.Count -gt 0) { return "T[] U[one or more of $($Part.OwnOnly -join ', ')]" }
    return 'T[{0}] U[{1}]' -f ($Part.Target -join ', '), ($Part.Unresolvable -join ', ')
}
