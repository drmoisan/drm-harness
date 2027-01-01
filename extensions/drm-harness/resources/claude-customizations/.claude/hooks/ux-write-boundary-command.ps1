<#
.SYNOPSIS
    Pure Bash write-target extraction of the UX write boundary (issue #1327).

.DESCRIPTION
    Functions-only file, dot-sourced by enforce-ux-write-boundary.ps1 on each runtime. It imports
    nothing, performs no I/O, and reads no environment variable. The entry file passes the command
    text, the envelope cwd, and the user profile path, and the function reads the text with the
    lexical pass of ux-write-boundary-command-scan.ps1 and the shared command scanner
    (Read-CommandLineSegment of hook-command-scanner.ps1). The copies under .claude/hooks,
    .codex/hooks, and both bundles are byte-identical.

    Covered forms (modelled write commands with literal operands): output redirection (> and >>),
    cp (destination), mv (source and destination), tee, sed -i, touch, mkdir, and rm. A relative
    literal operand resolves against the envelope cwd and an absolute one is kept. A leading ~/
    expands through the profile path. An operand with a variable, a substitution, or a glob, and a
    relative operand after a cd in the same command, are unresolvable. Each target of mkdir, rm, cp,
    and mv carries the directory-candidate mark, because such a command can act on a folder.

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
    Compatible with PowerShell 7+. The tokens of each segment record come from
    ConvertTo-UxWriteBoundaryCommandUnitToken of ux-write-boundary-command-scan.ps1, which sets each
    live redirection operator apart and whose help block states the operator scan; every caller
    loads that file and hook-command-scanner.ps1 before this file. The scanner ends a record at &,
    so the records of >&word, N>&M, <&N, &>, and &>> are joined again: >& with a descriptor number
    or - names no file, >& with another word writes that file, and &> and &>> are read both ways
    (the words after the operand are also read as a command of their own). The >| form stays
    unresolvable.

    Text entry: with -CommandText the function runs the lexical pass
    (ConvertTo-UxWriteBoundaryCommandText of the scan file) and reads its text with
    Read-CommandLineSegment. Each body that the pass returns (a double-quoted $( ) or backtick
    substitution, and one in an expanded heredoc body) is then read as a command text of its own,
    and its records follow those of the enclosing text. A body starts with the directory-change
    state that the enclosing text has at its end, so a cd anywhere in the enclosing command makes
    a relative operand of the body unresolvable. A body without its closer, and the text that a
    heredoc without its delimiter line hides (the lines after $((1<<2)), which the scanner reads
    as a heredoc), are read fail closed: each target in them is returned as an unresolvable
    record of the kind substitution, and no target. With -Segment alone no lexical pass runs and
    no body is read.

    The command word is read after the redirections of the segment are removed, so a redirection
    before the command word (>out rm a, env >out rm a) does not hide it. Before the command word,
    assignments (NAME=, NAME+=, NAME[i]=), the reserved words if, then, else, elif, while, until,
    do, !, and coproc, and the prefix words are consumed in any order. A backslash in the command
    word (\rm) is removed, and a backslash before a line feed is a line continuation. The first
    words of for, case, and select are not consumed, because the words after them are not commands.

    The options of a prefix word (env, sudo, time, command, nohup, exec, nice, builtin) are consumed
    from a table. A directory option (env -C, sudo -D, and their --chdir forms) makes a
    relative operand of the same segment unresolvable. An option that the table does not hold
    before a modelled command word, and every env split-string option, is unresolvable, so the
    call is denied while a run is active.

    The target directory of cp and mv is read from -t and --target-directory in the separate,
    attached (-tdir), clustered (-rt dir), inline (--target-directory=dir), and abbreviated
    (--target=dir) spellings. The sed script options and the in-place option are read in their
    attached (-es/a/b/), inline (--expression=s/a/b/), and abbreviated (--in) spellings.
#>

$script:UxWriteBoundaryCommandPrefixWord = @('sudo', 'command', 'nohup', 'time', 'env', 'exec', 'nice', 'builtin')
# Reserved words that can stand before a command in one segment.
$script:UxWriteBoundaryCommandReservedWord = @('if', 'then', 'else', 'elif', 'while', 'until', 'do', '!', 'coproc')
# Options of each prefix word: Flag takes no value, Value takes the next token, and Directory takes
# a folder that becomes the base of a relative operand of the same segment.
$script:UxWriteBoundaryCommandPrefixOption = @{
    env     = @{ Flag = @('-i', '-', '-0', '-v', '--ignore-environment', '--null', '--debug'); Value = @('-u', '--unset'); Directory = @('-C', '--chdir') }
    sudo    = @{
        Flag      = @('-A', '-b', '-E', '-H', '-k', '-n', '-P', '-S', '--askpass', '--background', '--preserve-env', '--set-home', '--reset-timestamp', '--non-interactive', '--preserve-groups', '--stdin')
        Value     = @('-u', '-g', '-h', '-p', '-C', '-r', '-t', '-T', '-U', '--user', '--group', '--host', '--prompt', '--close-from', '--role', '--type', '--command-timeout', '--other-user')
        Directory = @('-D', '--chdir')
    }
    time    = @{ Flag = @('-p', '-v', '-a', '-q', '--portability', '--verbose', '--append', '--quiet'); Value = @('-f', '-o', '--format', '--output'); Directory = @() }
    command = @{ Flag = @('-p'); Value = @(); Directory = @() }
    nohup   = @{ Flag = @(); Value = @(); Directory = @() }
    exec    = @{ Flag = @('-c', '-l'); Value = @('-a'); Directory = @() }
    nice    = @{ Flag = @(); Value = @('-n', '--adjustment'); Directory = @() }
    builtin = @{ Flag = @(); Value = @(); Directory = @() }
}
$script:UxWriteBoundaryCommandShell = @('sh', 'bash', 'zsh', 'dash', 'ksh')
$script:UxWriteBoundaryCommandInterpreter = @('pwsh', 'powershell', 'python', 'python3', 'node', 'perl', 'ruby')
$script:UxWriteBoundaryCommandInlineFlag = @('-c', '-e', '-E', '-p', '--eval', '--print', '-Command', '-command', '-EncodedCommand', '-encodedcommand')
$script:UxWriteBoundaryCommandScriptSuffix = @('.sh', '.bash', '.ps1', '.py', '.js', '.mjs', '.cjs', '.rb', '.pl')
# Options of a modelled command that take the next token as their value.
$script:UxWriteBoundaryCommandValueOption = @{
    cp    = @('-t', '-S', '--suffix', '--target-directory')
    mv    = @('-t', '-S', '--suffix', '--target-directory')
    tee   = @()
    sed   = @('-e', '-f', '-l', '--expression', '--file', '--line-length')
    touch = @('-d', '-r', '-t', '--date', '--reference')
    mkdir = @('-m', '--mode')
    rm    = @()
}

function Get-UxWriteBoundaryCommandLeaf {
    <#
    .SYNOPSIS
        Return the file name part of a command word (rm for /bin/rm).
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] [AllowEmptyString()] [string] $Word)

    if ([string]::IsNullOrEmpty($Word)) { return '' }
    $index = $Word.LastIndexOf('/')
    if ($index -lt 0) { return $Word }
    return $Word.Substring($index + 1)
}

function Resolve-UxWriteBoundaryCommandOperand {
    <#
    .SYNOPSIS
        Resolve one operand to an absolute path, or return the kind of operand that cannot be resolved.
    .OUTPUTS
        PSCustomObject with Path (or null) and Kind (null, variable, substitution, glob,
        relative-after-cd, or unknown-base).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $Operand,
        [AllowNull()] [AllowEmptyString()] [string] $Cwd,
        [AllowNull()] [AllowEmptyString()] [string] $ProfilePath,
        [bool] $AfterDirectoryChange
    )

    $kind = $null
    $path = $null
    if ($Operand.Contains('$(') -or $Operand.Contains('`')) { $kind = 'substitution' }
    elseif ($Operand.Contains('$')) { $kind = 'variable' }
    elseif ($Operand.IndexOfAny([char[]] @('*', '?', '[', ']', '{', '}')) -ge 0) { $kind = 'glob' }
    elseif ($Operand -ceq '~' -or $Operand.StartsWith('~/', [System.StringComparison]::Ordinal)) {
        if ([string]::IsNullOrEmpty($ProfilePath)) { $kind = 'unknown-base' }
        else { $path = $ProfilePath.TrimEnd('/', '\') + $Operand.Substring(1) }
    } elseif ($Operand.StartsWith('~', [System.StringComparison]::Ordinal)) { $kind = 'variable' }
    elseif ($Operand.StartsWith('/', [System.StringComparison]::Ordinal) -or $Operand.StartsWith('\', [System.StringComparison]::Ordinal) -or $Operand -cmatch '^[A-Za-z]:') { $path = $Operand }
    elseif ($AfterDirectoryChange) { $kind = 'relative-after-cd' }
    elseif ([string]::IsNullOrEmpty($Cwd)) { $kind = 'unknown-base' }
    else { $path = $Cwd.TrimEnd('/', '\') + '/' + $Operand }
    return [pscustomobject]@{ Path = $path; Kind = $kind }
}

function Get-UxWriteBoundaryCommandOperand {
    <#
    .SYNOPSIS
        Return the operands of a modelled command: its tokens without options and option values.
    #>
    [CmdletBinding()]
    [OutputType([string[]], [object[]])]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [string[]] $Argument,
        [AllowEmptyCollection()] [string[]] $ValueOption = @()
    )

    $operand = [System.Collections.Generic.List[string]]::new()
    $optionsEnded = $false
    for ($index = 0; $index -lt $Argument.Length; $index++) {
        $token = $Argument[$index]
        if (-not $optionsEnded -and $token -ceq '--') { $optionsEnded = $true; continue }
        if (-not $optionsEnded -and $token.StartsWith('-', [System.StringComparison]::Ordinal) -and $token.Length -gt 1) {
            if ($ValueOption -ccontains $token) { $index++ }
            continue
        }
        $operand.Add($token)
    }
    return $operand.ToArray()
}

function Get-UxWriteBoundaryCommandUncoveredForm {
    <#
    .SYNOPSIS
        Return the name of the recognized uncovered form of one command, or null.
    .PARAMETER Word
        The effective command word, as its file name part.
    .PARAMETER RawWord
        The effective command word as written.
    .PARAMETER Argument
        The tokens after the command word.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $Word,
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $RawWord,
        [Parameter(Mandatory)] [AllowEmptyCollection()] [string[]] $Argument
    )

    $first = if ($Argument.Length -gt 0) { $Argument[0] } else { '' }
    if ($script:UxWriteBoundaryCommandShell -ccontains $Word -or $script:UxWriteBoundaryCommandInterpreter -ccontains $Word) {
        foreach ($token in $Argument) {
            if ($script:UxWriteBoundaryCommandInlineFlag -ccontains $token) { return 'inline-program' }
        }
        foreach ($token in $Argument) {
            if (-not $token.StartsWith('-', [System.StringComparison]::Ordinal)) { return 'script-file' }
        }
        return $null
    }
    if ($Word -ceq 'source' -or $Word -ceq '.') { return 'script-file' }
    foreach ($suffix in $script:UxWriteBoundaryCommandScriptSuffix) {
        if ($RawWord.Contains('/') -and $RawWord.EndsWith($suffix, [System.StringComparison]::Ordinal)) { return 'script-file' }
    }
    if ($Word -ceq 'xargs') { return 'xargs' }
    if ($Word -ceq 'find') {
        foreach ($token in $Argument) {
            if (@('-exec', '-execdir', '-ok', '-okdir') -ccontains $token) { return 'find-exec' }
        }
        return $null
    }
    if ($Word -ceq 'git') {
        # The subcommand is the first token that is not an option; -C and -c take a value.
        for ($index = 0; $index -lt $Argument.Length; $index++) {
            $token = $Argument[$index]
            if (@('-C', '-c', '--git-dir', '--work-tree') -ccontains $token) { $index++; continue }
            if ($token.StartsWith('-', [System.StringComparison]::Ordinal)) { continue }
            if ($token -ceq 'checkout') { return 'git-checkout' }
            if ($token -ceq 'apply') { return 'git-apply' }
            return $null
        }
        return $null
    }
    if (@('npm', 'yarn', 'pnpm', 'bun') -ccontains $Word) {
        if (@('run', 'run-script', 'test', 'start', 'exec') -ccontains $first) { return 'package-script' }
        return $null
    }
    if ($Word -ceq 'npx' -or $Word -ceq 'make') { return 'package-script' }
    $check = ($Argument -ccontains '--check') -or ($Argument -ccontains '--diff')
    if ($Word -ceq 'prettier' -and (($Argument -ccontains '--write') -or ($Argument -ccontains '-w'))) { return 'formatter-write' }
    if ($Word -ceq 'eslint' -and ($Argument -ccontains '--fix')) { return 'formatter-write' }
    if ($Word -ceq 'gofmt' -and ($Argument -ccontains '-w')) { return 'formatter-write' }
    if ($Word -ceq 'black' -and -not $check) { return 'formatter-write' }
    if ($Word -ceq 'ruff' -and (($first -ceq 'format' -and -not $check) -or ($Argument -ccontains '--fix'))) { return 'formatter-write' }
    return $null
}

function Read-UxWriteBoundaryCommandPrefix {
    <#
    .SYNOPSIS
        Consume the assignments, the reserved words, the prefix words, and the options of each prefix word of one segment.
    .OUTPUTS
        PSCustomObject with Start (the index of the command word, or of the option that is not
        modelled), Directory (a directory option was read), Word and Option (the prefix word and its
        option that is not modelled, or null), and Always (the option is the env split-string option).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [string[]] $Token)

    $index = 0
    $directory = $false
    while ($index -lt $Token.Length) {
        # A backslash in the word at the command position is removed before the word is compared.
        $word = $Token[$index].Replace('\', '')
        if ($word -cmatch '^[A-Za-z_][A-Za-z0-9_]*(?:\[[^\]]*\])?\+?=' -or $script:UxWriteBoundaryCommandReservedWord -ccontains $word) { $index++; continue }
        # A prefix word is compared by its file name part (env for /usr/bin/env), as the command word is.
        $word = Get-UxWriteBoundaryCommandLeaf -Word $word
        if ($script:UxWriteBoundaryCommandPrefixWord -cnotcontains $word) { break }
        $table = $script:UxWriteBoundaryCommandPrefixOption[$word]
        $index++
        while ($index -lt $Token.Length -and $Token[$index].StartsWith('-', [System.StringComparison]::Ordinal)) {
            $option = $Token[$index]
            if ($option -ceq '--') { $index++; break }
            $long = $option.StartsWith('--', [System.StringComparison]::Ordinal)
            $inline = $long -and $option.Contains('=')
            $name = if ($inline) { $option.Substring(0, $option.IndexOf('=')) } elseif ($long -or $option.Length -le 2) { $option } else { $option.Substring(0, 2) }
            $attached = -not $long -and $option.Length -gt 2
            if ($word -ceq 'env' -and ($name -ceq '--split-string' -or $option -cmatch '^-[i0v]*S')) {
                return [pscustomobject]@{ Start = $index; Directory = $directory; Word = $word; Option = $option; Always = $true }
            }
            # A lookup of command (-v, -V) runs nothing, so the segment has no command word.
            if ($word -ceq 'command' -and @('-v', '-V') -ccontains $option) { $index = $Token.Length; break }
            $step = if ($inline -or $attached) { 1 } else { 2 }
            if ($table.Directory -ccontains $name) { $directory = $true; $index += $step; continue }
            if ($table.Value -ccontains $name) { $index += $step; continue }
            # A flag, or a token of several short letters in which every letter is a flag.
            $flags = if ($attached) { @($option.Substring(1).ToCharArray() | ForEach-Object { "-$_" }) } else { @($name) }
            if (@($flags | Where-Object { $table.Flag -cnotcontains $_ }).Count -eq 0) { $index++; continue }
            return [pscustomobject]@{ Start = $index; Directory = $directory; Word = $word; Option = $option; Always = $false }
        }
    }
    return [pscustomobject]@{ Start = [Math]::Min($index, $Token.Length); Directory = $directory; Word = $null; Option = $null; Always = $false }
}

function Get-UxWriteBoundaryCommandTarget {
    <#
    .SYNOPSIS
        Return the write targets, the unresolvable operands, and the uncovered forms of one Bash command.
    .PARAMETER CommandText
        The command text of one Bash call. The lexical pass of ux-write-boundary-command-scan.ps1
        runs on it, the shared scanner reads the result, and each returned body is read in turn.
    .PARAMETER Segment
        The segment records of Read-CommandLineSegment for the command, in source order, for a caller
        that holds records. No lexical pass runs, so no quoted body is read.
    .PARAMETER Cwd
        The envelope cwd, the base of a relative operand.
    .PARAMETER ProfilePath
        The user profile path, the base of an operand that starts with ~/.
    .PARAMETER AfterDirectoryChange
        Private to the read of a body: the enclosing text holds a directory change.
    .PARAMETER FailClosed
        Private to the read of a body: each target is returned as an unresolvable record.
    .OUTPUTS
        PSCustomObject with Target (objects with Operand, Path, Command, DirectoryCandidate),
        Unresolvable (objects with Operand, Command, Kind), and Uncovered (objects with Form,
        Command, Text), each in call order.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [AllowNull()] [AllowEmptyCollection()] [object[]] $Segment = @(),
        [AllowNull()] [AllowEmptyString()] [string] $Cwd,
        [AllowNull()] [AllowEmptyString()] [string] $ProfilePath,
        [AllowNull()] [AllowEmptyString()] [string] $CommandText,
        [bool] $AfterDirectoryChange,
        [switch] $FailClosed
    )

    $target = [System.Collections.Generic.List[object]]::new()
    $unresolvable = [System.Collections.Generic.List[object]]::new()
    $uncovered = [System.Collections.Generic.List[object]]::new()
    $afterDirectoryChange = $AfterDirectoryChange
    # Texts that are read after the records: the quoted bodies of the lexical pass and the text that a heredoc without its delimiter line hides.
    $inner = [System.Collections.Generic.List[object]]::new()
    # The written text of each token that holds a quoted body, which the lexical pass wrote as spaces.
    $written = [System.Collections.Generic.Dictionary[string, string]]::new([System.StringComparer]::Ordinal)
    $quoted = [System.Collections.Generic.Queue[object]]::new()
    $lexical = $PSBoundParameters.ContainsKey('CommandText')
    if ($lexical) {
        $converted = ConvertTo-UxWriteBoundaryCommandText -CommandText $CommandText
        $Segment = @(Read-CommandLineSegment -CommandText $converted.Text)
        foreach ($item in $converted.Body) { $inner.Add($item); if ($item.Quoted) { $quoted.Enqueue($item) } }
    }

    # A unit is one simple command: the tokens of one record, or of the records that an & inside an operator split.
    $unit = [System.Collections.Generic.List[object]]::new()
    foreach ($record in @($Segment)) {
        if ($null -eq $record) { continue }
        $scanned = ConvertTo-UxWriteBoundaryCommandUnitToken -Record $record
        if ($lexical) { Add-UxWriteBoundaryCommandOperandText -Map $written -Token $scanned.Token -Body $quoted }
        $hidden = if ($lexical) { Get-UxWriteBoundaryCommandHiddenText -Record $record } else { '' }
        if ($hidden.Length -gt 0) { $inner.Add([pscustomobject]@{ Text = $hidden; Terminated = $false }) }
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
        $pending = ''
        foreach ($item in $entry.Token) {
            if ($pending -cne '') { if ($pending -ceq '>') { $redirect.Add($item) } else { $fed.Add($item) }; $pending = ''; continue }
            # A marker token is an input operator: its word feeds the command and is no target.
            if ($item -cmatch '^[0-9]*\x01$') { $pending = '<'; continue }
            # An operator token starts with > or >>, after an optional file descriptor number or &.
            if ($item -cmatch '^(?:[0-9]*|&)>{1,2}(?<rest>\S*)$') {
                $rest = $Matches['rest']
                if ($rest.StartsWith('&', [System.StringComparison]::Ordinal)) { continue }
                if ($rest.Length -gt 0) { $redirect.Add($rest) } else { $pending = '>' }
                continue
            }
            $plain.Add($item)
        }
        if ($pending -ceq '>' -and $entry.Delimiter -cne '&') {
            # The operand is not in this segment (a substitution, a group, or the >| form).
            $unresolvable.Add([pscustomobject]@{ Operand = ''; Command = 'redirection'; Kind = 'substitution' })
        }
        # Skip the assignments, the reserved words, and the prefix words, with their options, that stand before the command word.
        $prefix = Read-UxWriteBoundaryCommandPrefix -Token $plain.ToArray()
        $start = $prefix.Start
        $rawWord = if ($null -eq $prefix.Word -and $start -lt $plain.Count) { $plain[$start].Replace('\', '') } else { '' }
        $word = Get-UxWriteBoundaryCommandLeaf -Word $rawWord
        $argument = [string[]] @($plain | Select-Object -Skip ($start + 1))
        if ($null -ne $prefix.Word) {
            # An option that is not modelled hides the command word, so the word is not read. The
            # segment is unresolvable when a later token is named like a modelled command.
            $later = @($argument | Where-Object { $script:UxWriteBoundaryCommandValueOption.ContainsKey((Get-UxWriteBoundaryCommandLeaf -Word $_)) })
            if ($prefix.Always -or $later.Count -gt 0) {
                $unresolvable.Add([pscustomobject]@{ Operand = $prefix.Option; Command = $prefix.Word; Kind = 'substitution' })
            }
        }
        $relativeUnknown = $afterDirectoryChange -or $prefix.Directory
        $opaque = $entry.Opaque
        $openEnded = @('$(', '`', '{', '(') -ccontains $entry.Delimiter
        foreach ($operand in $redirect) {
            $resolved = Resolve-UxWriteBoundaryCommandOperand -Operand $operand -Cwd $Cwd -ProfilePath $ProfilePath -AfterDirectoryChange $afterDirectoryChange
            if ($opaque -or $null -ne $resolved.Kind) {
                $unresolvable.Add([pscustomobject]@{ Operand = $operand; Command = 'redirection'; Kind = if ($opaque) { 'substitution' } else { $resolved.Kind } })
            } else {
                $target.Add([pscustomobject]@{ Operand = $operand; Path = $resolved.Path; Command = 'redirection'; DirectoryCandidate = $false })
            }
        }

        if (@('cd', 'pushd', 'popd') -ccontains $word) { $afterDirectoryChange = $true; continue }

        $form = Get-UxWriteBoundaryCommandUncoveredForm -Word $word -RawWord $rawWord -Argument ([string[]] @($argument + $fed))
        if ($null -ne $form) {
            $uncovered.Add([pscustomobject]@{ Form = $form; Command = $word; Text = $entry.RawText.Trim() })
            continue
        }
        if (-not $script:UxWriteBoundaryCommandValueOption.ContainsKey($word)) { continue }

        if ($word -ceq 'sed') {
            $inPlace = @($argument | Where-Object { $_ -cmatch '^(-i|--i)' -or $_ -cmatch '^-[A-Za-z]*i[A-Za-z]*$' -or $_ -cmatch '^-[A-Za-dg-km-z]*i' }).Count -gt 0
            if (-not $inPlace) { continue }
        }
        $operandList = @(Get-UxWriteBoundaryCommandOperand -Argument $argument -ValueOption $script:UxWriteBoundaryCommandValueOption[$word])
        if ($word -ceq 'sed') {
            $scriptByOption = @($argument | Where-Object { @('-e', '-f', '--expression', '--file') -ccontains $_ -or $_ -cmatch '^--(?:e|fi)[a-z-]*=' -or $_ -cmatch '^-[A-Za-dghjkm-z]*[ef].+$' }).Count -gt 0
            if (-not $scriptByOption -and $operandList.Count -gt 0) { $operandList = @($operandList | Select-Object -Skip 1) }
        }
        if ($word -ceq 'cp' -or $word -ceq 'mv') {
            # The target directory option: a short cluster that ends in t, or a long option whose name is a
            # prefix of target-directory; the folder is attached, inline, or the next token.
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
        if ($opaque -or $openEnded) {
            $unresolvable.Add([pscustomobject]@{ Operand = ''; Command = $word; Kind = 'substitution' })
        }
        $directoryCandidate = @('mkdir', 'rm', 'cp', 'mv') -ccontains $word
        foreach ($operand in $operandList) {
            $resolved = Resolve-UxWriteBoundaryCommandOperand -Operand $operand -Cwd $Cwd -ProfilePath $ProfilePath -AfterDirectoryChange $relativeUnknown
            if ($opaque -or $openEnded -or $null -ne $resolved.Kind) {
                # An operand beside a substitution, a group, or a brace expansion is not a literal target.
                $unresolvable.Add([pscustomobject]@{ Operand = $operand; Command = $word; Kind = if ($null -ne $resolved.Kind) { $resolved.Kind } else { 'substitution' } })
            } else {
                $target.Add([pscustomobject]@{ Operand = $operand; Path = $resolved.Path; Command = $word; DirectoryCandidate = $directoryCandidate })
            }
        }
    }

    # An operand beside a quoted body is named as it was written.
    foreach ($found in $unresolvable) { if ($written.ContainsKey([string] $found.Operand)) { $found.Operand = $written[[string] $found.Operand] } }
    # Each body starts with the directory-change state that this text has at its end. A body without its closer is read fail closed.
    foreach ($item in $inner) {
        $read = Get-UxWriteBoundaryCommandTarget -CommandText $item.Text -Cwd $Cwd -ProfilePath $ProfilePath -AfterDirectoryChange $afterDirectoryChange -FailClosed:($FailClosed -or -not $item.Terminated)
        foreach ($found in $read.Target) { $target.Add($found) }
        foreach ($found in $read.Unresolvable) { $unresolvable.Add($found) }
        foreach ($found in $read.Uncovered) { $uncovered.Add($found) }
    }
    if ($FailClosed) {
        foreach ($found in $target) { $unresolvable.Add([pscustomobject]@{ Operand = $found.Operand; Command = $found.Command; Kind = 'substitution' }) }
        $target.Clear()
    }

    return [pscustomobject]@{ Target = $target.ToArray(); Unresolvable = $unresolvable.ToArray(); Uncovered = $uncovered.ToArray() }
}
