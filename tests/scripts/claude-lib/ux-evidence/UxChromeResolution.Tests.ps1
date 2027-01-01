#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of UxChromeResolution.psm1 (issue #1329). Every host input is injected.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-evidence/UxChromeResolution.psm1') -Force -ErrorAction Stop
}

AfterAll {
    Remove-Module -Name UxChromeResolution -Force -ErrorAction SilentlyContinue
}

Describe 'UxChromeResolution' {
    Context 'path resolution' {
        BeforeAll {
            function Resolve-FixtureChrome {
                # Resolve Chrome on a host described by its platform, variables, PATH commands, and files.
                param([string] $Platform = 'Linux', [hashtable] $Environment = @{}, [hashtable] $OnPath = @{}, [string[]] $File = @(), [string] $ChromePath)
                $variable, $command, $present = $Environment, $OnPath, $File
                $arguments = @{
                    Platform          = $Platform
                    EnvironmentReader = { param($Name) $variable[$Name] }.GetNewClosure()
                    PathLookup        = { param($Name) $command[$Name] }.GetNewClosure()
                    FileExists        = { param($Path) $present -ccontains $Path }.GetNewClosure()
                }
                return Resolve-UxChromePath -ChromePath $ChromePath @arguments
            }
            $script:WindowsEnvironment = @{ 'ProgramFiles' = 'C:\Program Files'; 'ProgramFiles(x86)' = 'C:\Program Files (x86)'; 'LOCALAPPDATA' = 'C:\Users\fixture\AppData\Local' }
        }

        It 'uses the <Tier> tier on <Platform>' -ForEach @(
            foreach ($platform in 'Windows', 'MacOS', 'Linux') {
                @{ Platform = $platform; Tier = 'explicit'; Argument = @{ ChromePath = '/x/explicit'; Environment = @{ UX_CHROME_PATH = '/x/first'; CHROME_PATH = '/x/second' }; OnPath = @{ 'google-chrome' = '/x/path' }; File = '/x/explicit', '/x/first', '/x/second' }; Expected = '/x/explicit' }
                @{ Platform = $platform; Tier = 'UX_CHROME_PATH'; Argument = @{ Environment = @{ UX_CHROME_PATH = '/x/first'; CHROME_PATH = '/x/second' }; OnPath = @{ 'google-chrome' = '/x/path' }; File = '/x/first', '/x/second' }; Expected = '/x/first' }
                @{ Platform = $platform; Tier = 'CHROME_PATH'; Argument = @{ Environment = @{ CHROME_PATH = '/x/second' }; OnPath = @{ 'google-chrome' = '/x/path' }; File = @('/x/second') }; Expected = '/x/second' }
                @{ Platform = $platform; Tier = 'PATH'; Argument = @{ OnPath = @{ 'google-chrome' = '/x/path' }; File = '/usr/bin/google-chrome', '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome' }; Expected = '/x/path' }
            }
        ) {
            (Resolve-FixtureChrome -Platform $Platform @Argument).Path | Should -BeExactly $Expected
        }

        It 'finds the PATH name <_>' -ForEach 'google-chrome', 'google-chrome-stable', 'chromium', 'chromium-browser', 'chrome' {
            (Resolve-FixtureChrome -OnPath @{ $_ = "/x/$_" }).Path | Should -BeExactly "/x/$_"
        }

        It 'looks up the PATH names in order, with <Extra> on <Platform>' -ForEach @(
            @{ Platform = 'Windows'; Extra = 'chrome.exe'; Expected = 'google-chrome google-chrome-stable chromium chromium-browser chrome chrome.exe' }
            @{ Platform = 'MacOS'; Extra = 'no further name'; Expected = 'google-chrome google-chrome-stable chromium chromium-browser chrome' }
            @{ Platform = 'Linux'; Extra = 'no other name'; Expected = 'google-chrome google-chrome-stable chromium chromium-browser chrome' }
        ) {
            $looked = [System.Collections.Generic.List[string]]::new()
            $lookup = { param($Name) $looked.Add($Name) }.GetNewClosure()
            { Resolve-UxChromePath -Platform $Platform -EnvironmentReader { $null } -FileExists { $false } -PathLookup $lookup } | Should -Throw
            $looked -join ' ' | Should -BeExactly $Expected
        }

        It 'finds the default location <Location>' -ForEach @(
            @{ Platform = 'MacOS'; Location = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome' }
            @{ Platform = 'MacOS'; Location = '/Applications/Chromium.app/Contents/MacOS/Chromium' }
            @{ Platform = 'Linux'; Location = '/usr/bin/google-chrome' }
            @{ Platform = 'Linux'; Location = '/usr/bin/chromium' }
            @{ Platform = 'Windows'; Location = 'C:\Program Files\Google\Chrome\Application\chrome.exe' }
            @{ Platform = 'Windows'; Location = 'C:\Program Files (x86)\Google\Chrome\Application\chrome.exe' }
            @{ Platform = 'Windows'; Location = 'C:\Users\fixture\AppData\Local\Google\Chrome\Application\chrome.exe' }
        ) {
            $environment = if ($Platform -eq 'Windows') { $script:WindowsEnvironment } else { @{} }
            $result = Resolve-FixtureChrome -Platform $Platform -Environment $environment -File $Location
            $result.Path | Should -BeExactly $Location
            $result.Platform | Should -BeExactly $Platform
        }

        It 'returns the locations tried in order, ending with the one found' {
            $result = Resolve-FixtureChrome -ChromePath '/x/absent' -Environment @{ CHROME_PATH = '/x/also-absent' } -OnPath @{ 'google-chrome-stable' = '/x/stable' }
            $result.Path | Should -BeExactly '/x/stable'
            $result.Tried | Should -BeExactly @('/x/absent', '/x/also-absent', 'PATH: google-chrome', 'PATH: google-chrome-stable')
        }

        It 'reads the host by default' {
            # This file exists on every host, so the result does not depend on an installed browser.
            (Resolve-UxChromePath -ChromePath $PSCommandPath).Path | Should -BeExactly $PSCommandPath
        }

        It 'names every location tried when nothing is found' {
            $message = { Resolve-FixtureChrome -Platform Windows -ChromePath '/x/explicit' -Environment ($script:WindowsEnvironment + @{ UX_CHROME_PATH = '/x/first'; CHROME_PATH = '/x/second' }) } | Should -Throw -PassThru
            $text = $message.Exception.Message
            $text | Should -BeLike 'UX_CHROME_NOT_FOUND: *'
            $expected = @('/x/explicit', '/x/first', '/x/second') + @('google-chrome', 'google-chrome-stable', 'chromium', 'chromium-browser', 'chrome', 'chrome.exe' | ForEach-Object { "PATH: $_" }) +
            @($script:WindowsEnvironment.Values | ForEach-Object { "$_\Google\Chrome\Application\chrome.exe" })
            ($text -split 'Locations tried: ')[1] -split '; ' | Sort-Object | Should -BeExactly ($expected | Sort-Object)
        }
    }

    Context 'argument list' {
        BeforeAll {
            function Get-FixtureArgument {
                # Build the argument list of a 390x844 capture; -Override replaces arguments.
                param([hashtable] $Override = @{})
                $arguments = @{ SourcePath = '/repo/a.html'; OutputPath = '/repo/out dir/a.png'; Viewport = [pscustomobject]@{ name = 'narrow'; width = 390; height = 844; scale = 1 }; Platform = 'Linux'; UserDataDir = '/temp/profile' }
                foreach ($name in $Override.Keys) { $arguments[$name] = $Override[$name] }
                return Get-UxChromeArgumentList @arguments
            }
        }

        It 'returns the documented arguments in order' {
            Get-FixtureArgument | Should -BeExactly @(
                '--headless', '--hide-scrollbars', '--force-device-scale-factor=1', '--window-size=390,844'
                '--default-background-color=ffffffff', '--virtual-time-budget=2000', '--user-data-dir=/temp/profile'
                '--no-first-run', '--screenshot=/repo/out dir/a.png', 'file:///repo/a.html'
            )
        }

        It 'adds --disable-gpu after --headless on Windows' {
            (Get-FixtureArgument @{ Platform = 'Windows' })[0..2] | Should -BeExactly @('--headless', '--disable-gpu', '--hide-scrollbars')
        }

        It 'omits --disable-gpu on <_>' -ForEach 'MacOS', 'Linux' {
            Get-FixtureArgument @{ Platform = $_ } | Should -Not -Contain '--disable-gpu'
        }

        It 'adds --no-sandbox only on opt-in' {
            Get-FixtureArgument | Should -Not -Contain '--no-sandbox'
            Get-FixtureArgument @{ AllowNoSandbox = $false } | Should -Not -Contain '--no-sandbox'
            $list = Get-FixtureArgument @{ AllowNoSandbox = $true }
            $list[-2] | Should -BeExactly '--no-sandbox'
            $list.Count | Should -Be 11
        }

        It 'uses the supplied time budget' {
            Get-FixtureArgument @{ VirtualTimeBudgetMs = 500 } | Should -Contain '--virtual-time-budget=500'
        }

        It 'writes the scale factor with a decimal point and keeps the window size unscaled' {
            $list = Get-FixtureArgument @{ Viewport = [pscustomobject]@{ width = 1440; height = 900; scale = 1.5 } }
            $list | Should -Contain '--force-device-scale-factor=1.5'
            $list | Should -Contain '--window-size=1440,900'
        }

        It 'converts <Path> to a file URL' -ForEach @(
            @{ Path = '/repo/my page.html'; Expected = 'file:///repo/my%20page.html' }
            @{ Path = '/repo/a#1.html'; Expected = 'file:///repo/a%231.html' }
            @{ Path = 'C:\repo\a b.html'; Expected = 'file:///C:/repo/a%20b.html' }
            @{ Path = 'C:/repo/a.html'; Expected = 'file:///C:/repo/a.html' }
            @{ Path = '/repo/a.html'; Expected = 'file:///repo/a.html' }
        ) {
            (Get-FixtureArgument @{ SourcePath = $Path })[-1] | Should -BeExactly $Expected
        }
    }
}
