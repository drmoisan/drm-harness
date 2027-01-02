<#
.SYNOPSIS
    Pure lexical helpers of the Bash write-target extraction of the UX write boundary (issue #1327).

.DESCRIPTION
    Functions-only file, dot-sourced by enforce-ux-write-boundary.ps1 on each runtime before
    ux-write-boundary-command.ps1, whose function Get-UxWriteBoundaryCommandTarget calls it. It
    imports nothing, dot-sources nothing, performs no I/O, and reads no environment variable. It
    calls ConvertTo-CommandLineToken of hook-command-scanner.ps1, which every caller loads before
    this file. The copies under .claude/hooks, .codex/hooks, and both bundles are byte-identical.

    Operator scan (ConvertTo-UxWriteBoundaryCommandUnitToken): tokens arrive with quotes removed,
    so a quoted operand that is exactly > or >> is read as that operator. An operator of output
    redirection is located in the scan text of the segment record (TokenText and MaskedText), so
    an operator written with no space around it (echo a>b, cat >a<<WORD) is read as the spaced
    form is, and a > or < in a quoted span or after a backslash is not an operator. The <>
    operator is read as >. An input operator (<, <<, <<-, <<<) is written as the marker U+0001,
    and the caller removes it with its word: the word is no target and is no part of an operand.
    A record without scan text fails closed: a > inside one of its tokens is unresolvable. A
    backslash before a space or a tab keeps the two words one operand (rm a\ b names the file
    "a b"): the pair is written as the placeholder U+0002, which is a space after tokenization.

    Lexical pass (ConvertTo-UxWriteBoundaryCommandText), run on a command text before the shared
    scanner reads it. It returns a text of the same length and the substitution bodies that the
    scanner does not read as records:
      - A comment (a # at the start of the text or after whitespace, ;, &, |, (, or ), outside a
        quoted span and a parameter expansion) is written as spaces to the end of its line.
      - In a double-quoted span, $( opens a body that ends at its matching ), and a backtick opens
        a body that ends at the next backtick that no backslash precedes. The closer of $( is
        found by reading command text: quoted spans, backslash pairs, comments, parameter
        expansions, heredocs, nested ( and $(, and the pattern closers between case and esac.
      - In the body of a heredoc whose delimiter word holds no quote and no backslash, $( and a
        backtick open a body in the same way. A heredoc body with a quoted delimiter is skipped.
      - In the text of a backtick body a backslash before a backtick, $, or a backslash is
        removed. An unquoted backtick body is returned only when it holds an escaped backtick.
      - The interior of a returned body is written as spaces; line feeds, the opener, and the
        closer stay. Only the outermost body is returned, and the caller reads it as a command
        text of its own, which finds a nested body. A body of a double-quoted span in command
        text also carries Written and Blank, its text with the opener and the closer as written
        and as the scanner sees it, so that the caller can name an operand as it was written
        (Add-UxWriteBoundaryCommandOperandText).
      - A body without its closer is returned as not terminated, and the caller reads it fail
        closed: each target inside it is unresolvable.
      - The & of >& before $( or a backtick is written as a space, so the redirection has no
        literal operand and is unresolvable.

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
    Compatible with PowerShell 7+.
#>

function ConvertTo-UxWriteBoundaryCommandUnitToken {
    <#
    .SYNOPSIS
        Return the tokens of one segment record with each live redirection operator set apart.
    .PARAMETER Record
        One segment record of Read-CommandLineSegment.
    .OUTPUTS
        PSCustomObject with Token (a list of strings) and FailClosed (the record has no scan text
        and one of its tokens holds a > whose quote state is unknown).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [object] $Record)

    $token = [System.Collections.Generic.List[string]]::new()
    $failClosed = $false
    $scan = $Record.PSObject.Properties['TokenText']
    $mask = $Record.PSObject.Properties['MaskedText']
    if ($null -ne $scan -and $null -ne $mask -and $scan.Value -is [string] -and $mask.Value -is [string] -and $scan.Value.Length -eq $mask.Value.Length) {
        # A live operator is the longest of <<<, <<-, <<, <>, >>, <, and > in the masked text outside a
        # backslash pair. It is set apart by spaces, so an attached operator is tokenized as the spaced
        # form is. An input operator is written as the marker U+0001, and <> is written as >.
        $text = [string] $scan.Value
        $masked = [string] $mask.Value
        $spaced = [System.Text.StringBuilder]::new()
        for ($position = 0; $position -lt $masked.Length; $position++) {
            if ($masked[$position] -ceq '\' -and $position + 1 -lt $masked.Length) {
                # A backslash pair is copied; a backslash before a line feed is a line continuation and is dropped,
                # and a backslash before a space or a tab is the placeholder U+0002, so the word is not split there.
                if ($masked[$position + 1] -ceq ' ' -or $masked[$position + 1] -ceq "`t") { [void] $spaced.Append([char] 2) }
                elseif ($masked[$position + 1] -cne "`n") { [void] $spaced.Append($text, $position, 2) }
                $position++; continue
            }
            if ($masked[$position] -cne '>' -and $masked[$position] -cne '<') { [void] $spaced.Append($text[$position]); continue }
            # Descriptor digits at the start of a word belong to the operator.
            $before = $position - 1
            while ($before -ge 0 -and '0123456789'.Contains($text[$before])) { $before-- }
            if ($before -ge 0 -and -not [char]::IsWhiteSpace($text[$before])) { [void] $spaced.Append(' ') }
            $operator = [string] $masked[$position]
            foreach ($candidate in '<<<', '<<-', '<<', '<>', '>>') {
                if ([string]::CompareOrdinal($masked, $position, $candidate, 0, $candidate.Length) -eq 0) { $operator = $candidate; break }
            }
            [void] $spaced.Append($(if ($operator -ceq '<>') { '>' } elseif ($operator[0] -ceq '<') { [string] [char] 1 } else { $operator }))
            $position += $operator.Length - 1
            if ($position + 1 -lt $masked.Length -and -not [char]::IsWhiteSpace($text[$position + 1])) { [void] $spaced.Append(' ') }
        }
        foreach ($item in @(ConvertTo-CommandLineToken -Segment $spaced.ToString())) { if (-not [string]::IsNullOrEmpty([string] $item)) { $token.Add(([string] $item).Replace([char] 2, ' ')) } }
    } else {
        # No scan text: the quote state of a > inside a token is unknown, so it fails closed.
        foreach ($item in @($Record.Tokens)) { if (-not [string]::IsNullOrEmpty([string] $item)) { $token.Add([string] $item) } }
        $failClosed = @($token | Where-Object { ($_ -creplace '^(?:[0-9]*|&)>{1,2}', '').Contains('>') }).Count -gt 0
    }
    return [pscustomobject]@{ Token = $token; FailClosed = $failClosed }
}

function Find-UxWriteBoundaryCommandBacktick {
    <#
    .SYNOPSIS
        Return the index of the next backtick that no backslash precedes, or -1.
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param([Parameter(Mandatory)] [AllowEmptyString()] [string] $Text, [Parameter(Mandatory)] [int] $Start, [Parameter(Mandatory)] [int] $End)

    for ($index = $Start; $index -lt $End; $index++) {
        if ($Text[$index] -ceq '\') { $index++; continue }
        if ($Text[$index] -ceq '`') { return $index }
    }
    return -1
}

function Add-UxWriteBoundaryCommandBody {
    <#
    .SYNOPSIS
        Add one body to the body list and write its interior as spaces, keeping line feeds.
    .PARAMETER Backtick
        The body stands between backticks, so a backslash before a backtick, $, or a backslash is removed.
    .PARAMETER Quoted
        The body stands in a double-quoted span of command text, so its blank form is part of one token.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $Source,
        [Parameter(Mandatory)] [System.Text.StringBuilder] $Text,
        [Parameter(Mandatory)] [AllowEmptyCollection()] [System.Collections.Generic.List[object]] $Body,
        [Parameter(Mandatory)] [int] $Start,
        [Parameter(Mandatory)] [int] $End,
        [Parameter(Mandatory)] [bool] $Terminated,
        [switch] $Backtick,
        [switch] $Quoted
    )

    $written = $Source.Substring($Start, [Math]::Max(0, $End - $Start))
    $content = if ($Backtick) { $written -creplace '\\([`$\\])', '$1' } else { $written }
    $opener = if ($Backtick) { '`' } else { '$(' }
    $closer = if (-not $Terminated) { '' } elseif ($Backtick) { '`' } else { ')' }
    $Body.Add([pscustomobject]@{ Text = $content; Terminated = $Terminated; Quoted = [bool] $Quoted; Written = $opener + $written + $closer; Blank = $opener + ($written -creplace '[^\n]', ' ') + $closer })
    for ($index = $Start; $index -lt $End; $index++) { if ($Source[$index] -cne "`n") { $Text[$index] = ' ' } }
}

function ConvertTo-UxWriteBoundaryCommandText {
    <#
    .SYNOPSIS
        Return a command text with its comments and quoted substitution bodies written as spaces, and those bodies.
    .PARAMETER CommandText
        The command text of one Bash call, or of one body.
    .OUTPUTS
        PSCustomObject with Text (the same length as the input) and Body (objects with Text and
        Terminated, in source order).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([AllowNull()] [AllowEmptyString()] [string] $CommandText)

    $source = [string] $CommandText
    $length = $source.Length
    $text = [System.Text.StringBuilder]::new($source)
    $body = [System.Collections.Generic.List[object]]::new()
    $heredoc = [System.Collections.Generic.List[object]]::new()
    # A frame is one open context: command (the text itself), body (command text inside $( )), quote (a
    # double-quoted span), expansion (${ }), or heredoc (one heredoc body). Limit is the index at which the
    # frame ends at the latest. Start is the first index of a body that is returned, or -1.
    $frame = [System.Collections.Generic.Stack[object]]::new()
    $frame.Push([pscustomobject]@{ Kind = 'command'; Limit = $length; Start = -1; Depth = 0; Case = $null; Expanded = $false; Quoted = $false })
    $open = 0
    $angle = -2
    $index = 0
    while ($index -lt $length) {
        $top = $frame.Peek()
        $kind = $top.Kind
        $limit = $top.Limit
        if ($index -ge $limit) {
            # The end of a heredoc body: the frames that it holds end with it, and a body among them has no closer.
            do {
                $closed = $frame.Pop()
                if ($closed.Kind -ceq 'body') { $open-- }
                if ($closed.Start -ge 0) { Add-UxWriteBoundaryCommandBody -Source $source -Text $text -Body $body -Start $closed.Start -End $limit -Terminated $false -Quoted:$closed.Quoted }
            } until ($closed.Kind -ceq 'heredoc')
            continue
        }
        if ($kind -ceq 'heredoc' -and -not $top.Expanded) { $index = $limit; continue }
        $character = $source[$index]
        $pair = if ($index + 1 -lt $limit) { $source.Substring($index, 2) } else { [string] $character }
        if ($character -ceq '\' -and $pair.Length -eq 2) { $index += 2; continue }
        $inCommand = $kind -ceq 'command' -or $kind -ceq 'body'
        if ($pair -ceq '${' -and $kind -cne 'heredoc') {
            $frame.Push([pscustomobject]@{ Kind = 'expansion'; Limit = $limit; Start = -1; Depth = 0; Case = $null; Expanded = $false; Quoted = $false })
            $index += 2; continue
        }
        if ($kind -ceq 'expansion') { if ($character -ceq '}') { [void] $frame.Pop() }; $index++; continue }
        if ($character -ceq '`' -and ($kind -cne 'command' -or $open -eq 0)) {
            $close = Find-UxWriteBoundaryCommandBacktick -Text $source -Start ($index + 1) -End $limit
            $end = if ($close -lt 0) { $limit } else { $close }
            # In command text the scanner reads the body; it is returned only for the text that an escaped backtick hides.
            $returned = $open -eq 0 -and ($kind -cne 'command' -or ($close -ge 0 -and $source.Substring($index, $end - $index).Contains('\`')))
            if ($returned) { Add-UxWriteBoundaryCommandBody -Source $source -Text $text -Body $body -Start ($index + 1) -End $end -Terminated ($close -ge 0) -Backtick -Quoted:($kind -ceq 'quote') }
            $index = if ($returned -or $kind -cne 'command') { $end + 1 } else { $index + 1 }
            continue
        }
        if ($pair -ceq '$(' -and $kind -cne 'command') {
            if ($kind -ceq 'body') { $top.Depth++ }
            else {
                $frame.Push([pscustomobject]@{ Kind = 'body'; Limit = $limit; Start = $(if ($open -eq 0) { $index + 2 } else { -1 }); Depth = 1; Case = [System.Collections.Generic.Stack[int]]::new(); Expanded = $false; Quoted = $kind -ceq 'quote' })
                $open++
            }
            $index += 2; continue
        }
        if ($character -ceq '"' -and $kind -cne 'heredoc') {
            if ($kind -ceq 'quote') { [void] $frame.Pop() }
            else { $frame.Push([pscustomobject]@{ Kind = 'quote'; Limit = $limit; Start = -1; Depth = 0; Case = $null; Expanded = $false; Quoted = $false }) }
            $index++; continue
        }
        if (-not $inCommand) { $index++; continue }

        # Command text, outside a quoted span and a parameter expansion.
        if ($character -ceq "'") {
            $close = $source.IndexOf("'", $index + 1)
            $index = if ($close -lt 0 -or $close -ge $limit) { $limit } else { $close + 1 }
            continue
        }
        if ($character -ceq '#' -and ($index -eq 0 -or [char]::IsWhiteSpace($source[$index - 1]) -or ';&|()'.Contains($source[$index - 1]))) {
            $end = $source.IndexOf("`n", $index)
            if ($end -lt 0 -or $end -gt $limit) { $end = $limit }
            if ($open -eq 0) { for ($position = $index; $position -lt $end; $position++) { $text[$position] = ' ' } }
            $index = $end; continue
        }
        if ($pair -ceq '<<') {
            if ($index + 2 -lt $limit -and $source[$index + 2] -ceq '<') { $index += 3; continue }
            $header = Read-CommandLineHeredocHeader -Text $source -StartIndex $index
            $word = $source.Substring($index, $header.NextIndex - $index)
            if ($header.IsLiteral) { $heredoc.Add([pscustomobject]@{ Delimiter = $header.Delimiter; StripTabs = $header.StripTabs; Expanded = $word.IndexOfAny([char[]] @("'", '"', '\')) -lt 0 }) }
            $index = $header.NextIndex; continue
        }
        if ($character -ceq "`n" -and $heredoc.Count -gt 0) {
            # The heredoc bodies start on the next line, in header order, and end where the scanner ends them.
            $start = $index + 1
            $range = [System.Collections.Generic.List[object]]::new()
            foreach ($item in $heredoc) {
                $read = Read-CommandLineHeredocBody -Text $source -StartIndex $start -Delimiter $item.Delimiter -StripTabs $item.StripTabs
                $stop = [Math]::Min($read.NextIndex, $limit)
                $range.Add([pscustomobject]@{ Kind = 'heredoc'; Limit = $stop; Start = -1; Depth = 0; Case = $null; Expanded = $item.Expanded -and $kind -ceq 'command'; Quoted = $false })
                $start = $stop
            }
            $heredoc.Clear()
            $index++
            for ($position = $range.Count - 1; $position -ge 0; $position--) { $frame.Push($range[$position]) }
            continue
        }
        if ($kind -ceq 'command') {
            if ($character -ceq '>') { $angle = $index }
            elseif ($character -ceq '&' -and $angle -eq $index - 1) {
                # The & of >& before a substitution is written as a space.
                $after = $index + 1
                while ($after -lt $length -and ($source[$after] -ceq ' ' -or $source[$after] -ceq "`t")) { $after++ }
                if ($after -lt $length -and ($source[$after] -ceq '`' -or [string]::CompareOrdinal($source, $after, '$(', 0, 2) -eq 0)) { $text[$index] = ' ' }
            }
            $index++; continue
        }

        # Command text inside $( ): the depth, and the pattern closers between case and esac.
        if ($character -ceq '(') { $top.Depth++ }
        elseif ($character -ceq ')') {
            if ($top.Case.Count -eq 0 -or $top.Case.Peek() -ne $top.Depth) { $top.Depth-- }
            if ($top.Depth -eq 0) {
                [void] $frame.Pop(); $open--
                if ($top.Start -ge 0) { Add-UxWriteBoundaryCommandBody -Source $source -Text $text -Body $body -Start $top.Start -End $index -Terminated $true -Quoted:$top.Quoted }
            }
        } elseif (($character -ceq 'c' -or $character -ceq 'e') -and $index + 4 -le $limit -and ([char]::IsWhiteSpace($source[$index - 1]) -or ';&|('.Contains($source[$index - 1])) -and ($index + 4 -eq $limit -or [char]::IsWhiteSpace($source[$index + 4]) -or ';)'.Contains($source[$index + 4]))) {
            $name = $source.Substring($index, 4)
            if ($name -ceq 'case') { $top.Case.Push($top.Depth) } elseif ($name -ceq 'esac' -and $top.Case.Count -gt 0) { [void] $top.Case.Pop() }
        }
        $index++
    }
    # A body that is still open has no closer.
    while ($frame.Count -gt 0) {
        $closed = $frame.Pop()
        if ($closed.Start -ge 0) { Add-UxWriteBoundaryCommandBody -Source $source -Text $text -Body $body -Start $closed.Start -End $closed.Limit -Terminated $false -Quoted:$closed.Quoted }
    }
    return [pscustomobject]@{ Text = $text.ToString(); Body = $body.ToArray() }
}

function Add-UxWriteBoundaryCommandOperandText {
    <#
    .SYNOPSIS
        Record, for each token that holds the blank form of a quoted body, the token as it was written.
    .DESCRIPTION
        The tokens of a command text come in source order, and so do the quoted bodies in the
        queue; a double-quoted span is part of one token. A token text that stands for two
        different written texts is recorded as itself, so that no operand is named wrongly.
    .PARAMETER Map
        The record: token text to written text, compared by ordinal.
    .PARAMETER Token
        The tokens of one segment record.
    .PARAMETER Body
        The quoted bodies of the lexical pass that no earlier token held.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [System.Collections.Generic.Dictionary[string, string]] $Map,
        [Parameter(Mandatory)] [AllowEmptyCollection()] [System.Collections.Generic.List[string]] $Token,
        [Parameter(Mandatory)] [AllowEmptyCollection()] [System.Collections.Generic.Queue[object]] $Body
    )

    foreach ($item in $Token) {
        $written = $item
        $cursor = 0
        while ($Body.Count -gt 0) {
            $next = $Body.Peek()
            $at = $written.IndexOf([string] $next.Blank, $cursor, [System.StringComparison]::Ordinal)
            if ($at -lt 0) { break }
            $written = $written.Remove($at, $next.Blank.Length).Insert($at, [string] $next.Written)
            $cursor = $at + $next.Written.Length
            [void] $Body.Dequeue()
        }
        if ($written -cne $item) { $Map[$item] = if ($Map.ContainsKey($item) -and $Map[$item] -cne $written) { $item } else { $written } }
    }
}

function Get-UxWriteBoundaryCommandHiddenText {
    <#
    .SYNOPSIS
        Return the text that the scanner hid as a heredoc body in a record that is not balanced, or an empty string.
    .DESCRIPTION
        The scanner reads << inside arithmetic as a heredoc header, so the lines after $((1<<2)) are
        hidden as a body without a delimiter line. The characters that TokenText replaced are
        returned in their positions, with spaces elsewhere, and the caller reads them fail closed.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [object] $Record)

    $raw = [string] $Record.RawText
    $scan = $Record.PSObject.Properties['TokenText']
    if (-not [bool] $Record.Unbalanced -or $null -eq $scan -or $scan.Value -isnot [string] -or $scan.Value.Length -ne $raw.Length -or $scan.Value -ceq $raw) { return '' }
    $hidden = [System.Text.StringBuilder]::new($raw.Length)
    for ($index = 0; $index -lt $raw.Length; $index++) {
        [void] $hidden.Append($(if ($raw[$index] -cne $scan.Value[$index] -or $raw[$index] -ceq "`n") { $raw[$index] } else { ' ' }))
    }
    return $hidden.ToString()
}
