#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Tests for the phase-gate script Invoke-PhaseGate.ps1 (issue #1334).

.DESCRIPTION
    The script is dot-sourced, so its entry does not run. Get-GateCase supplies every seam over one
    in-memory state: a file table, a list of started processes, a clock that only the fake sleep and the
    fake processes advance, and a lock flag. No case starts a process, touches a file, or waits.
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

    function ConvertTo-GatePath {
        param([string] $Path)
        return $Path.Replace('\', '/')
    }

    function Get-GateCase {
        <# .SYNOPSIS Return the state and the seam arguments of one case. #>
        param([hashtable] $File = @{})

        $state = @{
            Files  = @{} + $File
            Starts = [System.Collections.Generic.List[object]]::new()
            Lines  = [System.Collections.Generic.List[string]]::new()
            Errors = [System.Collections.Generic.List[string]]::new()
            Known  = @($script:HeadSha, $script:ParentSha)
        }
        $arguments = @{
            ItemRoot           = '/item'
            StartProcess       = {
                param([string] $FilePath, [string[]] $ArgumentList, [string] $WorkingDirectory, [hashtable] $Environment, [int] $TimeoutMilliseconds, [switch] $Capture)
                $start = [pscustomobject]@{ FilePath = $FilePath; Words = @($ArgumentList); Text = (@($FilePath) + $ArgumentList) -join ' '; WorkingDirectory = $WorkingDirectory; Environment = $Environment; Timeout = $TimeoutMilliseconds; Capture = [bool] $Capture }
                $state.Starts.Add($start)
                $code = if ($ArgumentList -ccontains '--is-ancestor' -and $state.Known -cnotcontains $ArgumentList[4]) { 1 } else { 0 }
                [pscustomobject]@{ ExitCode = $code; TimedOut = $false; Output = '' }
            }.GetNewClosure()
            ReadText           = { param([string] $Path) $state.Files[$Path.Replace('\', '/')] }.GetNewClosure()
            ListResult         = { param([string] $Path) $prefix = $Path.Replace('\', '/') + '/'; @($state.Files.Keys | Where-Object { $_.StartsWith($prefix) } | ForEach-Object { $_.Substring($prefix.Length) }) }.GetNewClosure()
            WriteLine          = { param([string] $Line) $state.Lines.Add($Line) }.GetNewClosure()
            WriteStandardError = { param([string] $Line) $state.Errors.Add($Line) }.GetNewClosure()
        }
        return [pscustomobject]@{ State = $state; Arguments = $arguments }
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
