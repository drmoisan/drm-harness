<#
.SYNOPSIS
    Scope predicate, pull-request selector reader, and one-merge rule for the epic merge gate
    (issues #952 and #1367).
.DESCRIPTION
    Dot-sourced by enforce-epic-merge-gate.ps1 on both runtimes; this file is byte-identical in
    .claude/hooks and .codex/hooks. Under a merge queue every gh pr merge spelling (--merge, -m,
    --squash, -s, --rebase, -r, --auto, --admin, or no method flag) adds the pull request to the
    queue, and the gh api mutations enqueuePullRequest, enablePullRequestAutoMerge, and
    mergePullRequest and the REST pulls/<n>/merge endpoint also reach the base branch. All of
    them are in scope. A gh pr merge whose only action flag is --disable-auto is out of scope.

    Issue #1367: the gate resolves one pull-request number for one command text, so
    Get-EpicMergeGateMultipleActionDecision denies a text that holds more than one merge or enqueue
    action, and a text in scope whose merge cannot be read.

    Pure string logic only: no disk, process, network, clock, or environment access. The file
    dot-sources and imports nothing; it consumes Get-CommandLineInvocation and
    Get-CommandLineStructuralMatch, which the gate loads from hook-command-invocation.ps1 first.

    Known limitation (issue #952 code review CR-5): the gh api scope reads the command text
    only. A GraphQL mutation supplied from a file (gh api graphql -F query=@mutation.graphql,
    or gh api --input payload.json) is not visible to this text-based scope and is not gated.
#>

# gh pr merge flags that perform or schedule a merge. Any of them keeps a command in scope even
# when it also carries --disable-auto.
$script:EpicMergeGateActionFlags = @('--merge', '-m', '--squash', '-s', '--rebase', '-r', '--auto', '--admin')

# gh pr merge flags, including the inherited --repo, that consume the following token as a value.
$script:EpicMergeGateValueFlags = @('-b', '--body', '-F', '--body-file', '-t', '--subject', '-A', '--author-email', '--match-head-commit', '-R', '--repo')

# GraphQL mutations that merge, enqueue, or schedule the merge of a pull request.
$script:EpicMergeGateMutationNames = @('enqueuePullRequest', 'enablePullRequestAutoMerge', 'mergePullRequest')

# A mutation field of a GraphQL document: a mutation name before '('. The name that follows the word
# mutation is the operation name and is not a field.
$script:EpicMergeGateMutationFieldPattern = '(?i)(?<!\bmutation\s+)\b(?:' + ($script:EpicMergeGateMutationNames -join '|') + ')[\s,]*\('

# The written words of one merge action, counted in text that the reader cannot read in full.
$script:EpicMergeGateActionWordPattern = '(?i)(?<![\w-])pr(?:\s+-\S+(?:\s+(?!-|merge\b)\S+)?)*\s+merge(?![\w-])|pulls/\d+/merge(?![\w-])|' + $script:EpicMergeGateMutationFieldPattern

# The REST merge endpoint path; group 1 is the pull-request number.
$script:EpicMergeGateRestMergePattern = '(?:^|/)pulls/(\d+)/merge(?:$|[^\w-])'

function Get-EpicMergeGateFlagName {
    <#
    .SYNOPSIS
        Return the flag name of a dash-led token without any '=value' suffix.
    .OUTPUTS
        System.String
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)][AllowEmptyString()][string] $Token)

    $split = $Token.IndexOf('=')
    if ($split -gt 0) { return $Token.Substring(0, $split) }
    return $Token
}

function ConvertFrom-EpicMergeGateSelector {
    <#
    .SYNOPSIS
        Convert a gh pr merge selector to a pull-request number, or $null.
    .DESCRIPTION
        Accepts an all-digit selector or a URL whose path ends in /pull/<n>. A branch-name
        selector carries no number and yields $null.
    .OUTPUTS
        System.Nullable[int]
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param([Parameter(Mandatory)][AllowEmptyString()][string] $Selector)

    $digits = $null
    if ($Selector -match '^\d+$') {
        $digits = $Selector
    } elseif ($Selector -match '/pull/(\d+)/?(?:[?#].*)?$') {
        $digits = $Matches[1]
    }
    $number = 0
    if ($null -ne $digits -and [int]::TryParse($digits, [ref] $number)) { return $number }
    return $null
}

function Test-EpicMergeGateDisableAutoOnly {
    <#
    .SYNOPSIS
        Report whether a Structural gh pr merge match carries --disable-auto and no action flag.
    .OUTPUTS
        System.Boolean
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory)][pscustomobject] $Match)

    $tokens = [string[]]@($Match.Segment.Tokens)
    $hasDisableAuto = $false
    for ($index = $Match.OperandIndex; $index -lt $tokens.Count; $index++) {
        $name = Get-EpicMergeGateFlagName -Token $tokens[$index]
        if ($script:EpicMergeGateActionFlags -ccontains $name) { return $false }
        if ($name -ceq '--disable-auto') { $hasDisableAuto = $true }
    }
    return $hasDisableAuto
}

function Test-EpicMergeGateApiMutationText {
    <#
    .SYNOPSIS
        Report whether gh api text names a merge or enqueue mutation or the REST merge endpoint.
    .OUTPUTS
        System.Boolean
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string] $Text)

    if ([string]::IsNullOrEmpty($Text)) { return $false }
    foreach ($name in $script:EpicMergeGateMutationNames) {
        if ($Text.IndexOf($name, [System.StringComparison]::OrdinalIgnoreCase) -ge 0) { return $true }
    }
    return [regex]::IsMatch($Text, $script:EpicMergeGateRestMergePattern)
}

function Test-EpicMergeGateCommandInScope {
    <#
    .SYNOPSIS
        Report whether a command line is a gated merge or enqueue action (issue #952).
    .DESCRIPTION
        True for any gh pr merge match, Structural or Indeterminate, unless the match is Structural
        and its only action flag is --disable-auto; true for any gh api match whose tokens name a
        merge or enqueue mutation or a pulls/<n>/merge path. Text that only mentions these words
        produces no match and stays out of scope. An Indeterminate gh pr merge match stays in scope
        (fail closed).
    .OUTPUTS
        System.Boolean
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string] $CommandText)

    foreach ($match in @(Get-CommandLineInvocation -CommandText $CommandText -CommandWord 'gh' -SubcommandPath @('pr', 'merge'))) {
        if ($match.Status -ne 'Structural' -or -not (Test-EpicMergeGateDisableAutoOnly -Match $match)) { return $true }
    }
    foreach ($match in @(Get-CommandLineInvocation -CommandText $CommandText -CommandWord 'gh' -SubcommandPath @('api'))) {
        if (Test-EpicMergeGateApiMutationText -Text (@($match.Segment.Tokens) -join ' ')) { return $true }
    }
    return $false
}

function Get-EpicMergeGateSelectorPrNumber {
    <#
    .SYNOPSIS
        Resolve the pull-request number of a gated merge or enqueue command, or $null.
    .DESCRIPTION
        For gh pr merge, only the first Structural match is read. Value flags are skipped with
        their values, other flags are skipped, an equals-joined --merge=<digits> yields its
        digits (an equals-joined value that is not a number is skipped like any other flag),
        and the first non-flag token (or the token after a bare '--') is the selector.
        For gh api, the number comes from a pulls/<n>/merge token. Any other command yields
        $null, which the gate handles through its no-number branches.
    .OUTPUTS
        System.Nullable[int]
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param([Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string] $CommandText)

    $match = Get-CommandLineStructuralMatch -CommandText $CommandText -CommandWord 'gh' -SubcommandPath @('pr', 'merge')
    if ($null -ne $match) {
        $tokens = [string[]]@($match.Segment.Tokens)
        $index = $match.OperandIndex
        while ($index -lt $tokens.Count) {
            $token = $tokens[$index]
            if ($token -ceq '--') {
                if ($index + 1 -lt $tokens.Count) { return ConvertFrom-EpicMergeGateSelector -Selector $tokens[$index + 1] }
                return $null
            }
            if ($token.StartsWith('-') -and $token.Length -gt 1) {
                $name = Get-EpicMergeGateFlagName -Token $token
                if ($name -ceq '--merge' -and $token.Length -gt $name.Length) {
                    $equalsNumber = ConvertFrom-EpicMergeGateSelector -Selector $token.Substring($name.Length + 1)
                    if ($null -ne $equalsNumber) { return $equalsNumber }
                }
                $index += if ($script:EpicMergeGateValueFlags -ccontains $token) { 2 } else { 1 }
                continue
            }
            return ConvertFrom-EpicMergeGateSelector -Selector $token
        }
        return $null
    }

    foreach ($apiMatch in @(Get-CommandLineInvocation -CommandText $CommandText -CommandWord 'gh' -SubcommandPath @('api'))) {
        foreach ($token in @($apiMatch.Segment.Tokens)) {
            $rest = [regex]::Match([string]$token, $script:EpicMergeGateRestMergePattern)
            $number = 0
            if ($rest.Success -and [int]::TryParse($rest.Groups[1].Value, [ref] $number)) { return $number }
        }
    }
    return $null
}

function Get-EpicMergeGateActionCount {
    <#
    .SYNOPSIS
        Count the merge and enqueue actions of one reading of a command text (issue #1367).
    .DESCRIPTION
        Counts each Structural gh pr merge match, whatever its flags; each Structural gh api match
        that names the REST merge endpoint; and each mutation field of a Structural gh api match, at
        least one for a match that names a mutation. When a match is not Structural, the written
        merge words of the text are counted too, and the larger count is used.
    .OUTPUTS
        System.Collections.Specialized.OrderedDictionary with Count, and Unread, which is $true when
        a match is not Structural and no Structural action exists.
    #>
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param([Parameter(Mandatory)][AllowEmptyString()][string] $CommandText)

    $count = 0
    $unresolved = $false
    foreach ($match in @(Get-CommandLineInvocation -CommandText $CommandText -CommandWord 'gh' -SubcommandPath @('pr', 'merge'))) {
        if ($match.Status -eq 'Structural') { $count++ } else { $unresolved = $true }
    }
    foreach ($match in @(Get-CommandLineInvocation -CommandText $CommandText -CommandWord 'gh' -SubcommandPath @('api'))) {
        $tokens = @($match.Segment.Tokens) -join ' '
        if ($match.Status -ne 'Structural') {
            $unresolved = $true
        } elseif (Test-EpicMergeGateApiMutationText -Text $tokens) {
            $count += [Math]::Max(1, [regex]::Matches($tokens, $script:EpicMergeGateMutationFieldPattern).Count)
        }
    }
    $unread = $unresolved -and $count -eq 0
    if ($unresolved) {
        $written = [regex]::Matches(($CommandText -replace '[\\"'']', ''), $script:EpicMergeGateActionWordPattern).Count
        $count = [Math]::Max($count, $written)
    }
    return [ordered]@{ Count = $count; Unread = $unread }
}

function Get-EpicMergeGateMultipleActionDecision {
    <#
    .SYNOPSIS
        Deny a text with more than one merge action, or with a merge that cannot be read (issue #1367).
    .DESCRIPTION
        The count is the largest over three readings of the line breaks: the text as the reader
        reads it; every backslash run before a break read as a break; and LF read by parity with
        every CRLF read as a break. A text is in scope when any reading is in scope, so a join can
        neither hide a merge nor bring a merge under the evidence of another pull request.
    .PARAMETER CommandText
        The Bash command text.
    .OUTPUTS
        System.Collections.Specialized.OrderedDictionary with Denied and Reason.
    #>
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param([Parameter(Mandatory)][AllowEmptyString()][AllowNull()][string] $CommandText)

    $source = [string]$CommandText
    $breakKept = [regex]::Replace($source, '\\+\r?\n', "`n")
    $parity = [regex]::Replace($source, '\\+\r\n', "`n")
    $parity = [regex]::Replace($parity, '(?<!\\)((?:\\\\)*)\\\n', '$1 ')
    $parity = [regex]::Replace($parity, '\\+\n', "`n")

    $inScope = Test-EpicMergeGateCommandInScope -CommandText $source
    $action = Get-EpicMergeGateActionCount -CommandText $source
    if ($inScope -and $action.Unread -and $null -eq (Get-EpicMergeGateSelectorPrNumber -CommandText $source)) {
        return [ordered]@{ Denied = $true; Reason = 'EPIC_MERGE_GATE_BLOCKED: EPIC_MERGE_GATE_UNREADABLE_ACTION: the command text holds a merge or enqueue action that the gate cannot read, so no pull request can be bound to it. Write the merge plainly, as gh pr merge <number> with its flags, without a variable as the command word or an unbalanced quote, and submit it as its own command.' }
    }
    $most = $action.Count
    foreach ($reading in $breakKept, $parity) {
        if ([string]::Equals($reading, $source, [System.StringComparison]::Ordinal)) { continue }
        if (Test-EpicMergeGateCommandInScope -CommandText $reading) { $inScope = $true }
        $most = [Math]::Max($most, (Get-EpicMergeGateActionCount -CommandText $reading).Count)
    }
    if ($inScope -and $most -gt 1) {
        return [ordered]@{ Denied = $true; Reason = "EPIC_MERGE_GATE_BLOCKED: EPIC_MERGE_GATE_MULTIPLE_ACTIONS: the command text holds $most merge or enqueue actions, counting --disable-auto commands, and the gate proves one pull request for each command; each merge must be its own command. Submit each merge in a separate call." }
    }
    return [ordered]@{ Denied = $false; Reason = $null }
}
