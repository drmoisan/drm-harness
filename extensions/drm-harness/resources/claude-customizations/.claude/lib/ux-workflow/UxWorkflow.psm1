<#
.SYNOPSIS
    Root module of the gated UX workflow library (issue #1326).

.DESCRIPTION
    Validates approval records and manifests, and answers gate-state, invalidation, readiness,
    resumption, and application-profile queries. Every file is read through a mandatory
    -ByteReader scriptblock and the time through a mandatory -Clock scriptblock; the library
    supplies no default reader or clock, and no function writes a file.

    Durable record layout (S2), committed by the consuming repository under .dev/ux/<workflow-slug>/:
        brief.md                                     G1 brief
        alternatives/                                candidate structures and directions
        evidence/                                    evidence files listed in manifests
        approvals/<gate>-<sequence>.json             approval record (S3)
        approvals/<gate>-<sequence>.manifest.json    approval manifest (S4)
        corrections.md                               corrections from untagged input changes
        handoff.md                                   engineering handoff
    <sequence> is a positive integer. A new approval for a gate takes the next sequence and never
    overwrites an earlier record. The profile selection is .dev/ux/application-profile.json (S6).
    Approval receipts are never stored in the repository.

    Disclosure (D11): the receipt reference in an approval record prevents an agent from fabricating
    an approval, because only the owner's typed prompt produces a receipt. It is not cryptographic
    authentication. A process that can write the receipt store or the record can forge both, and the
    check proves consistency, not origin.

.NOTES
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot 'UxManifest.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot 'UxApprovalRecord.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot 'UxProfile.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot 'UxGateState.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot 'UxBlockedReason.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot 'UxResumption.psm1') -ErrorAction Stop

Export-ModuleMember -Function @(
    'Get-UxApprovalManifestHash', 'Get-UxReceiptHash', 'New-UxApprovalManifest', 'Test-UxApprovalManifestCurrent'
    'Test-UxApprovalRecord'
    'Get-UxApplicationProfile'
    'Get-UxGateState', 'Read-UxGateState', 'Get-UxInvalidatedGates', 'Test-UxGateReadiness'
    'Get-UxBlockerClassification', 'Get-UxResumptionReport'
)
