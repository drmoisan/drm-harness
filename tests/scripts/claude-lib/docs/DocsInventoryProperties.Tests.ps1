#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Seeded property tests over the inventory snapshot of issue #1022.

.DESCRIPTION
    Every property test uses [System.Random]::new($seed) and carries the seed in its failure
    message. The snapshot is built through Invoke-DocsInventoryCommand against the 1020 in-memory
    context with a fixed clock over both committed corpora (read in place). Covered: element_id and
    analysis_method invariants; source_sha256 against 1020 Get-DocsDeclarationSha256 with edits
    inside and outside line_range, line-ending variants and the whole-file architecture-component
    digest; case-distinct names with ordinal order under a culture whose collation differs; and the
    CORPUS_CODES census with the 1020 diagnostic code grammar.

    The other properties are in DocsInventoryProperties.RepeatedBuild.Tests.ps1,
    DocsInventoryProperties.PermutationFirst.Tests.ps1,
    DocsInventoryProperties.PermutationSecond.Tests.ps1, and
    DocsInventoryProperties.InputVariants.Tests.ps1 (issue #1376). The fixture functions are in
    DocsInventoryProperties.Helpers.ps1.

.NOTES
    To reproduce a failure, re-run the failing It block with the seed printed in its failure
    message. The suite writes no files and depends on no other suite, so it runs in any order.
#>

BeforeAll {
    $script:LibraryRoot = Join-Path -Path $PSScriptRoot -ChildPath '../../../../.claude/lib'
    Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath 'docs/DocsJson.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath 'docs/DocsFinding.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath 'docs/DocsSurface.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath 'docs/DocsSchema.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath 'docs/DocsProfile.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath 'docs/DocsAnalyzerRegistry.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath 'docs/DocsSourceText.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath 'docs/DocsAnalyzerConfigFiles.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $script:LibraryRoot -ChildPath 'docs/DocsInventory.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath 'Docs.TestSupport.psm1') -Force -ErrorAction Stop

    $script:ProfilePath = Get-DocsDefaultProfilePath
    $script:CodePattern = '^[A-Z][A-Z0-9_]*$(?![\s\S])'

    . (Join-Path -Path $PSScriptRoot -ChildPath 'DocsInventoryProperties.Helpers.ps1')
    $script:PythonCorpus = Read-TestCorpus -Name 'python-surface-corpus.json'
    $script:ConfigCorpus = Read-TestCorpus -Name 'config-surface-corpus.json'
}

AfterAll {
    Remove-Module -Name DocsInventory, DocsAnalyzerPythonNative, DocsPythonNativeProtocol, DocsInventorySnapshot, DocsAnalyzerConfigFiles, DocsJsonSchemaKeys, DocsYamlKeys, DocsTomlKeys, DocsAnalyzerArchitecture, DocsAnalyzerPythonApi, DocsAnalyzerPythonHttp, DocsPythonHttpSites, DocsAnalyzerPythonCli, DocsPythonCliTyper, DocsPythonCliClick, DocsPythonCliArgparse, DocsPythonBindings, DocsPythonSyntax, DocsPythonTokens, DocsSourceText, DocsProfile, DocsAnalyzerRegistry, DocsSchema, DocsSchemaWalk, DocsSurface, DocsFinding, DocsJson, DiscoveryEncoding, Docs.TestSupport -Force -ErrorAction SilentlyContinue
}

Describe 'Inventory snapshot properties over both corpora' {
    BeforeAll {
        $script:Files = Get-TestCorpusFile
        $script:Baseline = Invoke-TestInventory -File $script:Files
        $script:Baseline.Result.ExitCode | Should -Be 1 -Because 'both corpora carry blocking diagnostics by design'
    }

    It 'property: every element_id equals Get-DocsElementId of its kind, path and declaration and every element records analysis_method scanner' {
        $seed = 102261
        $random = [System.Random]::new($seed)
        $elements = @($script:Baseline.Snapshot['elements'] | Sort-Object -Property @{ Expression = { $random.Next() } })
        $elements.Count | Should -BeGreaterThan 100
        foreach ($element in $elements) {
            $element['element_id'] | Should -BeExactly (Get-DocsElementId -Kind $element['kind'] -Path $element['path'] -Declaration $element['declaration']) -Because "seed $seed, $($element['declaration'])"
            $element['analysis_method'] | Should -BeExactly 'scanner' -Because "seed $seed, $($element['declaration'])"
        }
    }

    It 'property: every source_sha256 equals Get-DocsDeclarationSha256 over the captured text and line_range; an edit inside the range changes it, an edit outside or a line-ending variant does not, and an architecture-component changes for an edit anywhere' {
        $seed = 102262
        $random = [System.Random]::new($seed)
        foreach ($element in $script:Baseline.Snapshot['elements']) {
            $text = [string] $script:Files[[string] $element['path']]
            $range = Get-TestLineRange -Element $element
            $element['source_sha256'] | Should -BeExactly (Get-DocsDeclarationSha256 -Text $text -LineRange $range) -Because "seed $seed, $($element['declaration'])"
            if ($element['kind'] -ceq 'architecture-component') { $range | Should -BeNullOrEmpty -Because "seed $seed, $($element['declaration'])" }
        }
        $sample = @($script:Baseline.Snapshot['elements'] | Sort-Object -Property @{ Expression = { $random.Next() } } | Select-Object -First 40)
        foreach ($element in $sample) {
            $text = [string] $script:Files[[string] $element['path']]
            $range = Get-TestLineRange -Element $element
            [string[]] $sourceLines = ConvertTo-DocsSourceLine -Text $text
            $lines = [System.Collections.Generic.List[string]]::new($sourceLines)
            $because = "seed $seed, $($element['kind']) $($element['declaration']) range $(if ($null -eq $range) { 'null' } else { $range -join '-' })"
            $digest = [string] $element['source_sha256']
            $withinLines = if ($null -eq $range) { @(1..$lines.Count) } else { @($range[0]..$range[1]) }
            $inside = $withinLines[$random.Next($withinLines.Count)]
            $edited = [System.Collections.Generic.List[string]]::new($lines)
            $edited[$inside - 1] = $edited[$inside - 1] + ' # edited'
            (Get-DocsDeclarationSha256 -Text (($edited -join "`n") + "`n") -LineRange $range) | Should -Not -BeExactly $digest -Because "$because, edit inside at line $inside"
            if ($null -ne $range) {
                $outsideLines = @(1..$lines.Count | Where-Object { $_ -lt $range[0] -or $_ -gt $range[1] })
                if ($outsideLines.Count -gt 0) {
                    $outside = $outsideLines[$random.Next($outsideLines.Count)]
                    $edited = [System.Collections.Generic.List[string]]::new($lines)
                    $edited[$outside - 1] = $edited[$outside - 1] + ' # edited'
                    (Get-DocsDeclarationSha256 -Text (($edited -join "`n") + "`n") -LineRange $range) | Should -BeExactly $digest -Because "$because, edit outside at line $outside"
                }
            }
            $crlf = ($lines -join "`r`n") + "`r`n"
            $cr = ($lines -join "`r") + "`r"
            $lf = ($lines -join "`n")
            (Get-DocsDeclarationSha256 -Text $crlf -LineRange $range) | Should -BeExactly $digest -Because "$because, CRLF variant"
            (Get-DocsDeclarationSha256 -Text $cr -LineRange $range) | Should -BeExactly $digest -Because "$because, CR variant"
            if ($lines[$lines.Count - 1].Length -gt 0) { (Get-DocsDeclarationSha256 -Text $lf -LineRange $range) | Should -BeExactly $digest -Because "$because, no trailing newline" }
            (Get-DocsDeclarationSha256 -Text ([string][char]0xFEFF + $lf + "`n") -LineRange $range) | Should -BeExactly $digest -Because "$because, BOM variant"
        }
        # The analyzer path (through the registry, because Invoke-DocsAnalyzer re-imports the analyzer
        # module with -Force): an edit inside a key's range changes the emitted element digest, an edit outside does not.
        $registry = Get-DocsAnalyzerRegistration
        $configRow = @($registry | Where-Object { [string] $_.Id -ceq 'config-files' })[0]
        $analyze = { param($Text) Invoke-DocsAnalyzer -Registration $configRow -CapturedInput @(New-DocsCapturedInput -Path 'config/app.yaml' -Bytes ([System.Text.UTF8Encoding]::new($false).GetBytes($Text))) -Selection $null }
        $original = & $analyze "database:`n  host: MARKER_HOST`n  port: 5432`nnote: |`n  MARKER_BLOCK`n"
        $insideEdit = & $analyze "database:`n  host: MARKER_OTHER`n  port: 5432`nnote: |`n  MARKER_BLOCK`n"
        $outsideEdit = & $analyze "database:`n  host: MARKER_HOST`n  port: 5432`nnote: |`n  MARKER_CHANGED`n"
        $hostOf = { param($Output) @($Output.Elements | Where-Object { $_['declaration'] -ceq 'database.host' })[0] }
        (& $hostOf $insideEdit)['source_sha256'] | Should -Not -BeExactly (& $hostOf $original)['source_sha256'] -Because "seed $seed, analyzer edit inside"
        (& $hostOf $outsideEdit)['source_sha256'] | Should -BeExactly (& $hostOf $original)['source_sha256'] -Because "seed $seed, analyzer edit outside"
        (& $hostOf $insideEdit)['element_id'] | Should -BeExactly (& $hostOf $original)['element_id'] -Because "seed $seed, the identifier ignores the digest"
    }
}

Describe 'Ordinal ordering under a differing culture' {
    BeforeAll {
        $script:OriginalCulture = [System.Globalization.CultureInfo]::CurrentCulture
        $script:OriginalUiCulture = [System.Globalization.CultureInfo]::CurrentUICulture
    }

    AfterAll {
        [System.Globalization.CultureInfo]::CurrentCulture = $script:OriginalCulture
        [System.Globalization.CultureInfo]::CurrentUICulture = $script:OriginalUiCulture
    }

    It 'property: App and app stay distinct and the element, input and diagnostic order equals ordinal order with CurrentCulture set to a culture whose collation differs' {
        $seed = 102266
        $random = [System.Random]::new($seed)
        $culture = [System.Globalization.CultureInfo]::GetCultureInfo(@('da-DK', 'sv-SE', 'tr-TR')[$random.Next(3)])
        [System.Globalization.CultureInfo]::CurrentCulture = $culture
        [string[]] $cultureSorted = @('src/B.py', 'src/a.py')
        [Array]::Sort($cultureSorted, [System.StringComparer]::CurrentCulture)
        $cultureSorted | Should -Be @('src/a.py', 'src/B.py') -Because "seed $seed, $($culture.Name) sorts case-insensitively unlike ordinal"
        for ($iteration = 0; $iteration -lt 3; $iteration++) {
            $suffix = [string] $random.Next(0, 1000)
            $files = [ordered]@{
                $script:ProfilePath = (Get-TestProfileText -SourceRoot @('src') -ElementKind @('public-symbol', 'architecture-component'))
                'src/a.py'          = "class App$suffix`:`n    pass`n`ndef app$suffix():`n    pass`n`nAPP = 1`n"
                'src/B.py'          = "value = `$`n"
                'src/i.py'          = "I = 1`ni = 2`n"
            }
            $run = Invoke-TestInventory -File $files
            $because = "seed $seed, iteration $iteration, culture $($culture.Name)"
            [string[]] $declarations = @($run.Snapshot['elements'] | Where-Object { $_['kind'] -ceq 'public-symbol' } | ForEach-Object { [string] $_['declaration'] })
            [Array]::Sort($declarations, [System.StringComparer]::Ordinal)
            ($declarations -join ',') | Should -BeExactly "a.APP,a.App$suffix,a.app$suffix,i.I,i.i" -Because $because
            @($run.Snapshot['elements'] | Where-Object { $_['declaration'] -cmatch '^a\.[Aa]pp[0-9]+$' }).Count | Should -Be 2 -Because "$because, App and app are distinct elements"
            [string[]] $ids = @($run.Snapshot['elements'] | ForEach-Object { [string] $_['element_id'] })
            [string[]] $ordinal = [string[]] $ids.Clone()
            [Array]::Sort($ordinal, [System.StringComparer]::Ordinal)
            ($ids -join ',') | Should -BeExactly ($ordinal -join ',') -Because "$because, elements"
            @($run.Snapshot['inputs'] | ForEach-Object { $_['path'] }) | Should -Be @('src/B.py', 'src/a.py', 'src/i.py') -Because "$because, inputs in ordinal order"
            [string[]] $diagnosticIds = @($run.Snapshot['diagnostics'] | ForEach-Object { [string] $_['id'] })
            [string[]] $ordinalDiagnostics = [string[]] $diagnosticIds.Clone()
            [Array]::Sort($ordinalDiagnostics, [System.StringComparer]::Ordinal)
            ($diagnosticIds -join ',') | Should -BeExactly ($ordinalDiagnostics -join ',') -Because "$because, diagnostics"
            [System.Globalization.CultureInfo]::CurrentCulture.Name | Should -BeExactly $culture.Name -Because "$because, the culture stays set during the run"
        }
    }
}

Describe 'Corpus census' {
    It 'every CORPUS_CODES code has at least one python corpus expected_diagnostics entry, every expected code in both corpora matches the 1020 grammar, and the four IN_TEST_ROWS are proven in test code' {
        # IN_TEST_ROWS (no corpus entry, proven by inputs built in test code): DOCS_INPUT_TOO_LARGE and
        # DOCS_INPUT_NOT_UTF8 (the two 1020 capture rows; [P4-T3] DocsInventorySnapshot.Tests.ps1 and
        # [P4-T6] DocsInventoryProperties.InputVariants.Tests.ps1), PYTHON_TOKEN_LIMIT ([P1-T2]
        # DocsPythonTokens.LimitExceeded.Tests.ps1) and
        # ARCHITECTURE_EDGE_LIMIT ([P3-T8] DocsAnalyzerArchitecture.Tests.ps1).
        $corpusCodes = @(
            'PYTHON_ENCODING_UNSUPPORTED', 'PYTHON_LEXER_UNTERMINATED', 'PYTHON_LEXER_UNCLASSIFIED', 'PYTHON_INDENTATION_INVALID', 'PYTHON_IDENTIFIER_NON_ASCII', 'PYTHON_IMPORT_STAR_FRAMEWORK', 'PYTHON_IMPORT_NESTED_FRAMEWORK', 'PYTHON_BINDING_AMBIGUOUS',
            'CLI_DYNAMIC_REGISTRATION', 'CLI_REGISTRATION_IN_LOOP', 'CLI_UNBOUND_REGISTRATION', 'CLI_PARENTS_UNRESOLVED', 'CLI_CUSTOM_CLASS', 'CLI_DECORATOR_INDIRECT', 'CLI_TYPER_PARAMETER_UNRESOLVED', 'CLI_CONSOLE_SCRIPT_UNSUPPORTED',
            'HTTP_DYNAMIC_ROUTE', 'HTTP_PREFIX_DYNAMIC', 'HTTP_ROUTE_IN_LOOP', 'HTTP_MOUNT_UNRESOLVED', 'HTTP_UNBOUND_ROUTE', 'HTTP_METHOD_VIEW_UNRESOLVED', 'HTTP_INCLUDE_UNRESOLVED',
            'PUBLIC_API_DYNAMIC_ALL', 'PUBLIC_API_NAME_UNRESOLVED', 'PUBLIC_API_STAR_IMPORT', 'PUBLIC_API_CONDITIONAL_DEFINITION', 'PUBLIC_API_UNPACKING_TARGET', 'PUBLIC_API_MODULE_NOT_IMPORTABLE',
            'ARCHITECTURE_DYNAMIC_IMPORT', 'ARCHITECTURE_RELATIVE_IMPORT_UNRESOLVED', 'ARCHITECTURE_MODULE_NAME_INVALID'
        )
        $inTestRows = @('DOCS_INPUT_TOO_LARGE', 'DOCS_INPUT_NOT_UTF8', 'PYTHON_TOKEN_LIMIT', 'ARCHITECTURE_EDGE_LIMIT')
        $corpusCodes.Count | Should -Be 32
        $pythonCodes = @($script:PythonCorpus['expected_diagnostics'] | ForEach-Object { [string] $_['code'] })
        foreach ($code in $corpusCodes) {
            $code | Should -Match $script:CodePattern
            @($pythonCodes | Where-Object { $_ -ceq $code }).Count | Should -BeGreaterThan 0 -Because "code $code has a corpus entry"
            $inTestRows | Should -Not -Contain $code
        }
        foreach ($code in $inTestRows) { @($pythonCodes | Where-Object { $_ -ceq $code }).Count | Should -Be 0 -Because "in-test row $code has no corpus entry" }
        foreach ($entry in @($script:PythonCorpus['expected_diagnostics']) + @($script:ConfigCorpus['expected_diagnostics'])) {
            [string] $entry['code'] | Should -Match $script:CodePattern -Because "$($entry['code']) at $($entry['path'])"
        }
    }
}
