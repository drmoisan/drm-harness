#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Invoke-ParallelAdmission.ps1 keeps its imported commands after a fresh start (issue #1354).

.DESCRIPTION
    A pwsh -File start imports the script's modules into the global session state. A later import
    with -Force, nested inside another module, can reload a module the script imported earlier and
    remove its commands from that state.

    Blind spot of the dot-sourcing suites: Invoke-PoshQCTest starts Pester from inside the PoshQC
    module, so a dot-source in a test imports into that module's session state. The nested reload
    does not remove the commands from a third module's session state, and the defect stays hidden.
    Each test here therefore dot-sources the script in a new runspace, whose session state is the
    one a script start uses. No child process and no temporary file is used, and the runspace is
    disposed, so no module or function reaches the caller's session.
#>

Describe 'Invoke-ParallelAdmission.ps1 after a fresh start (issue #1354)' {
    BeforeAll {
        $repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../../..')).Path
        $script:EntryPath = Join-Path $repoRoot '.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1'

        function Invoke-InFreshRunspace {
            # Dot-sources the script in a new runspace, runs Body there, and returns its output.
            param([string] $Body, [string[]] $CommandName = @())
            $shell = [powershell]::Create()
            try {
                $driver = "param(`$ScriptPath, `$CommandName)`n. `$ScriptPath`n$Body"
                $null = $shell.AddScript($driver).AddArgument($script:EntryPath).AddArgument($CommandName)
                return @($shell.Invoke())
            }
            finally {
                $shell.Dispose()
            }
        }
    }

    It 'guard-run reads the checkpoint of an open run' {
        # Arrange: the file and clock seams are replaced inside the runspace.
        $body = @'
function Read-ParallelAdmissionJsonText { param([string] $Path) '{"mode":"open","mutations":[]}' }
function Get-ParallelAdmissionUtcNow { [datetime]::new(2026, 12, 31, 12, 0, 0, [System.DateTimeKind]::Utc) }
Invoke-ParallelAdmissionCli -Subcommand 'guard-run' -CheckpointPath 'state.json' -ManifestMode 'open'
'@
        # Act
        $outcome = (Invoke-InFreshRunspace -Body $body)[-1]
        # Assert
        $outcome.ExitCode | Should -Be 0 -Because $outcome.Stderr
        ($outcome.Stdout | ConvertFrom-Json).result | Should -Be 'open'
    }

    It 'resolves every Verb-Noun command the script names' {
        # Arrange: native commands such as git have no Verb-Noun form, so the result is independent of PATH.
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:EntryPath, [ref] $null, [ref] $null)
        $names = @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] }, $true) |
                ForEach-Object { $_.GetCommandName() } |
                    Where-Object { $_ -match '^[A-Za-z]+-[A-Za-z0-9]+$' } |
                        Sort-Object -Unique)
        $names | Should -Not -BeNullOrEmpty
        # Act
        $unresolved = @(Invoke-InFreshRunspace -CommandName $names -Body '$CommandName | Where-Object { -not (Get-Command -Name $_ -ErrorAction SilentlyContinue) }')
        # Assert
        $unresolved.Count | Should -Be 0 -Because "these commands do not resolve after a fresh start: $($unresolved -join ', ')"
    }
}
