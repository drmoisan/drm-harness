<#
.SYNOPSIS
    Routing-contract dispatch for the orchestrator SubagentStop hook validate-orchestrator-output.ps1 (issue #903).

.DESCRIPTION
    Dot-sourced by validate-orchestrator-output.ps1 through a guarded load whose catch records the
    failure with Add-HookDependencyFailure, so a missing or broken copy of this file blocks the
    hook instead of failing open. It defines Test-OrchestratorCheckpointStructure and
    Invoke-RoutingContractValidation, moved unchanged from the main hook file to keep that file
    under the 500-line cap. It also defines the two checkpoint predicates that decide how a routing
    failure re-enters (issue #1333): Test-OrchestratorOutputCompletionClaim reports whether a
    checkpoint claims completion, and Test-OrchestratorOutputRecordedHalt reports whether it records
    a valid halt.

    The default Invoker of Invoke-RoutingContractValidation resolves
    ../lib/orchestrator-state/OrchestratorStateCompletion.psm1 from $PSScriptRoot, which is the
    same directory for this dot-sourced file as for the main hook. The file starts no process
    and invokes no Python.
#>

function Test-OrchestratorCheckpointStructure {
    <#
    .SYNOPSIS
        Type-scoped structural check for the epic and parallel checkpoint types.
    .DESCRIPTION
        PD-3 implementation. The Python reference exposes no validation surface for
        `epic-orchestrator-state` or `parallel-orchestrator-state` under this hook's
        flag pair: argparse rejects the pair and exits 2 without running a single
        check, so parity is UNDEFINED in this region. Rather than inherit an
        undefined behavior, this hook defines it: the checkpoint must exist, parse
        as JSON, and have an object root. That is the largest assertion that holds
        for every checkpoint type without importing a schema this hook does not own.

        Deliberately NOT applied here:
          - the standard-checkpoint REQUIRED_STATE_KEYS presence block, whose key
            set belongs to the standard checkpoint and would produce false
            ROUTING_CONTRACT_BLOCKED verdicts against a well-formed epic or
            parallel checkpoint (defect D-1),
          - the model-routing gate, whose receipts live on the standard checkpoint.

        The check fails closed: a missing file, unreadable content, invalid JSON, or
        a non-object root all yield ExitCode 1 with the load error as Output.
    .PARAMETER CheckpointPath
        The path to the checkpoint JSON file.
    .OUTPUTS
        System.Collections.Hashtable with keys ExitCode (int, 0 or 1) and Output (string).
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param(
        [Parameter(Mandatory = $true)]
        [string] $CheckpointPath
    )

    # Get-OrchestratorStateCheckpoint already implements exactly the three
    # structural conditions (exists, parses, object root) and reports each as a
    # fail-closed Error string, so the structural leg reuses it rather than
    # duplicating the load contract.
    $loaded = Get-OrchestratorStateCheckpoint -CheckpointPath $CheckpointPath
    if (-not $loaded.Ok) {
        return @{ ExitCode = 1; Output = $loaded.Error }
    }

    return @{ ExitCode = 0; Output = '' }
}

function Test-OrchestratorOutputCompletionClaim {
    <#
    .SYNOPSIS
        Returns $true when a checkpoint claims completion.
    .DESCRIPTION
        The terms are those of Test-CompletionAsserted in enforce-completion-consistency.ps1:
        next_step complete, S12_complete in completed_steps, or step8_status, step9_status, or
        step10_status completed. String fields are trimmed and compared without case. That entry
        hook cannot be dot-sourced alone, so the terms are restated here and a parity test compares
        the two functions.
    .PARAMETER Checkpoint
        The parsed checkpoint, or $null.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory = $true)] [AllowNull()] [object] $Checkpoint)

    if ($null -eq $Checkpoint) { return $false }
    $names = @($Checkpoint.PSObject.Properties.Name)
    $claims = [ordered]@{ next_step = 'complete'; step8_status = 'completed'; step9_status = 'completed'; step10_status = 'completed' }
    foreach ($name in $claims.Keys) {
        if ($names -contains $name -and ([string]$Checkpoint.$name).Trim() -eq $claims[$name]) { return $true }
    }
    if ($names -contains 'completed_steps') {
        foreach ($step in $Checkpoint.completed_steps) {
            if (([string]$step) -eq 'S12_complete') { return $true }
        }
    }
    return $false
}

function Test-OrchestratorOutputRecordedHalt {
    <#
    .SYNOPSIS
        Returns $true when an orchestrator-state checkpoint records a valid halt.
    .DESCRIPTION
        A valid halt has a string blocked_reason other than none, no error from
        Get-OrchestratorStateUnconditionalError (required keys, status and blocked_reason
        vocabularies, and optional record shapes), and no completion claim. Every other artifact
        type, and any exception, returns $false, so the caller keeps its block-always decision.
        The value type is tested here because the unconditional check accepts null and a
        one-element array that holds a valid reason. The check judges structure, not truth.
    .PARAMETER Checkpoint
        The parsed checkpoint, or $null.
    .PARAMETER ArtifactType
        The hook's artifact type.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory = $true)] [AllowNull()] [object] $Checkpoint,
        [Parameter(Mandatory = $true)] [AllowEmptyString()] [string] $ArtifactType
    )

    if ($ArtifactType -cne 'orchestrator-state') { return $false }
    try {
        $reason = @($Checkpoint.PSObject.Properties | Where-Object { $_.Name -ceq 'blocked_reason' })
        if ($reason.Count -eq 0 -or $reason[0].Value -isnot [string] -or $reason[0].Value -ceq 'none') { return $false }
        if (Test-OrchestratorOutputCompletionClaim -Checkpoint $Checkpoint) { return $false }
        return (@(Get-OrchestratorStateUnconditionalError -State $Checkpoint).Count -eq 0)
    }
    catch {
        Write-Debug "recorded-halt check failed: $($_.Exception.Message)"
        return $false
    }
}

function Invoke-RoutingContractValidation {
    <#
    .SYNOPSIS
        Runs the portable routing-contract validation against the on-disk
        checkpoint and reports whether it emitted errors.
    .DESCRIPTION
        Invokes the validation through an injectable scriptblock seam. As of issue
        #475 the default Invoker names no interpreter and starts no subprocess: the
        portable PowerShell path is the ONLY path, so the hook behaves identically
        in this repository and in every destination that received only the
        pushed-down `.claude` pack. The former capability-detection probe and the
        interpreter-subprocess leg it guarded are both gone.

        The default Invoker dispatches on ArtifactType:

          orchestrator-state
              the COMPLETE-PARITY completion validation
              (Test-OrchestratorStateCompletionReadiness), a row-by-row port of the
              Python call surface `--require-complete --require-model-routing`.

          epic-orchestrator-state, parallel-orchestrator-state
              the type-scoped structural check
              (Test-OrchestratorCheckpointStructure): exists, parses as JSON,
              object root. PD-3: this is DEFINED behavior in a region where Python
              parity is UNDEFINED (argparse exit 2, zero checks run). It is a
              design decision, not a deferral. The standard-checkpoint
              REQUIRED_STATE_KEYS block and the model-routing gate are deliberately
              not applied, which is the D-1 fix.

          anything else
              fail closed, naming the unsupported type. An unrecognized type must
              never read as a clean pass.

        ArtifactType defaults to 'orchestrator-state' so every existing caller of
        this hook keeps its current behavior.

        Returns a hashtable with keys:
          - HasErrors:  $true only when the validation reported a non-zero exit
                        code; $false when it exited 0. The exit code is the sole
                        discriminator.
          - ErrorText:  the validation's output text, carried through unchanged:
                        the error lines on a failure, empty on a clean pass.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param(
        [Parameter(Mandatory = $true)]
        [string] $CheckpointPath,

        [Parameter(Mandatory = $false)]
        [string] $ArtifactType = 'orchestrator-state',

        [Parameter(Mandatory = $false)]
        [scriptblock] $Invoker = {
            param($Path, $Type)
            switch ($Type) {
                'orchestrator-state' {
                    # Import the portable completion module only when its function is not
                    # already available, so a repeated call (or a test that pre-imports and
                    # mocks the function) does not reload the module and reset the seam.
                    if (-not (Get-Command -Name Test-OrchestratorStateCompletionReadiness -ErrorAction SilentlyContinue)) {
                        Import-Module (Join-Path $PSScriptRoot '../lib/orchestrator-state/OrchestratorStateCompletion.psm1') -Force
                    }
                    $portable = Test-OrchestratorStateCompletionReadiness -CheckpointPath $Path
                    [pscustomobject]@{
                        ExitCode = $portable.ExitCode
                        Output   = $portable.Output
                    }
                }
                { $_ -in @('epic-orchestrator-state', 'parallel-orchestrator-state') } {
                    # PD-3: defined fail-closed structural behavior in an
                    # undefined-parity region. See Test-OrchestratorCheckpointStructure.
                    $structural = Test-OrchestratorCheckpointStructure -CheckpointPath $Path
                    [pscustomobject]@{
                        ExitCode = $structural.ExitCode
                        Output   = $structural.Output
                    }
                }
                default {
                    # Fail closed on an unwired type: an unrecognized artifact type is
                    # not a clean pass.
                    [pscustomobject]@{
                        ExitCode = 1
                        Output   = "orchestrator hook: unsupported artifact type '$Type'; no validation surface is wired for it. Supported types: orchestrator-state, epic-orchestrator-state, parallel-orchestrator-state."
                    }
                }
            }
        }
    )

    $result = & $Invoker $CheckpointPath $ArtifactType
    $exitCode = 0
    if ($null -ne $result -and ($result.PSObject.Properties.Name -contains 'ExitCode')) {
        $exitCode = [int]$result.ExitCode
    }
    $outputText = ''
    if ($null -ne $result -and ($result.PSObject.Properties.Name -contains 'Output')) {
        $outputText = ([string]$result.Output).Trim()
    }

    # The exit code is the complete failure discriminator: every dispatch leg
    # returns a non-zero ExitCode with its error text on failure and ExitCode 0
    # with empty Output on a clean pass, so output text must not influence this
    # decision.
    $hasErrors = ($exitCode -ne 0)
    return @{ HasErrors = $hasErrors; ErrorText = $outputText }
}
