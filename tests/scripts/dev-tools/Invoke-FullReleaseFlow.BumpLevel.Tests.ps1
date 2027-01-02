Set-StrictMode -Version Latest

# Bump level of the automated release flow (issue #1387). Every git, gh, and child-script seam is
# mocked, and the script file itself is called only with the token 'no'.
Describe 'Invoke-FullReleaseFlow.ps1 - BumpLevel' {
    BeforeAll {
        $script:scriptPath = (Resolve-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath '../../../scripts/dev-tools/Invoke-FullReleaseFlow.ps1')).Path
        . $script:scriptPath -ConfirmToken 'no'
    }

    BeforeEach {
        $script:childCalls = [System.Collections.Generic.List[object]]::new()
        $script:branchReadCount = 0

        Mock -CommandName Write-StderrLine -MockWith { param([string]$Message) $null = $Message }
        Mock -CommandName Invoke-Sleep -MockWith { param([int]$Seconds) $null = $Seconds }
        Mock -CommandName Invoke-GitExe -MockWith {
            param([string[]]$GitArgs)
            $output = switch ($GitArgs -join ' ') {
                'branch --show-current' {
                    $script:branchReadCount++
                    if ($script:branchReadCount -eq 1) { 'main' } else { 'release/full-20270102120000' }
                }
                'rev-parse main' { 'abc123' }
                'rev-parse origin/main' { 'abc123' }
            }
            return @{ Output = @($output); ExitCode = 0 }
        }
        Mock -CommandName Invoke-GhExe -MockWith {
            param([string[]]$GhArgs)
            $output = switch -Regex ($GhArgs -join ' ') {
                '^pr view ' { '387' }
                '^pr checks ' { '[{"bucket":"pass"}]' }
                '^pr merge ' { 'merged' }
                '^api graphql ' { '{"state":"MERGED","mergedAt":"2027-01-02T12:30:00Z","isInMergeQueue":false,"mergeCommit":{"oid":"def456"},"autoMergeRequest":null}' }
            }
            return @{ Output = @($output); ExitCode = 0 }
        }
        Mock -CommandName Invoke-ChildPowerShellScript -MockWith {
            param([string]$ScriptPath, [string[]]$ScriptArguments)
            $script:childCalls.Add(@{ Name = (Split-Path -Leaf $ScriptPath); Arguments = $ScriptArguments })
            return 0
        }
    }

    Context 'level passed to the child scripts' {
        It 'passes the <Level> level unchanged to Invoke-FullRelease.ps1' -ForEach @(
            @{ Level = 'patch' }
            @{ Level = 'minor' }
            @{ Level = 'major' }
        ) {
            $result = Invoke-FullReleaseFlowGuarded -ConfirmToken 'yes' -RepoRoot '/repo' -BumpLevel $Level

            $result | Should -Be 0
            $script:childCalls[0].Name | Should -BeExactly 'Invoke-FullRelease.ps1'
            $script:childCalls[0].Arguments | Should -BeExactly @('-ConfirmToken', 'yes', '-BumpLevel', $Level)
        }

        It 'passes no level to Invoke-ReleaseTagPush.ps1 for <Level>' -ForEach @(
            @{ Level = 'patch' }
            @{ Level = 'minor' }
            @{ Level = 'major' }
        ) {
            $result = Invoke-FullReleaseFlowGuarded -ConfirmToken 'yes' -RepoRoot '/repo' -BumpLevel $Level

            $result | Should -Be 0
            $script:childCalls.Count | Should -Be 2
            $script:childCalls[1].Name | Should -BeExactly 'Invoke-ReleaseTagPush.ps1'
            $script:childCalls[1].Arguments | Should -BeExactly @('-ConfirmToken', 'yes')
        }
    }

    Context 'entry point' {
        It 'entry point passes the <LevelLabel> level to Invoke-FullReleaseFlowGuarded' -ForEach @(
            @{ LevelLabel = 'patch'; LevelArguments = @{ BumpLevel = 'patch' }; Expected = 'patch' }
            @{ LevelLabel = 'minor'; LevelArguments = @{ BumpLevel = 'minor' }; Expected = 'minor' }
            @{ LevelLabel = 'major'; LevelArguments = @{ BumpLevel = 'major' }; Expected = 'major' }
            @{ LevelLabel = 'omitted (patch)'; LevelArguments = @{}; Expected = 'patch' }
        ) {
            # A shared object, because $script: in the mock is the scope of the invoked script file.
            $received = @{ Level = $null }
            Mock -CommandName Invoke-FullReleaseFlowGuarded -MockWith {
                param([string]$ConfirmToken, [string]$RepoRoot, [string]$BumpLevel)
                $null = $ConfirmToken
                $null = $RepoRoot
                $received.Level = $BumpLevel
                return 0
            }

            & $script:scriptPath -ConfirmToken 'no' -RepoRoot '/repo' @LevelArguments

            $LASTEXITCODE | Should -Be 0 -Because 'the mock returns 0, and the real function returns 2 for the token no'
            $received.Level | Should -BeExactly $Expected
            Should -Invoke -CommandName Invoke-FullReleaseFlowGuarded -Times 1 -Exactly
        }
    }

    Context 'refused level' {
        It '<Target> refuses a <ValueLabel> level before any seam call' -ForEach @(
            foreach ($target in 'Invoke-FullReleaseFlowGuarded', 'script file') {
                @{ Target = $target; ValueLabel = 'title-case'; Value = 'Major' }
                @{ Target = $target; ValueLabel = 'upper-case'; Value = 'MAJOR' }
                @{ Target = $target; ValueLabel = 'pre-release'; Value = 'premajor' }
                @{ Target = $target; ValueLabel = 'empty'; Value = '' }
            }
        ) {
            $action = if ($Target -ceq 'script file') {
                { & $script:scriptPath -ConfirmToken 'no' -RepoRoot '/repo' -BumpLevel $Value }
            }
            else {
                { Invoke-FullReleaseFlowGuarded -ConfirmToken 'yes' -RepoRoot '/repo' -BumpLevel $Value }
            }

            $failure = $action | Should -Throw -PassThru

            $failure.FullyQualifiedErrorId | Should -BeLike 'ParameterArgumentValidationError*'
            $failure.Exception.Message | Should -Match 'BumpLevel'
            Should -Invoke -CommandName Invoke-GitExe -Times 0 -Exactly
            Should -Invoke -CommandName Invoke-GhExe -Times 0 -Exactly
            Should -Invoke -CommandName Invoke-ChildPowerShellScript -Times 0 -Exactly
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
