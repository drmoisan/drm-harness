<#
    Fixture functions of the DocsLedgerCommands.UpdateLedger suites (issue #1376), moved from
    DocsLedgerCommands.UpdateLedger.Tests.ps1. Functions only: the file sets no variable and runs no command
    when it is dot-sourced in BeforeAll. The caller imports the docs modules and
    DocsLedger.TestSupport.psm1, dot-sources Invoke-DocsCommand.ps1, and sets the script variables Actor,
    IssuedAt, Page, ProfilePath, LedgerPath, MatrixPath, PinPath, and Common.
#>

function Get-TestText {
    param([object] $Document)
    ConvertTo-DocsJsonText -Value $Document -Indented
}

function Get-TestView {
    param([object] $Snapshot)
    $text = Get-TestText -Document $Snapshot
    ConvertTo-DocsSnapshotView -Snapshot (ConvertFrom-DocsJsonText -Text $text).Value -SnapshotSha256 (Get-DocsSha256Hex -Text $text)
}

function Get-TestCompleteSet {
    # A consistent ledger, matrix and pin collection: every element documented on the page with a current pin.
    param([object] $Snapshot)
    $view = Get-TestView -Snapshot $Snapshot
    $ids = @($view.Element.Keys | Sort-Object)
    $entries = @(foreach ($id in $ids) { New-DocsLedgerEntry -Element $view.Element[$id] -Disposition 'documented' -PageBinding @(@{ page_path = $script:Page; anchor = $null }) -Actor $script:Actor })
    $entries += @(foreach ($id in @($view.PrecisionLimit.Keys | Sort-Object)) { New-DocsPrecisionLimitEntry -Limit $view.PrecisionLimit[$id] -Owner 'docs-team' -Target 'Next release' -Actor $script:Actor })
    # Entries in ordinal element_id order, the order Merge-DocsLedgerEntry writes, so an identical entry changes no text.
    $sorted = [System.Collections.Generic.SortedDictionary[string, object]]::new([System.StringComparer]::Ordinal)
    foreach ($entry in $entries) { $sorted[[string] $entry['element_id']] = $entry }
    $ledger = New-DocsLedgerTestLedger -SnapshotSha256 $view.Sha256 -Entry @($sorted.Values)
    $pins = @(foreach ($id in $ids) { New-DocsEvidencePin -Element $view.Element[$id] -PagePath $script:Page -Revision $view.Revision -PinnedAt $script:IssuedAt -Actor $script:Actor })
    $rows = @(foreach ($pin in $pins) {
            $dimension = @{
                exists         = [ordered]@{ state = 'pass'; rationale = $null; evidence_pin_ids = [string[]]@() }
                accurate       = [ordered]@{ state = 'pass'; rationale = $null; evidence_pin_ids = [string[]]@($pin['pin_id']) }
                owner_assigned = [ordered]@{ state = 'pass'; rationale = $null; evidence_pin_ids = [string[]]@() }
            }
            New-DocsLedgerTestRow -Element $view.Element[$pin['element_id']] -PagePath $script:Page -Dimension $dimension
        })
    @{
        View   = $view
        Ids    = $ids
        Ledger = $ledger
        Matrix = (New-DocsLedgerTestMatrix -SnapshotSha256 $view.Sha256 -LedgerSha256 (Get-DocsSha256Hex -Text (Get-TestText -Document $ledger)) -Row $rows)
        PinSet = (New-DocsLedgerTestPinSet -Pin $pins)
    }
}

function New-TestEstate {
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Pure in-memory fixture factory in a test file; it changes no system state.')]
    param([object] $Snapshot = (New-DocsLedgerTestSnapshot), [hashtable] $Set, [switch] $NoLedger, [switch] $NoMatrix, [switch] $NoPins)
    $files = [ordered]@{ 'docs/reference/Cli.md' = '# Cli'; $script:ProfilePath = (Get-TestText -Document (New-DocsLedgerTestProfile)); 'estate/surface-inventory-snapshot.json' = (Get-TestText -Document $Snapshot) }
    if ($null -ne $Set) {
        if (-not $NoLedger) { $files[$script:LedgerPath] = Get-TestText -Document $Set.Ledger }
        if (-not $NoMatrix) { $files[$script:MatrixPath] = Get-TestText -Document $Set.Matrix }
        if (-not $NoPins) { $files[$script:PinPath] = Get-TestText -Document $Set.PinSet }
    }
    $files
}

function Invoke-TestUpdate {
    # Runs update-ledger with the common actor options; returns @{ Outcome; Envelope; Result }.
    param([string[]] $Argument, [hashtable] $Test, [switch] $Text)
    $outcome = Invoke-DocsCommandCli -Command 'update-ledger' -CommandArgument ($Argument + $script:Common) -Context $Test.Context -Json:(-not $Text)
    $envelope = $null
    if (-not $Text) { $envelope = (ConvertFrom-DocsJsonText -Text $outcome.Stdout).Value }
    @{ Outcome = $outcome; Envelope = $envelope; Result = $(if ($null -eq $envelope) { $null } else { $envelope['result'] }) }
}

function Get-TestWrittenDocument {
    param([hashtable] $Test, [string] $Path)
    (ConvertFrom-DocsJsonText -Text ([System.Text.Encoding]::UTF8.GetString($Test.Files[$Path]))).Value
}

function Get-TestWriteCallCount {
    param([hashtable] $Test)
    @($Test.CallLog | Where-Object { $_.Member -ceq 'WriteText' }).Count
}

function Get-TestCode {
    param([object[]] $Finding, [string] $Code)
    , @($Finding | Where-Object { $_['code'] -ceq $Code })
}
