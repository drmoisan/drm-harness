<#
    Case helper of ux-write-boundary-command.ProbeTable.Tests.ps1 (issue #1327). Functions only:
    the file sets no variable and runs no command when it is dot-sourced, once at discovery and
    once at run time.

    The probe table is generated. A row is one write command or one read-only command, one
    wrapper, and one path; its text is the wrapper template with {C} replaced by the command text
    and {P} by the path. The expected result of a row follows from the mode of its wrapper and
    from the records that the wrapper itself adds, so no expected result is written by hand. Every
    command text, path, and name is a synthetic fixture. {N} in a template is a line feed.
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
        and kind). The modes are exact, inert, after-cd, closed, and open.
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
        , @('group', '{ {C}; }', 'exact')
        , @('function-body', 'fixture_fn() { {C}; }', 'exact')
        , @('case-arm', 'case fixture in fixture) {C} ;; esac', 'exact')
        # Unquoted substitution.
        , @('unquoted-assignment', 'FIXTURE=$({C})', 'exact')
        , @('unquoted-argument', 'echo $({C})', 'exact')
        , @('process-input', 'cat <({C})', 'exact')
        , @('process-output', 'cat >({C})', 'exact', @(), $redirection)
        , @('unquoted-nested', 'echo $(echo $({C}))', 'exact')
        , @('unquoted-redirection-operand', 'echo fixture > $({C})', 'exact', @(), $redirection)
        , @('backtick-argument', 'echo `{C}`', 'open')
        , @('backtick-assignment', 'FIXTURE=`{C}`', 'open')
        # Quoted substitution.
        , @('quoted-assignment', 'FIXTURE="$({C})"', 'exact')
        , @('quoted-argument', 'echo "fixture $({C}) text"', 'exact')
        , @('quoted-argument-before-list', 'echo "$({C})" && true', 'exact')
        , @('here-string', 'cat <<< "$({C})"', 'exact')
        , @('quoted-if-condition', 'if [ -n "$({C})" ]; then true; fi', 'exact')
        , @('quoted-after-then', 'if true; then FIXTURE="$({C})"; fi', 'exact')
        , @('quoted-backtick-argument', 'echo "`{C}`"', 'exact')
        , @('quoted-backtick-assignment', 'FIXTURE="`{C}`"', 'exact')
        , @('quoted-redirection-operand', 'echo fixture > "$({C})"', 'exact', @(), $redirection)
        , @('descriptor-join', 'echo fixture >&$({C})', 'exact', @(), $redirection)
        , @('quoted-rm-operand', 'rm "fixture-$({C})"', 'exact', @(), @('rm/substitution', 'rm/substitution'))
        , @('quoted-beside-redirection', 'echo "$({C})" > out/fixture.log', 'exact', @(), $redirection)
        # Nested.
        , @('nested-quoted', 'echo "$(echo "$({C})")"', 'exact')
        , @('nested-in-unquoted', 'FIXTURE=$(echo "$({C})")', 'exact')
        , @('nested-backtick-in-quoted', 'echo "$(echo `{C}`)"', 'open')
        , @('nested-escaped-backtick', 'echo "`echo \`{C}\``"', 'open')
        # Body content.
        , @('body-pipe', 'echo "$(echo fixture | {C})"', 'exact')
        , @('body-list', 'echo "$(true && {C})"', 'exact')
        , @('body-subshell', 'echo "$( ({C}) )"', 'exact')
        , @('body-group', 'echo "$({ {C}; })"', 'exact')
        , @('body-after-apostrophe', 'FIXTURE="$(echo "fixture''s"; {C})"', 'exact')
        , @('after-body-with-apostrophe', 'FIXTURE="$(echo "fixture''s")"; {C}', 'exact')
        , @('body-case-arm', 'FIXTURE="$(case fixture in fixture) {C} ;; esac)"', 'exact')
        , @('body-after-comment', 'FIXTURE="$(true # fixture ){N}{C})"', 'exact')
        , @('body-after-expansion', 'FIXTURE="$(echo ${FIXTURE//)/}; {C})"', 'exact')
        , @('body-after-heredoc', 'FIXTURE="$(cat <<''FIXTURE''{N}fixture ){N}FIXTURE{N}{C})"', 'exact')
        # Expanded heredoc body.
        , @('heredoc-substitution', 'cat <<FIXTURE{N}fixture $({C}) text{N}FIXTURE', 'exact')
        , @('heredoc-backtick', 'cat <<FIXTURE{N}`{C}`{N}FIXTURE', 'exact')
        # Directory change.
        , @('cd-in-quoted-body', 'FIXTURE="$(cd fixture-folder && {C})"', 'after-cd')
        , @('cd-in-unquoted-body', 'FIXTURE=$(cd fixture-folder && {C})', 'after-cd')
        , @('cd-before-quoted-body', 'cd fixture-folder && FIXTURE="$({C})"', 'after-cd')
        # Scanner state before a later command.
        , @('after-comment-with-apostrophe', 'true # fixture''s note{N}{C}', 'exact')
        , @('after-expansion', 'echo ${FIXTURE}; {C}', 'exact')
        , @('after-default-expansion', 'echo ${FIXTURE:-fixture}; {C}', 'exact')
        , @('after-length-expansion', 'echo ${#FIXTURE}; {C}', 'exact')
        , @('after-array-expansion', 'echo ${FIXTURE[@]}; {C}', 'exact')
        , @('after-escaped-quote', 'echo \"; {C}', 'exact')
        , @('after-hash-in-word', 'echo fixture#name; {C}', 'exact')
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

function Get-UxBoundaryProbeRow {
    <#
    .SYNOPSIS
        Return every row of the probe table with its derived expected result.
    .DESCRIPTION
        A row holds Id, Text, Mode, Name (the command name of an unresolvable record), Target
        (the expected operands in order), Unresolvable (the expected command and kind pairs in
        order), and AtLeast (the row expects no target and at least one unresolvable record of
        Name, in place of an exact unresolvable list).
    #>
    $commandList = @(Get-UxBoundaryProbeWriteCommand) + @(Get-UxBoundaryProbeReadCommand)
    $pathList = @(Get-UxBoundaryProbePath)
    return @(foreach ($wrapper in Get-UxBoundaryProbeWrapper) {
            foreach ($command in $commandList) {
                foreach ($path in $pathList) {
                    $commandTarget = @($command.Target | ForEach-Object { $_.Replace('{P}', $path.Path) })
                    $mode = $wrapper.Mode
                    if ($mode -ceq 'open') { $mode = if ($command.Kind -ceq 'word') { 'closed' } else { 'exact' } }
                    # A read-only command adds nothing, so every mode gives the records of the wrapper.
                    if ($command.Kind -ceq 'read' -and $mode -cne 'inert') { $mode = 'exact' }
                    $target = @()
                    $unresolvable = @()
                    if ($mode -ceq 'exact') { $target = @($wrapper.OwnTarget) + $commandTarget; $unresolvable = @($wrapper.OwnUnresolvable) }
                    elseif ($mode -ceq 'after-cd') { $target = @($wrapper.OwnTarget); $unresolvable = @($wrapper.OwnUnresolvable) + @($commandTarget | ForEach-Object { "$($command.Name)/relative-after-cd" }) }
                    @{
                        Id           = "$($wrapper.Label).$($command.Label).$($path.Label)"
                        Text         = $wrapper.Template.Replace('{C}', $command.Text.Replace('{P}', $path.Path))
                        Mode         = $mode
                        Name         = $command.Name
                        Target       = $target
                        Unresolvable = $unresolvable
                        AtLeast      = $mode -ceq 'closed'
                    }
                }
            }
        })
}

function Get-UxBoundaryProbeObserved {
    <# .SYNOPSIS Return the compared parts of a parser result: the operands, the command and kind pairs, and the uncovered count. #>
    param([Parameter(Mandatory)] [object] $Result)
    return @{
        Target       = @($Result.Target | ForEach-Object { [string] $_.Operand })
        Unresolvable = @($Result.Unresolvable | ForEach-Object { "$($_.Command)/$($_.Kind)" })
        Uncovered    = @($Result.Uncovered).Count
    }
}

function Test-UxBoundaryProbeRow {
    <# .SYNOPSIS Return true when the observed parts of a result are the expected result of the row. #>
    param([Parameter(Mandatory)] [hashtable] $Row, [Parameter(Mandatory)] [hashtable] $Observed)
    if ($Observed.Uncovered -ne 0) { return $false }
    if ($Row.AtLeast) { return $Observed.Target.Count -eq 0 -and @($Observed.Unresolvable | Where-Object { $_.StartsWith("$($Row.Name)/", [System.StringComparison]::Ordinal) }).Count -gt 0 }
    return ($Observed.Target -join "`n") -ceq ($Row.Target -join "`n") -and ($Observed.Unresolvable -join "`n") -ceq ($Row.Unresolvable -join "`n")
}

function Format-UxBoundaryProbeResult {
    <# .SYNOPSIS Return one line for an expected or observed result. #>
    param([Parameter(Mandatory)] [hashtable] $Part, [switch] $AtLeast, [string] $Name = '')
    if ($AtLeast) { return "T[] U[at least one $Name]" }
    return 'T[{0}] U[{1}]' -f ($Part.Target -join ', '), ($Part.Unresolvable -join ', ')
}
