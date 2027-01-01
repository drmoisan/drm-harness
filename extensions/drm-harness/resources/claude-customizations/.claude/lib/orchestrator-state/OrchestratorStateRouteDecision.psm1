<#
.SYNOPSIS
    Risk rule and completion checks of the route_decision checkpoint key (issue #1336).

.DESCRIPTION
    PowerShell twin of scripts/dev_tools/_orchestrator_state_route_decision.py: recorded risk
    signals select the small or large route of a standalone orchestrated item, and the completion
    checks compare the record with the selected route. Messages are byte-identical to Python and
    TypeScript and pinned by tests/fixtures/orchestrator_state_route_decision/corpus.json.

    Every name and string value is compared with [string]::Equals and Ordinal. -ceq treats a
    zero-width character as absent, so it would accept a value that the other runtimes reject.

    Every function is pure: it reads no file, starts no process, and never mutates its input.
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path -Path $PSScriptRoot -ChildPath 'OrchestratorStateCheckpointValue.psm1') -Force -ErrorAction Stop

# The closed set of risk signals. It is separate from the model-policy signals.
$script:ROUTE_RISK_SIGNALS = @(
    'gate_or_validator_change',
    'cross_module_contract_change',
    'security_sensitive_change',
    'concurrency_or_ordering',
    'persistent_data_change',
    'classifier_or_model_logic',
    'cause_unknown'
)
$script:ROUTE_DECISION_PREFIX = 'Checkpoint completion validation failed: '

function Test-RouteDecisionText {
    <#
    .SYNOPSIS
        Report whether a value is a string that equals the expected text ordinally.
    .PARAMETER Value
        The parsed JSON value.
    .PARAMETER Expected
        The expected text.
    .OUTPUTS
        System.Boolean
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory = $true)][AllowNull()][object] $Value,
        [Parameter(Mandatory = $true)][string] $Expected
    )

    return (($Value -is [string]) -and [string]::Equals($Value, $Expected, [System.StringComparison]::Ordinal))
}

function Get-RouteDecisionMember {
    <#
    .SYNOPSIS
        Read a member of a parsed JSON object by ordinal name.
    .PARAMETER Owner
        The parsed JSON value expected to be an object.
    .PARAMETER Name
        The member name.
    .OUTPUTS
        System.Collections.Hashtable with keys Present (bool) and Value (object).
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param(
        [Parameter(Mandatory = $true)][AllowNull()][object] $Owner,
        [Parameter(Mandatory = $true)][string] $Name
    )

    if (Test-CheckpointObjectValue -Value $Owner) {
        foreach ($property in $Owner.PSObject.Properties) {
            if ([string]::Equals($property.Name, $Name, [System.StringComparison]::Ordinal)) {
                return @{ Present = $true; Value = $property.Value }
            }
        }
    }
    return @{ Present = $false; Value = $null }
}

function Get-OrchestratorRouteRiskSignal {
    <#
    .SYNOPSIS
        Return the known risk signal names.
    .OUTPUTS
        System.String[]
    #>
    [CmdletBinding()]
    [OutputType([string[]])]
    param()

    return [string[]]@($script:ROUTE_RISK_SIGNALS)
}

function Resolve-OrchestratorRouteDecision {
    <#
    .SYNOPSIS
        Return the route and reason for a recorded signal object.
    .DESCRIPTION
        The route is small only for an object with exactly the known names, each the JSON boolean
        false. Any other value gives large: floor_signal_present for a complete object with a true
        signal, and signals_invalid otherwise. File count is not an input.
    .PARAMETER Signals
        The parsed signals value of the checkpoint.
    .OUTPUTS
        System.Management.Automation.PSCustomObject with route and reason.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory = $true)][AllowNull()][object] $Signals)

    $invalid = [pscustomobject]@{ route = 'large'; reason = 'signals_invalid' }
    if (-not (Test-CheckpointObjectValue -Value $Signals)) { return $invalid }

    $properties = @($Signals.PSObject.Properties)
    if ($properties.Count -ne $script:ROUTE_RISK_SIGNALS.Count) { return $invalid }
    $anyTrue = $false
    # The counts are equal, so the names are complete when each known name is a boolean member.
    foreach ($name in $script:ROUTE_RISK_SIGNALS) {
        $value = (Get-RouteDecisionMember -Owner $Signals -Name $name).Value
        if ($value -isnot [bool]) { return $invalid }
        $anyTrue = $anyTrue -or $value
    }
    if ($anyTrue) { return [pscustomobject]@{ route = 'large'; reason = 'floor_signal_present' } }
    return [pscustomobject]@{ route = 'small'; reason = 'no_floor_signal' }
}

function Get-OrchestratorStateRouteDecisionError {
    <#
    .SYNOPSIS
        Return the completion errors of the route_decision key.
    .DESCRIPTION
        An absent key gives no error, so a checkpoint written before the key existed stays valid. The
        selected route is route_id, or path_selected when route_id is absent.
    .PARAMETER State
        The parsed checkpoint object.
    .OUTPUTS
        System.String[] - the errors in their fixed order.
    #>
    [CmdletBinding()]
    [OutputType([string[]])]
    param([Parameter(Mandatory = $true)][AllowNull()][object] $State)

    $decision = Get-RouteDecisionMember -Owner $State -Name 'route_decision'
    if (-not $decision.Present) { return [string[]]@() }
    if (-not (Test-CheckpointObjectValue -Value $decision.Value)) {
        return [string[]]@("$($script:ROUTE_DECISION_PREFIX)route_decision must be an object.")
    }

    $expected = Resolve-OrchestratorRouteDecision -Signals (Get-RouteDecisionMember -Owner $decision.Value -Name 'signals').Value
    $selected = Get-RouteDecisionMember -Owner $State -Name 'route_id'
    if (-not $selected.Present) { $selected = Get-RouteDecisionMember -Owner $State -Name 'path_selected' }
    $escalatedFrom = (Get-RouteDecisionMember -Owner $decision.Value -Name 'escalated_from').Value
    $escalatedFromSmall = Test-RouteDecisionText -Value $escalatedFrom -Expected 'small'

    $errors = [System.Collections.Generic.List[string]]::new()
    if ($expected.reason -eq 'signals_invalid') {
        # An invalid record has no meaningful route or reason to compare.
        $errors.Add('route_decision.signals must record every known risk signal, and no other, as true or false.')
    } else {
        foreach ($field in @('route', 'reason')) {
            $value = (Get-RouteDecisionMember -Owner $decision.Value -Name $field).Value
            if (-not (Test-RouteDecisionText -Value $value -Expected $expected.$field)) {
                $errors.Add("route_decision.$field must be $($expected.$field).")
            }
        }
    }
    if ($expected.route -eq 'large' -and (Test-RouteDecisionText -Value $selected.Value -Expected 'small')) {
        $errors.Add('route_decision requires route large, but the selected route is small.')
    }
    if ($null -ne $escalatedFrom -and -not $escalatedFromSmall) {
        $errors.Add('route_decision.escalated_from must be absent, null, or small.')
    }
    if ($escalatedFromSmall -and $expected.route -eq 'small') {
        $errors.Add('route_decision.escalated_from small requires route large.')
    }
    return [string[]]@($errors | ForEach-Object { $script:ROUTE_DECISION_PREFIX + $_ })
}

Export-ModuleMember -Function Resolve-OrchestratorRouteDecision, Get-OrchestratorStateRouteDecisionError, Get-OrchestratorRouteRiskSignal
