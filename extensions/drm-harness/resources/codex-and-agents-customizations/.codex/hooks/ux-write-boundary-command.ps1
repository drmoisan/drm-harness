<#
.SYNOPSIS
    Pure Bash write-target extraction of the UX write boundary (issue #1327).

.DESCRIPTION
    Functions-only file, dot-sourced by enforce-ux-write-boundary.ps1 on each runtime. It imports
    nothing, performs no I/O, and reads no environment variable. The entry file passes the command
    text, the envelope cwd, and the user profile path, and the function reads the text with the
    word lists and word helpers of ux-write-boundary-command-words.ps1, the structure reader of
    ux-write-boundary-command-structure.ps1, the lexical pass of ux-write-boundary-command-scan.ps1,
    and the shared scanner (Read-CommandLineSegment of hook-command-scanner.ps1). The copies in
    both hook trees and both bundles are byte-identical.

    Covered forms (modelled write commands with literal operands): output redirection (> and >>),
    cp (destination), mv (source and destination), tee, sed -i, touch, mkdir, and rm. A relative
    literal operand resolves against the envelope cwd and an absolute one is kept. A leading ~/
    expands through the profile path. An operand with a variable, a substitution, or a glob, and a
    relative operand after a cd in the same command, are unresolvable. Each target of mkdir, rm, cp,
    and mv carries the directory-candidate mark, because such a command can act on a folder.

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
    Compatible with PowerShell 7+. The tokens of each segment record come from
    ConvertTo-UxWriteBoundaryCommandUnitToken of ux-write-boundary-command-scan.ps1, which sets each
    live redirection operator apart and whose help block states the operator scan; every caller
    loads that file and hook-command-scanner.ps1 before this file. The scanner ends a record at &,
    so the records of >&word, N>&M, <&N, &>, and &>> are joined again: >& with a descriptor number
    or - names no file, >& with another word writes that file, and &> and &>> are read both ways
    (the words after the operand are also read as a command of their own). The >| form stays
    unresolvable.

    Text entry: with -CommandText the function calls Read-UxWriteBoundaryCommandStructure of the
    structure file, whose help block lists the plain forms and states rule Q. A text of plain forms
    is read exactly: the lexical pass (ConvertTo-UxWriteBoundaryCommandText) writes its comments as
    spaces and Read-CommandLineSegment reads the result. Every other text, and a plain text on which
    the readings disagree (the pass returns a body, a record is not balanced, a command word holds a
    $, or rule M counts a message-heredoc span), is unresolvable: its records come from the three
    blind texts of rule Q, each read through -Segment with -FailClosed. When a $ in a command word
    or a counted span is the reason, the targets of the exact read stand beside the records, so a
    literal operand is judged by the state of its own worktree; each span is read there as fifteen
    letters x. For every other reason there is no target. Word holds the words of the blind texts,
    the value of each attached -t or --name= option among them, also when a span holds that name,
    and, with an exact read, its operands. A store path that is only read in one of these places is
    refused as well. One record is added when rule M counts a span of a command whose word was read
    and the blind texts give none (Get-UxWriteBoundaryCommandHiddenResult). Under -FailClosed every unit is opaque, every
    record is a substitution, and rule Q (a) to (c) apply. With -Segment alone no structure is read.

    The command word is read after the redirections of the segment are removed, so a redirection
    before the command word (>out rm a, env >out rm a) does not hide it. Before the command word,
    assignments (NAME=, NAME+=, NAME[i]=), the reserved words if, then, else, elif, while, until,
    do, !, and coproc, and the prefix words are consumed in any order. A backslash in the command
    word (\rm) is removed, and a backslash before a line feed is a line continuation. The first
    words of for, case, and select are not consumed, because the words after them are not commands.

    The target directory of cp and mv is read from -t and --target-directory in the separate,
    attached (-tdir), clustered (-rt dir), inline (--target-directory=dir), and abbreviated
    (--target=dir) spellings. The sed script options and the in-place option are read in their
    attached (-es/a/b/), inline (--expression=s/a/b/), and abbreviated (--in) spellings.
#>

function Get-UxWriteBoundaryCommandBlindTarget {
    <#
    .SYNOPSIS
        Return the records of the quote-blind read of rule Q and its words; ExactText adds the targets of the exact read and its operands to the words, and SpanWord a record when the blind read gives none.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([AllowNull()] [AllowEmptyString()] [string] $CommandText, [AllowNull()] [AllowEmptyString()] [string] $Cwd, [AllowNull()] [AllowEmptyString()] [string] $ProfilePath, [AllowNull()] [AllowEmptyString()] [string] $ExactText, [switch] $SpanWord)

    $unresolvable = [System.Collections.Generic.List[object]]::new()
    $uncovered = [System.Collections.Generic.List[object]]::new()
    $word = [System.Collections.Generic.List[string]]::new()
    $seen = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
    $exact = @()
    foreach ($text in @(ConvertTo-UxWriteBoundaryCommandBlindText -CommandText $CommandText)) {
        $read = Get-UxWriteBoundaryCommandTarget -Segment @(Read-CommandLineSegment -CommandText $text) -Cwd $Cwd -ProfilePath $ProfilePath -FailClosed
        # A record of a later text that equals one of an earlier text is dropped.
        $key = [System.Collections.Generic.List[string]]::new()
        foreach ($found in $read.Unresolvable) { $key.Add("$($found.Command)`n$($found.Kind)`n$($found.Operand)"); if (-not $seen.Contains($key[$key.Count - 1])) { $unresolvable.Add($found) } }
        foreach ($found in $read.Uncovered) { $key.Add("`n$($found.Form)`n$($found.Command)"); if (-not $seen.Contains($key[$key.Count - 1])) { $uncovered.Add($found) } }
        foreach ($item in $key) { [void] $seen.Add($item) }
        foreach ($item in ($text -split '[ \t\n;&|<>]+')) { if ($item.Length -gt 0 -and $seen.Add("`n`n`n$item")) { $word.Add($item) } }
    }
    # A span that holds the name of a long option leaves the word =value in a blind text.
    $further = @($word.ToArray() -creplace '^(?:-[A-RT-Za-su-z]*t|(?:--[a-z-]+)?=)(?=.)', '')
    if ($ExactText) {
        $read = Get-UxWriteBoundaryCommandTarget -Segment @(Read-CommandLineSegment -CommandText ($ExactText -creplace '"\${15,}"', ('x' * 15))) -Cwd $Cwd -ProfilePath $ProfilePath
        $exact = @($read.Target)
        $further += @(@($exact + @($read.Unresolvable)).Operand) -creplace '\$\(\z', ''
    }
    foreach ($item in $further) { if ($item.Length -gt 0 -and $seen.Add("`n`n`n$item")) { $word.Add($item) } }
    if ($SpanWord -and $unresolvable.Count -eq 0) { $unresolvable.Add([pscustomobject]@{ Operand = ''; Command = 'message-heredoc'; Kind = 'substitution' }) }
    return [pscustomobject]@{ Target = $exact; Unresolvable = $unresolvable.ToArray(); Uncovered = $uncovered.ToArray(); Word = $word.ToArray() }
}

function Get-UxWriteBoundaryCommandHiddenResult {
    <#
    .SYNOPSIS
        Return the result for a plain text whose command hides a word or an operand, or null when this command hides neither.
    .DESCRIPTION
        A command word with a $ runs what the variable or the span holds, and rule M counts a span
        that hides an operand or an option name. The records come from the quote-blind read and the
        targets from the exact read. After a prefix word with an option that is not modelled, a read
        without a record gives null, and the caller reads the command on.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [AllowNull()] [AllowEmptyString()] [string] $CommandText,
        [AllowNull()] [AllowEmptyString()] [string] $Cwd,
        [AllowNull()] [AllowEmptyString()] [string] $ProfilePath,
        [AllowNull()] [AllowEmptyString()] [string] $ExactText,
        [AllowNull()] [AllowEmptyString()] [string] $RawWord,
        [AllowNull()] [AllowEmptyCollection()] [AllowEmptyString()] [string[]] $Argument = @(),
        [AllowNull()] [AllowEmptyCollection()] [AllowEmptyString()] [string[]] $Redirect = @(),
        [AllowNull()] [AllowEmptyString()] [string] $PrefixWord
    )

    $variableWord = $RawWord.Contains('$')
    if (-not $variableWord) {
        $position = @{
            Word        = Get-UxWriteBoundaryCommandLeaf -Word $RawWord
            Argument    = $Argument
            Redirect    = $Redirect
            PrefixWord  = $PrefixWord
            ValueOption = $script:UxWriteBoundaryCommandValueOption
        }
        if (-not (Test-UxWriteBoundaryCommandSpanOperand @position)) { return $null }
    }
    $wordRead = [string]::IsNullOrEmpty($PrefixWord)
    $spanWord = $wordRead -and ($RawWord -cmatch '\${15}' -or -not $variableWord)
    $hidden = Get-UxWriteBoundaryCommandBlindTarget -CommandText $CommandText -Cwd $Cwd -ProfilePath $ProfilePath -ExactText $ExactText -SpanWord:$spanWord
    if ($wordRead -or $hidden.Unresolvable.Count -gt 0) { return $hidden }
    return $null
}

function Get-UxWriteBoundaryCommandTarget {
    <#
    .SYNOPSIS
        Return the write targets, the unresolvable operands, and the uncovered forms of one Bash command.
    .PARAMETER CommandText
        The command text of one Bash call: a text of plain forms is read exactly, every other text blind.
    .PARAMETER Segment
        The segment records of Read-CommandLineSegment, in source order; no structure is read and no lexical pass runs.
    .PARAMETER Cwd
        The envelope cwd, the base of a relative operand.
    .PARAMETER ProfilePath
        The user profile path, the base of an operand that starts with ~/.
    .PARAMETER FailClosed
        Private to the quote-blind read: every unit is opaque, and the prefix rules of rule Q apply.
    .OUTPUTS
        PSCustomObject with Target (objects with Operand, Path, Command, DirectoryCandidate),
        Unresolvable (objects with Operand, Command, Kind), and Uncovered (objects with Form,
        Command, Text), each in call order. A text with a counted span or a $ in a command word
        has records and the targets of its exact read. For an unresolvable text or a substitution record there is also Word:
        the words of the blind texts, the value of each attached -t or --name= option, and the operands of
        the exact read. A receipt-store path that the text only reads in one of them is denied as well.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [AllowNull()] [AllowEmptyCollection()] [object[]] $Segment = @(),
        [AllowNull()] [AllowEmptyString()] [string] $Cwd,
        [AllowNull()] [AllowEmptyString()] [string] $ProfilePath,
        [AllowNull()] [AllowEmptyString()] [string] $CommandText,
        [switch] $FailClosed
    )

    $target = [System.Collections.Generic.List[object]]::new()
    $unresolvable = [System.Collections.Generic.List[object]]::new()
    $uncovered = [System.Collections.Generic.List[object]]::new()
    # The text holds a directory change; under rule Q (c), a trigger was read in this blind text.
    $afterDirectoryChange = $triggered = $false
    $lexical = $PSBoundParameters.ContainsKey('CommandText')
    if ($lexical) {
        $structure = Read-UxWriteBoundaryCommandStructure -CommandText $CommandText
        $converted = if ($structure.Resolved) { ConvertTo-UxWriteBoundaryCommandText -CommandText $structure.Text } else { $null }
        if ($null -ne $converted) { $Segment = @(Read-CommandLineSegment -CommandText $converted.Text) }
        # A text outside the plain forms, and a plain text on which the readings disagree, is unresolvable.
        if ($null -eq $converted -or @($converted.Body).Count -gt 0 -or @($Segment | Where-Object { $_.Unbalanced }).Count -gt 0) {
            return Get-UxWriteBoundaryCommandBlindTarget -CommandText $CommandText -Cwd $Cwd -ProfilePath $ProfilePath
        }
    }
    # A unit is one simple command: the tokens of one record, or of the records that an & inside an operator split.
    $unit = [System.Collections.Generic.List[object]]::new()
    foreach ($record in @($Segment)) {
        if ($null -eq $record) { continue }
        $scanned = ConvertTo-UxWriteBoundaryCommandUnitToken -Record $record
        $token = $scanned.Token
        $entry = [pscustomobject]@{ Token = $token; Delimiter = [string] $record.Delimiter; Opaque = [bool] $record.Unbalanced -or [bool] $record.HasLiveSubstitution; RawText = [string] $record.RawText; FailClosed = $scanned.FailClosed }
        $last = if ($unit.Count -gt 0) { $unit[$unit.Count - 1] } else { $null }
        $operator = if ($null -ne $last -and $last.Token.Count -gt 0) { $last.Token[$last.Token.Count - 1] } else { '' }
        $split = $operator -cmatch '^[0-9]*(?:>{1,2}|\x01)$'
        if ($null -eq $last -or $last.Delimiter -cne '&' -or -not ($split -or $entry.RawText.StartsWith('>', [System.StringComparison]::Ordinal))) { $unit.Add($entry); continue }
        if ($split -and $token.Count -gt 0 -and $token[0] -cmatch '^[0-9]+(?<next>>{1,2}|\x01)$') {
            # The descriptor stands against the next operator (2>&1>file): the duplication goes, the operator stays.
            $last.Token.RemoveAt($last.Token.Count - 1); $token[0] = $Matches['next']
        } elseif ($split -and $token.Count -gt 0 -and ($operator.EndsWith([char] 1) -or $token[0] -cmatch '^(?:[0-9]+-?|-)$')) {
            # A descriptor duplication (N>&M, >&-) and an input duplication (<&N) name no file.
            $last.Token.RemoveAt($last.Token.Count - 1); $token.RemoveAt(0)
        }
        $last.Token.AddRange($token); $last.Delimiter = $entry.Delimiter; $last.Opaque = $last.Opaque -or $entry.Opaque; $last.RawText += '&' + $entry.RawText
        # &> and &>> are read both ways: the words after the operand are also a command of their own.
        if (-not $split -and $token.Count -gt 2) { $entry.Token = $token.GetRange(2, $token.Count - 2); $unit.Add($entry) }
    }

    foreach ($entry in $unit) {
        if ($entry.FailClosed) { $unresolvable.Add([pscustomobject]@{ Operand = ''; Command = 'redirection'; Kind = 'substitution' }) }
        # Redirections: each operator and its operand are removed before the command position is read.
        $plain = [System.Collections.Generic.List[string]]::new()
        $redirect = [System.Collections.Generic.List[string]]::new()
        $fed = [System.Collections.Generic.List[string]]::new()
        $pending = ''; $redirectEnd = -1
        # Rule Q (c): the words of the unit in order, the place of each plain word in them, and the place of the first trigger.
        $sequence = [System.Collections.Generic.List[string]]::new()
        $place = [System.Collections.Generic.List[int]]::new()
        $triggerAt = if ($triggered) { 0 } else { -1 }
        foreach ($item in $entry.Token) {
            $operator = $pending -ceq '' -and $item -cmatch '^[0-9]*\x01$|^(?:[0-9]*|&)>{1,2}\S*$'
            if ($triggerAt -lt 0 -and ($operator -or ($pending -ceq '' -and $item.StartsWith('#', [System.StringComparison]::Ordinal)))) { $triggerAt = $sequence.Count }
            if (-not $operator) { $sequence.Add($item) }
            if ($pending -cne '') { if ($pending -ceq '>') { $redirect.Add($item); $redirectEnd = $sequence.Count } else { $fed.Add($item) }; $pending = ''; continue }
            # A marker token is an input operator: its word feeds the command and is no target.
            if ($item -cmatch '^[0-9]*\x01$') { $pending = '<'; continue }
            # An operator token starts with > or >>, after an optional file descriptor number or &.
            if ($item -cmatch '^(?:[0-9]*|&)>{1,2}(?<rest>\S*)$') {
                $rest = $Matches['rest']
                if ($rest.StartsWith('&', [System.StringComparison]::Ordinal)) { continue }
                if ($rest.Length -gt 0) { $redirect.Add($rest) } else { $pending = '>' }
                continue
            }
            $place.Add($sequence.Count - 1)
            $plain.Add($item)
        }
        # The operand is not in this segment (a substitution, a group, or the >| form).
        if ($pending -ceq '>' -and $entry.Delimiter -cne '&') { $unresolvable.Add([pscustomobject]@{ Operand = ''; Command = 'redirection'; Kind = 'substitution' }) }
        # Skip the assignments, the reserved words, and the prefix words, with their options, that stand before the command word.
        $prefix = Read-UxWriteBoundaryCommandPrefix -Token $plain.ToArray() -FailClosed:$FailClosed
        $start = $prefix.Start
        $rawWord = if ($null -eq $prefix.Word -and $start -lt $plain.Count) { $plain[$start].Replace('\', '') } else { '' }
        $word = Get-UxWriteBoundaryCommandLeaf -Word $rawWord
        $argument = [string[]] @($plain | Select-Object -Skip ($start + 1))
        if ($lexical) {
            $hidden = Get-UxWriteBoundaryCommandHiddenResult -CommandText $CommandText -Cwd $Cwd -ProfilePath $ProfilePath -ExactText $converted.Text -RawWord $rawWord -Argument $argument -Redirect $redirect.ToArray() -PrefixWord $prefix.Word
            if ($null -ne $hidden) { return $hidden }
        }
        if ($null -ne $prefix.Word) {
            $later = @($argument | Where-Object { $script:UxWriteBoundaryCommandValueOption.ContainsKey((Get-UxWriteBoundaryCommandLeaf -Word $_)) })
            if ($prefix.Always -or $later.Count -gt 0) { $unresolvable.Add([pscustomobject]@{ Operand = $prefix.Option; Command = $prefix.Word; Kind = 'substitution' }) }
        }
        $relativeUnknown = $afterDirectoryChange -or $prefix.Directory
        $opaque = $FailClosed -or $entry.Opaque
        $openEnded = @('$(', '`', '{', '(') -ccontains $entry.Delimiter
        if ($openEnded -and $pending -ceq '' -and $redirectEnd -eq $sequence.Count -and $entry.RawText -cnotmatch '[ \t]\z') { $redirect[$redirect.Count - 1] += '$(' } # An attached substitution is a part of the operand.
        foreach ($operand in $redirect) {
            $resolved = Resolve-UxWriteBoundaryCommandOperand -Operand $operand -Cwd $Cwd -ProfilePath $ProfilePath -AfterDirectoryChange $afterDirectoryChange
            if ($opaque -or $null -ne $resolved.Kind) {
                $unresolvable.Add([pscustomobject]@{ Operand = $operand; Command = 'redirection'; Kind = if ($opaque) { 'substitution' } else { $resolved.Kind } })
            } else {
                $target.Add([pscustomobject]@{ Operand = $operand; Path = $resolved.Path; Command = 'redirection'; DirectoryCandidate = $false })
            }
        }
        $changes = @('cd', 'pushd', 'popd') -ccontains $word; if ($changes) { $afterDirectoryChange = $true }
        $form = if ($changes) { $null } else { Get-UxWriteBoundaryCommandUncoveredForm -Word $word -RawWord $rawWord -Argument ([string[]] @($argument + $fed)) }
        if ($null -ne $form) { $uncovered.Add([pscustomobject]@{ Form = $form; Command = $word; Text = $entry.RawText.Trim() }) }
        # The commands of the unit: its command word, and under rule Q (c) each word from the first trigger on that names a modelled command.
        $command = [System.Collections.Generic.List[object]]::new()
        if (-not $changes -and $null -eq $form -and $script:UxWriteBoundaryCommandValueOption.ContainsKey($word)) { $command.Add(@($word, $argument)) }
        if ($FailClosed) {
            # The first word before the command word that is no reserved word is an assignment word or a prefix word.
            $first = 0
            while ($first -lt $start -and $script:UxWriteBoundaryCommandReservedWord -ccontains $plain[$first].Replace('\', '')) { $first++ }
            if ($first -lt $start -and ($triggerAt -lt 0 -or $place[$first] -lt $triggerAt)) { $triggerAt = $place[$first] }
            $own = if ($start -lt $place.Count) { $place[$start] } else { -1 }
            for ($index = $triggerAt; $index -ge 0 -and $index -lt $sequence.Count -and @('find-exec', 'xargs') -cnotcontains $form; $index++) {
                $name = Get-UxWriteBoundaryCommandLeaf -Word $sequence[$index].Replace('\', '')
                if ($index -ne $own -and $script:UxWriteBoundaryCommandValueOption.ContainsKey($name)) { $command.Add(@($name, [string[]] @($sequence | Select-Object -Skip ($index + 1)))) }
            }
            $triggered = $triggerAt -ge 0
        }
        foreach ($read in $command) {
            $word = [string] $read[0]; $argument = [string[]] @($read[1])
            if ($word -ceq 'sed' -and @($argument | Where-Object { $_ -cmatch '^(-i|--i)' -or $_ -cmatch '^-[A-Za-z]*i[A-Za-z]*$' -or $_ -cmatch '^-[A-Za-dg-km-z]*i' }).Count -eq 0) { continue }
            $operandList = @(Get-UxWriteBoundaryCommandOperand -Argument $argument -ValueOption $script:UxWriteBoundaryCommandValueOption[$word])
            if ($word -ceq 'sed') {
                $scriptByOption = @($argument | Where-Object { @('-e', '-f', '--expression', '--file') -ccontains $_ -or $_ -cmatch '^--(?:e|fi)[a-z-]*=' -or $_ -cmatch '^-[A-Za-dghjkm-z]*[ef].+$' }).Count -gt 0
                if (-not $scriptByOption -and $operandList.Count -gt 0) { $operandList = @($operandList | Select-Object -Skip 1) }
            }
            if ($word -ceq 'cp' -or $word -ceq 'mv') {
                # The target directory option (a short cluster that ends in t, or a prefix of --target-directory): attached, inline, or the next token.
                $targetDirectory = $null
                for ($index = 0; $index -lt $argument.Length -and $argument[$index] -cne '--'; $index++) {
                    $folder = $null
                    if ($argument[$index] -cmatch '^-[A-RT-Za-su-z]*t(?<rest>.*)$') { $folder = $Matches['rest'] }
                    elseif ($argument[$index] -cmatch '^--(?<name>[a-z-]+)(?:=(?<rest>.*))?$' -and 'target-directory'.StartsWith($Matches['name'], [System.StringComparison]::Ordinal)) { $folder = [string] $Matches['rest'] }
                    if ($null -eq $folder) { continue }
                    if ($folder.Length -gt 0) { $targetDirectory = $folder } elseif ($index + 1 -lt $argument.Length) { $targetDirectory = $argument[$index + 1] }
                }
                # For cp the folder is the only target; for mv it is a target beside the sources.
                if ($word -ceq 'mv') { if ($null -ne $targetDirectory -and $operandList -cnotcontains $targetDirectory) { $operandList = @($operandList) + $targetDirectory } }
                elseif ($null -ne $targetDirectory) { $operandList = @($targetDirectory) }
                elseif ($operandList.Count -ge 2) { $operandList = @($operandList[$operandList.Count - 1]) }
                else { $operandList = @() }
            }
            if ($opaque -or $openEnded) { $unresolvable.Add([pscustomobject]@{ Operand = ''; Command = $word; Kind = 'substitution' }) }
            $directoryCandidate = @('mkdir', 'rm', 'cp', 'mv') -ccontains $word
            foreach ($operand in $operandList) {
                $resolved = Resolve-UxWriteBoundaryCommandOperand -Operand $operand -Cwd $Cwd -ProfilePath $ProfilePath -AfterDirectoryChange $relativeUnknown
                if ($opaque -or $openEnded -or $null -ne $resolved.Kind) {
                    # An operand beside a substitution, a group, or a brace expansion is not a literal target.
                    $unresolvable.Add([pscustomobject]@{ Operand = $operand; Command = $word; Kind = if ($null -ne $resolved.Kind -and -not $FailClosed) { $resolved.Kind } else { 'substitution' } })
                } else {
                    $target.Add([pscustomobject]@{ Operand = $operand; Path = $resolved.Path; Command = $word; DirectoryCandidate = $directoryCandidate })
                }
            }
        }
    }
    if ($lexical -and @($unresolvable | Where-Object { $_.Kind -ceq 'substitution' }).Count -gt 0) { return [pscustomobject]@{ Target = $target.ToArray(); Unresolvable = $unresolvable.ToArray(); Uncovered = $uncovered.ToArray(); Word = (Get-UxWriteBoundaryCommandBlindTarget -CommandText $CommandText -Cwd $Cwd -ProfilePath $ProfilePath -ExactText $converted.Text).Word } }
    return [pscustomobject]@{ Target = $target.ToArray(); Unresolvable = $unresolvable.ToArray(); Uncovered = $uncovered.ToArray() }
}
