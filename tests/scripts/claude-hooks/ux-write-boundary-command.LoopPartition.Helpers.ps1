<#
    Loop partition helper of ux-write-boundary-command.PlainForms.Tests.ps1 and
    ux-write-boundary-command.ProbeTable.Tests.ps1 (issue #1376). Functions only: the file sets no
    variable and runs no command when it is dot-sourced, once at discovery and once at run time.

    The loop cases over the generated rows take most of the time of the two suites, so they are
    divided over several test files. This helper holds the one table of the parts, the selector of
    the rows of a part, and the functions that evaluate rows. The callers load the copy of the
    command parser under test and ux-write-boundary-command.ProbeTable.Cases.ps1.
#>

function Get-UxBoundaryLoopPart {
    <#
    .SYNOPSIS
        Return every part of the generated row tables.
    .DESCRIPTION
        File is the test file that evaluates the part, Table is probe (Get-UxBoundaryProbeRow) or
        form (Get-UxBoundaryProbeFormRow), Copy is the runtime copy under test, Set is the Set of
        the form rows (empty for the probe rows), Path is the path label, and Count is the number
        of rows. The completeness case of each source file proves that the parts of a table hold
        every generated row exactly once for each copy.
    #>
    $form = 'ux-write-boundary-command.PlainForms'
    $probe = 'ux-write-boundary-command.ProbeTable'
    $claude = '.claude/hooks'
    $codex = '.codex/hooks'
    return @(
        @{ File = "$form.Tests.ps1"; Table = 'form'; Copy = $claude; Set = 'plain'; Path = 'store'; Count = 864 }
        @{ File = "$form.ClaudePlain.Tests.ps1"; Table = 'form'; Copy = $claude; Set = 'plain'; Path = 'governed'; Count = 864 }
        @{ File = "$form.ClaudePlain.Tests.ps1"; Table = 'form'; Copy = $claude; Set = 'plain'; Path = 'other'; Count = 864 }
        @{ File = "$form.ClaudeExcludedGoverned.Tests.ps1"; Table = 'form'; Copy = $claude; Set = 'excluded'; Path = 'governed'; Count = 907 }
        @{ File = "$form.ClaudeExcludedOther.Tests.ps1"; Table = 'form'; Copy = $claude; Set = 'excluded'; Path = 'other'; Count = 907 }
        @{ File = "$form.ClaudeExcludedStore.Tests.ps1"; Table = 'form'; Copy = $claude; Set = 'excluded'; Path = 'store'; Count = 907 }
        @{ File = "$form.CodexGoverned.Tests.ps1"; Table = 'form'; Copy = $codex; Set = 'plain'; Path = 'governed'; Count = 864 }
        @{ File = "$form.CodexGoverned.Tests.ps1"; Table = 'form'; Copy = $codex; Set = 'excluded'; Path = 'governed'; Count = 907 }
        @{ File = "$form.CodexOther.Tests.ps1"; Table = 'form'; Copy = $codex; Set = 'plain'; Path = 'other'; Count = 864 }
        @{ File = "$form.CodexOther.Tests.ps1"; Table = 'form'; Copy = $codex; Set = 'excluded'; Path = 'other'; Count = 907 }
        @{ File = "$form.CodexStore.Tests.ps1"; Table = 'form'; Copy = $codex; Set = 'plain'; Path = 'store'; Count = 864 }
        @{ File = "$form.CodexStore.Tests.ps1"; Table = 'form'; Copy = $codex; Set = 'excluded'; Path = 'store'; Count = 907 }
        @{ File = "$probe.ClaudeGoverned.Tests.ps1"; Table = 'probe'; Copy = $claude; Set = ''; Path = 'governed'; Count = 1224 }
        @{ File = "$probe.ClaudeOther.Tests.ps1"; Table = 'probe'; Copy = $claude; Set = ''; Path = 'other'; Count = 1224 }
        @{ File = "$probe.CodexGoverned.Tests.ps1"; Table = 'probe'; Copy = $codex; Set = ''; Path = 'governed'; Count = 1224 }
        @{ File = "$probe.CodexOther.Tests.ps1"; Table = 'probe'; Copy = $codex; Set = ''; Path = 'other'; Count = 1224 }
    )
}

function Select-UxBoundaryLoopPart {
    <# .SYNOPSIS Return the parts of one test file by its file name; a name that the table lacks throws. #>
    param([Parameter(Mandatory)] [string] $File)
    $part = @(Get-UxBoundaryLoopPart | Where-Object { $_.File -ceq $File })
    if ($part.Count -eq 0) { throw "Select-UxBoundaryLoopPart: the part table holds no part for the file '$File'." }
    return $part
}

function Select-UxBoundaryLoopRow {
    <# .SYNOPSIS Return the generated rows of one part: the Set matches and the Id ends with the path label. #>
    param([Parameter(Mandatory)] [hashtable[]] $Row, [Parameter(Mandatory)] [hashtable] $Part)
    $suffix = ".$($Part.Path)"
    return @(foreach ($entry in $Row) { if ([string] $entry['Set'] -ceq $Part.Set -and $entry.Id.EndsWith($suffix, [System.StringComparison]::Ordinal)) { $entry } })
}

function Get-UxBoundaryLoopFileFault {
    <# .SYNOPSIS Return one text for each part whose file is absent or does not load and evaluate the part through this helper. #>
    param([Parameter(Mandatory)] [hashtable[]] $Part)
    foreach ($entry in $Part) {
        $path = Join-Path $PSScriptRoot $entry.File
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { "$($entry.File): the file does not exist"; continue }
        $text = Get-Content -Raw -LiteralPath $path
        $case = if ($entry.Table -ceq 'probe') { 'has no differing row in the generated probe table with the path <Path>' } else { "has no differing row among the $($entry.Set) rows with the path <Path>" }
        if ($text -cnotmatch "LoopPartition\.Helpers\.ps1'\)") { "$($entry.File): the file does not load the helper" }
        if ($text -cnotmatch 'Select-UxBoundaryLoopPart -File \(Split-Path -Leaf \$PSCommandPath\)') { "$($entry.File): the file does not select its parts by its own name" }
        if (-not $text.Contains("It '$case' -ForEach", [System.StringComparison]::Ordinal)) { "$($entry.File): the file holds no case '$case'" }
    }
}

function Get-FixtureFormResult {
    <# .SYNOPSIS Return the result of the function under test for a fixture text, with {N} as a line feed and {U} as U+0001. #>
    param([string] $Text)
    return Get-UxWriteBoundaryCommandTarget -CommandText $Text.Replace('{N}', "`n").Replace('{U}', [string] [char] 1) -Cwd '/synthetic-worktrees/fixture-app' -ProfilePath '/synthetic-profiles/fixture-user'
}

function Get-FixtureProbeResult {
    <# .SYNOPSIS Return the result of the function under test for a fixture command text. #>
    param([string] $Text)
    return Get-UxWriteBoundaryCommandTarget -CommandText $Text -Cwd '/synthetic-worktrees/fixture-app' -ProfilePath '/synthetic-profiles/fixture-user'
}

function Get-FixtureDifferingRow {
    <# .SYNOPSIS Return the id of each row whose result is not its derived result. #>
    param([Parameter(Mandatory)] [hashtable[]] $Row, [Parameter(Mandatory)] [ValidateSet('form', 'probe')] [string] $Table)
    return @(foreach ($entry in $Row) {
            $result = if ($Table -ceq 'form') { Get-FixtureFormResult -Text $entry.Text } else { Get-FixtureProbeResult -Text $entry.Text }
            $observed = Get-UxBoundaryProbeObserved -Result $result
            if (-not (Test-UxBoundaryProbeRow -Row $entry -Observed $observed)) { $entry.Id }
        })
}
