<#
.SYNOPSIS
    Shared syntax index of the epic-state isolation guard (issue #1307).

.DESCRIPTION
    Dot-sourced by each EpicStateIsolation helper file that reads it. Get-EpicStateSyntaxNode returns
    the nodes of one kind under a syntax-tree node, with the content and order of the FindAll call that
    it replaces. FindAll walks the tree once per node instance, kind, and nesting setting, and its
    predicate is a native delegate or a compiled expression, so no script statement runs per node.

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

function Get-EpicStateSyntaxIndex {
    # Deterministic: the index entry of one node instance, created empty on first use.
    [CmdletBinding()]
    [OutputType([hashtable])]
    param([Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $Node)
    $entry = $null
    if ($script:EpicStateSyntaxIndex.TryGetValue($Node, [ref] $entry)) { return $entry }
    $entry = @{}
    $script:EpicStateSyntaxIndex.Add($Node, $entry)
    return $entry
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
    $entry = Get-EpicStateSyntaxIndex -Node $Node
    $key = "$Kind|$SearchNestedScriptBlock"
    if (-not $entry.ContainsKey($key)) {
        if (-not $script:EpicStateSyntaxPredicate.ContainsKey($Kind)) { $script:EpicStateSyntaxPredicate[$Kind] = New-EpicStateSyntaxPredicate -Kind $Kind }
        $entry[$key] = [object[]]@($Node.FindAll($script:EpicStateSyntaxPredicate[$Kind], $SearchNestedScriptBlock))
    }
    return , $entry[$key]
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
    $entry = Get-EpicStateSyntaxIndex -Node $Node
    $key = "$Kind|$SearchNestedScriptBlock|Value"
    if (-not $entry.ContainsKey($key)) {
        $nodes = Get-EpicStateSyntaxNode -Node $Node -Kind $Kind -SearchNestedScriptBlock $SearchNestedScriptBlock
        $entry[$key] = [string[]]@()
        if ($nodes.Count -gt 0) { $entry[$key] = [string[]]@($nodes.Value) }
    }
    return , $entry[$key]
}
