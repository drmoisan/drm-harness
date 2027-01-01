<#
.SYNOPSIS
    Pure Bash write-target extraction of the UX write boundary (issue #1327).

.DESCRIPTION
    Functions-only file, dot-sourced by enforce-ux-write-boundary.ps1 on each runtime. It imports
    nothing, performs no I/O, and reads no environment variable. The entry file passes the segment
    records of the shared command scanner (Read-CommandLineSegment of hook-command-scanner.ps1), the
    envelope cwd, and the user profile path. The copies under .claude/hooks, .codex/hooks, and both
    bundles are byte-identical.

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
    Compatible with PowerShell 7+. Tokens arrive with quotes removed, so a quoted operand that is
    exactly a redirection operator is read as that operator. A redirection operator is located in
    the scan text of the segment record (TokenText and MaskedText), so an operator written with no
    space around it (echo a>b) is read as the spaced form is, and a > in a quoted span or after a
    backslash is not an operator. A record without scan text fails closed: a > inside one of its
    tokens is unresolvable. The function calls ConvertTo-CommandLineToken of
    hook-command-scanner.ps1, which every caller loads before this file.
#>

$script:UxWriteBoundaryCommandPrefixWord = @('sudo', 'command', 'nohup', 'time', 'env')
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

function Get-UxWriteBoundaryCommandTarget {
    <#
    .SYNOPSIS
        Return the write targets, the unresolvable operands, and the uncovered forms of one Bash command.
    .PARAMETER Segment
        The segment records of Read-CommandLineSegment for the command, in source order.
    .PARAMETER Cwd
        The envelope cwd, the base of a relative operand.
    .PARAMETER ProfilePath
        The user profile path, the base of an operand that starts with ~/.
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
        [AllowNull()] [AllowEmptyString()] [string] $ProfilePath
    )

    $target = [System.Collections.Generic.List[object]]::new()
    $unresolvable = [System.Collections.Generic.List[object]]::new()
    $uncovered = [System.Collections.Generic.List[object]]::new()
    $afterDirectoryChange = $false

    foreach ($record in @($Segment)) {
        if ($null -eq $record) { continue }
        $token = [System.Collections.Generic.List[string]]::new()
        $scan = $record.PSObject.Properties['TokenText']
        $mask = $record.PSObject.Properties['MaskedText']
        if ($null -ne $scan -and $null -ne $mask -and $scan.Value -is [string] -and $mask.Value -is [string] -and $scan.Value.Length -eq $mask.Value.Length) {
            # A live operator is a run of one or two > in the masked text outside a backslash pair.
            # It is set apart by spaces, so an attached operator is tokenized as the spaced form is.
            $text = [string] $scan.Value
            $masked = [string] $mask.Value
            $spaced = [System.Text.StringBuilder]::new()
            for ($position = 0; $position -lt $masked.Length; $position++) {
                if ($masked[$position] -ceq '\' -and $position + 1 -lt $masked.Length) { [void] $spaced.Append($text, $position, 2); $position++; continue }
                if ($masked[$position] -cne '>') { [void] $spaced.Append($text[$position]); continue }
                # A file descriptor number or one & before the operator belongs to it.
                $before = $position - 1
                if ($before -ge 0 -and $text[$before] -ceq '&') { $before-- } else { while ($before -ge 0 -and '0123456789'.Contains($text[$before])) { $before-- } }
                if ($before -ge 0 -and -not [char]::IsWhiteSpace($text[$before])) { [void] $spaced.Append(' ') }
                [void] $spaced.Append('>')
                if ($position + 1 -lt $masked.Length -and $masked[$position + 1] -ceq '>') { [void] $spaced.Append('>'); $position++ }
                if ($position + 1 -lt $masked.Length -and -not [char]::IsWhiteSpace($text[$position + 1])) { [void] $spaced.Append(' ') }
            }
            foreach ($item in @(ConvertTo-CommandLineToken -Segment $spaced.ToString())) { if (-not [string]::IsNullOrEmpty([string] $item)) { $token.Add([string] $item) } }
        } else {
            # No scan text: the quote state of a > inside a token is unknown, so it fails closed.
            foreach ($item in @($record.Tokens)) { if (-not [string]::IsNullOrEmpty([string] $item)) { $token.Add([string] $item) } }
            if (@($token | Where-Object { ($_ -creplace '^(?:[0-9]*|&)>{1,2}', '').Contains('>') }).Count -gt 0) {
                $unresolvable.Add([pscustomobject]@{ Operand = ''; Command = 'redirection'; Kind = 'substitution' })
            }
        }
        # Skip VAR=value prefixes and the prefix words that run the command that follows them.
        $start = 0
        while ($start -lt $token.Count -and ($token[$start] -cmatch '^[A-Za-z_][A-Za-z0-9_]*=' -or $script:UxWriteBoundaryCommandPrefixWord -ccontains $token[$start])) { $start++ }
        $rawWord = if ($start -lt $token.Count) { $token[$start] } else { '' }
        $word = Get-UxWriteBoundaryCommandLeaf -Word $rawWord
        $opaque = [bool] $record.Unbalanced -or [bool] $record.HasLiveSubstitution
        $openEnded = @('$(', '`', '{', '(') -ccontains [string] $record.Delimiter

        # Redirections: the operator and its operand are removed from the argument list.
        $argument = [System.Collections.Generic.List[string]]::new()
        $redirect = [System.Collections.Generic.List[string]]::new()
        $pendingRedirect = $false
        for ($index = $start; $index -lt $token.Count; $index++) {
            $item = $token[$index]
            if ($pendingRedirect) { $redirect.Add($item); $pendingRedirect = $false; continue }
            # An operator token starts with > or >>, after an optional file descriptor number or &.
            if ($item -cmatch '^(?:[0-9]*|&)>{1,2}(?<rest>\S*)$') {
                $rest = $Matches['rest']
                if ($rest.StartsWith('&', [System.StringComparison]::Ordinal)) { continue }
                if ($rest.Length -gt 0) { $redirect.Add($rest) } else { $pendingRedirect = $true }
                continue
            }
            if ($index -gt $start) { $argument.Add($item) }
        }
        if ($pendingRedirect -and [string] $record.Delimiter -cne '&') {
            # The operand is not in this segment (a substitution, a group, or the >| form).
            $unresolvable.Add([pscustomobject]@{ Operand = ''; Command = 'redirection'; Kind = 'substitution' })
        }
        foreach ($operand in $redirect) {
            $resolved = Resolve-UxWriteBoundaryCommandOperand -Operand $operand -Cwd $Cwd -ProfilePath $ProfilePath -AfterDirectoryChange $afterDirectoryChange
            if ($opaque -or $null -ne $resolved.Kind) {
                $unresolvable.Add([pscustomobject]@{ Operand = $operand; Command = 'redirection'; Kind = if ($opaque) { 'substitution' } else { $resolved.Kind } })
            } else {
                $target.Add([pscustomobject]@{ Operand = $operand; Path = $resolved.Path; Command = 'redirection'; DirectoryCandidate = $false })
            }
        }

        if (@('cd', 'pushd', 'popd') -ccontains $word) { $afterDirectoryChange = $true; continue }

        $form = Get-UxWriteBoundaryCommandUncoveredForm -Word $word -RawWord $rawWord -Argument $argument.ToArray()
        if ($null -ne $form) {
            $uncovered.Add([pscustomobject]@{ Form = $form; Command = $word; Text = ([string] $record.RawText).Trim() })
            continue
        }
        if (-not $script:UxWriteBoundaryCommandValueOption.ContainsKey($word)) { continue }

        if ($word -ceq 'sed') {
            $inPlace = @($argument | Where-Object { $_ -cmatch '^(-i|--in-place)' -or $_ -cmatch '^-[A-Za-z]*i[A-Za-z]*$' }).Count -gt 0
            if (-not $inPlace) { continue }
        }
        $operandList = @(Get-UxWriteBoundaryCommandOperand -Argument $argument.ToArray() -ValueOption $script:UxWriteBoundaryCommandValueOption[$word])
        if ($word -ceq 'sed') {
            $scriptByOption = @($argument | Where-Object { @('-e', '-f', '--expression', '--file') -ccontains $_ }).Count -gt 0
            if (-not $scriptByOption -and $operandList.Count -gt 0) { $operandList = @($operandList | Select-Object -Skip 1) }
        }
        if ($word -ceq 'cp') {
            $targetDirectory = $null
            for ($index = 0; $index -lt $argument.Count - 1; $index++) {
                if (@('-t', '--target-directory') -ccontains $argument[$index]) { $targetDirectory = $argument[$index + 1] }
            }
            if ($null -ne $targetDirectory) { $operandList = @($targetDirectory) }
            elseif ($operandList.Count -ge 2) { $operandList = @($operandList[$operandList.Count - 1]) }
            else { $operandList = @() }
        }
        if ($opaque -or $openEnded) {
            $unresolvable.Add([pscustomobject]@{ Operand = ''; Command = $word; Kind = 'substitution' })
        }
        $directoryCandidate = @('mkdir', 'rm', 'cp', 'mv') -ccontains $word
        foreach ($operand in $operandList) {
            $resolved = Resolve-UxWriteBoundaryCommandOperand -Operand $operand -Cwd $Cwd -ProfilePath $ProfilePath -AfterDirectoryChange $afterDirectoryChange
            if ($opaque -or $openEnded -or $null -ne $resolved.Kind) {
                # An operand beside a substitution, a group, or a brace expansion is not a literal target.
                $unresolvable.Add([pscustomobject]@{ Operand = $operand; Command = $word; Kind = if ($null -ne $resolved.Kind) { $resolved.Kind } else { 'substitution' } })
            } else {
                $target.Add([pscustomobject]@{ Operand = $operand; Path = $resolved.Path; Command = $word; DirectoryCandidate = $directoryCandidate })
            }
        }
    }

    return [pscustomobject]@{ Target = $target.ToArray(); Unresolvable = $unresolvable.ToArray(); Uncovered = $uncovered.ToArray() }
}
