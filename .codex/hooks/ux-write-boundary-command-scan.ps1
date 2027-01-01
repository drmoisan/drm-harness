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
    A record without scan text fails closed: a > inside one of its tokens is unresolvable.

    Uncovered classes (listed apart from the covered tools):
      - Bash targets not visible in command text: variables, substitutions, and shell-expanded
        globs outside modelled commands. On a modelled write command such an operand is denied
        while a run is active.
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
                # A backslash pair is copied; a backslash before a line feed is a line continuation and is dropped.
                if ($masked[$position + 1] -cne "`n") { [void] $spaced.Append($text, $position, 2) }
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
        foreach ($item in @(ConvertTo-CommandLineToken -Segment $spaced.ToString())) { if (-not [string]::IsNullOrEmpty([string] $item)) { $token.Add([string] $item) } }
    } else {
        # No scan text: the quote state of a > inside a token is unknown, so it fails closed.
        foreach ($item in @($Record.Tokens)) { if (-not [string]::IsNullOrEmpty([string] $item)) { $token.Add([string] $item) } }
        $failClosed = @($token | Where-Object { ($_ -creplace '^(?:[0-9]*|&)>{1,2}', '').Contains('>') }).Count -gt 0
    }
    return [pscustomobject]@{ Token = $token; FailClosed = $failClosed }
}
