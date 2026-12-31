#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Tests for the phase-gate script Invoke-PhaseGate.ps1 (issue #1334).

.DESCRIPTION
    The script is dot-sourced, so its entry does not run. Get-GateCase supplies every seam over one
    in-memory state: a file table, a list of started processes, a clock that only the fake sleep and the
    fake processes advance, and a lock flag. A rule of the case gives a process its exit codes and its
    duration; the first rule whose pattern matches the command text applies, and a process without a rule
    exits 0 at once. No case starts a process, writes a file, or waits.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $script:ScriptPath = Join-Path $script:RepoRoot '.claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1'
    . $script:ScriptPath
    . (Join-Path $script:RepoRoot '.claude/hooks/enforce-test-execution-policy.ps1')
    $script:HeadSha = 'a' * 40
    $script:ParentSha = 'b' * 40
    $script:ForeignSha = 'c' * 40
    $script:Results = '/item/artifacts/phase-gates'
    $script:ConfigText = Get-Content -LiteralPath (Join-Path $script:RepoRoot 'config/test-execution-policy.json') -Raw

    function Get-GateCase {
        <# .SYNOPSIS Return the state and the seam arguments of one case. #>
        param([hashtable] $File = @{}, [object[]] $Rule = @(), [hashtable] $Tree = @{}, [string] $CommonDirectory = '/repo/.git')

        $state = @{
            Files     = @{} + $File; Tree = $Tree; Rules = $Rule; CommonDirectory = $CommonDirectory
            Starts    = [System.Collections.Generic.List[object]]::new(); Events = [System.Collections.Generic.List[string]]::new()
            Lines     = [System.Collections.Generic.List[string]]::new(); Errors = [System.Collections.Generic.List[string]]::new()
            Known = @($script:HeadSha, $script:ParentSha)
            Now   = [datetime]::new(2026, 1, 1, 0, 0, 0, [System.DateTimeKind]::Utc)
            BusyUntil = [datetime]::MinValue; LockPath = ''
        }
        $stream = [pscustomobject]@{ State = $state }
        $stream | Add-Member -MemberType ScriptMethod -Name Dispose -Value { $this.State.Events.Add('lock released') }
        $arguments = @{
            ItemRoot           = '/item'
            SearchPath         = '/usr/bin'
            IsWindowsPlatform  = $false
            StartProcess       = {
                param([string] $FilePath, [string[]] $ArgumentList, [string] $WorkingDirectory, [hashtable] $Environment, [int] $TimeoutMilliseconds, [switch] $Capture)
                $text = ((@($FilePath) + $ArgumentList) -join ' ').Replace('\', '/')
                $state.Starts.Add([pscustomobject]@{ FilePath = $FilePath; Words = @($ArgumentList); Text = $text; WorkingDirectory = $WorkingDirectory.Replace('\', '/'); Environment = $Environment; Timeout = $TimeoutMilliseconds; Capture = [bool] $Capture; At = $state.Now })
                $state.Events.Add("start $text")
                if ($text -cmatch ' -C (\S+/checkout) checkout ') { foreach ($path in $state.Tree.Keys) { $state.Files["$($Matches[1])/$path"] = $state.Tree[$path] } }
                $output = if ($ArgumentList -ccontains '--git-common-dir') { "$($state.CommonDirectory)`n" } else { '' }
                $rule = @($state.Rules | Where-Object { $text -cmatch $_.Match })[0]
                $code = if ($ArgumentList -ccontains '--is-ancestor' -and $state.Known -cnotcontains $ArgumentList[4]) { 1 } else { 0 }
                $seconds = 0
                if ($null -ne $rule) {
                    if ($rule.Throw) { throw $rule.Throw }
                    $calls = @($state.Starts | Where-Object { $_.Text -cmatch $rule.Match }).Count
                    $code = @($rule.Exit)[[math]::Min($calls, @($rule.Exit).Count) - 1]
                    $seconds = [double] $rule.Seconds
                }
                if ($seconds * 1000 -ge $TimeoutMilliseconds) {
                    $state.Now = $state.Now.AddMilliseconds($TimeoutMilliseconds)
                    return [pscustomobject]@{ ExitCode = 137; TimedOut = $true; Output = '' }
                }
                if ($null -ne $rule -and $rule.Scope) { $rule.Scope.Invoke($state) }
                $state.Now = $state.Now.AddSeconds($seconds)
                [pscustomobject]@{ ExitCode = [int] $code; TimedOut = $false; Output = $output }
            }.GetNewClosure()
            ReadText           = { param([string] $Path) $state.Files[$Path.Replace('\', '/')] }.GetNewClosure()
            WriteText          = {
                param([string] $Path, [string] $Text)
                $path = $Path.Replace('\', '/')
                $state.Files[$path] = $Text
                $state.Events.Add($(if ($path.Contains('/phase-gates/')) { "result $((ConvertFrom-Json $Text).status)" } else { "write $(($path -split '/')[-1])" }))
            }.GetNewClosure()
            RemovePath         = { param([string] $Path) $path = $Path.Replace('\', '/'); $state.Events.Add("remove $(($path -split '/')[-1])"); foreach ($key in @($state.Files.Keys | Where-Object { $_ -ceq $path -or $_.StartsWith("$path/") })) { $state.Files.Remove($key) } }.GetNewClosure()
            ListResult         = { param([string] $Path) $prefix = $Path.Replace('\', '/') + '/'; @($state.Files.Keys | Where-Object { $_.StartsWith($prefix) } | ForEach-Object { $_.Substring($prefix.Length) }) }.GetNewClosure()
            GetLockDirectory   = { '/state/drm-copilot/test-execution' }
            OpenLockStream     = {
                param([string] $Path)
                $state.LockPath = $Path.Replace('\', '/')
                if ($state.Now -lt $state.BusyUntil) { throw [System.IO.IOException]::new('busy') }
                $state.Events.Add('lock taken')
                $stream
            }.GetNewClosure()
            Clock              = { $state.Now }.GetNewClosure()
            Sleep              = { param([int] $Milliseconds) $state.Now = $state.Now.AddMilliseconds($Milliseconds) }.GetNewClosure()
            WriteLine          = { param([string] $Line) $state.Lines.Add($Line) }.GetNewClosure()
            WriteStandardError = { param([string] $Line) $state.Errors.Add($Line) }.GetNewClosure()
        }
        return [pscustomobject]@{ State = $state; Arguments = $arguments }
    }

    function Get-GateRun {
        <# .SYNOPSIS Run the case and return its exit code. #>
        param([Parameter(Mandatory)] $Case, [string[]] $Word = @('run', '2', $script:HeadSha, '--suite', 'pester', '-TestPath', 'tests/a.Tests.ps1'))
        $arguments = $Case.Arguments
        return (Invoke-PhaseGate @arguments -ArgumentList $Word)
    }

    function Get-GateRecord {
        <# .SYNOPSIS Return the parsed result files of the case, oldest first. #>
        param([Parameter(Mandatory)] $Case)
        foreach ($path in @($Case.State.Files.Keys | Where-Object { $_.StartsWith("$script:Results/") } | Sort-Object)) { ConvertFrom-Json -InputObject $Case.State.Files[$path] -AsHashtable }
    }

    function Get-GateStart {
        <# .SYNOPSIS Return the started processes whose command text matches a pattern. #>
        param([Parameter(Mandatory)] $Case, [Parameter(Mandatory)][string] $Pattern)
        return , @($Case.State.Starts | Where-Object { $_.Text -cmatch $Pattern })
    }

    function Get-GateResultText {
        param([string] $Phase = '1', [string] $Status = 'passed', [string] $Commit = $script:HeadSha)
        return (@{ phase = [int] $Phase; status = $Status; commit = $Commit } | ConvertTo-Json -Compress)
    }
}

Describe 'Invoke-PhaseGate check (issue #1334)' {
    It 'IPG-CHECK <Name> exits <Code>' -ForEach @(
        @{ Name = 'no result'; Code = 0; Rows = @() }
        @{ Name = 'passed for HEAD'; Code = 0; Rows = @(, @('P1.2026-01-01T00-00-00-000', 'passed', 'a')) }
        @{ Name = 'passed for an ancestor'; Code = 0; Rows = @(, @('P1.2026-01-01T00-00-00-000', 'passed', 'b')) }
        @{ Name = 'failed'; Code = 1; Rows = @(, @('P1.2026-01-01T00-00-00-000', 'failed', 'a')) }
        @{ Name = 'timeout'; Code = 1; Rows = @(, @('P1.2026-01-01T00-00-00-000', 'timeout', 'a')) }
        @{ Name = 'running'; Code = 1; Rows = @(, @('P1.2026-01-01T00-00-00-000', 'running', 'a')) }
        @{ Name = 'passed for a foreign commit'; Code = 1; Rows = @(, @('P1.2026-01-01T00-00-00-000', 'passed', 'c')) }
        @{ Name = 'failed then passed'; Code = 0; Rows = @(@('P1.2026-01-01T00-00-00-000', 'failed', 'b'), @('P1.2026-01-01T00-00-00-001', 'passed', 'a')) }
        @{ Name = 'passed then failed'; Code = 1; Rows = @(@('P1.2026-01-01T00-00-00-000', 'passed', 'b'), @('P1.2026-01-01T00-00-00-001', 'failed', 'a')) }
        @{ Name = 'two clean phases'; Code = 0; Rows = @(@('P1.2026-01-01T00-00-00-000', 'passed', 'b'), @('P10.2026-01-01T00-00-00-001', 'passed', 'a')) }
        @{ Name = 'a failed older phase behind a clean later one'; Code = 1; Rows = @(@('P1.2026-01-01T00-00-00-000', 'failed', 'b'), @('P2.2026-01-01T00-00-00-001', 'passed', 'a')) }
    ) {
        # Arrange
        $case = Get-GateCase
        foreach ($row in $Rows) {
            $phase = [regex]::Match($row[0], '^P(\d+)').Groups[1].Value
            $case.State.Files["$script:Results/phase-gate.$($row[0]).json"] = Get-GateResultText -Phase $phase -Status $row[1] -Commit ($row[2] * 40)
        }
        $arguments = $case.Arguments

        # Act
        $exitCode = Invoke-PhaseGate @arguments -ArgumentList 'check'

        # Assert
        $exitCode | Should -Be $Code -Because ($case.State.Errors -join '; ')
        $case.State.Errors.Count | Should -Be $Code
        @($case.State.Starts | Where-Object { $_.FilePath -cne 'git' }).Count | Should -Be 0
    }

    It 'IPG-CHECK blocks on <Name>' -ForEach @(
        @{ Name = 'an unreadable newest result'; Leaf = 'phase-gate.P1.2026-01-02T00-00-00-000.json'; Text = '{"status":' }
        @{ Name = 'an empty newest result'; Leaf = 'phase-gate.P1.2026-01-02T00-00-00-000.json'; Text = '' }
        @{ Name = 'a newest result without a status'; Leaf = 'phase-gate.P1.2026-01-02T00-00-00-000.json'; Text = '{"phase":1}' }
        @{ Name = 'a newest result that is not an object'; Leaf = 'phase-gate.P1.2026-01-02T00-00-00-000.json'; Text = '["passed"]' }
        @{ Name = 'a name without a phase'; Leaf = 'phase-gate.2026-01-02T00-00-00-000.json'; Text = '{"phase":1,"status":"passed"}' }
        @{ Name = 'a result that records another phase'; Leaf = 'phase-gate.P1.2026-01-02T00-00-00-000.json'; Text = '{"phase":2,"status":"passed","commit":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"}' }
        @{ Name = 'an abbreviated commit'; Leaf = 'phase-gate.P1.2026-01-02T00-00-00-000.json'; Text = '{"phase":1,"status":"passed","commit":"aaaaaaa"}' }
    ) {
        # Arrange
        $case = Get-GateCase -File @{ "$script:Results/phase-gate.P1.2026-01-01T00-00-00-000.json" = Get-GateResultText; "$script:Results/$Leaf" = $Text }
        $arguments = $case.Arguments

        # Act
        $exitCode = Invoke-PhaseGate @arguments -ArgumentList 'check'

        # Assert
        $exitCode | Should -Be 1
        $case.State.Errors[0] | Should -BeLike "PHASE_GATE_NOT_CLEAN: $Leaf*"
    }

    It 'IPG-CHECK ignores an unreadable older result that a clean newer one supersedes' {
        # Arrange
        $case = Get-GateCase -File @{ "$script:Results/phase-gate.P1.2026-01-01T00-00-00-000.json" = '{'; "$script:Results/phase-gate.P1.2026-01-02T00-00-00-000.json" = Get-GateResultText }
        $arguments = $case.Arguments

        # Act / Assert
        Invoke-PhaseGate @arguments -ArgumentList 'check' | Should -Be 0
    }
}

Describe 'Invoke-PhaseGate run input (issue #1334)' {
    It 'IPG-RUN-REFUSES <Name> with exit 2, no write, and no start other than the SHA check' -ForEach @(
        @{ Name = 'phase 0'; Word = @('run', '0', 'HEAD40', '--suite', 'pester') }
        @{ Name = 'phase -1'; Word = @('run', '-1', 'HEAD40', '--suite', 'pester') }
        @{ Name = 'phase x'; Word = @('run', 'x', 'HEAD40', '--suite', 'pester') }
        @{ Name = 'a missing phase'; Word = @('run') }
        @{ Name = 'a missing SHA'; Word = @('run', '2') }
        @{ Name = 'an abbreviated SHA'; Word = @('run', '2', 'aaaaaaa', '--suite', 'pester') }
        @{ Name = 'a branch name'; Word = @('run', '2', 'HEAD', '--suite', 'pester') }
        @{ Name = 'a SHA outside the history of HEAD'; Word = @('run', '2', 'FOREIGN40', '--suite', 'pester') }
        @{ Name = 'an unknown suite'; Word = @('run', '2', 'HEAD40', '--suite', 'pester', '--suite', 'nope') }
        @{ Name = 'a --suite without a name'; Word = @('run', '2', 'HEAD40', '--suite') }
        @{ Name = 'no suite'; Word = @('run', '2', 'HEAD40') }
        @{ Name = 'a word before the first --suite'; Word = @('run', '2', 'HEAD40', 'tests/a.py', '--suite', 'pytest') }
        @{ Name = 'an unknown action'; Word = @('start', '2', 'HEAD40', '--suite', 'pester') }
        @{ Name = 'a missing action'; Word = @() }
        @{ Name = 'check with a word'; Word = @('check', '2') }
    ) {
        # Arrange
        $case = Get-GateCase
        $words = [string[]] @($Word | ForEach-Object { $_.Replace('HEAD40', $script:HeadSha).Replace('FOREIGN40', $script:ForeignSha) })

        # Act
        $exitCode = Get-GateRun -Case $case -Word $words

        # Assert
        $exitCode | Should -Be 2
        $case.State.Errors[0] | Should -BeLike 'PHASE_GATE_INVALID_INPUT:*'
        $case.State.Files.Count | Should -Be 0
        @($case.State.Starts | Where-Object { $_.Text -cnotmatch '^git -C /item merge-base --is-ancestor ' }).Count | Should -Be 0
    }

    It 'IPG-RUN-REFUSES accepts <Name>' -ForEach @(
        @{ Name = 'HEAD and a built-in suite'; Sha = 'a'; Suite = 'pester' }
        @{ Name = 'an ancestor and a configured suite'; Sha = 'b'; Suite = 'jest-extension' }
    ) {
        # Arrange
        $case = Get-GateCase -File @{ '/item/config/test-execution-policy.json' = $script:ConfigText }

        # Act / Assert
        Get-GateRun -Case $case -Word @('run', '2', ($Sha * 40), '--suite', $Suite) | Should -Be 0 -Because ($case.State.Errors -join '; ')
    }
}

Describe 'Invoke-PhaseGate checkout (issue #1334)' {
    It 'IPG-CHECKOUT-REUSE clones once for two worktrees of one repository and forces each run to its commit' {
        # Arrange
        $case = Get-GateCase

        # Act
        $first = Get-GateRun -Case $case
        $case.Arguments.ItemRoot = '/item-two'
        $case.State.Now = $case.State.Now.AddMinutes(1)
        $second = Get-GateRun -Case $case -Word @('run', '3', $script:ParentSha, '--suite', 'pytest', 'tests/test_b.py')

        # Assert
        $first, $second | Should -Be @(0, 0)
        $clone = Get-GateStart -Case $case -Pattern '^git clone '
        $clone.Count | Should -Be 1
        $clone[0].Text | Should -BeLike 'git clone --quiet --shared --no-checkout /repo/.git /state/*/checkout'
        $force = Get-GateStart -Case $case -Pattern ' checkout --quiet --force --detach '
        @($force | ForEach-Object { $_.Words[-1] }) | Should -Be @($script:HeadSha, $script:ParentSha)
        $clean = Get-GateStart -Case $case -Pattern ' clean '
        $clean.Count | Should -Be 2
        $clean[0].Text | Should -BeLike 'git -C /state/*/checkout clean -ffdxq -e .venv -e node_modules'
        (Get-GateStart -Case $case -Pattern 'worktree').Count | Should -Be 0
    }

    It 'IPG-CHECKOUT-REUSE keeps another repository in another checkout' {
        # Arrange
        $one = Get-GateCase
        $two = Get-GateCase -CommonDirectory '/other/.git'

        # Act
        $null = Get-GateRun -Case $one
        $null = Get-GateRun -Case $two

        # Assert
        (Get-GateStart -Case $one -Pattern '^git clone ')[0].Words[-1] | Should -Not -BeExactly (Get-GateStart -Case $two -Pattern '^git clone ')[0].Words[-1]
    }

    It 'IPG-CHECKOUT-REUSE creates an incomplete clone again and discards its dependency record' {
        # Arrange: the first clone stops at the limit, so no marker is written.
        $case = Get-GateCase -Tree @{ 'poetry.lock' = 'one' } -Rule @(@{ Match = '^git clone '; Exit = 0; Seconds = 4000 })
        Get-GateRun -Case $case | Should -Be 75
        $folder = Split-Path -Parent $case.State.LockPath | ForEach-Object { $_.Replace('\', '/') }
        $case.State.Files["$folder/checkout/partial"] = 'x'
        $case.State.Files["$folder/dependencies.json"] = '{"poetry.lock":{"sha256":"0","completed":true}}'
        $case.State.Rules = @()

        # Act
        $exitCode = Get-GateRun -Case $case

        # Assert
        $exitCode | Should -Be 0
        (Get-GateStart -Case $case -Pattern '^git clone ').Count | Should -Be 2
        $case.State.Files.ContainsKey("$folder/checkout/partial") | Should -BeFalse
        (Get-GateStart -Case $case -Pattern '^poetry install').Count | Should -Be 1
    }

    It 'IPG-CHECKOUT-LOCATION places the checkout beneath the state directory: <Name>' -ForEach @(
        @{ Name = 'XDG_STATE_HOME set'; Windows = $false; Xdg = '/xdg'; Expected = '/xdg/drm-copilot/test-execution/phase-gate/' }
        @{ Name = 'XDG_STATE_HOME unset'; Windows = $false; Xdg = ''; Expected = '/home/u/.local/state/drm-copilot/test-execution/phase-gate/' }
        @{ Name = 'Windows'; Windows = $true; Xdg = '/xdg'; Expected = '/local/drm-copilot/test-execution/phase-gate/' }
    ) {
        # Arrange
        $case = Get-GateCase
        $case.Arguments.IsWindowsPlatform = $Windows
        $folder = Get-TestExecutionLockDirectory -IsWindowsPlatform $Windows -LocalApplicationData '/local' -XdgStateHome $Xdg -HomeDirectory '/home/u'
        $case.Arguments.GetLockDirectory = { $folder }.GetNewClosure()

        # Act
        $null = Get-GateRun -Case $case

        # Assert
        $checkout = (Get-GateStart -Case $case -Pattern '^git clone ')[0].Words[-1].Replace('\', '/')
        $checkout | Should -BeLike "$Expected*/checkout"
        $case.State.LockPath | Should -BeLike "$Expected*"
        (Get-Command Invoke-PhaseGate).ScriptBlock.ToString() | Should -BeLike '*GetLockDirectory = { Get-TestExecutionCurrentLockDirectory }*'
    }

    It 'IPG-CHECKOUT-DEPENDENCIES installs for <Name>' -ForEach @(
        @{ Name = 'pester with both root lockfiles'; Suite = 'pester'; Tree = @{ 'poetry.lock' = 'p'; 'package-lock.json' = 'r'; 'extensions/drm-harness/package-lock.json' = 'e' }; Expected = @('poetry install --no-interaction | /checkout', 'npm ci | /checkout') }
        @{ Name = 'jest-extension'; Suite = 'jest-extension'; Tree = @{ 'poetry.lock' = 'p'; 'package-lock.json' = 'r'; 'extensions/drm-harness/package-lock.json' = 'e' }; Expected = @('poetry install --no-interaction | /checkout', 'npm ci | /checkout/extensions/drm-harness') }
        @{ Name = 'no lockfile'; Suite = 'pester'; Tree = @{ 'extensions/drm-harness/package-lock.json' = 'e' }; Expected = @() }
    ) {
        # Arrange
        $case = Get-GateCase -Tree $Tree -File @{ '/item/config/test-execution-policy.json' = $script:ConfigText }

        # Act
        $exitCode = Get-GateRun -Case $case -Word @('run', '2', $script:HeadSha, '--suite', $Suite)

        # Assert
        $exitCode | Should -Be 0
        $installs = @((Get-GateStart -Case $case -Pattern '^(poetry|npm) ') | ForEach-Object { "$($_.Text) | $($_.WorkingDirectory -creplace '^.*(?=/checkout)', '')" })
        $installs | Should -Be $Expected
        @((Get-GateStart -Case $case -Pattern '^(poetry|npm) ') | Where-Object { -not $_.Environment.ContainsKey('VIRTUAL_ENV') -or $null -ne $_.Environment['VIRTUAL_ENV'] }).Count | Should -Be 0
    }

    It 'IPG-CHECKOUT-DEPENDENCIES repeats an installation only for <Name>' -ForEach @(
        @{ Name = 'nothing when the content is unchanged'; Change = $false; FirstExit = 0; Expected = 1 }
        @{ Name = 'changed content'; Change = $true; FirstExit = 0; Expected = 2 }
        @{ Name = 'an incomplete installation'; Change = $false; FirstExit = 1; Expected = 2 }
    ) {
        # Arrange
        $case = Get-GateCase -Tree @{ 'poetry.lock' = 'one' } -Rule @(@{ Match = '^poetry '; Exit = @($FirstExit, 0) })
        $null = Get-GateRun -Case $case
        if ($Change) { $case.State.Tree['poetry.lock'] = 'two' }

        # Act
        $exitCode = Get-GateRun -Case $case

        # Assert
        $exitCode | Should -Be 0
        (Get-GateStart -Case $case -Pattern '^poetry ').Count | Should -Be $Expected
        (Get-GateStart -Case $case -Pattern '^git clone ').Count | Should -Be 1
    }

    It 'IPG-CHECKOUT-DEPENDENCIES uses npm.cmd on Windows' {
        # Arrange
        $case = Get-GateCase -Tree @{ 'package-lock.json' = 'r' }
        $case.Arguments.IsWindowsPlatform = $true

        # Act
        $null = Get-GateRun -Case $case

        # Assert
        (Get-GateStart -Case $case -Pattern '^npm.cmd ci$').Count | Should -Be 1
    }

    It 'IPG-CHECKOUT-ENVIRONMENT puts .venv/<Folder> first on PATH and unsets VIRTUAL_ENV' -ForEach @(
        @{ Folder = 'bin'; Windows = $false; Separator = ':' }
        @{ Folder = 'Scripts'; Windows = $true; Separator = ';' }
    ) {
        # Arrange
        $case = Get-GateCase
        $case.Arguments.IsWindowsPlatform = $Windows

        # Act
        $null = Get-GateRun -Case $case

        # Assert
        $start = (Get-GateStart -Case $case -Pattern '^pwsh ')[0]
        $start.Environment['PATH'].Replace('\', '/') | Should -BeExactly "$($start.WorkingDirectory)/.venv/$Folder$Separator/usr/bin"
        $start.Environment.ContainsKey('VIRTUAL_ENV') | Should -BeTrue
        $start.Environment['VIRTUAL_ENV'] | Should -BeNullOrEmpty
    }

    It 'IPG-RUN-CHECKOUT-UNAVAILABLE exits 3 on a failed <Name>, removes its own result, and keeps an earlier one' -ForEach @(
        @{ Name = 'common directory read'; Rule = @{ Match = 'git-common-dir'; Exit = 128 } }
        @{ Name = 'clone'; Rule = @{ Match = '^git clone '; Exit = 128 } }
        @{ Name = 'checkout'; Rule = @{ Match = ' checkout --quiet --force '; Exit = 1 } }
        @{ Name = 'clean'; Rule = @{ Match = ' clean '; Exit = 1 } }
        @{ Name = 'install'; Rule = @{ Match = '^poetry '; Exit = 1 } }
        @{ Name = 'process start'; Rule = @{ Match = '^poetry '; Throw = 'poetry was not found' } }
    ) {
        # Arrange
        $earlier = "$script:Results/phase-gate.P2.2025-01-01T00-00-00-000.json"
        $text = Get-GateResultText -Phase '2' -Status 'failed'
        $case = Get-GateCase -File @{ $earlier = $text } -Tree @{ 'poetry.lock' = 'one' } -Rule @($Rule)

        # Act
        $exitCode = Get-GateRun -Case $case

        # Assert
        $exitCode | Should -Be 3
        $case.State.Errors[0] | Should -BeLike 'PHASE_GATE_CHECKOUT_UNAVAILABLE:*run the gate inline.'
        @($case.State.Files.Keys | Where-Object { $_.StartsWith($script:Results) }) | Should -Be @($earlier)
        $case.State.Files[$earlier] | Should -BeExactly $text
        (Get-GateStart -Case $case -Pattern '^pwsh ').Count | Should -Be 0
        $case.Arguments | ForEach-Object { $arguments = $_; Invoke-PhaseGate @arguments -ArgumentList 'check' } | Should -Be 1
    }

    It 'IPG-CHECKOUT-REUSE creates the clone again after a checkout that failed' {
        # Arrange
        $case = Get-GateCase -Rule @(@{ Match = ' checkout --quiet --force '; Exit = @(1, 0) })

        # Act
        $codes = @((Get-GateRun -Case $case), (Get-GateRun -Case $case))

        # Assert
        $codes | Should -Be @(3, 0)
        (Get-GateStart -Case $case -Pattern '^git clone ').Count | Should -Be 2
    }
}

Describe 'Invoke-PhaseGate suites (issue #1334)' {
    It 'IPG-RUN-PROCESS-ALLOWLIST starts only the launcher, the permitted git calls, and the installs' {
        # Arrange
        $case = Get-GateCase -File @{ '/item/config/test-execution-policy.json' = $script:ConfigText } -Tree @{ 'poetry.lock' = 'p'; 'package-lock.json' = 'r'; 'extensions/drm-harness/package-lock.json' = 'e' }

        # Act
        $exitCode = Get-GateRun -Case $case -Word @('run', '2', $script:HeadSha, '--suite', 'pester', '--suite', 'jest-extension', 'test/a.test.ts')

        # Assert
        $exitCode | Should -Be 0
        $checkout = '/state/drm-copilot/test-execution/phase-gate/[0-9a-f]{16}/checkout'
        $allowed = @(
            "^git -C /item merge-base --is-ancestor $script:HeadSha HEAD$", '^git -C /item rev-parse --path-format=absolute --git-common-dir$'
            "^git clone --quiet --shared --no-checkout /repo/\.git $checkout$", "^git -C $checkout checkout --quiet --force --detach $script:HeadSha$"
            "^git -C $checkout clean -ffdxq -e \.venv -e node_modules$", '^poetry install --no-interaction$', '^npm ci$', '^npm ci$'
            "^pwsh -NoProfile -File $checkout/\.claude/skills/test-execution-policy/scripts/Invoke-TestSuite\.ps1 pester$"
            "^pwsh -NoProfile -File $checkout/\.claude/skills/test-execution-policy/scripts/Invoke-TestSuite\.ps1 jest-extension test/a\.test\.ts$"
        )
        $case.State.Starts.Count | Should -Be $allowed.Count
        for ($index = 0; $index -lt $allowed.Count; $index++) { $case.State.Starts[$index].Text | Should -Match $allowed[$index] }
    }

    It 'IPG-RUN-ARGUMENTS passes the words of each suite to the launcher and the result unchanged' {
        # Arrange
        $case = Get-GateCase
        $one = @('--cov-report=json:C:/r.json', '-k', 'a or b', '', '-TestPath:x')
        $two = @('-TestPath', 'tests/a.Tests.ps1', 'tests\b.Tests.ps1')

        # Act
        $exitCode = Get-GateRun -Case $case -Word (@('run', '2', $script:HeadSha, '--suite', 'pytest') + $one + @('--suite', 'pester') + $two)

        # Assert
        $exitCode | Should -Be 0
        $starts = Get-GateStart -Case $case -Pattern '^pwsh '
        @($starts[0].Words | Select-Object -Skip 3) | Should -Be (@('pytest') + $one)
        @($starts[1].Words | Select-Object -Skip 3) | Should -Be (@('pester') + $two)
        $suites = @(Get-GateRecord -Case $case)[0]['suites']
        $suites[0]['arguments'] | Should -Be $one
        $suites[1]['arguments'] | Should -Be $two
    }

    It 'IPG-RUN-CHECKOUT-ISOLATION runs the launcher in the checkout after forcing it to the requested commit' {
        # Arrange
        $case = Get-GateCase

        # Act
        $null = Get-GateRun -Case $case -Word @('run', '2', $script:ParentSha, '--suite', 'pytest', 'tests/test_b.py')

        # Assert
        $start = (Get-GateStart -Case $case -Pattern '^pwsh ')[0]
        $start.WorkingDirectory | Should -BeLike '/state/*/checkout'
        $start.Text | Should -BeLike "pwsh -NoProfile -File $($start.WorkingDirectory)/*"
        $start.Text | Should -Not -BeLike '*/item*'
        $texts = @($case.State.Starts.Text)
        $forced = @($texts | Where-Object { $_ -clike "git -C $($start.WorkingDirectory) checkout --quiet --force --detach $script:ParentSha" })
        $forced.Count | Should -Be 1
        [array]::IndexOf($texts, $forced[0]) | Should -BeLessThan ([array]::IndexOf($texts, $start.Text))
        @($case.State.Files.Keys | Where-Object { $_.StartsWith('/item/') -and -not $_.StartsWith("$script:Results/") }).Count | Should -Be 0
    }

    It 'IPG-CHECKOUT-LOCK starts nothing in the checkout while another gate holds it, then runs' {
        # Arrange
        $case = Get-GateCase
        $free = $case.State.Now.AddMinutes(5)
        $case.State.BusyUntil = $free

        # Act
        $exitCode = Get-GateRun -Case $case

        # Assert
        $exitCode | Should -Be 0
        @($case.State.Starts | Where-Object { $_.Text -cnotmatch 'merge-base|rev-parse' -and $_.At -lt $free }).Count | Should -Be 0
        $events = @($case.State.Events | Where-Object { $_ -cmatch '^lock|^start (git clone|pwsh)' } | ForEach-Object { ($_ -split ' ')[0..1] -join ' ' })
        $events | Should -Be @('lock taken', 'start git', 'start pwsh', 'lock released')
    }

    It 'IPG-CHECKOUT-LOCK gives timeout when the checkout stays busy to the limit' {
        # Arrange
        $case = Get-GateCase
        $case.State.BusyUntil = [datetime]::MaxValue

        # Act
        $exitCode = Get-GateRun -Case $case

        # Assert
        $exitCode | Should -Be 75
        $record = @(Get-GateRecord -Case $case)[0]
        $record['status'] | Should -BeExactly 'timeout'
        $record['suites'][0]['exit_code'] | Should -BeNullOrEmpty
        $record['suites'][0]['attempts'] | Should -Be 0
        (Get-GateStart -Case $case -Pattern '^git clone |^pwsh ').Count | Should -Be 0
    }

    It 'IPG-RUN-RETRY repeats a queue timeout and records the attempts and the queue seconds' {
        # Arrange
        $case = Get-GateCase -Rule @(@{ Match = '^pwsh '; Exit = @(75, 75, 0); Seconds = 90 })

        # Act
        $exitCode = Get-GateRun -Case $case

        # Assert: three attempts of 90 s with two 2 s pauses, of which the last attempt ran.
        $exitCode | Should -Be 0
        $suite = @(Get-GateRecord -Case $case)[0]['suites'][0]
        $suite['attempts'] | Should -Be 3
        $suite['exit_code'] | Should -Be 0
        $suite['run_seconds'] | Should -Be 90
        $suite['queue_seconds'] | Should -Be 184
    }

    It 'IPG-RUN-TIMEOUT <Name> gives exit <Code>' -ForEach @(
        @{ Name = 'a suite just below the limit'; Rule = @{ Match = '^pwsh '; Exit = 0; Seconds = 3599.999 }; Code = 0; Status = 'passed'; Exit = 0; Attempts = 1 }
        @{ Name = 'a suite at the limit'; Rule = @{ Match = '^pwsh '; Exit = 0; Seconds = 3600 }; Code = 75; Status = 'timeout'; Exit = 137; Attempts = 1 }
        @{ Name = 'a suite that never leaves the queue'; Rule = @{ Match = '^pwsh '; Exit = 75; Seconds = 90 }; Code = 75; Status = 'timeout'; Exit = 137; Attempts = 40 }
        @{ Name = 'a clone at the limit'; Rule = @{ Match = '^git clone '; Exit = 0; Seconds = 3600 }; Code = 75; Status = 'timeout'; Exit = $null; Attempts = 0 }
        @{ Name = 'an installation at the limit'; Rule = @{ Match = '^poetry '; Exit = 0; Seconds = 3600 }; Code = 75; Status = 'timeout'; Exit = $null; Attempts = 0 }
    ) {
        # Arrange
        $case = Get-GateCase -Rule @($Rule) -Tree @{ 'poetry.lock' = 'one' }

        # Act
        $exitCode = Get-GateRun -Case $case

        # Assert
        $exitCode | Should -Be $Code
        $record = @(Get-GateRecord -Case $case)[0]
        $record['status'] | Should -BeExactly $Status
        $record['suites'][0]['exit_code'] | Should -Be $Exit
        $record['suites'][0]['attempts'] | Should -Be $Attempts
        $record['total_seconds'] | Should -Be 3600
        $case.State.Events | Should -Contain 'lock released'
    }

    It 'IPG-RUN-TIMEOUT counts preparation against the limit and does not start a later suite' {
        # Arrange
        $case = Get-GateCase -Rule @(@{ Match = '^git clone '; Exit = 0; Seconds = 600 }, @{ Match = 'ps1 pester'; Exit = 0; Seconds = 3000 })

        # Act
        $exitCode = Get-GateRun -Case $case -Word @('run', '2', $script:HeadSha, '--suite', 'pester', '--suite', 'pytest')

        # Assert
        $exitCode | Should -Be 75
        (Get-GateStart -Case $case -Pattern 'ps1 pester')[0].Timeout | Should -Be 3000000
        (Get-GateStart -Case $case -Pattern 'ps1 pytest').Count | Should -Be 0
        $second = @(Get-GateRecord -Case $case)[0]['suites'][1]
        $second['exit_code'] | Should -BeNullOrEmpty
        $second['attempts'] | Should -Be 0
    }

    It 'IPG-RESULT-STATES writes running before the lock and ends as <Status> with exit <Code>' -ForEach @(
        @{ Status = 'passed'; Code = 0; Exit = 0 }
        @{ Status = 'failed'; Code = 1; Exit = 1 }
        @{ Status = 'failed'; Code = 1; Exit = 2 }
    ) {
        # Arrange: the first suite takes the exit code, and the second always passes.
        $case = Get-GateCase -Rule @(@{ Match = 'ps1 pester'; Exit = $Exit })

        # Act
        $exitCode = Get-GateRun -Case $case -Word @('run', '2', $script:HeadSha, '--suite', 'pester', '--suite', 'pytest')

        # Assert
        $exitCode | Should -Be $Code
        $events = @($case.State.Events | Where-Object { $_ -cmatch '^result|^lock' })
        $events | Should -Be @('result running', 'lock taken', 'lock released', "result $Status")
        @(@(Get-GateRecord -Case $case)[0]['suites'] | ForEach-Object { $_['exit_code'] }) | Should -Be @($Exit, 0)
        $case.State.Lines[-1] | Should -BeLike "phase-gate run: P2 $Status at $script:HeadSha (artifacts/phase-gates/phase-gate.P2.2026-01-01T00-00-00-000.json)"
    }

    It 'IPG-RESULT-FIELDS records every field with whole seconds when the run-scope record is <Name>' -ForEach @(
        @{ Name = 'current'; Offset = 30; Run = 60; Queue = 41 }
        @{ Name = 'older than the attempt'; Offset = -30; Run = 101; Queue = 0 }
        @{ Name = 'absent'; Offset = $null; Run = 101; Queue = 0 }
    ) {
        # Arrange: the attempt lasts 100.75 s; a current record says that the suite itself ran 60.25 s of it.
        $scope = {
            param($State)
            $folder = @($State.Starts | Where-Object { $_.FilePath -ceq 'pwsh' })[-1].WorkingDirectory
            $begin = $State.Now.AddSeconds($Offset)
            $State.Files["$folder/artifacts/test-execution/run-scope.pester.json"] = @{ started_utc = $begin.ToString('o'); completed_utc = $begin.AddSeconds(60.25).ToString('o') } | ConvertTo-Json -Compress
        }.GetNewClosure()
        $case = Get-GateCase -Rule @(@{ Match = '^pwsh '; Exit = 0; Seconds = 100.75; Scope = $(if ($null -eq $Offset) { $null } else { $scope }) }, @{ Match = '^git clone '; Exit = 0; Seconds = 15 })

        # Act
        $null = Get-GateRun -Case $case

        # Assert
        $path = "$script:Results/phase-gate.P2.2026-01-01T00-00-00-000.json"
        $text = $case.State.Files[$path]
        $record = ConvertFrom-Json -InputObject $text -AsHashtable
        @($record.Keys | Sort-Object) | Should -Be @('commit', 'ended_utc', 'phase', 'schema_version', 'started_utc', 'status', 'suites', 'total_seconds')
        $record['phase'] | Should -Be 2
        $record['commit'] | Should -BeExactly $script:HeadSha
        $text | Should -Match '"started_utc": "2026-01-01T00:00:00\.0000000Z"'
        $text | Should -Match '"ended_utc": "2026-01-01T00:01:55\.7500000Z"'
        $record['total_seconds'] | Should -Be 116
        $suite = $record['suites'][0]
        @($suite.Keys | Sort-Object) | Should -Be @('arguments', 'attempts', 'exit_code', 'queue_seconds', 'run_seconds', 'suite')
        $suite['suite'] | Should -BeExactly 'pester'
        $suite['run_seconds'] | Should -Be $Run
        $suite['queue_seconds'] | Should -Be $Queue
        $suite['run_seconds'] | Should -BeOfType [long]
    }

    It 'IPG-RESULT-INTERRUPTED leaves the result running and the check blocked' {
        # Arrange
        $case = Get-GateCase -Rule @(@{ Match = '^pwsh '; Throw = 'interrupted' })
        $arguments = $case.Arguments

        # Act
        { Get-GateRun -Case $case } | Should -Throw '*interrupted*'

        # Assert
        @(Get-GateRecord -Case $case)[0]['status'] | Should -BeExactly 'running'
        $case.State.Events[-1] | Should -BeExactly 'lock released'
        Invoke-PhaseGate @arguments -ArgumentList 'check' | Should -Be 1
    }
}

Describe 'Invoke-PhaseGate default seams (issue #1334)' {
    It 'IPG-DEFAULT-SEAMS reads the configured suites of the item with the default reader' {
        # Arrange: jest-extension is known only through this repository's configuration file.
        $case = Get-GateCase
        $arguments = $case.Arguments
        $arguments.Remove('ReadText')
        $arguments['ItemRoot'] = $script:RepoRoot

        # Act
        $exitCode = Invoke-PhaseGate @arguments -ArgumentList @('run', '2', $script:HeadSha, '--suite', 'jest-extension')

        # Assert
        $exitCode | Should -Be 0 -Because ($case.State.Errors -join '; ')
        (Get-GateStart -Case $case -Pattern '^pwsh .* jest-extension$').Count | Should -Be 1
    }

    It 'IPG-DEFAULT-SEAMS writes the outcome to standard output and a refusal to standard error' {
        # Arrange: the tests folder holds no artifacts folder, so the default listing finds no result.
        $case = Get-GateCase
        $arguments = $case.Arguments
        foreach ($name in 'ListResult', 'WriteLine', 'WriteStandardError') { $arguments.Remove($name) }
        $arguments['ItemRoot'] = Join-Path $script:RepoRoot 'tests'
        $output, $errorOutput = [System.IO.StringWriter]::new(), [System.IO.StringWriter]::new()
        $previousOutput, $previousError = [Console]::Out, [Console]::Error

        # Act
        try {
            [Console]::SetOut($output)
            [Console]::SetError($errorOutput)
            $exitCodes = @('check', 'start' | ForEach-Object { Invoke-PhaseGate @arguments -ArgumentList $_ })
        } finally {
            [Console]::SetOut($previousOutput)
            [Console]::SetError($previousError)
        }

        # Assert
        $exitCodes | Should -Be @(0, 2)
        $output.ToString().Trim() | Should -BeExactly 'phase-gate check: no results'
        $errorOutput.ToString() | Should -BeLike 'PHASE_GATE_INVALID_INPUT:*'
    }

    Context 'the default listing over an existing result folder' {
        BeforeEach {
            # The file commands see the case's file table, so the folder exists even when it holds no file.
            $script:ListingCase = Get-GateCase
            Mock Test-Path { $true } -ParameterFilter { "$LiteralPath".Replace('\', '/') -ceq $script:Results -and "$PathType" -ceq 'Container' }
            Mock Get-ChildItem {
                foreach ($path in @($script:ListingCase.State.Files.Keys | Where-Object { $_.StartsWith("$script:Results/") })) { [pscustomobject]@{ Name = ($path -split '/')[-1] } }
            } -ParameterFilter { "$LiteralPath".Replace('\', '/') -ceq $script:Results -and $Filter -ceq '*.json' }
        }

        It 'IPG-DEFAULT-LISTING gives check exit <Code> for <Name>, as the fake listing of the other cases does' -ForEach @(
            @{ Name = 'an empty folder'; Code = 0; Leaves = @() }
            @{ Name = 'two clean results'; Code = 0; Leaves = @('phase-gate.P1.2026-01-01T00-00-00-000.json', 'phase-gate.P1.2026-01-01T00-00-00-001.json') }
            @{ Name = 'a name without a phase'; Code = 1; Leaves = @('phase-gate.2026-01-01T00-00-00-000.json') }
        ) {
            # Arrange
            $state = $script:ListingCase.State
            foreach ($leaf in $Leaves) { $state.Files["$script:Results/$leaf"] = Get-GateResultText }
            $fake = $script:ListingCase.Arguments
            $default = @{} + $fake
            $default.Remove('ListResult')

            # Act
            $fakeCode = Invoke-PhaseGate @fake -ArgumentList 'check'
            $fakeText = @($state.Lines) + @($state.Errors) -join '; '
            $state.Lines.Clear(); $state.Errors.Clear()
            $exitCode = Invoke-PhaseGate @default -ArgumentList 'check'

            # Assert
            $text = @($state.Lines) + @($state.Errors) -join '; '
            $exitCode | Should -Be $Code -Because $text
            $fakeCode | Should -Be $exitCode
            $fakeText | Should -BeExactly $text
            if ($Leaves.Count -eq 0) { $text | Should -BeExactly 'phase-gate check: no results' }
            if ($Code -eq 1) { $text | Should -BeExactly "PHASE_GATE_NOT_CLEAN: $($Leaves[0]) names no phase" }
            Should -Invoke Get-ChildItem -Times 1 -Exactly
        }

        It 'IPG-DEFAULT-LISTING leaves check clean after a run that exits 3 with no earlier result' {
            # Arrange: the failed clone removes the only result, so the folder stays behind empty.
            $state = $script:ListingCase.State
            $state.Rules = @(@{ Match = '^git clone '; Exit = 128 })
            $script:ListingCase.Arguments.Remove('ListResult')

            # Act
            $runCode = Get-GateRun -Case $script:ListingCase
            $state.Errors.Clear()
            $checkCode = Get-GateRun -Case $script:ListingCase -Word 'check'

            # Assert
            $runCode | Should -Be 3
            $state.Events | Should -Contain 'result running'
            $state.Files.Count | Should -Be 0
            $checkCode | Should -Be 0 -Because ($state.Errors -join '; ')
            $state.Lines[-1] | Should -BeExactly 'phase-gate check: no results'
            Should -Invoke Get-ChildItem -Times 1 -Exactly
        }
    }
}

Describe 'Invoke-PhaseGate script text (issue #1334)' {
    BeforeAll {
        $script:ScriptText = Get-Content -LiteralPath $script:ScriptPath -Raw
    }

    It 'IPG-NO-SEAM-VARIABLE reads no variable of the caller scope and passes only the arguments from the entry' {
        # Arrange
        $ast = [System.Management.Automation.Language.Parser]::ParseInput($script:ScriptText, [ref] $null, [ref] $null)
        $commands = @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] }, $true))
        $entry = $ast.EndBlock.Statements[-1]
        $entryCall = @($entry.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] -and $node.GetCommandName() -ceq 'Invoke-PhaseGate' }, $true))

        # Assert
        @($commands | Where-Object { $_.GetCommandName() -in @('Get-Variable', 'gv') }).Count | Should -Be 0
        $script:ScriptText | Should -Not -Match 'PSVariable|\$global:|variable:'
        $entryCall.Count | Should -Be 1
        @($entryCall[0].CommandElements | Where-Object { $_ -is [System.Management.Automation.Language.CommandParameterAst] }).ParameterName | Should -Be @('ArgumentList')
        @($entry.FindAll({ param($node) $node -is [System.Management.Automation.Language.VariableExpressionAst] -and $node.Splatted }, $true)).Count | Should -Be 0
    }

    It 'IPG-HOOK-CLEAN names no direct runner and no launcher seam' {
        Get-TestExecutionHiddenWrapperMatch -Language PowerShell -Text $script:ScriptText | Should -BeNullOrEmpty
        Get-TestExecutionSeamOverrideMatch -Text $script:ScriptText | Should -BeFalse
    }
}
