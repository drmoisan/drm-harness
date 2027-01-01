<#
.SYNOPSIS
    Finds the running child agents of a stopping agent from SubagentStop payload evidence (issue #1333).

.DESCRIPTION
    Dot-sourced by validate-orchestrator-output.ps1 under the guarded single-statement pattern. An
    agent that ends its turn to wait for a background child has paused, not finished, so its stop
    hook needs to know whether such a child exists.

    The evidence is the background_tasks array of the payload, which the runtime writes, and the
    metadata file the runtime writes for each child beside the parent transcript. The array lists
    every task of the session, including the stopping agent itself and other agents' children, so
    a running entry counts only when its metadata names the stopping agent as parent. Neither the
    checkpoint nor the transcript is read, and a checkpoint field never counts as evidence.

    Every unmet condition and every exception yields no ids, so the caller runs its full check.

.NOTES
    PowerShell 7+. Functions only: no script-scope state, no import, no dot-source, no Python.
    Calls Get-TranscriptPathFromEnvelope (subagentstop-target-worktree.ps1), which the hook loads.
    An agent that can write files could write a metadata file, but it must still name an id that the
    runtime lists as running. This is a policy-level control, not a security control.
    Mirrored byte-identically under extensions/drm-harness/resources/claude-customizations/.
#>

function Get-SubagentStopStringProperty {
    <#
    .SYNOPSIS
        Returns a named property of a parsed JSON object when its value is a string, or $null.
    .DESCRIPTION
        Tests the property value itself. A value that is returned first and tested afterwards would
        let a one-element array that holds a string pass as that string.
    .PARAMETER InputObject
        The parsed JSON value, or $null.
    .PARAMETER Name
        The property name (case-sensitive).
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] [object] $InputObject, [Parameter(Mandatory = $true)] [string] $Name)

    if ($InputObject -isnot [System.Management.Automation.PSCustomObject]) { return $null }
    foreach ($property in $InputObject.PSObject.Properties) {
        if ($property.Name -ceq $Name -and $property.Value -is [string]) { return $property.Value }
    }
    return $null
}

function Get-SubagentStopChildMetadataText {
    <#
    .SYNOPSIS
        File seam: returns the text of a child metadata file, or $null when no file exists.
    .PARAMETER Path
        The metadata file path.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory = $true)] [string] $Path)

    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $null }
    return (Get-Content -LiteralPath $Path -Raw -ErrorAction Stop)
}

function Get-SubagentStopRunningChildId {
    <#
    .SYNOPSIS
        Returns the ids of the running child agents launched by the stopping agent.
    .DESCRIPTION
        Returns no ids unless all of these hold: agent_id is a well-formed id; background_tasks is an
        array; at least one entry is an object with a well-formed id other than agent_id, type
        exactly subagent, and status exactly running; agent_transcript_path has the leaf
        agent-<agent_id>.jsonl; and the entry's agent-<id>.meta.json in the same directory is an
        object whose string parentAgentId equals agent_id. Comparisons are ordinal. Malformed entries
        are skipped and duplicates removed. Without a candidate no file is read. A failure for one
        candidate skips only that candidate. No exception escapes.
    .PARAMETER Envelope
        The parsed SubagentStop envelope, or $null.
    .PARAMETER ReadChildMetadata
        { param($Path) <metadata text or $null> }; defaults to Get-SubagentStopChildMetadataText.
    #>
    [CmdletBinding()]
    [OutputType([string[]])]
    param(
        [AllowNull()] [object] $Envelope,
        [scriptblock] $ReadChildMetadata = { param([string] $Path) Get-SubagentStopChildMetadataText -Path $Path }
    )

    # The pattern admits no path separator, so an id cannot leave the transcript directory.
    $idPattern = '\A[A-Za-z0-9_-]{1,128}\z'
    $ordinal = [System.StringComparison]::Ordinal
    try {
        $agentId = Get-SubagentStopStringProperty -InputObject $Envelope -Name 'agent_id'
        if ($null -eq $agentId -or $agentId -cnotmatch $idPattern) { return [string[]]@() }

        # Read directly: returning the value from a function would unroll a one-element array.
        $tasks = @($Envelope.PSObject.Properties | Where-Object { $_.Name -ceq 'background_tasks' })
        if ($tasks.Count -eq 0 -or $tasks[0].Value -isnot [array]) { return [string[]]@() }

        $candidates = [System.Collections.Generic.List[string]]::new()
        foreach ($entry in $tasks[0].Value) {
            $id = Get-SubagentStopStringProperty -InputObject $entry -Name 'id'
            if ($null -eq $id -or $id -cnotmatch $idPattern -or [string]::Equals($id, $agentId, $ordinal)) { continue }
            if (-not [string]::Equals((Get-SubagentStopStringProperty -InputObject $entry -Name 'type'), 'subagent', $ordinal)) { continue }
            if (-not [string]::Equals((Get-SubagentStopStringProperty -InputObject $entry -Name 'status'), 'running', $ordinal)) { continue }
            if (-not $candidates.Contains($id)) { $candidates.Add($id) }
        }
        if ($candidates.Count -eq 0) { return [string[]]@() }

        if ($null -eq (Get-SubagentStopStringProperty -InputObject $Envelope -Name 'agent_transcript_path')) { return [string[]]@() }
        $transcriptPath = Get-TranscriptPathFromEnvelope -Envelope $Envelope
        if ([string]::IsNullOrWhiteSpace($transcriptPath)) { return [string[]]@() }
        if (-not [string]::Equals([System.IO.Path]::GetFileName($transcriptPath), "agent-$agentId.jsonl", $ordinal)) { return [string[]]@() }
        $directory = [System.IO.Path]::GetDirectoryName($transcriptPath)

        $attributed = [System.Collections.Generic.List[string]]::new()
        foreach ($candidate in $candidates) {
            try {
                $text = & $ReadChildMetadata ([System.IO.Path]::Combine($directory, "agent-$candidate.meta.json"))
                if ([string]::IsNullOrWhiteSpace($text)) { continue }
                $metadata = ConvertFrom-Json -InputObject $text -NoEnumerate -DateKind String -ErrorAction Stop
                if ([string]::Equals((Get-SubagentStopStringProperty -InputObject $metadata -Name 'parentAgentId'), $agentId, $ordinal)) { $attributed.Add($candidate) }
            }
            catch { Write-Debug "child metadata of '$candidate' is unusable: $($_.Exception.Message)" }
        }
        return $attributed.ToArray()
    }
    catch {
        Write-Debug "running-child evidence is unusable: $($_.Exception.Message)"
        return [string[]]@()
    }
}
