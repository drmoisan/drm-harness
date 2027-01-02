<#
.SYNOPSIS
    Hook-reference helpers for the epic-state isolation guard (issue #935).

.DESCRIPTION
    Holds the functions that decide whether a suite's dot-source or other command loads a
    hook script. This file is dot-sourced from the top of EpicStateIsolation.Helpers.ps1 and
    calls one helper defined there (Get-EpicStateIsolationElementText) at run time.

    Nodes are read through the syntax index of EpicStateIsolation.SyntaxIndex.Helpers.ps1, which this
    file dot-sources (issue #1307). The binding table, the hooks-root texts, and the reference records of
    a tree are computed once and kept in the index entry of its root, so -SuiteAst is the root of the
    tree that holds -Node. Apart from these memos every function is pure. No function creates a file, runs a process, or reads gitignored
    state. This file is not mirrored under extensions/drm-harness/resources/.
#>
. (Join-Path $PSScriptRoot 'EpicStateIsolation.SyntaxIndex.Helpers.ps1')

function Get-EpicStateIsolationPattern {
    # Pure (issue #935, CR-N2): the shared regular-expression patterns of the hook-reference helpers.
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [ValidateSet('HookLiteral', 'Leaf', 'HooksRoot', 'ExpandableLeaf')] [string] $Name
    )
    switch ($Name) {
        'HookLiteral' { '(?<![A-Za-z0-9_-])hooks/(?<name>[A-Za-z0-9._-]+\.ps1)' }
        'Leaf' { '^(?!.*\.Tests\.ps1$)[A-Za-z0-9._-]+\.ps1$' }
        'HooksRoot' { '(^|[\\/])hooks[\\/]?$' }
        'ExpandableLeaf' { '^\$(?:\{(?<var>[A-Za-z_][A-Za-z0-9_]*(:[A-Za-z_][A-Za-z0-9_]*)?)\}|(?<var>[A-Za-z_][A-Za-z0-9_]*(:[A-Za-z_][A-Za-z0-9_]*)?))[\\/](?<leaf>[^\\/]+)$' }
    }
}

function Get-EpicStateIsolationStringNode {
    # Deterministic (issue #935, CR-N2): the string-constant and expandable-string nodes under Node, in FindAll order.
    [CmdletBinding()]
    [OutputType([System.Management.Automation.Language.Ast])]
    param(
        [Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $Node,
        [bool] $SearchNestedScriptBlock = $true
    )
    (Get-EpicStateSyntaxNode -Node $Node -Kind String -SearchNestedScriptBlock $SearchNestedScriptBlock)
}

function Test-EpicStateIsolationSeparateValue {
    # Pure (issue #935, CR-N3): true when the element at Index is a value-taking parameter written without an
    # attached argument and the next element is its value.
    # The list includes the value-taking common parameters (issue #935, CR-R1). An abbreviated parameter name, such as
    # -WorkingDir, is not matched, so its value is still scanned (report-only, D3).
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]] $Element,
        [Parameter(Mandatory)] [int] $Index
    )
    $valueParameter = @(
        'Alias', 'ArgumentList', 'Assembly', 'Cmdlet', 'Credential', 'Environment', 'FullyQualifiedName', 'Function',
        'MaximumVersion', 'MinimumVersion', 'Prefix', 'RedirectStandardError', 'RedirectStandardInput',
        'RedirectStandardOutput', 'RequiredVersion', 'Scope', 'Variable', 'Verb', 'WindowStyle', 'WorkingDirectory',
        'ErrorAction', 'ErrorVariable', 'InformationAction', 'InformationVariable', 'OutBuffer', 'OutVariable',
        'PipelineVariable', 'ProgressAction', 'WarningAction', 'WarningVariable'
    )
    $parameter = $Element[$Index]
    if ($parameter -isnot [System.Management.Automation.Language.CommandParameterAst]) { return $false }
    if ($null -ne $parameter.Argument -or $valueParameter -notcontains $parameter.ParameterName) { return $false }
    if (($Index + 1) -ge $Element.Count) { return $false }
    return ($Element[$Index + 1] -isnot [System.Management.Automation.Language.CommandParameterAst])
}

function Test-EpicStateIsolationExcludedHookName {
    # Pure (issue #935, CR-R2): true when a hooks/<name>.ps1 match names an EpicStateIsolation helper file or a test file.
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [string] $Name
    )
    return ($Name.StartsWith('EpicStateIsolation.', [System.StringComparison]::Ordinal) -or
        $Name.EndsWith('.Tests.ps1', [System.StringComparison]::Ordinal))
}

function Get-EpicStateIsolationJoinPathCommand {
    # Deterministic (issue #935, CR-R2): the Join-Path command nodes under Node, in FindAll order.
    [CmdletBinding()]
    [OutputType([System.Management.Automation.Language.CommandAst])]
    param(
        [Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $Node,
        [bool] $SearchNestedScriptBlock = $true
    )
    (Get-EpicStateSyntaxNode -Node $Node -Kind 'Command:Join-Path' -SearchNestedScriptBlock $SearchNestedScriptBlock)
}

function Get-EpicStateIsolationVariableNode {
    # Deterministic (issue #935, CR-R2): the variable-expression nodes under Node, in FindAll order.
    [CmdletBinding()]
    [OutputType([System.Management.Automation.Language.VariableExpressionAst])]
    param(
        [Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $Node,
        [bool] $SearchNestedScriptBlock = $true
    )
    (Get-EpicStateSyntaxNode -Node $Node -Kind Variable -SearchNestedScriptBlock $SearchNestedScriptBlock)
}

function Get-EpicStateIsolationHookLiteralName {
    # Pure (issue #1307): the hook names that the hooks/<name>.ps1 matches of each text give, in order, other
    # than the EpicStateIsolation helper files and other than a test file path.
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [AllowEmptyString()] [string[]] $Text)
    $pattern = Get-EpicStateIsolationPattern -Name HookLiteral
    foreach ($value in $Text -cmatch $pattern) {
        foreach ($match in [regex]::Matches($value, $pattern)) {
            $name = $match.Groups['name'].Value
            if (-not (Test-EpicStateIsolationExcludedHookName -Name $name)) { $name }
        }
    }
}

function Test-EpicStateIsolationHookLiteral {
    # Deterministic: true when an AST holds a string literal that names a hook script, hooks/<name>.ps1,
    # other than the EpicStateIsolation helper files and other than a test file path.
    [OutputType([bool])]
    param([AllowNull()] [System.Management.Automation.Language.Ast] $Node)
    if ($null -eq $Node) { return $false }
    return @(Get-EpicStateIsolationHookLiteralName -Text (Get-EpicStateSyntaxValue -Node $Node)).Count -gt 0
}

function Get-EpicStateIsolationVariableKey {
    # Pure: a variable name without its scope qualifier, lower-cased, for binding comparison.
    [OutputType([string])]
    param([Parameter(Mandatory)] [string] $UserPath)
    $separator = $UserPath.IndexOf(':')
    $name = if ($separator -ge 0) { $UserPath.Substring($separator + 1) } else { $UserPath }
    return $name.ToLowerInvariant()
}

function Get-EpicStateIsolationBindingTable {
    <#
        Deterministic (issue #1307): the expressions that the suite binds to each variable key, by
        assignment first and by hashtable entry second (the -ForEach data shape), each in source order.
        The table is built once per tree, and its keys are compared as -eq compares strings.
    #>
    [CmdletBinding()]
    [OutputType([System.Collections.Generic.Dictionary[string, object]])]
    param([Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $SuiteAst)
    $entry = Get-EpicStateSyntaxIndex -Node $SuiteAst
    if ($entry.ContainsKey('BindingTable')) { return $entry['BindingTable'] }
    $table = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::InvariantCultureIgnoreCase)
    $known = $null
    foreach ($assignment in (Get-EpicStateSyntaxNode -Node $SuiteAst -Kind Assignment)) {
        $left = $assignment.Left
        if ($left -is [System.Management.Automation.Language.ConvertExpressionAst]) { $left = $left.Child }
        if ($left -isnot [System.Management.Automation.Language.VariableExpressionAst]) { continue }
        $key = Get-EpicStateIsolationVariableKey -UserPath $left.VariablePath.UserPath
        if (-not $table.TryGetValue($key, [ref] $known)) { $table[$key] = $known = [System.Collections.Generic.List[object]]::new() }
        $known.Add($assignment.Right)
    }
    foreach ($hashtable in (Get-EpicStateSyntaxNode -Node $SuiteAst -Kind Hashtable)) {
        foreach ($pair in $hashtable.KeyValuePairs) {
            $keyText = Get-EpicStateIsolationElementText -Element $pair.Item1
            if ($null -eq $keyText) { continue }
            $key = $keyText.ToLowerInvariant()
            if (-not $table.TryGetValue($key, [ref] $known)) { $table[$key] = $known = [System.Collections.Generic.List[object]]::new() }
            $known.Add($pair.Item2)
        }
    }
    $entry['BindingTable'] = $table
    return $table
}

function Get-EpicStateIsolationVariableBinding {
    # Deterministic: the expressions the suite binds to the named variable, by assignment or by a hashtable
    # entry with the same key name (the -ForEach data shape), from the binding table of the suite (issue #935).
    [CmdletBinding()]
    [OutputType([System.Management.Automation.Language.Ast])]
    param(
        [Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $SuiteAst,
        [Parameter(Mandatory)] [string] $Key
    )
    $known = $null
    if ((Get-EpicStateIsolationBindingTable -SuiteAst $SuiteAst).TryGetValue($Key, [ref] $known)) { $known }
}

function Get-EpicStateIsolationHooksRootText {
    # Deterministic (issue #1307): the first bound string of a variable key whose value ends with a hooks path
    # segment, or $null. One level of indirection. Computed once per tree and key.
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $SuiteAst,
        [Parameter(Mandatory)] [string] $Key
    )
    $entry = Get-EpicStateSyntaxIndex -Node $SuiteAst
    $name = "HooksRoot|$Key"
    if (-not $entry.ContainsKey($name)) {
        $entry[$name] = $null
        foreach ($bound in @(Get-EpicStateIsolationVariableBinding -SuiteAst $SuiteAst -Key $Key)) {
            $text = @((Get-EpicStateSyntaxValue -Node $bound) -cmatch (Get-EpicStateIsolationPattern -Name HooksRoot))
            if ($text.Count -gt 0) { $entry[$name] = $text[0]; break }
        }
    }
    return $entry[$name]
}

function Test-EpicStateIsolationHooksRootBinding {
    # Deterministic (issue #935, R1): true when the suite binds the variable (assignment or hashtable entry) to an
    # expression holding a string literal whose value ends with a hooks path segment.
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $SuiteAst,
        [Parameter(Mandatory)] [string] $Key
    )
    return -not [string]::IsNullOrEmpty((Get-EpicStateIsolationHooksRootText -SuiteAst $SuiteAst -Key $Key))
}

function Get-EpicStateIsolationJoinPathPart {
    # Pure: the Path, ChildPath, and AdditionalChildPath arguments of a Join-Path command, bound by name
    # or by position (Path, then ChildPath, then the remaining arguments as AdditionalChildPath).
    [CmdletBinding()]
    [OutputType([hashtable])]
    param([Parameter(Mandatory)] [System.Management.Automation.Language.CommandAst] $Command)
    $part = @{ Path = $null; ChildPath = $null; Additional = [System.Collections.Generic.List[object]]::new() }
    $positional = [System.Collections.Generic.List[object]]::new()
    $elements = $Command.CommandElements
    for ($index = 1; $index -lt $elements.Count; $index++) {
        $element = $elements[$index]
        if ($element -isnot [System.Management.Automation.Language.CommandParameterAst]) { $positional.Add($element); continue }
        if (@('Path', 'ChildPath', 'AdditionalChildPath') -notcontains $element.ParameterName) {
            if (Test-EpicStateIsolationSeparateValue -Element $elements -Index $index) { $index++ }
            continue
        }
        $value = $element.Argument
        if ($null -eq $value -and ($index + 1) -lt $elements.Count) { $index++; $value = $elements[$index] }
        if ($null -eq $value) { continue }
        if ($element.ParameterName -eq 'AdditionalChildPath') { $part.Additional.Add($value) } else { $part[$element.ParameterName] = $value }
    }
    foreach ($node in $positional) {
        if ($null -eq $part.Path) { $part.Path = $node } elseif ($null -eq $part.ChildPath) { $part.ChildPath = $node } else { $part.Additional.Add($node) }
    }
    return $part
}

function Get-EpicStateIsolationJoinPathSegment {
    # Pure: the literal value of each Join-Path segment in order (Path, ChildPath, then each
    # AdditionalChildPath element), an empty string for a segment that is not a string constant.
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [hashtable] $Part)
    $nodes = [System.Collections.Generic.List[object]]::new()
    foreach ($node in @($Part.Path, $Part.ChildPath) + @($Part.Additional)) {
        if ($node -is [System.Management.Automation.Language.ArrayLiteralAst]) { foreach ($item in $node.Elements) { $nodes.Add($item) } }
        elseif ($null -ne $node) { $nodes.Add($node) }
    }
    foreach ($node in $nodes) {
        if ($node -is [System.Management.Automation.Language.StringConstantExpressionAst]) { [string]$node.Value } else { [string]$null }
    }
}

function Test-EpicStateIsolationHookReference {
    <#
        Pure (issue #935, R1): true when the node holds (a) a hooks/<name>.ps1 literal; (b) an expandable
        string "$<var>/<name>.ps1" or "$<var>\<name>.ps1"; (c) Join-Path <expr> '<name>.ps1' (positional
        or -ChildPath); or (d) a Join-Path segment list ending in 'hooks', '<name>.ps1'. For (b) and (c)
        <var>, or a variable inside <expr>, must satisfy Test-EpicStateIsolationHooksRootBinding.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [AllowNull()] [System.Management.Automation.Language.Ast] $Node,
        [Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $SuiteAst
    )
    if ($null -eq $Node) { return $false }
    if (Test-EpicStateIsolationHookLiteral -Node $Node) { return $true }
    $leafPattern = Get-EpicStateIsolationPattern -Name Leaf
    $expandablePattern = Get-EpicStateIsolationPattern -Name ExpandableLeaf
    $hooksRootPattern = Get-EpicStateIsolationPattern -Name HooksRoot
    foreach ($value in (Get-EpicStateSyntaxValue -Node $Node -Kind Expandable) -cmatch $expandablePattern) {
        $match = [regex]::Match($value, $expandablePattern)
        if ($match.Groups['leaf'].Value -notmatch $leafPattern) { continue }
        if (Test-EpicStateIsolationHooksRootBinding -SuiteAst $SuiteAst -Key (Get-EpicStateIsolationVariableKey -UserPath $match.Groups['var'].Value)) { return $true }
    }
    foreach ($command in @(Get-EpicStateIsolationJoinPathCommand -Node $Node)) {
        $part = Get-EpicStateIsolationJoinPathPart -Command $command
        $segment = @(Get-EpicStateIsolationJoinPathSegment -Part $part)
        $count = $segment.Count
        if ($count -ge 2 -and [string]$segment[$count - 1] -match $leafPattern -and [regex]::IsMatch([string]$segment[$count - 2], $hooksRootPattern)) { return $true }
        $childIsLeaf = $part.ChildPath -is [System.Management.Automation.Language.StringConstantExpressionAst] -and [string]$part.ChildPath.Value -match $leafPattern
        if (-not $childIsLeaf -or $null -eq $part.Path -or $part.Additional.Count -gt 0) { continue }
        foreach ($variable in @(Get-EpicStateIsolationVariableNode -Node $part.Path)) {
            if (Test-EpicStateIsolationHooksRootBinding -SuiteAst $SuiteAst -Key (Get-EpicStateIsolationVariableKey -UserPath $variable.VariablePath.UserPath)) { return $true }
        }
    }
    return $false
}

function Get-EpicStateIsolationHookDotSource {
    <#
        Pure: the dot-source command that loads the hook. Order: (i) the dot-source that
        Test-EpicStateIsolationHookReference identifies (issue #935, R1); (ii) otherwise the dot-source
        whose argument references a variable that the suite binds to a hooks/<name>.ps1 literal or to
        an expression that Test-EpicStateIsolationHookReference identifies. The first in source order
        wins within a step. $null when no dot-source identifies the hook (issue #903, #737 F-2).
    #>
    [OutputType([System.Management.Automation.Language.CommandAst])]
    param(
        [AllowEmptyCollection()] [object[]] $DotSource,
        [Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $SuiteAst
    )
    $candidates = @($DotSource)
    if ($candidates.Count -eq 0) { return $null }
    foreach ($candidate in $candidates) {
        if (Test-EpicStateIsolationHookReference -Node $candidate -SuiteAst $SuiteAst) { return $candidate }
    }
    foreach ($candidate in $candidates) {
        foreach ($variable in @(Get-EpicStateIsolationVariableNode -Node $candidate)) {
            $key = Get-EpicStateIsolationVariableKey -UserPath $variable.VariablePath.UserPath
            foreach ($bound in @(Get-EpicStateIsolationVariableBinding -SuiteAst $SuiteAst -Key $key)) {
                if (Test-EpicStateIsolationHookReference -Node $bound -SuiteAst $SuiteAst) { return $candidate }
            }
        }
    }
    return $null
}

function Test-EpicStateIsolationHelperDotSource {
    # Pure (issue #935, R2): true when a dot-source is a test-helper load: its argument holds a string
    # literal whose leaf matches \.Helpers\.ps1$ and Test-EpicStateIsolationHookReference is false for it.
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [System.Management.Automation.Language.CommandAst] $Command,
        [Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $SuiteAst
    )
    if (Test-EpicStateIsolationHookReference -Node $Command -SuiteAst $SuiteAst) { return $false }
    foreach ($literal in @(Get-EpicStateIsolationStringNode -Node $Command)) {
        $leaf = @([string]$literal.Value -split '[\\/]')[-1]
        if ($leaf -cmatch '\.Helpers\.ps1$') { return $true }
    }
    return $false
}

function Get-EpicStateIsolationHookRoot {
    # Pure: '.claude/hooks' or '.codex/hooks' when the text names that root, otherwise $null.
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] [string] $Text)
    if ([string]::IsNullOrEmpty($Text)) { return $null }
    $normal = $Text.Replace([string][char]92, '/')
    foreach ($root in '.claude/hooks', '.codex/hooks') {
        if ([regex]::IsMatch($normal, '(^|/)' + [regex]::Escape($root) + '(/|$)')) { return $root }
    }
    return $null
}

function Get-EpicStateIsolationStringRecord {
    # Deterministic (issue #935, F-3): the hook-reference records of one string literal: the hooks/<name>.ps1
    # names it holds, then the "$<var>/<leaf>" form when the variable is bound to a hooks root.
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $Literal,
        [Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $SuiteAst
    )
    $value = [string]$Literal.Value
    $hooksSegmentLength = 'hooks'.Length
    foreach ($match in [regex]::Matches($value, (Get-EpicStateIsolationPattern -Name HookLiteral))) {
        $name = $match.Groups['name'].Value
        if (Test-EpicStateIsolationExcludedHookName -Name $name) { continue }
        [pscustomobject]@{ Name = $name; Form = 'Literal'; Root = (Get-EpicStateIsolationHookRoot -Text $value.Substring(0, $match.Index + $hooksSegmentLength)) }
    }
    if ($Literal -isnot [System.Management.Automation.Language.ExpandableStringExpressionAst]) { return }
    $match = [regex]::Match($value, (Get-EpicStateIsolationPattern -Name ExpandableLeaf))
    if (-not $match.Success) { return }
    $rootText = Get-EpicStateIsolationHooksRootText -SuiteAst $SuiteAst -Key (Get-EpicStateIsolationVariableKey -UserPath $match.Groups['var'].Value)
    if ([string]::IsNullOrEmpty($rootText)) { return }
    $leaf = $match.Groups['leaf'].Value
    if ($leaf -match (Get-EpicStateIsolationPattern -Name Leaf)) { [pscustomobject]@{ Name = $leaf; Form = 'RootVariable'; Root = (Get-EpicStateIsolationHookRoot -Text $rootText) } }
    elseif ($leaf.StartsWith('$', [System.StringComparison]::Ordinal)) { [pscustomobject]@{ Name = '*'; Form = 'Dynamic'; Root = (Get-EpicStateIsolationHookRoot -Text $rootText) } }
}

function Get-EpicStateIsolationJoinPathRecord {
    # Deterministic (issue #935, F-3): the hook-reference record of one Join-Path command, or nothing: a segment
    # list ending in 'hooks', '<name>.ps1', or a child path over a variable bound to a hooks root.
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [System.Management.Automation.Language.CommandAst] $Command,
        [Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $SuiteAst
    )
    $leafPattern = Get-EpicStateIsolationPattern -Name Leaf
    $part = Get-EpicStateIsolationJoinPathPart -Command $Command
    $segment = @(Get-EpicStateIsolationJoinPathSegment -Part $part)
    $count = $segment.Count
    if ($count -ge 2 -and [string]$segment[$count - 1] -match $leafPattern -and [regex]::IsMatch([string]$segment[$count - 2], (Get-EpicStateIsolationPattern -Name HooksRoot))) {
        return [pscustomobject]@{ Name = [string]$segment[$count - 1]; Form = 'Segment'; Root = (Get-EpicStateIsolationHookRoot -Text (@($segment[0..($count - 2)]) -join '/')) }
    }
    if ($null -eq $part.Path -or $null -eq $part.ChildPath -or $part.Additional.Count -gt 0) { return }
    $rootText = $null
    foreach ($variable in @(Get-EpicStateIsolationVariableNode -Node $part.Path)) {
        $rootText = Get-EpicStateIsolationHooksRootText -SuiteAst $SuiteAst -Key (Get-EpicStateIsolationVariableKey -UserPath $variable.VariablePath.UserPath)
        if (-not [string]::IsNullOrEmpty($rootText)) { break }
    }
    if ([string]::IsNullOrEmpty($rootText)) { return }
    $root = Get-EpicStateIsolationHookRoot -Text $rootText
    if ($part.ChildPath -isnot [System.Management.Automation.Language.StringConstantExpressionAst]) { return [pscustomobject]@{ Name = '*'; Form = 'Dynamic'; Root = $root } }
    if ([string]$part.ChildPath.Value -match $leafPattern) { [pscustomobject]@{ Name = [string]$part.ChildPath.Value; Form = 'RootVariable'; Root = $root } }
}

function Get-EpicStateIsolationRecordMap {
    <#
        Deterministic (issue #1307): the hook-reference records of every expression of a tree, by node
        instance. Each candidate (a string that matches a reference pattern, or a Join-Path command) is
        resolved once, strings before Join-Path commands, and its records are added to the candidate and to
        each ancestor up to the nearest script-block expression or function definition. Holder is the map,
        and Bound is true when a holder is the value of an assignment or of a hashtable entry. Without a
        string that ends with a hooks segment, no variable is bound to a hooks root and no segment list
        names one, so only a hooks/<name>.ps1 literal can give a record.
        Each record carries Name (the leaf, or * when the leaf is not a literal), Form (Literal,
        RootVariable, Segment, Dynamic) and Root (.claude/hooks, .codex/hooks, or $null).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $SuiteAst)
    $entry = Get-EpicStateSyntaxIndex -Node $SuiteAst
    if ($entry.ContainsKey('RecordMap')) { return $entry['RecordMap'] }
    $map = [pscustomobject]@{ Holder = [System.Collections.Generic.Dictionary[object, object]]::new(); Bound = $false }
    $candidates = [System.Collections.Generic.List[object]]::new([object[]](Get-EpicStateSyntaxNode -Node $SuiteAst -Kind HookCandidate))
    if (@((Get-EpicStateSyntaxValue -Node $SuiteAst) -cmatch (Get-EpicStateIsolationPattern -Name HooksRoot)).Count -gt 0) {
        $candidates.AddRange([object[]](Get-EpicStateSyntaxNode -Node $SuiteAst -Kind 'Command:Join-Path'))
    }
    $known = $null
    foreach ($candidate in $candidates) {
        $record = [object[]]@(if ($candidate -is [System.Management.Automation.Language.CommandAst]) { Get-EpicStateIsolationJoinPathRecord -Command $candidate -SuiteAst $SuiteAst } else { Get-EpicStateIsolationStringRecord -Literal $candidate -SuiteAst $SuiteAst })
        if ($record.Count -eq 0) { continue }
        $holder = $candidate
        while ($null -ne $holder -and $holder -isnot [System.Management.Automation.Language.ScriptBlockExpressionAst] -and $holder -isnot [System.Management.Automation.Language.FunctionDefinitionAst]) {
            if (-not $map.Holder.TryGetValue($holder, [ref] $known)) { $map.Holder[$holder] = $known = [System.Collections.Generic.List[object]]::new() }
            $known.AddRange($record)
            $holder = $holder.Parent
            if ($holder -is [System.Management.Automation.Language.AssignmentStatementAst] -or $holder -is [System.Management.Automation.Language.HashtableAst]) { $map.Bound = $true }
        }
    }
    $entry['RecordMap'] = $map
    return $map
}

function Get-EpicStateIsolationLoadExpression {
    <#
        Deterministic (issue #935, F-3): the expressions in a load position, in the order commands,
        assignments, invocations, each in source order: the argument of a . or & invocation; Import-Module
        path arguments; process-start cmdlet -FilePath and -ArgumentList arguments (and its positional
        arguments); ProcessStartInfo FileName assignments; and ArgumentList.Add arguments.
    #>
    [CmdletBinding()]
    [OutputType([System.Management.Automation.Language.Ast])]
    param([Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $Ast)
    foreach ($command in (Get-EpicStateSyntaxNode -Node $Ast -Kind Load)) {
        $elements = $command.CommandElements
        $operator = $command.InvocationOperator
        if ($operator -eq [System.Management.Automation.Language.TokenKind]::Dot -or $operator -eq [System.Management.Automation.Language.TokenKind]::Ampersand) { $elements[0]; continue }
        $pathParameter = if ($command.GetCommandName() -eq 'Import-Module') { @('Name', 'Path') } else { @('FilePath', 'ArgumentList') }
        for ($index = 1; $index -lt $elements.Count; $index++) {
            $element = $elements[$index]
            if ($element -isnot [System.Management.Automation.Language.CommandParameterAst]) { $element; continue }
            if ($pathParameter -notcontains $element.ParameterName) {
                if (Test-EpicStateIsolationSeparateValue -Element $elements -Index $index) { $index++ }
                continue
            }
            $value = $element.Argument
            if ($null -eq $value -and ($index + 1) -lt $elements.Count) { $index++; $value = $elements[$index] }
            if ($null -ne $value) { $value }
        }
    }
    foreach ($assignment in (Get-EpicStateSyntaxNode -Node $Ast -Kind MemberAssignment)) {
        if ((Get-EpicStateIsolationElementText -Element $assignment.Left.Member) -eq 'FileName') { $assignment.Right }
    }
    foreach ($invoke in (Get-EpicStateSyntaxNode -Node $Ast -Kind MemberCall)) {
        if ((Get-EpicStateIsolationElementText -Element $invoke.Member) -ne 'Add') { continue }
        if ((Get-EpicStateIsolationElementText -Element $invoke.Expression.Member) -eq 'ArgumentList') { $invoke.Arguments }
    }
}

function Get-EpicStateIsolationHookReference {
    <#
        Deterministic (issue #935, #737 F-3): one record per hook reference in a load position,
        deduplicated. Load positions: those of Get-EpicStateIsolationLoadExpression, and the expressions
        bound to a variable used in one of them. A Join-Path read only by Get-FileHash, Get-Content or
        ParseFile is in no load position and is not reported. The separate-token value of a value-taking
        parameter outside the load positions is not a load (issue #935, CR-N3). A tree without a record
        builds no load list (issue #1307).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $Ast)
    $map = Get-EpicStateIsolationRecordMap -SuiteAst $Ast
    if ($map.Holder.Count -eq 0) { return }
    $seen = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
    $visited = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
    $known = $null
    foreach ($node in @(Get-EpicStateIsolationLoadExpression -Ast $Ast)) {
        $record = [System.Collections.Generic.List[object]]::new()
        if ($map.Holder.TryGetValue($node, [ref] $known)) { $record.AddRange($known) }
        if ($map.Bound) {
            # A variable that an earlier load used adds only records that were already returned.
            foreach ($variable in (Get-EpicStateSyntaxNode -Node $node -Kind Variable -SearchNestedScriptBlock $false)) {
                if (-not $visited.Add($variable.VariablePath.UserPath)) { continue }
                foreach ($bound in @(Get-EpicStateIsolationVariableBinding -SuiteAst $Ast -Key (Get-EpicStateIsolationVariableKey -UserPath $variable.VariablePath.UserPath))) {
                    if ($map.Holder.TryGetValue($bound, [ref] $known)) { $record.AddRange($known) }
                }
            }
        }
        foreach ($item in $record) {
            if ($seen.Add("$($item.Form)|$($item.Name)|$($item.Root)")) { $item }
        }
    }
}
