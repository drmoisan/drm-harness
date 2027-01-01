<#
.SYNOPSIS
    Pure route helpers shared by the batch-budget hooks.

.DESCRIPTION
    Defines the functions that read the selected route from orchestrator checkpoint
    text and decide whether that checkpoint selects an orchestrated path without a
    production-file cap. The file is dot-sourced by the PowerShell and Python batch-budget hooks and
    has no entry point. The Claude and Codex runtime copies of this file are
    byte-identical, and a parity test holds them identical. None of the functions
    reads a file or an environment variable; the checkpoint text is supplied by the
    caller.

.NOTES
    Compatible with PowerShell 7+.
#>

function ConvertFrom-BatchBudgetCheckpoint {
    <#
    .SYNOPSIS
        Parses orchestrator checkpoint text into a checkpoint object.
    .DESCRIPTION
        Returns the parsed object only when the text is a JSON object. Null or
        whitespace text, text that is not parseable JSON, and JSON whose root is not
        an object all return $null. Performs no file or environment access.
    .PARAMETER CheckpointText
        Raw text of the orchestrator checkpoint file.
    #>
    [CmdletBinding()]
    [OutputType([psobject])]
    param(
        [AllowNull()]
        [AllowEmptyString()]
        [string] $CheckpointText
    )

    if ([string]::IsNullOrWhiteSpace($CheckpointText)) {
        return $null
    }

    try {
        $parsed = ConvertFrom-Json -InputObject $CheckpointText -ErrorAction Stop
    } catch {
        Write-Verbose "Ignoring unparseable orchestrator checkpoint text: $($_.Exception.Message)"
        return $null
    }

    if ($parsed -is [System.Management.Automation.PSCustomObject]) {
        return $parsed
    }

    return $null
}

function Get-BatchBudgetSelectedRoute {
    <#
    .SYNOPSIS
        Returns the route selected by an orchestrator checkpoint.
    .DESCRIPTION
        Uses route_id when the checkpoint has that key, otherwise path_selected. The
        value is returned only when it is a non-blank string; every other case,
        including unparseable text, returns an empty string.
    .PARAMETER CheckpointText
        Raw text of the orchestrator checkpoint file.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [AllowNull()]
        [AllowEmptyString()]
        [string] $CheckpointText
    )

    $checkpoint = ConvertFrom-BatchBudgetCheckpoint -CheckpointText $CheckpointText
    if ($null -eq $checkpoint) {
        return ''
    }

    $propertyNames = @($checkpoint.PSObject.Properties.Name)
    $rawRoute = $null
    if ($propertyNames -contains 'route_id') {
        $rawRoute = $checkpoint.route_id
    } elseif ($propertyNames -contains 'path_selected') {
        $rawRoute = $checkpoint.path_selected
    }

    if ($rawRoute -is [string] -and -not [string]::IsNullOrWhiteSpace($rawRoute)) {
        return $rawRoute
    }

    return ''
}

function Test-BatchBudgetLargePathRoute {
    <#
    .SYNOPSIS
        Reports whether an orchestrator checkpoint selects a path without a file cap.
    .DESCRIPTION
        Returns $true only when the checkpoint parses to an object, next_step is not
        complete, completed_steps does not contain S12_complete, and the selected route
        is large, remediation, or preparation (case-sensitive), or is small with a valid
        small decision (issue #1336): route_decision.signals holds exactly the known
        risk signals, each false, route_decision.route is small, and
        route_decision.escalated_from is absent or null. The small decision is compared
        ordinally, because -ceq ignores zero-width characters. No input causes an
        exception; any failure returns $false.
    .PARAMETER CheckpointText
        Raw text of the orchestrator checkpoint file.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [AllowNull()]
        [AllowEmptyString()]
        [string] $CheckpointText
    )

    try {
        $checkpoint = ConvertFrom-BatchBudgetCheckpoint -CheckpointText $CheckpointText
        if ($null -eq $checkpoint) {
            return $false
        }

        $route = Get-BatchBudgetSelectedRoute -CheckpointText $CheckpointText
        if (-not (@('large', 'remediation', 'preparation') -ccontains $route)) {
            $ordinal = [System.StringComparison]::Ordinal
            $members = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)
            foreach ($member in $checkpoint.PSObject.Properties) { $members[$member.Name] = $member.Value }
            if (-not [string]::Equals($route, 'small', $ordinal) -or $members['route_decision'] -isnot [System.Management.Automation.PSCustomObject]) {
                return $false
            }

            $decision = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)
            foreach ($member in $members['route_decision'].PSObject.Properties) { $decision[$member.Name] = $member.Value }
            if ($decision['route'] -isnot [string] -or -not [string]::Equals($decision['route'], 'small', $ordinal) -or $null -ne $decision['escalated_from'] -or $decision['signals'] -isnot [System.Management.Automation.PSCustomObject]) {
                return $false
            }

            # These names equal Get-OrchestratorRouteRiskSignal; a test holds them equal.
            $riskSignals = @('gate_or_validator_change', 'cross_module_contract_change', 'security_sensitive_change', 'concurrency_or_ordering', 'persistent_data_change', 'classifier_or_model_logic', 'cause_unknown')
            $signals = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)
            foreach ($member in $decision['signals'].PSObject.Properties) { $signals[$member.Name] = $member.Value }
            if ($signals.Count -ne $riskSignals.Count) {
                return $false
            }
            foreach ($name in $riskSignals) {
                if ($signals[$name] -isnot [bool] -or $signals[$name]) { return $false }
            }
        }

        $propertyNames = @($checkpoint.PSObject.Properties.Name)
        if ($propertyNames -contains 'next_step' -and $checkpoint.next_step -is [string] -and $checkpoint.next_step -ceq 'complete') {
            return $false
        }

        if ($propertyNames -contains 'completed_steps' -and (@($checkpoint.completed_steps) -ccontains 'S12_complete')) {
            return $false
        }

        return $true
    } catch {
        Write-Verbose "Treating the orchestrator checkpoint as direct mode: $($_.Exception.Message)"
        return $false
    }
}
