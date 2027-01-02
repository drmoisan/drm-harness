#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of viewport resolution in UxEvidenceCapture.psm1 (issue #1329).
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-evidence/UxEvidenceCapture.psm1') -Force -ErrorAction Stop
    . (Join-Path $PSScriptRoot 'UxEvidence.Fixtures.ps1')
}

AfterAll {
    Remove-Module -Name UxEvidenceCapture -Force -ErrorAction SilentlyContinue
}

Describe 'UxEvidenceCapture viewports' {
    BeforeAll {
        function Format-FixtureViewport {
            # Return each viewport as one comparable text.
            param([object[]] $Viewport)
            return @($Viewport | ForEach-Object { "$($_.name) $($_.width)x$($_.height)@$($_.scale)" })
        }

        function Initialize-FixtureProfile {
            # Select a fixture profile with the given fields in the in-memory files.
            param([hashtable] $Field = @{}, [string] $Folder = '.claude/lib/ux-workflow')
            $content = @{ schema_version = 1; profile_id = 'fixture-profile'; description = 'Fixture profile.'; production_paths = @('src/**'); preview_paths = @('previews/**'); boundary_checks = @('http'); capture_window_sizes = @(@{ name = 'laptop'; width = 1280; height = 720 }) }
            foreach ($name in $Field.Keys) { $content[$name] = $Field[$name] }
            $script:File['.dev/ux/application-profile.json'] = Get-FixtureByte '{"schema_version": 1, "profile_id": "fixture-profile"}'
            $script:File["$Folder/profiles/fixture-profile.json"] = Get-FixtureByte (ConvertTo-Json -InputObject $content -Depth 5)
        }

        function Get-CapturedViewport {
            # Run the capture without an explicit viewport list and return the captured viewports.
            $run = Invoke-FixtureCapture -Without 'Viewport'
            return Format-FixtureViewport ($run.Entries | Where-Object kind -EQ 'png-capture').viewport
        }
    }

    BeforeEach { Initialize-CaptureFixture }

    Context 'order' {
        It 'uses the explicit list and does not read the profile' {
            Mock -ModuleName UxEvidenceCapture Get-UxApplicationProfile { throw 'The profile must not be read.' }
            $run = Invoke-FixtureCapture @{ Viewport = @(@{ name = 'wide'; width = 1920; height = 1080 }) }
            Format-FixtureViewport $run.Entries[1].viewport | Should -BeExactly 'wide 1920x1080@1'
            Should -Invoke -ModuleName UxEvidenceCapture Get-UxApplicationProfile -Times 0 -Exactly
        }

        It 'uses evidence_viewports before capture_window_sizes' {
            Initialize-FixtureProfile @{ evidence_viewports = @(@{ name = 'phone'; width = 360; height = 640 }) }
            Get-CapturedViewport | Should -BeExactly 'phone 360x640@1'
        }

        It 'uses the capture_window_sizes of the selected profile' {
            Initialize-FixtureProfile @{ capture_window_sizes = @(@{ name = 'laptop'; width = 1280; height = 720; scale = 3 }, @{ name = 'tablet'; width = 768; height = 1024 }) }
            Get-CapturedViewport | Should -BeExactly @('laptop 1280x720@1', 'tablet 768x1024@1')
        }

        It 'uses the built-in defaults when no profile is selected' {
            Get-CapturedViewport | Should -BeExactly @('desktop 1440x900@1', 'narrow 390x844@1')
        }

        It 'gives the documented defaults for the shipped profile <_>' -ForEach 'web-react', 'electron-react-sidecar' {
            $path = ".claude/lib/ux-workflow/profiles/$_.json"
            $script:File['.dev/ux/application-profile.json'] = Get-FixtureByte "{`"schema_version`": 1, `"profile_id`": `"$_`"}"
            $script:File[$path] = [System.IO.File]::ReadAllBytes((Join-Path $script:RepoRoot $path))
            Get-CapturedViewport | Should -BeExactly @('desktop 1440x900@1', 'narrow 390x844@1')
        }
    }

    Context 'profile folder (issue #1330)' {
        It 'uses the Codex profile folder when only the Codex library exists' {
            $script:File['.codex/lib/ux-workflow/UxWorkflow.psm1'] = Get-FixtureByte 'fixture module'
            Initialize-FixtureProfile -Folder '.codex/lib/ux-workflow' -Field @{ evidence_viewports = @(@{ name = 'codex'; width = 800; height = 600 }) }
            Get-CapturedViewport | Should -BeExactly 'codex 800x600@1'
        }

        It 'uses the Claude profile folder when both libraries exist' {
            $script:File['.claude/lib/ux-workflow/UxWorkflow.psm1'] = Get-FixtureByte 'fixture module'
            $script:File['.codex/lib/ux-workflow/UxWorkflow.psm1'] = Get-FixtureByte 'fixture module'
            Initialize-FixtureProfile -Folder '.codex/lib/ux-workflow' -Field @{ evidence_viewports = @(@{ name = 'codex'; width = 800; height = 600 }) }
            Initialize-FixtureProfile -Field @{ evidence_viewports = @(@{ name = 'claude'; width = 700; height = 500 }) }
            Get-CapturedViewport | Should -BeExactly 'claude 700x500@1'
        }

        It 'names the Codex profile file of a malformed profile in a Codex-only installation' {
            $script:File['.codex/lib/ux-workflow/UxWorkflow.psm1'] = Get-FixtureByte 'fixture module'
            $script:File['.dev/ux/application-profile.json'] = Get-FixtureByte '{"schema_version": 1, "profile_id": "fixture-broken"}'
            $script:File['.codex/lib/ux-workflow/profiles/fixture-broken.json'] = Get-FixtureByte '{}'
            $failure = { Invoke-FixtureCapture -Without 'Viewport' } | Should -Throw -PassThru
            $failure.Exception.Message | Should -BeLike 'UX_CAPTURE_INVALID_VIEWPORT: *PROFILE_MALFORMED*Correct .codex/lib/ux-workflow/profiles/fixture-broken.json*'
            $script:Event | Should -BeNullOrEmpty
        }
    }

    Context 'refused profile' {
        It 'reports <Code> with its next action and starts no Chrome' -ForEach @(
            @{ Code = 'SELECTION_MALFORMED'; File = @{ '.dev/ux/application-profile.json' = '{' }; Action = 'Correct .dev/ux/application-profile.json' }
            @{ Code = 'PROFILE_UNKNOWN'; File = @{ '.dev/ux/application-profile.json' = '{"schema_version": 1, "profile_id": "fixture-unknown"}' }; Action = 'Select a shipped profile' }
            @{ Code = 'PROFILE_MALFORMED'; File = @{ '.dev/ux/application-profile.json' = '{"schema_version": 1, "profile_id": "fixture-broken"}'; '.claude/lib/ux-workflow/profiles/fixture-broken.json' = '{}' }; Action = 'Correct .claude/lib/ux-workflow/profiles/fixture-broken.json' }
        ) {
            foreach ($path in $File.Keys) { $script:File[$path] = Get-FixtureByte $File[$path] }
            $failure = { Invoke-FixtureCapture -Without 'Viewport' } | Should -Throw -PassThru
            $failure.Exception.Message | Should -BeLike "UX_CAPTURE_INVALID_VIEWPORT: *$Code*$Action*"
            $script:Event | Should -BeNullOrEmpty
        }
    }

    Context 'scale' {
        It 'uses an explicit scale, and 1 when it is omitted' {
            Format-FixtureViewport (Resolve-UxEvidenceViewport -Viewport @{ name = 'a'; width = 10; height = 20; scale = 1.5 }, ([pscustomobject]@{ name = 'b'; width = 10; height = 20 })) | Should -BeExactly @('a 10x20@1.5', 'b 10x20@1')
        }

        It 'computes the scaled size in decimal arithmetic' {
            $run = Invoke-FixtureCapture @{ Viewport = @(@{ name = 'desktop'; width = 1440; height = 900; scale = 1.1 }) }
            $run.Failures | Should -BeNullOrEmpty
            $size = Get-UxPngDimension -Bytes $script:File[$run.Entries[1].path]
            "$($size.Width)x$($size.Height)" | Should -BeExactly '1584x990'
        }
    }

    Context 'refused viewport' {
        It 'rejects <Name> and starts no Chrome' -ForEach @(
            @{ Name = 'an empty name'; Viewport = @(@{ name = ''; width = 1; height = 1 }) }
            @{ Name = 'a missing name'; Viewport = @(@{ width = 1; height = 1 }) }
            @{ Name = 'an upper-case name'; Viewport = @(@{ name = 'Desktop'; width = 1; height = 1 }) }
            @{ Name = 'a name with a slash'; Viewport = @(@{ name = 'a/b'; width = 1; height = 1 }) }
            @{ Name = 'a parent-segment name'; Viewport = @(@{ name = '..'; width = 1; height = 1 }) }
            @{ Name = 'a repeated name'; Viewport = @(@{ name = 'a'; width = 1; height = 1 }, @{ name = 'a'; width = 2; height = 2 }) }
            @{ Name = 'an empty list'; Viewport = @() }
            @{ Name = 'a null entry'; Viewport = @($null) }
            @{ Name = 'a zero width'; Viewport = @(@{ name = 'a'; width = 0; height = 1 }) }
            @{ Name = 'a negative width'; Viewport = @(@{ name = 'a'; width = -1; height = 1 }) }
            @{ Name = 'a fractional width'; Viewport = @(@{ name = 'a'; width = 1.5; height = 1 }) }
            @{ Name = 'a text width'; Viewport = @(@{ name = 'a'; width = '1'; height = 1 }) }
            @{ Name = 'a missing height'; Viewport = @(@{ name = 'a'; width = 1 }) }
            @{ Name = 'a zero height'; Viewport = @(@{ name = 'a'; width = 1; height = 0 }) }
            @{ Name = 'a negative height'; Viewport = @(@{ name = 'a'; width = 1; height = -1 }) }
            @{ Name = 'a fractional height'; Viewport = @(@{ name = 'a'; width = 1; height = 1.5 }) }
            @{ Name = 'a zero scale'; Viewport = @(@{ name = 'a'; width = 1; height = 1; scale = 0 }) }
            @{ Name = 'a negative scale'; Viewport = @(@{ name = 'a'; width = 1; height = 1; scale = -1 }) }
            @{ Name = 'a null scale'; Viewport = @(@{ name = 'a'; width = 1; height = 1; scale = $null }) }
            @{ Name = 'a text scale'; Viewport = @(@{ name = 'a'; width = 1; height = 1; scale = '2' }) }
            @{ Name = 'a scale that is not a number'; Viewport = @(@{ name = 'a'; width = 1; height = 1; scale = [double]::NaN }) }
            @{ Name = 'an infinite scale'; Viewport = @(@{ name = 'a'; width = 1; height = 1; scale = [double]::PositiveInfinity }) }
            @{ Name = 'a scaled size that is not whole'; Viewport = @(@{ name = 'a'; width = 391; height = 844; scale = 1.5 }) }
        ) {
            { Invoke-FixtureCapture @{ Viewport = $Viewport } } | Should -Throw 'UX_CAPTURE_INVALID_VIEWPORT: *'
            $script:Event | Should -BeNullOrEmpty
        }

        It 'rejects a capture_window_sizes name that is not kebab-case' {
            Initialize-FixtureProfile @{ capture_window_sizes = @(@{ name = 'Wide Desktop'; width = 1; height = 1 }) }
            { Invoke-FixtureCapture -Without 'Viewport' } | Should -Throw 'UX_CAPTURE_INVALID_VIEWPORT: *kebab-case*'
            $script:Event | Should -BeNullOrEmpty
        }
    }
}
