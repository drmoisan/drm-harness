#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Inventory snapshot properties over small inputs: marker values, the byte bound, and an unclassifiable
    input (issue #1376).

.DESCRIPTION
    Divided from DocsInventoryProperties.Tests.ps1. Each case builds its own inputs, so this file makes no
    baseline build. Covered: marker values in every configuration value position never reach the snapshot
    text; the 1,048,575 / 1,048,576 / 1,048,577-byte size bound (the over-bound case is an IN_TEST_ROWS
    row); and an unclassifiable Python input.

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

    . (Join-Path -Path $PSScriptRoot -ChildPath 'DocsInventoryProperties.Helpers.ps1')
}

AfterAll {
    Remove-Module -Name DocsInventory, DocsAnalyzerPythonNative, DocsPythonNativeProtocol, DocsInventorySnapshot, DocsAnalyzerConfigFiles, DocsJsonSchemaKeys, DocsYamlKeys, DocsTomlKeys, DocsAnalyzerArchitecture, DocsAnalyzerPythonApi, DocsAnalyzerPythonHttp, DocsPythonHttpSites, DocsAnalyzerPythonCli, DocsPythonCliTyper, DocsPythonCliClick, DocsPythonCliArgparse, DocsPythonBindings, DocsPythonSyntax, DocsPythonTokens, DocsSourceText, DocsProfile, DocsAnalyzerRegistry, DocsSchema, DocsSchemaWalk, DocsSurface, DocsFinding, DocsJson, DiscoveryEncoding, Docs.TestSupport -Force -ErrorAction SilentlyContinue
}

Describe 'Inventory snapshot properties over both corpora' {
    It 'property: marker values in every TOML, template env, JSON Schema and YAML value position never appear in the snapshot text and element properties carry only key and shape names' {
        $seed = 102263
        $random = [System.Random]::new($seed)
        for ($iteration = 0; $iteration -lt 3; $iteration++) {
            $markers = [System.Collections.Generic.List[string]]::new()
            $next = { $value = 'MK' + $random.Next(100000, 999999) + 'Z'; $markers.Add($value); return $value }
            $files = [ordered]@{
                $script:ProfilePath     = (Get-TestProfileText -SourceRoot @('config') -ElementKind @('config-key'))
                'config/pyproject.toml' = "[project]`nname = `"$(& $next)`"`n[tool.black]`nline-length = 88`ntarget = [`"$(& $next)`"]`n[tool.poetry]`nname = `"$(& $next)`"`n[tool.ruff]`nselect = [`"$(& $next)`", `"$(& $next)`"]`ninline = { nested = `"$(& $next)`" }`n[[tool.mypy.overrides]]`nmodule = `"$(& $next)`"`n"
                'config/.env.example'   = "# $(& $next)`nexport KEY=`"$(& $next)`"`nPLAIN=$(& $next)`nMULTI='first $(& $next)`nsecond $(& $next)'`nEMPTY=`n"
                'config/.env'           = "SECRET=$(& $next)`n"
                'config/s.schema.json'  = "{`n  `"type`": `"object`",`n  `"required`": [`"name`"],`n  `"properties`": {`n    `"name`": {`"type`": `"string`", `"default`": `"$(& $next)`", `"pattern`": `"$(& $next)`", `"description`": `"$(& $next)`"},`n    `"mode`": {`"enum`": [`"$(& $next)`"], `"const`": `"$(& $next)`", `"examples`": [`"$(& $next)`"]},`n    `"nested`": {`"type`": `"object`", `"properties`": {`"flag`": {`"type`": `"boolean`", `"default`": `"$(& $next)`"}}}`n  }`n}`n"
                'config/app.yaml'       = "database:`n  host: $(& $next)`n  port: 5432`nfeatures:`n  - $(& $next)`n  - name: $(& $next)`n    enabled: true`nflow: [$(& $next)]`nnote: |`n  $(& $next)`nquoted: `"$(& $next)`"`n"
            }
            $run = Invoke-TestInventory -File $files
            $run.Result.ExitCode | Should -Be 0 -Because "seed $seed, iteration $iteration"
            $run.Snapshot['elements'].Count | Should -BeGreaterThan 15 -Because "seed $seed, iteration $iteration"
            $markers.Count | Should -BeGreaterThan 20
            foreach ($marker in $markers) { $run.Text.Contains($marker) | Should -BeFalse -Because "seed $seed, iteration $iteration, marker $marker" }
            foreach ($element in $run.Snapshot['elements']) {
                foreach ($property in $element['properties']) { @('format', 'value_type', 'schema_type', 'required', 'conditional') | Should -Contain $property['name'] -Because "seed $seed, iteration $iteration, $($element['declaration'])" }
            }
            @($run.Snapshot['diagnostics'] | ForEach-Object { $_['code'] + '|' + $_['path'] } | Sort-Object) | Should -Be @('ENV_FILE_NOT_CAPTURED|config/.env', 'TOML_INLINE_TABLE_NOT_EXPANDED|config/pyproject.toml', 'YAML_FLOW_COLLECTION_NOT_EXPANDED|config/app.yaml') -Because "seed $seed, iteration $iteration"
        }
    }

    It 'property: inputs of 1,048,575 and 1,048,576 bytes are accepted and 1,048,577 bytes yields the over-bound code with no element and no inputs entry' {
        $seed = 102264
        $random = [System.Random]::new($seed)
        foreach ($size in @(1048575, 1048576, 1048577)) {
            $filler = [string][char] (97 + $random.Next(26))
            $comment = '# ' + [string]::new($filler, $size - 3) + "`n"
            [System.Text.UTF8Encoding]::new($false).GetByteCount($comment) | Should -Be $size
            $files = [ordered]@{ $script:ProfilePath = (Get-TestProfileText -SourceRoot @('src') -ElementKind @('public-symbol')); 'src/big.py' = $comment; 'src/ok.py' = "value = 1`n" }
            $run = Invoke-TestInventory -File $files -Argument @{ Analyzer = [string[]]@('python-public-api') }
            $because = "seed $seed, size $size, filler $filler"
            $run.Result.ExitCode | Should -Be 0 -Because $because
            $inputs = @($run.Snapshot['inputs'] | ForEach-Object { $_['path'] })
            $elementPaths = @($run.Snapshot['elements'] | ForEach-Object { $_['path'] })
            $codes = @($run.Snapshot['diagnostics'] | ForEach-Object { $_['code'] + '|' + $_['path'] })
            if ($size -le 1048576) {
                $inputs | Should -Be @('src/big.py', 'src/ok.py') -Because $because
                @($run.Snapshot['inputs'] | Where-Object { $_['path'] -ceq 'src/big.py' })[0]['size'] | Should -Be $size -Because $because
                $codes | Should -BeNullOrEmpty -Because $because
            } else {
                $inputs | Should -Be @('src/ok.py') -Because $because
                $codes | Should -Be @('DOCS_INPUT_TOO_LARGE|src/big.py') -Because $because
                $run.Snapshot['diagnostics'][0]['blocking'] | Should -BeFalse -Because $because
                $run.Snapshot['diagnostics'][0]['analyzer_id'] | Should -BeExactly 'docs-capture' -Because $because
            }
            $elementPaths | Should -Be @('src/ok.py') -Because $because
        }
    }

    It 'property: an unclassifiable Python input yields PYTHON_LEXER_UNCLASSIFIED with no element from that file while another file keeps its elements' {
        $seed = 102265
        $random = [System.Random]::new($seed)
        foreach ($iteration in 0..2) {
            $character = @('$', '?', '`')[$random.Next(3)]
            $files = [ordered]@{ $script:ProfilePath = (Get-TestProfileText -SourceRoot @('src') -ElementKind @('public-symbol')); 'src/bad.py' = "def kept():`n    pass`nvalue = $character`n"; 'src/ok.py' = "other = 1`n" }
            $run = Invoke-TestInventory -File $files -Argument @{ Analyzer = [string[]]@('python-public-api') }
            $because = "seed $seed, iteration $iteration, character $character"
            $run.Result.ExitCode | Should -Be 1 -Because $because
            @($run.Snapshot['diagnostics'] | ForEach-Object { $_['code'] + '|' + $_['path'] + '|' + $_['blocking'] }) | Should -Be @('PYTHON_LEXER_UNCLASSIFIED|src/bad.py|True') -Because $because
            @($run.Snapshot['elements'] | ForEach-Object { $_['path'] }) | Should -Be @('src/ok.py') -Because $because
            @($run.Result.Findings | ForEach-Object { $_['code'] }) | Should -Be @('DOCS_INVENTORY_BLOCKING_DIAGNOSTIC') -Because $because
        }
    }
}
