<#
.SYNOPSIS
    Fixture factories of the UX workflow library tests (issue #1326).

.DESCRIPTION
    Dot-sourced in BeforeAll after UxWorkflow.psm1 is imported. Every simulated record, receipt,
    and state carries fixture = true, and every session, option, slug, repository, and Penpot
    identifier has the fixture- prefix. Files exist only in the in-memory table that a reader
    closes over, and a clock returns a fixed time.
#>

$script:FixtureRemoved = '$REMOVED'
$script:FixtureSlug = 'fixture-checkout'
$script:FixtureRepository = 'fixture-owner/fixture-app'
$script:FixtureOption = 'fixture-option-b'

function ConvertTo-UxFixtureByte {
    <# .SYNOPSIS Return the UTF-8 bytes of a text, or of the JSON form of an object. #>
    [OutputType([byte[]])]
    param([AllowEmptyString()] [object] $Content)

    $text = if ($Content -is [string]) { $Content } else { ConvertTo-Json -InputObject $Content -Depth 12 }
    return , [System.Text.UTF8Encoding]::new($false).GetBytes($text)
}

function ConvertFrom-UxFixtureJson {
    <# .SYNOPSIS Parse JSON text into an editable table. #>
    [OutputType([hashtable])]
    param([string] $Text)

    return ConvertFrom-Json -InputObject $Text -AsHashtable -DateKind String
}

function Get-UxFixtureReader {
    <# .SYNOPSIS Return a byte reader over an in-memory table of path to text, object, or bytes. #>
    [OutputType([scriptblock])]
    param([hashtable] $File, [System.Collections.Generic.List[string]] $Log = [System.Collections.Generic.List[string]]::new())

    $table = @{}
    $visited = $Log
    foreach ($path in $File.PSBase.Keys) {
        $table[$path] = if ($File[$path] -is [byte[]]) { , $File[$path] } else { ConvertTo-UxFixtureByte -Content $File[$path] }
    }
    return {
        param($Path)
        $visited.Add($Path)
        if ($table.ContainsKey($Path)) { return , ([byte[]] $table[$Path]) }
        return $null
    }.GetNewClosure()
}

function Get-UxFixtureClock {
    <# .SYNOPSIS Return a clock that always returns one fixed UTC time. #>
    [OutputType([scriptblock])]
    param([string] $At = '2026-12-31T00:15:00Z')

    $instant = [datetimeoffset]::Parse($At, [cultureinfo]::InvariantCulture).UtcDateTime
    return { $instant }.GetNewClosure()
}

function Edit-UxFixture {
    <# .SYNOPSIS Set or remove fields of a fixture table by dotted path, in order of path. #>
    [OutputType([hashtable])]
    param([hashtable] $InputObject, [AllowNull()] [System.Collections.IDictionary] $Edit)

    if ($null -eq $Edit) { return $InputObject }
    foreach ($path in @($Edit.Keys | Sort-Object)) {
        $parents = @($path -split '\.')
        $target = $InputObject
        foreach ($name in @($parents | Select-Object -SkipLast 1)) { $target = $target[$name] }
        if ($Edit[$path] -is [string] -and $Edit[$path] -ceq $script:FixtureRemoved) { $target.Remove($parents[-1]) } else { $target[$parents[-1]] = $Edit[$path] }
    }
    return $InputObject
}

function Get-UxFixturePenpot {
    <# .SYNOPSIS Return one labeled Penpot reference. #>
    [OutputType([hashtable])]
    param([string] $ExportPath = '.dev/ux/fixture-checkout/evidence/fixture-board.png')

    return @{ file_id = 'fixture-file-1'; page_id = 'fixture-page-1'; board_id = 'fixture-board-1'; export_path = $ExportPath }
}

function Get-UxFixtureRecord {
    <# .SYNOPSIS Return a valid approval record of one gate, labeled as a fixture. #>
    [OutputType([hashtable])]
    param([string] $Gate = 'G1', [string] $ManifestSha256 = ('b' * 64), [string] $Slug = $script:FixtureSlug)

    $number = [int] $Gate.Substring(1)
    return @{
        schema_version         = 1
        gate                   = $Gate
        scope                  = @{ repository = $script:FixtureRepository; workflow_slug = $Slug }
        option                 = $script:FixtureOption
        manifest_sha256        = $ManifestSha256
        receipt                = @{
            receipt_sha256 = "$number" * 64
            session        = "fixture-session-$number"
            recorded_at    = '2026-12-31T00:00:00Z'
            expires_at     = '2026-12-31T00:30:00Z'
        }
        approved_at            = '2026-12-31T00:10:00Z'
        accepted_uncertainties = @()
        next_permitted_scope   = @('none', 'none', 'preview', 'production')[$number - 1]
        depends_on             = @(if ($number -gt 1) { "gate:G$($number - 1)" })
        source                 = 'owner_receipt'
        fixture                = $true
    }
}

function Get-UxFixtureReceipt {
    <# .SYNOPSIS Return the receipt that matches a fixture record, labeled as a fixture. #>
    [OutputType([hashtable])]
    param([hashtable] $Record)

    $receipt = $Record.receipt.Clone()
    $receipt.gate = $Record.gate
    $receipt.option = $Record.option
    $receipt.repository = $Record.scope.repository
    $receipt.workflow_slug = $Record.scope.workflow_slug
    $receipt.fixture = $true
    return $receipt
}

function Get-UxFixtureLookup {
    <# .SYNOPSIS Return a receipt lookup over fixture receipts, keyed by receipt hash. #>
    [OutputType([scriptblock])]
    param([AllowNull()] [hashtable[]] $Receipt, [System.Collections.Generic.List[string]] $Log = [System.Collections.Generic.List[string]]::new())

    $table = @{}
    $visited = $Log
    foreach ($item in $Receipt) { if ($item) { $table[$item.receipt_sha256] = $item } }
    return {
        param($ReceiptSha256, $Session)
        $visited.Add("$ReceiptSha256|$Session")
        return $table[$ReceiptSha256]
    }.GetNewClosure()
}

function Get-UxFixtureState {
    <# .SYNOPSIS Return a ux-state table in which no gate is started, labeled as a fixture. #>
    [OutputType([hashtable])]
    param([string] $Slug = $script:FixtureSlug)

    $gates = @{}
    foreach ($gate in 'G1', 'G2', 'G3', 'G4') { $gates[$gate] = @{ status = 'not_started'; approval_record_path = $null; manifest_sha256 = $null; depends_on = @() } }
    return @{
        schema_version      = 1
        artifact_type       = 'ux-state'
        workflow_slug       = $Slug
        repository          = $script:FixtureRepository
        profile_id          = $null
        record_root         = ".dev/ux/$Slug/"
        stage               = 'structure'
        gates               = $gates
        pending_decision    = $null
        blocked_reason      = 'none'
        blocker_detail      = $null
        remaining_questions = @('Which widths are in scope?')
        target_refs         = @('src/checkout')
        blocking_findings   = @()
        next_action         = 'Prepare the structure alternatives.'
        last_updated        = '2026-12-31T00:20:00Z'
        fixture             = $true
    }
}

function Get-UxFixtureRun {
    <#
    .SYNOPSIS
        Return a consistent in-memory run: state, records, receipts, and files of the approved gates.
    .DESCRIPTION
        Each approved gate Gn has one evidence file and, with -WithPenpot, one Penpot export. The
        record, the manifest, and the state hold the same manifest hash.
    #>
    [OutputType([hashtable])]
    param([string[]] $Approved = @('G1'), [hashtable] $DependsOn = @{}, [switch] $WithPenpot, [string] $Slug = $script:FixtureSlug)

    $run = @{ State = (Get-UxFixtureState -Slug $Slug); Record = @{}; Receipt = @{}; File = @{}; ManifestPath = @{}; fixture = $true }
    foreach ($gate in $Approved) {
        $evidence = ".dev/ux/$Slug/evidence/fixture-$gate.md"
        $run.File[$evidence] = "fixture evidence of $gate"
        $arguments = @{ Gate = $gate; WorkflowSlug = $Slug; EvidencePaths = @($evidence) }
        if ($WithPenpot) {
            $export = ".dev/ux/$Slug/evidence/fixture-$gate.png"
            $run.File[$export] = "fixture export of $gate"
            $arguments.Penpot = @(Get-UxFixturePenpot -ExportPath $export)
        }
        $manifest = New-UxApprovalManifest @arguments -ByteReader (Get-UxFixtureReader -File $run.File)
        $record = Get-UxFixtureRecord -Gate $gate -ManifestSha256 $manifest.Sha256 -Slug $Slug
        if ($DependsOn.ContainsKey($gate)) { $record.depends_on = @($record.depends_on) + @($DependsOn[$gate]) }
        $recordPath = ".dev/ux/$Slug/approvals/$gate-1.json"
        $run.ManifestPath[$gate] = ".dev/ux/$Slug/approvals/$gate-1.manifest.json"
        $run.File[$run.ManifestPath[$gate]] = $manifest.Text
        $run.File[$recordPath] = $record
        $run.Record[$gate] = $record
        $run.Receipt[$gate] = Get-UxFixtureReceipt -Record $record
        $run.State.gates[$gate] = @{ status = 'approved'; approval_record_path = $recordPath; manifest_sha256 = $manifest.Sha256; depends_on = @($record.depends_on) }
    }
    return $run
}

function Invoke-UxFixtureRecordCheck {
    <#
    .SYNOPSIS
        Validate the record of one gate of a fixture run; -Override replaces call arguments.
    #>
    [OutputType([pscustomobject])]
    param([hashtable] $Run, [string] $Gate = 'G1', [hashtable] $Override = @{})

    $arguments = @{
        Record               = $Run.Record[$Gate]
        ExpectedRepository   = $script:FixtureRepository
        ExpectedWorkflowSlug = $script:FixtureSlug
        ExpectedGate         = $Gate
        ExpectedOption       = $script:FixtureOption
        ManifestPath         = $Run.ManifestPath[$Gate]
        ReceiptLookup        = Get-UxFixtureLookup -Receipt @($Run.Receipt.Values)
        ByteReader           = Get-UxFixtureReader -File $Run.File
        Clock                = Get-UxFixtureClock
        AllowFixture         = $true
    }
    foreach ($name in $Override.Keys) { $arguments[$name] = $Override[$name] }
    return Test-UxApprovalRecord @arguments
}
