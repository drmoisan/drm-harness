<#
.SYNOPSIS
    Fixture factories of the UX implementation handoff writer tests (issue #1330).

.DESCRIPTION
    Dot-sourced in BeforeAll after UxWorkflow.Fixtures.ps1. Every simulated approval, receipt, and
    Penpot reference is a fixture and carries fixture = true. Files exist only in the in-memory table
    of a fixture, which the seams read and write, and the clock returns a fixed time after the
    fixture receipts expired.
#>

$script:HandoffStatePath = 'artifacts/orchestration/ux-state.json'
$script:HandoffInputPath = '.dev/ux/sample/handoff/handoff-input.json'
$script:HandoffCitationPath = '.dev/ux/sample/handoff/handoff-citations.json'
$script:HandoffEntryPath = '.dev/potential/2026-12-31-ux-sample-slice-1.md'

function Get-UxHandoffFixtureInput {
    <# .SYNOPSIS Return a complete handoff input of the workflow sample, slice 1. #>
    [OutputType([hashtable])]
    param()

    return @{
        workflow_slug                   = 'sample'
        slice_number                    = 1
        screen_state_transition_mapping = @(@{ screen = 'Settings'; states = @('loading', 'ready'); transitions = 'loading to ready' })
        components_styles_tokens_assets = @('SettingsPanel', 'token color.surface')
        platform_boundaries             = @{
            electron_main     = 'The main process keeps window lifecycle.'
            electron_preload  = 'The preload script exposes settings.read only.'
            electron_renderer = 'The renderer holds no Node access.'
            react             = 'State stays in the settings store.'
            sidecar_http_ipc  = 'GET /settings keeps its response shape.'
        }
        acceptance_criteria             = @(
            @{ criterion = 'The ready state shows each saved value.'; evidence = 'Component test of SettingsPanel' }
            @{ criterion = 'A failed load offers a retry.'; evidence = @('Renderer test', 'Screenshot at 390 px') }
        )
        first_slice                     = 'Read-only settings panel.'
        exclusions                      = @('Editing of settings')
    }
}

function Set-UxHandoffFixtureManifest {
    <# .SYNOPSIS Rebuild the manifest of one gate over other evidence and carry its hash into the record and the state. #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Changes one in-memory fixture only.')]
    param([hashtable] $Fixture, [string] $Gate, [string[]] $EvidencePath, [hashtable[]] $Penpot)

    $argument = @{ Gate = $Gate; WorkflowSlug = 'sample'; EvidencePaths = $EvidencePath }
    if ($Penpot) { $argument.Penpot = $Penpot }
    $manifest = New-UxApprovalManifest @argument -ByteReader (Get-UxFixtureReader -File $Fixture.File)
    $Fixture.File[$Fixture.ManifestPath[$Gate]] = $manifest.Text
    $Fixture.Record[$Gate].manifest_sha256 = $manifest.Sha256
    $Fixture.State.gates[$Gate].manifest_sha256 = $manifest.Sha256
}

function Get-UxHandoffFixture {
    <#
    .SYNOPSIS
        Return an in-memory run of the workflow sample with G1 to G4 approved and a complete handoff input.
    .DESCRIPTION
        The tables are live: a test changes State, Record, Receipt, HandoffInput, or File before it
        calls Get-UxHandoffFixtureSeam, which renders them to bytes.
    #>
    [OutputType([hashtable])]
    param([hashtable] $DependsOn = @{}, [switch] $WithPenpot)

    $fixture = Get-UxFixtureRun -Approved 'G1', 'G2', 'G3', 'G4' -Slug 'sample' -DependsOn $DependsOn -WithPenpot:$WithPenpot
    $fixture.File[$script:HandoffStatePath] = $fixture.State
    $fixture.HandoffInput = Get-UxHandoffFixtureInput
    return $fixture
}

function Set-UxHandoffFixtureDefect {
    <# .SYNOPSIS Change a fixture so that one check of the writer refuses it with the named code. #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Changes one in-memory fixture only.')]
    param([hashtable] $Fixture, [string] $Code)

    switch -CaseSensitive ($Code) {
        'STATE_MISSING' { $Fixture.State.workflow_slug = 'other-flow' }
        'G4_NOT_APPROVED' { $Fixture.State.gates.G4.status = 'in_review' }
        'APPROVAL_RECORD_INVALID' { $Fixture.Receipt.Remove('G4') }
        'UPSTREAM_GATE_NOT_CURRENT' { $Fixture.State.gates.G1.status = 'stale' }
        'MANIFEST_HASH_MISMATCH' { $Fixture.File['.dev/ux/sample/evidence/fixture-G2.md'] = 'changed after the approval' }
        'BLOCKING_FINDING_OPEN' { $Fixture.State.blocking_findings = @(@{ id = 'F-1'; gate = 'G4'; disposition = 'open' }) }
        'HANDOFF_INPUT_INCOMPLETE' { $Fixture.HandoffInput.Remove('exclusions') }
        'TARGET_EXISTS_DIFFERENT' { $Fixture.File[$script:HandoffEntryPath] = 'another entry' }
        default { throw "unknown code $Code" }
    }
}

function Get-UxHandoffFixtureSeam {
    <#
    .SYNOPSIS
        Return the writer seams over one fixture, and the logs of the paths that each seam received.
    .OUTPUTS
        Hashtable with Seam, File (path to bytes, which WriteText fills), and Log.
    #>
    [OutputType([hashtable])]
    param([hashtable] $Fixture, [AllowNull()] [string] $RoutingText = '{ "development_docs_root": ".dev" }')

    $log = @{}
    foreach ($name in 'ReadBytes', 'ReadText', 'WriteText', 'TestPath', 'DocsRootReadText', 'DocsRootTestDirectory', 'Receipt') { $log[$name] = [System.Collections.Generic.List[string]]::new() }
    $file = @{}
    foreach ($path in $Fixture.File.PSBase.Keys) { $file[$path] = if ($Fixture.File[$path] -is [byte[]]) { , $Fixture.File[$path] } else { ConvertTo-UxFixtureByte -Content $Fixture.File[$path] } }
    if ($null -ne $Fixture.HandoffInput) { $file[$script:HandoffInputPath] = ConvertTo-UxFixtureByte -Content $Fixture.HandoffInput }
    $routing = if ($PSBoundParameters.ContainsKey('RoutingText') -and [string]::IsNullOrEmpty($RoutingText)) { $null } else { $RoutingText }
    $seam = @{
        ReadBytes             = { param($Path) $log.ReadBytes.Add($Path); if ($file.ContainsKey($Path)) { return , ([byte[]] $file[$Path]) } return $null }.GetNewClosure()
        ReadText              = { param($Path) $log.ReadText.Add($Path); if ($file.ContainsKey($Path)) { return [System.Text.Encoding]::UTF8.GetString($file[$Path]) } return $null }.GetNewClosure()
        WriteText             = { param($Path, $Text) $log.WriteText.Add($Path); $file[$Path] = [System.Text.UTF8Encoding]::new($false).GetBytes($Text) }.GetNewClosure()
        TestPath              = { param($Path) $log.TestPath.Add($Path); return $file.ContainsKey($Path) }.GetNewClosure()
        Clock                 = Get-UxFixtureClock -At '2026-12-31T12:00:00Z'
        DocsRootReadText      = { param($Path) $log.DocsRootReadText.Add($Path); return $routing }.GetNewClosure()
        DocsRootTestDirectory = { param($Path) $log.DocsRootTestDirectory.Add($Path); return $Path -ceq '.dev' }.GetNewClosure()
        ReceiptLookup         = Get-UxFixtureLookup -Receipt @($Fixture.Receipt.Values) -Log $log.Receipt
    }
    return @{ Seam = $seam; File = $file; Log = $log }
}
