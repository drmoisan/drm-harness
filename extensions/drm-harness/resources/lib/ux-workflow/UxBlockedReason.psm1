<#
.SYNOPSIS
    Blocker classification of the UX workflow library (issue #1326).

.DESCRIPTION
    The lists equal those of .claude/lib/orchestrator-state/OrchestratorState.psm1, which the
    published Codex copy of this library cannot reach; a Pester parity test pins them.

.NOTES
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$script:MechanicalBlockedReason = [string[]]@(
    'spawn_agent_unavailable', 'delegation_launch_failed', 'delegate_no_receipt'
    'delegate_contract_incomplete', 'validator_failed', 'user_requested_stop'
)
$script:NonMechanicalBlockedReason = [string[]]@(
    'premise_falsified', 'external_dependency', 'policy_hold', 'awaiting_ci', 'human_decision_required'
)

function Get-UxBlockerClassification {
    <#
    .SYNOPSIS
        Classify a blocked_reason as not_blocked, waiting_for_human, technical_failure, or external_dependency.
    .DESCRIPTION
        none is not_blocked, human_decision_required is waiting_for_human, a mechanical reason is
        technical_failure, and every other non-mechanical reason is external_dependency. Any other
        value raises an error that names it.
    .PARAMETER BlockedReason
        The blocked_reason value of ux-state.json, compared case-sensitively.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [AllowEmptyString()] [string] $BlockedReason)

    if ($BlockedReason -ceq 'none') { return 'not_blocked' }
    if ($BlockedReason -ceq 'human_decision_required') { return 'waiting_for_human' }
    if ($script:MechanicalBlockedReason -ccontains $BlockedReason) { return 'technical_failure' }
    if ($script:NonMechanicalBlockedReason -ccontains $BlockedReason) { return 'external_dependency' }
    throw "Unknown blocked_reason '$BlockedReason'."
}

Export-ModuleMember -Function @('Get-UxBlockerClassification')
