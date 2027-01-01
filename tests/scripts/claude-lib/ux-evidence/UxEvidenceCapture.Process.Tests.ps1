#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the Chrome time limit and the Chrome profile directory in UxEvidenceCapture.psm1 (issue #1329).
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-evidence/UxEvidenceCapture.psm1') -Force -ErrorAction Stop
    . (Join-Path $PSScriptRoot 'UxEvidence.Fixtures.ps1')
}

AfterAll {
    Remove-Module -Name UxEvidenceCapture -Force -ErrorAction SilentlyContinue
}

Describe 'UxEvidenceCapture process' {
    Context 'time limit' {
        BeforeAll {
            function Get-FakeRead {
                # Return a stand-in for a stream reader and its read task; both record their calls.
                param([string] $Name, [string] $Text, [bool] $Completes, [bool] $Faults, [object] $Log)
                $task = [pscustomobject]@{ Name = $Name; Result = $Text; Completes = $Completes; Faults = $Faults; Log = $Log }
                $task | Add-Member -MemberType ScriptMethod -Name Wait -Value {
                    param([int] $Milliseconds)
                    $this.Log.Add("$($this.Name)-wait $Milliseconds")
                    if ($this.Faults) { throw 'fixture read fault' }
                    return $this.Completes
                }
                $reader = [pscustomobject]@{ Task = $task }
                $reader | Add-Member -MemberType ScriptMethod -Name ReadToEndAsync -Value { $this.Task.Log.Add("$($this.Task.Name)-read"); $this.Task }
                return $reader
            }

            function Get-FakeProcess {
                # Return a stand-in for System.Diagnostics.Process that records its calls in order.
                param([bool] $Exits = $true, [bool] $KillThrows, [bool] $WaitThrows, [bool] $OutputCompletes = $true, [bool] $OutputFaults)
                $log = [System.Collections.Generic.List[string]]::new()
                $process = [pscustomobject]@{
                    ExitCode       = 3
                    Exits          = $Exits
                    KillThrows     = $KillThrows
                    WaitThrows     = $WaitThrows
                    Log            = $log
                    StandardOutput = Get-FakeRead -Name 'output' -Text 'fixture output' -Completes $OutputCompletes -Faults $OutputFaults -Log $log
                    StandardError  = Get-FakeRead -Name 'error' -Text 'fixture error' -Completes $true -Faults $false -Log $log
                }
                $process | Add-Member -MemberType ScriptMethod -Name WaitForExit -Value {
                    param([int] $Milliseconds)
                    $this.Log.Add("wait $Milliseconds")
                    if ($this.WaitThrows) { throw 'fixture wait failure' }
                    return $this.Exits
                }
                $process | Add-Member -MemberType ScriptMethod -Name Kill -Value {
                    param([bool] $EntireProcessTree)
                    $this.Log.Add("kill $EntireProcessTree")
                    if ($this.KillThrows) { throw 'fixture kill failure' }
                }
                $process | Add-Member -MemberType ScriptMethod -Name Dispose -Value { $this.Log.Add('dispose') }
                return $process
            }

            function Invoke-FixtureChrome {
                # Run the real function over $script:Process and keep the start information.
                param([hashtable] $Override = @{})
                return Invoke-UxChromeExe -ChromePath '/fixture/chrome' -ChromeArgs '--headless', '--screenshot=/out dir/a.png' -ProcessStarter { param($StartInfo) $script:StartInfo = $StartInfo; $script:Process } @Override
            }
        }

        BeforeEach { $script:Process = Get-FakeProcess }

        It 'returns the exit code and both streams of an exit in time' {
            $result = Invoke-FixtureChrome
            $result.ExitCode | Should -Be 3
            $result.Output | Should -BeExactly "fixture output`nfixture error"
            $result.TimedOut | Should -BeFalse
            $script:Process.Log | Should -BeExactly @('output-read', 'error-read', 'wait 60000', 'output-wait 5000', 'error-wait 5000', 'dispose')
        }

        It 'starts the path with unchanged arguments, no shell, and redirected streams' {
            $null = Invoke-FixtureChrome
            $script:StartInfo.FileName | Should -BeExactly '/fixture/chrome'
            @($script:StartInfo.ArgumentList) | Should -BeExactly @('--headless', '--screenshot=/out dir/a.png')
            $script:StartInfo.UseShellExecute | Should -BeFalse
            $script:StartInfo.RedirectStandardOutput | Should -BeTrue
            $script:StartInfo.RedirectStandardError | Should -BeTrue
        }

        It 'waits for the supplied limit' {
            $null = Invoke-FixtureChrome @{ TimeoutSeconds = 3600 }
            $script:Process.Log | Should -Contain 'wait 3600000'
        }

        It 'refuses a limit of <_> seconds' -ForEach 0, 3601 {
            { Invoke-FixtureChrome @{ TimeoutSeconds = $_ } } | Should -Throw '*TimeoutSeconds*'
            $script:Process.Log | Should -BeNullOrEmpty
        }

        It 'ends the process tree when the limit expires' {
            $script:Process = Get-FakeProcess -Exits $false
            $result = Invoke-FixtureChrome
            $result.TimedOut | Should -BeTrue
            $result.ExitCode | Should -Be -1
            $script:Process.Log | Should -BeExactly @('output-read', 'error-read', 'wait 60000', 'kill True', 'wait 5000', 'output-wait 5000', 'error-wait 5000', 'dispose')
        }

        It 'reports a failure to end the process in Output' {
            $script:Process = Get-FakeProcess -Exits $false -KillThrows $true
            $result = Invoke-FixtureChrome
            $result.TimedOut | Should -BeTrue
            $result.Output | Should -Match 'fixture kill failure'
            $script:Process.Log[-1] | Should -BeExactly 'dispose'
        }

        It 'returns without the text of a read that does not complete' {
            $script:Process = Get-FakeProcess -OutputCompletes $false
            (Invoke-FixtureChrome).Output | Should -BeExactly 'fixture error'
            $script:Process.Log[-1] | Should -BeExactly 'dispose'
        }

        It 'reports a read that fails in Output' {
            $script:Process = Get-FakeProcess -OutputFaults $true
            (Invoke-FixtureChrome).Output | Should -Match '(?s)fixture read fault.*fixture error'
            $script:Process.Log[-1] | Should -BeExactly 'dispose'
        }

        It 'disposes the process when the wait throws' {
            $script:Process = Get-FakeProcess -WaitThrows $true
            { Invoke-FixtureChrome } | Should -Throw '*fixture wait failure*'
            $script:Process.Log[-1] | Should -BeExactly 'dispose'
        }

        It 'has a default starter of one static Start call' {
            $parameter = (Get-Command Invoke-UxChromeExe).ScriptBlock.Ast.Body.ParamBlock.Parameters | Where-Object { $_.Name.VariablePath.UserPath -eq 'ProcessStarter' }
            $parameter.DefaultValue.Extent.Text | Should -BeExactly '{ param($StartInfo) [System.Diagnostics.Process]::Start($StartInfo) }'
        }
    }

    Context 'capture after the time limit' {
        BeforeEach {
            Initialize-CaptureFixture
            $script:ChromeTimedOut = $true
            $script:Both = @{ Viewport = @{ name = 'desktop'; width = 1440; height = 900 }, @{ name = 'narrow'; width = 390; height = 844 } }
        }

        It 'states the time limit for <Code> with <Name> and captures the next viewport' -ForEach @(
            @{ Code = 'UX_CAPTURE_NO_OUTPUT'; Name = 'no output'; Bytes = { $null } }
            @{ Code = 'UX_CAPTURE_NOT_PNG'; Name = 'a PNG cut off before its IEND chunk'; Bytes = { Get-FixturePng -Tail ([byte[]]::new(64)) } }
            @{ Code = 'UX_CAPTURE_SIZE_MISMATCH'; Name = 'another size'; Bytes = { Get-FixturePng -Width 800 } }
        ) {
            $script:Output['.dev/ux/demo/evidence/option-a/index.desktop.png'] = & $Bytes
            $run = Invoke-FixtureCapture $script:Both
            @($run.Failures.code) | Should -BeExactly @($Code)
            $run.Failures[0].message | Should -Match 'ended at the time limit'
            @($run.Entries.path) | Should -BeExactly @('a/index.html', '.dev/ux/demo/evidence/option-a/index.narrow.png')
        }

        It 'accepts a complete PNG' {
            $run = Invoke-FixtureCapture
            $run.Failures | Should -BeNullOrEmpty
            $run.Entries.Count | Should -Be 2
        }

        It 'does not state the time limit when Chrome exited in time' {
            $script:ChromeTimedOut = $false
            $script:Output['.dev/ux/demo/evidence/option-a/index.desktop.png'] = $null
            (Invoke-FixtureCapture).Failures[0].message | Should -Not -Match 'time limit'
        }
    }

    Context 'profile directory of a run' {
        BeforeEach { Initialize-CaptureFixture }

        It 'uses one provider value for every capture, created once before Chrome starts and removed once' {
            # Arrange
            $script:File['a/second.html'] = Get-FixtureByte $script:FixtureHtml
            $script:ProviderCall = 0
            $override = @{
                SourcePath               = 'a/index.html', 'a/second.html'
                Viewport                 = @{ name = 'desktop'; width = 1440; height = 900 }, @{ name = 'narrow'; width = 390; height = 844 }
                ProfileDirectoryProvider = { $script:ProviderCall++; $script:FixtureProfile }
            }

            # Act
            $run = Invoke-FixtureCapture $override

            # Assert
            $script:ProviderCall | Should -Be 1
            @($script:ChromeCall | ForEach-Object { Get-FixtureChromeValue -Argument $_ -Name 'user-data-dir' }) | Should -BeExactly (@($script:FixtureProfile) * 4)
            @($script:Event | Where-Object { $_ -notlike 'output-directory*' }) | Should -BeExactly (@("create $script:FixtureProfile") + @('chrome') * 4 + @("remove $script:FixtureProfile $script:FixtureProfile"))
            $run.Warnings | Should -BeNullOrEmpty
        }

        It 'gives each run another default directory below the temporary directory' {
            # Act
            1..2 | ForEach-Object { $null = Invoke-FixtureCapture @{ AlternativeId = "option-$_" } -Without 'ProfileDirectoryProvider' }

            # Assert
            $paths = @($script:ChromeCall | ForEach-Object { Get-FixtureChromeValue -Argument $_ -Name 'user-data-dir' })
            $paths[0] | Should -Not -BeExactly $paths[1]
            foreach ($path in $paths) { Split-Path -Path $path -Leaf | Should -MatchExactly '^ux-evidence-chrome-[0-9a-f]{32}$' }
            $parameter = (Get-Command Invoke-UxEvidenceCaptureRun).ScriptBlock.Ast.Body.ParamBlock.Parameters | Where-Object { $_.Name.VariablePath.UserPath -eq 'ProfileDirectoryProvider' }
            @($parameter.DefaultValue.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.InvokeMemberExpressionAst] -and $Node.Member.Value -eq 'GetTempPath' }, $true)).Count | Should -Be 1
        }

        It 'stops before Chrome starts and removes nothing when the directory exists' {
            Mock -ModuleName UxEvidenceCapture New-UxChromeProfileDirectory { throw 'fixture: the directory exists' }
            { Invoke-FixtureCapture } | Should -Throw '*the directory exists*'
            $script:Event | Should -BeNullOrEmpty
        }

        It 'refuses <Name>' -ForEach @(
            @{ Name = 'a blank path'; Path = { ' ' } }
            @{ Name = 'a null path'; Path = { $null } }
            @{ Name = 'a relative path'; Path = { 'temp/profile' } }
            @{ Name = 'the repository root'; Path = { $script:FixtureRoot } }
            @{ Name = 'a path below the repository root'; Path = { "$script:FixtureRoot/temp/profile" } }
            @{ Name = 'a path below the repository root in capital letters'; Path = { "$($script:FixtureRoot.ToUpperInvariant())/temp/profile" } }
            @{ Name = 'a path that leads back into the repository'; Path = { "$($script:DriveRoot)other/../fixture-repo/profile" } }
        ) {
            { Invoke-FixtureCapture @{ ProfileDirectoryProvider = $Path } } | Should -Throw '*-ProfileDirectoryProvider*'
            $script:Event | Should -BeNullOrEmpty
        }

        It 'accepts a path beside the repository root' {
            $path = "$script:FixtureRoot-other/ux-evidence-chrome-$('b' * 32)"
            (Invoke-FixtureCapture @{ ProfileDirectoryProvider = { $path }.GetNewClosure() }).Entries.Count | Should -Be 2
        }

        It 'removes the directory after a failed capture' {
            $script:Output['.dev/ux/demo/evidence/option-a/index.desktop.png'] = $null
            (Invoke-FixtureCapture).Failures.Count | Should -Be 1
            $script:Event[-1] | Should -BeExactly "remove $script:FixtureProfile $script:FixtureProfile"
        }

        It 'removes the directory when the process seam throws' {
            Mock -ModuleName UxEvidenceCapture Invoke-UxChromeExe { throw 'fixture start failure' }
            { Invoke-FixtureCapture } | Should -Throw '*fixture start failure*'
            $script:Event[-1] | Should -BeExactly "remove $script:FixtureProfile $script:FixtureProfile"
        }

        It 'creates and removes nothing when <Name>' -ForEach @(
            @{ Name = 'no source is usable'; Override = @{ SourcePath = @('a/absent.html') } }
            @{ Name = '-WhatIf is set'; Override = @{ WhatIf = $true } }
        ) {
            $null = Invoke-FixtureCapture $Override
            $script:Event | Should -BeNullOrEmpty
        }

        It 'reports a removal failure only as a warning' {
            Mock -ModuleName UxEvidenceCapture Remove-UxChromeProfileDirectory { throw 'fixture removal failure' }
            $script:Output['.dev/ux/demo/evidence/option-a/index.narrow.png'] = $null
            $run = Invoke-FixtureCapture @{ Viewport = @{ name = 'desktop'; width = 1440; height = 900 }, @{ name = 'narrow'; width = 390; height = 844 } }
            $run.Warnings.Count | Should -Be 1
            $run.Warnings[0] | Should -Match 'fixture removal failure'
            $run.Entries.Count | Should -Be 2
            $run.Failures.Count | Should -Be 1
        }
    }

    Context 'profile directory functions' {
        BeforeEach { Mock -ModuleName UxEvidenceCapture Remove-Item { } }

        It 'creates the directory without -Force' {
            Mock -ModuleName UxEvidenceCapture New-Item { }
            New-UxChromeProfileDirectory -Path $script:FixtureProfile
            Should -Invoke -ModuleName UxEvidenceCapture New-Item -Times 1 -Exactly -ParameterFilter { $Path -ceq $script:FixtureProfile -and $ItemType -eq 'Directory' -and -not $Force }
        }

        It 'fails for an existing directory' {
            { New-UxChromeProfileDirectory -Path $PSScriptRoot } | Should -Throw
        }

        It 'removes the created directory with its contents' {
            Remove-UxChromeProfileDirectory -Path $script:FixtureProfile -CreatedPath $script:FixtureProfile
            Should -Invoke -ModuleName UxEvidenceCapture Remove-Item -Times 1 -Exactly -ParameterFilter { $LiteralPath -ceq $script:FixtureProfile -and $Recurse -and $Force }
        }

        It 'refuses to remove <Name>' -ForEach @(
            @{ Name = 'a path that differs from the created path'; Path = { $script:FixtureProfile }; Created = { "$($script:DriveRoot)fixture-temp/ux-evidence-chrome-$('b' * 32)" } }
            @{ Name = 'a path with another last segment'; Path = { "$($script:DriveRoot)fixture-temp/profile" }; Created = { "$($script:DriveRoot)fixture-temp/profile" } }
            @{ Name = 'a path whose last segment has capital digits'; Path = { $script:FixtureProfile.Replace('aaaa', 'AAAA') }; Created = { $script:FixtureProfile.Replace('aaaa', 'AAAA') } }
        ) {
            { Remove-UxChromeProfileDirectory -Path (& $Path) -CreatedPath (& $Created) } | Should -Throw '*not removed*'
            Should -Invoke -ModuleName UxEvidenceCapture Remove-Item -Times 0 -Exactly
        }
    }
}
