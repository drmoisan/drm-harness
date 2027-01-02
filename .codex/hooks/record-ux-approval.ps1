<#
.SYNOPSIS
    Codex UserPromptSubmit hook that records an approval receipt of the gated UX workflow (issue #1327).

.DESCRIPTION
    The hook runs for every submitted prompt. It matches the whole delivered prompt against the fixed
    form <prefix>ux-approve <gate> <option>, where the prefix is / or $, through the receipt library
    parser. The delivered prompt string is the hash input, with no trimming. An envelope with no
    hook_event_name is treated as the registered event; a present value that differs from the
    accepted capture event of the library gives the no-match outcome.

    On a match the hook resolves the worktree that encloses the envelope cwd (otherwise the session
    root), tests for artifacts/orchestration/ux-state.json through the -StateExists seam, reads the
    workflow slug through Read-UxStateDocument, and writes one receipt create-new to the receipt
    store outside the repository through the receipt library. It parses, builds, and writes only
    through ConvertFrom-UxApprovalPrompt, New-UxApprovalReceipt, Get-UxApprovalReceiptStoreRoot, and
    Write-UxApprovalReceipt. turn_id is recorded only when the envelope carries it.

    The hook never blocks the prompt: it exits 0 in every case, never exits 2, writes nothing to
    stderr, and emits no block decision. Its only output is hookSpecificOutput.additionalContext
    text: the gate, the option, and the receipt_sha256 after a write; a statement that no UX run is
    active; or a statement that no receipt was written. A prompt that does not match produces no
    output.

    Limit statement (DD-12): the receipt prevents fabrication by assertion.
    It is not cryptographic authentication.
    A process that writes the store directly is not prevented.
    The controls are policy-level.

.NOTES
    Compatible with PowerShell 7+. The hook reads no environment variable and does not use the
    Codex authority store. Each library is imported from the published .codex/lib copy when it
    exists and from the self-hosted .claude/lib copy otherwise. Each dependency load is wrapped, so
    a failed load is reported as the internal-failure context text and never as a terminating error.
    Mirrored byte-identically under extensions/drm-harness/resources/codex-and-agents-customizations/.
#>
[CmdletBinding()]
param()

$script:UxApprovalCaptureLoadFailure = [System.Collections.Generic.List[string]]::new()
try {
    if (Test-Path -LiteralPath (Join-Path $PSScriptRoot '../lib/ux-approval/UxApprovalReceipt.psm1') -PathType Leaf) {
        Import-Module (Join-Path $PSScriptRoot '../lib/ux-approval/UxApprovalReceipt.psm1') -ErrorAction Stop
    } else {
        Import-Module (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) '.claude/lib/ux-approval/UxApprovalReceipt.psm1') -ErrorAction Stop
    }
} catch { $script:UxApprovalCaptureLoadFailure.Add('UxApprovalReceipt.psm1') }
try {
    if (Test-Path -LiteralPath (Join-Path $PSScriptRoot '../lib/ux-workflow/UxGateState.psm1') -PathType Leaf) {
        Import-Module (Join-Path $PSScriptRoot '../lib/ux-workflow/UxGateState.psm1') -ErrorAction Stop
    } else {
        Import-Module (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) '.claude/lib/ux-workflow/UxGateState.psm1') -ErrorAction Stop
    }
} catch { $script:UxApprovalCaptureLoadFailure.Add('UxGateState.psm1') }
try { . (Join-Path $PSScriptRoot 'hook-target-worktree.ps1') } catch { $script:UxApprovalCaptureLoadFailure.Add('hook-target-worktree.ps1') }

$script:UxApprovalCaptureStatePath = 'artifacts/orchestration/ux-state.json'
$script:UxApprovalCaptureSlugPattern = '^[a-z0-9]+(?:-[a-z0-9]+)*\z'

function Get-UxApprovalCaptureField {
    <#
    .SYNOPSIS
        Return a string field of the parsed envelope, or null when it is absent or not a string.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] [object] $Envelope, [Parameter(Mandatory)] [string] $Name)

    if ($Envelope -isnot [System.Collections.IDictionary] -or -not $Envelope.Contains($Name)) { return $null }
    $value = $Envelope[$Name]
    if ($value -isnot [string]) { return $null }
    return $value
}

function ConvertTo-UxApprovalCaptureResult {
    <#
    .SYNOPSIS
        Return the hook result: exit code 0 and the context JSON, or no output when the text is empty.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([AllowNull()] [AllowEmptyString()] [string] $ContextText)

    if ([string]::IsNullOrEmpty($ContextText)) { return [pscustomobject]@{ ExitCode = 0; Output = $null } }
    $json = [ordered]@{
        hookSpecificOutput = [ordered]@{ hookEventName = 'UserPromptSubmit'; additionalContext = $ContextText }
    } | ConvertTo-Json -Compress -Depth 4
    return [pscustomobject]@{ ExitCode = 0; Output = $json }
}

function Invoke-UxApprovalCaptureHook {
    <#
    .SYNOPSIS
        Decide one UserPromptSubmit envelope and return the exit code and the output text.
    .PARAMETER PayloadRaw
        The raw envelope text from stdin.
    .PARAMETER SessionRoot
        The session root, used when no registered worktree encloses the envelope cwd.
    .PARAMETER WorktreeResolver
        Scriptblock that takes the session root and the envelope cwd and returns the worktree root.
    .PARAMETER StateExists
        Scriptblock that takes the state path and returns true when a file exists there.
    .PARAMETER ByteReader
        Scriptblock that takes a path and returns its raw bytes, or null when it is unreadable.
    .PARAMETER Clock
        Scriptblock that returns the capture time.
    .PARAMETER ProfileResolver
        Scriptblock that returns the user profile path; the library default applies when omitted.
    .PARAMETER DirectoryCreator
        Scriptblock that takes a directory path and creates it with its parents.
    .PARAMETER FileExists
        Scriptblock that takes a file path and returns true when a file exists there.
    .PARAMETER FileWriter
        Scriptblock that takes a file path and a byte array and writes the file create-new.
    .PARAMETER DependencyFailure
        The names of the dependencies that failed to load.
    .OUTPUTS
        PSCustomObject with ExitCode (always 0) and Output (context JSON, or null).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [AllowNull()] [AllowEmptyString()] [string] $PayloadRaw,
        [Parameter(Mandatory)] [string] $SessionRoot,
        [scriptblock] $WorktreeResolver = { param($Root, $Cwd) (Resolve-HookTargetWorktree -SessionRoot $Root -FilePath @($Cwd)).WorktreeRoot },
        [scriptblock] $StateExists = { param($Path) Test-Path -LiteralPath $Path -PathType Leaf },
        [scriptblock] $ByteReader = { param($Path) try { return , [System.IO.File]::ReadAllBytes($Path) } catch { return $null } },
        [scriptblock] $Clock = { [datetime]::UtcNow },
        [scriptblock] $ProfileResolver,
        [scriptblock] $DirectoryCreator = { param($Path) [System.IO.Directory]::CreateDirectory($Path) | Out-Null },
        [scriptblock] $FileExists = { param($Path) [System.IO.File]::Exists($Path) },
        [scriptblock] $FileWriter = {
            param($Path, [byte[]] $Byte)
            $stream = [System.IO.File]::Open($Path, [System.IO.FileMode]::CreateNew, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None)
            try { $stream.Write($Byte, 0, $Byte.Length) } finally { $stream.Dispose() }
        },
        [AllowNull()] [AllowEmptyCollection()] [string[]] $DependencyFailure = @()
    )

    $notWritten = 'No UX approval receipt was written: '
    try {
        $envelope = $null
        try { $envelope = ConvertFrom-Json -InputObject ([string] $PayloadRaw) -AsHashtable -DateKind String -ErrorAction Stop } catch { $envelope = $null }
        if ($envelope -isnot [System.Collections.IDictionary]) {
            return ConvertTo-UxApprovalCaptureResult -ContextText ($notWritten + 'the hook input could not be parsed.')
        }

        # Every prompt reaches this hook; only a prompt that starts with the command form is considered.
        $prompt = Get-UxApprovalCaptureField -Envelope $envelope -Name 'prompt'
        if ($null -eq $prompt -or -not ($prompt.StartsWith('/ux-approve', [System.StringComparison]::Ordinal) -or $prompt.StartsWith('$ux-approve', [System.StringComparison]::Ordinal))) {
            return ConvertTo-UxApprovalCaptureResult -ContextText $null
        }

        if (@($DependencyFailure).Count -gt 0) {
            return ConvertTo-UxApprovalCaptureResult -ContextText ($notWritten + 'a hook dependency failed to load (' + (@($DependencyFailure) -join ', ') + ').')
        }

        # An absent hook_event_name is the registered event; a present value must equal the library constant.
        $parseArgument = @{ Text = $prompt; Runtime = 'codex' }
        if ($envelope.Contains('hook_event_name')) { $parseArgument.EventName = [string] (Get-UxApprovalCaptureField -Envelope $envelope -Name 'hook_event_name') }
        $parsed = ConvertFrom-UxApprovalPrompt @parseArgument
        if (-not $parsed.Matched) { return ConvertTo-UxApprovalCaptureResult -ContextText $null }

        $root = $null
        try { $root = [string] (& $WorktreeResolver $SessionRoot (Get-UxApprovalCaptureField -Envelope $envelope -Name 'cwd')) } catch { $root = $null }
        if ([string]::IsNullOrWhiteSpace($root)) { $root = $SessionRoot }
        $statePath = $root.TrimEnd('/', '\') + '/' + $script:UxApprovalCaptureStatePath

        $present = $true
        try { $present = [bool] (& $StateExists $statePath) } catch { $present = $true }
        if (-not $present) {
            return ConvertTo-UxApprovalCaptureResult -ContextText ($notWritten + "no UX run is active in this worktree ($($script:UxApprovalCaptureStatePath) is absent).")
        }

        $read = Read-UxStateDocument -StatePath $statePath -ByteReader $ByteReader
        $slug = if ($null -ne $read.State) { $read.State['workflow_slug'] } else { $null }
        if ($null -eq $read.State -or $slug -isnot [string] -or $slug -cnotmatch $script:UxApprovalCaptureSlugPattern) {
            return ConvertTo-UxApprovalCaptureResult -ContextText ($notWritten + "$($script:UxApprovalCaptureStatePath) is unreadable or invalid.")
        }

        $rootArgument = @{ RepositoryRoot = $root }
        if ($PSBoundParameters.ContainsKey('ProfileResolver') -and $null -ne $ProfileResolver) { $rootArgument.ProfileResolver = $ProfileResolver }
        $storeRoot = Get-UxApprovalReceiptStoreRoot @rootArgument

        $receiptArgument = @{
            Gate           = $parsed.Gate
            Option         = $parsed.Option
            RepositoryRoot = $root
            Workflow       = $slug
            Prompt         = $prompt
            SessionId      = [string] (Get-UxApprovalCaptureField -Envelope $envelope -Name 'session_id')
            Runtime        = 'codex'
            CaptureEvent   = (Get-UxApprovalReceiptPolicy).AcceptedCaptureEvent['codex']
            Now            = [datetime] (& $Clock)
        }
        $turnId = Get-UxApprovalCaptureField -Envelope $envelope -Name 'turn_id'
        if (-not [string]::IsNullOrEmpty($turnId)) { $receiptArgument.TurnId = $turnId }
        $receipt = New-UxApprovalReceipt @receiptArgument

        $sha256 = Write-UxApprovalReceipt -Receipt $receipt -StoreRoot $storeRoot -DirectoryCreator $DirectoryCreator -FileExists $FileExists -FileWriter $FileWriter
        return ConvertTo-UxApprovalCaptureResult -ContextText "UX approval receipt recorded: gate $($parsed.Gate), option $($parsed.Option), receipt_sha256 $sha256."
    } catch {
        return ConvertTo-UxApprovalCaptureResult -ContextText ($notWritten + 'the receipt could not be built or stored.')
    }
}

if ($MyInvocation.InvocationName -eq '.') {
    return
}

try {
    $uxApprovalCaptureResult = Invoke-UxApprovalCaptureHook -PayloadRaw ([Console]::In.ReadToEnd()) -SessionRoot (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) -DependencyFailure $script:UxApprovalCaptureLoadFailure.ToArray()
    if ($uxApprovalCaptureResult.Output) { [Console]::Out.WriteLine([string] $uxApprovalCaptureResult.Output) }
} catch {
    [Console]::Out.WriteLine('{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"No UX approval receipt was written: the capture hook failed."}}')
}
exit 0
