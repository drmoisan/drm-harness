<#
.SYNOPSIS
    Loader of the synthetic Electron, React, and sidecar fixture application (issue #1330).

.DESCRIPTION
    Dot-sourced in BeforeAll of the UX acceptance tests. It reads the text files of
    tests/fixtures/ux_electron_react_sidecar and builds the virtual repository of the workflow
    sample in memory: each file at its virtual path, PNG bytes that are generated here, the approval
    records and manifests, and the run state. Every approval, receipt, and Penpot response is a
    fixture. Nothing is written to disk, and no program is started.

    A test file calls Restore-UxAcceptanceModule in AfterAll, which removes each module that the
    loader and the hooks imported. Every variable of the loader belongs to the script scope of the
    test file that dot-sources it, and ends with it.
#>

$script:AcceptanceRepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
$script:AcceptanceFixtureRoot = Join-Path $script:AcceptanceRepoRoot 'tests/fixtures/ux_electron_react_sidecar'
$script:AcceptanceRoot = '/synthetic-worktrees/fixture-app'
$script:AcceptanceUserProfile = '/synthetic-profiles/fixture-user'
$script:AcceptanceStatePath = 'artifacts/orchestration/ux-state.json'
$script:AcceptanceStage = @{ G1 = 'structure'; G2 = 'visual'; G3 = 'interaction'; G4 = 'complete' }
$script:AcceptanceGate = [string[]]@('G1', 'G2', 'G3', 'G4')

foreach ($name in 'ux-workflow/UxWorkflow.psm1', 'ux-workflow/UxCommon.psm1', 'ux-workflow/UxImplementationHandoff.psm1', 'ux-approval/UxApprovalReceipt.psm1', 'ux-approval/UxApprovalReceiptLookup.psm1', 'ux-evidence/UxEvidenceCapture.psm1', 'ux-evidence/UxPenpotJournal.psm1', 'ux-evidence/UxPenpotObservation.psm1') {
    Import-Module (Join-Path $script:AcceptanceRepoRoot ".claude/lib/$name") -ErrorAction Stop
}
. (Join-Path $script:AcceptanceRepoRoot 'tests/scripts/claude-lib/ux-workflow/UxWorkflow.Fixtures.ps1')
. (Join-Path $script:AcceptanceRepoRoot 'tests/scripts/claude-lib/ux-workflow/UxImplementationHandoff.Fixtures.ps1')
. (Join-Path $script:AcceptanceRepoRoot 'tests/scripts/claude-lib/ux-evidence/UxEvidence.Fixtures.ps1')

function Restore-UxAcceptanceModule {
    <# .SYNOPSIS Remove every module that the loader, the writer, or a hook imported. #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Removes the modules of the test session only.')]
    param()

    $imported = 'UxPenpotJournal', 'UxPenpotObservation', 'UxEvidenceCapture', 'UxImplementationHandoff', 'UxApprovalReceiptLookup', 'UxApprovalReceipt', 'UxGateState', 'UxWorkflow', 'UxCommon', 'HookTargetWorktree', 'HookPayload'
    Remove-Module -Name $imported -Force -ErrorAction SilentlyContinue
}

function Get-UxAcceptanceData {
    <# .SYNOPSIS Return the parsed fixture-manifest.json as an editable table. #>
    [OutputType([hashtable])]
    param()

    return ConvertFrom-UxFixtureJson -Text ([System.IO.File]::ReadAllText((Join-Path $script:AcceptanceFixtureRoot 'fixture-manifest.json')))
}

function Get-UxAcceptanceFile {
    <# .SYNOPSIS Return the virtual repository without records: each fixture file as its bytes, the generated captures, and the profile selection. #>
    [OutputType([hashtable])]
    param([hashtable] $Data = (Get-UxAcceptanceData))

    $file = @{ '.dev/ux/application-profile.json' = @{ schema_version = 1; profile_id = 'electron-react-sidecar' } }
    foreach ($source in $Data.files.Keys) { $file[$Data.files[$source]] = [System.IO.File]::ReadAllBytes((Join-Path $script:AcceptanceFixtureRoot $source)) }
    foreach ($capture in $Data.captures) { $file[$capture.path] = Get-FixturePng -Width $capture.width -Height $capture.height }
    foreach ($name in 'electron-react-sidecar', 'web-react') {
        $path = ".claude/lib/ux-workflow/profiles/$name.json"
        $file[$path] = [System.IO.File]::ReadAllBytes((Join-Path $script:AcceptanceRepoRoot $path))
    }
    return $file
}

function Add-UxAcceptanceApproval {
    <#
    .SYNOPSIS
        Record one fixture approval in a run: the manifest over its evidence, the record, the receipt, and the gate state.
    .PARAMETER Approval
        An object of the approvals list; by default the one of the gate.
    .PARAMETER Receipt
        The receipt that the record refers to; by default the fixture receipt of the gate.
    .PARAMETER Foundation
        Record the approval in the table Foundation of the run only, and leave its gate state unchanged.
    #>
    param([hashtable] $Run, [string] $Gate, [hashtable] $Approval, [System.Collections.IDictionary] $Receipt, [switch] $Foundation)

    if (-not $Approval) { $Approval = $Run.Data.approvals | Where-Object { $_.gate -ceq $Gate } }
    if (-not $Receipt) { $Receipt = $Run.Data.receipts | Where-Object { $_.gate -ceq $Gate } }
    $slug = if ($Foundation) { $Approval.workflow_slug } else { $Run.State.workflow_slug }
    $manifest = New-UxApprovalManifest -Gate $Gate -WorkflowSlug $slug -EvidencePaths $Approval.evidence -ByteReader (Get-UxFixtureReader -File $Run.File)
    $recordPath = ".dev/ux/$slug/approvals/$Gate-1.json"
    $record = @{
        schema_version         = 1
        gate                   = $Gate
        scope                  = @{ repository = $Run.State.repository; workflow_slug = $slug }
        option                 = $Approval.option
        manifest_sha256        = $manifest.Sha256
        receipt                = @{ receipt_sha256 = $Receipt.receipt_sha256; session = $Receipt.session; recorded_at = $Receipt.recorded_at; expires_at = $Receipt.expires_at }
        approved_at            = $Approval.approved_at
        accepted_uncertainties = @($Approval.accepted_uncertainties)
        next_permitted_scope   = @{ G1 = 'none'; G2 = 'none'; G3 = 'preview'; G4 = 'production' }[$Gate]
        depends_on             = @($Approval.depends_on)
        source                 = 'owner_receipt'
        fixture                = $true
    }
    if ($Approval.ContainsKey('candidate_lineage')) { $record.candidate_lineage = @($Approval.candidate_lineage) }
    if ($Approval.ContainsKey('reuses')) { $record.reuses = @($Approval.reuses) }
    $Run.File[$recordPath] = $record
    $Run.File[$recordPath.Replace('.json', '.manifest.json')] = $manifest.Text
    if ($Foundation) { $Run.Foundation[$recordPath] = $record; return }
    $Run.Record[$Gate] = $record
    $Run.Receipt[$Gate] = Get-UxFixtureReceipt -Record $record
    $Run.ManifestPath[$Gate] = $recordPath.Replace('.json', '.manifest.json')
    $Run.State.gates[$Gate] = @{ status = 'approved'; approval_record_path = $recordPath; manifest_sha256 = $manifest.Sha256; depends_on = @($record.depends_on) }
    $Run.State.stage = $script:AcceptanceStage[$Gate]
}

function Get-UxAcceptanceRun {
    <#
    .SYNOPSIS
        Return the fixture run of the workflow sample with the gates up to -Through approved.
    .DESCRIPTION
        The tables are live, as those of Get-UxFixtureRun: a test changes them before it builds seams.
        The default run keeps the manifest hashes that fixture-manifest.json states, so a changed
        fixture file is found as a hash mismatch.
    .PARAMETER Through
        The last approved gate, or an empty text for a run without an approval.
    .PARAMETER Repository
        Replaces the fixed repository value of the fixture state.
    #>
    [OutputType([hashtable])]
    param([ValidateSet('', 'G1', 'G2', 'G3', 'G4')] [string] $Through = 'G4', [string] $Repository)

    $data = Get-UxAcceptanceData
    $run = @{ Data = $data; State = $data.ux_state; Record = @{}; Receipt = @{}; ManifestPath = @{}; Foundation = @{}; File = (Get-UxAcceptanceFile -Data $data); HandoffInput = $data.handoff_input; fixture = $true }
    if ($Repository) { $run.State.repository = $Repository }
    $stated = @{}
    foreach ($gate in $script:AcceptanceGate) {
        $stated[$gate] = $run.State.gates[$gate].manifest_sha256
        $run.State.gates[$gate] = @{ status = 'not_started'; approval_record_path = $null; manifest_sha256 = $null; depends_on = @() }
    }
    $run.State.stage = 'brief'
    foreach ($gate in $script:AcceptanceGate) {
        if ([string]::CompareOrdinal($gate, $Through) -gt 0) { break }
        Add-UxAcceptanceApproval -Run $run -Gate $gate
        $run.State.gates[$gate].manifest_sha256 = $stated[$gate]
    }
    $run.File[$script:AcceptanceStatePath] = $run.State
    return $run
}

function Get-UxAcceptanceReader {
    <# .SYNOPSIS Return a byte reader that takes an absolute path of the synthetic worktree, or a relative one. #>
    [OutputType([scriptblock])]
    param([AllowNull()] [hashtable] $Run)

    $read = Get-UxFixtureReader -File $(if ($Run) { $Run.File } else { @{} })
    $prefix = "$($script:AcceptanceRoot)/"
    return { param($Path) return , (& $read $Path.Replace('\', '/').Replace($prefix, '')) }.GetNewClosure()
}

function Get-UxAcceptanceApprovalCheck {
    <# .SYNOPSIS Validate the record of one gate of a run; -Override replaces call arguments. #>
    [OutputType([pscustomobject])]
    param([hashtable] $Run, [string] $Gate, [hashtable] $Override = @{})

    $argument = @{
        Record = $Run.Record[$Gate]; ExpectedRepository = $Run.State.repository; ExpectedWorkflowSlug = $Run.State.workflow_slug; ExpectedGate = $Gate
        ExpectedOption = ($Run.Data.approvals | Where-Object { $_.gate -ceq $Gate }).option; ManifestPath = $Run.ManifestPath[$Gate]
        ReceiptLookup = Get-UxFixtureLookup -Receipt @($Run.Receipt.Values); ByteReader = Get-UxFixtureReader -File $Run.File
        Clock = Get-UxFixtureClock -At '2026-12-31T12:00:00Z'; AllowFixture = $true
    }
    foreach ($name in $Override.Keys) { $argument[$name] = $Override[$name] }
    return Test-UxApprovalRecord @argument
}

function Invoke-UxAcceptanceHandoff {
    <#
    .SYNOPSIS
        Run the handoff command line in process over a run and return its exit code, both streams, and the files.
    .PARAMETER Io
        The seams of an earlier result, for a second run over the files that it left.
    #>
    [OutputType([pscustomobject])]
    param([hashtable] $Run, [hashtable] $Io = (Get-UxHandoffFixtureSeam -Fixture $Run), [scriptblock] $ReceiptLookup)

    . (Join-Path $script:AcceptanceRepoRoot '.claude/lib/ux-workflow/Invoke-UxImplementationHandoff.ps1')
    if ($ReceiptLookup) { $Io.Seam.ReceiptLookup = $ReceiptLookup }
    $Io.Seam.RepositoryRoot = $script:AcceptanceRoot
    $output = [System.IO.StringWriter]::new()
    $failure = [System.IO.StringWriter]::new()
    $exitCode = Invoke-UxHandoffCommand -WorkflowSlug 'sample' -SliceNumber '1' -StandardOutput $output -StandardError $failure -Seam $Io.Seam -AllowFixture
    return [pscustomobject]@{ ExitCode = $exitCode; Output = $output.ToString(); ErrorText = $failure.ToString(); Io = $Io; EntryByte = $Io.File[$script:HandoffEntryPath] }
}

function Get-UxAcceptancePromptPayload {
    <# .SYNOPSIS Return the fixture envelope of one prompt: UserPromptExpansion on Claude, UserPromptSubmit on Codex. #>
    [OutputType([string])]
    param([string] $Runtime, [string] $Command = 'ux-approve', [string] $Argument)

    $envelope = @{ session_id = 'fixture-owner-session'; cwd = $script:AcceptanceRoot; fixture = $true }
    if ($Runtime -ceq 'claude') {
        $envelope += @{ hook_event_name = 'UserPromptExpansion'; expansion_type = 'slash_command'; command_name = $Command; command_args = $Argument; prompt = "/$Command $Argument" }
    } else {
        $envelope += @{ hook_event_name = 'UserPromptSubmit'; turn_id = 'fixture-turn'; prompt = "`$$Command $Argument" }
    }
    return ConvertTo-Json -InputObject $envelope -Compress
}

function Invoke-UxAcceptanceCapture {
    <#
    .SYNOPSIS
        Run the approval capture hook of one runtime in process on a fixture envelope.
    .PARAMETER Store
        In-memory receipt store: path to bytes. The hook writes its receipt there and nowhere else.
    .OUTPUTS
        The result of Invoke-UxApprovalCaptureHook: ExitCode and Output.
    #>
    [OutputType([pscustomobject])]
    param([string] $Runtime, [string] $Payload, [AllowNull()] [hashtable] $Run, [hashtable] $Store, [string] $At)

    . (Join-Path $script:AcceptanceRepoRoot ".$Runtime/hooks/record-ux-approval.ps1")
    $active = $null -ne $Run
    $root = $script:AcceptanceRoot
    $userProfile = $script:AcceptanceUserProfile
    $receipts = $Store
    $argument = @{
        WorktreeResolver = { $root }.GetNewClosure()
        StateExists      = { $active }.GetNewClosure()
        ByteReader       = Get-UxAcceptanceReader -Run $Run
        Clock            = Get-UxFixtureClock -At $At
        ProfileResolver  = { $userProfile }.GetNewClosure()
        DirectoryCreator = { }
        FileExists       = { param($Path) $receipts.ContainsKey($Path.Replace('\', '/')) }.GetNewClosure()
        FileWriter       = { param($Path, [byte[]] $Byte) $receipts[$Path.Replace('\', '/')] = $Byte }.GetNewClosure()
    }
    return Invoke-UxApprovalCaptureHook -PayloadRaw $Payload -SessionRoot $script:AcceptanceRoot @argument
}

function Invoke-UxAcceptanceBoundary {
    <#
    .SYNOPSIS
        Run the write-boundary hook of one runtime in process on one fixture tool call.
    .PARAMETER Tool
        File for the file tool of the runtime (Write, or apply_patch), or Bash.
    .PARAMETER Target
        The repository-relative path of a file tool, or the whole Bash command.
    .OUTPUTS
        PSCustomObject with Reason (the deny text, or empty) and Silent (the hook emitted nothing).
    #>
    [OutputType([pscustomobject])]
    param([string] $Runtime, [ValidateSet('File', 'Bash')] [string] $Tool, [string] $Target, [AllowNull()] [hashtable] $Run)

    . (Join-Path $script:AcceptanceRepoRoot ".$Runtime/hooks/enforce-ux-write-boundary.ps1")
    $envelope = if ($Tool -ceq 'Bash') { @{ tool_name = 'Bash'; tool_input = @{ command = $Target } } }
    elseif ($Runtime -ceq 'claude') { @{ tool_name = 'Write'; tool_input = @{ file_path = "$($script:AcceptanceRoot)/$Target"; content = 'fixture' } } }
    else { @{ tool_name = 'apply_patch'; tool_input = @{ command = "*** Begin Patch`n*** Add File: $Target`n+fixture`n*** End Patch" } } }
    $envelope.cwd = $script:AcceptanceRoot
    $payload = ConvertTo-Json -InputObject $envelope -Compress -Depth 4
    $active = $null -ne $Run
    $listing = "worktree $($script:AcceptanceRoot)`nbranch refs/heads/fixture-main`n"
    $userProfile = $script:AcceptanceUserProfile
    $argument = @{
        StateExists         = { $active }.GetNewClosure()
        ByteReader          = Get-UxAcceptanceReader -Run $Run
        WorktreeListInvoker = { $listing }.GetNewClosure()
        ProfileResolver     = { $userProfile }.GetNewClosure()
        ProfileRoot         = '.claude/lib/ux-workflow/profiles'
    }
    if ($Runtime -ceq 'claude') {
        $result = Invoke-UxWriteBoundaryHook -SessionRoot $script:AcceptanceRoot -ReadPayload { $payload }.GetNewClosure() -DecisionArgument $argument
        $reason = if ($result.Output) { [string] (ConvertFrom-Json -InputObject $result.Output -AsHashtable).hookSpecificOutput['permissionDecisionReason'] } else { '' }
        return [pscustomobject]@{ Reason = $reason; Silent = -not $result.Output }
    }
    $result = Invoke-UxWriteBoundaryHook -PayloadRaw $payload -SessionRoot $script:AcceptanceRoot -DecisionArgument $argument
    return [pscustomobject]@{ Reason = [string] $result.Stderr; Silent = $result.ExitCode -eq 0 -and -not $result.Stdout -and -not $result.Stderr }
}
