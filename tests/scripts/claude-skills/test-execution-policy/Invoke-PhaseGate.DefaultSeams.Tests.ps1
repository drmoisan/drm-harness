#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Tests for the process runner, the default seams, and the entry of Invoke-PhaseGate.ps1 (issue #1334).

.DESCRIPTION
    Invoke-PhaseGate.Tests.ps1 replaces the seams; this file runs their defaults. Get-ProcessCase supplies a
    start seam that returns a fake process, which records every call in order. Get-SeamCase supplies fake
    Invoke-PhaseGate seams over one in-memory state and leaves out the seam under test, whose commands the
    test mocks. Two defaults are not run, because one would start a process and the other would wait; their
    parsed text is checked instead. No case starts a process, waits, or writes a file.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $script:ScriptPath = Join-Path $script:RepoRoot '.claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1'
    . $script:ScriptPath
    $script:HeadSha = 'a' * 40

    function Get-ProcessCase {
        <# .SYNOPSIS Return the recorded calls, the received start information, and a start seam with a fake process. #>
        param([int] $ExitCode = 0, [bool] $Finished = $true, [string] $WaitError = '')

        $state = @{
            Calls    = [System.Collections.Generic.List[string]]::new(); Infos = [System.Collections.Generic.List[object]]::new()
            ExitCode = $ExitCode; Finished = $Finished; WaitError = $WaitError
        }
        $reader = [pscustomobject]@{}
        $reader | Add-Member -MemberType ScriptMethod -Name ReadToEndAsync -Value { [System.Threading.Tasks.Task]::FromResult([string] 'captured text') }
        $process = [pscustomobject]@{ State = $state; Reader = $reader }
        $process | Add-Member -MemberType ScriptProperty -Name StandardOutput -Value { $this.State.Calls.Add('read output'); $this.Reader }
        $process | Add-Member -MemberType ScriptProperty -Name ExitCode -Value { $this.State.Calls.Add('read exit code'); $this.State.ExitCode }
        $process | Add-Member -MemberType ScriptMethod -Name Kill -Value { param($Tree) $this.State.Calls.Add("kill $Tree") }
        $process | Add-Member -MemberType ScriptMethod -Name Dispose -Value { $this.State.Calls.Add('dispose') }
        $process | Add-Member -MemberType ScriptMethod -Name WaitForExit -Value {
            if ($args.Count -eq 0) { $this.State.Calls.Add('wait without a limit'); return }
            $this.State.Calls.Add("wait $($args[0])")
            if ($this.State.WaitError) { throw $this.State.WaitError }
            $this.State.Finished
        }
        $state.Start = { param($Info) $state.Infos.Add($Info); $process }.GetNewClosure()
        return $state
    }

    function Get-ProcessRun {
        <# .SYNOPSIS Run the process runner over the case's fake process and return its result. #>
        param([Parameter(Mandatory)][hashtable] $Case, [string[]] $Word = @('one'), [hashtable] $Environment = @{}, [switch] $Capture)
        return (Invoke-PhaseGateProcess -FilePath 'tool' -ArgumentList $Word -WorkingDirectory '/work' -Environment $Environment -TimeoutMilliseconds 5000 -Capture:$Capture -StartFromInfo $Case.Start)
    }

    function Get-SeamCase {
        <# .SYNOPSIS Return the state and the seam arguments of a passing run, without the seam under test. #>
        param([string] $Without = '', [int] $CloneSeconds = 0, [int] $BusyOpenings = 0)

        $state = @{
            Files   = @{}; Starts = [System.Collections.Generic.List[object]]::new(); Errors = [System.Collections.Generic.List[string]]::new()
            Events  = [System.Collections.Generic.List[object]]::new(); Openings = [System.Collections.Generic.List[string]]::new()
            Waits = [System.Collections.Generic.List[int]]::new()
            Now   = [datetime]::new(2026, 1, 1, 0, 0, 0, [System.DateTimeKind]::Utc)
            Seconds = $CloneSeconds; Busy = $BusyOpenings
        }
        $arguments = @{
            ItemRoot           = '/item'; SearchPath = '/usr/bin'; IsWindowsPlatform = $false
            StartProcess       = {
                param([string] $FilePath, [string[]] $ArgumentList, [string] $WorkingDirectory, [hashtable] $Environment, [int] $TimeoutMilliseconds, [switch] $Capture)
                $state.Starts.Add([pscustomobject]@{ FilePath = $FilePath; Words = @($ArgumentList); WorkingDirectory = $WorkingDirectory; Environment = $Environment; Timeout = $TimeoutMilliseconds; Capture = [bool] $Capture })
                if ($ArgumentList -ccontains 'clone') { $state.Now = $state.Now.AddSeconds($state.Seconds) }
                [pscustomobject]@{ ExitCode = 0; TimedOut = $false; Output = $(if ($ArgumentList -ccontains '--git-common-dir') { "/repo/.git`n" } else { '' }) }
            }.GetNewClosure()
            ReadText           = { param([string] $Path) $state.Files[$Path.Replace('\', '/')] }.GetNewClosure()
            WriteText          = { param([string] $Path, [string] $Text) $state.Files[$Path.Replace('\', '/')] = $Text }.GetNewClosure()
            RemovePath         = { param([string] $Path) $state.Files.Remove($Path.Replace('\', '/')) }.GetNewClosure()
            ListResult         = { @() }
            GetLockDirectory   = { '/state' }
            OpenLockStream     = {
                param([string] $Path)
                $state.Openings.Add($Path.Replace('\', '/'))
                if ($state.Openings.Count -le $state.Busy) { throw [System.IO.IOException]::new('busy') }
                [System.IO.MemoryStream]::new()
            }.GetNewClosure()
            Clock              = { $state.Now }.GetNewClosure()
            Sleep              = { param([int] $Milliseconds) $state.Waits.Add($Milliseconds) }.GetNewClosure()
            WriteLine          = { }
            WriteStandardError = { param([string] $Line) $state.Errors.Add($Line) }.GetNewClosure()
        }
        if ($Without) { $arguments.Remove($Without) }
        return [pscustomobject]@{ State = $state; Arguments = $arguments }
    }

    function Get-SeamRun {
        <# .SYNOPSIS Run one suite of the case and return the exit code. #>
        param([Parameter(Mandatory)] $Case)
        $arguments = $Case.Arguments
        return (Invoke-PhaseGate @arguments -ArgumentList @('run', '2', $script:HeadSha, '--suite', 'pester'))
    }

    function Get-SeamCloneTarget {
        <# .SYNOPSIS Return the folder that the case's clone was created in. #>
        param([Parameter(Mandatory)] $Case)
        return @($Case.State.Starts | Where-Object { $_.Words -ccontains 'clone' })[0].Words[-1].Replace('\', '/')
    }

    function Get-SeamDefaultBody {
        <# .SYNOPSIS Return the parsed default scriptblock of a function's parameter. #>
        param([Parameter(Mandatory)][string] $FunctionName, [Parameter(Mandatory)][string] $ParameterName)
        $parameter = @((Get-Command $FunctionName).ScriptBlock.Ast.Body.ParamBlock.Parameters | Where-Object { $_.Name.VariablePath.UserPath -ceq $ParameterName })
        return $parameter[0].DefaultValue.ScriptBlock
    }
}

Describe 'Invoke-PhaseGateProcess (issue #1334)' {
    It 'IPGD-PROCESS-START-INFO passes the file, the words, and the folder unchanged and uses no shell' {
        # Arrange
        $case = Get-ProcessCase
        $words = @('-k', 'a or b', '', '--report=json:C:/r.json')

        # Act
        $null = Get-ProcessRun -Case $case -Word $words

        # Assert
        $case.Infos.Count | Should -Be 1
        $info = $case.Infos[0]
        $info.FileName | Should -BeExactly 'tool'
        @($info.ArgumentList) | Should -BeExactly $words
        $info.WorkingDirectory | Should -BeExactly '/work'
        $info.UseShellExecute | Should -BeFalse
        $info.RedirectStandardError | Should -BeFalse
    }

    It 'IPGD-PROCESS-ENVIRONMENT applies <Name> and changes no other variable' -ForEach @(
        @{ Name = 'a new variable'; Change = @{ IPGD_NEW = 'new value' } }
        @{ Name = 'a replaced variable'; Change = @{ PATH = '/first:/second' } }
        @{ Name = 'a removed variable'; Change = @{ PATH = $null } }
        @{ Name = 'no change'; Change = @{} }
    ) {
        # Arrange: names are compared as the platform compares them.
        $case = Get-ProcessCase
        $before = (New-TestSuiteProcessStartInfo -FilePath 'tool' -WorkingDirectory '/work').Environment
        $others = { param($Table) @($Table.Keys | Where-Object { $key = $_; @($Change.Keys | Where-Object { if ($IsWindows) { $_ -ieq $key } else { $_ -ceq $key } }).Count -eq 0 } | Sort-Object -CaseSensitive | ForEach-Object { "$_=$($Table[$_])" }) }
        $before.ContainsKey('PATH') | Should -BeTrue
        $before.ContainsKey('IPGD_NEW') | Should -BeFalse

        # Act
        $null = Get-ProcessRun -Case $case -Environment $Change

        # Assert
        $after = $case.Infos[0].Environment
        foreach ($name in $Change.Keys) {
            $after.ContainsKey($name) | Should -Be ($null -ne $Change[$name])
            if ($null -ne $Change[$name]) { $after[$name] | Should -BeExactly $Change[$name] }
        }
        (& $others $after) | Should -BeExactly (& $others $before)
    }

    It 'IPGD-PROCESS-OUTPUT starts reading captured output before the wait and returns it' {
        # Arrange
        $case = Get-ProcessCase

        # Act
        $result = Get-ProcessRun -Case $case -Capture

        # Assert
        $case.Infos[0].RedirectStandardOutput | Should -BeTrue
        $result.Output | Should -BeExactly 'captured text'
        $case.Calls | Should -Be @('read output', 'wait 5000', 'read exit code', 'dispose')
    }

    It 'IPGD-PROCESS-OUTPUT leaves the output inherited and unread when it is not captured' {
        # Arrange
        $case = Get-ProcessCase

        # Act
        $result = Get-ProcessRun -Case $case

        # Assert
        $case.Infos[0].RedirectStandardOutput | Should -BeFalse
        $result.Output | Should -BeExactly ''
        $case.Calls | Should -Not -Contain 'read output'
    }

    It 'IPGD-PROCESS-END returns exit code <Code> after one limited wait and one disposal' -ForEach @(
        @{ Code = 0 }
        @{ Code = 1 }
        @{ Code = 75 }
    ) {
        # Arrange
        $case = Get-ProcessCase -ExitCode $Code

        # Act
        $result = @(Get-ProcessRun -Case $case)

        # Assert
        $result.Count | Should -Be 1
        $result[0].ExitCode | Should -Be $Code
        $result[0].TimedOut | Should -BeFalse
        $case.Calls | Should -Be @('wait 5000', 'read exit code', 'dispose')
    }

    It 'IPGD-PROCESS-LIMIT stops the process tree at the limit (<Name>)' -ForEach @(
        @{ Name = 'captured'; Capture = $true; First = @('read output') }
        @{ Name = 'not captured'; Capture = $false; First = @() }
    ) {
        # Arrange
        $case = Get-ProcessCase -Finished $false -ExitCode 137

        # Act
        $result = @(Get-ProcessRun -Case $case -Capture:$Capture)

        # Assert
        $case.Calls | Should -Be ($First + @('wait 5000', 'kill True', 'wait without a limit', 'read exit code', 'dispose'))
        $result.Count | Should -Be 1
        $result[0].TimedOut | Should -BeTrue
        $result[0].ExitCode | Should -Be 137
        $result[0].Output | Should -BeExactly ''
    }

    It 'IPGD-PROCESS-DISPOSE disposes the process once and passes on an error of the wait' {
        # Arrange
        $case = Get-ProcessCase -WaitError 'the wait failed'

        # Act / Assert
        { Get-ProcessRun -Case $case } | Should -Throw '*the wait failed*'
        $case.Calls | Should -Be @('wait 5000', 'dispose')
    }

    It 'IPGD-PROCESS-DEFAULT-START starts exactly the received start information by default' {
        # Arrange: running the default would start a process, so its text is checked instead.
        $body = Get-SeamDefaultBody -FunctionName 'Invoke-PhaseGateProcess' -ParameterName 'StartFromInfo'

        # Act
        $statements = @($body.EndBlock.Statements)
        $calls = @($body.FindAll({ param($node) $node -is [System.Management.Automation.Language.InvokeMemberExpressionAst] -or $node -is [System.Management.Automation.Language.CommandAst] }, $true))

        # Assert
        $statements.Count | Should -Be 1
        $calls.Count | Should -Be 1
        $calls[0].Extent.Text | Should -BeExactly $statements[0].Extent.Text
        $calls[0].Static | Should -BeTrue
        $calls[0].Expression.TypeName.FullName | Should -BeExactly 'System.Diagnostics.Process'
        $calls[0].Member.Value | Should -BeExactly 'Start'
        $calls[0].Arguments.Count | Should -Be 1
        $calls[0].Arguments[0].VariablePath.UserPath | Should -BeExactly $body.ParamBlock.Parameters[0].Name.VariablePath.UserPath
    }
}

Describe 'Invoke-PhaseGate default seams (issue #1334)' {
    It 'IPGD-DEFAULT-WRITE creates the result folder first and writes each text as UTF-8 without a mark or an added newline' {
        # Arrange
        $script:SeamCase = Get-SeamCase -Without 'WriteText'
        Mock New-Item { $script:SeamCase.State.Events.Add([pscustomobject]@{ Kind = 'folder'; Path = "$Path".Replace('\', '/'); Type = $ItemType; Force = [bool] $Force }) }
        Mock Set-Content {
            $target = "$LiteralPath".Replace('\', '/')
            $script:SeamCase.State.Files[$target] = "$Value"
            $script:SeamCase.State.Events.Add([pscustomobject]@{ Kind = 'write'; Path = $target; Text = "$Value"; NoNewline = [bool] $NoNewline; Encoding = $Encoding })
        }

        # Act
        $exitCode = Get-SeamRun -Case $script:SeamCase

        # Assert
        $exitCode | Should -Be 0 -Because ($script:SeamCase.State.Errors -join '; ')
        $events = $script:SeamCase.State.Events
        $events[0].Kind, $events[0].Path, $events[0].Type, $events[0].Force | Should -Be @('folder', '/item/artifacts/phase-gates', 'Directory', $true)
        $writes = @($events | Where-Object { $_.Kind -ceq 'write' })
        $resultPath = '/item/artifacts/phase-gates/phase-gate.P2.2026-01-01T00-00-00-000.json'
        $marker = (Get-SeamCloneTarget -Case $script:SeamCase) -creplace '/checkout$', '/clone-complete'
        @($writes | ForEach-Object { $_.Path }) | Should -Be @($resultPath, $marker, $resultPath)
        (ConvertFrom-Json -InputObject $writes[0].Text).status | Should -BeExactly 'running'
        (ConvertFrom-Json -InputObject $writes[2].Text).status | Should -BeExactly 'passed'
        foreach ($write in $writes) {
            $write.NoNewline | Should -BeTrue
            $write.Encoding.WebName | Should -BeExactly 'utf-8'
            $write.Encoding.GetPreamble().Length | Should -Be 0
        }
    }

    It 'IPGD-DEFAULT-REMOVE removes an existing checkout with its content and nothing for an absent record' {
        # Arrange: without a clone marker, the run removes both the checkout and the dependency record.
        $script:SeamCase = Get-SeamCase -Without 'RemovePath'
        Mock Test-Path { "$LiteralPath".Replace('\', '/') -clike '/state/*/checkout' }
        Mock Remove-Item { }

        # Act
        $exitCode = Get-SeamRun -Case $script:SeamCase

        # Assert
        $exitCode | Should -Be 0 -Because ($script:SeamCase.State.Errors -join '; ')
        $target = Get-SeamCloneTarget -Case $script:SeamCase
        Should -Invoke Test-Path -Times 1 -Exactly -ParameterFilter { "$LiteralPath".Replace('\', '/') -clike '/state/*/dependencies.json' }
        Should -Invoke Remove-Item -Times 1 -Exactly
        Should -Invoke Remove-Item -Times 1 -Exactly -ParameterFilter { "$LiteralPath".Replace('\', '/') -ceq $target -and $Recurse -and $Force }
    }

    It 'IPGD-DEFAULT-LOCK-DIRECTORY keeps the clone and its lock beneath the state directory of the launcher' {
        # Arrange
        $case = Get-SeamCase -Without 'GetLockDirectory'
        Mock Get-TestExecutionCurrentLockDirectory { '/mocked/state' }

        # Act
        $exitCode = Get-SeamRun -Case $case

        # Assert
        $exitCode | Should -Be 0 -Because ($case.State.Errors -join '; ')
        Get-SeamCloneTarget -Case $case | Should -Match '^/mocked/state/phase-gate/[0-9a-f]{16}/checkout$'
        $case.State.Openings.Count | Should -Be 1
        $case.State.Openings[0] | Should -Match '^/mocked/state/phase-gate/[0-9a-f]{16}/[^/]+$'
    }

    It 'IPGD-DEFAULT-CLOCK records the start and the duration from the UTC time of Get-Date' {
        # Arrange
        $script:SeamCase = Get-SeamCase -Without 'Clock' -CloneSeconds 15
        Mock Get-Date { $script:SeamCase.State.Now } -ParameterFilter { $AsUTC }

        # Act
        $exitCode = Get-SeamRun -Case $script:SeamCase

        # Assert
        $exitCode | Should -Be 0 -Because ($script:SeamCase.State.Errors -join '; ')
        $text = $script:SeamCase.State.Files['/item/artifacts/phase-gates/phase-gate.P2.2026-01-01T00-00-00-000.json']
        $text | Should -Match '"started_utc": "2026-01-01T00:00:00\.0000000Z"'
        (ConvertFrom-Json -InputObject $text).total_seconds | Should -Be 15
    }

    It 'IPGD-DEFAULT-SLEEP waits two seconds once for a checkout that is busy once' {
        # Arrange
        $case = Get-SeamCase -BusyOpenings 1

        # Act
        $exitCode = Get-SeamRun -Case $case

        # Assert
        $exitCode | Should -Be 0 -Because ($case.State.Errors -join '; ')
        $case.State.Openings.Count | Should -Be 2
        $case.State.Waits | Should -Be @(2000)
    }

    It 'IPGD-DEFAULT-SLEEP passes the received milliseconds to one command of PowerShell by default' {
        # Arrange: running or mocking the default is not permitted in a unit test, so its text is checked instead.
        $body = Get-SeamDefaultBody -FunctionName 'Invoke-PhaseGate' -ParameterName 'Sleep'

        # Act
        $statements = @($body.EndBlock.Statements)
        $commands = @($body.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] }, $true))

        # Assert
        $statements.Count | Should -Be 1
        $commands.Count | Should -Be 1
        $commands[0].Extent.Text | Should -BeExactly $statements[0].Extent.Text
        (Get-Command $commands[0].GetCommandName()).Source | Should -BeExactly 'Microsoft.PowerShell.Utility'
        $commands[0].CommandElements.Count | Should -Be 3
        $commands[0].CommandElements[1].ParameterName | Should -BeExactly 'Milliseconds'
        $commands[0].CommandElements[2].VariablePath.UserPath | Should -BeExactly $body.ParamBlock.Parameters[0].Name.VariablePath.UserPath
    }
}

Describe 'Invoke-PhaseGate script entry (issue #1334)' {
    It 'IPGD-ENTRY exits with the code of an invalid action and reports it on standard error' {
        # Arrange: an invalid action starts nothing and writes no file.
        $errorOutput = [System.IO.StringWriter]::new()
        $previousError = [Console]::Error

        # Act
        try {
            [Console]::SetError($errorOutput)
            & $script:ScriptPath 'start'
            $exitCode = $LASTEXITCODE
        } finally {
            [Console]::SetError($previousError)
        }

        # Assert
        $exitCode | Should -Be 2
        $errorOutput.ToString() | Should -BeLike 'PHASE_GATE_INVALID_INPUT:*'
    }
}
