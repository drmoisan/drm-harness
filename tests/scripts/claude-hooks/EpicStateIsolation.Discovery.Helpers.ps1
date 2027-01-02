<#
.SYNOPSIS
    Discovery helpers for the epic-state isolation guard (issue #737).

.DESCRIPTION
    Dot-sourced by enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1,
    enforce-gate-suites.EpicStateIsolation.HookReference.Tests.ps1 and
    enforce-gate-suites.EpicStateIsolation.Memo.Tests.ps1, before
    EpicStateIsolation.Compliance.Helpers.ps1, whose functions call these. The functions
    enumerate the hook suites of both surfaces, compute the
    loaded-source closure of a suite from string literals, take a census of the read seams in
    that closure, and detect process-spawning suites.

    Get-EpicStateHookLiteral, Get-EpicStateProcessSpawningHook and Get-EpicStateVariableHookLoad call
    functions defined in EpicStateIsolation.HookReference.Helpers.ps1 (Get-EpicStateIsolationPattern,
    Test-EpicStateIsolationExcludedHookName, Get-EpicStateIsolationHookReference), which
    EpicStateIsolation.Helpers.ps1 dot-sources; dot-source EpicStateIsolation.Helpers.ps1 before
    calling any of them (issue #935, CR-R4, CR-F5).

    Every function is pure over text and AST, apart from the memo writes described below, except
    the readers at the file boundary, Get-EpicStateDiscoveredSuite, Get-EpicStateSourceReader, and
    Get-EpicStateLibraryDirectory, which read the committed tree from a supplied repository root.
    Callers inject a reader script block, so fixtures run over in-memory text. No function creates a
    file, runs a process, or reads gitignored state.

    The closure is seeded only from hooks/<name>.ps1 string literals. Variable-built hook loads
    (root-variable, segment and dynamic forms, for example Join-Path $script:HookRoot '<name>.ps1')
    are detected by Get-EpicStateIsolationHookReference and reported through the AC-5b row; they are
    reported, not added to the closure (issue #935, #737 F-3).

    $script:EpicStateParseCache is a deliberate memo exception to the no-mutable-state rule: it
    is deterministic, keyed by source text, and lives for one test session only (#737 F-6).

    The census, closure-node, reader and library memos follow the same exception (issue #935, PERF;
    issue #1307): $script:EpicStateCensusCache is keyed by file path and holds one entry per text,
    $script:EpicStateClosureNodeCache by reader instance, and by reader instance and library
    directories for the node records that every closure of that reader shares,
    $script:EpicStateReaderCache and $script:EpicStateLibraryDirectoryCache by repository root. The hook
    literals and the variable-built loads of a text are kept in the syntax-index entry of its tree.
    Callers do not modify a record. Dot-sourcing this file replaces every memo with an empty one, and
    each suite dot-sources it before calling these functions, so no suite reads another suite's memo
    entries.

    This file is not mirrored under extensions/drm-harness/resources/.
#>
. (Join-Path $PSScriptRoot 'EpicStateIsolation.SyntaxIndex.Helpers.ps1')

$script:EpicStateNamedSeam = @(
    'Get-EpicScopeCheckpointText'
    'Get-WorktreeRunCheckpointText'
    'Get-WorktreeItemCheckpointText'
    'Get-WorktreeItemLiveRoot'
)
$script:EpicStateParseCache = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)
$script:EpicStateCensusCache = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)
$script:EpicStateClosureNodeCache = [System.Collections.Generic.Dictionary[object, object]]::new()
$script:EpicStateReaderCache = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)
$script:EpicStateLibraryDirectoryCache = [System.Collections.Generic.Dictionary[string, string[]]]::new([System.StringComparer]::Ordinal)

function Get-EpicStateDiscoveredSuite {
    <#
        Reader: the repository-relative paths of every *.Tests.ps1 directly in
        tests/scripts/<Surface>, ordinal sorted, by directory enumeration (no recursion).
    #>
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [string] $RepoRoot,
        [Parameter(Mandatory)] [ValidateSet('claude-hooks', 'codex-hooks')] [string] $Surface
    )
    $directory = Join-Path (Join-Path (Join-Path $RepoRoot 'tests') 'scripts') $Surface
    if (-not (Test-Path -LiteralPath $directory -PathType Container)) { return }
    $found = [System.Collections.Generic.List[string]]::new()
    foreach ($file in (Get-ChildItem -LiteralPath $directory -Filter '*.Tests.ps1' -File)) {
        $found.Add("tests/scripts/$Surface/$($file.Name)")
    }
    $sorted = [string[]]$found.ToArray()
    [System.Array]::Sort($sorted, [System.StringComparer]::Ordinal)
    return $sorted
}

function Get-EpicStateSourceReader {
    <#
        Reader: a script block that takes a repository-relative path and returns the file text,
        or $null when the file does not exist or is empty, as Get-Content -Raw gives it. The file is read
        through System.IO.File, because every closure reads through this block (issue #1307).
        The same script block is returned for a repository root on every call (issue #935, PERF).
    #>
    [CmdletBinding()]
    [OutputType([scriptblock])]
    param([Parameter(Mandatory)] [string] $RepoRoot)
    if ($script:EpicStateReaderCache.ContainsKey($RepoRoot)) { return $script:EpicStateReaderCache[$RepoRoot] }
    $root = $RepoRoot
    $reader = {
        param([string] $RelativePath)
        $full = "$root/$RelativePath"
        if (-not [System.IO.File]::Exists($full)) { return $null }
        $text = [System.IO.File]::ReadAllText($full)
        if ($text.Length -gt 0) { return $text }
        return $null
    }.GetNewClosure()
    $script:EpicStateReaderCache[$RepoRoot] = $reader
    return $reader
}

function Get-EpicStateLibraryDirectory {
    # Reader: the repository-relative library directories beneath .claude/lib and .codex/lib, enumerated once
    # per repository root (issue #1307).
    [OutputType([string])]
    param([Parameter(Mandatory)] [string] $RepoRoot)
    if (-not $script:EpicStateLibraryDirectoryCache.ContainsKey($RepoRoot)) {
        $script:EpicStateLibraryDirectoryCache[$RepoRoot] = [string[]]@(foreach ($base in '.claude/lib', '.codex/lib') {
                $full = Join-Path $RepoRoot $base
                if (-not (Test-Path -LiteralPath $full -PathType Container)) { continue }
                foreach ($directory in (Get-ChildItem -LiteralPath $full -Directory | Sort-Object Name)) { "$base/$($directory.Name)" }
            })
    }
    $script:EpicStateLibraryDirectoryCache[$RepoRoot]
}

function Get-EpicStateParsedSource {
    # Pure: the parsed AST and the non-bareword string-literal values of one source text, cached by text.
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [AllowEmptyString()] [string] $Text)
    $parsed = $null
    if ($script:EpicStateParseCache.TryGetValue($Text, [ref] $parsed)) { return $parsed }
    $tokens = $null
    $errors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseInput($Text, [ref] $tokens, [ref] $errors)
    $firstError = if (@($errors).Count -gt 0) { [string]$errors[0].Message } else { $null }
    $parsed = [pscustomobject]@{ Ast = $ast; Literal = [string[]](Get-EpicStateSyntaxValue -Node $ast -Kind Literal); ErrorCount = @($errors).Count; FirstError = $firstError }
    $script:EpicStateParseCache[$Text] = $parsed
    return $parsed
}

function Resolve-EpicStateRelativePath {
    # Pure: join a repository-relative directory and a literal, resolving '.' and '..' segments.
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $Directory,
        [Parameter(Mandatory)] [string] $Literal
    )
    $text = $Literal.Replace([string][char]92, '/') -replace '^\$PSScriptRoot/', ''
    $segments = [System.Collections.Generic.List[string]]::new()
    foreach ($segment in (($Directory + '/' + $text) -split '/')) {
        if ($segment -eq '' -or $segment -eq '.') { continue }
        if ($segment -eq '..') {
            if ($segments.Count -gt 0) { $segments.RemoveAt($segments.Count - 1) }
            continue
        }
        $segments.Add($segment)
    }
    return ($segments -join '/')
}

function Get-EpicStateHookLiteral {
    # Deterministic: the distinct hook script names named by hooks/<name>.ps1 string literals, excluding EpicStateIsolation
    # helper files and test files. Computed once per parsed text (issue #1307).
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [AllowEmptyString()] [string] $SuiteText)
    $parsed = Get-EpicStateParsedSource -Text $SuiteText
    $entry = $script:EpicStateSyntaxIndex.GetOrCreateValue($parsed.Ast)
    if (-not $entry.ContainsKey('HookLiteral')) {
        # The lookbehind of the pattern keeps a test path such as tests/scripts/claude-hooks/X.Tests.ps1 from reading as a hook.
        $entry['HookLiteral'] = [System.Linq.Enumerable]::ToArray([System.Linq.Enumerable]::Distinct([string[]]@(Get-EpicStateIsolationHookLiteralName -Text $parsed.Literal), [System.StringComparer]::Ordinal))
    }
    $entry['HookLiteral']
}

function Get-EpicStateMemoSourceText {
    <#
        Deterministic over the injected reader; records the result in $script:EpicStateClosureNodeCache:
        the reader's text for one path, or $null when it returns none, per reader instance and path.
        A reader returns the same text for a path for as long as the instance lives (issue #935, PERF).
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [string] $Path,
        [Parameter(Mandatory)] [scriptblock] $ReadSource
    )
    $texts = $null
    if (-not $script:EpicStateClosureNodeCache.TryGetValue($ReadSource, [ref] $texts)) {
        $texts = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)
        $script:EpicStateClosureNodeCache[$ReadSource] = $texts
    }
    $text = $null
    if (-not $texts.TryGetValue($Path, [ref] $text)) { $texts[$Path] = $text = & $ReadSource $Path }
    return $text
}

function Get-EpicStateClosureNodeTable {
    # Deterministic: the record shared by every closure of one reader instance and library directory list
    # (issue #1307). Node holds the node record of each path, Literal the path that a folder and a literal
    # resolve to, and Leaf the library path of a leaf; a path that no candidate matches is $null. Requirement
    # holds the seam requirements of each list of hook literals, filled by New-EpicStateSuiteState.
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [scriptblock] $ReadSource,
        [string[]] $LibraryDirectory = @()
    )
    $key = [System.Tuple[object, string]]::new($ReadSource, ($LibraryDirectory -join [char]0))
    $table = $null
    if ($script:EpicStateClosureNodeCache.TryGetValue($key, [ref] $table)) { return $table }
    $ordinal = [System.StringComparer]::Ordinal
    $table = [pscustomobject]@{
        ReadSource       = $ReadSource
        LibraryDirectory = $LibraryDirectory
        Node             = [System.Collections.Generic.Dictionary[string, object]]::new($ordinal)
        Literal          = [System.Collections.Generic.Dictionary[string, object]]::new($ordinal)
        Leaf             = [System.Collections.Generic.Dictionary[string, object]]::new($ordinal)
        Requirement      = [System.Collections.Generic.Dictionary[string, object]]::new($ordinal)
    }
    $script:EpicStateClosureNodeCache[$key] = $table
    return $table
}

function Get-EpicStateClosureNode {
    # Deterministic over the reader of the table: the one node record of a path (Path, Text, and the node
    # records Next of its successors, $null until they are resolved), or $null when the reader returns no text.
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [string] $Path,
        [Parameter(Mandatory)] [pscustomobject] $Table
    )
    $node = $null
    if (-not $Table.Node.TryGetValue($Path, [ref] $node)) {
        $text = Get-EpicStateMemoSourceText -Path $Path -ReadSource $Table.ReadSource
        if ($null -ne $text) { $node = [pscustomobject]@{ Path = $Path; Text = $text; Next = $null } }
        $Table.Node[$Path] = $node
    }
    return $node
}

function Resolve-EpicStateClosureLiteral {
    <#
        Deterministic over the reader of the table: the path that one .ps1 or .psm1 literal of a file in
        Folder resolves to, or $null. It is the first candidate for which the reader returns text: resolved
        beside the file, beside the file by leaf, then in each library directory. Candidates are built one
        at a time, so a literal that resolves beside its file reads no library candidate. The result is kept
        per folder and literal, and the library search per leaf (issue #1307).
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $Folder,
        [Parameter(Mandatory)] [string] $Literal,
        [Parameter(Mandatory)] [pscustomobject] $Table
    )
    $key = $Folder + [char]0 + $Literal
    $found = $null
    if ($Table.Literal.TryGetValue($key, [ref] $found)) { return $found }
    $leaf = $Literal.Replace([string][char]92, '/').Split('/')[-1]
    $beside = Resolve-EpicStateRelativePath -Directory $Folder -Literal $Literal
    if ($null -ne (Get-EpicStateMemoSourceText -Path $beside -ReadSource $Table.ReadSource)) { $found = $beside }
    elseif ($null -ne (Get-EpicStateMemoSourceText -Path "$Folder/$leaf" -ReadSource $Table.ReadSource)) { $found = "$Folder/$leaf" }
    elseif (-not $Table.Leaf.TryGetValue($leaf, [ref] $found)) {
        foreach ($directory in $Table.LibraryDirectory) {
            if ($null -ne (Get-EpicStateMemoSourceText -Path "$directory/$leaf" -ReadSource $Table.ReadSource)) { $found = "$directory/$leaf"; break }
        }
        $Table.Leaf[$leaf] = $found
    }
    $Table.Literal[$key] = $found
    return $found
}

function Get-EpicStateClosureSuccessor {
    <#
        Deterministic over the reader of the table: the node records that the distinct .ps1 and .psm1
        string literals of one closure file resolve to, in literal order, as one array object. Resolved once
        per node record, and recorded in its Next (issue #935, PERF; issue #1307).
    #>
    [CmdletBinding()]
    [OutputType([object[]])]
    param(
        [Parameter(Mandatory)] [pscustomobject] $Node,
        [Parameter(Mandatory)] [pscustomobject] $Table
    )
    if ($null -eq $Node.Next) {
        $folder = if ($Node.Path.Contains('/')) { $Node.Path.Substring(0, $Node.Path.LastIndexOf('/')) } else { '' }
        $literals = [string[]]@((Get-EpicStateParsedSource -Text $Node.Text).Literal -match '\.psm?1$' -notmatch '\*')
        $Node.Next = [object[]]@(foreach ($literal in [System.Linq.Enumerable]::Distinct($literals, [System.StringComparer]::Ordinal)) {
                $path = Resolve-EpicStateClosureLiteral -Folder $folder -Literal $literal -Table $Table
                if (-not [string]::IsNullOrEmpty($path)) { Get-EpicStateClosureNode -Path $path -Table $Table }
            })
    }
    return , $Node.Next
}

function Get-EpicStateLoadedSourceClosure {
    <#
        Deterministic over the injected reader: the files a suite loads. Starts from every hooks/<name>.ps1
        string literal of the suite, resolved against .claude/hooks and .codex/hooks, then expands
        transitively, breadth first, through string literals ending .ps1 or .psm1 in each loaded file,
        resolved beside the file or in a library directory. Literal scanning (not statement scanning) is
        required because the closure includes variable-driven loads.
        The walk reads the node records that every closure of the reader shares, so each file is read and
        resolved once, and it returns those records (issue #935, PERF; issue #1307). A path is marked when
        it is first queued, letter case ignored; a path without text has no record and is not marked.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject], [System.Collections.Generic.List[object]])]
    param(
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $SuiteText,
        [Parameter(Mandatory)] [scriptblock] $ReadSource,
        [string[]] $LibraryDirectory = @()
    )
    $table = Get-EpicStateClosureNodeTable -ReadSource $ReadSource -LibraryDirectory $LibraryDirectory
    $marked = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::CurrentCultureIgnoreCase)
    $loaded = [System.Collections.Generic.List[object]]::new()
    foreach ($name in @(Get-EpicStateHookLiteral -SuiteText $SuiteText)) {
        foreach ($directory in '.claude/hooks', '.codex/hooks') {
            $node = Get-EpicStateClosureNode -Path "$directory/$name" -Table $table
            if ($null -ne $node -and $marked.Add($node.Path)) { $loaded.Add($node) }
        }
    }
    for ($position = 0; $position -lt $loaded.Count; $position++) {
        $next = $loaded[$position].Next
        if ($null -eq $next) { $next = Get-EpicStateClosureSuccessor -Node $loaded[$position] -Table $table }
        foreach ($node in $next) { if ($marked.Add($node.Path)) { $loaded.Add($node) } }
    }
    $loaded
}

function Get-EpicStateSeamCensus {
    <#
        Deterministic: the read seams in a closure. A seam is a function whose body contains a read
        primitive (Get-Content, ReadAllText, ReadAllLines) and either whose name matches
        Checkpoint or whose body or defining file holds an artifacts/ string literal (Decision 3),
        plus the four named seams of Decision 1 whenever defined in the closure. Each file's
        records come from the Get-EpicStateFileSeamCensus memo (issue #935, PERF).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [object[]] $ClosureFile)
    foreach ($file in $ClosureFile) { Get-EpicStateFileSeamCensus -Path $file.Path -Text $file.Text }
}

function Get-EpicStateFileSeamCensus {
    <#
        Deterministic: the census records of one closure file, recorded in $script:EpicStateCensusCache by
        path and text, because a file's census does not depend on the suite that loaded it. A
        repeated path and text returns the cached record objects; callers do not modify them. The text is
        compared ordinally with the entries of its path (issue #1307).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject], [object[]])]
    param(
        [Parameter(Mandatory)] [string] $Path,
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $Text
    )
    $entries = $null
    if (-not $script:EpicStateCensusCache.TryGetValue($Path, [ref] $entries)) {
        $script:EpicStateCensusCache[$Path] = $entries = [System.Collections.Generic.List[object]]::new()
    }
    foreach ($entry in $entries) { if ([string]::Equals($entry.Text, $Text, [System.StringComparison]::Ordinal)) { return $entry.Record } }
    $record = [object[]]@(Get-EpicStateSeamRecord -Path $Path -Text $Text)
    $entries.Add([pscustomobject]@{ Text = $Text; Record = $record })
    return $record
}

function Get-EpicStateSeamRecord {
    <#
        Deterministic: compute the census records of one file without the memo of Get-EpicStateFileSeamCensus.
        A seam needs a read primitive in its body or a named seam as its name, so a text that holds neither
        gives no record without a function walk. Backticks are removed for that test, because the name of a
        function carries none. The strings of a body are read only when they can change the result (issue #1307).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [string] $Path,
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $Text
    )
    $readPattern = 'Get-Content|ReadAllText|ReadAllLines'
    if ($Text.Replace([string][char]96, '') -notmatch ($readPattern + '|' + ($script:EpicStateNamedSeam -join '|'))) { return }
    $parsed = Get-EpicStateParsedSource -Text $Text
    $fileHoldsArtifacts = [string]::Join([char]0, $parsed.Literal).Contains('artifacts/')
    foreach ($function in (Get-EpicStateSyntaxNode -Node $parsed.Ast -Kind Function)) {
        $body = $function.Body.Extent.Text
        $named = $script:EpicStateNamedSeam -contains $function.Name
        if (-not $named) {
            if ($body -notmatch $readPattern) { continue }
            $qualified = $fileHoldsArtifacts -or $function.Name -match 'Checkpoint' -or [string]::Join([char]0, (Get-EpicStateSyntaxValue -Node $function.Body)).Contains('artifacts/')
            if (-not $qualified) { continue }
        }
        $paramBlock = $function.Body.ParamBlock
        $parameterDefaultReads = $null -ne $paramBlock -and @($paramBlock.Parameters | Where-Object { $null -ne $_.DefaultValue -and $_.DefaultValue.Extent.Text -match $readPattern }).Count -gt 0
        $class = if ($body -match '\(Get-Location\)\.Path') { 'CwdDerivedResolver' }
        elseif ($parameterDefaultReads -and -not $named) { 'DefaultParameterSeam' }
        elseif ($Path -match '(^|/)lib/.+\.psm1$') { 'ModuleTextSeam' }
        else { 'HookLocalContentSeam' }
        [pscustomobject]@{ Name = $function.Name; Class = $class; DefiningFile = $Path }
    }
}

function Get-EpicStateProcessSpawningHook {
    <#
        Pure: the hook script names a suite launches as child processes. The suite is
        process-spawning when its text contains ProcessStartInfo or the process-start cmdlet
        name (written literally or composed from two fragments). The result is the distinct union
        of its hooks/<name>.ps1 literal names and its variable-built hook loads, a dynamic leaf
        rendered as *(<root>) (issue #935, F-3). The cmdlet name is built here from two fragments
        so this file never holds it as one token.
    #>
    [OutputType([string])]
    param([Parameter(Mandatory)] [AllowEmptyString()] [string] $SuiteText)
    $cmdlet = 'Start' + '-' + 'Process'
    $composedLeading = "['""]Start['""]\s*\+\s*['""]-Process"
    $composedTrailing = "['""]Start-['""]\s*\+\s*['""]Process"
    $spawns = $SuiteText.Contains('ProcessStartInfo') -or $SuiteText.Contains($cmdlet) -or
    $SuiteText -match $composedLeading -or $SuiteText -match $composedTrailing
    if (-not $spawns) { return }
    return [string[]](@(Get-EpicStateHookLiteral -SuiteText $SuiteText) + @(Get-EpicStateVariableHookLoad -SuiteText $SuiteText))
}

function Get-EpicStateVariableHookLoad {
    <#
        Deterministic (issue #935, #737 F-3): the variable-built hook loads of a suite whose names are not
        already named by a hooks/<name>.ps1 literal, distinct and in source order. A dynamic leaf is
        rendered as *(<root>), or * when its root names neither hook surface. Parses through the
        Get-EpicStateParsedSource memo, so no additional parse is made, and is computed once per parsed
        text (issue #1307).
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [AllowEmptyString()] [string] $SuiteText)
    $ast = (Get-EpicStateParsedSource -Text $SuiteText).Ast
    $entry = $script:EpicStateSyntaxIndex.GetOrCreateValue($ast)
    if (-not $entry.ContainsKey('VariableLoad')) {
        $names = [System.Collections.Generic.List[string]]::new()
        foreach ($reference in @(Get-EpicStateIsolationHookReference -Ast $ast)) {
            if ($reference.Form -eq 'Literal') { continue }
            $name = if ($reference.Form -ne 'Dynamic') { $reference.Name } elseif ($null -ne $reference.Root) { "*($($reference.Root))" } else { '*' }
            if (@(Get-EpicStateHookLiteral -SuiteText $SuiteText) -contains $name -or $names.Contains($name)) { continue }
            $names.Add($name)
        }
        $entry['VariableLoad'] = [string[]]$names.ToArray()
    }
    $entry['VariableLoad']
}

function Get-EpicStateSuiteCensusRow {
    # Compose the discovery functions for one committed suite, located from the repository root.
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [string] $RepoRoot,
        [Parameter(Mandatory)] [string] $RelativePath
    )
    $reader = Get-EpicStateSourceReader -RepoRoot $RepoRoot
    $suiteText = & $reader $RelativePath
    if ($null -eq $suiteText) { $suiteText = '' }
    $closure = @(Get-EpicStateLoadedSourceClosure -SuiteText $suiteText -ReadSource $reader -LibraryDirectory @(Get-EpicStateLibraryDirectory -RepoRoot $RepoRoot))
    $seams = @(Get-EpicStateSeamCensus -ClosureFile $closure | ForEach-Object { $_.Name } | Sort-Object -Unique -CaseSensitive)
    $launched = @(Get-EpicStateProcessSpawningHook -SuiteText $suiteText)
    return [pscustomobject]@{
        Path            = $RelativePath
        ClosureCount    = $closure.Count
        Seam            = $seams
        ProcessSpawning = ($launched.Count -gt 0)
        HooksLaunched   = $launched
    }
}

function Format-EpicStateCensusLine {
    # Pure: the CENSUS-SUITE line for one census row.
    [OutputType([string])]
    param([Parameter(Mandatory)] [pscustomobject] $Row)
    $seamText = if (@($Row.Seam).Count -gt 0) { @($Row.Seam) -join ',' } else { 'NONE' }
    $launchedText = if (@($Row.HooksLaunched).Count -gt 0) { @($Row.HooksLaunched) -join ',' } else { 'NONE' }
    return "CENSUS-SUITE: $($Row.Path) | closure=$($Row.ClosureCount) | seams=$seamText | process-spawning=$($Row.ProcessSpawning) | hooks-launched=$launchedText"
}
