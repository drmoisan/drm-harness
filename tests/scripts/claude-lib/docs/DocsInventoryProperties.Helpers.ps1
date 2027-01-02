<#
    Fixture, build, and permuted context functions of the DocsInventoryProperties suites (issue #1376),
    moved from DocsInventoryProperties.Tests.ps1. Functions only: the file sets no variable and runs no
    command when it is dot-sourced in BeforeAll. The caller imports the docs modules and
    Docs.TestSupport.psm1 and sets the script variable ProfilePath, and PythonCorpus and ConfigCorpus before
    it calls Get-TestCorpusFile.
#>

function Read-TestCorpus {
    param([string] $Name)
    $parsed = ConvertFrom-DocsJsonText -Text ([System.IO.File]::ReadAllText((Join-Path -Path $PSScriptRoot -ChildPath "fixtures/$Name"), [System.Text.UTF8Encoding]::new($false)))
    $parsed.Findings.Count | Should -Be 0 -Because "the committed corpus $Name parses"
    return $parsed.Value
}

function Get-TestProfileText {
    param([string[]] $SourceRoot = @('src', 'config'), [string[]] $ElementKind)
    $starter = New-DocsStarterProfile -RepositoryId 'corpus'
    $starter['surface_selection']['source_roots'] = $SourceRoot
    if ($null -ne $ElementKind) { $starter['surface_selection']['element_kinds'] = $ElementKind }
    return ConvertTo-DocsJsonText -Value $starter -Indented
}

function Get-TestCorpusFile {
    $files = [ordered]@{ $script:ProfilePath = (Get-TestProfileText) }
    foreach ($key in $script:PythonCorpus['inputs'].Keys) { $files[[string] $key] = [string] $script:PythonCorpus['inputs'][$key] }
    foreach ($key in $script:ConfigCorpus['inputs'].Keys) { $files[[string] $key] = [string] $script:ConfigCorpus['inputs'][$key] }
    return $files
}

function Get-TestPermutedContext {
    # Wraps the in-memory context so that ListFile returns its paths in a seeded random order.
    param([object] $Context, [System.Random] $Random)
    $inner = $Context.ListFile
    $generator = $Random
    $listFile = {
        param($RelativeRoot)
        $paths = & $inner $RelativeRoot
        return , [string[]]@(@($paths) | Sort-Object -Property @{ Expression = { $generator.Next() } })
    }.GetNewClosure()
    return [pscustomobject]@{
        RepositoryRoot = $Context.RepositoryRoot
        ReadText       = $Context.ReadText
        ReadBytes      = $Context.ReadBytes
        TestFile       = $Context.TestFile
        ListFile       = $listFile
        WriteText      = $Context.WriteText
        UtcNow         = $Context.UtcNow
        InvokeProcess  = $Context.InvokeProcess
    }
}

function Invoke-TestInventory {
    param([System.Collections.IDictionary] $File, [hashtable] $Argument = @{}, [object] $Context)
    if ($null -eq $Context) { $Context = (New-DocsTestContext -File $File).Context }
    $result = Invoke-DocsInventoryCommand -Argument $Argument -Context $Context
    return @{ Result = $result; Snapshot = $result.Result.snapshot; Text = (ConvertTo-DocsJsonText -Value $result.Result.snapshot -Indented) }
}

function Get-TestLineRange {
    param([System.Collections.IDictionary] $Element)
    if ($null -eq $Element['line_range']) { return $null }
    return [int[]]@([int] $Element['line_range']['start'], [int] $Element['line_range']['end'])
}
