<#
.SYNOPSIS
    Shell reading of a command text, shared by the Claude and Codex PreToolUse dispatchers (issue #1382).
.DESCRIPTION
    The reader of the gates (ConvertTo-CommandLineNormalizedText in hook-command-payload.ps1) replaces
    every backslash before LF or CRLF by one blank, also where a shell ends the line. The shell reading
    of a text places one blank between the backslash run and the line break at each such place, so the
    unchanged reader no longer joins the lines there. "Break" below names this blank; "join" means that
    the text stays as it is.

    The shell reading never replaces the text. A caller evaluates the text first and the shell reading
    second, and denies when either is denied, because some denials exist only through the wrong join.

    Rules:
      1. A text without a backslash directly before LF or CRLF is returned unchanged.
      2. A run before CRLF always breaks.
      3. Outside quotes, an even run breaks and an odd run joins.
      4. A comment that ends in a run always breaks, and its quote, substitution, grouping, and
         separator characters become blanks. Quotes in a comment do not open a span.
      5. In double quotes, an odd run joins and an even run breaks.
      6. Exception to 5: in a segment led by a POSIX shell or eval, a run that the outer shell halves
         to an odd rest joins, when the span so far holds no '#', backtick, or '$('.
      7. The content of a single-quoted span is rewritten by these rules, to a nesting depth of 4.
      8. Exception to 7: in a single-quoted payload of pwsh or powershell, every run breaks.
      9. A heredoc body is rewritten by these rules, to a nesting depth of 4. Its terminator line stays
         as it is, and '<<<' is not a heredoc.
     10. With a quoted heredoc delimiter, a run at the end of the last body line always breaks.
     11. Outside single quotes and comments, an odd run before another character escapes it.

    Known limits, equal to the limits of the reader: comments inside a double-quoted substitution,
    ANSI-C quotes, concatenated quoted parts, and encoded payloads.

    Pure string logic only: no disk, process, network, clock, or environment access. The file is
    byte-identical in both hook trees.
#>

$script:HookShellReadingMaxDepth = 4
# Only this much of a segment is read to find the command that leads it.
$script:HookShellReadingHeadLength = 512
$script:HookShellReadingTrigger = [regex]::new('\\\r?\n')
$script:HookShellReadingToken = [regex]::new('(?<run>\\+)(?<cr>\r?)(?<lf>\n)?|[''"#<\n;&|()]')
$script:HookShellReadingHeredocHeader = [regex]::new('\G<<(?<tab>-?)[ \t]*(?<word>(?:''[^'']*''|"[^"]*"|\\.|[^\s;&|()<>''"\\])+)')
$script:HookShellReadingPowerShellHead = [regex]::new('(?:^|[\s/\\])(?:pwsh|powershell)(?:\.exe)?[''"]?\s', 'IgnoreCase, CultureInvariant')
$script:HookShellReadingPosixHead = [regex]::new('(?:^|[\s/\\])(?:sh|bash|zsh|dash|ksh|eval)(?:\.exe)?[''"]?\s', 'IgnoreCase, CultureInvariant')

function Get-HookShellReadingSegmentHead {
    <#
    .SYNOPSIS
        Return the start of the current segment, up to the opening quote, limited in length.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][string] $CommandText,
        [Parameter(Mandatory)][int] $SegmentStart,
        [Parameter(Mandatory)][int] $QuoteIndex
    )

    return $CommandText.Substring($SegmentStart, [Math]::Min($script:HookShellReadingHeadLength, $QuoteIndex - $SegmentStart))
}

function Get-HookShellReadingCommentSpan {
    <#
    .SYNOPSIS
        Return the rewritten comment that starts at an index, and the index of its line break (rule 4).
    .OUTPUTS
        PSCustomObject with Text and Index.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][string] $CommandText,
        [Parameter(Mandatory)][int] $Start
    )

    $end = $CommandText.IndexOf("`n", $Start)
    if ($end -lt 0) { return [pscustomobject]@{ Text = $CommandText.Substring($Start); Index = $CommandText.Length } }
    $comment = $CommandText.Substring($Start, $end - $Start)
    $tail = [regex]::Match($comment, '\\(?<cr>\r?)\z')
    # Only a comment that the join of the reader would extend is rewritten.
    if ($tail.Success) {
        $comment = [regex]::Replace($comment, '[''"`$(){}<>;&|]', ' ').Insert($tail.Groups['cr'].Index, ' ')
    }
    return [pscustomobject]@{ Text = $comment; Index = $end }
}

function Get-HookShellReadingSingleQuoteSpan {
    <#
    .SYNOPSIS
        Return the rewritten single-quoted span and the index after it (rules 7 and 8).
    .PARAMETER Start
        The index after the opening quote.
    .PARAMETER Head
        The text of the segment before the opening quote.
    .OUTPUTS
        PSCustomObject with Text, which includes both quotes, and Index.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][string] $CommandText,
        [Parameter(Mandatory)][int] $Start,
        [Parameter(Mandatory)][AllowEmptyString()][string] $Head,
        [Parameter(Mandatory)][int] $Depth
    )

    $close = $CommandText.IndexOf("'", $Start)
    $isOpen = $close -lt 0
    if ($isOpen) { $close = $CommandText.Length }
    $span = $CommandText.Substring($Start, $close - $Start)
    if ($script:HookShellReadingPowerShellHead.IsMatch($Head)) {
        # PowerShell has no backslash continuation.
        $span = [regex]::Replace($span, '\\(?=\r?\n)', '\ ')
    } elseif ($Depth -lt $script:HookShellReadingMaxDepth) {
        $span = ConvertTo-HookCommandShellReadingText -CommandText $span -Depth ($Depth + 1)
    }
    if ($isOpen) { return [pscustomobject]@{ Text = "'" + $span; Index = $close } }
    return [pscustomobject]@{ Text = "'" + $span + "'"; Index = $close + 1 }
}

function Test-HookShellReadingInnerShellJoin {
    <#
    .SYNOPSIS
        Report whether an inner shell joins the lines after an even run in double quotes (rule 6).
    .DESCRIPTION
        The outer shell halves the run, so a run with the remainder 2 on division by 4 leaves an odd
        run for the inner shell.
    .PARAMETER DoubleStart
        The index after the opening double quote.
    .PARAMETER RunIndex
        The index of the first backslash of the run.
    .OUTPUTS
        System.Boolean
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)][string] $CommandText,
        [Parameter(Mandatory)][int] $SegmentStart,
        [Parameter(Mandatory)][int] $DoubleStart,
        [Parameter(Mandatory)][int] $RunIndex,
        [Parameter(Mandatory)][int] $RunLength
    )

    if ($RunLength % 4 -ne 2) { return $false }
    $head = Get-HookShellReadingSegmentHead -CommandText $CommandText -SegmentStart $SegmentStart -QuoteIndex $DoubleStart
    if (-not $script:HookShellReadingPosixHead.IsMatch($head)) { return $false }
    $span = $CommandText.Substring($DoubleStart, $RunIndex - $DoubleStart)
    return -not ($span.Contains('#') -or $span.Contains('`') -or $span.Contains('$('))
}

function Get-HookShellReadingHeredocSpan {
    <#
    .SYNOPSIS
        Return the rewritten body and terminator line of one heredoc, and the index after them (rules 9 and 10).
    .PARAMETER Start
        The index of the first body character.
    .PARAMETER Delimiter
        The delimiter word without its quotes.
    .PARAMETER IsQuoted
        Whether the delimiter word carries a quote or a backslash.
    .PARAMETER StripTab
        Whether the operator is '<<-', which ignores leading tabs of the terminator line.
    .OUTPUTS
        PSCustomObject with Text and Index.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][string] $CommandText,
        [Parameter(Mandatory)][int] $Start,
        [Parameter(Mandatory)][AllowEmptyString()][string] $Delimiter,
        [Parameter(Mandatory)][bool] $IsQuoted,
        [Parameter(Mandatory)][bool] $StripTab,
        [Parameter(Mandatory)][int] $Depth
    )

    $index = $Start
    $next = $CommandText.Length
    $hasTerminator = $false
    while ($index -lt $CommandText.Length) {
        $lineEnd = $CommandText.IndexOf("`n", $index)
        $next = if ($lineEnd -lt 0) { $CommandText.Length } else { $lineEnd + 1 }
        $line = $CommandText.Substring($index, $next - $index).TrimEnd("`r", "`n")
        if ($StripTab) { $line = $line.TrimStart("`t") }
        if ($line -ceq $Delimiter) { $hasTerminator = $true; break }
        $index = $next
    }
    $body = $CommandText.Substring($Start, $index - $Start)
    if ($Depth -lt $script:HookShellReadingMaxDepth) {
        $body = ConvertTo-HookCommandShellReadingText -CommandText $body -Depth ($Depth + 1)
    }
    if (-not $hasTerminator) { return [pscustomobject]@{ Text = $body; Index = $index } }
    if ($IsQuoted) { $body = [regex]::Replace($body, '\\(\r?\n)\z', '\ $1') }
    return [pscustomobject]@{ Text = $body + $CommandText.Substring($index, $next - $index); Index = $next }
}

function ConvertTo-HookCommandShellReadingText {
    <#
    .SYNOPSIS
        Return the shell reading of a command text.
    .DESCRIPTION
        One pass over the tokens that change the state: a backslash run, a quote, a comment sign, a
        heredoc operator, a line break, and a separator. The file help states the rules.
    .PARAMETER CommandText
        The command text.
    .PARAMETER Depth
        The nesting depth of the text; 0 for the command of a tool call.
    .OUTPUTS
        System.String
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string] $CommandText,
        [ValidateRange(0, 8)][int] $Depth = 0
    )

    if ([string]::IsNullOrEmpty($CommandText) -or -not $script:HookShellReadingTrigger.IsMatch($CommandText)) {
        return [string]$CommandText
    }

    $text = $CommandText
    $out = [System.Text.StringBuilder]::new($text.Length + 16)
    $pending = [System.Collections.Generic.List[object]]::new()
    $index = 0
    $segmentStart = 0
    $inDouble = $false
    $doubleStart = 0
    while ($index -lt $text.Length) {
        $match = $script:HookShellReadingToken.Match($text, $index)
        if (-not $match.Success) {
            [void]$out.Append($text, $index, $text.Length - $index)
            break
        }
        [void]$out.Append($text, $index, $match.Index - $index)
        $index = $match.Index + $match.Length
        $endsLine = $match.Value -ceq "`n"

        if ($match.Groups['run'].Success) {
            $run = $match.Groups['run'].Length
            [void]$out.Append($match.Groups['run'].Value)
            if (-not $match.Groups['lf'].Success) {
                # An odd run escapes the next character (rule 11).
                $index = $match.Index + $run
                if ($run % 2 -eq 1 -and $index -lt $text.Length) { [void]$out.Append($text[$index]); $index++ }
                continue
            }
            $hasReturn = $match.Groups['cr'].Length -gt 0
            $isBreak = $hasReturn -or $run % 2 -eq 0
            if ($isBreak -and $inDouble -and -not $hasReturn) {
                $isBreak = -not (Test-HookShellReadingInnerShellJoin -CommandText $text -SegmentStart $segmentStart -DoubleStart $doubleStart -RunIndex $match.Index -RunLength $run)
            }
            if ($isBreak) { [void]$out.Append(' ') }
            [void]$out.Append($match.Groups['cr'].Value).Append("`n")
            if (-not $isBreak -or $inDouble) { continue }
            $endsLine = $true
        } elseif ($inDouble) {
            [void]$out.Append($match.Value)
            if ($match.Value -ceq '"') { $inDouble = $false }
            continue
        } elseif ($match.Value -ceq '"') {
            [void]$out.Append('"')
            $inDouble = $true
            $doubleStart = $index
            continue
        } elseif ($match.Value -ceq "'") {
            $head = Get-HookShellReadingSegmentHead -CommandText $text -SegmentStart $segmentStart -QuoteIndex $match.Index
            $span = Get-HookShellReadingSingleQuoteSpan -CommandText $text -Start $index -Head $head -Depth $Depth
            [void]$out.Append($span.Text)
            $index = $span.Index
            continue
        } elseif ($match.Value -ceq '#') {
            if ($match.Index -gt 0 -and " `t`r`n;&|()".IndexOf($text[$match.Index - 1]) -lt 0) { [void]$out.Append('#'); continue }
            $span = Get-HookShellReadingCommentSpan -CommandText $text -Start $match.Index
            [void]$out.Append($span.Text)
            $index = $span.Index
            continue
        } elseif ($match.Value -ceq '<') {
            $header = $script:HookShellReadingHeredocHeader.Match($text, $match.Index)
            if ($index + 1 -lt $text.Length -and $text[$index] -ceq '<' -and $text[$index + 1] -ceq '<') {
                [void]$out.Append('<<<')
                $index += 2
            } elseif ($header.Success) {
                $word = $header.Groups['word'].Value
                $pending.Add(@{ IsQuoted = $word -match '[''"\\]'; StripTab = $header.Groups['tab'].Length -gt 0; Delimiter = [regex]::Replace($word, '[''"]|\\(.)', '$1') })
                [void]$out.Append($header.Value)
                $index = $header.Index + $header.Length
            } else {
                [void]$out.Append('<')
            }
            continue
        } else {
            [void]$out.Append($match.Value)
        }

        # A separator or a line that ends starts a new segment; the bodies of pending heredocs follow the line.
        if ($endsLine) {
            foreach ($document in $pending) {
                $span = Get-HookShellReadingHeredocSpan -CommandText $text -Start $index -Depth $Depth @document
                [void]$out.Append($span.Text)
                $index = $span.Index
            }
            $pending.Clear()
        }
        $segmentStart = $index
    }
    return $out.ToString()
}

function ConvertTo-HookCommandShellReadingPayload {
    <#
    .SYNOPSIS
        Return the PreToolUse payload of the shell reading, or an empty string when none applies.
    .DESCRIPTION
        The command is read with ConvertFrom-Json, as the gates read it. No second reading applies to
        another tool, to an unreadable payload, to a command that is not a string, to a command without
        a backslash directly before a line break, or when the shell reading equals the command. Only
        otherwise is the payload parsed a second time, its tool_input.command replaced, and the result
        read back with the parser of the gates. Every failure throws, so the caller can fail closed.
    .PARAMETER PayloadText
        The raw payload text.
    .PARAMETER ToolNames
        The tool names whose command is a shell command, compared with case.
    .OUTPUTS
        System.String
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string] $PayloadText,
        [Parameter(Mandatory)][string[]] $ToolNames
    )

    if ([string]::IsNullOrWhiteSpace($PayloadText)) { return '' }
    $text = $PayloadText.TrimStart([char]0xFEFF)
    try { $payload = $text | ConvertFrom-Json -ErrorAction Stop } catch { return '' }
    if ($payload -isnot [System.Management.Automation.PSCustomObject]) { return '' }
    $nameProperty = $payload.PSObject.Properties['tool_name']
    $inputProperty = $payload.PSObject.Properties['tool_input']
    if ($null -eq $nameProperty -or $ToolNames -cnotcontains [string]$nameProperty.Value) { return '' }
    if ($null -eq $inputProperty -or $inputProperty.Value -isnot [System.Management.Automation.PSCustomObject]) { return '' }
    $commandProperty = $inputProperty.Value.PSObject.Properties['command']
    if ($null -eq $commandProperty) { return '' }
    $command = $commandProperty.Value
    if ($command -isnot [string] -or -not $script:HookShellReadingTrigger.IsMatch($command)) { return '' }
    $reading = ConvertTo-HookCommandShellReadingText -CommandText $command
    if ($reading -ceq $command) { return '' }

    $options = [System.Text.Json.JsonDocumentOptions]@{ MaxDepth = 1024 }
    $node = [System.Text.Json.Nodes.JsonNode]::Parse($text, $null, $options)
    $node['tool_input']['command'] = [System.Text.Json.Nodes.JsonValue]::Create($reading)
    $second = $node.ToJsonString()
    $readBack = ($second | ConvertFrom-Json -ErrorAction Stop).tool_input.command
    if ($readBack -isnot [string] -or -not [string]::Equals($readBack, $reading, [System.StringComparison]::Ordinal)) {
        throw 'the rebuilt payload does not give the shell reading when it is read back'
    }
    return $second
}
