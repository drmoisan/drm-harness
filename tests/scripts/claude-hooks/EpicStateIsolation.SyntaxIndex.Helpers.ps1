<#
.SYNOPSIS
    Shared syntax index of the epic-state isolation guard (issue #1307).

.DESCRIPTION
    Dot-sourced by each EpicStateIsolation helper file that reads it. Get-EpicStateSyntaxNode returns
    the nodes of one kind under a syntax-tree node, with the content and order of the FindAll call that
    it replaces. FindAll walks the tree once per node instance, base kind, and nesting setting, and a
    subset kind is selected from the list of its base kind. Every predicate is a native delegate or a
    compiled expression, so no script statement runs per node.

    $script:EpicStateSyntaxIndex is a deliberate memo exception to the no-mutable-state rule, as in
    EpicStateIsolation.Discovery.Helpers.ps1: it is deterministic and keyed by node instance, and a
    syntax tree does not change after the parse. Its keys are weak, so an entry is released with its
    tree. Dot-sourcing this file replaces it with an empty one, which costs one more walk and changes
    no result. Facts that hold for a whole tree are stored in the entry of its root by the callers.

    Returned lists are shared and callers do not modify them. This file reads no file, runs no process,
    and is not mirrored under extensions/drm-harness/resources/.
#>

$script:EpicStateSyntaxIndex = [System.Runtime.CompilerServices.ConditionalWeakTable[System.Management.Automation.Language.Ast, hashtable]]::new()
$script:EpicStateSyntaxPredicate = @{}

# The base kind whose list holds every node of a subset kind. 'Command:<name>' has the base Command.
$script:EpicStateSyntaxBase = @{
    StringConstant = 'String'; Expandable = 'String'; Literal = 'String'; HookCandidate = 'String'
    DotSource = 'Command'; Load = 'Command'; MemberAssignment = 'Assignment'; MemberCall = 'MemberInvocation'
}

function New-EpicStateSyntaxPredicate {
    <#
        Pure: the FindAll predicate of one kind. A plain type kind is the IsInstanceOfType method of the
        node type. Every other kind is a compiled expression. 'Command:<name>' selects the commands of
        that name, compared as -eq compares strings (invariant culture, letter case ignored).
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Builds one in-memory delegate and changes no system state.')]
    [CmdletBinding()]
    [OutputType([System.Delegate])]
    param([Parameter(Mandatory)] [string] $Kind)
    $signature = [System.Func[System.Management.Automation.Language.Ast, bool]]
    $plain = @{
        Command          = [System.Management.Automation.Language.CommandAst]
        Assignment       = [System.Management.Automation.Language.AssignmentStatementAst]
        Hashtable        = [System.Management.Automation.Language.HashtableAst]
        MemberInvocation = [System.Management.Automation.Language.InvokeMemberExpressionAst]
        Function         = [System.Management.Automation.Language.FunctionDefinitionAst]
        StringConstant   = [System.Management.Automation.Language.StringConstantExpressionAst]
        Expandable       = [System.Management.Automation.Language.ExpandableStringExpressionAst]
        Variable         = [System.Management.Automation.Language.VariableExpressionAst]
    }
    if ($plain.ContainsKey($Kind)) {
        # The target is passed as [object]; a [type] argument selects the overload for static methods.
        return [System.Delegate]::CreateDelegate($signature, [object]$plain[$Kind], [type].GetMethod('IsInstanceOfType'))
    }

    $factory = [System.Linq.Expressions.Expression]
    $node = $factory::Parameter([System.Management.Automation.Language.Ast], 'node')
    $isType = { param([type] $Type, $Of = $node) $factory::TypeIs($Of, $Type) }
    $member = {
        # The property that the nearest type declares: StringConstantExpressionAst.Value hides the one of its base type.
        param([type] $Type, [string] $Name, $Of = $node)
        $owner = $Type
        while ($null -eq ($property = $owner.GetProperty($Name, [System.Reflection.BindingFlags]'DeclaredOnly, Instance, Public'))) { $owner = $owner.BaseType }
        $factory::Property($factory::TypeAs($Of, $Type), $property)
    }
    $any = { param([object[]] $Part) $all = $Part[0]; foreach ($next in $Part | Select-Object -Skip 1) { $all = $factory::OrElse($all, $next) }; $all }
    $matchText = { param([string] $Pattern, $Text) $factory::Call($factory::Constant([regex]::new($Pattern)), [regex].GetMethod('IsMatch', [type[]]@([string])), [System.Linq.Expressions.Expression[]]@($Text)) }
    $equalText = [string].GetMethod('Equals', [type[]]@([string], [string], [System.StringComparison]))
    $named = {
        param([string] $Name)
        $call = $factory::Call($factory::TypeAs($node, $plain.Command), $plain.Command.GetMethod('GetCommandName'))
        $factory::Call($equalText, [System.Linq.Expressions.Expression[]]@($call, $factory::Constant($Name), $factory::Constant([System.StringComparison]::InvariantCultureIgnoreCase)))
    }
    $operator = { param([System.Management.Automation.Language.TokenKind] $Token) $factory::Equal((& $member $plain.Command 'InvocationOperator'), $factory::Constant($Token)) }
    $memberType = [System.Management.Automation.Language.MemberExpressionAst]

    $test = switch -Regex ($Kind) {
        '^String$' { & $any @((& $isType $plain.StringConstant), (& $isType $plain.Expandable)) }
        '^Literal$' {
            $bareword = $factory::Constant([System.Management.Automation.Language.StringConstantType]::BareWord)
            & $any @($factory::AndAlso((& $isType $plain.StringConstant), $factory::NotEqual((& $member $plain.StringConstant 'StringConstantType'), $bareword)), (& $isType $plain.Expandable))
        }
        '^HookCandidate$' {
            # The strings that can yield a hook reference on their own value.
            $constant = & $member $plain.StringConstant 'Value'
            $expandable = & $member $plain.Expandable 'Value'
            $hook = Get-EpicStateIsolationPattern -Name HookLiteral
            $leaf = Get-EpicStateIsolationPattern -Name ExpandableLeaf
            & $any @($factory::AndAlso((& $isType $plain.StringConstant), (& $matchText $hook $constant)),
                $factory::AndAlso((& $isType $plain.Expandable), (& $any @((& $matchText $hook $expandable), (& $matchText $leaf $expandable)))))
        }
        '^Load$' {
            # The commands that hold a load position; the process-start cmdlet name is composed from two fragments.
            $form = & $any @((& $operator Dot), (& $operator Ampersand), (& $named 'Import-Module'), (& $named ('Start' + '-' + 'Process')))
            $factory::AndAlso((& $isType $plain.Command), $form)
        }
        '^DotSource$' { $factory::AndAlso((& $isType $plain.Command), (& $operator Dot)) }
        '^MemberAssignment$' { $factory::AndAlso((& $isType $plain.Assignment), (& $isType $memberType (& $member $plain.Assignment 'Left'))) }
        '^MemberCall$' { $factory::AndAlso((& $isType $plain.MemberInvocation), (& $isType $memberType (& $member $plain.MemberInvocation 'Expression'))) }
        '^Conditional$' {
            # The statements that may skip a command (issue #903, #737 F-1).
            & $any @(foreach ($name in 'IfStatementAst', 'SwitchStatementAst', 'LoopStatementAst', 'TryStatementAst', 'TrapStatementAst') { & $isType "System.Management.Automation.Language.$name" })
        }
        '^Command:.' { $factory::AndAlso((& $isType $plain.Command), (& $named $Kind.Substring('Command:'.Length))) }
    }
    if ($null -eq $test) { throw "Unknown syntax kind '$Kind'." }
    return $factory::Lambda($signature, $test, [System.Linq.Expressions.ParameterExpression[]]@($node)).Compile()
}

function Get-EpicStateSyntaxPredicate {
    # Deterministic: the FindAll predicate of one kind, built on first use.
    [CmdletBinding()]
    [OutputType([System.Delegate])]
    param([Parameter(Mandatory)] [string] $Kind)
    if (-not $script:EpicStateSyntaxPredicate.ContainsKey($Kind)) { $script:EpicStateSyntaxPredicate[$Kind] = New-EpicStateSyntaxPredicate -Kind $Kind }
    return $script:EpicStateSyntaxPredicate[$Kind]
}

function Get-EpicStateSyntaxKeySelector {
    <#
        Deterministic: two compiled functions, built on first use, that give the lower-case binding key of
        a node. Assignment gives the name of the assigned variable without its scope qualifier, also below
        a type conversion, and $null for any other target. Pair gives the literal value, or else the source
        text, of a hashtable key.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param()
    if ($script:EpicStateSyntaxPredicate.ContainsKey('|Key')) { return $script:EpicStateSyntaxPredicate['|Key'] }
    $factory = [System.Linq.Expressions.Expression]
    $lower = { param($Text) $factory::Call($Text, [string].GetMethod('ToLowerInvariant', [type[]]@())) }

    $assignment = $factory::Parameter([System.Management.Automation.Language.Ast], 'assignment')
    $left = $factory::Property($factory::TypeAs($assignment, [System.Management.Automation.Language.AssignmentStatementAst]), 'Left')
    $convert = $factory::TypeAs($left, [System.Management.Automation.Language.ConvertExpressionAst])
    $target = $factory::Condition($factory::TypeIs($left, [System.Management.Automation.Language.ConvertExpressionAst]), $factory::Property($convert, 'Child'), $left)
    $path = $factory::Property($factory::Property($factory::TypeAs($target, [System.Management.Automation.Language.VariableExpressionAst]), 'VariablePath'), 'UserPath')
    $start = $factory::Add($factory::Call($path, [string].GetMethod('IndexOf', [type[]]@([char])), $factory::Constant([char]':')), $factory::Constant(1))
    $name = & $lower $factory::Call($path, [string].GetMethod('Substring', [type[]]@([int])), $start)
    $assignmentKey = $factory::Condition($factory::TypeIs($target, [System.Management.Automation.Language.VariableExpressionAst]), $name, $factory::Constant($null, [string]))

    $pairType = [System.Tuple[System.Management.Automation.Language.ExpressionAst, System.Management.Automation.Language.StatementAst]]
    $constantType = [System.Management.Automation.Language.StringConstantExpressionAst]
    $pair = $factory::Parameter($pairType, 'pair')
    $item = $factory::Property($pair, 'Item1')
    $value = $factory::Property($factory::TypeAs($item, $constantType), $constantType.GetProperty('Value', [System.Reflection.BindingFlags]'DeclaredOnly, Instance, Public'))
    $pairKey = & $lower $factory::Condition($factory::TypeIs($item, $constantType), $value, $factory::Property($factory::Property($item, 'Extent'), 'Text'))

    $script:EpicStateSyntaxPredicate['|Key'] = @{
        Assignment = $factory::Lambda([System.Func[System.Management.Automation.Language.Ast, string]], $assignmentKey, [System.Linq.Expressions.ParameterExpression[]]@($assignment)).Compile()
        Pair       = $factory::Lambda([System.Func`2].MakeGenericType($pairType, [string]), $pairKey, [System.Linq.Expressions.ParameterExpression[]]@($pair)).Compile()
    }
    return $script:EpicStateSyntaxPredicate['|Key']
}

function Select-EpicStateSyntaxNode {
    # Deterministic: the nodes of one kind among the nodes of List, in list order, as one array object.
    [CmdletBinding()]
    [OutputType([object[]])]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]] $List,
        [Parameter(Mandatory)] [string] $Kind
    )
    $selected = [System.Linq.Enumerable]::Where([System.Management.Automation.Language.Ast[]]$List, (Get-EpicStateSyntaxPredicate -Kind $Kind))
    return , [System.Management.Automation.Language.Ast[]]@($selected)
}

function Get-EpicStateSyntaxNode {
    <#
        Deterministic: the nodes of one kind under Node, in FindAll order, as one array object that every
        caller shares. Enumerate the result directly or in parentheses; @() would nest the array.
    #>
    [CmdletBinding()]
    [OutputType([object[]])]
    param(
        [Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $Node,
        [Parameter(Mandatory)] [string] $Kind,
        [bool] $SearchNestedScriptBlock = $true
    )
    $entry = $script:EpicStateSyntaxIndex.GetOrCreateValue($Node)
    $key = "$Kind|$SearchNestedScriptBlock"
    $known = $entry[$key]
    if ($null -eq $known) {
        $predicate = $script:EpicStateSyntaxPredicate[$Kind]
        if ($null -eq $predicate) { $predicate = Get-EpicStateSyntaxPredicate -Kind $Kind }
        $base = if ($Kind.StartsWith('Command:', [System.StringComparison]::Ordinal)) { 'Command' } else { $script:EpicStateSyntaxBase[$Kind] }
        if ($null -eq $base) {
            $found = $Node.FindAll($predicate, $SearchNestedScriptBlock)
        } else {
            $list = $entry["$base|$SearchNestedScriptBlock"]
            if ($null -eq $list) { $list = Get-EpicStateSyntaxNode -Node $Node -Kind $base -SearchNestedScriptBlock $SearchNestedScriptBlock }
            $found = [System.Linq.Enumerable]::Where($list, $predicate)
        }
        $entry[$key] = $known = [System.Management.Automation.Language.Ast[]]@($found)
    }
    return , $known
}

function Get-EpicStateSyntaxValue {
    # Deterministic: the Value of each node of a string kind under Node, in FindAll order, as one array object.
    # No node gives an empty array. The result is enumerated as that of Get-EpicStateSyntaxNode.
    [CmdletBinding()]
    [OutputType([string[]], [object[]])]
    param(
        [Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $Node,
        [ValidateSet('String', 'Literal', 'StringConstant', 'Expandable')] [string] $Kind = 'String',
        [bool] $SearchNestedScriptBlock = $true
    )
    $entry = $script:EpicStateSyntaxIndex.GetOrCreateValue($Node)
    $key = "$Kind|$SearchNestedScriptBlock|Value"
    $known = $entry[$key]
    if ($null -eq $known) {
        $nodes = Get-EpicStateSyntaxNode -Node $Node -Kind $Kind -SearchNestedScriptBlock $SearchNestedScriptBlock
        $known = [string[]]@()
        if ($nodes.Count -gt 0) { $known = [string[]]@($nodes.Value) }
        $entry[$key] = $known
    }
    return , $known
}
