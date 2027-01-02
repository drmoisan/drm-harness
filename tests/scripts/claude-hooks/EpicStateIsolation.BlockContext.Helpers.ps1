<#
.SYNOPSIS
    Shared block context of the epic-state isolation guard (issue #1307).

.DESCRIPTION
    Dot-sourced from the top of EpicStateIsolation.Helpers.ps1. Get-EpicStateIsolationBlockContext
    computes, for one parsed suite, the facts about its outermost BeforeAll blocks that do not depend
    on a requirement: the direct commands, the Mock and Import-Module commands among them, the ordering
    anchor, the seams that the helper form names, and whether no dot-source loads the hook.
    Get-EpicStateIsolationFinding reads this context for every requirement and keeps the findings of each
    requirement in it, so a suite is analyzed once.

    The functions called here are defined in EpicStateIsolation.Helpers.ps1 and
    EpicStateIsolation.HookReference.Helpers.ps1 and are resolved at run time.

    $script:EpicStateBlockContextCache is a deliberate memo exception to the no-mutable-state rule, as
    in EpicStateIsolation.Discovery.Helpers.ps1: it is deterministic and keyed by AST instance, and an
    AST does not change after the parse. Dot-sourcing this file replaces it with an empty one. Apart
    from the Finding table of a block, callers do not modify a returned context.

    No function creates a file, runs a process, or reads gitignored state. This file is not mirrored
    under extensions/drm-harness/resources/.
#>
. (Join-Path $PSScriptRoot 'EpicStateIsolation.SyntaxIndex.Helpers.ps1')

$script:EpicStateBlockContextCache = [System.Collections.Generic.Dictionary[object, object]]::new()

function Get-EpicStateIsolationBlockContext {
    <#
        Deterministic: one record per outermost BeforeAll block of a parsed suite, in source order, as
        the Block array of one context object that is memoized by AST instance. Each record holds
        Command (the direct commands in source order), Mock (the direct Mock commands with their bindings,
        by target name, compared as -eq compares strings), Import (the direct Import-Module commands),
        Finding (the findings of each requirement, filled by Get-EpicStateIsolationFinding), Anchor (the hook dot-source, or the last
        dot-source of a helper-only block, or $null), HelperSeam (the seams named by the helper form),
        and LoadMissing (true when the block has dot-sources and none of them loads the hook).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [System.Management.Automation.Language.ScriptBlockAst] $Ast)

    $known = $null
    if ($script:EpicStateBlockContextCache.TryGetValue($Ast, [ref] $known)) { return $known }
    $record = foreach ($block in @(Get-EpicStateIsolationOutermostBlock -Ast $Ast)) {
        $dotSources = Get-EpicStateIsolationOrderedCommand -Command @(Get-EpicStateIsolationDirectCommand -Block $block -Kind DotSource)
        $dotSource = Get-EpicStateIsolationHookDotSource -DotSource $dotSources -SuiteAst $Ast
        # R2 (issue #935): a block whose dot-sources are all test-helper loads is anchored at the last one.
        $helperOnly = $dotSources.Count -gt 0 -and $null -eq $dotSource -and
        @($dotSources | Where-Object { -not (Test-EpicStateIsolationHelperDotSource -Command $_ -SuiteAst $Ast) }).Count -eq 0
        $anchor = if ($helperOnly) { $dotSources[-1] } else { $dotSource }
        $mock = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::InvariantCultureIgnoreCase)
        $list = $null
        foreach ($command in (Get-EpicStateIsolationOrderedCommand -Command @(Get-EpicStateIsolationDirectCommand -Block $block -Kind 'Command:Mock'))) {
            $binding = Get-EpicStateIsolationMockBinding -Command $command
            if ($null -eq $binding.CommandName) { continue }
            if (-not $mock.TryGetValue($binding.CommandName, [ref] $list)) { $mock[$binding.CommandName] = $list = [System.Collections.Generic.List[object]]::new() }
            $list.Add([pscustomobject]@{ Command = $command; Binding = $binding })
        }
        $register = Get-EpicStateIsolationOrderedCommand -Command @(Get-EpicStateIsolationDirectCommand -Block $block -Kind 'Command:Register-EpicStateBaselineMock')
        [pscustomobject]@{
            Command     = Get-EpicStateIsolationOrderedCommand -Command @(Get-EpicStateIsolationDirectCommand -Block $block)
            Mock        = $mock
            Import      = Get-EpicStateIsolationOrderedCommand -Command @(Get-EpicStateIsolationDirectCommand -Block $block -Kind 'Command:Import-Module')
            Finding     = [System.Collections.Generic.Dictionary[string, string[]]]::new([System.StringComparer]::Ordinal)
            Anchor      = $anchor
            HelperSeam  = [string[]]@(Get-EpicStateIsolationHelperSeam -Commands $register -DotSource $anchor -SuiteAst $Ast)
            LoadMissing = ($dotSources.Count -gt 0 -and $null -eq $dotSource -and -not $helperOnly)
        }
    }
    $context = [pscustomobject]@{ Block = [object[]]@($record) }
    $script:EpicStateBlockContextCache[$Ast] = $context
    return $context
}
