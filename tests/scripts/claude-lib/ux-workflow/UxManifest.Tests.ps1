#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of UxManifest.psm1 (issue #1326, schema S4). Every file is an in-memory fixture.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-workflow/UxWorkflow.psm1') -Force -ErrorAction Stop
    . (Join-Path $PSScriptRoot 'UxWorkflow.Fixtures.ps1')

    $script:AbcSha256 = 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad'
    $script:ManifestPath = '.dev/ux/fixture-checkout/approvals/G2-1.manifest.json'
    $script:ExportPath = '.dev/ux/fixture-checkout/evidence/fixture-board.png'

    function Get-ManifestFile {
        # Return the in-memory files of a manifest over a.md, b.md, and one Penpot export.
        $file = @{ 'docs/b.md' = 'abc'; 'docs/a.md' = 'abc'; $script:ExportPath = 'abc' }
        $manifest = New-UxApprovalManifest -Gate G2 -WorkflowSlug fixture-checkout -EvidencePaths 'docs/b.md', 'docs/a.md' -Penpot (Get-UxFixturePenpot) -ByteReader (Get-UxFixtureReader -File $file)
        $file[$script:ManifestPath] = $manifest.Text
        return @{ File = $file; Manifest = $manifest }
    }

    function Test-ManifestFile {
        # Check a manifest text or object against the hash of its own bytes.
        param([hashtable] $File, [object] $Content)
        $File[$script:ManifestPath] = ConvertTo-UxFixtureByte -Content $Content
        $reader = Get-UxFixtureReader -File $File
        $expected = Get-UxApprovalManifestHash -ManifestPath $script:ManifestPath -ByteReader $reader
        return Test-UxApprovalManifestCurrent -ManifestPath $script:ManifestPath -ExpectedSha256 $expected -ByteReader $reader
    }
}

AfterAll {
    Remove-Module -Name UxWorkflow -Force -ErrorAction SilentlyContinue
}

Describe 'UxManifest' {
    Context 'hash' {
        It 'manifest-test-vector' {
            Get-UxApprovalManifestHash -ManifestPath 'fixture-path' -ByteReader (Get-UxFixtureReader -File @{ 'fixture-path' = 'abc' }) | Should -BeExactly $script:AbcSha256
        }

        It 'manifest-unreadable-null' {
            Get-UxApprovalManifestHash -ManifestPath 'fixture-path' -ByteReader { $null } | Should -BeNullOrEmpty
        }

        It 'receipt-test-vector' {
            Get-UxReceiptHash -ReceiptPath 'fixture-path' -ByteReader (Get-UxFixtureReader -File @{ 'fixture-path' = 'abc' }) | Should -BeExactly $script:AbcSha256
        }

        It 'receipt-unreadable-null' {
            Get-UxReceiptHash -ReceiptPath 'fixture-path' -ByteReader { $null } | Should -BeNullOrEmpty
        }

        It 'receipt-path-passed-to-reader' {
            $log = [System.Collections.Generic.List[string]]::new()
            $null = Get-UxReceiptHash -ReceiptPath 'fixture-receipts/one.json' -ByteReader (Get-UxFixtureReader -File @{} -Log $log)
            $log | Should -Be @('fixture-receipts/one.json')
        }

        It 'empty-file-is-readable' {
            Get-UxApprovalManifestHash -ManifestPath 'fixture-path' -ByteReader (Get-UxFixtureReader -File @{ 'fixture-path' = '' }) |
                Should -BeExactly 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855'
        }
    }

    Context 'canonical' {
        BeforeAll {
            $script:Canonical = (Get-ManifestFile).Manifest
            $script:CanonicalByte = [System.Text.UTF8Encoding]::new($false).GetBytes($script:Canonical.Text)
        }

        It 'without-penpot' {
            $manifest = New-UxApprovalManifest -Gate G1 -WorkflowSlug fixture-checkout -EvidencePaths 'docs/a.md' -ByteReader (Get-UxFixtureReader -File @{ 'docs/a.md' = 'abc' })
            $expected = @(
                '{'
                '  "entries": ['
                '    {'
                '      "path": "docs/a.md",'
                "      `"sha256`": `"$script:AbcSha256`""
                '    }'
                '  ],'
                '  "gate": "G1",'
                '  "schema_version": 1,'
                '  "workflow_slug": "fixture-checkout"'
                '}'
                ''
            ) -join "`n"
            $manifest.Text | Should -BeExactly $expected
        }

        It 'with-penpot' {
            $expected = @(
                '{'
                '  "entries": ['
                '    {'
                '      "path": "docs/a.md",'
                "      `"sha256`": `"$script:AbcSha256`""
                '    },'
                '    {'
                '      "path": "docs/b.md",'
                "      `"sha256`": `"$script:AbcSha256`""
                '    }'
                '  ],'
                '  "gate": "G2",'
                '  "penpot": ['
                '    {'
                '      "board_id": "fixture-board-1",'
                "      `"export_path`": `"$script:ExportPath`","
                "      `"export_sha256`": `"$script:AbcSha256`","
                '      "file_id": "fixture-file-1",'
                '      "page_id": "fixture-page-1"'
                '    }'
                '  ],'
                '  "schema_version": 1,'
                '  "workflow_slug": "fixture-checkout"'
                '}'
                ''
            ) -join "`n"
            $script:Canonical.Text | Should -BeExactly $expected
        }

        It 'starts-without-bom' { $script:CanonicalByte[0] | Should -Be 0x7B }

        It 'contains-no-cr' { $script:CanonicalByte | Should -Not -Contain 13 }

        It 'ends-with-one-lf' { $script:Canonical.Text | Should -MatchExactly '[^\n]\n\z' }

        It 'two-space-indent' {
            $indent = @($script:Canonical.Text -split "`n" | ForEach-Object { ($_ -replace '[^ ].*$', '').Length } | Sort-Object -Unique)
            $indent | Should -Be @(0, 2, 4, 6)
        }

        It 'keys-ordinal' {
            $keys = @([regex]::Matches($script:Canonical.Text, '(?m)^  "([a-z_]+)"') | ForEach-Object { $_.Groups[1].Value })
            $keys | Should -Be @('entries', 'gate', 'penpot', 'schema_version', 'workflow_slug')
        }

        It 'entries-sorted-from-unsorted-input' {
            # Ordinal order puts an uppercase letter before a lowercase one; culture order does not.
            $file = @{ 'docs/b.md' = 'abc'; 'docs/a.md' = 'abc'; 'docs/Z.md' = 'abc' }
            $manifest = New-UxApprovalManifest -Gate G1 -WorkflowSlug fixture-checkout -EvidencePaths 'docs/b.md', 'docs/a.md', 'docs/Z.md' -ByteReader (Get-UxFixtureReader -File $file)
            @((ConvertFrom-UxFixtureJson -Text $manifest.Text).entries.path) | Should -BeExactly @('docs/Z.md', 'docs/a.md', 'docs/b.md')
        }

        It 'lowercase-entry-hashes' {
            @((ConvertFrom-UxFixtureJson -Text $script:Canonical.Text).entries.sha256) | Should -BeExactly @($script:AbcSha256, $script:AbcSha256)
        }

        It 'sha256-recomputes' {
            $files = Get-ManifestFile
            Get-UxApprovalManifestHash -ManifestPath $script:ManifestPath -ByteReader (Get-UxFixtureReader -File $files.File) | Should -BeExactly $files.Manifest.Sha256
        }

        It 'escaped-path-round-trips' {
            $path = "docs/caf$([char]0xE9) `"quoted`".md"
            $manifest = New-UxApprovalManifest -Gate G1 -WorkflowSlug fixture-checkout -EvidencePaths $path -ByteReader (Get-UxFixtureReader -File @{ $path = 'abc' })
            (ConvertFrom-UxFixtureJson -Text $manifest.Text).entries[0].path | Should -BeExactly $path
        }
    }

    Context 'generate' {
        It '<Id>' -ForEach @(
            @{ Id = 'gate-G5'; Override = @{ Gate = 'G5' }; Message = "*Gate*'G5'*" }
            @{ Id = 'workflow-slug-not-kebab'; Override = @{ WorkflowSlug = 'Fixture_Checkout' }; Message = "*WorkflowSlug*'Fixture_Checkout'*" }
            @{ Id = 'empty-evidence-paths'; Override = @{ EvidencePaths = @() }; Message = '*EvidencePaths*at least one*' }
            @{ Id = 'duplicate-evidence-path'; Override = @{ EvidencePaths = @('docs/a.md', 'docs/a.md') }; Message = "*'docs/a.md'*more than once*" }
            @{ Id = 'backslash-path'; Override = @{ EvidencePaths = @('docs\a.md') }; Message = "*'docs\a.md'*backslash*" }
            @{ Id = 'absolute-path'; Override = @{ EvidencePaths = @('/docs/a.md') }; Message = "*'/docs/a.md'*repository-relative*" }
            @{ Id = 'unreadable-evidence-path'; Override = @{ EvidencePaths = @('docs/absent.md') }; Message = "*'docs/absent.md'*unreadable*" }
            @{ Id = 'penpot-export-unreadable'; Override = @{ Penpot = @(@{ file_id = 'fixture-f'; page_id = 'fixture-p'; board_id = 'fixture-b'; export_path = 'docs/absent.png' }) }; Message = "*export_path*'docs/absent.png'*unreadable*" }
            @{ Id = 'penpot-empty-file_id'; Override = @{ Penpot = @(@{ file_id = ''; page_id = 'fixture-p'; board_id = 'fixture-b'; export_path = 'docs/a.md' }) }; Message = '*Penpot file_id*non-empty*' }
        ) {
            # Arrange
            $arguments = @{ Gate = 'G1'; WorkflowSlug = 'fixture-checkout'; EvidencePaths = @('docs/a.md'); ByteReader = (Get-UxFixtureReader -File @{ 'docs/a.md' = 'abc' }) }
            foreach ($name in $Override.Keys) { $arguments[$name] = $Override[$name] }

            # Act / Assert
            { New-UxApprovalManifest @arguments } | Should -Throw -ExpectedMessage $Message
        }
    }

    Context 'staleness' {
        BeforeEach {
            $files = Get-ManifestFile
            $script:File = $files.File
            $script:Sha256 = $files.Manifest.Sha256
            $script:Check = { param($Expected = $script:Sha256) Test-UxApprovalManifestCurrent -ManifestPath $script:ManifestPath -ExpectedSha256 $Expected -ByteReader (Get-UxFixtureReader -File $script:File) }
        }

        It 'current' {
            $result = & $script:Check
            $result.Current | Should -BeTrue
            @($result.ReasonCodes).Count + @($result.MissingPaths).Count + @($result.ChangedPaths).Count | Should -Be 0
        }

        It 'uppercase-expected-matches' { (& $script:Check $script:Sha256.ToUpperInvariant()).Current | Should -BeTrue }

        It 'schema-version-one-point-zero-current' {
            $text = $script:File[$script:ManifestPath].Replace('"schema_version": 1,', '"schema_version": 1.0,')
            $text | Should -Match '1\.0,'
            (Test-ManifestFile -File $script:File -Content $text).Current | Should -BeTrue
        }

        It 'manifest-missing' {
            $script:File.Remove($script:ManifestPath)
            $result = & $script:Check
            $result.Current | Should -BeFalse
            $result.ReasonCodes | Should -Be @('MANIFEST_MISSING')
            $result.MissingPaths | Should -Be @($script:ManifestPath)
        }

        It '<Id>' -ForEach @(
            @{ Id = 'entry-missing'; Path = 'docs/a.md'; Content = $null; Code = 'ENTRY_MISSING' }
            @{ Id = 'entry-hash-mismatch'; Path = 'docs/a.md'; Content = 'changed'; Code = 'ENTRY_HASH_MISMATCH' }
            @{ Id = 'penpot-export-missing'; Path = '.dev/ux/fixture-checkout/evidence/fixture-board.png'; Content = $null; Code = 'PENPOT_EXPORT_MISSING' }
            @{ Id = 'penpot-export-hash-mismatch'; Path = '.dev/ux/fixture-checkout/evidence/fixture-board.png'; Content = 'changed'; Code = 'PENPOT_EXPORT_HASH_MISMATCH' }
        ) {
            # Arrange
            if ($null -eq $Content) { $script:File.Remove($Path) } else { $script:File[$Path] = $Content }

            # Act
            $result = & $script:Check

            # Assert
            $result.Current | Should -BeFalse
            $result.ReasonCodes | Should -Be @($Code)
            @($result.MissingPaths) | Should -Be @(if ($null -eq $Content) { $Path })
            @($result.ChangedPaths) | Should -Be @(if ($null -ne $Content) { $Path })
        }

        It 'all-paths-listed' {
            $manifest = New-UxApprovalManifest -Gate G2 -WorkflowSlug fixture-checkout -EvidencePaths 'a', 'b', 'c', 'd' -Penpot (Get-UxFixturePenpot) -ByteReader { , [byte[]](1, 2) }
            $file = @{ $script:ManifestPath = $manifest.Text; 'a' = 'changed'; 'c' = 'changed' }
            $result = Test-UxApprovalManifestCurrent -ManifestPath $script:ManifestPath -ExpectedSha256 $manifest.Sha256 -ByteReader (Get-UxFixtureReader -File $file)
            $result.ReasonCodes | Should -Be @('ENTRY_HASH_MISMATCH', 'ENTRY_MISSING', 'PENPOT_EXPORT_MISSING')
            $result.MissingPaths | Should -Be @('b', 'd', $script:ExportPath)
            $result.ChangedPaths | Should -Be @('a', 'c')
        }

        It 'hash-mismatch-continues' {
            $script:File.Remove('docs/b.md')
            $result = & $script:Check ('0' * 64)
            $result.ReasonCodes | Should -Be @('MANIFEST_HASH_MISMATCH', 'ENTRY_MISSING')
            $result.ChangedPaths | Should -Be @($script:ManifestPath)
            $result.MissingPaths | Should -Be @('docs/b.md')
        }

        It 'malformed-stops' {
            $script:File[$script:ManifestPath] = '{}'
            $script:File.Remove('docs/b.md')
            $result = & $script:Check
            $result.ReasonCodes | Should -Be @('MANIFEST_MALFORMED')
            @($result.MissingPaths).Count + @($result.ChangedPaths).Count | Should -Be 0
        }
    }

    Context 'malformed' {
        It '<Id>' -ForEach @(
            @{ Id = 'schema-version-missing'; Edit = @{ schema_version = '$REMOVED' } }
            @{ Id = 'schema-version-2'; Edit = @{ schema_version = 2 } }
            @{ Id = 'schema-version-string'; Edit = @{ schema_version = '1' } }
            @{ Id = 'schema-version-bool'; Edit = @{ schema_version = $true } }
            @{ Id = 'gate-missing'; Edit = @{ gate = '$REMOVED' } }
            @{ Id = 'gate-G5'; Edit = @{ gate = 'G5' } }
            @{ Id = 'workflow-slug-missing'; Edit = @{ workflow_slug = '$REMOVED' } }
            @{ Id = 'workflow-slug-not-kebab'; Edit = @{ workflow_slug = 'Fixture-Checkout' } }
            @{ Id = 'entries-missing'; Edit = @{ entries = '$REMOVED' } }
            @{ Id = 'entries-empty'; Edit = @{ entries = @() } }
            @{ Id = 'entries-not-list'; Edit = @{ entries = @{ path = 'docs/a.md' } } }
            @{ Id = 'entry-not-object'; Edit = @{ entries = @('docs/a.md') } }
            @{ Id = 'entries-unsorted'; Entry = @(@{ path = 'docs/b.md' }, @{ path = 'docs/a.md' }) }
            @{ Id = 'duplicate-path'; Entry = @(@{ path = 'docs/a.md' }, @{ path = 'docs/a.md' }) }
            @{ Id = 'entry-missing-path'; Entry = @(@{ path = '$REMOVED' }) }
            @{ Id = 'entry-missing-sha256'; Entry = @(@{ path = 'docs/a.md'; sha256 = '$REMOVED' }) }
            @{ Id = 'path-backslash'; Entry = @(@{ path = 'docs\a.md' }) }
            @{ Id = 'path-leading-slash'; Entry = @(@{ path = '/docs/a.md' }) }
            @{ Id = 'path-drive-prefix'; Entry = @(@{ path = 'C:/docs/a.md' }) }
            @{ Id = 'entry-sha256-non-hex'; Entry = @(@{ path = 'docs/a.md'; sha256 = 'g' * 64 }) }
            @{ Id = 'entry-sha256-uppercase'; Entry = @(@{ path = 'docs/a.md'; sha256 = 'A' * 64 }) }
            @{ Id = 'penpot-not-list'; Edit = @{ penpot = 'fixture-board-1' } }
            @{ Id = 'penpot-null'; Edit = @{ penpot = $null } }
            @{ Id = 'penpot-entry-not-object'; Edit = @{ penpot = @('fixture-board-1') } }
            @{ Id = 'penpot-empty-file_id'; Penpot = @{ file_id = '' } }
            @{ Id = 'penpot-whitespace-file_id'; Penpot = @{ file_id = " `t" } }
            @{ Id = 'penpot-empty-page_id'; Penpot = @{ page_id = '' } }
            @{ Id = 'penpot-empty-board_id'; Penpot = @{ board_id = '' } }
            @{ Id = 'penpot-empty-export_path'; Penpot = @{ export_path = '' } }
            @{ Id = 'penpot-missing-export_sha256'; Penpot = @{ export_sha256 = '$REMOVED' } }
            @{ Id = 'penpot-export-sha256-non-hex'; Penpot = @{ export_sha256 = 'g' * 64 } }
            @{ Id = 'penpot-export-sha256-uppercase'; Penpot = @{ export_sha256 = 'A' * 64 } }
            @{ Id = 'not-json'; Text = '{"schema_version": 1,' }
            @{ Id = 'empty-file'; Text = '' }
            @{ Id = 'root-not-object'; Text = '[]' }
        ) {
            # Arrange: change one rule of a manifest that is otherwise current.
            $files = Get-ManifestFile
            $content = ConvertFrom-UxFixtureJson -Text $files.Manifest.Text
            $row = $_
            if ($row.ContainsKey('Edit')) { $content = Edit-UxFixture -InputObject $content -Edit $row.Edit }
            if ($row.ContainsKey('Entry')) { $content.entries = @($row.Entry | ForEach-Object { Edit-UxFixture -InputObject @{ path = 'docs/a.md'; sha256 = $script:AbcSha256 } -Edit $_ }) }
            if ($row.ContainsKey('Penpot')) { $content.penpot[0] = Edit-UxFixture -InputObject $content.penpot[0] -Edit $row.Penpot }
            if ($row.ContainsKey('Text')) { $content = $row.Text }

            # Act
            $result = Test-ManifestFile -File $files.File -Content $content

            # Assert
            $result.Current | Should -BeFalse
            $result.ReasonCodes | Should -Be @('MANIFEST_MALFORMED')
        }
    }
}
