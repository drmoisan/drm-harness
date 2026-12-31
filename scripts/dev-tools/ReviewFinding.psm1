<#
.SYNOPSIS
    Review finding functions: parse remediation-inputs files, classify blocking findings by cause,
    and render the report and the blind sample (issue #1335).

.DESCRIPTION
    Read-ReviewFindingSource is the only function that touches the file system, and it writes
    nothing. Every other function takes text or objects and is pure. The rules are stated in the
    spec of issue #1335. The entry script is scripts/dev-tools/Get-ReviewFindingReport.ps1.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# One whole identifier token, such as F1, PA-B1, R1-F1, FR-614-001, or PA-1R.
$script:IdentifierPattern = '(?<![\p{L}\p{N}-])(?:[A-Z]{1,4}[0-9]*-(?:[0-9]+-)*)*[A-Z]{1,4}-?[0-9]+(?:-[0-9]+)*[A-Z]?(?![\p{L}\p{N}-])'
$script:SeverityWord = '(?:Blocking|Blocker|Critical|High|Major|Medium|Minor|Low|Info|Nit)'
$script:BlockingSeverity = @('blocking', 'blocker', 'critical', 'high', 'major')
$script:NegatedPattern = '(?i)\bnon[- ]?block(?:ing|er)\b|\bnot\s+(?:a\s+)?block(?:ing|er)\b|\bblocking(?:\s+findings?)?\s*[:\u2013\u2014-]\s*none\b|^\W*no\s+blocking\b'
$script:SectionPattern = '(?i)\bblocking\s+findings?\b|\brequired\s+fix(?:es)?\b|\bfix\s+list\b'
$script:ListMarker = '^\s*(?:[-*+]|[0-9]+[.)])\s+(?:\[[ xX]\]\s+)?'
$script:FieldPattern = '(?i)^\s*(?:(?:[-*+]|[0-9]+[.)])\s+)?(?:\*\*|__)?\s*(?<label>Severity|Blocking|Remediability-Evidence|Remediability|Finding-Scope|Files|File|Location)\s*(?:\*\*|__)?\s*:\s*(?:\*\*|__)?\s*(?<value>.*)$'

function Read-ReviewFindingSource {
    <#
    .SYNOPSIS
        Reads the remediation-inputs files below a root, or the text of one file.

    .PARAMETER Root
        The folder searched recursively for remediation-inputs*.md. Each result has RelativePath
        (relative to the root, with forward slashes) and Text. A missing root throws.

    .PARAMETER Path
        One label or exclusion file. The result is its text. A missing file throws.
    #>
    [CmdletBinding(DefaultParameterSetName = 'Root')]
    [OutputType([pscustomobject], [string])]
    param([Parameter(Mandatory = $true, ParameterSetName = 'Root')] [string]$Root, [Parameter(Mandatory = $true, ParameterSetName = 'Path')] [string]$Path)
    if ($PSCmdlet.ParameterSetName -eq 'Path') {
        if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { throw "File not found: $Path" }
        return [string](Get-Content -LiteralPath $Path -Raw -Encoding utf8)
    }

    if (-not (Test-Path -LiteralPath $Root -PathType Container)) { throw "Root folder not found: $Root" }
    $fullRoot = (Resolve-Path -LiteralPath $Root).ProviderPath
    # -Force includes hidden folders, so the result does not depend on the platform.
    foreach ($file in @(Get-ChildItem -LiteralPath $fullRoot -Filter 'remediation-inputs*.md' -Recurse -File -Force)) {
        $relativePath = [System.IO.Path]::GetRelativePath($fullRoot, $file.FullName).Replace('\', '/')
        try {
            $text = [string](Get-Content -LiteralPath $file.FullName -Raw -Encoding utf8)
        } catch {
            throw "Cannot read ${relativePath}: $($_.Exception.Message)"
        }
        [pscustomobject]@{ RelativePath = $relativePath; Text = $text }
    }
}

function Get-ReviewFindingDate {
    <#
    .SYNOPSIS
        Returns the first valid ISO date in the file name, otherwise in the text, otherwise 'undated'.
    #>
    param([string]$RelativePath, [string]$Text)
    $parsed = [datetime]::MinValue
    foreach ($candidate in @(($RelativePath -split '/')[-1], $Text)) {
        foreach ($match in [regex]::Matches($candidate, '(?<![0-9])[0-9]{4}-[0-9]{2}-[0-9]{2}(?![0-9])')) {
            if ([datetime]::TryParseExact($match.Value, 'yyyy-MM-dd', [cultureinfo]::InvariantCulture, [System.Globalization.DateTimeStyles]::None, [ref]$parsed)) {
                return $match.Value
            }
        }
    }
    return 'undated'
}

function Get-ReviewFindingFeature {
    <#
    .SYNOPSIS
        Returns the second path segment, or the only segment of a one-segment path.
    #>
    param([string]$RelativePath)
    $segments = @($RelativePath -split '/')
    return $segments[[Math]::Min(1, $segments.Count - 1)]
}

# Splits text into lines and marks the lines of code fences, including the fence lines.
function Get-ReviewFindingLine {
    param([string]$Text)
    $fence = ''
    foreach ($line in ($Text -split '\r\n|\n|\r')) {
        $inFence = $fence -ne ''
        if ($inFence) {
            # A closing fence repeats the opening character at least as often and holds nothing else.
            if ($line -match ('^\s*' + [regex]::Escape([string]$fence[0]) + "{$($fence.Length),}\s*$")) { $fence = '' }
        } elseif ($line -match '^\s*(?<mark>`{3,}(?=[^`]*$)|~{3,})') {
            $fence = $Matches['mark']
            $inFence = $true
        }
        [pscustomobject]@{ Text = $line; Fenced = $inFence }
    }
}

# Returns the first identifier token of a title, or an empty string.
function Get-ReviewFindingIdentifier {
    param([string]$Title)
    return [regex]::Match($Title, $script:IdentifierPattern).Value
}

# Returns the value of the first field line with the label, or $null when there is none.
function Get-ReviewFindingField {
    param([string[]]$Line, [string]$Label)
    foreach ($text in $Line) {
        if ($text -match $script:FieldPattern -and $Matches['label'] -eq $Label) { return $Matches['value'].Trim() }
    }
    return $null
}

# Returns the severity word that a title states in brackets, as a delimited word, or as a whole table cell, or an
# empty string.
function Get-ReviewFindingTitleSeverity {
    param([string[]]$Cell)
    $word = "(?<word>$script:SeverityWord)"
    $bracketed = "[(\[](?:[^)\]]*?(?:[,;:/\u2013\u2014]|\s-)\s*|\s*)(?:\*\*)?$word(?:\*\*)?\s*(?:[,;:/)\]\u2013\u2014]|\s-)"
    $before = '(?:\s(?:[\u2013\u2014]|-{1,2})\s+(?:\*\*|__)?|/\s*|\bSeverity:\s*(?:\*\*|__)?|\*\*|__)'
    $after = '(?=\s*(?:[\u2013\u2014:,/]|\*\*|__|$)|\s+-|\.(?:\s|\*|$))'
    foreach ($text in $Cell) {
        if ($text -match "(?i)^\W*$word\W*$" -and $Cell.Count -gt 1) { return $Matches['word'] }
        # A code span such as `docs/high.md` states no severity.
        $prose = $text -replace '`[^`]*`', '`'
        $match = [regex]::Match($prose, "(?i)$bracketed|$before$word$after")
        if ($match.Success) { return $match.Groups['word'].Value }
    }
    return ''
}

# Applies the severity rules in order and returns the stated severity, 'negated', or an empty string when no severity
# is stated. Cell: The title, or the cells of a table row. Line: The lines below the title. Heading: Set for a
# heading, whose words "blocking finding" state a severity beside an identifier.
function Get-ReviewFindingSeverity {
    param([string[]]$Cell, [string[]]$Line, [switch]$Heading)
    $severityField = [string](Get-ReviewFindingField -Line $Line -Label 'Severity')
    $blockingField = [string](Get-ReviewFindingField -Line $Line -Label 'Blocking')
    foreach ($text in @($Cell) + $severityField + $blockingField) {
        if ($text -match $script:NegatedPattern) { return 'negated' }
    }
    if ($blockingField -match '(?i)^\W*(?:none|no|false)\b') { return 'negated' }

    if ($severityField -match "(?i)\b(?<word>$script:SeverityWord)\b") { return $Matches['word'] }
    $stated = Get-ReviewFindingTitleSeverity -Cell $Cell
    if ($stated) { return $stated }

    $title = $Cell -join ' '
    if ($Heading -and $title -match '(?i)\bblocking\s+finding\b' -and (Get-ReviewFindingIdentifier -Title $title)) { return 'Blocking' }
    if ($title -cmatch '(?<![\w-])BLOCKING(?![\w-])') { return 'Blocking' }
    # Below the title, the tag counts only at the start of a line or inside brackets or bold marks.
    foreach ($text in $Line) {
        if ($text -cmatch '^\W*BLOCKING(?![\w-])|[(\[]BLOCKING[)\]]|\*\*BLOCKING\b[^*]*\*\*') { return 'Blocking' }
    }
    return ''
}

# Returns the title and cells when a line is a bold list item or a table row that can start an item of a section, and
# nothing otherwise. A field line starts no item. For this rule, a bold label that ends with a colon and holds
# neither an identifier nor a severity word is a field line as well. NextLine: The line that follows. A row followed
# by a separator row is a table header, not an item.
function Get-ReviewFindingStart {
    param([string]$Line, [string]$NextLine = '')
    if ($Line -match '^\s*\|') {
        if ($Line -match '^[\s|:-]+$' -or $NextLine -match '^\s*\|[\s|:-]*-[\s|:-]*$') { return }
        $cells = @(($Line.Trim() -replace '^\||(?<!\\)\|$', '') -split '(?<!\\)\|' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
        # A key-value row such as | Severity | Blocking | is a field, not an item.
        if ($cells.Count -gt 0 -and "$($cells[0]):" -notmatch $script:FieldPattern) { return [pscustomobject]@{ Title = $cells -join ' '; Cell = $cells } }
        return
    }
    if ($Line -notmatch ($script:ListMarker + '(?:\*\*|__)') -or $Line -match $script:FieldPattern) { return }
    $raw = $Line -replace $script:ListMarker, ''
    if ($raw -match '^(?:\*\*|__)(?<bold>.+?)(?<colon>:?)\s*(?:\*\*|__)(?<after>\s*:)?') {
        $isLabel = $Matches['colon'] -or $Matches['after']
        $bold = $Matches['bold']
        if ($isLabel -and -not (Get-ReviewFindingIdentifier -Title $bold) -and $bold -notmatch "(?i)\b$script:SeverityWord\b") { return }
    }
    return [pscustomobject]@{ Title = ($raw -replace '\*\*|__', '').Trim(); Cell = @($raw) }
}

# Builds one parsed finding from its title, cells, and body lines.
function New-ReviewFindingItem {
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Builds an object in memory; no state changes.')]
    param([pscustomobject]$Start, [bool]$InSection, [bool]$Heading, [int]$Position, [string[]]$Body, [string[]]$ProseBody)
    # ProseBody holds the body lines outside code fences, so a fenced example states no field.
    $severity = Get-ReviewFindingSeverity -Cell $Start.Cell -Line $ProseBody -Heading:$Heading
    [pscustomobject]@{
        Title         = $Start.Title
        Identifier    = Get-ReviewFindingIdentifier -Title $Start.Title
        IsBlocking    = if ($severity) { $script:BlockingSeverity -contains $severity } else { $InSection }
        Remediability = Get-ReviewFindingField -Line $ProseBody -Label 'Remediability'
        Description   = (@($Body | Where-Object { $_ -notmatch $script:FieldPattern }) -join "`n").Trim()
        Text          = ((@($Start.Source) + $Body) -join "`n").TrimEnd()
        Position      = $Position
    }
}

function ConvertFrom-ReviewFindingText {
    <#
    .SYNOPSIS
        Splits the text of one remediation-inputs file into findings.

    .DESCRIPTION
        Returns blocking and non-blocking findings in file order; IsBlocking tells them apart. A
        file with the verdict PASS returns nothing, and malformed text never throws.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory = $true)] [AllowEmptyString()] [string]$Text)
    $lines = @(Get-ReviewFindingLine -Text $Text)
    foreach ($line in $lines) {
        if (-not $line.Fenced -and $line.Text -match '(?i)^\s*(?:[-*+]\s+)?(?:\*\*)?Review-Verdict(?:\*\*)?\s*:[\s*`]*(?<verdict>\w+)') {
            if ($Matches['verdict'] -eq 'PASS') { return }
            break
        }
    }

    $starts = [System.Collections.Generic.List[pscustomobject]]::new()
    $context = [System.Collections.Generic.Stack[pscustomobject]]::new()
    $context.Push([pscustomobject]@{ Level = 0; InSection = $false; Split = $false })
    for ($index = 0; $index -lt $lines.Count; $index++) {
        if ($lines[$index].Fenced) { continue }
        $text = $lines[$index].Text
        if ($text -match '^ {0,3}(?<marks>#{1,6})(?:\s+(?<title>.*?))?(?:\s+#+)?\s*$') {
            $level = $Matches['marks'].Length
            $title = [string]$Matches['title']
            while ($context.Peek().Level -ge $level) { $null = $context.Pop() }
            $outer = $context.Peek()
            $start = [pscustomobject]@{ Title = $title; Cell = @($title); Source = $text; Index = $index; Heading = $true; InSection = $outer.InSection; Item = $false }
            $starts.Add($start)
            # A level 1 or 6 heading ends the block before it and starts none.
            if ($level -eq 1 -or $level -eq 6) { continue }

            $split = $outer.Split
            $inSection = $outer.InSection
            if (Get-ReviewFindingIdentifier -Title $title) {
                $start.Item = $true
                $split = $false
            } elseif ($title -match $script:NegatedPattern) {
                $start.InSection = $inSection = $split = $false
            } elseif ($title -match $script:SectionPattern) {
                $inSection = $split = $true
            } else {
                $own = @(Get-ReviewFindingOwnLine -Line $lines -Index $index -Split $split)
                if (Get-ReviewFindingSeverity -Cell @($title) -Line $own -Heading) {
                    $start.Item = $true
                    $split = $false
                }
            }
            $context.Push([pscustomobject]@{ Level = $level; InSection = $inSection; Split = $split })
        } elseif ($context.Peek().Split) {
            $next = if ($index + 1 -lt $lines.Count) { $lines[$index + 1].Text } else { '' }
            $start = Get-ReviewFindingStart -Line $text -NextLine $next
            if (-not $start) { continue }
            $own = @(Get-ReviewFindingOwnLine -Line $lines -Index $index -Split $true)
            if ((Get-ReviewFindingIdentifier -Title $start.Title) -or (Get-ReviewFindingSeverity -Cell $start.Cell -Line $own)) {
                $starts.Add([pscustomobject]@{ Title = $start.Title; Cell = $start.Cell; Source = $text; Index = $index; Heading = $false; InSection = $true; Item = $true })
            }
        }
    }

    for ($number = 0; $number -lt $starts.Count; $number++) {
        $start = $starts[$number]
        if (-not $start.Item) { continue }
        $end = if ($number + 1 -lt $starts.Count) { $starts[$number + 1].Index } else { $lines.Count }
        $body = @(for ($index = $start.Index + 1; $index -lt $end; $index++) { $lines[$index] })
        $prose = @($body | Where-Object { -not $_.Fenced } | ForEach-Object { $_.Text })
        New-ReviewFindingItem -Start $start -InSection $start.InSection -Heading $start.Heading -Position $start.Index -Body @($body | ForEach-Object { $_.Text }) -ProseBody $prose
    }
}

# Returns the unfenced lines that can hold the severity field of a possible item. For a heading these are the lines
# up to the next heading, or up to the first possible item when the section is split. For a list item they are the
# more deeply indented lines below it.
function Get-ReviewFindingOwnLine {
    param([pscustomobject[]]$Line, [int]$Index, [bool]$Split)
    $isHeading = $Line[$Index].Text -match '^ {0,3}#'
    $indent = [regex]::Match($Line[$Index].Text, '^\s*').Length
    for ($next = $Index + 1; $next -lt $Line.Count; $next++) {
        $text = $Line[$next].Text
        if ($Line[$next].Fenced -or -not $text.Trim()) { continue }
        if ($text -match '^ {0,3}#{1,6}(?:\s|$)') { return }
        if ($isHeading) {
            if ($Split -and (Get-ReviewFindingStart -Line $text)) { return }
        } elseif ([regex]::Match($text, '^\s*').Length -le $indent) {
            return
        }
        $text
    }
}

Export-ModuleMember -Function @(
    'Read-ReviewFindingSource', 'Get-ReviewFindingDate', 'Get-ReviewFindingFeature'
    'ConvertFrom-ReviewFindingText'
)
