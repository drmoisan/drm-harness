<#
    Fixture functions of the DocsValidation suites (issue #1376), moved from DocsValidation.Tests.ps1.
    Functions only: the file sets no variable and runs no command when it is dot-sourced in BeforeAll. The
    caller imports the docs modules and DocsLedger.TestSupport.psm1 and sets the script variables Composed,
    Revision, IssuedAt, ProfilePath, Actor, Utf8, and Paths.
#>

function Get-TestByte {
    param([object] $Document)
    , $script:Utf8.GetBytes((ConvertTo-DocsJsonText -Value $Document -Indented))
}

function Get-TestArtifact {
    # Builds the Artifact map of Invoke-DocsValidation; an omitted document is an absent artifact.
    param([object] $Snapshot, [object] $Ledger, [object] $Matrix, [object] $PinSet, [object] $ProfileDocument)
    $map = [ordered]@{}
    if ($null -ne $ProfileDocument) { $map['docs-profile'] = @{ Path = $script:ProfilePath; Bytes = (Get-TestByte -Document $ProfileDocument) } }
    $map['surface-inventory-snapshot'] = $(if ($null -eq $Snapshot) { $null } else { @{ Path = $script:Paths['surface-inventory-snapshot']; Bytes = (Get-TestByte -Document $Snapshot) } })
    $map['docs-coverage-ledger'] = $(if ($null -eq $Ledger) { $null } else { @{ Path = $script:Paths['docs-coverage-ledger']; Bytes = (Get-TestByte -Document $Ledger) } })
    $map['docs-parity-matrix'] = $(if ($null -eq $Matrix) { $null } else { @{ Path = $script:Paths['docs-parity-matrix']; Bytes = (Get-TestByte -Document $Matrix) } })
    $map['docs-evidence-pin'] = $(if ($null -eq $PinSet) { $null } else { @{ Path = $script:Paths['docs-evidence-pin']; Bytes = (Get-TestByte -Document $PinSet) } })
    $map
}

function Get-TestView {
    param([object] $Snapshot)
    $bytes = Get-TestByte -Document $Snapshot
    ConvertTo-DocsSnapshotView -Snapshot (ConvertFrom-DocsJsonText -Text $script:Utf8.GetString($bytes)).Value -SnapshotSha256 (Get-DocsBytesSha256Hex -Bytes $bytes)
}

function Get-TestCompleteLedger {
    # A documented entry per element plus the precision-limit entry, with the snapshot bytes digest.
    param([object] $Snapshot, [string] $PagePath = 'docs/reference/Cli.md')
    $view = Get-TestView -Snapshot $Snapshot
    $entries = @(foreach ($id in @($view.Element.Keys | Sort-Object)) { New-DocsLedgerEntry -Element $view.Element[$id] -Disposition 'documented' -PageBinding @(@{ page_path = $PagePath; anchor = $null }) -Actor $script:Actor })
    $entries += @(foreach ($id in @($view.PrecisionLimit.Keys | Sort-Object)) { New-DocsPrecisionLimitEntry -Limit $view.PrecisionLimit[$id] -Owner 'docs-team' -Target 'Next release' -Actor $script:Actor })
    New-DocsLedgerTestLedger -SnapshotSha256 $view.Sha256 -Entry $entries
}

function Get-TestCompleteSet {
    # A consistent ledger, matrix, pin collection and profile over the snapshot: every element documented on
    # PagePath with a current pin, the required dimensions pass, the precision limit deferred.
    param([object] $Snapshot, [bool] $AllowDeferred = $true, [long] $MaxStalePages = 0, [string] $PagePath = 'docs/reference/Cli.md', [string[]] $RequiredDimension = @('exists', 'accurate', 'owner_assigned'))
    $view = Get-TestView -Snapshot $Snapshot
    $ledger = Get-TestCompleteLedger -Snapshot $Snapshot -PagePath $PagePath
    $ledgerSha256 = Get-DocsBytesSha256Hex -Bytes (Get-TestByte -Document $ledger)
    $pins = @(foreach ($id in @($view.Element.Keys | Sort-Object)) { New-DocsEvidencePin -Element $view.Element[$id] -PagePath $PagePath -Revision $view.Revision -PinnedAt $script:IssuedAt -Actor $script:Actor })
    $rows = @(foreach ($pin in $pins) {
            $dimension = @{
                exists         = [ordered]@{ state = 'pass'; rationale = $null; evidence_pin_ids = [string[]]@() }
                accurate       = [ordered]@{ state = 'pass'; rationale = $null; evidence_pin_ids = [string[]]@($pin['pin_id']) }
                owner_assigned = [ordered]@{ state = 'pass'; rationale = $null; evidence_pin_ids = [string[]]@() }
            }
            New-DocsLedgerTestRow -Element $view.Element[$pin['element_id']] -PagePath $PagePath -Dimension $dimension
        })
    @{
        View    = $view
        Ledger  = $ledger
        Matrix  = (New-DocsLedgerTestMatrix -SnapshotSha256 $view.Sha256 -LedgerSha256 $ledgerSha256 -Row $rows)
        PinSet  = (New-DocsLedgerTestPinSet -Pin $pins)
        Profile = (New-DocsLedgerTestProfile -AllowDeferred $AllowDeferred -MaxStalePages $MaxStalePages -RequiredParityDimension $RequiredDimension)
    }
}

function Invoke-TestSet {
    param([string] $Mode, [hashtable] $Set, [object] $Snapshot, [string] $Revision = $script:Revision, [string[]] $PagePath = @('docs/reference/Cli.md'))
    Invoke-TestValidation -Mode $Mode -Artifact (Get-TestArtifact -Snapshot $Snapshot -Ledger $Set.Ledger -Matrix $Set.Matrix -PinSet $Set.PinSet -ProfileDocument $Set.Profile) -Revision $Revision -ProfileDocument $Set.Profile -PagePath $PagePath
}

function Invoke-TestValidation {
    param([string] $Mode, [System.Collections.IDictionary] $Artifact, [string] $Revision = $script:Revision, [object] $ProfileDocument, [string[]] $PagePath = @('docs/reference/Cli.md'))
    $document = if ($null -eq $ProfileDocument) { New-DocsLedgerTestProfile } else { $ProfileDocument }
    Invoke-DocsValidation -Mode $Mode -Revision $Revision -IssuedAt $script:IssuedAt -ProfileText (ConvertTo-DocsJsonText -Value $document) -ProfilePath $script:ProfilePath -Artifact $Artifact -PagePath $PagePath -ComposedSchemaSet $script:Composed
}

function Get-TestCode {
    param([object[]] $Finding, [string] $Code)
    , @($Finding | Where-Object { $_['code'] -ceq $Code })
}

function Get-TestReceiptFindingCount {
    param([object] $Receipt)
    (Test-DocsArtifactText -ArtifactKind 'docs-validation-receipt' -JsonText (ConvertTo-DocsJsonText -Value $Receipt) -ComposedSchemaSet $script:Composed).Count
}
