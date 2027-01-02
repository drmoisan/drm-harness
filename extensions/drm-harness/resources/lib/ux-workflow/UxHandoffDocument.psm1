<#
.SYNOPSIS
    Input rules, citation list, and Markdown text of the UX implementation handoff (issue #1330).

.DESCRIPTION
    Pure functions: they read no file and no clock. The same inputs give the same bytes. Every text
    uses LF line ends and ends with one LF. The Markdown text is ASCII only: a control character
    other than LF and tab, and a code point above U+007E, is rendered as U+ and its hexadecimal value.
    An input line whose first characters after optional white space are '##', followed by white space
    or the line end, gets a backslash directly before them, also inside a code fence. Its white space
    stays. So only the six section headings start a section for the readers of the promotion and of
    the folder creation. The second reader accepts white space before '##', so a blank is not enough.

.NOTES
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot 'UxCommon.psm1') -ErrorAction Stop

$script:InputMember = [string[]]@(
    'workflow_slug', 'slice_number', 'screen_state_transition_mapping', 'components_styles_tokens_assets'
    'platform_boundaries', 'acceptance_criteria', 'first_slice', 'exclusions'
)
$script:PlatformMember = [string[]]@('electron_main', 'electron_preload', 'electron_renderer', 'react', 'sidecar_http_ipc')

function Test-UxHandoffContent {
    # True for a value that states something: not null, blank, an empty list, a list with an item that
    # states nothing, or an object without a member value that states something.
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] [object] $Value)

    if ($null -eq $Value) { return $false }
    if ($Value -is [string]) { return Test-UxNonEmptyString -Value $Value }
    if (Test-UxList -Value $Value) { return $Value.Count -gt 0 -and @($Value | Where-Object { -not (Test-UxHandoffContent -Value $_) }).Count -eq 0 }
    if ($Value -is [hashtable]) { return @($Value.PSBase.Values | Where-Object { Test-UxHandoffContent -Value $_ }).Count -gt 0 }
    return $true
}

function Test-UxHandoffEmptyItem {
    # True when a list at any depth of the value holds an empty list or an empty object as an item,
    # for which the Markdown text has no line.
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] [object] $Value)

    $isList = Test-UxList -Value $Value
    if (-not $isList -and $Value -isnot [hashtable]) { return $false }
    # A JSON member named Values or Count would hide the property of the table, so PSBase is read. The
    # comma keeps a list whose only item is an empty list from being unrolled.
    $part = if ($isList) { , $Value } else { , @($Value.PSBase.Values) }
    foreach ($item in $part) {
        if ($isList -and ((Test-UxList -Value $item) -or $item -is [hashtable]) -and $item.PSBase.Count -eq 0) { return $true }
        if (Test-UxHandoffEmptyItem -Value $item) { return $true }
    }
    return $false
}

function Get-UxHandoffInputDefect {
    <#
    .SYNOPSIS
        Return the first required member that the handoff input lacks or that has a list with an empty item, or null.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [string] $WorkflowSlug, [Parameter(Mandatory)] [int] $SliceNumber, [Parameter(Mandatory)] [hashtable] $InputObject)

    foreach ($name in $script:InputMember) {
        $value = Get-UxField -InputObject $InputObject -Name $name
        if (-not (Test-UxHandoffContent -Value $value)) { return "the member $name is missing or empty" }
        if (Test-UxHandoffEmptyItem -Value $value) { return "the member $name has a list with an empty item" }
    }
    if ($InputObject['workflow_slug'] -isnot [string] -or $InputObject['workflow_slug'] -cne $WorkflowSlug) { return 'the member workflow_slug is not the requested workflow' }
    if (-not (Test-UxPositiveInteger -Value $InputObject['slice_number']) -or $InputObject['slice_number'] -ne $SliceNumber) { return 'the member slice_number is not the requested slice' }
    foreach ($name in $script:PlatformMember) {
        if (-not (Test-UxHandoffContent -Value (Get-UxField -InputObject $InputObject['platform_boundaries'] -Name $name))) { return "the member platform_boundaries.$name is missing or empty" }
    }
    if (-not (Test-UxList -Value $InputObject['acceptance_criteria'])) { return 'the member acceptance_criteria is not a list' }
    $index = 0
    foreach ($item in $InputObject['acceptance_criteria']) {
        foreach ($name in 'criterion', 'evidence') {
            if (-not (Test-UxHandoffContent -Value (Get-UxField -InputObject $item -Name $name))) { return "the member acceptance_criteria[$index].$name is missing or empty" }
        }
        $index++
    }
    return $null
}

function ConvertTo-UxHandoffAscii {
    <#
    .SYNOPSIS
        Return a text with LF line ends and ASCII characters only.
    .PARAMETER Inline
        Also replace each line end and tab with a space.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] [AllowEmptyString()] [string] $Text, [switch] $Inline)

    $line = $Text -replace "`r`n?", "`n"
    if ($Inline) { $line = $line -replace '[\n\t]+', ' ' }
    return [regex]::Replace($line, '[\uD800-\uDBFF][\uDC00-\uDFFF]|[^\x20-\x7E\n\t]', {
            param($Match)
            $code = if ($Match.Value.Length -eq 2) { [char]::ConvertToUtf32($Match.Value, 0) } else { [int] $Match.Value[0] }
            'U+{0:X4}' -f $code
        })
}

function ConvertTo-UxHandoffBlock {
    <#
    .SYNOPSIS
        Render one JSON value as Markdown lines: text as written, a list as bullets, an object as named bullets.
    .DESCRIPTION
        Object members are ordered by ordinal name. Every continuation line of a bullet is indented.
    #>
    [CmdletBinding()]
    [OutputType([string], [object[]])]
    param([AllowNull()] [object] $Value)

    if ($null -eq $Value) { return 'none' }
    if ($Value -is [string]) { return @((ConvertTo-UxHandoffAscii -Text $Value).Trim("`n") -split "`n" | ForEach-Object { $_ -creplace '^(\s*)(?=##(?:\s|$))', '$1\' }) }
    $isObject = $Value -is [System.Collections.IDictionary]
    if (-not $isObject -and -not (Test-UxList -Value $Value)) { return [System.Convert]::ToString($Value, [cultureinfo]::InvariantCulture).ToLowerInvariant() }

    $item = if ($isObject) {
        # A JSON member named Keys would hide the property of the table, so PSBase is read.
        $name = [string[]]@($Value.PSBase.Keys)
        [array]::Sort($name, [System.StringComparer]::Ordinal)
        foreach ($key in $name) { @{ Lead = "$(ConvertTo-UxHandoffAscii -Text $key -Inline):"; Value = $Value[$key] } }
    } else {
        foreach ($entry in $Value) { @{ Lead = ''; Value = $entry } }
    }
    foreach ($part in $item) {
        $line = @(ConvertTo-UxHandoffBlock -Value $part.Value)
        $nested = $part.Lead -and ((Test-UxList -Value $part.Value) -or $part.Value -is [System.Collections.IDictionary])
        $first = if ($nested) { $part.Lead } else { "$($part.Lead) $($line[0])".Trim() }
        "- $first"
        foreach ($rest in $(if ($nested) { $line } else { $line | Select-Object -Skip 1 })) { "  $rest".TrimEnd() }
    }
}

function ConvertTo-UxHandoffCitedApproval {
    # Returns the values of an approval record that a citation repeats.
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param([Parameter(Mandatory)] [System.Collections.IDictionary] $Source, [Parameter(Mandatory)] [string] $Path)

    return [ordered]@{ record_path = $Path; workflow_slug = $Source['scope']['workflow_slug']; gate = $Source['gate']; option = $Source['option']; approved_at = [string] $Source['approved_at']; next_permitted_scope = $Source['next_permitted_scope'] }
}

function New-UxHandoffCitationList {
    <#
    .SYNOPSIS
        Return the citation rows of the approved artifacts, their canonical JSON text, and its SHA-256.
    .DESCRIPTION
        One row per entry and per Penpot board of the G1 to G4 manifests, and one row per shared
        foundation that a record reuses. Rows are sorted ordinally by gate and then by target. The
        candidates that a combined candidate came from are not cited: only approved artifacts are.
    .PARAMETER Record
        The approval record of each gate.
    .PARAMETER RecordPath
        The repository-relative path of each approval record.
    .PARAMETER Manifest
        The approval manifest of each gate, whose hashes were recomputed.
    .PARAMETER Foundation
        The approval record of each reused shared foundation, by its path.
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Pure in-memory factory that changes no system state.')]
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [string] $WorkflowSlug,
        [Parameter(Mandatory)] [hashtable] $Record,
        [Parameter(Mandatory)] [hashtable] $RecordPath,
        [Parameter(Mandatory)] [hashtable] $Manifest,
        [Parameter(Mandatory)] [hashtable] $Foundation
    )

    $row = [System.Collections.Generic.List[object]]::new()
    foreach ($gate in Get-UxGateName) {
        $own = ConvertTo-UxHandoffCitedApproval -Source $Record[$gate] -Path $RecordPath[$gate]
        foreach ($entry in $Manifest[$gate]['entries']) {
            $row.Add([ordered]@{ gate = $gate; kind = 'file'; target = $entry['path']; sha256 = $entry['sha256']; approval = $own })
        }
        foreach ($item in @($Manifest[$gate]['penpot'] | Where-Object { $null -ne $_ })) {
            $row.Add([ordered]@{
                    gate = $gate; kind = 'penpot-board'; target = "penpot:$($item['file_id'])/$($item['page_id'])/$($item['board_id'])"; sha256 = $item['export_sha256']
                    file_id = $item['file_id']; page_id = $item['page_id']; board_id = $item['board_id']; export_path = $item['export_path']; approval = $own
                })
        }
        foreach ($entry in @($Record[$gate]['reuses'] | Where-Object { $null -ne $_ })) {
            $path = $entry['approval_record_path']
            $row.Add([ordered]@{ gate = $gate; kind = 'shared-foundation'; target = $path; sha256 = $entry['manifest_sha256']; approval = (ConvertTo-UxHandoffCitedApproval -Source $Foundation[$path] -Path $path) })
        }
    }
    $sorted = $row.ToArray()
    $key = [string[]]@($sorted | ForEach-Object { "$($_.gate)`n$($_.target)`n$($_.kind)`n$(if ($_.Contains('export_path')) { $_.export_path })" })
    # The casts are necessary: without them PowerShell sorts the keys and leaves the items unsorted.
    [array]::Sort([array] $key, [array] $sorted, [System.Collections.IComparer] [System.StringComparer]::Ordinal)
    $document = [ordered]@{ schema_version = 1; workflow_slug = $WorkflowSlug; citations = $sorted }
    $text = ((ConvertTo-Json -InputObject $document -Depth 6 -EscapeHandling EscapeNonAscii) -replace "`r`n", "`n") + "`n"
    return [pscustomobject]@{ Row = $sorted; Text = $text; Sha256 = (Get-UxByteSha256 -Byte ([System.Text.UTF8Encoding]::new($false).GetBytes($text))) }
}

function Get-UxHandoffScopeLine {
    # Lines of Approved Scope and Revisions: the values of each approval record.
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [hashtable] $Record, [Parameter(Mandatory)] [hashtable] $RecordPath, [Parameter(Mandatory)] [object[]] $Citation)

    foreach ($gate in Get-UxGateName) {
        $item = $Record[$gate]
        "- ${gate}: option ``$(ConvertTo-UxHandoffAscii -Text $item['option'] -Inline)``, approved at $($item['approved_at']), next permitted scope ``$($item['next_permitted_scope'])``"
        "  - Record: ``$($RecordPath[$gate])``; manifest SHA-256 ``$($item['manifest_sha256'])``"
        "  - Scope: repository ``$(ConvertTo-UxHandoffAscii -Text $item['scope']['repository'] -Inline)``, workflow ``$($item['scope']['workflow_slug'])``"
    }
    foreach ($row in $Citation | Where-Object { $_.kind -ceq 'shared-foundation' }) {
        "- $($row.gate) reuses the shared foundation ``$(ConvertTo-UxHandoffAscii -Text $row.target -Inline)``: workflow ``$($row.approval.workflow_slug)``, gate $($row.approval.gate), option ``$(ConvertTo-UxHandoffAscii -Text $row.approval.option -Inline)``, approved at $($row.approval.approved_at)"
    }
}

function Get-UxHandoffCitationLine {
    # Lines of Approved Artifacts: one per citation row.
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [object[]] $Citation)

    foreach ($row in $Citation) {
        $name = switch -CaseSensitive ($row.kind) {
            'file' { "file ``$($row.target)``" }
            'penpot-board' { "Penpot file ``$($row.file_id)``, page ``$($row.page_id)``, board ``$($row.board_id)``, export ``$($row.export_path)``" }
            default { "shared foundation ``$($row.target)``" }
        }
        "- $($row.gate): $(ConvertTo-UxHandoffAscii -Text $name -Inline), SHA-256 ``$($row.sha256)``"
    }
}

function ConvertTo-UxHandoffPotentialMarkdown {
    <#
    .SYNOPSIS
        Render the potential entry of one bounded slice.
    .PARAMETER Date
        The capture date, yyyy-MM-dd.
    .PARAMETER Citation
        The result of New-UxHandoffCitationList.
    .PARAMETER Record
        The approval record of each gate.
    .PARAMETER RecordPath
        The repository-relative path of each approval record.
    .PARAMETER HandoffInput
        The validated content of handoff-input.json.
    .PARAMETER Condition
        One object per distinct input tag, with Tag (input:<name>) and Gates (the gates a change reopens).
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [string] $WorkflowSlug,
        [Parameter(Mandatory)] [int] $SliceNumber,
        [Parameter(Mandatory)] [string] $Date,
        [Parameter(Mandatory)] [object] $Citation,
        [Parameter(Mandatory)] [hashtable] $Record,
        [Parameter(Mandatory)] [hashtable] $RecordPath,
        [Parameter(Mandatory)] [hashtable] $HandoffInput,
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]] $Condition
    )

    $platform = $HandoffInput['platform_boundaries']
    $uncertainty = @(foreach ($gate in Get-UxGateName) { foreach ($text in $Record[$gate]['accepted_uncertainties']) { ConvertTo-UxHandoffBlock -Value @("${gate}: $text") } })
    $line = @(
        "# ux-$WorkflowSlug-slice-$SliceNumber (Potential)"
        ''
        "- Date captured: $Date"
        '- Author: ux-implementation-handoff (generated)'
        '- Status: Draft'
        "- UX Workflow: $WorkflowSlug"
        "- UX Handoff Manifest SHA-256: $($Citation.Sha256)"
        ''
        '## Problem / Why'
        ''
        "The design of the UX workflow ``$WorkflowSlug`` passed the gates G1 to G4. Slice $SliceNumber needs an implementation that keeps the approved scope and can be checked against the approved artifacts."
        ''
        '## Proposed Behavior'
        ''
        "Implement slice $SliceNumber as the approved artifacts below show it. A change to an approved decision goes back to the UX workflow."
        ''
        '### Approved Scope and Revisions'
        ''
        Get-UxHandoffScopeLine -Record $Record -RecordPath $RecordPath -Citation $Citation.Row
        ''
        '### Approved Artifacts (SHA-256)'
        ''
        Get-UxHandoffCitationLine -Citation $Citation.Row
        ''
        '### Screen, State, and Transition Mapping'
        ''
        ConvertTo-UxHandoffBlock -Value $HandoffInput['screen_state_transition_mapping']
        ''
        '### Components, Styles, Tokens, and Assets'
        ''
        ConvertTo-UxHandoffBlock -Value $HandoffInput['components_styles_tokens_assets']
        ''
        '### Platform Boundaries to Preserve'
        ''
        foreach ($pair in @(('Electron main', 'electron_main'), ('Electron preload', 'electron_preload'), ('Electron renderer', 'electron_renderer'), ('React', 'react'), ('Sidecar HTTP and IPC', 'sidecar_http_ipc'))) {
            ConvertTo-UxHandoffBlock -Value @{ $pair[0] = $platform[$pair[1]] }
        }
        ''
        '### First Bounded Slice'
        ''
        ConvertTo-UxHandoffBlock -Value $HandoffInput['first_slice']
        ''
        '### Exclusions'
        ''
        ConvertTo-UxHandoffBlock -Value $HandoffInput['exclusions']
        ''
        '## Acceptance Criteria (early draft)'
        ''
        foreach ($item in $HandoffInput['acceptance_criteria']) {
            $text = @(ConvertTo-UxHandoffBlock -Value @($item['criterion']))
            "- [ ] $($text[0].Substring(2))"
            $text | Select-Object -Skip 1
            ConvertTo-UxHandoffBlock -Value @{ Evidence = $item['evidence'] } | ForEach-Object { "  $_" }
        }
        ''
        '## Constraints & Risks'
        ''
        '### Return-to-Design Conditions'
        ''
        if ($Condition.Count -eq 0) { '- No approval record names an input tag.' }
        foreach ($item in $Condition) { "- ``$(ConvertTo-UxHandoffAscii -Text $item.Tag -Inline)``: a change of this input reopens $($item.Gates -join ', ')." }
        ''
        'A change to a cited artifact makes its approval stale and returns the work to its gate.'
        ''
        '### Accepted Uncertainties'
        ''
        if ($uncertainty.Count -eq 0) { '- No approval record names an accepted uncertainty.' } else { $uncertainty }
        ''
        '### Enforcement Limits'
        ''
        '- The SHA-256 values are a policy-level integrity check. They are not a cryptographic control.'
        '- The write boundary judges file tools and shell commands with a visible target. It does not judge targets held in variables, scripts, package commands, other tools, or edits made outside the agent.'
        '- The implementation workflow, not the handoff writer, checks that the code matches the approved artifacts.'
        ''
        '## Test Conditions to Consider'
        ''
        '- [ ] The evidence named by each acceptance criterion exists and passes'
        '- [ ] Each listed screen, state, and transition is covered'
        '- [ ] Each platform boundary keeps its contract'
        '- [ ] The SHA-256 of each cited artifact matches before the implementation starts'
        ''
        '## Next Step'
        ''
        '- [ ] Promote this entry with `mcp__drm-harness__potential_to_issue` and the work mode `full-feature`'
        '- [ ] Create the feature folder with `mcp__drm-harness__new_active_feature_folder`'
        '- [ ] Run `/orchestrate` for the feature, or `/epic-plan` when the slice exceeds one feature'
    )
    return ($line -join "`n") + "`n"
}

Export-ModuleMember -Function @('Get-UxHandoffInputDefect', 'ConvertTo-UxHandoffAscii', 'New-UxHandoffCitationList', 'ConvertTo-UxHandoffPotentialMarkdown')
