#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    diff-tree -z output through the real git seam into the planner record parser (issue #1331).

.DESCRIPTION
    The decision-table rows mock Invoke-DocsOnlyGitExe. This suite calls the real function with a
    -GitInvoker that reaches Invoke-DocsOnlyBoundedNative with a fake -ProcessStarter, so the line
    handling of the seam is exercised without a process. Both runtime copies are loaded.
#>

BeforeDiscovery {
    $script:SeamRuntimes = @(@{ Runtime = 'Claude'; Hooks = '.claude/hooks' }, @{ Runtime = 'Codex'; Hooks = '.codex/hooks' })
}

Describe '<Runtime> planner record parser behind the real git seam (issue #1331)' -ForEach $script:SeamRuntimes {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
        . (Join-Path $script:RepoRoot "$Hooks/hook-docs-only-diff.ps1")
        . (Join-Path $script:RepoRoot "$Hooks/enforce-epic-merge-gate-direct-planner.ps1")

        function Get-PlannerSeamProcess {
            # Build an exited process stand-in whose standard output is the given text.
            param([Parameter(Mandatory)][string] $Text)
            $streams = @(foreach ($content in @($Text, '')) {
                    $task = [pscustomobject]@{ Result = $content }
                    $task | Add-Member -MemberType ScriptMethod -Name Wait -Value { param([int] $Milliseconds) $Milliseconds -ge 0 }
                    $stream = [pscustomobject]@{ Task = $task }
                    $stream | Add-Member -MemberType ScriptMethod -Name ReadToEndAsync -Value { $this.Task }
                    $stream
                })
            $process = [pscustomobject]@{ ExitCode = 0; StandardOutput = $streams[0]; StandardError = $streams[1] }
            $process | Add-Member -MemberType ScriptMethod -Name WaitForExit -Value { param([int] $Milliseconds) $Milliseconds -gt 0 }
            $process | Add-Member -MemberType ScriptMethod -Name Dispose -Value { }
            return $process
        }

        function Get-PlannerSeamRecord {
            # Compose one raw record of a modified regular file.
            param([Parameter(Mandatory)][string] $Path)
            return ":100644 100644 $('a' * 40) $('b' * 40) M" + [char]0 + $Path + [char]0
        }

        function Invoke-PlannerSeamDiff {
            # Run the real git seam over the fake process and return its result.
            param([Parameter(Mandatory)][string] $Text)
            $script:SeamProcess = Get-PlannerSeamProcess -Text $Text
            return Invoke-DocsOnlyGitExe -WorktreeRoot $script:RepoRoot -GitArgs @('diff-tree', '-r', '--raw', '-z') -GitInvoker {
                Invoke-DocsOnlyBoundedNative -FileName 'git' -ArgumentList $args -TimeoutMilliseconds 2500 -ProcessStarter { param($StartInfo) $script:SeamStart = $StartInfo; $script:SeamProcess }
            }
        }
    }

    AfterAll {
        foreach ($name in 'Get-PlannerSeamProcess', 'Get-PlannerSeamRecord', 'Invoke-PlannerSeamDiff') { Remove-Item -LiteralPath "Function:\$name" -ErrorAction SilentlyContinue }
    }

    It 'keeps NUL separators and a non-ASCII path' {
        # Arrange
        $accented = '.dev/active/101-demo/' + [char]0x00E9 + 'vidence.md'
        $text = (Get-PlannerSeamRecord -Path '.dev/active/101-demo/plan.md') + (Get-PlannerSeamRecord -Path $accented)

        # Act
        $result = Invoke-PlannerSeamDiff -Text $text
        $parsed = ConvertFrom-EpicMergeGateDirectPlannerDiff -Text $result.Output

        # Assert
        $result.ExitCode | Should -Be 0
        $script:SeamStart.StandardOutputEncoding.WebName | Should -BeExactly 'utf-8'
        $parsed.Readable | Should -BeTrue
        ($parsed.Entries.Path -join '|') | Should -BeExactly ".dev/active/101-demo/plan.md|$accented"
        $parsed.Entries.Special | Should -Not -Contain $true
    }

    It 'removes only the final line end of a one-line answer, so that an extra empty line stays visible' {
        # Arrange
        $ref = 'refs/heads/epic/demo-integration'

        # Act
        $single = Invoke-PlannerSeamDiff -Text "$ref`n"
        $extra = Invoke-PlannerSeamDiff -Text "$ref`n`n"

        # Assert
        $single.Output | Should -BeExactly $ref
        $extra.Output | Should -BeExactly "$ref`n"
    }

    It 'keeps a path that contains a line feed as one record' {
        # Arrange
        $path = ".dev/active/101-demo/first`nsrc/app.py"

        # Act
        $result = Invoke-PlannerSeamDiff -Text (Get-PlannerSeamRecord -Path $path)
        $parsed = ConvertFrom-EpicMergeGateDirectPlannerDiff -Text $result.Output

        # Assert
        $parsed.Readable | Should -BeTrue
        $parsed.Entries.Count | Should -Be 1
        $parsed.Entries[0].Path | Should -BeExactly $path
    }
}
