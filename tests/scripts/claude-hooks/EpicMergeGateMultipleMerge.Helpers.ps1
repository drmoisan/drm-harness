<#
    Shared command texts and the gate call of the merge-per-text suites (issue #1376), moved from
    enforce-epic-merge-gate.MultipleMerge.Tests.ps1. Functions only: the file sets no variable and runs no
    command when it is dot-sourced.
#>

function Get-MultipleMergeCommandText {
    <#
    .SYNOPSIS
        Return the command texts, reason tokens, and row builders that the row tables use, by variable name.
    #>
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param()

    $lf = "`n"; $crlf = "`r`n"
    $merge99 = 'gh pr merge 99 --merge'; $merge12 = 'gh pr merge 12 --merge'; $bare = 'gh pr merge --merge'
    $disable99 = 'gh pr merge 99 --disable-auto'; $disable12 = 'gh pr merge 12 --disable-auto'
    $rest12 = 'gh api -X PUT repos/o/r/pulls/12/merge'; $rest99 = 'gh api -X PUT repos/o/r/pulls/99/merge'
    $mutation = {
        param([string[]] $Field)
        $body = @(foreach ($name in $Field) { "$name(input:{pullRequestId:""A""}) { clientMutationId }" }) -join ' '
        "gh api graphql -f query='mutation { $body }'"
    }
    $graph = & $mutation 'mergePullRequest'
    $multiple = 'EPIC_MERGE_GATE_MULTIPLE_ACTIONS'; $unreadable = 'EPIC_MERGE_GATE_UNREADABLE_ACTION'
    $newRow = { param([string] $Id, [string] $Name, [string] $Text, [string] $Token = $multiple) @{ Id = $Id; Name = $Name; Text = $Text; Token = $Token } }

    return [ordered]@{
        lf         = $lf
        crlf       = $crlf
        merge99    = $merge99
        merge12    = $merge12
        bare       = $bare
        disable99  = $disable99
        disable12  = $disable12
        rest12     = $rest12
        rest99     = $rest99
        mutation   = $mutation
        graph      = $graph
        multiple   = $multiple
        unreadable = $unreadable
        newRow     = $newRow
    }
}

function Invoke-MultipleMergeGate {
    <#
    .SYNOPSIS
        Return the decision of the gate for one command text, and its reason.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][string] $Command)

    $envelope = @{ session_id = 'session-1367'; tool_name = 'Bash'; tool_input = @{ command = $Command } } | ConvertTo-Json -Depth 5 -Compress
    $decision = Invoke-EpicMergeGateDecision -ToolInputRaw $envelope
    return [pscustomobject]@{ Decision = [string]$decision.hookSpecificOutput.permissionDecision; Reason = [string]$decision.hookSpecificOutput.permissionDecisionReason }
}
