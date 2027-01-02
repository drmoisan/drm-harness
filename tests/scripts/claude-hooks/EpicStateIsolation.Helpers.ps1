<#
.SYNOPSIS
    Structural helpers for the epic-state isolation guard (issues #709 and #690).

.DESCRIPTION
    Dot-sourced by the enforce-gate-suites.EpicStateIsolation suites (legacy guard, Branches,
    Predicate, Discovery, HookReference, Memo). The functions parse a
    suite's AST and report whether its outermost BeforeAll isolates both run-checkpoint
    reads: after the hook dot-source, an Import-Module of EpicScopeResolution.psm1 without
    -Force followed by a $null Mock of Get-EpicScopeCheckpointText in module scope
    EpicScopeResolution, and an Import-Module of WorktreeRunResolution.psm1 without -Force
    followed by a $null Mock of Get-WorktreeRunCheckpointText in module scope
    WorktreeRunResolution.

    Every function is pure, apart from the syntax index and the block-context memo that the
    functions read, except Get-EpicStateIsolationSuiteFinding, which reads one
    committed suite file located from the supplied repository root. No function creates a
    file, runs a process, or reads gitignored state.

    The hook-reference functions (hook-literal and root-variable identification and the
    dot-source selector) live in the dot-sourced EpicStateIsolation.HookReference.Helpers.ps1
    (issue #935). The block context and the pair findings that every requirement of one suite shares live
    in the dot-sourced EpicStateIsolation.BlockContext.Helpers.ps1, and the syntax index, which walks each
    tree once per node kind, in EpicStateIsolation.SyntaxIndex.Helpers.ps1, which both files dot-source
    (issue #1307).

    The shape-B residual limit (issue #935, #737): a suite that loads its hook only inside It
    bodies is outside this BeforeAll model. Its module seams stay covered by the baseline mocks,
    but hook-local seams guarded by if (Get-Command X) are runtime no-ops in such suites.

    The R2 helper-only relaxation (issue #935): a BeforeAll whose dot-sources are all .Helpers.ps1
    test-helper loads yields no 'no dot-source loads the hook' finding; its ordering anchor is
    the last helper dot-source, and the presence rules still apply.
#>
. (Join-Path $PSScriptRoot 'EpicStateIsolation.HookReference.Helpers.ps1')
. (Join-Path $PSScriptRoot 'EpicStateIsolation.BlockContext.Helpers.ps1')

function Get-EpicStateIsolationCommandDepth {
    # Pure: the number of CommandAst ancestors of an AST node.
    [OutputType([int])]
    param([Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $Node)
    $depth = 0
    $parent = $Node.Parent
    while ($null -ne $parent) {
        if ($parent -is [System.Management.Automation.Language.CommandAst]) { $depth++ }
        $parent = $parent.Parent
    }
    return $depth
}

function Get-EpicStateIsolationElementText {
    # Pure: the literal value of a command element, or its source text.
    [OutputType([string])]
    param([AllowNull()] [System.Management.Automation.Language.Ast] $Element)
    if ($null -eq $Element) { return $null }
    if ($Element -is [System.Management.Automation.Language.StringConstantExpressionAst]) { return $Element.Value }
    return $Element.Extent.Text
}

function Get-EpicStateIsolationMockBinding {
    # Pure: the CommandName, ModuleName, and MockWith elements of a Mock command,
    # bound by name or by position (CommandName is position 0, MockWith position 1).
    [OutputType([hashtable])]
    param([Parameter(Mandatory)] [System.Management.Automation.Language.CommandAst] $Command)
    $valueParameters = @('CommandName', 'ModuleName', 'MockWith', 'ParameterFilter', 'RemoveParameterType', 'RemoveParameterValidation')
    $named = @{}
    $positional = [System.Collections.Generic.List[System.Management.Automation.Language.Ast]]::new()
    $elements = $Command.CommandElements
    $index = 1
    while ($index -lt $elements.Count) {
        $element = $elements[$index]
        if ($element -is [System.Management.Automation.Language.CommandParameterAst]) {
            if ($null -ne $element.Argument) {
                $named[$element.ParameterName] = $element.Argument
            } elseif ($valueParameters -contains $element.ParameterName -and ($index + 1) -lt $elements.Count) {
                $index++
                $named[$element.ParameterName] = $elements[$index]
            } else {
                $named[$element.ParameterName] = $null
            }
        } else {
            $positional.Add($element)
        }
        $index++
    }
    $nextPosition = 0
    $target = $named['CommandName']
    if (-not $named.ContainsKey('CommandName') -and $positional.Count -gt $nextPosition) {
        $target = $positional[$nextPosition]
        $nextPosition++
    }
    $body = $named['MockWith']
    if (-not $named.ContainsKey('MockWith') -and $positional.Count -gt $nextPosition) {
        $body = $positional[$nextPosition]
    }
    return @{
        CommandName   = Get-EpicStateIsolationElementText -Element $target
        HasModuleName = $named.ContainsKey('ModuleName')
        ModuleName    = Get-EpicStateIsolationElementText -Element $named['ModuleName']
        MockWith      = $body
    }
}

function Test-EpicStateIsolationNullBody {
    # Pure: true when a Mock body is a script block holding exactly one $null statement.
    [OutputType([bool])]
    param([AllowNull()] [System.Management.Automation.Language.Ast] $Body)
    if ($Body -isnot [System.Management.Automation.Language.ScriptBlockExpressionAst]) { return $false }
    $block = $Body.ScriptBlock
    if ($null -ne $block.ParamBlock -or $null -ne $block.BeginBlock -or $null -ne $block.ProcessBlock -or $null -eq $block.EndBlock) { return $false }
    $statements = @($block.EndBlock.Statements)
    return ($statements.Count -eq 1 -and $statements[0].Extent.Text.Trim() -ceq '$null')
}

function Test-EpicStateIsolationConditionalAncestor {
    # Pure (issue #903, #737 F-1): true when Node is an if, switch, loop, try, or trap that may skip
    # Command, except a single-clause if with no else whose condition is one Get-Command <Name>
    # pipeline naming the Command's target.
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $Node,
        [Parameter(Mandatory)] [System.Management.Automation.Language.CommandAst] $Command
    )
    if ($Node -isnot [System.Management.Automation.Language.IfStatementAst]) {
        return ($Node -is [System.Management.Automation.Language.SwitchStatementAst] -or $Node -is [System.Management.Automation.Language.LoopStatementAst] -or
            $Node -is [System.Management.Automation.Language.TryStatementAst] -or $Node -is [System.Management.Automation.Language.TrapStatementAst])
    }
    if ($Node.Clauses.Count -ne 1 -or $null -ne $Node.ElseClause) { return $true }
    $condition = $Node.Clauses[0].Item1
    if ($condition -isnot [System.Management.Automation.Language.PipelineAst] -or $condition.PipelineElements.Count -ne 1) { return $true }
    $guard = $condition.PipelineElements[0]
    if ($guard -isnot [System.Management.Automation.Language.CommandAst] -or $guard.GetCommandName() -ne 'Get-Command' -or $guard.CommandElements.Count -lt 2) { return $true }
    $targets = switch ($Command.GetCommandName()) {
        'Mock' { (Get-EpicStateIsolationMockBinding -Command $Command).CommandName }
        'Register-EpicStateBaselineMock' { Get-EpicStateIsolationStringConstant -Node $Command }
    }
    return -not (@($targets) -contains (Get-EpicStateIsolationElementText -Element $guard.CommandElements[1]))
}

function Get-EpicStateIsolationDirectCommand {
    <#
        Deterministic: the commands of a script block that are neither inside a nested script block nor
        inside a function body, so a Mock or Import-Module that never runs does not count as isolation. The
        list of the block without nested script blocks leaves those out. The ancestors of a command are
        examined only when it lies inside a statement that may skip it (issue #1307).
    #>
    [OutputType([System.Management.Automation.Language.CommandAst])]
    param([Parameter(Mandatory)] [System.Management.Automation.Language.ScriptBlockAst] $Block)
    $commands = Get-EpicStateSyntaxNode -Node $Block -Kind Command -SearchNestedScriptBlock $false
    $conditional = Get-EpicStateSyntaxNode -Node $Block -Kind Conditional -SearchNestedScriptBlock $false
    if ($commands.Count -eq 0 -or $conditional.Count -eq 0) { return $commands }
    $inside = [System.Collections.Generic.HashSet[object]]::new()
    foreach ($statement in $conditional) { $inside.UnionWith([object[]](Get-EpicStateSyntaxNode -Node $statement -Kind Command -SearchNestedScriptBlock $false)) }
    foreach ($command in $commands) {
        $skipped = $false
        $parent = if ($inside.Contains($command)) { $command.Parent }
        while ($null -ne $parent -and -not [object]::ReferenceEquals($parent, $Block)) {
            if (Test-EpicStateIsolationConditionalAncestor -Node $parent -Command $command) { $skipped = $true; break }
            $parent = $parent.Parent
        }
        if (-not $skipped) { $command }
    }
}

function Test-EpicStateIsolationModulePathNode {
    # Pure: true when the node is, or contains, a string-constant or expandable-string element whose
    # value ends with the module file name after a separator (or is exactly that name). A string that
    # only contains the file name does not qualify.
    [OutputType([bool])]
    param(
        [AllowNull()] [System.Management.Automation.Language.Ast] $Node,
        [Parameter(Mandatory)] [string] $ModuleFile
    )
    if ($null -eq $Node) { return $false }
    return @((Get-EpicStateSyntaxValue -Node $Node) -cmatch ('(^|[\\/])' + [regex]::Escape($ModuleFile) + '$')).Count -gt 0
}

function Test-EpicStateIsolationModuleImport {
    # Pure: true when an Import-Module command names the module file in a positional or -Name/-Path
    # argument. Other value parameters (-Prefix, -ArgumentList, and similar) are skipped.
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [System.Management.Automation.Language.CommandAst] $Command,
        [Parameter(Mandatory)] [string] $ModuleFile
    )
    $switchParameters = @('Force', 'Global', 'PassThru', 'DisableNameChecking', 'NoClobber', 'SkipEditionCheck', 'UseWindowsPowerShell', 'Verbose', 'Debug')
    $pathParameters = @('Name', 'Path')
    $elements = $Command.CommandElements
    $index = 1
    while ($index -lt $elements.Count) {
        $element = $elements[$index]
        if ($element -is [System.Management.Automation.Language.CommandParameterAst]) {
            if ($null -ne $element.Argument) {
                if ($pathParameters -contains $element.ParameterName -and (Test-EpicStateIsolationModulePathNode -Node $element.Argument -ModuleFile $ModuleFile)) { return $true }
            } elseif ($switchParameters -notcontains $element.ParameterName -and ($index + 1) -lt $elements.Count) {
                $index++
                if ($pathParameters -contains $element.ParameterName -and (Test-EpicStateIsolationModulePathNode -Node $elements[$index] -ModuleFile $ModuleFile)) { return $true }
            }
        } elseif (Test-EpicStateIsolationModulePathNode -Node $element -ModuleFile $ModuleFile) {
            return $true
        }
        $index++
    }
    return $false
}

function Get-EpicStateIsolationPairFinding {
    <#
        Deterministic: the findings for one import-and-mock pair in the block record of an outermost
        BeforeAll (Get-EpicStateIsolationBlockContext): the $null Mock of MockCommand in module
        scope ModuleName, preceded by an Import-Module of ModuleFile without -Force, both after the
        hook dot-source. A $null ModuleName marks a script-scope seam: the Mock carries no
        -ModuleName, no import is required, and the Mock follows the hook dot-source.
    #>
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [pscustomobject] $Block,
        [Parameter(Mandatory)] [string] $MockCommand,
        [AllowNull()] [string] $ModuleName,
        [AllowNull()] [string] $ModuleFile
    )

    $scriptScope = [string]::IsNullOrEmpty($ModuleName)
    $mocks = $null
    if (-not $Block.Mock.TryGetValue($MockCommand, [ref] $mocks)) { $mocks = @() }
    $import = $null
    if (-not $scriptScope) {
        foreach ($command in $Block.Import) {
            if (Test-EpicStateIsolationModuleImport -Command $command -ModuleFile $ModuleFile) { $import = $command; break }
        }
    }

    $findings = [System.Collections.Generic.List[string]]::new()
    if ($mocks.Count -eq 0) {
        $findings.Add("Mock of $MockCommand missing from outermost BeforeAll")
    } else {
        # Every Mock of the seam is evaluated, so a later non-null Mock cannot hide behind an earlier null one.
        foreach ($mock in $mocks) {
            if ($scriptScope) {
                if ($mock.Binding.HasModuleName) { $findings.Add("Mock of $MockCommand carries -ModuleName for a script-scope seam") }
            } elseif (-not $mock.Binding.HasModuleName -or $mock.Binding.ModuleName -ne $ModuleName) {
                $findings.Add("Mock lacks -ModuleName $ModuleName")
            }
            if (-not (Test-EpicStateIsolationNullBody -Body $mock.Binding.MockWith)) { $findings.Add('Mock body is not exactly $null') }
        }
    }
    if (-not $scriptScope) {
        if ($null -eq $import) {
            $findings.Add("Import-Module of $ModuleFile missing from outermost BeforeAll")
        } elseif (@($import.CommandElements | Where-Object { $_ -is [System.Management.Automation.Language.CommandParameterAst] -and $_.ParameterName -eq 'Force' }).Count -gt 0) {
            $findings.Add("Import-Module of $ModuleFile uses -Force")
        }
    }
    if ($mocks.Count -gt 0 -and ($scriptScope -or $null -ne $import)) {
        $firstMock = $mocks[0].Command
        $dotSource = $Block.Anchor
        $ordered = $null -ne $dotSource -and $dotSource.Extent.StartOffset -lt $firstMock.Extent.StartOffset
        if ($ordered -and -not $scriptScope) {
            $ordered = $dotSource.Extent.StartOffset -lt $import.Extent.StartOffset -and $import.Extent.StartOffset -lt $firstMock.Extent.StartOffset
        }
        if (-not $ordered) { $findings.Add('hook dot-source, Import-Module, Mock order violated') }
    }
    if ($findings.Count -gt 1) { $findings | Select-Object -Unique } else { $findings }
}

function Get-EpicStateIsolationStringConstant {
    # Deterministic: every string-constant value inside an AST node (a bareword counts), in source order.
    [OutputType([string])]
    param([AllowNull()] [System.Management.Automation.Language.Ast] $Node)
    if ($null -eq $Node) { return }
    (Get-EpicStateSyntaxValue -Node $Node -Kind StringConstant)
}

function Get-EpicStateIsolationBoundConstant {
    # Deterministic: the string constants bound to a variable name anywhere in the suite, by assignment or by
    # a hashtable entry with the same key name. A binding to an empty array literal contributes nothing.
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $SuiteAst,
        [Parameter(Mandatory)] [string] $Key
    )
    foreach ($bound in @(Get-EpicStateIsolationVariableBinding -SuiteAst $SuiteAst -Key $Key)) { Get-EpicStateIsolationStringConstant -Node $bound }
}

function Get-EpicStateIsolationHelperSeam {
    <#
        Pure: the seam names that Register-EpicStateBaselineMock statements contribute through their
        -Seam argument, among the direct statements placed after the hook dot-source. A variable
        argument resolves by the binding rule: an assignment or a hashtable entry of the same key
        name anywhere in the suite, scope qualifier ignored, names compared case-insensitively.
    #>
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]] $Commands,
        [AllowNull()] [System.Management.Automation.Language.CommandAst] $DotSource,
        [Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $SuiteAst
    )
    if ($null -eq $DotSource) { return }
    foreach ($command in $Commands) {
        if ($command.GetCommandName() -ne 'Register-EpicStateBaselineMock') { continue }
        if ($command.Extent.StartOffset -le $DotSource.Extent.StartOffset) { continue }
        $elements = $command.CommandElements
        for ($index = 1; $index -lt $elements.Count; $index++) {
            $element = $elements[$index]
            if ($element -isnot [System.Management.Automation.Language.CommandParameterAst] -or $element.ParameterName -ne 'Seam') { continue }
            $argument = if ($null -ne $element.Argument) { $element.Argument } elseif (($index + 1) -lt $elements.Count) { $elements[$index + 1] } else { $null }
            if ($null -eq $argument) { continue }
            if ($argument -is [System.Management.Automation.Language.VariableExpressionAst]) {
                Get-EpicStateIsolationBoundConstant -SuiteAst $SuiteAst -Key (Get-EpicStateIsolationVariableKey -UserPath $argument.VariablePath.UserPath)
            } else {
                Get-EpicStateIsolationStringConstant -Node $argument
            }
        }
    }
}

function Get-EpicStateIsolationDefaultRequirement {
    # Pure: the two pairs of the original guard, used when a caller supplies no requirement.
    [OutputType([hashtable])]
    param()
    return @(
        @{ Seam = 'Get-EpicScopeCheckpointText'; ModuleName = 'EpicScopeResolution'; ModuleFile = 'EpicScopeResolution.psm1' }
        @{ Seam = 'Get-WorktreeRunCheckpointText'; ModuleName = 'WorktreeRunResolution'; ModuleFile = 'WorktreeRunResolution.psm1' }
    )
}

function Get-EpicStateIsolationOutermostBlock {
    # Deterministic: the script block of every BeforeAll at the minimum command depth (the outermost
    # BeforeAll blocks), in source order. Empty when the suite holds none.
    [OutputType([System.Management.Automation.Language.ScriptBlockAst])]
    param([Parameter(Mandatory)] [System.Management.Automation.Language.ScriptBlockAst] $Ast)
    $outermost = Get-EpicStateSyntaxNode -Node $Ast -Kind 'Command:BeforeAll'
    if ($outermost.Count -gt 1) {
        $depth = [int[]]@(foreach ($command in $outermost) { Get-EpicStateIsolationCommandDepth -Node $command })
        $minimum = ($depth | Measure-Object -Minimum).Minimum
        $outermost = Get-EpicStateIsolationOrderedCommand -Command @(for ($index = 0; $index -lt $depth.Count; $index++) { if ($depth[$index] -eq $minimum) { $outermost[$index] } })
    }
    foreach ($command in $outermost) {
        $expression = @($command.CommandElements | Where-Object { $_ -is [System.Management.Automation.Language.ScriptBlockExpressionAst] }) | Select-Object -First 1
        if ($null -ne $expression) { $expression.ScriptBlock }
    }
}

function Get-EpicStateIsolationOrderedCommand {
    # Pure (issue #1307): the commands in the order of their start offsets, as one array object.
    [OutputType([object[]])]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [object[]] $Command)
    $ordered = [object[]]$Command.Clone()
    # Both arguments are passed as [System.Array]. Without the casts PowerShell selects the generic overload and
    # passes a converted copy of the commands, so only the offsets would be sorted.
    if ($ordered.Count -gt 1) { [System.Array]::Sort([System.Array][int[]]$ordered.Extent.StartOffset, [System.Array]$ordered) }
    return , $ordered
}

function Get-EpicStateIsolationFinding {
    <#
        Deterministic: the epic-state isolation findings for one parsed suite, empty when the
        suite's outermost BeforeAll dot-sources the hook, then carries both the
        EpicScopeResolution pair and the WorktreeRunResolution pair (issue #690). The facts that do
        not depend on a requirement come from the memoized block context, and the findings of one
        requirement are computed once per block. Their key is compared ordinally, because the finding
        text repeats the letter case of the requirement (issue #1307).
    #>
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [System.Management.Automation.Language.ScriptBlockAst] $Ast,
        [hashtable[]] $Requirement = (Get-EpicStateIsolationDefaultRequirement)
    )

    $blocks = (Get-EpicStateIsolationBlockContext -Ast $Ast).Block
    if ($blocks.Count -eq 0) {
        'no outermost BeforeAll'
        return
    }

    foreach ($block in $blocks) {
        if ($block.LoadMissing) { 'no dot-source loads the hook' }
        foreach ($item in $Requirement) {
            if ($block.HelperSeam -contains $item.Seam) { continue }
            $key = "$($item.Seam)`0$($item.ModuleName)`0$($item.ModuleFile)"
            if (-not $block.Finding.ContainsKey($key)) {
                $block.Finding[$key] = [string[]]@(Get-EpicStateIsolationPairFinding -Block $block -MockCommand $item.Seam -ModuleName $item.ModuleName -ModuleFile $item.ModuleFile)
            }
            $block.Finding[$key]
        }
    }
}

function Get-EpicStateIsolationTextFinding {
    # Pure: parse in-memory suite text and return its findings prefixed by the repository-relative
    # path; a parse error is returned as one finding, so that branch is testable without a file.
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $Text,
        [Parameter(Mandatory)] [string] $RelativePath
    )
    $tokens = $null
    $errors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseInput($Text, [ref] $tokens, [ref] $errors)
    if (@($errors).Count -gt 0) {
        "${RelativePath}: parse error: $($errors[0].Message)"
        return
    }
    foreach ($finding in @(Get-EpicStateIsolationFinding -Ast $ast)) {
        "${RelativePath}: $finding"
    }
}

function Get-EpicStateIsolationSuiteFinding {
    # Read one committed suite, located from the repository root, and return its
    # findings prefixed by the repository-relative path.
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [string] $RepoRoot,
        [Parameter(Mandatory)] [string] $RelativePath
    )
    $fullPath = Join-Path $RepoRoot $RelativePath
    if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) {
        "suite file not found: $RelativePath"
        return
    }
    Get-EpicStateIsolationTextFinding -Text (Get-Content -Raw -LiteralPath $fullPath) -RelativePath $RelativePath
}
