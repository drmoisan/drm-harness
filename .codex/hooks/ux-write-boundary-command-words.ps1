<#
.SYNOPSIS
    Word lists and pure word helpers of the Bash write-target extraction of the UX write boundary (issue #1385).

.DESCRIPTION
    Functions-only file, dot-sourced by enforce-ux-write-boundary.ps1 on each runtime directly before
    ux-write-boundary-command.ps1, whose functions call it. It imports nothing, dot-sources nothing,
    performs no I/O, and reads no environment variable. The copies under .claude/hooks, .codex/hooks,
    and both bundles are byte-identical.

    The file holds the prefix words with their options, the reserved words, the shells, the
    interpreters, the script suffixes, and the modelled write commands with the options that take the
    next token as their value. Its functions return the file name part of a command word, the
    absolute path of an operand, the operands of a modelled command, the name of an uncovered form,
    and the place of the command word after the prefix words.

    Operand resolution: a relative literal operand resolves against the envelope cwd and an absolute
    one is kept. A leading ~/ expands through the profile path. An operand with a variable, a
    substitution, or a glob, and a relative operand after a cd in the same command, are
    unresolvable. The operand of an output redirection is resolved by the same function.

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

    The options of a prefix word (env, sudo, time, command, nohup, exec, nice, builtin) are consumed
    from a table. A directory option (env -C, sudo -D, and their --chdir forms) makes a
    relative operand of the same segment unresolvable. An option that the table does not hold
    before a modelled command word, and every env split-string option, is unresolvable, so the
    call is denied while a run is active, until all four gates are approved (issue #1386).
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
    return $Word.Substring($Word.LastIndexOf('/') + 1)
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

    $kind = $path = $null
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

    $operand = [System.Collections.Generic.List[string]]::new(); $optionsEnded = $false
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
    .DESCRIPTION
        Word is the effective command word as its file name part, RawWord is that word as written,
        and Argument holds the tokens after it.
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
        foreach ($token in $Argument) { if ($script:UxWriteBoundaryCommandInlineFlag -ccontains $token) { return 'inline-program' } }
        foreach ($token in $Argument) { if (-not $token.StartsWith('-', [System.StringComparison]::Ordinal)) { return 'script-file' } }
        return $null
    }
    if ($Word -ceq 'source' -or $Word -ceq '.') { return 'script-file' }
    foreach ($suffix in $script:UxWriteBoundaryCommandScriptSuffix) {
        if ($RawWord.Contains('/') -and $RawWord.EndsWith($suffix, [System.StringComparison]::Ordinal)) { return 'script-file' }
    }
    if ($Word -ceq 'xargs') { return 'xargs' }
    if ($Word -ceq 'find') {
        foreach ($token in $Argument) { if (@('-exec', '-execdir', '-ok', '-okdir') -ccontains $token) { return 'find-exec' } }
        return $null
    }
    if ($Word -ceq 'git') {
        # The subcommand is the first token that is not an option; -C and -c take a value.
        for ($index = 0; $index -lt $Argument.Length; $index++) {
            $token = $Argument[$index]
            if (@('-C', '-c', '--git-dir', '--work-tree') -ccontains $token) { $index++; continue }
            if ($token.StartsWith('-', [System.StringComparison]::Ordinal)) { continue }
            if ($token -ceq 'checkout' -or $token -ceq 'apply') { return "git-$token" }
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
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [string[]] $Token, [switch] $FailClosed)

    $index = 0; $directory = $false
    while ($index -lt $Token.Length) {
        # A backslash in the word at the command position is removed before the word is compared.
        $word = $Token[$index].Replace('\', '')
        if ($script:UxWriteBoundaryCommandReservedWord -ccontains $word) { $index++; continue }
        # Rule Q (a) and (b): a word of $NAME forms, a subscripted name, and a word that holds ]= are consumed.
        $blind = $FailClosed -and $word -cmatch '^(?:\$(?:[A-Za-z_][A-Za-z0-9_]*|[?$!@*0-9])?)+\z|^[A-Za-z_][A-Za-z0-9_]*\[|\]\+?='
        if ($blind -or $word -cmatch '^[A-Za-z_][A-Za-z0-9_]*(?:\[[^\]]*\])?\+?=') { $index++; continue }
        # A prefix word is compared by its file name part (env for /usr/bin/env), as the command word is.
        $word = Get-UxWriteBoundaryCommandLeaf -Word $word
        if ($script:UxWriteBoundaryCommandPrefixWord -cnotcontains $word) { break }
        $table = $script:UxWriteBoundaryCommandPrefixOption[$word]; $index++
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
