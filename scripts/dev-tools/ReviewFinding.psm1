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

# Text up to the end of a sentence. A period inside a number or a file name does not end it.
$script:Gap = '(?:[^.\n]|\.(?=[\w/]))'
$script:Copy = '\b(?:mirror(?:s|ed)?|bundled?\s+cop(?:y|ies)|copies|twins?|parity|runtimes?|byte-?identical|(?:Codex|Claude|Copilot)\s+(?:copy|hook|skill|agent)|Python|TypeScript|PowerShell)\b'
$script:Divergence = '\b(?:differ(?:s|ed|ing)?|diverg\w+|disagree\w*|drift(?:s|ed)?|out\s+of\s+sync|not\s+in\s+sync|mismatch\w*|inconsistent\w*|not\s+(?:byte-?)?identical|no\s+longer\s+match\w*|do(?:es)?\s+not\s+match)\b'
# The word "coverage" counts only when it is not part of a file, test, or symbol name.
$script:CoverageWord = '(?<![\w./:-])(?:(?:line|branch|code|command|per-file|repo-wide)-)?coverage(?![\w/:-]*[\w/]|\.\w)'
$script:CoverageFile = '(?:[\w-]*coverage[\w-]*\.(?:xml|json)|\blcov(?:\.info)?\b)'
$script:Absent = '\b(?:absent|missing|stale|older|outdated|predates?|do(?:es)?\s+not\s+exist|not\s+(?:present|found|generated|committed|current|established|evidenced|measured|recorded|verified|determinable)|unverified|unmeasured)\b'
$script:CoverageRecord = '\b(?:artifacts?|reports?|figures?|evidence|files?|data|results?|outputs?)\b'
$script:Floor = '(?:\d|\b(?:floor|threshold|baseline|minimum|gate|requirement)\b)'

$script:CoverageEvidencePattern = @(
    "$script:CoverageWord$script:Gap{0,100}$script:Absent"
    "\b(?:absent|missing|stale|outdated|no|regenerate)\b$script:Gap{0,40}$script:CoverageWord\s+$script:CoverageRecord"
    "$script:CoverageFile$script:Gap{0,100}(?:$script:Absent|\bscoped\b)"
    "\b(?:absent|missing|stale|outdated|no|regenerate)\b$script:Gap{0,40}$script:CoverageFile"
    "(?:$script:CoverageWord|$script:CoverageFile)$script:Gap{0,120}\b(?:selection|scoped|partial)\s+runs?\b"
    "\b(?:selection|scoped|partial)\s+runs?\b$script:Gap{0,120}(?:$script:CoverageWord|$script:CoverageFile)"
) -join '|'

$script:CoverageThresholdPattern = @(
    "$script:CoverageWord$script:Gap{0,120}(?:\b(?:below|under|less\s+than|short\s+of)\b|<)$script:Gap{0,40}$script:Floor"
    "\b(?:below|under)\b$script:Gap{0,40}$script:CoverageWord"
    "$script:CoverageWord$script:Gap{0,80}\b(?:regress\w*|drop(?:s|ped)?|fell|falls|decreas\w+)\b"
    "\b(?:regression|drop|decrease)\s+(?:in|of)\b$script:Gap{0,30}$script:CoverageWord"
    "$script:CoverageWord$script:Gap{0,80}\d\s?%$script:Gap{0,60}\b(?:floor|threshold|minimum|required)\b"
) -join '|'

# The order is the test order. Coverage is tested by its two sub-type patterns above.
$script:CausePattern = [ordered]@{
    ci_pending          = '\b(?:awaiting|pending)[ -](?:the\s+)?CI\b|\bCI[- ]dependent\b|\bCI\s+(?:\w+\s+){0,3}(?:is\s+|are\s+)?pending\b|\bnot\s+yet\s+run\s+in\s+CI\b|\bno\s+green\s+(?:CI\s+)?run\b'
    merge_conflict      = '\b(?:merge|content|modify/delete)\s+conflicts?\b|\bconflicts?\s+with\s+(?:the\s+)?`?(?:origin/)?(?:main|base)\b|\bbehind\s+(?:the\s+)?`?(?:origin/)?(?:main|base)\b'
    dependency_advisory = '\bnpm\s+audit\b|(?<!line[ -])\badvisor(?:y|ies)\b(?!\s+(?:tier|limit|threshold))|\bGHSA\b|\bCVE-\d'
    coverage            = ''
    registry_manifest   = "\bquality-tiers\b|\bQT00\d\b|\bhas\s+no\s+entry\b|\bpack[- ]manifests?\b|\btier\s+entry\b|\bnot\s+(?:registered|classified|listed)\s+in\b|\bPINNED_FROZEN|(?:\b(?:manifest|registry|ledger)\b|\bcore\.json\b)$script:Gap{0,60}\b(?:omits?|lacks?|does\s+not\s+list|no\s+entry|missing)\b|\b(?:missing|absent|omitted)\s+(?:from|in)\b$script:Gap{0,40}(?:\b(?:manifest|registry|ledger)\b|\bcore\.json\b)"
    mirror_parity       = "$script:Copy$script:Gap{0,120}$script:Divergence|$script:Divergence$script:Gap{0,120}$script:Copy"
    file_size           = "\bfile[- ]size\b|\b(?:500|700|800)[- ]?lines?\b|\bline\s+(?:limit|cap)\b|\bexceeds?\b$script:Gap{0,40}\blines\b"
    static_analysis     = '\bpyright\b|\bruff\b|\beslint\b|\bpsscriptanalyzer\b|\banaly[sz]er\b|\bprettier\b|\bcsharpier\b|(?-i:\bBlack\b)|\bblack\s+--check\b|\btsc\b|\btype[- ](?:errors?|check\w*)\b|\blint(?:er|ing)?\b|\bformatter\b|\bformat(?:ting)?\s+check\b|\bnoqa\b|\btype:\s*ignore\b|\bSuppressMessage\w*'
    test_strength       = "\bcannot\s+fail\b|\bvacuous\w*|\buntested\b|\bmissing\s+(?:\w+\s+){0,2}tests?\b|\bno\s+(?:\w+\s+){0,2}tests?\s+(?:covers?|asserts?|pins?|exists?|for|fails?|exercises?|would|verif\w+|proves?)\b|\bnot\s+(?:tested|covered\s+by|exercised|pinned)\b|\blacks?\b$script:Gap{0,30}\btests?\b|\btests?\b$script:Gap{0,40}\b(?:cannot|do(?:es)?\s+not|never)\s+(?:assert|fail|exercise|detect|cover|verify|check|prove|pin)\w*|\btemp(?:orary)?\s+files?\b|\bflaky\b|\border-dependent\b|\b(?:not|non)[- ]isolated\b|\bweak\s+(?:test|assertion)s?\b|\bwithout\s+(?:a\s+)?(?:\w+\s+)?tests?\b"
    document_text       = '\bcontradict\w*|\b(?:stale|incorrect|wrong|false|inaccurate|outdated|misleading|obsolete)\s+(?:\w+\s+)?(?:text|statements?|sentences?|wording|comments?|claims?|descriptions?|prose|documentation|docstrings?|references?|counts?|headers?)\b|\bstill\s+(?:says?|states?|describes?|names?|refers?|claims?|lists?)\b|\bmisstates?\b|\bno\s+longer\s+(?:true|accurate|correct)\b'
    ac_evidence_record  = "(?:\bcriteri(?:on|a)\b|\bAC-?\d+\b)$script:Gap{0,80}\b(?:unchecked|not\s+checked|unmet|not\s+met|unverified|partial)\b|\b(?:unchecked|unmet)\b$script:Gap{0,40}\bcriteri(?:on|a)\b|\b(?:missing|absent|no)\s+(?:\w+\s+){0,2}evidence\b|\bevidence\b$script:Gap{0,60}\b(?:absent|missing|lacks?|not\s+recorded|incomplete|does\s+not\s+exist)\b|\bplan\s+task\b$script:Gap{0,40}\b(?:unchecked|unmet)\b|\babsolute\s+(?:host\s+)?paths?\b"
}

# Returns the first cause whose pattern matches one text, with the coverage sub-type, or nothing when no cause
# matches.
function Get-ReviewFindingTextCause {
    param([string]$Text)
    # Wrapped lines are joined so that a phrase can span them; a list item or a blank line ends a phrase.
    $joined = $Text -replace '\r?\n(?!\s*(?:[-*+|]\s|[0-9]+[.)]\s|\r?\n))\s*', ' '
    foreach ($cause in $script:CausePattern.Keys) {
        if ($cause -ne 'coverage') {
            if ($joined -match "(?i)$($script:CausePattern[$cause])") { return [pscustomobject]@{ Cause = $cause; SubType = '' } }
            continue
        }
        # A quoted name such as `reports coverage below the floor` is a test name unless it names a report file.
        $prose = [regex]::Replace($joined, '`[^`\n]*`', { param($span) if ($span.Value -match $script:CoverageFile) { $span.Value } else { '`' } })
        if ($prose -match "(?i)$script:CoverageEvidencePattern") { return [pscustomobject]@{ Cause = $cause; SubType = 'evidence' } }
        if ($prose -match "(?i)$script:CoverageThresholdPattern") { return [pscustomobject]@{ Cause = $cause; SubType = 'threshold' } }
    }
}

function Get-ReviewFindingCause {
    <#
    .SYNOPSIS
        Classifies one finding: cause, coverage sub-type, and disposition.
    .DESCRIPTION
        The causes are tested in a fixed order against the title and then the description. The remediability value
        awaiting_ci gives the disposition wait and the cause ci_pending whatever the title says; any other value gives
        rework, and a missing or empty value 'not stated'.
    #>
    param([string]$Title, [string]$Description, [string]$Remediability)
    $value = ([string]$Remediability).Trim(' ', "`t", '*', '`')
    if ($value -match '^awaiting_ci\b') { return [pscustomobject]@{ Cause = 'ci_pending'; SubType = ''; Disposition = 'wait' } }
    $disposition = if ($value) { 'rework' } else { 'not stated' }
    foreach ($text in $Title, $Description) {
        $match = Get-ReviewFindingTextCause -Text $text
        if ($match) { return [pscustomobject]@{ Cause = $match.Cause; SubType = $match.SubType; Disposition = $disposition } }
    }
    return [pscustomobject]@{ Cause = 'unclassified'; SubType = ''; Disposition = $disposition }
}

# Returns text in lower case with repeated whitespace collapsed, for title comparison.
function ConvertTo-ReviewFindingTitleKey {
    param([string]$Text)
    return ($Text -replace '\s+', ' ').Trim().ToLowerInvariant()
}

# Returns true when no word is left after the identifier, the word "Finding", and any parenthesized review reference
# are removed.
function Test-ReviewFindingGenericTitle {
    param([string]$Title)
    $reference = "\((?:\s|[,;:/&+]|$script:IdentifierPattern|(?i:\b(?:code|policy|feature|review|audit|findings?|from|see|and|the)\b)|-)+\)"
    $rest = $Title -creplace $reference, ' '
    $identifier = Get-ReviewFindingIdentifier -Title $rest
    if ($identifier) { $rest = ([regex]::new([regex]::Escape($identifier))).Replace($rest, ' ', 1) }
    return ($rest -replace '(?i)\bfinding\b', ' ') -notmatch '[\p{L}\p{N}]'
}

# Returns the ordinal sort key of an occurrence: date with 'undated' last, path, position.
function Get-ReviewFindingOrderKey {
    param([pscustomobject]$Occurrence)
    # Digits sort before the letter u, so 'undated' is last without a special case.
    return "{0}`0{1}`0{2:D8}" -f $Occurrence.Date, $Occurrence.RelativePath, $Occurrence.Position
}

function Merge-ReviewFinding {
    <#
    .SYNOPSIS
        Counts each carried finding once and returns the findings in the order of first occurrence.
    .DESCRIPTION
        Occurrences are one finding when they share an identifier within a file, or an identifier and a title within a
        feature. Without an identifier the title alone decides, and a generic title is replaced by the first
        description line. The earliest occurrence supplies every value; Sources lists the paths of all occurrences.
    #>
    param([pscustomobject[]]$Occurrence)
    # A path and a position occur once, so each order key names one occurrence.
    $byKey = [System.Collections.Generic.SortedDictionary[string, object]]::new([System.StringComparer]::Ordinal)
    foreach ($item in $Occurrence) { $byKey[(Get-ReviewFindingOrderKey -Occurrence $item)] = $item }

    $groupOf = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)
    $groups = [System.Collections.Generic.List[object]]::new()
    foreach ($item in $byKey.Values) {
        $titleKey = if (Test-ReviewFindingGenericTitle -Title $item.Title) {
            "line`0" + (ConvertTo-ReviewFindingTitleKey -Text (@($item.Description -split '\r?\n') | Where-Object { $_.Trim() } | Select-Object -First 1 | Out-String))
        } else {
            "title`0" + (ConvertTo-ReviewFindingTitleKey -Text $item.Title)
        }
        $keys = @("feature`0$($item.Feature)`0$($item.Identifier)`0$titleKey")
        if ($item.Identifier) { $keys += "file`0$($item.RelativePath)`0$($item.Identifier)" }

        $matched = @($keys | Where-Object { $groupOf.ContainsKey($_) } | ForEach-Object { $groupOf[$_] })
        $group = if ($matched.Count -gt 0) { $matched[0] } else { [pscustomobject]@{ Keys = @(); Items = @(); Merged = $false } }
        if ($matched.Count -eq 0) { $groups.Add($group) }
        foreach ($other in $matched) {
            # One occurrence can link two groups; the group with the earlier first occurrence stays.
            if ([object]::ReferenceEquals($other, $group)) { continue }
            $first, $second = if ($groups.IndexOf($other) -lt $groups.IndexOf($group)) { $other, $group } else { $group, $other }
            $first.Keys += $second.Keys
            $first.Items += $second.Items
            $second.Merged = $true
            foreach ($key in $second.Keys) { $groupOf[$key] = $first }
            $group = $first
        }
        $group.Items += $item
        $group.Keys += $keys
        foreach ($key in $keys) { $groupOf[$key] = $group }
    }

    foreach ($group in $groups) {
        if ($group.Merged) { continue }
        $finding = $group.Items[0].PSObject.Copy()
        $finding | Add-Member -NotePropertyName Sources -NotePropertyValue @($group.Items | ForEach-Object { $_.RelativePath } | Select-Object -Unique)
        $finding
    }
}

function Get-ReviewFindingSet {
    <#
    .SYNOPSIS
        Parses, classifies, and merges the findings of all files, and counts the files.

    .PARAMETER Source
        Objects with RelativePath and Text, in any order.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory = $true)] [AllowEmptyCollection()] [pscustomobject[]]$Source)
    $withoutFinding = 0
    $onlyNonBlocking = 0
    $occurrences = @(foreach ($file in $Source) {
            $parsed = @(ConvertFrom-ReviewFindingText -Text $file.Text)
            $blocking = @($parsed | Where-Object { $_.IsBlocking })
            if ($parsed.Count -eq 0) { $withoutFinding++ } elseif ($blocking.Count -eq 0) { $onlyNonBlocking++ }
            $date = Get-ReviewFindingDate -RelativePath $file.RelativePath -Text $file.Text
            $feature = Get-ReviewFindingFeature -RelativePath $file.RelativePath
            foreach ($item in $blocking) {
                $class = Get-ReviewFindingCause -Title $item.Title -Description $item.Description -Remediability $item.Remediability
                [pscustomobject]@{
                    RelativePath = $file.RelativePath
                    Feature      = $feature
                    Date         = $date
                    Position     = $item.Position
                    Identifier   = $item.Identifier
                    Title        = $item.Title
                    Description  = $item.Description
                    Text         = $item.Text
                    Cause        = $class.Cause
                    SubType      = $class.SubType
                    Disposition  = $class.Disposition
                }
            }
        })
    [pscustomobject]@{
        FilesRead            = $Source.Count
        FilesWithoutFinding  = $withoutFinding
        FilesOnlyNonBlocking = $onlyNonBlocking
        Occurrences          = $occurrences.Count
        Findings             = @(Merge-ReviewFinding -Occurrence $occurrences)
    }
}

# Returns the path and whitespace-collapsed title that select a finding in a label file.
function Get-ReviewFindingSelector {
    param([string]$RelativePath, [string]$Title)
    return "$RelativePath`t$(($Title -replace '\s+', ' ').Trim())"
}

# Returns a dictionary from selector to the list of findings that share it.
function Get-ReviewFindingSelectorMap {
    param([pscustomobject[]]$Finding)
    $map = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)
    foreach ($item in $Finding) {
        $selector = Get-ReviewFindingSelector -RelativePath $item.RelativePath -Title $item.Title
        if (-not $map.ContainsKey($selector)) { $map[$selector] = [System.Collections.Generic.List[object]]::new() }
        $map[$selector].Add($item)
    }
    return $map
}

function Get-ReviewFindingSample {
    <#
    .SYNOPSIS
        Draws a seeded sample of findings that a label file can select.

    .PARAMETER ExcludeText
        Source paths, one per line. A finding with any occurrence in one of them is not eligible.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory = $true)] [AllowEmptyCollection()] [pscustomobject[]]$Finding,
        [Parameter(Mandatory = $true)] [int]$Seed,
        [Parameter(Mandatory = $true)] [int]$Size,
        [Parameter()] [AllowEmptyString()] [string]$ExcludeText = ''
    )
    if ($Size -lt 1) { throw "The sample size must be at least 1: $Size" }
    $excluded = [System.Collections.Generic.HashSet[string]]::new([string[]]@($ExcludeText -split '\r?\n' | ForEach-Object { $_.Trim() } | Where-Object { $_ }), [System.StringComparer]::Ordinal)
    $map = Get-ReviewFindingSelectorMap -Finding $Finding
    $eligible = @($Finding | Where-Object {
            $map[(Get-ReviewFindingSelector -RelativePath $_.RelativePath -Title $_.Title)].Count -eq 1 -and
            -not $excluded.Overlaps([string[]]$_.Sources)
        })
    if ($Size -gt $eligible.Count) { throw "The sample size $Size is larger than the $($eligible.Count) eligible findings." }

    $random = [System.Random]::new($Seed)
    for ($index = 0; $index -lt $Size; $index++) {
        $other = $random.Next($index, $eligible.Count)
        $eligible[$index], $eligible[$other] = $eligible[$other], $eligible[$index]
        $eligible[$index]
    }
}

function Format-ReviewFindingSample {
    <#
    .SYNOPSIS
        Renders a sample as Markdown with source path, title, and text, and no classifier output.
    #>
    [CmdletBinding()]
    [OutputType([string], [array])]
    param([Parameter(Mandatory = $true)] [pscustomobject[]]$Sample, [Parameter(Mandatory = $true)] [int]$Seed)
    '# Blind sample of review findings'
    ''
    "- Seed: $Seed"
    "- Size: $($Sample.Count)"
    $number = 0
    foreach ($item in $Sample) {
        $number++
        # The fence is longer than any run of tildes in the text, so the text cannot close it.
        $longest = [regex]::Matches($item.Text, '~+') | ForEach-Object { $_.Length } | Measure-Object -Maximum
        $fence = '~' * [Math]::Max(3, [int]$longest.Maximum + 1)
        '', "## S$number", ''
        "- Source: $($item.RelativePath)"
        "- Title: $(($item.Title -replace '\s+', ' ').Trim())"
        ''
        $fence
        $item.Text
        $fence
    }
}

function Get-ReviewFindingAgreement {
    <#
    .SYNOPSIS
        Compares hand labels with the classifier and returns the counts per cause.

    .PARAMETER LabelText
        Tab-separated rows of source path, title, and label, without a header row.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory = $true)] [AllowEmptyCollection()] [pscustomobject[]]$Finding, [Parameter(Mandatory = $true)] [AllowEmptyString()] [string]$LabelText)
    $causes = @($script:CausePattern.Keys) + 'unclassified'
    $byCause = [ordered]@{}
    foreach ($cause in $causes) { $byCause[$cause] = [pscustomobject]@{ Classifier = 0; Hand = 0; Agreed = 0 } }
    $map = Get-ReviewFindingSelectorMap -Finding $Finding
    $used = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
    $total = [pscustomobject]@{ Labelled = 0; Agreed = 0; NotAFinding = 0; ByCause = $byCause }
    $row = 0
    foreach ($line in ($LabelText -split '\r?\n')) {
        $row++
        if (-not $line.Trim()) { continue }
        $columns = @($line -split "`t")
        if ($columns.Count -ne 3) { throw "Label row $row does not have three columns." }
        $label = $columns[2].Trim()
        if ($label -cne 'not_a_finding' -and $causes -cnotcontains $label) { throw "Label row $row has an unknown label: $label" }
        $selector = Get-ReviewFindingSelector -RelativePath $columns[0].Trim() -Title $columns[1]
        if (-not $map.ContainsKey($selector) -or $map[$selector].Count -ne 1) { throw "Label row $row does not select a single finding: $($columns[0].Trim())" }
        if (-not $used.Add($selector)) { throw "Label row $row repeats a labelled finding: $($columns[0].Trim())" }

        $cause = $map[$selector][0].Cause
        $total.Labelled++
        $byCause[$cause].Classifier++
        if ($label -ceq 'not_a_finding') { $total.NotAFinding++; continue }
        $byCause[$label].Hand++
        if ($label -ceq $cause) { $byCause[$cause].Agreed++; $total.Agreed++ }
    }
    return $total
}

# Returns the report period of a date.
function Get-ReviewFindingPeriod {
    param([string]$Date)
    if ($Date -eq 'undated') { return $Date }
    if ([string]::CompareOrdinal($Date, '2026-10-01') -lt 0) { return 'before 2026-10-01' }
    if ([string]::CompareOrdinal($Date, '2026-11-20') -lt 0) { return '2026-10-01 to 2026-11-19' }
    return 'from 2026-11-20'
}

# Returns the table cells of a group: features, findings, wait, rework, and not stated.
function Format-ReviewFindingCount {
    param([pscustomobject[]]$Finding)
    $features = [System.Collections.Generic.HashSet[string]]::new([string[]]@($Finding | ForEach-Object { $_.Feature }), [System.StringComparer]::Ordinal)
    $dispositions = foreach ($name in 'wait', 'rework', 'not stated') { @($Finding | Where-Object { $_.Disposition -eq $name }).Count }
    return (@($features.Count, $Finding.Count) + $dispositions) -join ' | '
}

function Format-ReviewFindingReport {
    <#
    .SYNOPSIS
        Renders a finding set, and the agreement when labels were given, as Markdown lines.
    #>
    [CmdletBinding()]
    [OutputType([string], [array])]
    param([Parameter(Mandatory = $true)] [pscustomobject]$FindingSet, [Parameter()] [AllowNull()] [pscustomobject]$Agreement)
    $findings = @($FindingSet.Findings)
    $causes = @($script:CausePattern.Keys) + 'unclassified'
    $counts = 'Distinct features | Distinct findings | Wait | Rework | Not stated'

    '# Review finding report'
    ''
    'Generated by `scripts/dev-tools/Get-ReviewFindingReport.ps1`. Do not edit by hand.'
    '', '## Input', ''
    "- Files read: $($FindingSet.FilesRead)"
    "- Files with no parsed finding, including files with the verdict PASS: $($FindingSet.FilesWithoutFinding)"
    "- Files with only non-blocking findings: $($FindingSet.FilesOnlyNonBlocking)"
    "- Blocking finding occurrences before merging: $($FindingSet.Occurrences)"
    "- Distinct blocking findings: $($findings.Count)"
    "- Unclassified findings: $(@($findings | Where-Object { $_.Cause -eq 'unclassified' }).Count)"
    '', '## Causes, all periods', ''
    'The holdout column gives the sampled findings with that cause by classifier / by hand / by both.'
    ''
    "| Cause | $counts | Holdout agreement |"
    '|---|---|---|---|---|---|---|'
    foreach ($cause in $causes) {
        $holdout = 'not sampled'
        if ($Agreement) {
            $row = $Agreement.ByCause[$cause]
            if ($row.Classifier + $row.Hand -gt 0) { $holdout = "$($row.Classifier) / $($row.Hand) / $($row.Agreed)" }
        }
        "| ``$cause`` | $(Format-ReviewFindingCount -Finding @($findings | Where-Object { $_.Cause -eq $cause })) | $holdout |"
    }
    ''
    if ($Agreement) {
        "Classifier and hand label agree on $($Agreement.Agreed) of $($Agreement.Labelled) labelled findings. $($Agreement.NotAFinding) were labelled ``not_a_finding``, which counts as a disagreement."
    } else {
        'No hand labels were supplied.'
    }
    foreach ($period in 'before 2026-10-01', '2026-10-01 to 2026-11-19', 'from 2026-11-20', 'undated') {
        $inPeriod = @($findings | Where-Object { (Get-ReviewFindingPeriod -Date $_.Date) -eq $period })
        '', "## Period: $period", ''
        "| Cause | $counts |"
        '|---|---|---|---|---|---|'
        foreach ($cause in $causes) { "| ``$cause`` | $(Format-ReviewFindingCount -Finding @($inPeriod | Where-Object { $_.Cause -eq $cause })) |" }
    }
    '', '## Coverage sub-types, all periods', ''
    "| Sub-type | $counts |"
    '|---|---|---|---|---|---|'
    foreach ($type in 'evidence', 'threshold') { "| ``$type`` | $(Format-ReviewFindingCount -Finding @($findings | Where-Object { $_.SubType -eq $type })) |" }
    '', '## Method and limits', ''
    '- Only blocking findings are counted. Causes are tested in the order of the tables against the title and then the description, and the first match applies.'
    '- A finding carried between cycles is counted once, with the date, cause, and disposition of its earliest occurrence. A carried finding whose title was reworded is counted again.'
    '- A feature is counted once for each cause and period, so the feature column does not add up to a total.'
    '- Wait means that the finding states `awaiting_ci`. Rework means any other stated value.'
    '- Remediation files that are added later change a regenerated report.'
    '- Holdout agreement is reported as measured. There is no pass threshold. A low figure means that the count of that cause is not reliable.'
    '- The hand-grouped frequencies in `spec.md` come from reading findings and are separate from these totals.'
}

Export-ModuleMember -Function @(
    'Read-ReviewFindingSource', 'Get-ReviewFindingDate', 'Get-ReviewFindingFeature'
    'ConvertFrom-ReviewFindingText', 'Get-ReviewFindingCause', 'Merge-ReviewFinding'
    'Get-ReviewFindingSet', 'Get-ReviewFindingSample', 'Format-ReviewFindingSample'
    'Get-ReviewFindingAgreement', 'Format-ReviewFindingReport'
)
