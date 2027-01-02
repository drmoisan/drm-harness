<#
    Row partition for suites that divide one row set over several test files (issue #1376). The function is
    pure. Dot-source this file in BeforeDiscovery to select the rows of a file, and in BeforeAll for a case
    that checks the partition.
#>

function Select-TestRowPartition {
    <#
    .SYNOPSIS
        Return the rows of one part: each row whose zero-based index modulo PartCount is Part - 1.
    .DESCRIPTION
        Every row is in exactly one part, and a row that is added later gets a part without a change here.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][AllowEmptyCollection()][object[]] $Row,
        [Parameter(Mandatory)][int] $Part,
        [Parameter(Mandatory)][int] $PartCount
    )

    if ($Part -lt 1 -or $Part -gt $PartCount) { throw "Part $Part is outside the range 1 to $PartCount." }
    for ($index = $Part - 1; $index -lt $Row.Count; $index += $PartCount) { $Row[$index] }
}
