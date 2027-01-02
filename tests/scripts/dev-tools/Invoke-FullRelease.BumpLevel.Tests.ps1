Set-StrictMode -Version Latest

# Bump level of the release PR script (issue #1387). Every git, gh, and npm seam is mocked, and the
# script file itself is called only with the token 'no', so no test can start a release action.
Describe 'Invoke-FullRelease.ps1 - BumpLevel' {
    BeforeAll {
        $script:scriptPath = (Resolve-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath '../../../scripts/dev-tools/Invoke-FullRelease.ps1')).Path
        . $script:scriptPath -ConfirmToken 'no'

        $script:extensionDir = Join-Path -Path '/repo' -ChildPath 'extensions/drm-harness'
        $script:mcpServerDir = Join-Path -Path '/repo' -ChildPath 'packages/mcp-server'
    }

    BeforeEach {
        $script:npmCalls = [System.Collections.Generic.List[object]]::new()
        $script:gitCalls = [System.Collections.Generic.List[object]]::new()
        $script:ghCalls = [System.Collections.Generic.List[object]]::new()

        Mock -CommandName Write-StderrLine -MockWith { param([string]$Message) $null = $Message }
        Mock -CommandName Invoke-NpmExe -MockWith {
            param([string[]]$NpmArgs)
            $script:npmCalls.Add($NpmArgs)
            return 0
        }
        Mock -CommandName Invoke-GitExe -MockWith {
            param([string[]]$GitArgs)
            $script:gitCalls.Add($GitArgs)
            return @{ Output = @(); ExitCode = 0 }
        }
        Mock -CommandName Invoke-GhExe -MockWith {
            param([string[]]$GhArgs)
            $script:ghCalls.Add($GhArgs)
            return 0
        }
    }

    Context 'level passed to npm version' {
        BeforeEach {
            Mock -CommandName Test-Path -MockWith { param($LiteralPath) $null = $LiteralPath; return $true }
            Mock -CommandName Get-NpmVersion -MockWith { param([string]$ManifestPath) $null = $ManifestPath; return '9.9.9' }
            Mock -CommandName Set-CodexMcpVersionPin -MockWith {
                param([string[]]$ConfigPaths, [string]$Version)
                $null = $ConfigPaths
                $null = $Version
            }
        }

        It 'passes the <Level> level to npm version for both packages' -ForEach @(
            @{ Level = 'minor' }
            @{ Level = 'major' }
        ) {
            $result = Invoke-FullReleaseGuarded -ConfirmToken 'yes' -RepoRoot '/repo' -BumpLevel $Level

            $result | Should -Be 0
            $script:npmCalls.Count | Should -Be 2
            $script:npmCalls[0] | Should -BeExactly @('--prefix', $script:extensionDir, 'version', $Level, '--no-git-tag-version')
            $script:npmCalls[1] | Should -BeExactly @('--prefix', $script:mcpServerDir, 'version', $Level, '--no-git-tag-version')
        }

        It 'passes patch to npm version for both packages when BumpLevel is omitted' {
            $result = Invoke-FullReleaseGuarded -ConfirmToken 'yes' -RepoRoot '/repo'

            $result | Should -Be 0
            $script:npmCalls.Count | Should -Be 2
            $script:npmCalls[0] | Should -BeExactly @('--prefix', $script:extensionDir, 'version', 'patch', '--no-git-tag-version')
            $script:npmCalls[1] | Should -BeExactly @('--prefix', $script:mcpServerDir, 'version', 'patch', '--no-git-tag-version')
        }

        It 'keeps the release branch name format for <Level>' -ForEach @(
            @{ Level = 'minor' }
            @{ Level = 'major' }
        ) {
            $null = Invoke-FullReleaseGuarded -ConfirmToken 'yes' -RepoRoot '/repo' -BumpLevel $Level

            $checkout = @($script:gitCalls | Where-Object { $_[0] -ceq 'checkout' })
            $checkout.Count | Should -Be 1
            $checkout[0][1] | Should -BeExactly '-b'
            $checkout[0][2] | Should -MatchExactly '^release/full-\d{14}$'
        }
    }

    Context 'entry point' {
        It 'entry point passes the <LevelLabel> level to Invoke-FullReleaseGuarded' -ForEach @(
            @{ LevelLabel = 'patch'; LevelArguments = @{ BumpLevel = 'patch' }; Expected = 'patch' }
            @{ LevelLabel = 'minor'; LevelArguments = @{ BumpLevel = 'minor' }; Expected = 'minor' }
            @{ LevelLabel = 'major'; LevelArguments = @{ BumpLevel = 'major' }; Expected = 'major' }
            @{ LevelLabel = 'omitted (patch)'; LevelArguments = @{}; Expected = 'patch' }
        ) {
            # A shared object, because $script: in the mock is the scope of the invoked script file.
            $received = @{ Level = $null }
            Mock -CommandName Invoke-FullReleaseGuarded -MockWith {
                param([string]$ConfirmToken, [string]$RepoRoot, [string]$BumpLevel)
                $null = $ConfirmToken
                $null = $RepoRoot
                $received.Level = $BumpLevel
                return 0
            }

            & $script:scriptPath -ConfirmToken 'no' @LevelArguments

            $LASTEXITCODE | Should -Be 0 -Because 'the mock returns 0, and the real function returns 2 for the token no'
            $received.Level | Should -BeExactly $Expected
            Should -Invoke -CommandName Invoke-FullReleaseGuarded -Times 1 -Exactly
        }
    }

    Context 'refused level' {
        It 'Invoke-FullReleaseGuarded refuses a <ValueLabel> level before any seam call' -ForEach @(
            @{ ValueLabel = 'title-case'; Value = 'Major' }
            @{ ValueLabel = 'upper-case'; Value = 'MAJOR' }
            @{ ValueLabel = 'pre-release'; Value = 'premajor' }
            @{ ValueLabel = 'empty'; Value = '' }
        ) {
            $failure = { Invoke-FullReleaseGuarded -ConfirmToken 'yes' -RepoRoot '/repo' -BumpLevel $Value } | Should -Throw -PassThru

            $failure.FullyQualifiedErrorId | Should -BeLike 'ParameterArgumentValidationError*'
            $failure.Exception.Message | Should -Match 'BumpLevel'
            Should -Invoke -CommandName Invoke-GitExe -Times 0 -Exactly
            Should -Invoke -CommandName Invoke-GhExe -Times 0 -Exactly
            Should -Invoke -CommandName Invoke-NpmExe -Times 0 -Exactly
        }

        It 'script file refuses a <ValueLabel> level before any seam call' -ForEach @(
            @{ ValueLabel = 'title-case'; Value = 'Major' }
            @{ ValueLabel = 'upper-case'; Value = 'MAJOR' }
            @{ ValueLabel = 'pre-release'; Value = 'premajor' }
            @{ ValueLabel = 'empty'; Value = '' }
        ) {
            $failure = { & $script:scriptPath -ConfirmToken 'no' -BumpLevel $Value } | Should -Throw -PassThru

            $failure.FullyQualifiedErrorId | Should -BeLike 'ParameterArgumentValidationError*'
            $failure.Exception.Message | Should -Match 'BumpLevel'
            Should -Invoke -CommandName Invoke-GitExe -Times 0 -Exactly
            Should -Invoke -CommandName Invoke-GhExe -Times 0 -Exactly
            Should -Invoke -CommandName Invoke-NpmExe -Times 0 -Exactly
        }
    }

    Context 'major bump from 2.0.6' {
        It 'pins and reports 3.0.0 when major is applied to 2.0.6' {
            # Get-NpmVersion and Set-CodexMcpVersionPin are real; only file access and the seams are mocked.
            $script:manifestVersions = @{ extension = '2.0.6'; mcp = '2.0.6' }
            $script:writtenConfigs = @{}
            Mock -CommandName Test-Path -MockWith { param($LiteralPath) $null = $LiteralPath; return $true }
            Mock -CommandName Invoke-NpmExe -MockWith {
                param([string[]]$NpmArgs)
                $package = if ($NpmArgs[1] -match 'mcp-server') { 'mcp' } else { 'extension' }
                if ($NpmArgs -ccontains 'major') { $script:manifestVersions[$package] = '3.0.0' }
                return 0
            }
            Mock -CommandName Get-Content -MockWith {
                param($LiteralPath, [switch]$Raw)
                $null = $Raw
                if ($LiteralPath -match 'config\.toml$') {
                    return "[mcp_servers.drm-harness]`nargs = [`"-y`", `"@dmoisan/drm-harness-mcp@2.0.6`"]`nrequired = true`n"
                }
                $package = if ($LiteralPath -match 'mcp-server') { 'mcp' } else { 'extension' }
                return '{ "version": "' + $script:manifestVersions[$package] + '" }'
            }
            Mock -CommandName Set-Content -MockWith {
                param($LiteralPath, $Value, $Encoding, [switch]$NoNewline)
                $null = $Encoding
                $null = $NoNewline
                $script:writtenConfigs[($LiteralPath -replace '\\', '/')] = $Value
            }

            $result = Invoke-FullReleaseGuarded -ConfirmToken 'yes' -RepoRoot '/repo' -BumpLevel 'major'

            $result | Should -Be 0
            @($script:writtenConfigs.Keys | Sort-Object) | Should -Be @(
                '/repo/.codex/config.toml'
                '/repo/extensions/drm-harness/resources/codex-and-agents-customizations/.codex/config.toml'
            )
            foreach ($content in $script:writtenConfigs.Values) {
                $content | Should -BeExactly "[mcp_servers.drm-harness]`nargs = [`"-y`", `"@dmoisan/drm-harness-mcp@3.0.0`"]`nrequired = true`n"
            }

            $commit = @($script:gitCalls | Where-Object { $_[0] -ceq 'commit' })
            $commit.Count | Should -Be 1
            $commit[0] | Should -BeExactly @('commit', '-m', 'release: bump extension to 3.0.0 and mcp-server to 3.0.0')

            $script:ghCalls.Count | Should -Be 1
            $ghArguments = @($script:ghCalls[0])
            $ghArguments[$ghArguments.IndexOf('--title') + 1] | Should -BeExactly 'release: bump extension 3.0.0 and mcp-server 3.0.0'
            $ghArguments[$ghArguments.IndexOf('--body') + 1] | Should -BeExactly 'Automated full release version-bump PR. Extension -> 3.0.0, mcp-server -> 3.0.0. Merge to main, then run the post-merge tag-push task to publish.'
        }
    }

    Context 'help' {
        It 'comment-based help states the level and the recovery rule' {
            $help = (Get-Command -Name $script:scriptPath).ScriptBlock.Ast.GetHelpContent()
            $levelHelp = [string]$help.Parameters['BUMPLEVEL'] -replace '\s+', ' '
            $description = [string]$help.Description -replace '\s+', ' '

            $levelHelp | Should -Match 'patch, minor, or major'
            $levelHelp | Should -Match 'default is patch'
            ($help.Examples -join "`n") | Should -Match '-ConfirmToken yes -BumpLevel major'
            $description | Should -Match 'After the release PR has merged, recover with Invoke-ReleaseTagPush\.ps1'
            $description | Should -Match 'never repeat'
            $description | Should -Match 'before the merge, close the open release PR'
        }
    }
}
