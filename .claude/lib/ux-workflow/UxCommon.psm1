<#
.SYNOPSIS
    Shared value checks, JSON parsing, and byte-reader access of the UX workflow library.

.DESCRIPTION
    Private helpers of .claude/lib/ux-workflow (issue #1326). UxWorkflow.psm1 exports none of them.

    Files are read only through the caller's byte reader, a scriptblock that takes one path and
    returns the raw bytes, or null when the file is absent or unreadable. A reader returns an
    empty file with the unary comma (return , [byte[]]@()), because PowerShell otherwise turns an
    empty array into null. JSON is parsed with System.Text.Json into case-sensitive hashtables,
    because ConvertFrom-Json changes timestamp strings to DateTime values.

    Value reading: a non-empty string holds at least one character other than space, tab, LF, CR,
    VT, and FF; a schema version is a number equal to 1 and never a boolean; comparisons are
    case-sensitive.

.NOTES
    Mirrored byte-identically into the Claude bundle and the stored Codex copy.
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$script:GateName = [string[]]@('G1', 'G2', 'G3', 'G4')

function Get-UxGateName {
    <#
    .SYNOPSIS
        Return the gate names in review order.
    #>
    [CmdletBinding()]
    [OutputType([string[]])]
    param()

    return $script:GateName
}

function Read-UxByte {
    <#
    .SYNOPSIS
        Read the raw bytes of one file through the byte reader, or null when it is unreadable.
    #>
    [CmdletBinding()]
    [OutputType([byte[]], [object[]])]
    param(
        [Parameter(Mandatory)] [AllowNull()] [AllowEmptyString()] [string] $Path,
        [Parameter(Mandatory)] [scriptblock] $ByteReader
    )

    if ([string]::IsNullOrEmpty($Path)) { return $null }
    $raw = & $ByteReader $Path
    if ($null -eq $raw) { return $null }
    return , ([byte[]]@($raw))
}

function Get-UxByteSha256 {
    <#
    .SYNOPSIS
        Return the SHA-256 of bytes as 64 lowercase hexadecimal characters.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [byte[]] $Byte)

    $algorithm = [System.Security.Cryptography.SHA256]::Create()
    try { $digest = $algorithm.ComputeHash($Byte) } finally { $algorithm.Dispose() }
    return ([System.BitConverter]::ToString($digest) -replace '-', '').ToLowerInvariant()
}

function ConvertFrom-UxJsonElement {
    <#
    .SYNOPSIS
        Convert one System.Text.Json element; objects become case-sensitive hashtables.
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseLiteralInitializerForHashtable', '', Justification = 'JSON object keys are case-sensitive; the @{} literal is case-insensitive, so an ordinal-comparer hashtable is required.')]
    [CmdletBinding()]
    [OutputType([hashtable], [object[]], [string], [int], [double], [bool])]
    param([Parameter(Mandatory)] [System.Text.Json.JsonElement] $Element)

    switch ($Element.ValueKind) {
        'Object' {
            $table = [hashtable]::new([System.StringComparer]::Ordinal)
            foreach ($member in $Element.EnumerateObject()) {
                $table[$member.Name] = ConvertFrom-UxJsonElement -Element $member.Value
            }
            return $table
        }
        'Array' {
            $list = [System.Collections.Generic.List[object]]::new()
            foreach ($item in $Element.EnumerateArray()) { $list.Add((ConvertFrom-UxJsonElement -Element $item)) }
            return , $list.ToArray()
        }
        'String' { return $Element.GetString() }
        'Number' {
            $number = $Element.GetDouble()
            if ($number -eq [Math]::Floor($number) -and [Math]::Abs($number) -le [int]::MaxValue) { return [int] $number }
            return $number
        }
        'True' { return $true }
        'False' { return $false }
        default { return $null }
    }
}

function ConvertFrom-UxJsonByte {
    <#
    .SYNOPSIS
        Parse JSON bytes whose root is an object into a hashtable, or return null for anything else.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [byte[]] $Byte)

    try {
        $document = [System.Text.Json.JsonDocument]::Parse([System.ReadOnlyMemory[byte]]::new($Byte))
        try { $value = ConvertFrom-UxJsonElement -Element $document.RootElement } finally { $document.Dispose() }
    } catch [System.Text.Json.JsonException], [System.InvalidOperationException] {
        # Invalid JSON, or a string that is not valid UTF-8; the caller reports its own reason code.
        return $null
    }
    if ($value -is [hashtable]) { return $value }
    return $null
}

function Test-UxObject {
    <#
    .SYNOPSIS
        Return true for a dictionary or a PSCustomObject.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] [object] $Value)

    return ($Value -is [System.Collections.IDictionary]) -or ($Value -is [System.Management.Automation.PSCustomObject])
}

function Test-UxList {
    <#
    .SYNOPSIS
        Return true for a list value; a string and a dictionary are not lists.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] [object] $Value)

    return ($Value -is [System.Collections.IList])
}

function Test-UxField {
    <#
    .SYNOPSIS
        Return true when an object holds a field of exactly this name, compared case-sensitively.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] [object] $InputObject, [Parameter(Mandatory)] [string] $Name)

    # PSBase reaches the key list even when the dictionary holds an entry named Keys.
    if ($InputObject -is [System.Collections.IDictionary]) { return @($InputObject.PSBase.Keys) -ccontains $Name }
    if (-not (Test-UxObject -Value $InputObject)) { return $false }
    return @($InputObject.PSObject.Properties | ForEach-Object { $_.Name }) -ccontains $Name
}

function Get-UxField {
    <#
    .SYNOPSIS
        Return the value of a field, or null when the object does not hold it.
    #>
    [CmdletBinding()]
    [OutputType([object], [object[]])]
    param([AllowNull()] [object] $InputObject, [Parameter(Mandatory)] [string] $Name)

    if (-not (Test-UxField -InputObject $InputObject -Name $Name)) { return $null }
    if ($InputObject -is [System.Collections.IDictionary]) { $value = $InputObject[$Name] } else { $value = $InputObject.PSObject.Properties[$Name].Value }
    # The unary comma keeps a list value intact, including an empty list.
    return , $value
}

function Test-UxNonEmptyString {
    <#
    .SYNOPSIS
        Return true for a string that holds a character other than space, tab, LF, CR, VT, and FF.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] [object] $Value)

    return ($Value -is [string]) -and ($Value -cmatch '[^ \t\n\r\v\f]')
}

function Test-UxNonEmptyStringList {
    <#
    .SYNOPSIS
        Return true for a list, which may be empty, whose every entry is a non-empty string.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] [object] $Value)

    if (-not (Test-UxList -Value $Value)) { return $false }
    foreach ($entry in $Value) {
        if (-not (Test-UxNonEmptyString -Value $entry)) { return $false }
    }
    return $true
}

function Test-UxInteger {
    <#
    .SYNOPSIS
        Return true for a number with an integral value; a boolean is not a number.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] [object] $Value)

    if ($Value -isnot [int] -and $Value -isnot [long] -and $Value -isnot [double] -and $Value -isnot [decimal]) { return $false }
    return ([double] $Value) -eq [Math]::Floor([double] $Value)
}

function Test-UxPositiveInteger {
    <#
    .SYNOPSIS
        Return true for an integral number from 1 to the largest 32-bit integer.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] [object] $Value)

    return (Test-UxInteger -Value $Value) -and ($Value -ge 1) -and ($Value -le [int]::MaxValue)
}

function Test-UxSchemaVersion {
    <#
    .SYNOPSIS
        Return true for a number equal to 1. The type is checked first, because $true -eq 1 is true.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] [object] $Value)

    return (Test-UxInteger -Value $Value) -and ($Value -eq 1)
}

function Test-UxPattern {
    <#
    .SYNOPSIS
        Return true for a string that matches a named whole-string form.
    .DESCRIPTION
        Gate is G1 to G4, Slug is lowercase kebab-case, and Sha256 is 64 lowercase hexadecimal
        characters. Each pattern ends with \z, so a trailing newline does not match.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [AllowNull()] [object] $Value,
        [Parameter(Mandatory)] [ValidateSet('Gate', 'Slug', 'Sha256')] [string] $Form
    )

    $pattern = @{ Gate = '^G[1-4]\z'; Slug = '^[a-z0-9]+(?:-[a-z0-9]+)*\z'; Sha256 = '^[0-9a-f]{64}\z' }[$Form]
    return ($Value -is [string]) -and ($Value -cmatch $pattern)
}

function Test-UxDependencyTag {
    <#
    .SYNOPSIS
        Return true for a gate:G1 to gate:G4 tag or an input: tag with a non-empty name.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] [object] $Value)

    if ($Value -isnot [string]) { return $false }
    if ($Value -cmatch '^gate:G[1-4]\z') { return $true }
    return $Value.StartsWith('input:', [System.StringComparison]::Ordinal) -and (Test-UxNonEmptyString -Value $Value.Substring(6))
}

function Test-UxRepositoryPath {
    <#
    .SYNOPSIS
        Return true for a non-empty path with no leading slash and no drive prefix.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] [object] $Value)

    return (Test-UxNonEmptyString -Value $Value) -and ($Value -cnotmatch '^(?:/|[A-Za-z]:)')
}

function ConvertTo-UxInstant {
    <#
    .SYNOPSIS
        Convert an ISO 8601 UTC date-time ending in Z to a UTC DateTime, or return null.
    .DESCRIPTION
        A UTC DateTime value is accepted unchanged, because ConvertFrom-Json produces one from a
        valid timestamp string when it reads a record. Every other value returns null.
    #>
    [CmdletBinding()]
    [OutputType([datetime])]
    param([AllowNull()] [object] $Value)

    if ($Value -is [datetime] -and $Value.Kind -eq [System.DateTimeKind]::Utc) { return $Value }
    if ($Value -isnot [string] -or $Value -cnotmatch '^([0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2})(?:\.([0-9]+))?Z\z') { return $null }
    $fraction = if ($Matches.Count -gt 2) { $Matches[2] } else { '' }
    $instant = [datetime]::MinValue
    $style = [System.Globalization.DateTimeStyles]::AssumeUniversal -bor [System.Globalization.DateTimeStyles]::AdjustToUniversal
    if (-not [datetime]::TryParseExact($Matches[1], 'yyyy-MM-ddTHH:mm:ss', [cultureinfo]::InvariantCulture, $style, [ref] $instant)) { return $null }
    return $instant.AddTicks([long] $fraction.PadRight(7, '0').Substring(0, 7))
}

function Get-UxClockInstant {
    <#
    .SYNOPSIS
        Read the current UTC time through the clock, a scriptblock that returns a DateTime.
    .DESCRIPTION
        A local time is converted to UTC, and a time without a kind is read as UTC.
    #>
    [CmdletBinding()]
    [OutputType([datetime])]
    param([Parameter(Mandatory)] [scriptblock] $Clock)

    $now = & $Clock
    if ($now -is [System.DateTimeOffset]) { return $now.UtcDateTime }
    if ($now -isnot [datetime]) { throw 'The -Clock scriptblock must return a DateTime or DateTimeOffset value.' }
    if ($now.Kind -eq [System.DateTimeKind]::Local) { return $now.ToUniversalTime() }
    return [datetime]::SpecifyKind($now, [System.DateTimeKind]::Utc)
}

function ConvertTo-UxManifestPath {
    <#
    .SYNOPSIS
        Derive the manifest path of an approval record path (S2), or return null when the record
        path does not end with .json.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] [object] $RecordPath)

    if ($RecordPath -isnot [string] -or $RecordPath -cnotmatch '^(?<stem>.+)\.json\z') { return $null }
    return "$($Matches['stem']).manifest.json"
}

Export-ModuleMember -Function @(
    'Get-UxGateName', 'Read-UxByte', 'Get-UxByteSha256', 'ConvertFrom-UxJsonByte', 'Test-UxObject', 'Test-UxList'
    'Test-UxField', 'Get-UxField', 'Test-UxNonEmptyString', 'Test-UxNonEmptyStringList'
    'Test-UxPositiveInteger', 'Test-UxSchemaVersion', 'Test-UxPattern', 'Test-UxDependencyTag', 'Test-UxRepositoryPath', 'ConvertTo-UxInstant'
    'Get-UxClockInstant', 'ConvertTo-UxManifestPath'
)
