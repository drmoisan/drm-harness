<#
.SYNOPSIS
    Pure structure reader of the Bash write-target extraction of the UX write boundary (issue #1327).

.DESCRIPTION
    Functions-only file, dot-sourced by enforce-ux-write-boundary.ps1 on each runtime before
    ux-write-boundary-command.ps1, whose function Get-UxWriteBoundaryCommandTarget calls it. It
    imports nothing, dot-sources nothing, performs no I/O, and reads no environment variable. The
    copies under .claude/hooks, .codex/hooks, and both bundles are byte-identical.

    A command text is resolved only when every character of it is accounted for by the plain forms
    below. "Live" means outside a single-quoted span, a double-quoted span, a comment, and a
    heredoc body. Every other text is unresolvable with the one shape outside-plain-forms.

    Plain forms, by label:
      - characters: tab, line feed, and printable ASCII. A character from U+0080 upward is plain
        only inside a quoted span, a comment, or a heredoc body. Every other control character and
        U+007F are plain nowhere.
      - word: live printable ASCII other than blank ; & | < > ( ) { } ' " backtick $ backslash
        and #. A live [ directly after a letter, a digit, or _ (a subscript) and the live word =~
        are outside the list.
      - operator: a maximal live run of ; & | < > that is exactly one of ; & && | || > >> < <>
        <<< >& <& &> &>> or a heredoc operator. Descriptor digits before an operator are word
        characters. The runs ;; |& and >| are outside the list.
      - comment: a live # at the start of the text, directly after a live line feed, or directly
        after a live space or tab that is not the second character of a backslash pair, to the
        next line feed. Every other live # is outside the list.
      - single-quoted: ' to the next '.
      - double-quoted: " to the next " that is not the second character of a backslash pair. It
        holds the characters above, a backslash with any following character other than a line
        feed and ", and the dollar forms. A backtick and an escaped " are outside the list.
      - dollar: $NAME and ${NAME}; $? $$ $! $@ $* and $0 to $9; a $ directly before a blank, a
        tab, a line feed, or the end of the text; in a double-quoted span a $ directly before the
        closing " or a pipe; and the live $( of the parentheses form. A word that holds one of
        these forms other than $( where a command word can stand is outside the list, because
        Bash runs what the variable holds. An assignment word and the operand of a redirection
        stay plain.
      - backslash-pair: a live backslash with a following space or tab, when the character
        directly after the pair is a word character that is not a digit. Every other live
        backslash, a line continuation included, is outside the list.
      - parentheses: a live ( directly after the start of the text, a blank, a tab, a line feed,
        ; & or a pipe, and not directly before (; and a live $( not directly before (; each with
        its matching live ). The text between them is plain and holds no heredoc operator.
      - heredoc: outside parentheses, at most one on a line: << or <<-, optional blanks, and a
        delimiter word of letters, digits, and _ written bare or between single quotes, followed
        by a blank or a line feed. Every quoted span and parenthesis that opens on the header
        line closes on it. The body ends at the first line equal to the delimiter word, which
        must exist. With a bare delimiter the body holds no backtick, no $ directly before ( { or
        [, and no backslash directly before a line feed.
      - message-heredoc: a double-quoted span whose whole content is $(cat <<'WORD', a line feed,
        body lines of which none equals WORD, a line equal to WORD, a line feed, and ). Each
        character between the two quote characters is written as a $, so the parser reads one
        quoted word of the same length, and a run of 15 or more $ marks the span. It assumes the
        recursive parse of Bash 4.4 or later.

    Rule Q (quote-blind read): the records of an unresolvable text come only from three blind
    texts that hold no quote character, no heredoc operator, no backtick, and no bracket
    (ConvertTo-UxWriteBoundaryCommandBlindText). The parser reads each with every unit opaque, so
    each modelled write word that Bash could run as a command and each output operator gives an
    unresolvable record, whatever the quote state, and a text without either gives no record. The
    blind read applies no comment rule and inherits the limits of the command-word reading that
    the help block of ux-write-boundary-command.ps1 states.

    Rule S (receipt-store operand): the entry file resolves the operand of each unresolvable
    record, and each word of the blind texts, against the envelope cwd and the profile path. A
    path under the receipt store root is denied with and without a run.

    Rule M (message-heredoc operand): the span of a message-heredoc hides its body from the exact
    read. A text of plain forms that holds a span in a counted position is therefore unresolvable:
    its records come from rules Q and S (Test-UxWriteBoundaryCommandSpanOperand), and the targets
    of its exact read stand beside them, with each span read as fifteen letters x.
      - Counted: an operand, or a part of one, of a modelled write command, with the source of cp
        and the target directory of cp and mv in every spelling; the operand of an output
        redirection; a command word that is or holds a span, which always gives a record; each
        argument after a prefix word with an option that is not modelled; and an option name of
        cp, mv, or sed, as the next two rules state.
      - Name rule: each token of cp, mv, and sed before -- that starts with - counts when a span
        stands in its name part. The name part of a long option ends at =, and that of a short
        cluster at its first value letter: S or t for cp and mv; e, f, l, or i for sed. A token
        that is the value of the option before it is judged as well.
      - Old-form rule: with each span of sed read as fifteen letters x, also after --, the
        command counts when more tokens then name an in-place option, or, for a sed with an
        in-place option, a script option.
      - Not counted: the script of sed, an operand of sed without an in-place option, other
        option values (-d and -r of touch, -m of mkdir, -S of cp), the word of an input
        redirection, and every argument of a command that is not modelled. A commit message and a
        pull-request body therefore stay admitted.
      - Accepted consequence: one call that holds both a commit message and a counted span is
        refused as a whole while a run is active, until all four gates are approved (issue #1386).
      - Limit: where no command word is read (a text outside the plain forms, and a word after a
        prefix word with an option that is not modelled), a command name split by a span, and a
        body that names no modelled command, give no record.
      - Limit: a receipt-store path split between literal text and a span gives a record, but it
        is not recognized as a path under the receipt store.
      - Limit: a text that a shell runs as an argument, literal or in a span, is not read. This
        holds for sh -c, bash -c, and eval, of which the first two are reported as an uncovered
        form.

    Uncovered classes (listed apart from the covered tools):
      - Bash targets not visible in command text: variables, substitutions, and shell-expanded
        globs outside modelled commands. On a modelled write command such an operand is denied
        while a run is active, until all four gates are approved (issue #1386).
      - Recognized command forms, reported while a run is active and never denied: script files,
        interpreters with inline programs, xargs, find -exec, git checkout and git apply, package
        scripts, and formatters with a write option.
      - Tools outside the hook surface: MCP tools that write files, subprocesses of allowed
        commands, a human edit outside the agent, and Copilot, which has no PreToolUse twin.
      - On a file system that ignores case, a path spelled in another case.

    Limit statement (DD-12): the receipt prevents fabrication by assertion.
    It is not cryptographic authentication.
    A process that writes the store directly is not prevented.
    The controls are policy-level.

    Limit (DD-9): editing ux-state.json alone can open a boundary. Receipt-backed gate state is
    not implemented: the boundary reads gate state from ux-state.json only.

.NOTES
    Compatible with PowerShell 7+. The two word lists below are copies of the reserved words and
    the prefix words of ux-write-boundary-command-words.ps1, compared by the file name part of a word.
#>

$script:UxWriteBoundaryStructureReservedWord = @('if', 'then', 'else', 'elif', 'while', 'until', 'do', '!', 'coproc')
$script:UxWriteBoundaryStructurePrefixWord = @('sudo', 'command', 'nohup', 'time', 'env', 'exec', 'nice', 'builtin')
# Characters that end a word or start another form; every other printable ASCII character is a word character.
$script:UxWriteBoundaryStructureSpecial = " `t`n;&|<>(){}'`"``$\#"
$script:UxWriteBoundaryStructureLiveDollar = [regex]::new('\G\$(?:[A-Za-z_][A-Za-z0-9_]*|\{[A-Za-z_][A-Za-z0-9_]*\}|[?$!@*0-9]|(?=[ \t\n]|\z))', [System.Text.RegularExpressions.RegexOptions]::CultureInvariant)
$script:UxWriteBoundaryStructureQuotedDollar = [regex]::new('\G\$(?:[A-Za-z_][A-Za-z0-9_]*|\{[A-Za-z_][A-Za-z0-9_]*\}|[?$!@*0-9]|(?=[ \t\n"|]))', [System.Text.RegularExpressions.RegexOptions]::CultureInvariant)
$script:UxWriteBoundaryStructureMessage = [regex]::new('\G"\$\(cat <<''(?<word>[A-Za-z0-9_]+)''\n(?<body>(?:[^\n]*\n)*?)\k<word>\n\)"', [System.Text.RegularExpressions.RegexOptions]::CultureInvariant)

function ConvertTo-UxWriteBoundaryCommandBlindText {
    <#
    .SYNOPSIS
        Return the three quote-blind texts of rule Q for one command text.
    .DESCRIPTION
        Backslashes are read in pairs from the left. A backslash before a line feed is removed with
        the line feed in text 1, and in text 3 unless a # stands before it on its line at the start
        of the line or directly after a character that is no letter and no digit; otherwise, and in
        text 2 always, it is written as a blank and the line feed stays. A backslash before a quote
        character, a backtick, a letter, a digit, a space, or a tab is removed. Text 2 removes each
        subscript before an assignment operator. Each of $( ${ backtick ( ) { } is one unit: a ;
        in texts 1 and 2 and a blank in text 3. Each ' and " is removed in texts 1 and 3 and is a ;
        in text 2. Each run of < is one <, and each control character other than tab and line
        feed, and U+007F, is a blank.
    .OUTPUTS
        System.String[] with three texts.
    #>
    [CmdletBinding()]
    [OutputType([string[]])]
    param([AllowNull()] [AllowEmptyString()] [string] $CommandText)

    $source = [string] $CommandText
    $result = [System.Collections.Generic.List[string]]::new()
    foreach ($number in 1, 2, 3) {
        $builder = [System.Text.StringBuilder]::new($source.Length)
        $lineStart = 0
        for ($index = 0; $index -lt $source.Length; $index++) {
            $character = $source[$index]
            if ($character -ceq "`n") { $lineStart = $index + 1 }
            if ($character -cne '\' -or $index + 1 -ge $source.Length) { [void] $builder.Append($character); continue }
            $next = $source[$index + 1]
            $index++
            if ($next -ceq "`n") {
                $join = $number -eq 1 -or ($number -eq 3 -and $source.Substring($lineStart, $index - 1 - $lineStart) -cnotmatch '(?:^|[^A-Za-z0-9])#')
                if (-not $join) { [void] $builder.Append(" `n") }
                $lineStart = $index + 1
            } elseif ([char]::IsAsciiLetterOrDigit($next) -or " `t'`"``".Contains($next)) { [void] $builder.Append($next) }
            else { [void] $builder.Append($character).Append($next) }
        }
        $text = $builder.ToString()
        if ($number -eq 2) { $text = $text -creplace '(?<=[A-Za-z0-9_])\[[^\n]*?\](?=\+?=)', '' }
        $unit = if ($number -eq 3) { ' ' } else { ';' }
        $text = $text -creplace '\$[({]|[`(){}]', $unit
        $text = $text -creplace '[''"]', $(if ($number -eq 2) { ';' } else { '' })
        $text = $text -creplace '<+', '<'
        $result.Add(($text -creplace '[\x00-\x08\x0B-\x1F\x7F]', ' '))
    }
    return $result.ToArray()
}

function Read-UxWriteBoundaryCommandStructure {
    <#
    .SYNOPSIS
        Decide whether a command text holds plain forms only, and return its text for the parser.
    .PARAMETER CommandText
        The command text of one Bash call.
    .OUTPUTS
        PSCustomObject with Resolved, Shape (outside-plain-forms, or empty), Reason (a diagnostic
        label of the first character that no plain form accounts for: character, operator, hash,
        quote, dollar, backslash, continuation, parenthesis, brace, backtick, or heredoc; or
        empty), Text (the command text with each character of a message-heredoc span written as $),
        and Blind (the three texts of rule Q for a text that is not resolved, or none).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([AllowNull()] [AllowEmptyString()] [string] $CommandText)

    $source = [string] $CommandText
    $length = $source.Length
    $text = [System.Text.StringBuilder]::new($source)
    $special = $script:UxWriteBoundaryStructureSpecial
    $reason = ''
    # The state of one simple command: a command word was read, and the next word is the operand of a redirection.
    $commandSeen = $false
    $expectOperand = $false
    $saved = [System.Collections.Generic.Stack[bool]]::new()
    $wordStart = -1
    $wordDollar = $false
    $heredoc = $null
    $index = 0
    while ($reason.Length -eq 0 -and $index -le $length) {
        $character = if ($index -lt $length) { $source[$index] } else { [char] "`n" }
        $next = if ($index + 1 -lt $length) { $source[$index + 1] } else { [char] 0 }
        $isWord = $index -lt $length -and [int] $character -ge 0x21 -and [int] $character -le 0x7E -and -not $special.Contains($character)
        if ($isWord -or ($index -lt $length -and "'`"`$\".Contains($character))) {
            if ($wordStart -lt 0) { $wordStart = $index; $wordDollar = $false }
        } elseif ($wordStart -ge 0) {
            # The end of a word: its place in the simple command decides whether a dollar form is plain.
            $word = $source.Substring($wordStart, $index - $wordStart)
            $descriptor = $word -cmatch '^[0-9]+\z' -and ($character -ceq '<' -or $character -ceq '>')
            if ($expectOperand) { $expectOperand = $false }
            elseif (-not $commandSeen -and -not $descriptor -and $word -cnotmatch '^[A-Za-z_][A-Za-z0-9_]*\+?=') {
                $leaf = $word.Substring($word.LastIndexOf('/') + 1)
                $before = $word.StartsWith('-', [System.StringComparison]::Ordinal) -or $script:UxWriteBoundaryStructureReservedWord -ccontains $leaf -or $script:UxWriteBoundaryStructurePrefixWord -ccontains $leaf
                if (-not $before) { if ($wordDollar) { $reason = 'dollar'; break }; $commandSeen = $true }
            }
            $wordStart = -1
        }
        if ($index -ge $length) { break }

        if ($isWord) {
            if ($character -ceq '[' -and $index -gt 0 -and ([char]::IsAsciiLetterOrDigit($source[$index - 1]) -or $source[$index - 1] -ceq '_')) { $reason = 'character'; break }
            if ($character -ceq '=' -and $next -ceq '~' -and $wordStart -eq $index -and ($index + 2 -ge $length -or " `t`n".Contains($source[$index + 2]))) { $reason = 'character'; break }
            $index++; continue
        }
        if ($character -ceq ' ' -or $character -ceq "`t") { $index++; continue }
        if ($character -ceq "`n") {
            $commandSeen = $false; $expectOperand = $false
            if ($null -eq $heredoc) { $index++; continue }
            # The heredoc body: it ends at the first line equal to the delimiter word.
            if ($saved.Count -gt 0) { $reason = 'heredoc'; break }
            $start = $index + 1
            $closed = $false
            while (-not $closed -and $start -le $length) {
                $end = $source.IndexOf("`n", $start)
                $last = $end -lt 0
                if ($last) { $end = $length }
                $line = $source.Substring($start, $end - $start)
                if ($(if ($heredoc.Strip) { $line.TrimStart("`t") } else { $line }) -ceq $heredoc.Word) { $closed = $true; $index = $end; break }
                if ($line -cmatch '[\x00-\x08\x0B-\x1F\x7F]') { $reason = 'character'; break }
                if (-not $heredoc.Quoted -and ($line -cmatch '`|\$[({\[]' -or (-not $last -and $line.EndsWith('\', [System.StringComparison]::Ordinal)))) { $reason = 'heredoc'; break }
                $start = $end + 1
            }
            if ($reason.Length -eq 0 -and -not $closed) { $reason = 'heredoc' }
            $heredoc = $null
            continue
        }
        if ($character -ceq "'") {
            $close = $source.IndexOf("'", $index + 1)
            if ($close -lt 0) { $reason = 'quote'; break }
            $span = $source.Substring($index, $close - $index)
            if ($span -cmatch '[\x00-\x08\x0B-\x1F\x7F]') { $reason = 'character'; break }
            if ($null -ne $heredoc -and $span.Contains("`n")) { $reason = 'heredoc'; break }
            $index = $close + 1; continue
        }
        if ($character -ceq '"') {
            $message = $script:UxWriteBoundaryStructureMessage.Match($source, $index)
            if ($message.Success -and $null -eq $heredoc -and ($message.Groups['body'].Value -split "`n") -cnotcontains $message.Groups['word'].Value -and $message.Value -cnotmatch '[\x00-\x08\x0B-\x1F\x7F]') {
                for ($position = $index + 1; $position -lt $index + $message.Length - 1; $position++) { $text[$position] = '$' }
                $index += $message.Length; continue
            }
            $position = $index + 1
            $closed = $false
            while ($reason.Length -eq 0 -and $position -lt $length) {
                $inner = $source[$position]
                $after = if ($position + 1 -lt $length) { $source[$position + 1] } else { [char] 0 }
                if ($inner -ceq '"') { $closed = $true; break }
                if ($inner -ceq '\') {
                    if ($position + 1 -ge $length) { break }
                    if ($after -ceq "`n") { $reason = 'continuation' } elseif ($after -ceq '"') { $reason = 'backslash' }
                    $position += 2; continue
                }
                if ($inner -ceq '`') { $reason = 'backtick' }
                elseif ($inner -ceq "`n" -and $null -ne $heredoc) { $reason = 'heredoc' }
                elseif (([int] $inner -lt 0x20 -and $inner -cne "`t" -and $inner -cne "`n") -or [int] $inner -eq 0x7F) { $reason = 'character' }
                elseif ($inner -ceq '$') {
                    $wordDollar = $true
                    $form = $script:UxWriteBoundaryStructureQuotedDollar.Match($source, $position)
                    if ($form.Success) { $position += $form.Length; continue }
                    $reason = 'dollar'
                }
                $position++
            }
            if ($reason.Length -gt 0) { break }
            if (-not $closed) { $reason = 'quote'; break }
            $index = $position + 1; continue
        }
        if ($character -ceq '$') {
            if ($next -ceq '(') {
                if ($index + 2 -lt $length -and $source[$index + 2] -ceq '(') { $reason = 'dollar'; break }
                # A substitution stands for a word of the enclosing command; its body is a command of its own.
                if ($expectOperand) { $expectOperand = $false }
                elseif (-not $commandSeen -and $source.Substring($wordStart, $index - $wordStart) -cnotmatch '^[A-Za-z_][A-Za-z0-9_]*\+?=') {
                    if ($wordDollar) { $reason = 'dollar'; break }
                    $commandSeen = $true
                }
                $wordStart = -1
                $saved.Push($commandSeen); $commandSeen = $false
                $index += 2; continue
            }
            if ($next -ceq "'" -or $next -ceq '"') { $reason = 'quote'; break }
            $form = $script:UxWriteBoundaryStructureLiveDollar.Match($source, $index)
            if (-not $form.Success) { $reason = 'dollar'; break }
            $wordDollar = $true
            $index += $form.Length; continue
        }
        if ($character -ceq '\') {
            if ($next -ceq "`n") { $reason = 'continuation'; break }
            $follow = if ($index + 2 -lt $length) { $source[$index + 2] } else { [char] 0 }
            $plain = ($next -ceq ' ' -or $next -ceq "`t") -and [int] $follow -ge 0x21 -and [int] $follow -le 0x7E -and -not $special.Contains($follow) -and -not [char]::IsAsciiDigit($follow)
            if (-not $plain) { $reason = 'backslash'; break }
            $index += 2; continue
        }
        if ($character -ceq '#') {
            # A blank before a # is never the second character of a plain backslash pair, because a word character follows such a pair.
            $comment = $index -eq 0 -or " `t`n".Contains($source[$index - 1])
            if (-not $comment) { $reason = 'hash'; break }
            $end = $source.IndexOf("`n", $index)
            if ($end -lt 0) { $end = $length }
            if ($source.Substring($index, $end - $index) -cmatch '[\x00-\x08\x0B-\x1F\x7F]') { $reason = 'character'; break }
            $index = $end; continue
        }
        if ($character -ceq '(') {
            $opens = ($index -eq 0 -or " `t`n;&|".Contains($source[$index - 1])) -and $next -cne '('
            if (-not $opens) { $reason = 'parenthesis'; break }
            $saved.Push($false); $commandSeen = $false; $expectOperand = $false
            $index++; continue
        }
        if ($character -ceq ')') {
            if ($saved.Count -eq 0) { $reason = 'parenthesis'; break }
            $commandSeen = $saved.Pop(); $expectOperand = $false
            $index++; continue
        }
        if ($character -ceq '{' -or $character -ceq '}') { $reason = 'brace'; break }
        if ($character -ceq '`') { $reason = 'backtick'; break }
        if (';&|<>'.Contains($character)) {
            $end = $index
            while ($end -lt $length -and ';&|<>'.Contains($source[$end])) { $end++ }
            $run = $source.Substring($index, $end - $index)
            if (@(';', '&', '&&', '|', '||') -ccontains $run) { $commandSeen = $false; $expectOperand = $false }
            elseif (@('>', '>>', '<', '<>', '<<<', '>&', '<&', '&>', '&>>') -ccontains $run) { $expectOperand = $true }
            elseif ($run -ceq '<<') {
                $header = [regex]::Match($source.Substring($end), '^(?<strip>-?)[ \t]*(?:''(?<word>[A-Za-z0-9_]+)''|(?<bare>[A-Za-z0-9_]+))(?=[ \t\n])')
                if (-not $header.Success -or $saved.Count -gt 0 -or $null -ne $heredoc) { $reason = 'heredoc'; break }
                $quoted = $header.Groups['word'].Success
                $heredoc = [pscustomobject]@{ Word = if ($quoted) { $header.Groups['word'].Value } else { $header.Groups['bare'].Value }; Strip = $header.Groups['strip'].Length -gt 0; Quoted = $quoted }
                $end += $header.Length
            } else { $reason = 'operator'; break }
            $index = $end; continue
        }
        # A control character, U+007F, or a live character from U+0080 upward.
        $reason = 'character'
    }
    if ($reason.Length -eq 0 -and $saved.Count -gt 0) { $reason = 'parenthesis' }
    if ($reason.Length -eq 0 -and $null -ne $heredoc) { $reason = 'heredoc' }

    if ($reason.Length -gt 0) {
        return [pscustomobject]@{ Resolved = $false; Shape = 'outside-plain-forms'; Reason = $reason; Text = $source; Blind = @(ConvertTo-UxWriteBoundaryCommandBlindText -CommandText $source) }
    }
    return [pscustomobject]@{ Resolved = $true; Shape = ''; Reason = ''; Text = $text.ToString(); Blind = @() }
}

function Test-UxWriteBoundaryCommandSpanOperand {
    <#
    .SYNOPSIS
        Decide whether a message-heredoc span stands in a counted position of one command (rule M).
    .DESCRIPTION
        The one place that holds the choice of the counted positions, which the help block of this
        file lists. Options, operands, the target directory of cp and mv, and the script and the
        in-place option of sed are read as Get-UxWriteBoundaryCommandTarget reads them.
    .PARAMETER Word
        The command word as its file name part, or empty when no command word was read.
    .PARAMETER Argument
        The tokens after the command word, or after the option that is not modelled.
    .PARAMETER Redirect
        The operands of the output redirections.
    .PARAMETER PrefixWord
        The prefix word with an option that is not modelled, or null.
    .PARAMETER ValueOption
        The modelled commands, each with its options that take the next token as their value.
    .OUTPUTS
        System.Boolean
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [AllowNull()] [AllowEmptyString()] [string] $Word,
        [AllowNull()] [AllowEmptyCollection()] [AllowEmptyString()] [string[]] $Argument = @(),
        [AllowNull()] [AllowEmptyCollection()] [AllowEmptyString()] [string[]] $Redirect = @(),
        [AllowNull()] [AllowEmptyString()] [string] $PrefixWord,
        [hashtable] $ValueOption = @{}
    )

    $span = '\${15}'
    # A comparison with an array on its left side returns the elements that match.
    if ($Word -cmatch $span -or @(@($Redirect) -cmatch $span).Count -gt 0) { return $true }
    if (@(@($Argument) -cmatch $span).Count -eq 0) { return $false }
    if (-not [string]::IsNullOrEmpty($PrefixWord)) { return $true }
    if (-not $ValueOption.ContainsKey($Word)) { return $false }

    # Name rule: a span in the option letters of a short cluster, or in the name of a long option.
    if (@('cp', 'mv', 'sed') -ccontains $Word) {
        $namePart = if ($Word -ceq 'sed') { '^-(?:-[^=]*|(?!-)[^efil]*)\${15}' } else { '^-(?:-[^=]*|(?!-)[^St]*)\${15}' }
        for ($index = 0; $index -lt $Argument.Length -and $Argument[$index] -cne '--'; $index++) {
            if ($Argument[$index] -cmatch $namePart) { return $true }
        }
    }
    # The first operand of sed is its script when no option holds one.
    $skip = 0
    if ($Word -ceq 'sed') {
        # Old-form rule: the tokens with each span as fifteen letters x name more options than the tokens as written.
        $oldForm = @($Argument -creplace '\${15,}', ('x' * 15))
        $inPlace = '^(?:-i|--i)|^-[A-Za-z]*i[A-Za-z]*$|^-[A-Za-dg-km-z]*i'
        $scriptOption = '^(?:-e|-f|--expression|--file)\z|^--(?:e|fi)[a-z-]*=|^-[A-Za-dghjkm-z]*[ef].+$'
        $inPlaceCount = @($Argument -cmatch $inPlace).Count
        if (@($oldForm -cmatch $inPlace).Count -gt $inPlaceCount) { return $true }
        if ($inPlaceCount -eq 0) { return $false }
        $scriptCount = @($Argument -cmatch $scriptOption).Count
        if (@($oldForm -cmatch $scriptOption).Count -gt $scriptCount) { return $true }
        if ($scriptCount -eq 0) { $skip = 1 }
    }
    if ($Word -ceq 'cp' -or $Word -ceq 'mv') {
        for ($index = 0; $index -lt $Argument.Length -and $Argument[$index] -cne '--'; $index++) {
            $folder = $null
            if ($Argument[$index] -cmatch '^-[A-RT-Za-su-z]*t(?<rest>.*)$') { $folder = $Matches['rest'] }
            elseif ($Argument[$index] -cmatch '^--(?<name>[a-z-]+)(?:=(?<rest>.*))?$' -and 'target-directory'.StartsWith($Matches['name'], [System.StringComparison]::Ordinal)) { $folder = [string] $Matches['rest'] }
            if ($null -eq $folder) { continue }
            if ($folder.Length -eq 0 -and $index + 1 -lt $Argument.Length) { $folder = $Argument[$index + 1] }
            if ($folder -cmatch $span) { return $true }
        }
    }
    $optionsEnded = $false
    for ($index = 0; $index -lt $Argument.Length; $index++) {
        $token = $Argument[$index]
        if (-not $optionsEnded -and $token -ceq '--') { $optionsEnded = $true; continue }
        if (-not $optionsEnded -and $token.Length -gt 1 -and $token.StartsWith('-', [System.StringComparison]::Ordinal)) {
            if ($ValueOption[$Word] -ccontains $token) { $index++ }
            continue
        }
        if ($skip -gt 0) { $skip--; continue }
        if ($token -cmatch $span) { return $true }
    }
    return $false
}
