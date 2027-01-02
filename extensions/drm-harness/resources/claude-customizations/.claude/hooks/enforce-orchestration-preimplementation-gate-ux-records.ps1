<#
.SYNOPSIS
    UX record path leg of the Claude and Codex preimplementation gates (issue #1327, DD-15).

.DESCRIPTION
    Dot-sourced, guarded, by .claude/hooks/enforce-orchestration-preimplementation-gate.ps1 and
    .codex/hooks/enforce-orchestration-preimplementation-gate.ps1. Test-ImplementationPath of each
    gate calls Test-OrchestrationGateUxRecordPath with the path it already normalized and treats an
    exempt path as not an implementation path, so a file-tool write of a UX record does not require
    a ready orchestrator-state.json. The copies under .claude/hooks, .codex/hooks, and both bundles
    are byte-identical.

    Exempt path forms (the JSON record files of the gated UX workflow, and nothing else):

      .dev/ux/application-profile.json
      .dev/ux/<workflow-slug>/approvals/<gate>-<sequence>.json
      .dev/ux/<workflow-slug>/approvals/<gate>-<sequence>.manifest.json
      .dev/ux/<workflow-slug>/handoff/handoff-input.json

    <workflow-slug> is one kebab-case segment, <gate> is G1 to G4, and <sequence> is a positive
    integer with no leading zero. The comparison is case-sensitive and the path must end there.
    The form matches at the start of the path or after a /, so the absolute spelling of a path is
    classified as its repository-relative spelling is. Every other path under .dev/ux/, including
    a code file and a JSON file with another name, keeps its classification by extension.

    A .. segment is never exempt: a path with a segment equal to .. is not exempt, wherever the
    segment stands.

    The exemption gives no approval authority. It is a path classification only: an approval is
    valid only when its receipt lookup succeeds, and the gate does not read the record.

    git add and git commit are not exempted: staging and committing a UX record remain
    implementation operations of the gate.

.NOTES
    Compatible with PowerShell 7+. The file holds one function, imports nothing, and reads no file,
    no environment variable, and no clock.
#>

$script:OrchestrationGateUxRecordPattern = '(?:^|/)\.dev/ux/(?:application-profile\.json|[a-z0-9]+(?:-[a-z0-9]+)*/(?:approvals/G[1-4]-[1-9][0-9]*(?:\.manifest)?|handoff/handoff-input)\.json)\z'

function Test-OrchestrationGateUxRecordPath {
    <#
    .SYNOPSIS
        Return true when a normalized path is an exempt UX record path.
    .PARAMETER NormalizedPath
        The path with forward slashes, as the gate normalized it.
    .OUTPUTS
        Boolean. False when any segment equals .., otherwise the result of the pattern match.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $NormalizedPath
    )

    if (($NormalizedPath -split '/') -ccontains '..') { return $false }
    return $NormalizedPath -cmatch $script:OrchestrationGateUxRecordPattern
}
