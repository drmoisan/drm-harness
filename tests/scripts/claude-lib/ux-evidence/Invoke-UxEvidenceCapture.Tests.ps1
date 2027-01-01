#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the entry script Invoke-UxEvidenceCapture.ps1 (issue #1329).
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $script:Entry = Join-Path $script:RepoRoot '.claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1'
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-evidence/UxEvidenceCapture.psm1') -Force -ErrorAction Stop

    function Invoke-FixtureEntry {
        # Run the entry script in this process; return its exit code and its output as one JSON document.
        param([hashtable] $Override = @{})
        $arguments = @{ WorkflowSlug = 'demo'; AlternativeId = 'option-a'; SourcePath = @('a/index.html') }
        foreach ($name in $Override.Keys) { $arguments[$name] = $Override[$name] }
        $text = & $script:Entry @arguments
        return [pscustomobject]@{ ExitCode = $global:LASTEXITCODE; Json = ConvertFrom-Json -InputObject ($text -join "`n") -AsHashtable }
    }

    function Format-FixtureViewport {
        # Return each viewport of the recorded call as one comparable text.
        return @($script:Fixture.Call.Viewport | ForEach-Object { "$($_.name) $($_.width)x$($_.height) scale=$(if ($_.ContainsKey('scale')) { $_.scale.ToString([cultureinfo]::InvariantCulture) } else { 'omitted' })" })
    }
}

AfterAll {
    Remove-Module -Name UxEvidenceCapture -Force -ErrorAction SilentlyContinue
}

Describe 'Invoke-UxEvidenceCapture' {
    BeforeEach {
        # The mock runs inside the entry script, where $script: names that script's scope. It therefore
        # reaches the shared record through a plain variable.
        $fixture = @{
            Call = $null
            Run  = [pscustomobject]@{ Entries = @([pscustomobject]@{ path = 'a/index.html'; sha256 = 'a' * 64; kind = 'html-source' }); Failures = @(); NoSandboxUsed = $false; Warnings = @() }
        }
        $script:Fixture = $fixture
        Mock Invoke-UxEvidenceCaptureRun { $fixture.Call = $PesterBoundParameters; $fixture.Run }
    }

    AfterEach { $global:LASTEXITCODE = 0 }

    Context 'arguments' {
        It 'requires <_>' -ForEach 'WorkflowSlug', 'AlternativeId', 'SourcePath' {
            (Get-Command $script:Entry).Parameters[$_].Attributes.Mandatory | Should -Contain $true
        }

        It 'refuses an empty source list' {
            { Invoke-FixtureEntry @{ SourcePath = @() } } | Should -Throw '*SourcePath*'
        }

        It 'passes the names, the browser path, and the sandbox choice on' {
            $null = Invoke-FixtureEntry @{ ChromePath = '/fixture/chrome'; AllowNoSandbox = $true }
            "$($script:Fixture.Call.WorkflowSlug) $($script:Fixture.Call.AlternativeId) $($script:Fixture.Call.ChromePath) $($script:Fixture.Call.AllowNoSandbox)" | Should -BeExactly 'demo option-a /fixture/chrome True'
        }

        It 'reads two viewports from <Name>' -ForEach @(
            @{ Name = 'one argument'; Value = @('desktop:1440x900;narrow:390x844@1.5') }
            @{ Name = 'two arguments'; Value = @('desktop:1440x900', 'narrow:390x844@1.5') }
        ) {
            $null = Invoke-FixtureEntry @{ Viewport = $Value }
            Format-FixtureViewport | Should -BeExactly @('desktop 1440x900 scale=omitted', 'narrow 390x844 scale=1.5')
        }

        It 'reads two sources from one argument and keeps an empty one' {
            $null = Invoke-FixtureEntry @{ SourcePath = @('a/index.html;b/other.html', '') }
            $script:Fixture.Call.SourcePath | Should -BeExactly @('a/index.html', 'b/other.html', '')
        }

        It 'does not pass an omitted viewport list on' {
            $null = Invoke-FixtureEntry
            $script:Fixture.Call.ContainsKey('Viewport') | Should -BeFalse
        }

        It 'refuses the viewport value "<_>" without a run' -ForEach '', 'desktop', 'desktop:1440', 'desktop:1440x900@', 'desktop:1440.5x900', 'desktop:1440x900@1,5', 'desktop:1440x900@1.5.5', 'desktop:99999999999x900', 'desktop:1440x900;' {
            $result = Invoke-FixtureEntry @{ Viewport = @($_) }
            $result.ExitCode | Should -Not -Be 0
            @($result.Json.failures.code) | Should -BeExactly @('UX_CAPTURE_INVALID_VIEWPORT')
            $result.Json.failures[0].message | Should -Match ([regex]::Escape("found '$($_.Split(';')[-1])'"))
            $result.Json.entries.Count | Should -Be 0
            Should -Invoke Invoke-UxEvidenceCaptureRun -Times 0 -Exactly
        }
    }

    Context 'output' {
        It 'writes the four fields and exits with 0' {
            $result = Invoke-FixtureEntry
            $result.ExitCode | Should -Be 0
            @($result.Json.Keys) | Should -BeExactly @('entries', 'failures', 'no_sandbox_used', 'warnings')
            $result.Json.entries[0].path | Should -BeExactly 'a/index.html'
            $result.Json.failures.Count | Should -Be 0
        }

        It 'writes no_sandbox_used as <_>' -ForEach $true, $false {
            $script:Fixture.Run.NoSandboxUsed = $_
            (Invoke-FixtureEntry).Json.no_sandbox_used | Should -Be $_
        }

        It 'exits with an error code for a failure record and keeps the entries' {
            $script:Fixture.Run.Failures = @([pscustomobject]@{ code = 'UX_CAPTURE_NOT_PNG'; source = 'a/index.html'; viewport = 'narrow'; message = 'fixture' })
            $result = Invoke-FixtureEntry
            $result.ExitCode | Should -Not -Be 0
            $result.Json.failures[0].viewport | Should -BeExactly 'narrow'
            $result.Json.entries.Count | Should -Be 1
        }

        It 'keeps exit 0 for a warning' {
            $script:Fixture.Run.Warnings = @('fixture warning')
            $result = Invoke-FixtureEntry
            $result.ExitCode | Should -Be 0
            $result.Json.warnings | Should -BeExactly @('fixture warning')
        }
    }

    Context 'run-level refusal' {
        It 'writes <_> as one failure record' -ForEach 'UX_CHROME_NOT_FOUND', 'UX_CAPTURE_INVALID_VIEWPORT', 'UX_CAPTURE_NO_OUTPUT' {
            $code = $_
            Mock Invoke-UxEvidenceCaptureRun { throw "${code}: fixture" }.GetNewClosure()
            $result = Invoke-FixtureEntry @{ AllowNoSandbox = $true }
            $result.ExitCode | Should -Not -Be 0
            $result.Json.entries.Count | Should -Be 0
            $result.Json.failures.Count | Should -Be 1
            "$($result.Json.failures[0].code) $($result.Json.failures[0].message)" | Should -BeExactly "$code ${code}: fixture"
            $result.Json.no_sandbox_used | Should -BeFalse
            $result.Json.warnings.Count | Should -Be 0
        }

        It 'does not catch an error without a code' {
            Mock Invoke-UxEvidenceCaptureRun { throw 'WorkflowSlug must be kebab-case' }
            { Invoke-FixtureEntry } | Should -Throw 'WorkflowSlug must be kebab-case'
        }
    }
}

Describe 'Invoke-UxEvidenceCapture without a browser' {
    AfterEach { $global:LASTEXITCODE = 0 }

    It 'reports UX_CHROME_NOT_FOUND from the real run' {
        # Arrange
        Mock -ModuleName UxEvidenceCapture Resolve-UxChromePath { throw 'UX_CHROME_NOT_FOUND: fixture' }
        Mock -ModuleName UxEvidenceCapture Invoke-UxChromeExe { }

        # Act
        $result = Invoke-FixtureEntry @{ Viewport = @('desktop:1440x900') }

        # Assert
        $result.ExitCode | Should -Not -Be 0
        $result.Json.entries.Count | Should -Be 0
        @($result.Json.failures.code) | Should -BeExactly @('UX_CHROME_NOT_FOUND')
        Should -Invoke -ModuleName UxEvidenceCapture Invoke-UxChromeExe -Times 0 -Exactly
    }
}
