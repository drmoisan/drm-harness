<#
.SYNOPSIS
    Shared fixture helpers of the Penpot adapter tests (issue #1329).

.DESCRIPTION
    Dot-sourced in BeforeAll. Every observation comes from a labeled synthetic file under
    tests/fixtures/ux-penpot; none is a live Penpot result.
#>

$script:PenpotFolder = (Resolve-Path "$PSScriptRoot/../../../fixtures/ux-penpot").Path
$script:PenpotTarget = @{ file_id = 'fixture-file-0001'; page_id = 'fixture-page-0001'; board_id = 'fixture-board-0001' }
$script:PenpotPayload = @{ shapes = @(@{ name = 'fixture-shape'; properties = @{ fill = '#336699'; width = 120 } }) }
# SHA-256 of the canonical JSON of slug demo, kind create, and the target and payload above.
$script:PenpotOpId = '6769f49c9613019b0a55aec22991b32505ce27a9a6e6ec3a14095d2ed612dc38'
$script:PenpotSvg = '<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10"><rect width="10" height="10"/></svg>'

function Get-PenpotFixture {
    <# .SYNOPSIS Return one fixture as the UX workflow library parses it; -Override replaces fields. #>
    [OutputType([hashtable])]
    param([string] $Name, [hashtable] $Override = @{})

    $fixture = ConvertFrom-UxJsonByte -Byte ([System.IO.File]::ReadAllBytes((Join-Path $script:PenpotFolder "$Name.json")))
    foreach ($key in $Override.Keys) { $fixture[$key] = $Override[$key] }
    return $fixture
}
