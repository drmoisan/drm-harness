#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of hashing, PNG checks, and capture results of UxEvidenceCapture.psm1 (issue #1329).
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-evidence/UxEvidenceCapture.psm1') -Force -ErrorAction Stop
    . (Join-Path $PSScriptRoot 'UxEvidence.Fixtures.ps1')
}

AfterAll {
    Remove-Module -Name UxEvidenceCapture -Force -ErrorAction SilentlyContinue
}

Describe 'UxEvidenceCapture' {
    Context 'sha256' {
        It 'hashes <Name>' -ForEach @(
            @{ Name = 'empty input'; Text = ''; Expected = 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855' }
            @{ Name = 'abc'; Text = 'abc'; Expected = 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad' }
        ) {
            Get-UxEvidenceSha256 -Bytes (Get-FixtureByte $Text) | Should -BeExactly $Expected
        }
    }

    Context 'png dimension' {
        It 'returns the width and height of a complete PNG' {
            $size = Get-UxPngDimension -Bytes (Get-FixturePng -Width 70000 -Height 844)
            $size.Width | Should -Be 70000
            $size.Height | Should -Be 844
            $size.Code | Should -BeNullOrEmpty
        }

        It 'rejects <Name>' -ForEach @(
            @{ Name = 'an empty file'; Edit = { } }
            @{ Name = 'a file shorter than one header'; Edit = { param($Png) $Png[0..20] } }
            @{ Name = 'another signature'; Edit = { param($Png) $Png[0] = 0x88; $Png } }
            @{ Name = 'another first chunk'; Edit = { param($Png) $Png[12] = 0x4A; $Png } }
            @{ Name = 'a header without an IEND chunk'; Edit = { param($Png) $Png[0..32] + [byte[]]::new(40) } }
            @{ Name = 'an IEND chunk cut by one byte'; Edit = { param($Png) [byte[]]::new(0) + $Png[0..32] + [byte[]]::new(8) + $Png[33..43] } }
            @{ Name = 'an IEND chunk with another CRC'; Edit = { param($Png) $Png[44] = 0x83; $Png } }
            @{ Name = 'a byte after the IEND chunk'; Edit = { param($Png) $Png + [byte] 0 } }
        ) {
            (Get-UxPngDimension -Bytes ([byte[]]@(& $Edit (Get-FixturePng)))).Code | Should -BeExactly 'UX_CAPTURE_NOT_PNG'
        }
    }

    Context 'file reader' {
        It 'returns null for an absent path' {
            $null -eq (Read-UxEvidenceBytes -Path (Join-Path $script:RepoRoot 'tests/fixtures/ux-evidence-absent')) | Should -BeTrue
        }

        It 'returns an empty array for an empty file' {
            $bytes = Read-UxEvidenceBytes -Path (Join-Path $script:RepoRoot 'tests/fixtures/cleanup_worktrees/scan_roots/basic/no_git/.gitkeep')
            , $bytes | Should -BeOfType ([byte[]])
            $bytes.Length | Should -Be 0
        }

        It 'returns the bytes of a file' {
            $path = Join-Path $script:RepoRoot '.claude/lib/ux-workflow/profiles/web-react.json'
            [System.Text.Encoding]::UTF8.GetString((Read-UxEvidenceBytes -Path $path)) | Should -Match '"web-react"'
        }

        It 'reports whether a file exists, and not a directory' {
            Test-UxEvidenceFile -Path $PSCommandPath | Should -BeTrue
            Test-UxEvidenceFile -Path $PSScriptRoot | Should -BeFalse
        }
    }

    Context 'output directory' {
        It 'creates the directory and keeps an existing one' {
            Mock -ModuleName UxEvidenceCapture New-Item { }
            New-UxEvidenceOutputDirectory -Path "$script:FixtureRoot/out"
            Should -Invoke -ModuleName UxEvidenceCapture New-Item -Times 1 -Exactly -ParameterFilter { $Path -ceq "$script:FixtureRoot/out" -and $ItemType -eq 'Directory' -and $Force }
        }
    }

    Context 'successful run' {
        BeforeEach { Initialize-CaptureFixture }

        It 'returns one html-source per source and one png-capture per source and viewport' {
            # Arrange
            $script:File['a/second.html'] = Get-FixtureByte '<html lang="en">Second</html>'
            $viewport = @{ name = 'desktop'; width = 1440; height = 900 }, @{ name = 'narrow'; width = 390; height = 844 }

            # Act
            $run = Invoke-FixtureCapture @{ SourcePath = 'a/index.html', 'a/second.html'; Viewport = $viewport }

            # Assert
            $run.Failures | Should -BeNullOrEmpty
            @($run.Entries | ForEach-Object { "$($_.kind) $($_.path)" }) | Should -BeExactly @(
                'html-source a/index.html'
                'png-capture .dev/ux/demo/evidence/option-a/index.desktop.png'
                'png-capture .dev/ux/demo/evidence/option-a/index.narrow.png'
                'html-source a/second.html'
                'png-capture .dev/ux/demo/evidence/option-a/second.desktop.png'
                'png-capture .dev/ux/demo/evidence/option-a/second.narrow.png'
            )
            foreach ($entry in $run.Entries) { $entry.sha256 | Should -BeExactly (Get-UxEvidenceSha256 -Bytes $script:File[$entry.path]) }
        }

        It 'sets viewport only on png-capture entries' {
            $run = Invoke-FixtureCapture
            $run.Entries[0].PSObject.Properties.Name | Should -BeExactly @('path', 'sha256', 'kind')
            $run.Entries[1].PSObject.Properties.Name | Should -BeExactly @('path', 'sha256', 'kind', 'viewport')
            "$($run.Entries[1].viewport.name) $($run.Entries[1].viewport.width) $($run.Entries[1].viewport.height) $($run.Entries[1].viewport.scale)" | Should -BeExactly 'desktop 1440 900 1'
        }

        It 'accepts a valid PNG when Chrome exits with 1' {
            $script:ChromeExit = 1
            $run = Invoke-FixtureCapture
            $run.Entries.Count | Should -Be 2
            $run.Failures | Should -BeNullOrEmpty
        }

        It 'passes absolute paths of the recorded layout to Chrome' {
            $null = Invoke-FixtureCapture @{ SourcePath = 'a\index.html' }
            Get-FixtureChromeValue -Argument $script:ChromeCall[0] -Name 'screenshot' | Should -BeExactly "$script:FixtureRoot/.dev/ux/demo/evidence/option-a/index.desktop.png"
            $script:ChromeCall[0][-1] | Should -BeLike 'file:///*fixture-repo/a/index.html'
            $script:Event | Should -Contain "output-directory $script:FixtureRoot/.dev/ux/demo/evidence/option-a"
        }

        It 'records --no-sandbox as <Expected> for <Name>' -ForEach @(
            @{ Name = 'the parameter'; Override = @{ AllowNoSandbox = $true }; Expected = $true }
            @{ Name = 'UX_CHROME_NO_SANDBOX=1'; Override = @{ EnvironmentReader = { param($Name) if ($Name -ceq 'UX_CHROME_NO_SANDBOX') { '1' } } }; Expected = $true }
            @{ Name = 'UX_CHROME_NO_SANDBOX=0'; Override = @{ EnvironmentReader = { param($Name) if ($Name -ceq 'UX_CHROME_NO_SANDBOX') { '0' } } }; Expected = $false }
            @{ Name = 'the default'; Override = @{}; Expected = $false }
        ) {
            $run = Invoke-FixtureCapture $Override
            $run.NoSandboxUsed | Should -Be $Expected
            $script:ChromeCall[0] -ccontains '--no-sandbox' | Should -Be $Expected
        }

        It 'captures an SVG that is embedded as a data URI' {
            $script:File['a/index.html'] = Get-FixtureByte '<html><img src="data:image/svg+xml;base64,PHN2Zy8+"></html>'
            (Invoke-FixtureCapture).Entries.Count | Should -Be 2
        }

        It 'expects doubled dimensions at scale 2' {
            $viewport = @{ name = 'desktop'; width = 1440; height = 900; scale = 2 }
            $run = Invoke-FixtureCapture @{ Viewport = @($viewport) }
            $run.Failures | Should -BeNullOrEmpty
            (Get-UxPngDimension -Bytes $script:File[$run.Entries[1].path]).Width | Should -Be 2880
            $script:Output['.dev/ux/demo/evidence/option-b/index.desktop.png'] = Get-FixturePng
            (Invoke-FixtureCapture @{ Viewport = @($viewport); AlternativeId = 'option-b' }).Failures.code | Should -BeExactly 'UX_CAPTURE_SIZE_MISMATCH'
        }

        It 'starts nothing and creates no directory with -WhatIf' {
            $run = Invoke-FixtureCapture @{ WhatIf = $true }
            $script:Event | Should -BeNullOrEmpty
            $run.Entries | Should -BeNullOrEmpty
            $run.Failures | Should -BeNullOrEmpty
        }
    }

    Context 'failed output' {
        BeforeEach { Initialize-CaptureFixture }

        It 'records <Code> for <Name> although Chrome exits with 0' -ForEach @(
            @{ Code = 'UX_CAPTURE_NO_OUTPUT'; Name = 'no output'; Bytes = { $null } }
            @{ Code = 'UX_CAPTURE_NOT_PNG'; Name = 'a text output'; Bytes = { Get-FixtureByte 'The screenshot could not be taken.' } }
            @{ Code = 'UX_CAPTURE_NOT_PNG'; Name = 'an empty output'; Bytes = { , [byte[]]@() } }
            @{ Code = 'UX_CAPTURE_SIZE_MISMATCH'; Name = 'another width'; Bytes = { Get-FixturePng -Width 1441 } }
            @{ Code = 'UX_CAPTURE_SIZE_MISMATCH'; Name = 'another height'; Bytes = { Get-FixturePng -Height 899 } }
        ) {
            $script:Output['.dev/ux/demo/evidence/option-a/index.desktop.png'] = & $Bytes
            $run = Invoke-FixtureCapture
            $run.Entries | Should -BeNullOrEmpty
            $run.Failures.Count | Should -Be 1
            "$($run.Failures[0].code) $($run.Failures[0].source) $($run.Failures[0].viewport)" | Should -BeExactly "$Code a/index.html desktop"
            $run.Failures[0].message | Should -Not -BeNullOrEmpty
        }

        It 'keeps the entries of the other viewport when one fails' {
            $script:Output['.dev/ux/demo/evidence/option-a/index.desktop.png'] = $null
            $run = Invoke-FixtureCapture @{ Viewport = @{ name = 'desktop'; width = 1440; height = 900 }, @{ name = 'narrow'; width = 390; height = 844 } }
            @($run.Failures.viewport) | Should -BeExactly @('desktop')
            @($run.Entries.path) | Should -BeExactly @('a/index.html', '.dev/ux/demo/evidence/option-a/index.narrow.png')
        }

        It 'refuses an existing output, starts Chrome only for the other viewport, and changes nothing' {
            # Arrange: the existing file is a valid PNG of the expected size.
            $key = '.dev/ux/demo/evidence/option-a/index.desktop.png'
            $existing = Get-FixturePng
            $script:File[$key] = $existing

            # Act
            $run = Invoke-FixtureCapture @{ Viewport = @{ name = 'desktop'; width = 1440; height = 900 }, @{ name = 'narrow'; width = 390; height = 844 } }

            # Assert
            "$($run.Failures.code) $($run.Failures.viewport)" | Should -BeExactly 'UX_CAPTURE_NO_OUTPUT desktop'
            $run.Failures[0].message | Should -Match 'earlier run.*Remove it, or use a new alternative identifier'
            $script:ChromeCall.Count | Should -Be 1
            @($run.Entries.path) | Should -BeExactly @('a/index.html', '.dev/ux/demo/evidence/option-a/index.narrow.png')
            [object]::ReferenceEquals($script:File[$key], $existing) | Should -BeTrue
        }

        It 'returns no html-source entry when every capture of a source fails' {
            $script:File['a/second.html'] = Get-FixtureByte $script:FixtureHtml
            $script:Output['.dev/ux/demo/evidence/option-a/index.desktop.png'] = $null
            $run = Invoke-FixtureCapture @{ SourcePath = 'a/index.html', 'a/second.html' }
            @($run.Entries.path) | Should -BeExactly @('a/second.html', '.dev/ux/demo/evidence/option-a/second.desktop.png')
        }
    }

    Context 'refused source' {
        BeforeEach { Initialize-CaptureFixture }

        It 'records <Code> for <Name> and starts no Chrome' -ForEach @(
            @{ Name = 'an absent source'; Path = 'a/absent.html'; Code = 'UX_CAPTURE_SOURCE_MISSING' }
            @{ Name = 'an empty path'; Path = ''; Code = 'UX_CAPTURE_SOURCE_MISSING' }
            @{ Name = 'a rooted path'; Path = '/a/index.html'; Code = 'UX_CAPTURE_SOURCE_MISSING' }
            @{ Name = 'a drive-prefixed path'; Path = 'C:\a\index.html'; Code = 'UX_CAPTURE_SOURCE_MISSING' }
            @{ Name = 'a parent segment'; Path = 'a/../a/index.html'; Code = 'UX_CAPTURE_SOURCE_MISSING' }
            @{ Name = 'a backslash parent segment'; Path = '..\index.html'; Code = 'UX_CAPTURE_SOURCE_MISSING' }
            @{ Name = 'a Markdown source'; Path = 'a/brief.md'; Text = '<html>Prose</html>'; Code = 'UX_CAPTURE_SOURCE_MISSING' }
            @{ Name = 'prose in an html file'; Path = 'a/prose.html'; Text = 'The screen shows a list.'; Code = 'UX_CAPTURE_SOURCE_MISSING' }
            @{ Name = 'an http reference'; Path = 'a/remote.html'; Text = '<html><img src="http://fixture.invalid/a.png"></html>'; Code = 'UX_CAPTURE_REMOTE_REFERENCE' }
            @{ Name = 'an https reference'; Path = 'a/remote.html'; Text = '<html><img src="https://fixture.invalid/a.png"></html>'; Code = 'UX_CAPTURE_REMOTE_REFERENCE' }
            @{ Name = 'an upper-case reference'; Path = 'a/remote.html'; Text = '<html><img src="HTTPS://fixture.invalid/a.png"></html>'; Code = 'UX_CAPTURE_REMOTE_REFERENCE' }
        ) {
            if ($_.ContainsKey('Text')) { $script:File[$Path] = Get-FixtureByte $Text }
            $run = Invoke-FixtureCapture @{ SourcePath = @($Path) }
            @($run.Failures.code) | Should -BeExactly @($Code)
            $run.Failures[0].source | Should -BeExactly $Path.Replace('\', '/')
            $run.Entries | Should -BeNullOrEmpty
            $script:Event | Should -BeNullOrEmpty
        }
    }

    Context 'refused run' {
        BeforeEach { Initialize-CaptureFixture }
        AfterEach { $script:Event | Should -BeNullOrEmpty -Because 'a refused run starts and creates nothing' }

        It 'rejects <Parameter> <Value>' -ForEach @(
            foreach ($parameter in 'WorkflowSlug', 'AlternativeId') { foreach ($value in '', 'Option-A', '../demo', 'a/b', 'a b') { @{ Parameter = $parameter; Value = $value } } }
        ) {
            { Invoke-FixtureCapture @{ $Parameter = $Value } } | Should -Throw "$Parameter must be kebab-case*"
        }

        It 'rejects two sources with one output path: <Second>' -ForEach @(
            @{ Second = 'b/index.html' }
            @{ Second = 'c/INDEX.html' }
            @{ Second = 'b/index.htm' }
        ) {
            { Invoke-FixtureCapture @{ SourcePath = 'a/index.html', $Second } } | Should -Throw 'UX_CAPTURE_NO_OUTPUT: *'
        }

        It 'propagates UX_CHROME_NOT_FOUND' {
            Mock -ModuleName UxEvidenceCapture Resolve-UxChromePath { throw 'UX_CHROME_NOT_FOUND: fixture' }
            { Invoke-FixtureCapture } | Should -Throw 'UX_CHROME_NOT_FOUND: *'
        }
    }
}
