#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.4.0' }
Set-StrictMode -Version Latest

<#
.SYNOPSIS
    Install-PoshQCTool on a runner that starts without a registered PSGallery (issue #1368).

.DESCRIPTION
    Every case drives Install-PoshQCTool through its seams, so no repository is queried, no module
    is installed, and no process starts. A seam simulates the exit of a native command by assigning
    $global:LASTEXITCODE, which each case saves and restores.
#>

BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../../../../scripts/powershell/PoshQC/PoshQC.psm1') -Force

    # Returns the seam table for one scenario. The counters and the log record what the function did.
    function Get-InstallSeam {
        [CmdletBinding()]
        [OutputType([hashtable])]
        param(
            [hashtable] $Present = @{ PSScriptAnalyzer = '1.25.0'; Pester = '6.2.0' },
            [scriptblock] $OnRegister = { },
            [scriptblock] $OnInstall = { },
            [switch] $GalleryAbsent
        )

        $state = @{
            Present       = $Present
            OnRegister    = $OnRegister
            OnInstall     = $OnInstall
            GalleryAbsent = [bool] $GalleryAbsent
            GalleryQuery  = 0
            Registration  = 0
            Log           = [System.Collections.Generic.List[object]]::new()
        }
        $seam = @{
            SetTls             = { }
            GetRepository      = {
                $state.GalleryQuery++
                if (-not $state.GalleryAbsent) { [pscustomobject]@{ InstallationPolicy = 'Trusted' } }
            }.GetNewClosure()
            RegisterRepository = { $state.Registration++; & $state.OnRegister }.GetNewClosure()
            SetRepository      = { }
            FindModule         = {
                param([string] $Name)
                if ($state.Present.ContainsKey($Name)) { [pscustomobject]@{ Name = $Name; Version = [version] $state.Present[$Name] } }
            }.GetNewClosure()
            InstallModule      = {
                param([string] $Name, [string] $Version)
                & $state.OnInstall $state $Name $Version
            }.GetNewClosure()
            Logger             = {
                param([string] $Message, [string] $Level = 'Information')
                $state.Log.Add([pscustomobject]@{ Message = $Message; Level = $Level })
            }.GetNewClosure()
        }
        return @{ Seam = $seam; State = $state }
    }
}

Describe 'Install-PoshQCTool without a registered PSGallery (issue #1368)' {
    BeforeEach {
        $script:SavedExitCode = Get-Variable -Name LASTEXITCODE -Scope Global -ValueOnly -ErrorAction Ignore
        $global:LASTEXITCODE = 0
    }

    AfterEach {
        $global:LASTEXITCODE = $script:SavedExitCode
    }

    It 'IG01 restores exit code 0 after a non-zero registration' {
        $install = Get-InstallSeam -GalleryAbsent -OnRegister { $global:LASTEXITCODE = 1 }
        $seam = $install.Seam

        Install-PoshQCTool @seam

        $install.State.Registration | Should -Be 1
        $global:LASTEXITCODE | Should -Be 0 -Because 'the exit code of the registration must not leave the function'
    }

    It 'IG02 preserves a non-zero entry exit code' {
        $global:LASTEXITCODE = 3
        $install = Get-InstallSeam -GalleryAbsent -OnRegister { $global:LASTEXITCODE = 5 }
        $seam = $install.Seam

        Install-PoshQCTool @seam

        $global:LASTEXITCODE | Should -Be 3 -Because 'the entry value belongs to the caller'
    }

    It 'IG03 yields 0 under strict mode when the exit code is unset' {
        Remove-Variable -Name LASTEXITCODE -Scope Global -ErrorAction Ignore
        $install = Get-InstallSeam -GalleryAbsent

        & (Get-Module -Name PoshQC) {
            param([hashtable] $Seam)
            Set-StrictMode -Version Latest
            Install-PoshQCTool @Seam
        } $install.Seam

        Get-Variable -Name LASTEXITCODE -Scope Global -ValueOnly -ErrorAction Ignore | Should -Be 0
    }

    It 'IG04 warns and succeeds when registration throws' {
        $install = Get-InstallSeam -GalleryAbsent -OnRegister { throw 'registration failed' }
        $seam = $install.Seam

        { Install-PoshQCTool @seam } | Should -Not -Throw

        $warnings = @($install.State.Log | Where-Object { $_.Level -eq 'Warning' })
        $warnings.Count | Should -Be 1
        $warnings[0].Message | Should -BeLike '*registration failed*'
        $install.State.GalleryQuery | Should -Be 1 -Because 'there is no separate post-registration check'
        $install.State.Registration | Should -Be 1 -Because 'there is no retry'
    }

    It 'IG05 warns with the error text when an install throws and the module is present' {
        $install = Get-InstallSeam -Present @{} -OnInstall {
            param($State, $Name, $Version)
            $State.Present[$Name] = $Version
            throw "install error for $Name"
        }
        $seam = $install.Seam

        { Install-PoshQCTool @seam } | Should -Not -Throw

        $warnings = @($install.State.Log | Where-Object { $_.Level -eq 'Warning' })
        $warnings.Count | Should -Be 2
        $warnings[0].Message | Should -BeLike '*install error for PSScriptAnalyzer*'
        $warnings[1].Message | Should -BeLike '*install error for Pester*'
    }

    It 'IG06 names the missing PSScriptAnalyzer and keeps the failing exit code' {
        $install = Get-InstallSeam -Present @{ Pester = '6.2.0' } -OnInstall { $global:LASTEXITCODE = 7 }
        $seam = $install.Seam

        { Install-PoshQCTool @seam } | Should -Throw -ExpectedMessage 'Failed to install PSScriptAnalyzer 1.25.0.'

        $global:LASTEXITCODE | Should -Be 7
    }

    It 'IG07 names the missing PSScriptAnalyzer with the install error' {
        $install = Get-InstallSeam -Present @{ Pester = '6.2.0' } -OnInstall { $global:LASTEXITCODE = 7; throw 'boom' }
        $seam = $install.Seam

        { Install-PoshQCTool @seam } | Should -Throw -ExpectedMessage 'Failed to install PSScriptAnalyzer 1.25.0: boom'

        $global:LASTEXITCODE | Should -Be 7
    }

    It 'IG08 names the missing Pester and keeps the failing exit code' {
        $install = Get-InstallSeam -Present @{ PSScriptAnalyzer = '1.25.0' } -OnInstall { $global:LASTEXITCODE = 7 }
        $seam = $install.Seam

        { Install-PoshQCTool @seam } | Should -Throw -ExpectedMessage 'Failed to install Pester 6.2.0.'

        $global:LASTEXITCODE | Should -Be 7
    }
}
