<#
    Row functions of the review guard suites (issue #1376), moved from
    enforce-epic-merge-gate.ReviewGuard.Tests.ps1. Functions only: the file sets no variable and runs no
    command when it is dot-sourced in BeforeAll. Each suite dot-sources the gate and
    EpicMergeGateReview.Cases.Helpers.ps1 and registers its baseline mocks first.
#>

function Invoke-ReviewGuardRow {
    <#
    .SYNOPSIS
        Run one row through the gate and return the decision text and its reason.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][hashtable] $Row)

    $checkpoint = ConvertTo-EpicMergeGateReviewCheckpointJson -Override $Row.Override -Remove $Row.Remove -CiHeadSha $Row.LiveHead
    Mock Get-ChildOrchestratorCheckpointContent -MockWith ({ $checkpoint }.GetNewClosure())
    Register-EpicMergeGateReviewRowSeam -Row $Row
    # An allowed epic-child merge now needs a verified CI run (issue #1130); the child-CI seams are mocked green by name.
    if ($Row.Expected -ceq 'allow') { Register-EpicMergeGateReviewChildCiSeam -HeadSha $Row.LiveHead }
    $envelope = @{ session_id = 'session-1097'; tool_name = 'Bash'; tool_input = @{ command = $Row.Command } } | ConvertTo-Json -Depth 5 -Compress
    $decision = Invoke-EpicMergeGateDecision -ToolInputRaw $envelope
    return [pscustomobject]@{ Decision = [string]$decision.hookSpecificOutput.permissionDecision; Reason = [string]$decision.hookSpecificOutput.permissionDecisionReason }
}

function Get-ReviewGuardRow {
    <#
    .SYNOPSIS
        Return the shared row with the given name.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param([Parameter(Mandatory)][string] $Name)

    return (Get-EpicMergeGateReviewCaseRow | Where-Object { $_.Name -ceq $Name })
}

function Assert-ReviewGuardRow {
    <#
    .SYNOPSIS
        Run one row, and check its decision, its reason, and its process calls.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][hashtable] $Row)

    # Arrange and act
    $result = Invoke-ReviewGuardRow -Row $Row

    # Assert
    if ($Row.Expected -ceq 'allow') {
        $result.Decision | Should -Be 'allow' -Because "reason: $($result.Reason)"
    } else {
        $result.Decision | Should -Be 'deny'
        $result.Reason.StartsWith("EPIC_MERGE_GATE_BLOCKED: $($Row.Expected): ", [System.StringComparison]::Ordinal) | Should -BeTrue -Because $result.Reason
    }
    if ($Row.ReasonNames) { $result.Reason.Contains($Row.ReasonNames) | Should -BeTrue -Because $result.Reason }
    Assert-EpicMergeGateReviewRowProcessCount -Row $Row
}
